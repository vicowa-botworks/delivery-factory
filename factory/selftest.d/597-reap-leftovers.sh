# shellcheck shell=bash
# shellcheck disable=SC2154,SC2317
# 597-reap-leftovers.sh -- the reaper: processes that outlive their tick.
#
# Two measured leaks, one shape: a process the environment outlives.
#
#   - 7 Dec, the box that runs the timer: a tick's `timeout` signals its process group,
#     and an issue-47 unit's backgrounded full gate (`make verify &`) is reparented, not
#     killed. It ran 4 h 53 min past its tick's death -- pid 283427, 2.0 GB RSS, D state,
#     1,400,122 major faults, swap 100% full -- and every process on the box starved with
#     it (#461). The tick's own teardown burned the last 51 minutes of its budget waiting
#     on a tree no signal would take.
#   - 8 Dec: the stop-window probe's handler recorded `sleeper=<pid>` and walked away,
#     leaking 24 `sleep 86400` fixture sleepers 4.5+ hours old, reparented to
#     systemd --user, each carrying a tick's claim marker for a claim already released.
#
# The fix keys on what survives reparenting: the dispatch exports `FACTORY_TICK_CLAIM`,
# and the environment is inherited across setsid and reparent alike, while group
# membership is not. `factory_reap_leftovers` runs after every tick (factory.sh, above
# the claim release); `factory_reap_sweep` runs at pass start (factory.sh, beside the
# file and claim sweeps) and is scoped to this run's claim directory -- a marker from
# another harness's run dir is that harness's dead letter to retire, not this pass's
# licence to kill. The legs below run the real functions against real spawned processes,
# with FACTORY_LOG/FACTORY_LEDGER/FACTORY_RUN pointed at fixtures so the journal lines
# land in the work dir, and FACTORY_REAP_GRACE=1 so the KILL phase is seconds, not the
# production ten.
rp_work=$work/reap597
rp_say() { printf '            %s\n' "$1" >&2; }

# rp597_dead <pid> -- 0 when the process is gone: absent from /proc, or a zombie. The
# suite shell is the parent of everything spawned below and reaps at its own pace, so a
# freshly killed child can sit as a zombie for a moment; a zombie is a dead process.
rp597_dead() {
	local p=$1 st
	[ -d "/proc/$p" ] || return 0
	st=$(sed -n 's/^State:[[:space:]]*\([A-Z]\).*/\1/p' "/proc/$p/status" 2>/dev/null)
	[ "$st" = Z ]
}

# (a) The per-tick reaper: exact marker match, TERM, journalled -- and nothing else
# touched. A process carrying another tick's marker is not this tick's to reap, and an
# unmarked process is never a target: the reaper kills by marker, never by group.
rp597_reap_exact() {
	local d=$rp_work/exact out rc=0 victim other plain n
	mkdir -p -- "$d" || return 1
	FACTORY_TICK_CLAIM="$d/this.claim" sleep 60 &
	victim=$!
	FACTORY_TICK_CLAIM="$d/other.claim" sleep 60 &
	other=$!
	sleep 60 &
	plain=$!
	out=$(FACTORY_LOG="$d/log" FACTORY_LEDGER="$d/stash" FACTORY_RUN="$d/run" \
		FACTORY_REAP_GRACE=1 factory_reap_leftovers "$d/this.claim" 'test:unit' 2>&1) || rc=$?
	if [ "$rc" -ne 0 ]; then
		rp_say "the reaper returned $rc; the tick's verdict is the tick's -- the reaper answers 0"
		kill "$victim" "$other" "$plain" 2>/dev/null
		return 1
	fi
	n=0
	while ! rp597_dead "$victim" && [ "$n" -lt 50 ]; do sleep 0.1; n=$((n + 1)); done
	if ! rp597_dead "$victim"; then
		rp_say 'the marker match survived the reaper -- TERM did not land'
		kill "$victim" "$other" "$plain" 2>/dev/null
		return 1
	fi
	grep -q "LEFTOVER-REAPED pid=$victim" <<<"$out" || {
		rp_say 'the reap was not journalled:'
		rp_say "$out"
		kill "$other" "$plain" 2>/dev/null
		return 1
	}
	if rp597_dead "$other"; then
		rp_say 'a process carrying another claim marker was reaped -- the match is too wide'
		kill "$plain" 2>/dev/null
		return 1
	fi
	if rp597_dead "$plain"; then
		rp_say 'an unmarked process was reaped -- the reaper kills by marker, never by group'
		kill "$other" 2>/dev/null
		return 1
	fi
	kill "$other" "$plain" 2>/dev/null
	return 0
}
claim_leg 'reaper: exact marker dies, others live' rp597_reap_exact

