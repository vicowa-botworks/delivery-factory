# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154,SC2046
# 605-dispatch-preflight-fails-the-pass-loudly.sh -- the agent must resolve before a tick opens (#129, H-0506).
#
# The defect (issue #129, "a second, smaller gap the same incident exposed"): the supervisor
# dispatches `opencode run --auto --agent factory` without checking the agent resolves. On
# rusty-crab that burned 114 activations at 2-3s each before any human looked -- every tick
# dying `Error: Agent not found: "factory"`, END rc=4, the queue spent on identical deaths.
#
# The fix: a preflight at the top of the pass. `opencode debug agents` in the dispatch
# environment, membership-checked for $FACTORY_AGENT; the probe is two-tier -- a DEFINITIVE miss
# (a well-formed list without the agent) journals one loud line and exits 6, a code outside
# `SuccessExitStatus=`, so the unit fails and the H-0505 companion repairs the tree on the way
# out; a probe that cannot read the list is uncertainty: one loud line, and dispatch proceeds.
#
# What the measurements pin, and they are the design:
#   - dispatch resolves the project from the process CWD, not from $PWD: measured 12 Dec,
#     `env PWD=<tree with the agent> opencode debug agents` from a tree without it still
#     answers the tree without it (and `--standalone` changes nothing -- both forms answer
#     getcwd), while rusty-crab's ticks die `Agent not found` TODAY with $PWD pointing at a
#     tree that carries the agent. `factory_preflight` cd's to $FACTORY_ROOT before any tick,
#     so the probe runs in the pass's own cwd -- the unit's WorkingDirectory, exactly what
#     dispatch inherits -- and carries `env PWD="$FACTORY_HARNESS"` anyway, so the probe
#     mirrors dispatch under either resolution semantics a future client may pick.
#   - the probe answers in 0.1-1.4s (measured), bounded by FACTORY_PREFLIGHT_TIMEOUT (60s
#     default): a client that cannot answer inside the bound is the client dispatch would
#     fail with, so it fails the pass too.
#   - the probe is two-tier, and the split is #129's own lesson applied to the fix: only the one
#     definitive fact -- a well-formed list in which the agent is absent -- fails the pass. A
#     client that cannot answer, or answers with something jq cannot read, is uncertainty: the
#     probe journals PREFLIGHT-AGENT-PROBE-FAILED and dispatch proceeds. A probe that killed a
#     healthy queue on a hiccup would be the new single point of failure -- measured 13 Dec: the
#     fail-closed shape of this arm killed ten ask/wait legs whose fixture client exits 78 for
#     every call.
#   - jq absent skips the probe loudly (PREFLIGHT-AGENT-SKIPPED) rather than failing a
#     working instance on a missing JSON tool. The arm is defensive and not leg-pinned: the
#     PATH that exercises it starves bash itself (measured), and jq is a sanctioned
#     dependency -- factory/common.sh is written around it -- so a box without jq cannot run
#     the harness anyway.
#
# The legs:
#   (a) end to end, the real factory.sh, a fixture state box and a stub client whose agent
#       list lacks the agent: exit 6, one PREFLIGHT-AGENT-MISSING line naming agent and cwd,
#       and NO TICK-START -- the pass stopped before it opened any unit;
#   (b) the same probe with the agent present, at the function level: rc 0 and an empty
#       journal -- success is silent by design, 144 lines a day of PREFLIGHT-OK would be
#       noise;
#   (c) the probe's own failure stays named and does not fail the pass: a client that exits
#       non-zero, and a client that answers with unreadable output, both journal
#       PREFLIGHT-AGENT-PROBE-FAILED at function rc 0 -- uncertainty proceeds -- and neither is
#       ever mislabeled AGENT-MISSING;
#   (d) end to end, the same two-tier contract over the real factory.sh: a client that cannot
#       answer does not exit 6 -- the pass proceeds past the preflight, the journal names
#       PREFLIGHT-AGENT-PROBE-FAILED, and no PREFLIGHT-AGENT-MISSING appears.
it605_work=$work/of605
mkdir -p "$it605_work"
it605_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

# ---------- the stubs: the agent list, and the shapes it must not answer with ----------
it605_stub=$it605_work/stubbin
mkdir -p "$it605_stub"
# IT605_AGENTS picks the list: `miss` (no factory -- the rusty-crab shape), `hit` (factory
# present), `garbage` (rc=0, output jq cannot read), `broken` (exit 3, no output).
cat >"$it605_stub/opencode" <<'STUB605'
#!/bin/sh
[ "$1 $2" = "debug agents" ] || exit 0
case "${IT605_AGENTS:-miss}" in
miss) printf '[{"id":"build"},{"id":"plan"},{"id":"general"}]\n' ;;
hit)  printf '[{"id":"build"},{"id":"factory"},{"id":"plan"}]\n' ;;
garbage) printf 'not json at all\n' ;;
broken) exit 3 ;;
esac
exit 0
STUB605
# `gh auth status` is the one GitHub call factory_preflight makes before the queue; the rest
# of the pass never gets that far on these fixtures, and the stub keeps the leg off the wire.
cat >"$it605_stub/gh" <<'STUBGH'
#!/bin/sh
case "$*" in
*"auth status"*) printf 'stub-login\n' ;;
*) printf 'stub\n' ;;
esac
exit 0
STUBGH
chmod +x "$it605_stub/opencode" "$it605_stub/gh" || true

