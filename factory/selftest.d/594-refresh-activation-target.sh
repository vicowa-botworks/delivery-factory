# shellcheck shell=bash
# shellcheck disable=SC2016  # the sed expression and the greps quote `\$FACTORY_ROOT` as literal prose
# shellcheck disable=SC2034
# shellcheck disable=SC2154  # $HERE, $work and claim_leg are bound by factory/selftest.sh, which sources this file
# shellcheck disable=SC2317  # the claim bodies below are reached only through claim_leg
# 594-refresh-activation-target.sh -- the activation refresh fetches the target clone too (#46).
#
# The defect (#46, measured on the parental-lockout box 2026-11-30): the activation refresh fetched
# the harness clone and never the target clone -- 399 `REFRESH` journal lines, one path, zero
# target -- so a unit reading `origin/<branch>` in the target repository read refs 9 h 06 m stale
# and posted two false public claims about a decision entry the remote did carry. `factory.sh` now
# calls `factory_refresh_activation`, which fetches the harness tree, the harness's primary
# checkout when it is a different tree, and the target clone when it is a third one. This file
# pins that third arm, in the shape the ticket measured: a two-repository deployment, a unit tree
# cut from the target, and a sibling push only the target's fetch can see.
#
# What the legs pin, and the polarities:
#   (a) the two-repository fixture leg: the activation refresh must journal the target's REFRESH
#       line AND the unit worktree cut from the target must read the sibling's push -- with the
#       fixture's own honesty check refusing a unit tree that already knew the answer;
#   (b) the control that deletes the arm: a copy with the arm's whole if-block deleted fetches
#       cleanly, journals the harness, and leaves the unit tree exactly as blind as it was -- so
#       (a)'s ok is the arm being pinned, not a clone that knew the answer already;
#   (c) the one-tree count control: where all three names are one tree (ROOT == HARNESS), exactly
#       one REFRESH line -- H-0075's count, which #46's arm costs nothing on the box that never
#       had a second tree.
rf594_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }
rf594_work=$work/pass-refresh-target
rf594_err=$rf594_work.err
mkdir -p -- "$rf594_work"

# The fixture #46 describes, in the shape the ticket measured on the parental-lockout box: a
# two-repository deployment -- a harness clone and a target clone, each with its own origin -- a unit
# worktree cut from the TARGET (so the tree a tick stands in shares the target's `refs/remotes`), and
# a sibling that pushed a branch to the target's origin from a third clone. The pass fetches the
# harness tree today; the unit tree's refs belong to the target clone, and nothing in the pass fetched
# it -- 9 h 06 m of stale reads and two false public claims, measured 2026-11-30.
# shellcheck disable=SC2317  # reached from the legs below
refsh_two_repo() { # <dir> -> 0 when the fixture is standing
	local d=$1
	mkdir -p -- "$d" || return 1
	# The target side: a bare origin, the target clone, and the unit worktree. Same identity lines
	# inside the three lines after each init as `refsh_repo` carries, for the same H-0059 reason.
	git init -q --bare "$d/target.git" || return 1
	git --git-dir="$d/target.git" config user.email fixture@invalid || return 1
	git --git-dir="$d/target.git" config user.name fixture || return 1
	git clone -q "$d/target.git" "$d/target" >/dev/null 2>&1 || return 1
	git -C "$d/target" config user.email fixture@invalid || return 1
	git -C "$d/target" config user.name fixture || return 1
	git -C "$d/target" checkout -qb trunk || return 1
	printf 'fixture: the trunk the queue runs from\n' >"$d/target/README" || return 1
	git -C "$d/target" add -A >/dev/null || return 1
	git -C "$d/target" commit -qm 'fixture: the target trunk' || return 1
	git -C "$d/target" push -q -u origin trunk || return 1
	# The tree a tick is actually started in: a worktree of the target, sharing its refs.
	git -C "$d/target" worktree add -qb unit "$d/unit" trunk >/dev/null 2>&1 || return 1
	# The sibling that pushed while the first machine slept -- to the TARGET's origin.
	git clone -q "$d/target.git" "$d/sibling" >/dev/null 2>&1 || return 1
	git -C "$d/sibling" config user.email fixture@invalid || return 1
	git -C "$d/sibling" config user.name fixture || return 1
	git -C "$d/sibling" checkout -qb issue-z origin/trunk || return 1
	printf 'fixture: a sibling branch the target never fetched\n' >"$d/sibling/NOTE" || return 1
	git -C "$d/sibling" add -A >/dev/null || return 1
	git -C "$d/sibling" commit -qm 'fixture: a sibling pushed while the first machine slept' || return 1
	git -C "$d/sibling" push -q origin issue-z || return 1
	# The harness side: its own origin, its own clone, and the `factory/` directory `_factory_main`
	# resolves through. The harness carries no queue rows; it only has to be a tree with an origin
	# the refresh can fetch, which is what the guard fetches first.
	git init -q "$d/harness" || return 1
	git -C "$d/harness" config user.email fixture@invalid || return 1
	git -C "$d/harness" config user.name fixture || return 1
	git -C "$d/harness" commit -qm 'fixture: the harness tree' --allow-empty || return 1
	git init -q --bare "$d/harness.git" || return 1
	git --git-dir="$d/harness.git" config user.email fixture@invalid || return 1
	git --git-dir="$d/harness.git" config user.name fixture || return 1
	git -C "$d/harness" remote add origin "$d/harness.git" || return 1
	git -C "$d/harness" push -q origin 'HEAD:refs/heads/trunk' || return 1
	mkdir -p -- "$d/harness/factory" || return 1
	return 0
}

