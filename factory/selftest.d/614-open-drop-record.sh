# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154,SC1090,SC1091,SC2317,SC2329
# 614-open-drop-record.sh -- an open drop record parks instead of dispatching, and a conflicting
# row's empty rollup stops reading as a pass (#165; #617 measured 21 ticks and 16h on one record).
#
# Three gaps, one fixture family. The conflict arm read a drop record's empty statusCheckRollup as
# `checks pass` and dispatched a resolution tick at a pull request whose title says it should be
# dropped; the classifier read titles but not bodies, so a verdict recorded only in a body still
# dispatched; and nothing executed a verdict recorded in a review. The fix parks a record whose
# title OR body carries the shared FACTORY_DROP_VOCAB before any other arm can classify it, says
# `checks none run` on a conflicting row whose rollup is empty, and hands the conflict id_line the
# instruction to execute a review-recorded verdict instead of resolving (#617's 21 ticks were the
# cost of comment-and-wait).
#
# The legs run the shipped triage.sh against the claim fixture -- the family that carries the #430
# mergeability legs -- so the classes arrive the way a real one does: out of triage's own
# classification, not out of a stub. The controls are the issue's: a vocabulary-free conflicting row
# still conflicts, a draft drop record stays a draft (the draft arm runs first, and the #285-shape
# fixture in the claim section depends on that order), a refused or garbage body read degrades to
# the title arm instead of freezing the queue, and a blind copy of the arm loses both parks -- which
# is what proves the vocabulary, not the fixture, decides.
d165_say() { printf '            %s\n' "$*" >&2; }

d165_plant() { # the five specimens, all of them open pull requests
	claim_open '[
	{"number":901,"title":"drop record: the capture rig experiment -- should be dropped","body":"Refs #165.\n","claims":[],"mergeable":"CONFLICTING","mergeStateStatus":"DIRTY"},
	{"number":902,"title":"the capture rig, second attempt","body":"Reviewer verdict recorded here: close without merging.\n","claims":[],"mergeable":"CONFLICTING","mergeStateStatus":"DIRTY"},
	{"number":903,"title":"the capture rig, third attempt","body":"Plain work, no verdict recorded.\n","claims":[],"mergeable":"CONFLICTING","mergeStateStatus":"DIRTY"},
	{"number":904,"title":"do not merge: the backup-tip record","body":"A tombstone that looks approved and clean.\n","claims":[],"reviewDecision":"APPROVED"},
	{"number":905,"title":"the record with red checks","body":"Conflicting and red.\n","claims":[],"mergeable":"CONFLICTING","mergeStateStatus":"DIRTY","statusCheckRollup":[{"status":"COMPLETED","conclusion":"FAILURE"}]}
]'
}

# ---------------------------------------------------------------- the arms, as the queue reads them
d165_plant
claim_rows >/dev/null
claim_leg 'an open drop record parks, title arm' claim_class_is 901 parked
claim_leg '…and the park names the disposition mark' claim_detail_starts_with 901 '[disposition:PR#901]'
claim_leg '…and the detail names the record' claim_detail_has 901 'open drop record'
claim_leg '…and a body-only verdict parks too' claim_class_is 902 parked
claim_leg 'the conflict control still conflicts' claim_class_is 903 conflict
claim_leg '…and its empty rollup reads none run' claim_detail_has 903 'checks none run'
claim_leg '…never a pass' claim_row_says_nothing_about 903 'checks pass'
claim_leg 'a tombstone parks even approved+clean' claim_class_is 904 parked
claim_leg 'the red-rollup row still says fail' claim_detail_has 905 'checks fail'
claim_leg '…and the note stays with the empty rollup' claim_row_says_nothing_about 905 'none run'

# The draft arm runs first, and that order is load-bearing elsewhere: the #285-shape fixture in the
# claim section plants a draft whose title ends `do not merge` and reads its class as `draft`. The
# drop arm below the draft check must not steal it -- a draft is reported as a draft, a tombstone is
# not yet a record anyone can close.
claim_open '[
	{"number":906,"title":"do not merge: the record of a drop","body":"","claims":[],"isDraft":true},
	{"number":901,"title":"drop record: the capture rig experiment -- should be dropped","body":"","claims":[],"mergeable":"CONFLICTING","mergeStateStatus":"DIRTY"}
]'
claim_rows >/dev/null
claim_leg 'a draft drop record stays draft' claim_class_is 906 draft
claim_leg '…while the non-draft twin still parks' claim_class_is 901 parked

