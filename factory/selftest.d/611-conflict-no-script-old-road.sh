# shellcheck shell=bash
# shellcheck disable=SC2016,SC2154
# 611-conflict-no-script-old-road.sh -- a conflicted branch that never carried the decision-log
# arbiter takes the old road to a tick, not the decline's deferral loop.
#
# The defect, measured on vicowa-botworks/cinemaitor: PR #232 and PR #228 read CONFLICTING while
# every supervisor pass from 2026-12-21T21:59:11Z to 2026-12-22T13:55:57Z answered them with the
# same pair -- `CONFLICT-BLOCKED pr:232 the decision-log arbiter declined: UNION-REFUSED
# reason=no-script ... is not on this branch` and `CONFLICT-DEFERRED ... nothing to attempt this
# activation` -- 57 lines each, zero progress, the instance reading IDLE to its operator the
# whole time. cinemAItor carries no decision log and no scripts/ directory: its branches can
# never hold scripts/merge-decisions.py, so the no-script arm answered decline (rc 2) for a
# branch that has no arbiter to decline -- and rc 2 is this function's "nothing to attempt,
# retried next activation" vocabulary, so the wait never ended. The function's own #381 block
# states the intended routing: every other shape of conflict "still takes the old road to a
# tick. A branch too old to carry the script is one of those shapes." The decline's rc 2 belongs
# to an arbiter that exists and says not-now; the absence of the arbiter is the pre-#381 world,
# and the pre-#381 world dispatched a tick.
#
# The fix routes no-script to rc 1 -- the refusal that aborts the merge and queues the model --
# and this leg pins both polarities over real passes of the shipped supervisor: the shipped code
# dispatches `TICK-START conflict:900` with the merge left ABORTED and nothing deferred, and a
# mutant reverting the token to the decline's rc 2 reproduces the incident's BLOCKED+DEFERRED
# pair with no tick -- a control that still dispatched would prove the box never reached the arm.
#
# The box is the #381 union family's shape with the arbiter left out: the fixture trunk carries
# no scripts/ at all (the union box copies the arbiter in; this box never does), so the tree is
# cinemAItor's shape -- a branch that never carried the script -- and the conflict is in a
# product file (tracked.txt), the shape the union's own refusal box routes to the old road.

s611_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

# s611_box <name> -> a private-origin conflicted PR whose tree never carried the arbiter.
# shellcheck disable=SC2317  # reached from the legs below
s611_box() { # <name>
	local name=$1 up br b0
	up=$proc_work/noscript-up-$name.git
	br=$proc_work/noscript-br-$name
	proc_new "noscript-$name" || return 1
	git init -q --bare "$up" &&
		git -C "$up" config user.email fixture@invalid &&
		git -C "$up" config user.name fixture &&
		git -C "$proc_repo" remote set-url origin "$up" || return 1
	# The branch: cut from the fixture tip it rewrites the product file -- and, like every
	# cinemAItor branch, never carries the arbiter, because the fixture trunk holds no scripts/
	# for it to come from.
	b0=$(git -C "$proc_repo" rev-parse HEAD) || return 1
	git -C "$proc_repo" worktree add -q -b issue-900 "$br" "$b0" &&
		printf 'ALPHA from the branch\n' >"$br/tracked.txt" &&
		git -C "$br" commit -qam 'fixture branch: its side of the product conflict' || return 1
	git -C "$proc_repo" push -q origin issue-900 || return 1
	git -C "$proc_repo" worktree remove --force "$br" || return 1
	# The base: its own rewrite of the same file at the same seam -- the content conflict.
	printf 'ALPHA from main\n' >"$proc_repo/tracked.txt" &&
		git -C "$proc_repo" commit -qam 'fixture main: its side of the product conflict' &&
		git -C "$proc_repo" push -q origin main || return 1
	# The per-PR read the arm makes: its base, and the state the classifier reads.
	printf '{"number":900,"baseRefName":"main","mergeable":"CONFLICTING","mergeStateStatus":"DIRTY"}\n' \
		>"$proc_fix/pr-view-900.json" || return 1
	proc_conflict_row
}

