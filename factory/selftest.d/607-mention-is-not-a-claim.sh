# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154,SC2317,SC2329
# 607-mention-is-not-a-claim.sh -- a `Refs #N` in an open body claims nothing: the issue keeps its
# row and its tick, and only a closing reference or the issue's own work-branch head claims it (#143).
#
# #143 measured the deadlock on parental-lockout: issue #566 was claimed ONLY by #569's body line
# `Refs #566`, and #569 is a docs-only escalation receipt -- its own body says "It delivers nothing
# and settles nothing" -- stacked on #567 and parked. The claim guard could not tell a pull request
# that delivers an issue from one that merely references it, so the receipt froze #566 permanently:
# the issue could not dispatch (it read as claimed), #569 could not merge or release its park, and
# the decision a human settled could not be acted on. The open channel read bodies, and every `Refs
# #N` in one was a claim.
#
# The fix: an open pull request claims an issue through GitHub's own closing reference, or through
# standing on the issue's work branch `issue-<N>` -- the one branch shape this repository's
# dispatcher cuts for an issue unit -- and never through a sentence in its body. A body names what a
# pull request discusses; the closing reference and the branch a dispatcher names after the issue it
# works for say what a pull request delivers. The merged channel still reads bodies, because a claim
# there is evidence about work that already landed, so #1256's umbrella form survives where it was
# always meant to.
#
# The polarities, each run over the claim fixture (the 520 family) end to end through the shipped
# triage.sh:
#   (a) the receipt: a pull request on a non-issue head whose body says `Refs #212` claims nothing,
#       so #212 keeps its `unclaimed` row -- the deadlock broken;
#   (b) the control that makes (a) a measurement and not a fixture that claims nothing at all: the
#       SAME receipt given a closing reference on #212 claims it, and #212 loses its row;
#   (c) the work branch: a pull request standing on `issue-212` claims #212 through its head alone,
#       body and closing reference aside.
ck143_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

# The receipt PR #143 measured, on the fixture's numbers: a non-issue head (the dispatcher never cuts
# an `agent/…` branch for an issue), a body that says `Refs #212` and says out loud that it delivers
# nothing, and the closing-reference list the leg varies -- empty in (a), holding #212 in (b).
ck143_receipt() { # ck143_receipt <closing-refs JSON>
	printf '[{"number":270,"title":"receipt: the decision a human settled","body":"Refs #212.\\n\\nIt delivers nothing and settles nothing.\\n","claims":%s,"headRefName":"agent/checks-failing-212"}]' "$1"
}

ck143_mention_does_not_freeze() {
	claim_reset
	claim_open "$(ck143_receipt '[]')"
	claim_rows >/dev/null
	claim_class_is 212 unclaimed || {
		ck143_say 'the receipt froze #212: a `Refs #212` in its body claimed the issue, so #143 is deadlocked again'
		return 1
	}
}
claim_leg 'a receipt that only mentions stays on the queue' ck143_mention_does_not_freeze

ck143_closing_reference_claims() {
	claim_reset
	claim_open "$(ck143_receipt '[212]')"
	claim_rows >/dev/null
	claim_no_row 212 || {
		ck143_say 'the same receipt with a closing reference on #212 did not claim it -- the control pair (a)/(b) has lost its difference'
		return 1
	}
}
claim_leg '…and the closing reference is still a claim' ck143_closing_reference_claims

ck143_work_branch_claims() {
	claim_reset
	claim_open '[{"number":271,"title":"fix(capture): the artifacts of one run reproduce","body":"fixes the capture rig.\\n","claims":[],"headRefName":"issue-212"}]'
	claim_rows >/dev/null
	claim_no_row 212 || {
		ck143_say 'a pull request standing on issue-212 did not claim #212 through its head'
		return 1
	}
}
claim_leg 'the work-branch head claims its issue' ck143_work_branch_claims