# A sourceable copy of BOTH shipped refresh functions: `factory_refresh_activation` calls
# `factory_refresh_origin`, so extracting the arm alone would leave the leg sourcing a function that
# dies on the first call. Same contract as `refsh_fn`: the sed must change something, or the plant
# landed nowhere and the leg has no subject.
# shellcheck disable=SC2317  # reached through the command substitutions below
refsh_activation_fn() { # <dir> [sed expr] -> a sourceable copy of the shipped refresh pair
	local dir=$1 expr=${2:-}
	mkdir -p -- "$dir" || return 1
	{
		awk '/^factory_refresh_origin\(\)/,/^}/' "$HERE/factory.sh"
		awk '/^factory_refresh_activation\(\)/,/^}/' "$HERE/factory.sh"
	} >"$dir/shipped" || return 1
	grep -q 'factory_refresh_origin "\$FACTORY_ROOT"' "$dir/shipped" || {
		rf594_say 'factory_refresh_activation is not in the shipped file, or no longer fetches the target'
		return 1
	}
	if [ -n "$expr" ]; then
		sed "$expr" "$dir/shipped" >"$dir/fn.sh" || return 1
		cmp -s "$dir/fn.sh" "$dir/shipped" && return 1
	else
		cp -- "$dir/shipped" "$dir/fn.sh" || return 1
	fi
	printf '%s' "$dir/fn.sh"
}

# Runs the activation refresh the way the pass runs it, in the two-repo fixture's environment: the
# harness clone is FACTORY_HARNESS, the target clone is FACTORY_ROOT, and `factory_main_checkout`
# resolves through FACTORY_DIR to the harness clone -- the shape where the second guard skips and the
# third is the only one #46 added. `log_event` echoes as it journals, so stdout is what a reader sees.
# shellcheck disable=SC2317  # reached from the legs below
refsh_run_activation() { # <fn file> <fixture> [root] -> the refresh's journal lines
	local fn=$1 fx=$2 root=${3:-$2/target}
	FACTORY_DIR="$fx/harness/factory" FACTORY_HARNESS="$fx/harness" FACTORY_ROOT="$root" \
		FACTORY_BASE=trunk FACTORY_LOG="$fx/harness/log" FACTORY_LEDGER="$fx/harness/ledger" \
		FACTORY_RUN="$fx/harness/run" FACTORY_FETCH_TIMEOUT=30 DRY_RUN=0 \
		bash -c '. "$1"; . "$2"; factory_refresh_activation' sh \
		"$HERE/common.sh" "$fn" 2>"$rf594_err"
}

