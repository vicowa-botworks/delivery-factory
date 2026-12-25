# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154,SC1090,SC1091,SC2317,SC2329
# 613-worktree-reclaim.sh -- the reclamation arm takes what the census only reports (#163).
#
# #163 measured the gap this closes: 48 trees / 4.4G outlived their merges and the box hit disk 100%
# on 24 Dec. The merge-time cleanup is keyed to the merged branch's slug and reaches a tree only by
# dispatch, and the census (`factory_worktree_lines`) is report-only by deliberate design (#348) -- so
# a conventional-path, merged+clean tree whose merge-time cleanup missed is reclaimed by nothing.
# `factory_worktree_reclaim` is the arm that takes it, scoped to a DIRECT child of $FACTORY_TREES and
# gated by the census's own deadness tests (head an ancestor of origin/main, `factory_tree_dirt`
# answers 1) plus the two instant guards: #421's claim file (`factory_claim_held`) and #361's busy
# journal (`factory_worktree_busy`).
#
# The legs below run the real function against a real fixture repo and real linked worktrees, with
# FACTORY_TREES/FACTORY_RUN/FACTORY_LOG pointed at the fixture so the claim and busy guards read the
# fixture's own directories -- common.sh honours an env-set knob (the FACTORY_STATE_ENV_* capture at
# its line 481), so the fixture's paths are what the arm sees. The controls are the issue's: a DIRTY
# tree, an UNMERGED head, and a CLAIMED tree must each survive the pass. They are the load-bearing
# part -- a future edit that widens the deadness gate or drops a guard turns one of them red before it
# merges, which is exactly the safety the census's report-only contract was built to keep.
rec163_work=$work/rec163
rec163_up=$rec163_work/up
rec163_m=$rec163_work/m
rec163_trees=$rec163_work/trees
rec163_rundir=$rec163_work/run
rec163_logdir=$rec163_work/log
rec163_claimdir=$rec163_rundir/claim
rec163_dead=$rec163_trees/dead163
rec163_deadbr=$rec163_trees/issue-163
rec163_dirty=$rec163_trees/dirty163
rec163_unmerged=$rec163_trees/unmerged163
rec163_claimed=$rec163_trees/claimed163
rec163_busy=$rec163_trees/busy163
rec163_offconv=$rec163_work/.wt-off163
rec163_deep=$rec163_trees/nested/deep163
rec163_lock=$rec163_trees/lock163
rec163_dry=$rec163_trees/dry163
mkdir -p "$rec163_up" "$rec163_trees" "$rec163_claimdir" "$rec163_logdir"
git init -q "$rec163_up"
git -C "$rec163_up" config user.email fixture@invalid
git -C "$rec163_up" config user.name fixture
git -C "$rec163_up" checkout -qb main
printf 'fixture trunk\n' >"$rec163_up/f.txt"
git -C "$rec163_up" add -A
git -C "$rec163_up" commit -qm 'fixture trunk: every dead head is an ancestor of this'
git clone -q "$rec163_up" "$rec163_m"
git -C "$rec163_m" config user.email fixture@invalid
git -C "$rec163_m" config user.name fixture
rec163_merged=$(git -C "$rec163_m" rev-parse origin/main)

# The dead tree: detached at the merged head, clean, a direct child of the trees directory. This is
# the shape the census reports as `reason=merged-and-clean` and removes nothing -- the arm takes it.
git -C "$rec163_m" worktree add -q --detach "$rec163_dead" "$rec163_merged"
# The branch tree: a branch whose head the trunk holds. The tree is reclaimed AND the branch goes with
# it, by `-d` and not `-D` -- git proves the trunk holds the head, so the deletion is the trunk's, not
# this arm's guess.
git -C "$rec163_m" worktree add -q -b issue-163 "$rec163_deadbr" origin/main
# The dirty control: merged and conventional, but one untracked byte. The deadness gate reads this as
# dirt, the row ends with no line, and the tree stays. This is the leg that goes red if the gate widens.
git -C "$rec163_m" worktree add -q --detach "$rec163_dirty" "$rec163_merged"
printf 'scratch nobody committed\n' >"$rec163_dirty/dirty163.txt"
# The unmerged control: a clean detached head the trunk does NOT hold. The ancestry test ends the row.
git -C "$rec163_m" worktree add -q --detach "$rec163_unmerged" "$rec163_merged"
printf 'work nobody merged\n' >"$rec163_unmerged/w.txt"
git -C "$rec163_unmerged" add -A
git -C "$rec163_unmerged" commit -qm 'an unmerged head: the trunk does not hold this'
# The claimed control: merged, clean, conventional -- but a live claim file holds it (#421's instant
# guard). The arm must not touch a tree a writer may be inside, even one that reads dead.
git -C "$rec163_m" worktree add -q --detach "$rec163_claimed" "$rec163_merged"
rec163_claimed_real=$(realpath -- "$rec163_claimed")
printf 'unit=test:163\ntree=%s\ndispatched=now\npid=%s\ndeadline=%s\n' \
	"$rec163_claimed_real" "$$" "$(( $(date +%s) + 3600 ))" >"$rec163_claimdir/claimed163.claim"
