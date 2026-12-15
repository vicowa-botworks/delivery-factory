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