# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154,SC1090,SC1091,SC2317,SC2329
# 596-checks-unstable-not-gating.sh -- a red pull request is not one shape: the red GitHub gates on
# and the red it does not must be told apart, ranked apart, and journalled apart (#58).
#
# The defect (#58, measured on the box): `checks == fail` short-circuits in triage.sh BEFORE the
# approval arms, so the merge gate is never consulted for a red row and nothing branches on the field
# that says GitHub does not gate on the red. Every red pull request on the box carried
# `mergeStateStatus=UNSTABLE` with `mergeable=true` -- UNSTABLE is the one red GitHub does NOT block
# on (its blocking state is BLOCKED, DIRTY or BEHIND) -- while 16 approved pull requests sat in
# `awaiting_merge` and this row sat in neither queue: `MERGE-REFUSED` never appeared in the whole
# journal. The row's class told a tick nothing about whether the red it was sent to fix was holding a
# merge, and the merge ledger never saw the row at all.
#
# The fix keeps the class `checks_failing` (the field is the vocabulary, the detail carries the
# per-instance shape -- H-0097, H-0007) and branches on `mergeStateStatus` in three places that must
# agree: the classifier writes a distinct detail naming the field, `factory_class_rank` reads the same
# token and ranks the non-gating red below the work the merge waits on, and the queue journals the row
# once per pass so it is visible where the `awaiting_merge` pile is visible. The merge gate is not
# loosened and the arms are not reordered: a red row still never reaches `merge_now`.
#
# The polarities, each one a claim the shipped code must answer on its own:
#   (a) classifier: an UNSTABLE red reads `checks_failing` with a detail naming `mergeStateStatus=
#       UNSTABLE` and saying GitHub does not gate the merge on it; a BLOCKED red keeps the old
#       `a check concluded failure (BLOCKED)` detail and carries NO such token -- the field is the
#       whole difference;
#   (b) rank: the UNSTABLE detail ranks 1 (dispatch when a slot is free); BLOCKED / DIRTY / BEHIND /
#       empty / a bare call rank 0 (the gating shape, fail closed); conflict and address_review rank
#       0; unclaimed ranks 1; branch_without_pr ranks 2;
#   (c) journal: the UNSTABLE detail earns one `CHECKS-UNSTABLE` line; every other detail earns none;
#   (d) controls: one token in the classifier's UNSTABLE condition neutralises (a) back to the old
#       detail, and the same token removed from the rank arm drops the UNSTABLE rank to 0 -- proof the
#       legs measure the branch and not a fixture that forgets to classify.
#
# The classifier legs run the shipped triage.sh end to end over the claim fixture (the 520 family);
# the rank and journal legs call the two functions extracted out of the shipped factory.sh (the 006
# family), because the suite sources common.sh but never factory.sh -- it ends in `factory_body`.

cu596_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

# ---- the extraction. Two functions out of the shipped factory.sh, cut on the literal `fn() {`
# prefix and the column-0 closing brace (the 006 discipline: `index()` not a regex, and a guard that
# dies loudly when the cut reads nothing). The suite sources common.sh but not factory.sh, so these
# are the only way a leg can reach them.
cu596_arm=$work/arm596.sh
cu596_extract() {
	local fn n
	: >"$cu596_arm"
	for fn in factory_class_rank factory_checks_unstable_note; do
		awk -v pat="$fn() {" 'index($0, pat) == 1 { p = 1 } p { print } p && /^\}/ { exit }' \
			"$HERE/factory.sh" >>"$cu596_arm"
	done
	n=$(grep -c '() {' "$cu596_arm")
	[ "$n" -eq 2 ] || {
		cu596_say "extracted $n of 2 functions from factory.sh -- the leg would read nothing"
		return 1
	}
}
cu596_extract

# cu596_rank <class> [detail] -> the rank, from a subshell over the extracted arm. factory_class_rank
# is pure printf, so a subshell is all the isolation it needs.
cu596_rank() { ( # shellcheck disable=SC1090
	. "$cu596_arm"
	factory_class_rank "$@"
); }

