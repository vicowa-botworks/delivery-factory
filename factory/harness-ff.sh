#!/usr/bin/env bash
# shellcheck shell=bash disable=SC2016
# harness-ff.sh -- the fenced repair of the harness checkout the installed unit execs (#21, H-0458).
#
# Why this file exists. Since H-0407 the unit execs `$FACTORY_HARNESS/factory/factory.sh` and
# supervises another repository, so the in-pass repair (`factory_supervisor_repair`) refuses this
# tree on every activation -- `SUPERVISOR-FF-REFUSED not-this-pass` is an architectural constant
# (#489's ownership gate, correct on its own evidence) -- and the remedy H-0056 chose for the
# harness tree was report-without-repairing. Measured 29 Nov (issue #21): the live box sat 40
# commits behind for a day and a half, every activation triaged, allocated ids and dispatched
# ticks off code its own trunk had left, and one parked row cost 4,704 s of ceiling across eight
# dispatches before a person moved the tree by hand. Report-only was loud (H-0418 put the word in
# the journal) and still spent the queue, because the one command that closes the gap was a
# person's command.
#
# Why THIS instant is the safe one, and why the actor is not the pass. The pass may never move
# this tree while it runs: the merge rewrites the bytes of the script bash reads incrementally
# (#260, #332), and it would rewrite them mid-dispatch. The generated unit therefore runs this
# script twice over, on the two triggers that bracket a pass: `ExecStartPost=` for the successful
# one -- after the main process and every synchronous tick it started have finished, and before
# the timer re-arms (`OnUnitInactiveSec=` counts from unit inactivation, and a post-exec keeps the
# unit active) -- and, since #129 (H-0505), the `OnFailure=` companion unit for the failed one:
# systemd skips `ExecStartPost=` on a failed oneshot, so without the companion a pass exiting with
# anything but 0/8/9 never moved this tree at all (measured 12 Dec on rusty-crab-factory: 114/114
# activations rc=4, zero HARNESS-FF lines, the tree 5 commits behind for the whole outage). Same
# script, same protocol, same actor -- the two triggers are the one writer AGENTS.md names, armed
# twice. Both instants are ones nothing dispatches: a failed pass's orphaned ticks still hold
# descriptor 9, so the lock read below refuses the companion rather than racing them. The repair
# holds `factory/run/lock` across the whole protocol: AGENTS.md calls it the designed safe instant,
# `flock -n` keeps out any supervisor a person starts by hand for as long as the merge runs, and
# the H-0340 claim protocol keeps out any writer who mints under it -- AGENTS.md makes the claim
# the precondition of EVERY writer into a harness tree, this tool included, so it checks, mints,
# merges, and releases as its last act.
#
# Why the #489 "which tree?" question is answered here by a directory, not a unit-file read. #489
# was filed because a pass composed the target path and a stale export made it name someone else's
# checkout. This script has a stronger authority than the pass does: it is the unit's own
# `ExecStartPost` (the companion's own `ExecStart`, same path), started by systemd with the unit's own `Environment=` lines, so the copy being
# executed STANDS INSIDE the tree the next `ExecStart` will run. The outer block therefore compares
# its own directory with `$FACTORY_HARNESS/factory` and refuses when they differ -- which retires
# the stale-export case (a terminal that exports another box's `$FACTORY_HARNESS` and runs this
# file from the real checkout) without reading a unit file at all. The tree this script can move is
# provably the tree it was started from.
#
# Why the stable copy. A fast-forward can rewrite this very file and the `common.sh` it sources,
# and bash parses lazily -- the #260 hazard the pass names applies to the repair itself. So the
# outer block below copies both files to `$FACTORY_RUN` (the git-ignored state box, invisible to
# the #228 content verdict), and `exec`s the copy: the interpreter that reads commands AFTER the
# merge never stands in the tree the merge rewrites. `exec`, not a child wait, because the outer
# process's own remaining lines would otherwise be read from the churned original after the copy
# returns.
#
# Exit contract: always 0. This is an `ExecStartPost` and an `OnFailure` companion, and a non-zero
# exit marks the unit failed on both --
# `Failed with result 'exit-code'` four lines beside the one that explains anything, the defect
# class H-0246/H-0305 removed for exits 8 and 9. Every failure of this repair is therefore a
# journalled line in `supervisor.log`, not a status code: `HARNESS-FF from=<sha> to=<sha>` when
# the tree moved, `HARNESS-FF-REFUSED <condition>` when it did not. A tree at the trunk produces
# NO line: `SUPERVISOR-FF-REFUSED not-this-pass` journalling 376 lines of architectural constant
# is the saturation lesson of #3/H-0408, and silence while current is the same choice #342 made
# for healthy passes. The streak ledger stays the pass's alone (H-0408): this tool writes no
# ledger, and the next pass's `behind=0` arm clears `supervisor.harness-streak` by its own rule.
set -euo pipefail