# (b) The KILL phase: a process that ignores TERM must still die, bounded by the grace,
# and journalled as phase=KILL. The survivor spawns a child so the leg can prove the
# box is not left with an orphan sleeping on it either.
rp597_reap_survivor() {
	local d=$rp_work/survivor out rc=0 victim child n
	mkdir -p -- "$d" || return 1
	FACTORY_TICK_CLAIM="$d/s.claim" bash -c 'trap "" TERM; sleep 60 & echo $! >"$1"; wait' _ "$d/child" &
	victim=$!
	n=0
	while [ ! -s "$d/child" ] && [ "$n" -lt 50 ]; do sleep 0.1; n=$((n + 1)); done
	if [ ! -s "$d/child" ]; then
		rp_say 'the survivor never wrote its child pid'
		kill -9 "$victim" 2>/dev/null
		return 1
	fi
	child=$(cat "$d/child")
	out=$(FACTORY_LOG="$d/log" FACTORY_LEDGER="$d/stash" FACTORY_RUN="$d/run" \
		FACTORY_REAP_GRACE=1 factory_reap_leftovers "$d/s.claim" 'test:unit' 2>&1) || rc=$?
	n=0
	while ! rp597_dead "$victim" && [ "$n" -lt 100 ]; do sleep 0.1; n=$((n + 1)); done
	if ! rp597_dead "$victim"; then
		rp_say 'the TERM-immune survivor outlived the KILL phase'
		kill -9 "$victim" "$child" 2>/dev/null
		return 1
	fi
	grep -q 'phase=TERM' <<<"$out" || { rp_say 'the TERM attempt was not journalled'; kill "$child" 2>/dev/null; return 1; }
	grep -q 'phase=KILL' <<<"$out" || { rp_say 'the KILL was not journalled as phase=KILL'; kill "$child" 2>/dev/null; return 1; }
	kill "$child" 2>/dev/null
	return 0
}
claim_leg 'reaper: TERM-immune dies in KILL phase' rp597_reap_survivor

# (c) The pass-start sweep: a process carrying a claim that is gone from disk is a dead
# letter no pass will ever finish -- it dies, the kill is journalled, and the summary
# line counts it.
rp597_sweep_gone() {
	local d=$rp_work/sweep-gone out rc=0 victim n
	mkdir -p -- "$d/run/claim" || return 1
	FACTORY_TICK_CLAIM="$d/run/claim/retired.claim" sleep 60 &
	victim=$!
	out=$(FACTORY_LOG="$d/log" FACTORY_LEDGER="$d/stash" FACTORY_RUN="$d/run" \
		FACTORY_REAP_GRACE=1 factory_reap_sweep 2>&1) || rc=$?
	if [ "$rc" -ne 0 ]; then
		rp_say "the sweep returned $rc"
		kill "$victim" 2>/dev/null
		return 1
	fi
	n=0
	while ! rp597_dead "$victim" && [ "$n" -lt 50 ]; do sleep 0.1; n=$((n + 1)); done
	if ! rp597_dead "$victim"; then
		rp_say 'the dead-letter process survived the sweep'
		kill "$victim" 2>/dev/null
		return 1
	fi
	grep -q "LEFTOVER-SWEEPED pid=$victim" <<<"$out" || { rp_say 'the sweep did not journal the kill'; return 1; }
	grep -q 'LEFTOVER-SWEEP n=' <<<"$out" || { rp_say 'the sweep printed no summary'; return 1; }
	return 0
}
claim_leg 'sweep: the gone claim is retired' rp597_sweep_gone

