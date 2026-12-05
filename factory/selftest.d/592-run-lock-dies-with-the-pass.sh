# shellcheck shell=bash
# shellcheck disable=SC2016  # the refusal hints quote `9>&-` and `H-0454` as literal prose
# shellcheck disable=SC2154  # $HERE and $work are bound by factory/selftest.sh, which sources this file
# shellcheck disable=SC2317  # the claim bodies below are reached only through claim_leg
# ---------------------------------------------------------------------------
# 592 — the run lock is the pass's, and it ends with the pass (issue #21, H-0454).
#
# `factory/factory.sh` takes `factory/run/lock` on descriptor 9 and the shell holding it execs the
# body. A child of that shell inherits the descriptor, and an advisory lock is held by every process
# that has the descriptor open -- so ONE descendant that outlives the pass keeps the whole queue out
# for its own lifetime, with no pass running to release it.
#
# Measured on this box 3 Dec 2026, 4h44m after the activation that spawned it: the stop-window probe,
# pid 2162171, had fd `9 -> …/factory/run/lock` in /proc, `flock -n` against that file refused, and
# `factory/harness-ff.sh` -- a repair that runs AFTER the pass and must take the same lock -- printed
# `HARNESS-FF-REFUSED lock-held`. The pass was not running. Nothing was. The journal had no
# `LOCK-SKIPPED` row for it, because the refusal never reached the code that writes one.
# ---------------------------------------------------------------------------
it592_work=$work/ff592
it592_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }
mkdir -p "$it592_work"

it592_spawns_close_the_lock() {
	local spawns offender=''
	# Every background spawn in the supervisor's own file. `&` at the end of a line, or before a
	# trailing comment: the two shapes a spawn takes here.
	spawns=$(grep -nE '(^|[^&])&([[:space:]]*$|[[:space:]]+#)' "$HERE/factory.sh" \
		| grep -vE ':[0-9]+:[[:space:]]*#' || true)
	[ -n "$spawns" ] || {
		it592_say 'the supervisor file has no background spawn at all. This leg exists to pin the one'
		it592_say 'that spawns the stop-window probe; if it is gone, delete this file with it -- a pin'
		it592_say 'on nothing reads as a guard and stops being read.'
		return 1
	}
	while IFS= read -r line; do
		[ -n "$line" ] || continue
		printf '%s\n' "$line" | grep -qF -- '9>&-' || offender+=$'\n'"$line"
	done <<<"$spawns"
	[ -z "$offender" ] || {
		it592_say 'a spawn in the supervisor inherits descriptor 9, the run lock:'
		printf '%s\n' "${offender#$'\n'}" | it592_say
		it592_say 'Add `9>&-` to its redirections. A child that outlives the pass holds the lock for'
		it592_say 'its whole life, and the queue reads that as a supervisor that refuses to run.'
		return 1
	}
	return 0
}
claim_leg 'every spawn closes the lock descriptor' it592_spawns_close_the_lock

# The tick's spawn is FOREGROUND (`|| status=$?`), so the background scan above does not see it --
# but `timeout` keeps the tick alive past a pass that dies mid-tick, and an orphaned tick that
# inherited fd 9 holds the lock for the rest of its budget with no supervisor running to notice
# (H-0454's own measurement is that shape, one process over). Every foreground spawn whose status
# is captured must close the descriptor, now and for every future one added in the same shape.
it592_foreground_closes_the_lock() {
	local fg offender='' line
	fg=$(grep -nF '|| status=$?' "$HERE/factory.sh" | grep -vE ':[0-9]+:[[:space:]]*#' || true)
	if [ -z "$fg" ]; then
		it592_say 'the supervisor file has no status-capturing spawn at all. This leg pins the tick'
		it592_say 'spawn, which runs the queue under `timeout`; if it is gone, say so in the entry'
		it592_say 'rather than let this claim read as a guard over nothing.'
		return 1
	fi
	while IFS= read -r line; do
		[ -n "$line" ] || continue
		printf '%s\n' "$line" | grep -qF -- '9>&-' || offender+=$'\n'"$line"
	done <<<"$fg"
	[ -z "$offender" ] || {
		it592_say 'a foreground spawn in the supervisor inherits descriptor 9, the run lock:'
		printf '%s\n' "${offender#$'\n'}" | it592_say
		it592_say 'Add `9>&-` to its redirections. `timeout` keeps a tick alive past a pass that dies'
		it592_say 'mid-tick, and an orphaned tick holding the lock shuts the queue out for its whole'
		it592_say 'budget with nothing running to release it.'
		return 1
	}
	return 0
}
claim_leg 'every status-capturing spawn closes the lock' it592_foreground_closes_the_lock