# it605_box <dir> -- a fixture state box: every path the pass writes, pinned inside $1.
# $1/target is a real git repo with an origin remote: factory_preflight refuses a tree that is
# not one, and the watchlist gate reads the remote URL off it.
it605_box() {
	mkdir -p "$1/target" "$1/log" "$1/ledger" "$1/run" "$1/harness" "$1/home" "$1/units" || return 1
	git init -q -b main "$1/target" || return 1
	git -C "$1/target" config user.email preflight605@example.invalid || return 1
	git -C "$1/target" config user.name 'selftest preflight leg' || return 1
	printf 'the supervised repository\n' >"$1/target/README" || return 1
	git -C "$1/target" add -A || return 1
	git -C "$1/target" commit -qm 'fixture: the repository the pass supervises' || return 1
	git -C "$1/target" remote add origin https://github.com/plock/plock.git || return 1
	git -C "$1/target" update-ref refs/remotes/origin/main HEAD || return 1
	return 0
}

# it605_env <box> -- the pinned environment, one `--key=value` argument per line.
# FACTORY_WATCHLIST names a store that does not exist: an absent store is the harness as it
# always was (watchlist.sh: the gate answers rc 0), so the pass reaches the preflight instead
# of standing down on a watchlist this fixture never planted.
it605_env() {
	printf '%s\n' \
		HOME="$1/home" \
		FACTORY_ROOT="$1/target" \
		FACTORY_DIR="$HERE" \
		FACTORY_HARNESS="$1/harness" \
		FACTORY_LOG="$1/log" \
		FACTORY_LEDGER="$1/ledger" \
		FACTORY_RUN="$1/run" \
		FACTORY_UNITS_DIR="$1/units" \
		FACTORY_HALT="$1/HALT" \
		FACTORY_WATCHLIST="$1/watchlist" \
		FACTORY_AGENT="factory" \
		FACTORY_REVIEWER="someoneelse" \
		FACTORY_BASE="main" \
		GIT_CONFIG_GLOBAL="/dev/null" \
		GIT_CONFIG_SYSTEM="/dev/null"
}

# it605_journal <box>
it605_journal() { cat "$1/log/supervisor.log" 2>/dev/null; }

# (a) End to end: the real factory.sh, a stub client whose list lacks the agent. The pass must
# stop at the preflight: exit 6, one named line, and no tick -- the queue of identical 3-second
# deaths is exactly what this leg retires.
it605_missing_agent_fails_the_pass() {
	local d=$it605_work/miss out rc=0
	it605_box "$d" || return 1
	out=$(cd "$d" && env PATH="$it605_stub:$PATH" $(it605_env "$d") \
		IT605_AGENTS=miss \
		bash "$HERE/factory.sh" 2>&1) || rc=$?
	[ "$rc" = "6" ] || {
		it605_say "factory.sh exited $rc on a client whose agent list lacks the agent; the preflight owes exit 6"
		printf '%s\n' "$out" | tail -8 | it605_say
		return 1
	}
	it605_journal "$d" | grep -F 'PREFLIGHT-AGENT-MISSING' | grep -qF 'agent=factory' || {
		it605_say 'the miss did not journal PREFLIGHT-AGENT-MISSING naming the agent:'
		it605_journal "$d" | tail -4 | it605_say
		return 1
	}
	# The cwd the line must name is $FACTORY_ROOT: factory_preflight cd's there before any tick,
	# and that directory -- not the caller's -- is the project dispatch resolves from.
	it605_journal "$d" | grep -F 'PREFLIGHT-AGENT-MISSING' | grep -qF "cwd=$d/target" || {
		it605_say "the line does not name the dispatch cwd ($d/target) -- the reader cannot tell WHICH tree the agent failed to resolve in, and on every live install the cwd tree and the PWD tree are different checkouts"
		return 1
	}
	if it605_journal "$d" | grep -qF 'TICK-START'; then
		it605_say 'the pass opened a tick before the preflight answered: the queue of identical deaths is still running'
		return 1
	fi
	return 0
}
claim_leg 'a missing agent fails the pass' it605_missing_agent_fails_the_pass

# (b) The same probe with the agent present, at the function level over the shipped common.sh:
# rc 0 and a silent journal.
it605_resolvable_agent_keeps_it_silent() {
	local d=$it605_work/hit out rc=0
	it605_box "$d" || return 1
	out=$(cd "$d" && env PATH="$it605_stub:$PATH" $(it605_env "$d") \
		IT605_AGENTS=hit \
		bash -c '. "$1"; factory_agent_preflight' sh "$HERE/common.sh" 2>&1) || rc=$?
	[ "$rc" = "0" ] || {
		it605_say "factory_agent_preflight answered $rc on a client whose list carries the agent"
		printf '%s\n' "$out" | tail -6 | it605_say
		return 1
	}
	if [ -s "$d/log/supervisor.log" ] && grep -qF 'PREFLIGHT' "$d/log/supervisor.log"; then
		it605_say 'the pass journaled on a probe that answered clean: 144 lines a day of success would drown the lines that matter'
		return 1
	fi
	return 0
}
claim_leg 'a resolvable agent keeps it silent' it605_resolvable_agent_keeps_it_silent