# ---------------------------------------------------------------- the fail-open envelope (#165's own words: degradation, not the #139 silent absence)
# A refused read costs one pass of body diversion and says so; the title arm still fires, and the
# body-only specimen degrades to the class it would have had -- visible, bounded, and loud on the
# way down. The knob is the shim's own failure injection, the shape CLAIM_MERGED_FAIL already is.
d165_plant
CLAIM_OPEN_BODY_FAIL=6
claim_rows >/dev/null
claim_leg 'a refused body read says so, once' claim_err_has 'open-pull-request body read failed'
claim_leg '…and the title arm still parks' claim_class_is 901 parked
claim_leg '…while the body verdict degrades' claim_class_is 902 conflict
CLAIM_OPEN_BODY_FAIL=''
claim_rows >/dev/null
claim_leg 'the shipped read restores the park' claim_class_is 902 parked

# A read that answers with prose while exiting 0 is the shape the merged branch's own comment
# measured (a 502 with a body). The body diversion is lost the same way and the loss is quiet --
# the title arm is what still fires, and the row says nothing false about it. The knob is the
# shim's own, the shape CLAIM_MERGED_GARBAGE already is: the payload file stays valid, because a
# file that is not JSON is a refused read -- the knob above -- not this one.
CLAIM_OPEN_BODY_GARBAGE=1
claim_rows >/dev/null
claim_leg 'a garbage body payload degrades quietly' claim_class_is 902 conflict
claim_leg '…while the title arm still parks' claim_class_is 901 parked
claim_leg '…and nothing is said on stderr' claim_err_says_nothing 'body read failed'
CLAIM_OPEN_BODY_GARBAGE=''
claim_rows >/dev/null
claim_leg '…and the clean read parks it again' claim_class_is 902 parked

# ---------------------------------------------------------------- the control: the vocabulary decides, not the fixture
# One edit blinds the arm -- the title grep and the body match both fall with it -- and the two
# specimens lose their park to the class the conflict arm would have given them. The shipped copy
# runs beside it, so the FAIL above cannot be the mutant directory being broken rather than the
# vocabulary being load-bearing.
mkdir -p "$work/mutant"
cp "$HERE/common.sh" "$work/mutant/common.sh"
cp "$HERE/watchlist.sh" "$work/mutant/watchlist.sh"
d165_plant
claim_leg 'the arm blinds in one edit' dpn_mut "$HERE/triage.sh" \
	'grep -qiE "$FACTORY_DROP_VOCAB"' '	if false; then' "$work/mutant/triage.sh"
claim_script=$work/mutant/triage.sh
claim_rows >/dev/null
claim_leg 'control: the blind copy loses the park' claim_class_is 901 conflict
claim_leg '…and the body twin with it' claim_class_is 902 conflict
claim_script=''
claim_rows >/dev/null
claim_leg '…while the shipped copy still parks' claim_class_is 901 parked

# ---------------------------------------------------------------- the wiring, as text
# One definition, every reader: the constant lives in common.sh and the three reads -- the body
# match, the title match, the disposition scan -- all consume it, so a future edit cannot fork the
# vocabulary and leave one arm reading a narrower dialect than the record shape it judges.
d165_vocab_shared() {
	[ "$(grep -c '^FACTORY_DROP_VOCAB=' "$HERE/common.sh")" = 1 ] &&
		grep -qF -- '--arg v "$FACTORY_DROP_VOCAB"' "$HERE/triage.sh" &&
		grep -qF 'grep -qiE "$FACTORY_DROP_VOCAB"' "$HERE/triage.sh"
}
claim_leg 'one vocabulary, shared by every reader' d165_vocab_shared

# And the conflict id_line carries the execution instruction: the review-recorded verdict is the one
# shape the classifier cannot read, so the tick dispatched at a conflicting row is told to close on
# the review's words instead of resolving -- the sentence #617's comment-and-wait lacked.
d165_id_line_executes() {
	grep -qF 'abox pr-close --repo $FACTORY_REPO' "$HERE/factory.sh" &&
		grep -qF 'Do not comment one more refusal' "$HERE/factory.sh"
}
claim_leg 'the conflict id_line executes the verdict' d165_id_line_executes

claim_reset