# The journal sentence for the arms that run before `common.sh` can be sourced (there is no
# `log_event` yet, and an arm that needed it would have already lost the ability to use it).
# Same timestamp shape as `log`; falls back to stderr when even the log path is unusable,
# because a refusal nobody can read is the silence this component was filed against.
ff_note() {
	printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" \
		>>"${FACTORY_LOG:-/dev/null}/supervisor.log" 2>/dev/null ||
		printf 'harness-ff: %s\n' "$*" >&2
}

# git's own sentence out of what it printed. Git's explanation is NOT its last line -- the fixture
# in #342 printed the locked-index reason above a trailing hint, and a refused remote ends with
# "Please make sure you have the correct access rights..." -- so the first `error:`/`fatal:` line is
# what a reader wants, with the last line as the fallback so a refusal never journals an empty
# `git=` field. Same helper for the fetch and the merge, because both quote the same program.
ff_git_error() { # ff_git_error <what git printed> -> one line for the journal
	local first
	first=$(printf '%s\n' "$1" | grep -e '^error:' -e '^fatal:' | head -1) || true
	printf '%s' "${first:-$(printf '%s\n' "$1" | tail -1)}"
}

# ------------------------------------------- outer: move to stable ground, then exec
if [ -z "${FACTORY_FF_COPY:-}" ]; then
	ff_harness=${FACTORY_HARNESS:-}
	if [ -z "$ff_harness" ] || [ ! -f "$ff_harness/factory/harness-ff.sh" ] ||
		[ ! -f "$ff_harness/factory/common.sh" ]; then
		ff_note "HARNESS-FF-REFUSED no-harness FACTORY_HARNESS=${ff_harness:-<unset>} -- the tree the invocation names does not hold this repair script and common.sh, so there is no code here to run from; nothing was read or moved"
		exit 0
	fi
	# #489's containment, stated as a fact about this file rather than as a read of a unit. The
	# pass needs `factory_installed_tree` to answer "which tree does the unit exec", because the
	# pass may be started from anywhere and its `$FACTORY_HARNESS` may be a stale export that names
	# somebody else's checkout. This script has a stronger authority available to it: it is the
	# unit's own `ExecStartPost`, so the copy systemd started STANDS IN the tree being moved.
	# Comparing the two directories therefore refuses the stale-export case -- a shell that
	# exports another box's `$FACTORY_HARNESS` and runs this script from the real checkout is
	# refused by name instead of fast-forwarding a tree the invocation never ran from.
	ff_self=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P) || ff_self=''
	ff_want=$(cd -- "$ff_harness/factory" && pwd -P) || ff_want=''
	if [ -z "$ff_self" ] || [ -z "$ff_want" ] || [ "$ff_self" != "$ff_want" ]; then
		ff_note "HARNESS-FF-REFUSED not-this-tree script=${ff_self:-unreadable} harness=$ff_harness -- this copy of the repair does not stand in the FACTORY_HARNESS the invocation names (#489: a stale export must not aim the repair at a checkout this invocation did not run from); nothing was read or moved"
		exit 0
	fi
	ff_run=${FACTORY_RUN:-$ff_harness/factory/run}
	ff_copy=''
	if ! mkdir -p -- "$ff_run" 2>/dev/null ||
		! ff_copy=$(mktemp -d "$ff_run/harness-ff.XXXXXX" 2>/dev/null); then
		ff_note "HARNESS-FF-REFUSED no-copy-dir run=$ff_run -- the stable copy the repair must run from could not be made, and running from the tree the merge rewrites is the #260 hazard; nothing was read or moved"
		exit 0
	fi
	if ! cp -- "$ff_harness/factory/harness-ff.sh" "$ff_copy/harness-ff.sh" 2>/dev/null ||
		! cp -- "$ff_harness/factory/common.sh" "$ff_copy/common.sh" 2>/dev/null ||
		! cp -- "$ff_harness/factory/watchlist.sh" "$ff_copy/watchlist.sh" 2>/dev/null; then
		rm -rf -- "$ff_copy"
		ff_note "HARNESS-FF-REFUSED no-copy tree=$ff_harness -- the repair, common.sh or watchlist.sh could not be copied out of the tree; nothing was read or moved"
		exit 0
	fi
	# FACTORY_DIR keeps the caller's value (a leg pins it at its fixture root); an unset one is
	# pinned to the real factory dir rather than left to resolve from the copy, which would move
	# every `$FACTORY_DIR`-defaulted path (HALT above all) under $FACTORY_RUN -- the repair would
	# read a halt-free world on a halted box.
	exec env FACTORY_FF_COPY="$ff_copy" FACTORY_DIR="${FACTORY_DIR:-$ff_harness/factory}" \
		bash "$ff_copy/harness-ff.sh" "$@"
	# Only reached when `exec` itself failed (fork refusal, ENOMEM): the unit must not read
	# failed, so the arm is journalled and 0.
	ff_note "HARNESS-FF-REFUSED exec-failed copy=$ff_copy -- the stable copy existed but could not be executed; nothing was read or moved"
	rm -rf -- "$ff_copy"
	exit 0