# (c) The probe's own failure stays named, and does not fail the pass: a client that exits
# non-zero, and a client whose answer jq cannot read. Neither may wear the AGENT-MISSING label
# -- the config problem and the client drift are different repairs, and a mislabel sends the
# person to the wrong one -- and both answer rc 0: uncertainty proceeds, the probe's own
# incapacity must not decide the pass's life.
it605_probe_failure_stays_named() {
	local d=$it605_work/probe d2=$it605_work/garbage out rc=0
	it605_box "$d" || return 1
	it605_box "$d2" || return 1
	out=$(cd "$d" && env PATH="$it605_stub:$PATH" $(it605_env "$d") \
		IT605_AGENTS=broken \
		bash -c '. "$1"; factory_agent_preflight' sh "$HERE/common.sh" 2>&1) || rc=$?
	[ "$rc" = "0" ] || { it605_say "a client exiting 3 made the preflight fail the pass (rc=$rc); uncertainty proceeds, only a definitive miss fails it"; return 1; }
	it605_journal "$d" | grep -F 'PREFLIGHT-AGENT-PROBE-FAILED' | grep -qF 'rc=3' || {
		it605_say 'a client exiting 3 did not journal PREFLIGHT-AGENT-PROBE-FAILED rc=3:'
		it605_journal "$d" | tail -3 | it605_say
		return 1
	}
	if it605_journal "$d" | grep -qF 'PREFLIGHT-AGENT-MISSING'; then
		it605_say 'the client failure was mislabeled AGENT-MISSING'
		return 1
	fi
	# The unreadable answer: rc=0 from the client, output jq cannot read.
	out=$(cd "$d2" && env PATH="$it605_stub:$PATH" $(it605_env "$d2") \
		IT605_AGENTS=garbage \
		bash -c '. "$1"; factory_agent_preflight' sh "$HERE/common.sh" 2>&1) || rc=$?
	[ "$rc" = "0" ] || { it605_say "an unreadable answer made the preflight fail the pass (rc=$rc); uncertainty proceeds, only a definitive miss fails it"; return 1; }
	it605_journal "$d2" | grep -F 'PREFLIGHT-AGENT-PROBE-FAILED' | grep -qF 'why=unreadable' || {
		it605_say 'an unreadable answer did not journal PREFLIGHT-AGENT-PROBE-FAILED why=unreadable:'
		it605_journal "$d2" | tail -3 | it605_say
		return 1
	}
	if it605_journal "$d2" | grep -qF 'PREFLIGHT-AGENT-MISSING'; then
		it605_say 'the unreadable answer was mislabeled AGENT-MISSING'
		return 1
	fi
	return 0
}
claim_leg 'the probe failure stays named' it605_probe_failure_stays_named

# (d) End to end, the same two-tier contract over the real factory.sh: a client that cannot
# answer does NOT exit 6. The pass proceeds past the preflight -- whatever the queue read then
# does with it is the body's own business, bounded and boxed here -- the journal names
# PREFLIGHT-AGENT-PROBE-FAILED, and no PREFLIGHT-AGENT-MISSING appears. This is the arm the ten
# ask/wait legs of the suite were pinning by accident while the fail-closed probe was in the
# tree; it is pinned here on purpose, so the next revision of the probe cannot silently make the
# probe's own incapacity fatal again.
it605_broken_client_does_not_fail_the_pass() {
	local d=$it605_work/broken-e2e out rc=0
	it605_box "$d" || return 1
	mkdir -p "$d/trees" || return 1
	out=$(cd "$d" && timeout 120 env PATH="$it605_stub:$PATH" $(it605_env "$d") \
		FACTORY_TREES="$d/trees" \
		FACTORY_FETCH_TIMEOUT=5 \
		FACTORY_BUDGET=30 \
		IT605_AGENTS=broken \
		bash "$HERE/factory.sh" 2>&1) || rc=$?
	if [ "$rc" = "6" ]; then
		it605_say 'the pass exited 6 on a client that merely could not answer the probe: the probe became the new single point of failure'
		printf '%s\n' "$out" | tail -8 | it605_say
		return 1
	fi
	it605_journal "$d" | grep -F 'PREFLIGHT-AGENT-PROBE-FAILED' | grep -qF 'rc=3' || {
		it605_say 'the broken client did not journal PREFLIGHT-AGENT-PROBE-FAILED rc=3:'
		it605_journal "$d" | tail -4 | it605_say
		return 1
	}
	if it605_journal "$d" | grep -qF 'PREFLIGHT-AGENT-MISSING'; then
		it605_say 'the client failure was mislabeled AGENT-MISSING end to end'
		return 1
	fi
	return 0
}
claim_leg 'a broken client does not fail the pass' it605_broken_client_does_not_fail_the_pass