# The busy control: merged, clean, conventional -- but the journal shows a tick that started on it and
# never finished (#361's retrospective guard). Distinct from the claim: this one is the journal's
# answer, not the instant file's.
git -C "$rec163_m" worktree add -q --detach "$rec163_busy" "$rec163_merged"
rec163_busy_real=$(realpath -- "$rec163_busy")
printf '%s TICK-START test:163 tree=%s log=supervisor.log\n' \
	"$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$rec163_busy_real" >"$rec163_logdir/supervisor.log"
# The off-convention control: detached at the merged head but NOT under the trees directory -- the
# ticket shape (#348), possibly a person's working directory. The census reports it outside-trees; the
# arm's scope is the convention's, so this stays #348's person's call.
git -C "$rec163_m" worktree add -q --detach "$rec163_offconv" "$rec163_merged"
# The misnested control: one directory deeper than the naming can produce. Still off the convention.
mkdir -p "$rec163_trees/nested"
git -C "$rec163_m" worktree add -q --detach "$rec163_deep" "$rec163_merged"
# The locked control: a person parked it with `git worktree lock`. The arm skips locked rows outright.
git -C "$rec163_m" worktree add -q --detach "$rec163_lock" "$rec163_merged"
git -C "$rec163_m" worktree lock "$rec163_lock"

# rec163_run [DRY_RUN] -> the shipped reclaim arm over the fixture, in a fresh bash that sources
# common.sh the way the census legs do, so the fixture's FACTORY_TREES/FACTORY_RUN/FACTORY_LOG -- not
# this suite's real ones -- are what the arm's scope and guards compare against.
rec163_run() {
	env FACTORY_TREES="$rec163_trees" FACTORY_RUN="$rec163_rundir" FACTORY_LOG="$rec163_logdir" \
		DRY_RUN="${1:-0}" HOME=/home/fixture bash -c \
		"FACTORY_DIR='$HERE'; . '$HERE/common.sh' >/dev/null 2>&1; factory_worktree_reclaim '$rec163_m'"
}

rec163_say() { printf '            %s\n' "$1" >&2; }
rec163_out=$(rec163_run || true)

# The two trees the arm is for are taken: the dead one and the branch one, each journalled, each gone
# from disk, and the branch deleted with its tree. The count is exact -- an over-reach by any arm lands
# in the count, not in a silent extra removal nobody asked about.
rec163_count=$(printf '%s\n' "$rec163_out" | grep -cF 'WORKTREE-RECLAIMED' || true)
rec163_taken() {
	[ "$rec163_count" = 2 ] || {
		rec163_say "the arm reclaimed $rec163_count tree(s), wanted exactly 2 (dead + branch)"
		rec163_say "$rec163_out"
		return 1
	}
	printf '%s\n' "$rec163_out" | grep -qF "WORKTREE-RECLAIMED $rec163_dead head=$rec163_merged" || {
		rec163_say "the dead tree's RECLAIMED line is missing"; return 1
	}
	[ ! -d "$rec163_dead" ] || { rec163_say "the dead tree is still on disk"; return 1; }
	printf '%s\n' "$rec163_out" | grep -qF "WORKTREE-RECLAIMED $rec163_deadbr head=$rec163_merged" || {
		rec163_say "the branch tree's RECLAIMED line is missing"; return 1
	}
	[ ! -d "$rec163_deadbr" ] || { rec163_say "the branch tree is still on disk"; return 1; }
	printf '%s\n' "$rec163_out" | grep -qF 'WORKTREE-RECLAIM-BRANCH issue-163 deleted' || {
		rec163_say "the branch deletion was not journalled"; return 1
	}
	git -C "$rec163_m" branch --list issue-163 | grep -q . && {
		rec163_say "branch issue-163 survived the pass"; return 1
	}
	return 0
}
claim_leg 'reclaim: the dead tree and its branch are taken' rec163_taken

# The dirty control: one untracked byte and the tree survives, with no line at all -- #228's polarity,
# a tree the arm cannot prove dead prints nothing. This is the leg the issue names first.
rec163_dirty_lives() {
	printf '%s\n' "$rec163_out" | grep -qF "$rec163_dirty" && {
		rec163_say "the dirty tree printed a line -- the deadness gate leaked"; return 1
	}
	[ -d "$rec163_dirty" ] || { rec163_say "the dirty tree was removed -- the control failed"; return 1; }
	return 0
}
claim_leg 'control: the dirty tree survives, silent' rec163_dirty_lives

# The unmerged control: a clean head the trunk does not hold survives, silent. The ancestry test is the
# first deadness gate, and widening it reclaims work nobody merged.
rec163_unmerged_lives() {
	printf '%s\n' "$rec163_out" | grep -qF "$rec163_unmerged" && {
		rec163_say "the unmerged tree printed a line"; return 1
	}
	[ -d "$rec163_unmerged" ] || {
		rec163_say "the unmerged tree was removed -- unmerged work lost"; return 1
	}
	return 0
}
claim_leg 'control: the unmerged tree survives, silent' rec163_unmerged_lives