fi

# ------------------------------------------- inner: runs from the stable copy
# From here the copy owns the process. Die at any point, the run dir is not a landfill; the
# string below is parsed now, so it survives the merge's byte churn by being memory, not file.
FACTORY_FF_CLAIM_FILE=''
ff_claim_unit='harness-ff'
FACTORY_CLAIM_WINDOW=${FACTORY_CLAIM_WINDOW:-300}

# The EXIT trap is the claim's release for EVERY path out of this process -- success, refusal
# arm, and death alike -- which makes "release as your last act there" (AGENTS.md) a property of
# the trap rather than a line someone must remember at each exit. The string is parsed now and
# the helper was parsed at source time, so both survive the merge rewriting the files under
# this interpreter. Only SIGKILL escapes a trap, and the claim then reads HELD until its deadline,
# so this writer names its own bound: `FACTORY_CLAIM_WINDOW` (300 s) instead of the mint's default,
# which is a pass's ceiling plus slack -- right for a tick, forty-six minutes for a process that
# holds the tree for one fetch and one merge. A `claim-held` line naming `harness-ff` beside a dead
# pid is that window; it expires, or a person releases it (H-0340).
trap '
	rm -rf -- "$FACTORY_FF_COPY" 2>/dev/null || true
	if [ -n "${FACTORY_FF_CLAIM_FILE:-}" ]; then
		factory_claim_release "$FACTORY_FF_CLAIM_FILE" "$ff_claim_unit" 2>/dev/null || true
	fi
' EXIT
trap 'ff_note "HARNESS-FF-REFUSED early rc=$? -- harness-ff died before common.sh was usable; nothing was read or moved"; exit 0' ERR

# shellcheck source=./common.sh
# shellcheck disable=SC1091
. "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/common.sh"

# The upgraded death arm, once the journal and the claim verbs exist. A function, not a trap
# string: bash parses a whole function body at definition time and keeps it in memory, so this
# is the shape that survives the interpreter's own file being rewritten underneath it mid-run.
# The claim itself is the EXIT trap's to release.
# shellcheck disable=SC2329  # reached only through the ERR trap below
ff_die() { # ff_die <rc> -- journal the death, leave 0 for the unit
	local rc=$1
	log_event "HARNESS-FF-REFUSED crashed rc=$rc -- the repair died mid-protocol; if no HARNESS-FF from= line sits above this one the tree did not move" 2>/dev/null ||
		ff_note "HARNESS-FF-REFUSED crashed rc=$rc -- the repair died before the journal was usable"
	exit 0
}
trap 'ff_die $?' ERR

usage() {
	cat <<'USAGE'
usage: harness-ff.sh [--dry-run]

The fenced repair of the harness checkout the installed unit execs (#21). Runs as the unit's
ExecStartPost -- after the pass and every tick it started -- and as the OnFailure companion
unit on a failed pass (#129). Fast-forwards $FACTORY_HARNESS onto
origin/<FACTORY_BASE> when the tree is clean, a pure descendant, and both locks are held free
and re-held for the move: the supervisor run lock (`flock -n`) and an H-0340 claim. Refusals
journal `HARNESS-FF-REFUSED <condition>` into supervisor.log and exit 0; a tree at the trunk
journals nothing. This script never writes the streak ledger -- that stays the pass's record.

  --dry-run  read everything, merge nothing (no claim is minted either); journals the DRY-RUN line
USAGE
}

for ff_a in "$@"; do
	case "$ff_a" in
	--dry-run) DRY_RUN=1 ;;
	-h | --help)
		usage
		exit 0
		;;
	*)
		log_event "HARNESS-FF-REFUSED bad-arg arg=$ff_a -- usage: harness-ff.sh [--dry-run]; nothing was read or moved"
		exit 0
		;;
	esac