# cu596_note <unit> <key> <detail> -> the journal line the note would write, empty when it writes none.
# `log_event` is stubbed to echo its argument: the note's whole effect is the one line it decides to
# journal, and the real log_event is common.sh's concern, already pinned by the suite.
cu596_note() { ( # shellcheck disable=SC1090
	. "$cu596_arm"
	log_event() { printf '%s\n' "$*"; }
	factory_checks_unstable_note "$@"
); }

# ---- (a) the classifier. The specimen is #58's own shape: approved, MERGEABLE, one concluded
# FAILURE, and the mergeStateStatus is the only field the two specimens differ in.
cu596_red_row() { # cu596_red_row <mergeStateStatus> [reviewDecision]
	printf '[{"number":98,"title":"An approved pull whose one red check does not gate the merge","body":"Refs #98.\\n","claims":[],"reviewDecision":"%s","mergeable":"MERGEABLE","mergeStateStatus":"%s","statusCheckRollup":[{"status":"COMPLETED","conclusion":"FAILURE"}]}]' \
		"${2:-APPROVED}" "$1"
}

cu596_unstable_classifier() {
	claim_reset
	claim_open "$(cu596_red_row UNSTABLE)"
	claim_rows >/dev/null
	claim_class_is 98 checks_failing || return 1
	claim_detail_has 98 'mergeStateStatus=UNSTABLE' || return 1
	claim_detail_has 98 'GitHub does not gate the merge on this red' || return 1
}
claim_leg 'red UNSTABLE reads as its own detail' cu596_unstable_classifier

cu596_blocked_classifier() {
	claim_reset
	claim_open "$(cu596_red_row BLOCKED)"
	claim_rows >/dev/null
	claim_class_is 98 checks_failing || return 1
	claim_detail_has 98 'a check concluded failure (BLOCKED)' || return 1
	# The token must be absent from the WHOLE row, not just the detail: a leak into another column is
	# a field-boundary bug worth failing on (the 520 discipline).
	claim_row_says_nothing_about 98 'mergeStateStatus=UNSTABLE' || return 1
}
claim_leg 'red BLOCKED keeps the gating detail' cu596_blocked_classifier

# ---- (b) the rank. Every shape the arm can read, and the bare call that must fail closed.
cu596_rank_unstable() {
	local got
	got=$(cu596_rank checks_failing 'a check concluded failure; mergeStateStatus=UNSTABLE -- GitHub does not gate the merge on this red (its blocking state is BLOCKED, DIRTY or BEHIND; decision=APPROVED)')
	[ "$got" = 1 ] || { cu596_say "the UNSTABLE detail ranked $got, want 1"; return 1; }
}
claim_leg 'rank: the non-gating red is below' cu596_rank_unstable

cu596_rank_gating() {
	local detail got
	for detail in \
		'a check concluded failure (BLOCKED)' \
		'a check concluded failure (DIRTY)' \
		'a check concluded failure (BEHIND)' \
		'' \
		'a check concluded failure; some other field entirely'; do
		got=$(cu596_rank checks_failing "$detail")
		if [ "$got" != 0 ]; then
			cu596_say "the gating/empty detail [$detail] ranked $got, want 0"
			return 1
		fi
	done
	# The bare call: no detail at all. It must read as the gating shape, the way the function has
	# always ranked a class it does not know -- fail closed, never open.
	got=$(cu596_rank checks_failing)
	[ "$got" = 0 ] || { cu596_say "the bare checks_failing call ranked $got, want 0"; return 1; }
}
claim_leg 'rank: gating reds and the bare call' cu596_rank_gating

cu596_rank_other_classes() {
	local got
	got=$(cu596_rank conflict); [ "$got" = 0 ] || { cu596_say "conflict ranked $got, want 0"; return 1; }
	got=$(cu596_rank address_review); [ "$got" = 0 ] || { cu596_say "address_review ranked $got, want 0"; return 1; }
	got=$(cu596_rank unclaimed); [ "$got" = 1 ] || { cu596_say "unclaimed ranked $got, want 1"; return 1; }
	got=$(cu596_rank branch_without_pr); [ "$got" = 2 ] || { cu596_say "branch_without_pr ranked $got, want 2"; return 1; }
}
claim_leg 'rank: the other workable classes' cu596_rank_other_classes

