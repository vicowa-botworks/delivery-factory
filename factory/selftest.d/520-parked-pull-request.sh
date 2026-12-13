# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 520-parked-pull-request.sh -- the marker a unit leaves on a PULL REQUEST is read, and it stops a
# tick without holding the merge.
#
# #313 ended an escalating unit one way for both artifacts: comment, apply
# `$FACTORY_ESCALATION_LABEL`, stop. Only the issue half was ever classified -- `is_parked()` is
# aimed at an issue number and `gh pr list` did not even fetch `labels` -- so a pull request parked
# by its own unit stayed workable and kept buying ceilings.
#
# The measured cost is parental-lockout #527 on 29 Nov. The unit posted its receipts and its
# question at 20:24:08Z, wrote the marker with `gh issue edit` and read it back with
# `gh pr view --json labels`; `factory/log/supervisor.log` then carries `NEXT checks_failing 527
# age=1200s` at 20:37:31Z -- a second tick at a red `verify` whose whole cause the escalation IS
# (the CI step fetches a tzdata pair Ubuntu has removed: 404 on both halves at both pool hosts,
# re-measured that evening). No tick may re-cut a pinned digest, so the dispatch could only
# re-measure what was already on the artifact, in a tree cut from the wrong repository
# (delivery-factory #16). Re-cut #527 by hand and the queue dispatches it a third time; that is
# what these legs refuse.
#
# The polarities, each one a claim the shipped arm must answer on its own:
#   (a) marker + red checks -> `parked`, and the row names the marker it read and says the merge is
#       unaffected;
#   (b) no marker + red checks -> `checks_failing`: the marker is the whole difference;
#   (c) a change request filed against the CURRENT head -> `checks_failing` under the same marker, and
#       one filed against an older head -> still `parked`: a reviewer speaking outranks a marker a
#       unit wrote for itself, an answered review does not;
#   (d) marker + approved + clean + green -> `merge_now`: the park stops the tick, never the
#       delivery, so a forgotten marker must not hold a mergeable pull request out of the trunk;
#   (e) the control: one token in the park condition, and (a) comes back as work.
#
# A sixth polarity was here and is gone: "a payload that carried no `labels` key". It could not be
# planted, because `gh` refuses an unknown `--json` field rather than answering a short row -- the
# `del(.labels)` plant produced `Unknown JSON field: "labels"` and a dead pass, not a quiet column --
# and the shipped arm it tested was therefore an arm that could not fire. `[]` is the reachable shape
# beside names, and it reads as no marker: leg (b) is that reading with the marker absent.

park_pr_label=$(bash "$HERE/escalation-label.sh") || park_pr_label=''
if [ -z "$park_pr_label" ]; then
	fail=$((fail + 1))
	printf '  FAIL  %-40s the reader printed nothing, so no leg below can plant\n' \
		'the escalation label exists to plant'
	printf '          a marker and every class below would be an accident.\n'
fi

# The specimen is #527's own shape as GitHub reported it: MERGEABLE, UNSTABLE, one concluded check
# failure. `claim_open` passes `labels` through, so the marker is a plant a leg makes -- and it is a
# plant of OBJECTS, because that is what `.labels` answers (`[{"name": "question"}]`, the shape
# `gh pr view --json labels` prints). Bare strings there do not buy a short column: `map(.name)`
# refuses in triage.sh's projection and the pass dies with `could not read the pull-request payload`,
# so every leg below reports "no row" and the one leg that plants no marker is the only green in the
# file. Measured 29 Nov on the first cut of these legs.
park_pr_row() { # park_pr_row <extra-jq-fragments>
	printf '[{"number":527,"title":"The marker on a pull request was never read","body":"Refs #527.\\n","claims":[],"labels":[{"name":"%s"}],"mergeStateStatus":"UNSTABLE","statusCheckRollup":[{"status":"COMPLETED","conclusion":"FAILURE"}]%s}]' \
		"$park_pr_label" "${1:-}"
}
# The specimen's own precondition, checked before any classifier reads it. A plant that lost the marker
# would make leg (a) a pass about nothing, which is the trap #511's control exists for in the other
# file: the row has to be known to carry the name before "the classifier saw it" can mean anything.
park_pr_specimen_has_marker() {
	printf '%s' "$(park_pr_row)" |
		jq -e --arg l "$park_pr_label" 'length == 1 and ([.[] | .labels[]?.name] | index($l) != null)' \
			>/dev/null
}