done

ff_tree=$FACTORY_HARNESS
ff_ref=$(factory_supervisor_base)
factory_paths

# 1. A halted queue is a person's decision, and the tree the person is debugging with is part of
#    what they froze. The arm runs because it has to: exit 8 is a SuccessExitStatus code, so the
#    post-exec DOES fire on a halted activation, and it must fire into this arm, not past it.
if factory_halted; then
	log_event "HARNESS-FF-REFUSED halted tree=$ff_tree halt=$(factory_halt_report) -- the queue is halted on purpose; the repair of the tree the unit execs stays a person's act while it is"
	exit 0
fi

# 2. The designed safe instant, held for the whole repair: while ANY supervisor holds
#    `$FACTORY_RUN/lock` a pass may be mid-dispatch (a person's manual run is exactly this), and
#    a merge under a running pass is the #489/#260 incident. Non-blocking on purpose: waiting
#    would hold the unit's deadline hostage to a stranger's session, and the hook returns every
#    activation anyway. The descriptor stays open past the check -- proving the lock free and
#    then releasing it before the merge is the check-to-merge race the lock exists to close --
#    and the process exit is the release. (On the refusal arm, close first: #380 measured that
#    while this shell keeps the descriptor open, `fuser` counts it as its own holder.)
exec 9>"$FACTORY_RUN/lock"
if ! flock -n 9; then
	exec 9>&-
	log_event "HARNESS-FF-REFUSED lock-held holder=$(factory_lock_holder) lock=$FACTORY_RUN/lock -- a supervisor holds the run lock, so this is not the instant nothing dispatches; the next activation asks again"
	exit 0
fi

# 3. AGENTS.md: before ANY writer -- session, person, or tool -- writes into a harness tree. The
#    check refuses on a live claim (and journals TREE-HELD itself), so the refusal line below
#    names the condition and the line above names the holder.
if ! factory_tree_claim_check "$ff_claim_unit" "$ff_tree"; then
	log_event "HARNESS-FF-REFUSED claim-held tree=$ff_tree -- the TREE-HELD line above names the writer; the repair will not merge into a tree another writer claimed (H-0340)"
	exit 0
fi
if [ "$DRY_RUN" != "1" ]; then
	if ! FACTORY_FF_CLAIM_FILE=$(factory_claim_write "$ff_claim_unit" "$ff_tree"); then
		log_event "HARNESS-FF-REFUSED claim-mint tree=$ff_tree -- the tree read free but the claim could not be written, and the claim is the precondition of every write into a harness tree; nothing was touched"
		exit 0
	fi
fi

# 4. Freshen the remote-tracking refs the position counts against, under the house fetch bound
#    (FACTORY_FETCH_TIMEOUT -- H-0013's clock lesson; a hung fetch here holds little, but it
#    would hold the unit's start). `--prune` so a deleted upstream branch cannot masquerade.
#    The status is captured with `|| ff_rc=$?`, not inside an `if !` body: bash sets `$?` to the
#    INVERTED status there, so a refusal would journal `rc=0` -- a number in a refusal line that
#    says the opposite of what happened is a number a person chases for nothing.
ff_rc=0
ff_fetched=$(timeout --signal=TERM --kill-after=5 "$FACTORY_FETCH_TIMEOUT" \
	git -C "$ff_tree" fetch --prune origin 2>&1) || ff_rc=$?
if [ "$ff_rc" -ne 0 ]; then
	log_event "HARNESS-FF-REFUSED fetch-failed tree=$ff_tree rc=$ff_rc git=$(ff_git_error "$ff_fetched") -- origin could not be fetched, so no reading of behind-ness would be honest; the tree did not move"
	exit 0
fi

# 5. Position, counted by the same helper the pass reports with (#228 content reads, never
#    `git status`; a tree git will not count is declined, never moved).
ff_rc=0
ff_pos=$(factory_supervisor_position "$ff_tree") || ff_rc=$?
if [ "$ff_rc" -ne 0 ]; then
	log_event "HARNESS-FF-REFUSED no-position tree=$ff_tree read=${ff_pos%%$'\t'*} rc=$ff_rc -- git would not count this tree (SUPERVISOR-UNKNOWN is its own sentence); the repair declines what it cannot measure"
	exit 0