# ---- (c) the journal. The UNSTABLE detail earns the line; the gating detail earns nothing.
cu596_journal_unstable() {
	local line
	line=$(cu596_note pr 98 'a check concluded failure; mergeStateStatus=UNSTABLE -- GitHub does not gate the merge on this red (its blocking state is BLOCKED, DIRTY or BEHIND; decision=APPROVED)')
	[[ "$line" == CHECKS-UNSTABLE* ]] || { cu596_say "the UNSTABLE detail journalled [$line], want a CHECKS-UNSTABLE line"; return 1; }
	[[ "$line" == *'pr:98'* ]] || { cu596_say "the line does not name the row: $line"; return 1; }
	[[ "$line" == *'the merge gate is unchanged'* ]] || { cu596_say "the line does not say the gate stands: $line"; return 1; }
}
claim_leg 'journal: the non-gating red is named' cu596_journal_unstable

cu596_journal_gating_quiet() {
	local detail line
	for detail in \
		'a check concluded failure (BLOCKED)' \
		'a check concluded failure (DIRTY)' \
		''; do
		line=$(cu596_note pr 98 "$detail")
		if [ -n "$line" ]; then
			cu596_say "the gating/empty detail [$detail] journalled [$line], and it must not"
			return 1
		fi
	done
	# The other workable classes never carry the token, so the note is a no-op for them too.
	line=$(cu596_note issue 99 'an open issue nothing claims')
	[ -z "$line" ] || { cu596_say "an unclaimed issue journalled [$line], and it must not"; return 1; }
}
claim_leg 'journal: every other row is silent' cu596_journal_gating_quiet

# ---- (d) the controls. Each removes the one token its leg depends on and demands the verdict flip,
# so a green leg above cannot be a fixture that forgets to classify.
cu596_classifier_control() {
	claim_reset
	claim_mutate_triage "$work/mutant/triage-596.sh" '"UNSTABLE"' '"NEVER"' || return 1
	claim_script=$work/mutant/triage-596.sh
	claim_open "$(cu596_red_row UNSTABLE)"
	claim_rows >/dev/null
	# The mutant's UNSTABLE branch never fires, so the row falls to the old detail and loses the token.
	claim_class_is 98 checks_failing || return 1
	claim_detail_has 98 'a check concluded failure (UNSTABLE)' || return 1
	claim_row_says_nothing_about 98 'mergeStateStatus=UNSTABLE' || return 1
	# And the shipped classifier, the same row, still names the field.
	claim_script=''
	claim_reset
	claim_open "$(cu596_red_row UNSTABLE)"
	claim_rows >/dev/null
	claim_class_is 98 checks_failing || return 1
	claim_detail_has 98 'mergeStateStatus=UNSTABLE' || return 1
}
claim_leg 'control: the classifier branch differs' cu596_classifier_control

cu596_rank_control() {
	local m=$work/arm596-no-token.sh got
	if ! grep -qF 'mergeStateStatus=UNSTABLE' "$cu596_arm"; then
		cu596_say 'the extracted arm carries no token at all: the branch is gone from factory.sh, so'
		cu596_say 'this control has nothing to remove and the rank leg is unpinned'
		return 1
	fi
	sed 's/mergeStateStatus=UNSTABLE/mergeStateStatus=NEVER/g' "$cu596_arm" >"$m"
	if grep -qF 'mergeStateStatus=UNSTABLE' "$m"; then
		cu596_say 'the mutant still carries the token -- the sed landed nowhere'
		return 1
	fi
	[ "$(wc -l <"$m")" -eq "$(wc -l <"$cu596_arm")" ] ||
		{ cu596_say 'the mutant changed the line count: the sed removed more than the token'; return 1; }
	got=$( . "$m"; factory_class_rank checks_failing 'a check concluded failure; mergeStateStatus=UNSTABLE -- GitHub does not gate' )
	[ "$got" = 0 ] || { cu596_say "the mutant ranked the UNSTABLE detail $got, want 0 once the token is gone"; return 1; }
	got=$(cu596_rank checks_failing 'a check concluded failure; mergeStateStatus=UNSTABLE -- GitHub does not gate')
	[ "$got" = 1 ] || { cu596_say "the shipped arm ranked $got, want 1"; return 1; }
}
claim_leg 'control: the token is what ranks it 1' cu596_rank_control