# s611_old_road -- the fixed routing over the journal the pass wrote: the refusal is journalled
# with the tick promise, the tick was dispatched, nothing was deferred, and the merge was left
# ABORTED for the tick to take over (the #381 refused box's own residue pin).
# shellcheck disable=SC2317  # reached from the legs below
s611_old_road() {
	local line
	line=$(proc_journal_line "$proc_journal" 'CONFLICT-UNRESOLVED pr:900')
	if [ -z "$line" ]; then
		s611_say 'no CONFLICT-UNRESOLVED pr:900 line -- the arm answered something else:'
		sed 's/^/              /' "$proc_journal" | cut -c1-150 >&2
		return 1
	fi
	printf '%s\n' "$line" | grep -qF -- 'UNION-REFUSED reason=no-script' || {
		s611_say "the UNRESOLVED line does not name the no-script refusal: $line"
		return 1
	}
	printf '%s\n' "$line" | grep -qF -- 'queued for a tick' || {
		s611_say "the UNRESOLVED line lost the tick promise: $line"
		return 1
	}
	if [ -z "$(proc_journal_line "$proc_journal" 'TICK-START conflict:900')" ]; then
		s611_say 'the refused conflict never reached a tick -- the deferral loop is back'
		return 1
	fi
	if [ -n "$(proc_journal_line "$proc_journal" 'CONFLICT-BLOCKED pr:900')" ] ||
		[ -n "$(proc_journal_line "$proc_journal" 'CONFLICT-DEFERRED pr:900')" ]; then
		s611_say 'a BLOCKED or DEFERRED line for pr:900: the decline vocabulary answered absence'
		return 1
	fi
	if [ -n "$(proc_journal_line "$proc_journal" 'CONFLICT-RESOLVED pr:900')" ]; then
		s611_say 'both a RESOLVED and an UNRESOLVED line for one conflict'
		return 1
	fi
	if [ -n "$(git -C "$proc_trees/issue-900" rev-parse -q --verify MERGE_HEAD 2>/dev/null)" ]; then
		s611_say 'the refused merge was left in progress in the tree the tick takes over'
		return 1
	fi
	return 0
}

# s611_shipped_old_road -- the shipped code over the box.
# shellcheck disable=SC2317  # reached through dpn_leg below
s611_shipped_old_road() {
	s611_box shipped || return 1
	proc_run noscript-shipped
	printf '[]\n' >"$proc_fix/pr-open.json"
	s611_old_road
}

# s611_mutant_defers -- the control: the token reverts to the decline's rc 2 in the box's own
# copy of factory.sh (the copy the pass execs), and the incident's pair must come back with no
# tick dispatched.
# shellcheck disable=SC2317  # reached through dpn_leg below
s611_mutant_defers() {
	local line
	s611_box mutant || return 1
	dpn_mut "$HERE/factory.sh" 'union_rc=1' $'\t\t\tunion_rc=2' "$proc_repo/factory/factory.sh" || return 1
	proc_run noscript-mutant
	printf '[]\n' >"$proc_fix/pr-open.json"
	line=$(proc_journal_line "$proc_journal" 'CONFLICT-BLOCKED pr:900')
	if [ -z "$line" ]; then
		s611_say 'the mutant box journalled no CONFLICT-BLOCKED pr:900 -- the arm was never reached:'
		sed 's/^/              /' "$proc_journal" | cut -c1-150 >&2
		return 1
	fi
	printf '%s\n' "$line" | grep -qF -- 'reason=no-script' || {
		s611_say "the mutant's BLOCKED line is not the no-script refusal: $line"
		return 1
	}
	if [ -z "$(proc_journal_line "$proc_journal" 'CONFLICT-DEFERRED pr:900')" ]; then
		s611_say 'the mutant box did not defer -- the control measures nothing'
		return 1
	fi
	if [ -n "$(proc_journal_line "$proc_journal" 'TICK-START conflict:900')" ]; then
		s611_say 'the mutant box dispatched a tick: the reverted rc never reached the deferral'
		return 1
	fi
	return 0
}

dpn_leg '611: no-script conflict takes the tick' \
	'refusal journalled, merge aborted, TICK-START conflict:900 dispatched' \
	s611_shipped_old_road

dpn_leg '611: the mutant defers instead' \
	'the reverted rc reproduces BLOCKED+DEFERRED and no tick' \
	s611_mutant_defers