# The ok the two controls below are only worth reading against: in a two-repository deployment the
# activation refresh fetches the target clone too, the unit worktree cut from it sees the sibling's
# push, and the journal names both trees -- the REFRESH line per tree is what made "0 of 399" the
# measurement #46 was filed against, so the line's presence here is the mechanism, not a detail.
pass_target_clone_is_refreshed() {
	local fx=$rf594_work/two-repo fn pushed got out rc=0
	refsh_two_repo "$fx" || { rf594_say "the fixture could not be built in $fx"; return 1; }
	fn=$(refsh_activation_fn "$fx/plain") || { rf594_say 'the shipped function could not be extracted'; return 1; }
	pushed=$(git -C "$fx/sibling" rev-parse HEAD) || { rf594_say 'the sibling branch head could not be read'; return 1; }
	# Half one is the fixture's own honesty test, the same one `pass_refresh_reaches_the_unit_tree`
	# makes: a unit tree that already knew about the push would make the after answer worth nothing.
	if git -C "$fx/unit" rev-parse --verify --quiet refs/remotes/origin/issue-z >/dev/null; then
		rf594_say 'the unfetched unit tree already carries origin/issue-z -- the fixture is'
		rf594_say 'not blind, so the moved answer below would certify the fixture, not the fetch'
		return 1
	fi
	out=$(refsh_run_activation "$fn" "$fx") || rc=$?
	[ "$rc" -eq 0 ] || {
		rf594_say 'the activation refresh returned non-zero, which is a pass stopped by a fetch:'
		rf594_say "$out"
		rf594_say "$(cat "$rf594_err" 2>/dev/null)"
		return 1
	}
	printf '%s\n' "$out" | grep -qF "REFRESH origin in $fx/harness:" || {
		rf594_say "the refresh did not journal the harness tree it fetched: $out"
		return 1
	}
	printf '%s\n' "$out" | grep -qF "REFRESH origin in $fx/target:" || {
		rf594_say "the refresh did not journal the target tree -- this is #46: the pass fetched the"
		rf594_say "harness and said nothing about the clone the unit trees are cut from: $out"
		return 1
	}
	got=$(git -C "$fx/unit" rev-parse --verify refs/remotes/origin/issue-z 2>/dev/null) || {
		rf594_say 'a unit tree in the target clone still cannot see the sibling branch after the'
		rf594_say "activation refreshed it -- #46 is not fixed. Its own line said: $out"
		return 1
	}
	[ "$got" = "$pushed" ] || {
		rf594_say "the unit tree reads origin/issue-z at $got, not the pushed $pushed"
		return 1
	}
	return 0
}

# The control that says the ok above is the #46 arm and not the fixture: a copy with the arm's whole
# if-block deleted fetches cleanly, journals the harness, and leaves the unit tree exactly as blind as
# it was -- so a green ok above is the arm being pinned, not a clone that knew the answer already.
pass_two_repo_target_control() {
	local fx=$rf594_work/ctrl-two-repo fn out rc=0
	fn=$(refsh_activation_fn "$fx/mut" '/if \[ "\$FACTORY_ROOT"/,/^\tfi$/d') || {
		rf594_say 'the plant could not be written or did not change; the leg above has stopped pinning the target arm.'
		return 1
	}
	refsh_two_repo "$fx" || {
		rf594_say "the fixture could not be built in $fx"
		return 1
	}
	out=$(refsh_run_activation "$fn" "$fx") || rc=$?
	if [ "$rc" -ne 0 ] || ! printf '%s\n' "$out" | grep -qF "REFRESH origin in $fx/harness:"; then
		rf594_say "the mutated refresh did not run cleanly over the harness tree (status $rc), so the blind unit below proves nothing:"
		rf594_say "$out"
		return 1
	fi
	if printf '%s\n' "$out" | grep -qF "REFRESH origin in $fx/target:"; then
		rf594_say 'the copy with the arm deleted still journalled the target, so the ok above would not be the arm being pinned.'
		return 1
	fi
	if git -C "$fx/unit" rev-parse --verify --quiet refs/remotes/origin/issue-z >/dev/null; then
		rf594_say 'the unit tree sees the sibling branch without the arm, so the fixture -- not the arm -- was answering all along.'
		return 1
	fi
	return 0
}

# The count the extension must not move: on the ordinary single-repository box, where all three names
# are one tree, the guards admit exactly one fetch -- H-0075's count, which #46's arm costs nothing
# on the box that never had a second tree.
pass_single_tree_count_control() {
	local fx=$rf594_work/ctrl-one-tree fn lines
	fn=$(refsh_activation_fn "$fx/plain") || {
		rf594_say 'the shipped function could not be extracted'
		return 1
	}
	refsh_two_repo "$fx" || {
		rf594_say "the fixture could not be built in $fx"
		return 1
	}
	# ROOT == HARNESS here: the deployment where the target IS the harness, the shape the guard's own
	# logic existed for. One tree, one fetch, one line.
	lines=$(refsh_run_activation "$fn" "$fx" "$fx/harness" | grep -c 'REFRESH origin in' || true)
	if [ "${lines:-0}" -ne 1 ]; then
		rf594_say "the one-tree deployment journalled ${lines:-0} refresh lines, not one -- H-0075's count moved, and #46 was supposed to cost nothing where there is nothing second."
		return 1
	fi
	return 0
}

claim_leg 'the pass refreshes the target too' pass_target_clone_is_refreshed
claim_leg 'control: the target arm deleted' pass_two_repo_target_control
claim_leg 'control: the one-tree box counts one' pass_single_tree_count_control
