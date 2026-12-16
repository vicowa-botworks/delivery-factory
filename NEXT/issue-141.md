# issue-141

## What this branch shipped

- The escalation record for issue 141: `factory/DECISIONS/H-0512.md`, checkpoint `751381a4c`
  taken before the judgement, `Chose: escalated`, `Awaiting:` naming the broker-verb decision
  and the direction-2 call.
- Two comments on issue 141 in H-0285's shape: the receipts (eight re-runnable measurements,
  the broker's seven-key issue read, the closed verb inventory, the byte-pinned GraphQL, the
  twice-refused comment path, the label-only park arm, the missing body-edit verb, the
  refused `--remove-label`, the inherited #566 consequence) and the standalone ask
  (`Question:` first line, three numbered options with costs, recommendation 1).
- The `question` label was applied through `factory/escalation-label.sh` and read back in
  the same breath: it reads back `question`.
- The branch is pushed so the record is durable outside the worktree. Deliberately NO pull
  request: an honest escalation ships none, and issue 143 measures that an open body naming
  an issue freezes it.

## What this branch did NOT ship

- No code. The durable fix -- a broker read path for issue comments -- is a verbs.json
  change on the broker, which is outside this repository and outside a unit's write; the
  shim's own refusal names it as the route ("a new verb is needed on the broker").
- No recipe change. Direction 2 (carry the ask/answer through a readable channel) changes
  the escalation recipe this repository settled twice (#313's ending, H-0250's name,
  H-0285's comment shape) and carries the loss the issue's own body flags; whether to
  adopt it is a human call, not a unit's.

## What is still owed

- The human decision on issue 141: the broker verb (option 1, recommended) and whether to
  adopt direction 2 at all. The ask comment names the answer channels that work today --
  a comment answer is readable by no actor, which is the defect itself: verdict in the
  issue body plus label removal, a close with the verdict, or a manual dispatch with the
  verdict in the prompt.
- Whoever lands a comment read path re-reads this issue against it: the issue body is the
  requirement list -- a durable read path, so an answer posted where the ask was posted is
  actually read.
- A false premise is measured but not corrected: `docs/factory.md` "the comment is what the
  next dispatched tick will read as the answer" is refuted by receipts 1-4. Correcting it
  belongs to the change that lands the read path (or to a human word); editing a cited file
  line-count-neutrally is its own discipline, and this entry's wave did not touch it.

## Constraints a stranger would break

- The broker verb is not a unit's write: the closed verb set is the tamper-resistance
  boundary, and the shim refuses every path not in its table by design. Do not "fix" 141 by
  widening `.opencode/opencode.jsonc` or the shim from a tick -- that is the security
  class, escalated here instead.
- Releasing the park on issue 141 is a GitHub web-UI operation on this box: `--remove-label`
  has no abox equivalent (measured, receipt 7), and removing the label WITHOUT the verdict in
  the issue body re-dispatches a tick that cannot see a comment answer -- the re-escalation
  loop the issue documents.
- This page is this wave's hand-off; a later wave on this issue appends a dated section or
  supersedes it in its own page, never rewrites the older belief away.

## 2026-12-16 wave: the supervisor-mandated pull request (supersedes the no-PR decision above)

- The stranded-branch sweep reported this branch `branch_without_pr` -- 2 files, 3 commits ahead
  of main, no open PR -- and directed an assessment against the gate, then a pull request either
  way: the supervisor counts no pull request as nothing delivered, and a branch dropped only in a
  local log is indistinguishable from one never attempted.
- Verdict: deliver, not drop. The record was re-measured live before the verdict, not taken from
  the sections above: issue 141 OPEN with the `question` label; `abox issue-view` still answering
  the same seven keys and no comments field; the broker inventory still carrying no
  comment-listing verb; PR #145 (open, unmerged) is retiring the issue-143 freeze the no-PR
  decision cited. The defect the issue reports is unchanged one day after the record was written.
- The branch merged current main (`730a9ab2a`, carrying #142/H-0513) with no conflict -- it adds
  two files main does not carry -- and the full gate ran on these exact bytes before the commit
  recording this section was taken; its verdict line is quoted on the pull request, not here, so
  these bytes and the gated bytes are the same bytes.
- H-0512's Effect section carries a dated superseding note: the no-PR decision is retired for
  delivery; the decision itself (escalate, ship no code) stands. Nothing was rewritten away.
- The pull request: head `issue-141`, base `main`, body `Refs #141` with no closing verb
  (`scripts/check-close-verb.py` run on the body before the PR was opened). Merging and the
  reviewer poke belong to the supervisor; this wave asked no reviewer.
- Still owed, unchanged from the sections above: the human decision on issue 141 (the broker verb,
  option 1, recommended, vs the direction-2 recipe change), and whoever lands a comment read path
  re-reads issue 141 against it -- the issue body is the requirement list.