# (d) What the sweep spares: a claim whose holder is alive (a tick may be running under
# it right now), and a claim whose deadline has not run (the mint bounded the writer's
# life and the bound has not elapsed). Only the expired-with-a-dead-holder is a dead
# letter, and only it dies.
rp597_sweep_spares_the_live() {
	local d=$rp_work/sweep-live out victim gone young dead n
	mkdir -p -- "$d/run/claim" || return 1
	# a pid that is dead, for the claim files below
	dead=$((RANDOM + 100000))
	while [ -d "/proc/$dead" ]; do dead=$((dead + 1)); done
	printf 'unit=test\npid=%s\ndispatched=now\ndeadline=%s\n' "$$" "$(( $(date +%s) + 3600 ))" \
		>"$d/run/claim/live.claim" || return 1
	FACTORY_TICK_CLAIM="$d/run/claim/live.claim" sleep 60 &
	victim=$!
	printf 'unit=test\npid=%s\ndispatched=yesterday\ndeadline=%s\n' "$dead" "$(( $(date +%s) - 10 ))" \
		>"$d/run/claim/retired.claim" || return 1
	FACTORY_TICK_CLAIM="$d/run/claim/retired.claim" sleep 60 &
	gone=$!
	printf 'unit=test\npid=%s\ndispatched=now\ndeadline=%s\n' "$dead" "$(( $(date +%s) + 3600 ))" \
		>"$d/run/claim/young.claim" || return 1
	FACTORY_TICK_CLAIM="$d/run/claim/young.claim" sleep 60 &
	young=$!
	out=$(FACTORY_LOG="$d/log" FACTORY_LEDGER="$d/stash" FACTORY_RUN="$d/run" \
		FACTORY_REAP_GRACE=1 factory_reap_sweep 2>&1) || {
		rp_say 'the sweep went red on three fixture claims'
		kill "$victim" "$gone" "$young" 2>/dev/null
		return 1
	}
	n=0
	while ! rp597_dead "$gone" && [ "$n" -lt 50 ]; do sleep 0.1; n=$((n + 1)); done
	if ! rp597_dead "$gone"; then
		rp_say 'the expired dead letter survived the sweep'
		kill "$victim" "$young" 2>/dev/null
		return 1
	fi
	if ! rp597_dead "$victim"; then
		rp_say 'a live claim with a living holder -- its process was reaped anyway'
		kill "$gone" "$young" 2>/dev/null
		return 1
	fi
	if ! rp597_dead "$young"; then
		rp_say 'a future deadline -- its process was reaped anyway'
		kill "$victim" "$gone" 2>/dev/null
		return 1
	fi
	kill "$victim" "$young" 2>/dev/null
	return 0
}
claim_leg 'sweep: live and young claims spared' rp597_sweep_spares_the_live

# (e) The scope guard: a marker naming a claim OUTSIDE this run's claim directory is
# another harness's dead letter to retire, not this pass's licence to kill.
rp597_sweep_scope() {
	local d=$rp_work/sweep-scope victim
	mkdir -p -- "$d/run/claim" "$d/outside" || return 1
	FACTORY_TICK_CLAIM="$d/outside/foreign.claim" sleep 60 &
	victim=$!
	FACTORY_LOG="$d/log" FACTORY_LEDGER="$d/stash" FACTORY_RUN="$d/run" \
		FACTORY_REAP_GRACE=1 factory_reap_sweep >/dev/null 2>&1 || {
		rp_say 'the sweep went red on an out-of-scope marker'
		kill "$victim" 2>/dev/null
		return 1
	}
	if rp597_dead "$victim"; then
		rp_say 'a marker from outside this run dir was reaped -- the sweep overreached its scope'
		return 1
	fi
	kill "$victim" 2>/dev/null
	return 0
}
claim_leg 'sweep: the scope guard holds' rp597_sweep_scope

# (f) No claim, no work: the reaper with an empty claim path must answer 0 and touch
# nothing -- the guard is the first line, not a scan that happens to match nobody.
rp597_no_claim_no_work() {
	local d=$rp_work/empty victim
	mkdir -p -- "$d" || return 1
	FACTORY_TICK_CLAIM="$d/x.claim" sleep 60 &
	victim=$!
	FACTORY_LOG="$d/log" FACTORY_LEDGER="$d/stash" FACTORY_RUN="$d/run" \
		FACTORY_REAP_GRACE=1 factory_reap_leftovers '' 'test:unit' >/dev/null 2>&1 || {
		rp_say 'the empty-claim call returned non-zero; it must answer 0'
		kill "$victim" 2>/dev/null
		return 1
	}
	if rp597_dead "$victim"; then
		rp_say 'the empty-claim call reaped something -- it must refuse to act without a claim'
		return 1
	fi
	kill "$victim" 2>/dev/null
	return 0
}
claim_leg 'reaper: no claim, no work' rp597_no_claim_no_work