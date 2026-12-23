# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154,SC1090,SC1091,SC2317,SC2329
# 612-continue-branch.sh -- a branch that still owes unit work is a tick, not a wait (#159).
#
# The defect (#159, measured on cinemaitor PR #228): a pull request whose branch carries a hand-off
# ledger (NEXT/<branch>.md) declaring outstanding unit work was read by the no-verdict tail as a wait
# -- needs_reviewer or awaiting_review -- because no review verdict stood, and awaiting_review polled
# forever. The branch owed a unit of work and the queue had no class that said so: ~24 h measured on
# #228, MERGEABLE with 7/7 checks green, its latest review a COMMENT carrying no verdict, and the
# branch's own ledger naming work the next unit had to finish before the gate.
#
# The fix adds one class at the top of that tail. When no verdict stands and the branch's hand-off
# ledger still declares work, the row is `continue_branch` -- a tick. The predicate
# (factory_owes_continuation, common.sh) reads NEXT/<slug>.md out of the target checkout at the PR's
# head and asks whether the last "owed" section is non-empty and not a negation. The class ranks 0,
# immediate the way conflict and address_review are, and the dispatch arm carries it with the ledger
# named in the row so the tick reads the page and finishes what it owes.
#
# The polarities, each one a claim the shipped code must answer on its own:
#   (a) classifier: a branch whose ledger still owes work reads `continue_branch` with the ledger named
#       in the detail; a branch whose ledger says nothing is owed reads the old `needs_reviewer`; and a
#       branch with no ledger at all reads `needs_reviewer` too -- the page is the whole difference;
#   (b) rank: continue_branch ranks 0, dispatched when a slot is free, the way conflict and
#       address_review do;
#   (c) control: the predicate call neutralised in the classifier flips (a) back to `needs_reviewer`,
#       and the same owed page under the shipped triage still reads `continue_branch` -- proof the legs
#       measure the predicate and not a fixture that forgets to read the ledger.
#
# The classifier legs run the shipped triage.sh end to end over the claim fixture (the 596 family),
# with the ledger blob planted in the fixture repo by hash-object/mktree/commit-tree so the predicate
# reads a real revision out of FACTORY_ROOT; the rank leg calls factory_class_rank extracted out of
# the shipped factory.sh (the 596 discipline -- the suite sources common.sh but never factory.sh).

cu612_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

# ---- the plant. A commit whose tree carries NEXT/issue-98.md, built with plumbing so no ref and no
# worktree is touched: the predicate reads the blob by oid out of $claim_repo, which is FACTORY_ROOT
# for the classifier run (claim_rows). A bogus oid reads nothing and the predicate falls through, the
# way it must when the head carries no ledger.
cu612_plant() { # cu612_plant <page-content> -> the commit oid carrying NEXT/issue-98.md
	local content=$1 blob next_tree root_tree oid
	blob=$(printf '%s\n' "$content" | git -C "$claim_repo" hash-object -w --stdin) || return 1
	next_tree=$(printf '100644 blob %s\tissue-98.md\n' "$blob" |
		git -C "$claim_repo" mktree) || return 1
	root_tree=$(printf '040000 tree %s\tNEXT\n' "$next_tree" |
		git -C "$claim_repo" mktree) || return 1
	oid=$(printf 'plant the hand-off ledger\n' |
		git -C "$claim_repo" -c user.name=fixture -c user.email=fixture@invalid commit-tree "$root_tree") ||
		return 1
	printf '%s' "$oid"
}

# The two ledger pages differ in one thing only: the first body line of the owed section.
cu612_owed_page() {
	printf '# Hand-off: issue-98\n\n## What is still owed\n\n- finish the ledger work the page names, then update it to match\n'
}
cu612_clear_page() {
	printf '# Hand-off: issue-98\n\n## What is still owed\n\nNothing measured and left open.\n'
}

# The open-PR row: no verdict stands (reviewDecision defaults to ""), mergeable and checks pass by
# default, so the row reaches the no-verdict tail and the tail's first test -- the ledger predicate --
# is what decides it. headRefName is the branch the ledger is read under; headRefOid the revision.
cu612_row() { # cu612_row <head-oid>
	printf '[{"number":98,"title":"a pull whose branch owes its ledger","body":"Refs #98.\\n","claims":[],"headRefName":"issue-98","headRefOid":"%s"}]' "$1"
}

# ---- (a) the classifier. Three pages, and the ledger is the only difference between them.
cu612_owed_classifier() {
	claim_reset
	local oid
	oid=$(cu612_plant "$(cu612_owed_page)") || return 1
	claim_open "$(cu612_row "$oid")"
	claim_rows >/dev/null
	claim_class_is 98 continue_branch || return 1
	claim_detail_has 98 'NEXT/issue-98.md' || return 1
	claim_detail_has 98 'outstanding unit work' || return 1
}
claim_leg 'owed ledger reads as a tick' cu612_owed_classifier

cu612_clear_classifier() {
	claim_reset
	local oid
	oid=$(cu612_plant "$(cu612_clear_page)") || return 1
	claim_open "$(cu612_row "$oid")"
	claim_rows >/dev/null
	claim_class_is 98 needs_reviewer || return 1
}
claim_leg 'clear ledger is not a tick' cu612_clear_classifier

cu612_nopage_classifier() {
	claim_reset
	claim_open "$(cu612_row 0000000)"
	claim_rows >/dev/null
	claim_class_is 98 needs_reviewer || return 1
}
claim_leg 'no ledger is not a tick' cu612_nopage_classifier

# ---- (b) the rank. Cut out of the shipped factory.sh the way 596 cuts it: the suite sources common.sh
# but never factory.sh, so a leg reaches the arm only by extracting it.
cu612_arm=$work/arm612.sh
cu612_extract() {
	local n
	: >"$cu612_arm"
	awk -v pat="factory_class_rank() {" 'index($0, pat) == 1 { p = 1 } p { print } p && /^\}/ { exit }' \
		"$HERE/factory.sh" >>"$cu612_arm"
	n=$(grep -c '() {' "$cu612_arm")
	[ "$n" -eq 1 ] || {
		cu612_say "extracted $n of 1 function from factory.sh -- the leg would read nothing"
		return 1
	}
}
cu612_extract

cu612_rank() { ( # shellcheck disable=SC1090
	. "$cu612_arm"
	factory_class_rank "$@"
); }

cu612_rank_continue() {
	local got
	got=$(cu612_rank continue_branch)
	[ "$got" = 0 ] || { cu612_say "continue_branch ranked $got, want 0"; return 1; }
}
claim_leg 'rank: the continuation is immediate' cu612_rank_continue

# ---- (c) the control. The predicate call replaced with `false`: even the owed page must then read the
# old wait, and the same page under the shipped triage must still read the tick.
cu612_control() {
	claim_reset
	claim_mutate_triage "$work/mutant/triage-612.sh" 'factory_owes_continuation' 'false' || return 1
	claim_script=$work/mutant/triage-612.sh
	local oid
	oid=$(cu612_plant "$(cu612_owed_page)") || return 1
	claim_open "$(cu612_row "$oid")"
	claim_rows >/dev/null
	claim_class_is 98 needs_reviewer || return 1
	# And the shipped classifier, the same owed page, still ticks it.
	claim_script=''
	claim_reset
	oid=$(cu612_plant "$(cu612_owed_page)") || return 1
	claim_open "$(cu612_row "$oid")"
	claim_rows >/dev/null
	claim_class_is 98 continue_branch || return 1
}
claim_leg 'control: the predicate is what ticks it' cu612_control