# The claimed control: a live claim file holds the tree, so the arm says HELD and does not touch it --
# even though the tree reads merged and clean. #421's instant guard is what stops a second writer from
# pulling a tree out from under a tick that is inside it.
rec163_claimed_held() {
	printf '%s\n' "$rec163_out" | grep -qF "WORKTREE-RECLAIM-HELD $rec163_claimed reason=claim" || {
		rec163_say "the claimed tree was not HELD on its claim"; rec163_say "$rec163_out"; return 1
	}
	[ -d "$rec163_claimed" ] || {
		rec163_say "the claimed tree was removed despite the claim"; return 1
	}
	return 0
}
claim_leg 'control: the claimed tree is held, not taken' rec163_claimed_held

# The busy control: the journal shows a tick that started on the tree and never finished, so the arm
# says HELD on the busy reason. Distinct from the claim -- this is #361's retrospective answer.
rec163_busy_held() {
	printf '%s\n' "$rec163_out" | grep -qF "WORKTREE-RECLAIM-HELD $rec163_busy reason=busy" || {
		rec163_say "the busy tree was not HELD on the journal"; rec163_say "$rec163_out"; return 1
	}
	[ -d "$rec163_busy" ] || {
		rec163_say "the busy tree was removed despite the tick"; return 1
	}
	return 0
}
claim_leg 'control: the busy tree is held, not taken' rec163_busy_held

# The scope controls: the off-convention tree (#348's ticket shape) and the misnested tree are not this
# arm's to judge however dead they look, and the locked tree is a person's park. All three survive,
# silent -- the convention's scope and the lock are the two fences the census's scope leaves open.
rec163_scope_holds() {
	printf '%s\n' "$rec163_out" | grep -qF "$rec163_offconv" && {
		rec163_say "the off-convention tree printed a line -- the scope leaked"; return 1
	}
	printf '%s\n' "$rec163_out" | grep -qF "$rec163_deep" && {
		rec163_say "the misnested tree printed a line -- the scope leaked"; return 1
	}
	printf '%s\n' "$rec163_out" | grep -qF "$rec163_lock" && {
		rec163_say "the locked tree printed a line"; return 1
	}
	[ -d "$rec163_offconv" ] && [ -d "$rec163_deep" ] && [ -d "$rec163_lock" ] || {
		rec163_say "an off-scope or locked tree was removed"; return 1
	}
	return 0
}
claim_leg 'control: off-convention, misnested, locked survive' rec163_scope_holds

# The DRY-RUN arm: a fresh dead tree is NAMED and nothing is touched. The promise the arm makes to a
# caller who sets DRY_RUN is the same one the census's prune arm makes -- the line says what it would
# do, the registry is unchanged.
git -C "$rec163_m" worktree add -q --detach "$rec163_dry" "$rec163_merged"
rec163_dry_out=$(env FACTORY_TREES="$rec163_trees" FACTORY_RUN="$rec163_rundir" \
	FACTORY_LOG="$rec163_logdir" DRY_RUN=1 HOME=/home/fixture bash -c \
	"FACTORY_DIR='$HERE'; . '$HERE/common.sh' >/dev/null 2>&1; factory_worktree_reclaim '$rec163_m'" ||
	true)
rec163_dry_refuses() {
	printf '%s\n' "$rec163_dry_out" | grep -qF "DRY-RUN  git worktree remove $rec163_dry head=$rec163_merged" || {
		rec163_say "the dry run did not name the tree it would remove"; rec163_say "$rec163_dry_out"
		return 1
	}
	printf '%s\n' "$rec163_dry_out" | grep -qF 'WORKTREE-RECLAIMED' && {
		rec163_say "a DRY_RUN pass reclaimed a tree it only promised"; return 1
	}
	[ -d "$rec163_dry" ] || { rec163_say "the dry run removed the tree it only named"; return 1; }
	return 0
}
claim_leg 'dry-run names the tree and takes nothing' rec163_dry_refuses

# The honest failure: the arm aimed at a checkout that is not there prints one line, git-shaped, and no
# verdicts -- silence would read as "nothing to reclaim", the sentence the census's failure line exists
# to stop being free.
rec163_nc_out=$(env FACTORY_TREES="$rec163_trees" FACTORY_RUN="$rec163_rundir" \
	FACTORY_LOG="$rec163_logdir" DRY_RUN=0 HOME=/home/fixture bash -c \
	"FACTORY_DIR='$HERE'; . '$HERE/common.sh' >/dev/null 2>&1; factory_worktree_reclaim '$rec163_work/no-such-checkout'" ||
	true)
rec163_no_checkout_says() {
	printf '%s\n' "$rec163_nc_out" |
		grep -qF "WORKTREE-RECLAIM-FAILED no checkout at $rec163_work/no-such-checkout" || {
			rec163_say "the no-checkout arm printed no failure line"; rec163_say "$rec163_nc_out"
			return 1
		}
	return 0
}
claim_leg 'no checkout says so, once' rec163_no_checkout_says