# The mechanism, with no git and no fixture repo: an opener shaped like the pass -- `exec 9>lock`,
# `flock -n`, spawn a child that keeps running, `exit 0` -- asked from outside whether the lock is
# free once the opener is gone. The inherited shape is what this box is running today; the closed
# shape is what `factory/factory.sh` does now.
it592_lock_outlives_only_the_pass() {
	local mode=$1 dir=$it592_work/$1 lock=$it592_work/$1/lock pidfile=$it592_work/$1/child pid rc=0
	mkdir -p "$dir" || return 1
	if [ "$mode" = inherited ]; then
		cat >"$dir/opener" <<'OPEN'
#!/usr/bin/env bash
exec 9>"$1"
flock -n 9 || exit 7
bash -c 'sleep 120' </dev/null >/dev/null 2>&1 &
echo "$!" >"$2"
exit 0
OPEN
	else
		cat >"$dir/opener" <<'CLOSED'
#!/usr/bin/env bash
exec 9>"$1"
flock -n 9 || exit 7
bash -c 'sleep 120' </dev/null 9>&- >/dev/null 2>&1 &
echo "$!" >"$2"
exit 0
CLOSED
	fi
	chmod +x "$dir/opener" || return 1
	bash "$dir/opener" "$lock" "$pidfile" || {
		it592_say "the $mode opener refused the lock it was about to write."
		return 1
	}
	# The opener is gone by now. The pid it left behind is the descendant whose descriptor is the whole
	# question, so it is read rather than searched for, and killed by number rather than by name --
	# another leg may be sleeping on this box.
	pid=$(cat "$pidfile" 2>/dev/null) || {
		it592_say "the $mode opener left no child to ask."
		return 1
	}
	[ -d "/proc/$pid" ] || {
		it592_say "the $mode opener's child ($pid) is already gone; the question is not being asked."
		return 1
	}
	if flock -n "$lock" -c true; then
		rc=0
	else
		rc=1
	fi
	kill -9 -- "$pid" 2>/dev/null || true
	wait -- "$pid" 2>/dev/null || true
	rm -f -- "$pidfile"
	if [ "$mode" = inherited ] && [ "$rc" -eq 1 ]; then
		return 0
	fi
	if [ "$mode" = closed ] && [ "$rc" -eq 0 ]; then
		return 0
	fi
	if [ "$mode" = inherited ]; then
		it592_say 'the inherited shape RELEASED the lock when its opener exited, which is the opposite'
		it592_say 'of what the kernel does here. This leg is the witness for `H-0454`; if the shape has'
		it592_say 'stopped leaking, say so in the entry and drop the claim rather than invert it.'
	else
		it592_say 'the closed shape still holds the lock after its opener exited: `9>&-` did not reach'
		it592_say 'the child, so the fix this leg exists to pin is not in place.'
	fi
	return 1
}
claim_leg 'an inherited descriptor outlives its opener' \
	it592_lock_outlives_only_the_pass inherited
claim_leg 'a closed descriptor dies with its opener' \
	it592_lock_outlives_only_the_pass closed