park_pr_detail_want=$(printf 'labelled `%s` with its checks red: a human owes this one a decision, so nothing is dispatched' \
	"$park_pr_label")

claim_leg 'the specimen carries the marker it claims' park_pr_specimen_has_marker
claim_reset
claim_open "$(park_pr_row)"
claim_rows >/dev/null
claim_leg 'the marker a unit leaves on a PR is a class' claim_class_is 527 parked
claim_leg '…and the row names the marker it read' claim_detail_has 527 "$park_pr_detail_want"
claim_leg '…and says the merge is not what is held' claim_detail_has 527 'the merge decision is unaffected'

claim_reset
claim_open "$(printf '[{"number":527,"title":"The same red, unmarked","body":"Refs #527.\\n","claims":[],"mergeStateStatus":"UNSTABLE","statusCheckRollup":[{"status":"COMPLETED","conclusion":"FAILURE"}]}]')"
claim_rows >/dev/null
claim_leg 'the same red without the marker is work' claim_class_is 527 checks_failing

# (c) Both sides of the comparison, because one of them alone cannot tell "a reviewer is waiting"
# from "the head commit already answered". `claim_reviews` is one payload for every pull request and
# the fixture's head oid is 0000000, so the two plants straddle it: one filed against it, one not.
claim_reset
claim_open "$(park_pr_row)"
claim_reviews '[{"state":"CHANGES_REQUESTED","submitted_at":"2026-11-09T00:00:00Z","user":{"login":"areviewer"},"body":"Move the tz fetch behind the digest gate and re-adjudicate the candidate days in the same change, or the green fetch only relocates the red.","commit_id":"0000000"}]'
claim_rows >/dev/null
claim_leg 'a reviewer waiting outranks a unit'"'"'s own marker' claim_class_is 527 checks_failing

claim_reset
claim_open "$(park_pr_row)"
claim_reviews '[{"state":"CHANGES_REQUESTED","submitted_at":"2026-11-07T00:00:00Z","user":{"login":"areviewer"},"body":"Move the tz fetch behind the digest gate and re-adjudicate the candidate days in the same change.","commit_id":"1111111"}]'
claim_rows >/dev/null
claim_leg '…while an answered review leaves the park standing' claim_class_is 527 parked

# (d) The half the class must never grow. An escalated pull request whose checks later go green and
# whose approval still stands is `merge_now`, and the supervisor re-reads all four fields at the
# merge; a park that swallowed this row would let one forgotten label hold reviewed work out of the
# trunk, which is the invisible-delivery failure this harness has been written against all along.
claim_reset
claim_open "$(park_pr_row ',"reviewDecision":"APPROVED","mergeStateStatus":"CLEAN","statusCheckRollup":[{"status":"COMPLETED","conclusion":"SUCCESS"}]')"
claim_rows >/dev/null
claim_leg 'a marker never holds a mergeable pull request' claim_class_is 527 merge_now

# (e) The control. Without it, (a) could be the fixture forgetting to classify rather than the arm
# firing: one token neutralises the marker and the row must come back as the work it was. The anchor is
# a quoted comparison, not the bracketed test: `claim_mutate_triage` hands the anchor to `sed` as a BRE,
# where `[ "$x" = "1" ]` is a bracket expression matching ONE character, so it "lands" on the first
# character of the line, leaves the shipped text standing, and the helper's own second guard refuses it
# -- measured 29 Nov, and the reason this anchor names no brackets.
claim_leg 'the plant lands on the park condition, once' claim_mutate_triage \
	"$work/mutant/triage-pr-park.sh" '"$pr_park_marker" = "1"' '"$pr_park_marker" = "9"'
claim_script=$work/mutant/triage-pr-park.sh
claim_open "$(park_pr_row)"
claim_rows >/dev/null
claim_leg '…and the mutant is alive, not merely guilty' claim_class_is 527 checks_failing
claim_script=''
claim_open "$(park_pr_row)"
claim_rows >/dev/null
claim_leg '…while the shipped classifier parks it' claim_class_is 527 parked
claim_reset