fi
IFS=$'\t' read -r ff_sha ff_branch ff_behind ff_ahead ff_dirty _ <<EOF
$ff_pos
EOF
if [ -n "${ff_behind//[0-9]/}" ] || [ -n "${ff_ahead//[0-9]/}" ] || [ -n "${ff_dirty//[0-9]/}" ]; then
	log_event "HARNESS-FF-REFUSED no-position tree=$ff_tree behind=$ff_behind ahead=$ff_ahead dirty=$ff_dirty -- a field git answered ? is an uncounted tree; the repair declines it"
	exit 0
fi

# 6. The healthy constant: at the trunk, say nothing. This runs after every successful
#    activation; journalling `nothing to do` every ten minutes is the 376-line not-this-pass
#    saturation re-created (#3/H-0408). The witness that the hook is INSTALLED belongs to
#    `install.sh --verify` (the repair-hook row), not to the journal.
if [ "$ff_behind" = "0" ]; then
	exit 0
fi

# 7. The same refusal tokens the pass lists for its own target tree (#342's vocabulary), because
#    the conditions are the same and a reader greps one word: dirty belongs to #249's
#    quarantine, a fork is a person's merge, and `not-ff-only` quotes git's own error line,
#    which is not its last line (measured in #342's fixture against a locked index).
if [ "$ff_dirty" != "0" ]; then
	log_event "HARNESS-FF-REFUSED dirty=$ff_dirty tree=$ff_tree -- the harness checkout holds uncommitted work; #249's quarantine owns dirty trees and a fast-forward will not compete with it"
	exit 0
fi
if [ "$ff_ahead" != "0" ]; then
	log_event "HARNESS-FF-REFUSED diverged ahead=$ff_ahead tree=$ff_tree -- $ff_branch holds $ff_ahead $(factory_plural "$ff_ahead") $FACTORY_BASE does not; a fast-forward is not available on a fork, and merging or rebasing the tree the timer execs stays a person's act"
	exit 0
fi
if [ "$DRY_RUN" = "1" ]; then
	log_event "DRY-RUN  git -C $ff_tree merge --ff-only $ff_ref"
	exit 0
fi
# Re-read the halt at the door of the move: the queue may have been halted while steps 2-5 ran,
# and a merge is the one act a freshly halted person would not expect under their hands.
if factory_halted; then
	log_event "HARNESS-FF-REFUSED halted tree=$ff_tree halt=$(factory_halt_report) -- the queue halted while this repair was in flight; the tree did not move"
	exit 0
fi
# The merge carries the house fetch bound too: this process runs inside the unit's START job, so a
# merge that wedges on a lock file or a hung worktree would hold the queue's deadline, and the kill
# would mark the unit failed with no line of ours in the journal. rc is printed because 124 is that
# kill, and a refusal that hides which death it was is a number a person chases for nothing.
ff_rc=0
ff_moved=$(timeout --signal=TERM --kill-after=5 "$FACTORY_FETCH_TIMEOUT" \
	git -C "$ff_tree" merge --ff-only "$ff_ref" 2>&1) || ff_rc=$?
if [ "$ff_rc" -ne 0 ]; then
	ff_err=$( { printf '%s\n' "$ff_moved" | grep -e '^error:' -e '^fatal:' | head -1; } || true)
	log_event "HARNESS-FF-REFUSED not-ff-only tree=$ff_tree rc=$ff_rc git=${ff_err:-${ff_moved##*$'\n'}} -- every condition said fast-forward and git still refused; the tree did not move"
	exit 0
fi

# 8. The move. No FACTORY_EXIT_RERUN equivalent exists HERE, and that is the whole point of the
#    placement: the pass had to stop because the merge rewrote the script it was still reading;
#    this process runs from the stable copy, the unit's pass is already over, and the next
#    OnUnitInactiveSec elapse execs the merged tree with nothing re-armed by hand.
ff_new=$(git -C "$ff_tree" rev-parse --short HEAD)
log_event "HARNESS-FF from=$ff_sha to=$ff_new commits=$ff_behind tree=$ff_tree -- the fenced post-pass repair moved the checkout the unit execs onto $FACTORY_BASE; the next activation runs it (#21)"
exit 0
