# issue-165 — the open drop record parks: the verdict is already recorded, so the queue reports it instead of working it

## What this branch shipped

- The park arm (`factory/triage.sh`), at effect commit (see the branch's feat commit): an open pull
  request whose TITLE or BODY carries the shared `FACTORY_DROP_VOCAB` is emitted as `parked` before
  any other arm can classify it -- reported, not worked, the same shape the #313 escalation park
  already had -- with `$FACTORY_DISPO_MARK` on the detail naming the record. The arm sits below the
  draft arm (a draft stays a draft; the #285-shape fixture depends on that order) and above the
  mergeability and review arms, so a tombstone that looks approved+clean parks instead of reaching
  the merge path.
- The open-body read behind it fails open with one sentence: a refused read costs one pass of body
  diversion while the title arm still fires -- degradation, not the #139 silent absence. The
  vocabulary is one definition in `factory/common.sh` consumed by the body match, the title arm, and
  the disposition scan, so no arm reads a narrower dialect than the record shape it judges.
- The conflicting row's empty rollup no longer reads as a pass: `checks none run -- a conflicting
  branch never runs CI, so the empty rollup is not a pass`. The false premise was in `$JQ_CHECKS`
  itself (`jq -rn "$JQ_CHECKS" <<< '[]'` answers `pass`); the repair is the arm's own note, because
  changing the checks program would change every class that reads it.
- The conflict id_line (`factory/factory.sh`) now executes a review-recorded verdict instead of
  waiting on it: the tick dispatched at a conflicting row is told to name the verdict, record the
  execution with `abox pr-comment`, and carry it out with `abox pr-close` -- the sentence #617's
  21 ticks and 16h lacked. A review-only verdict is the one shape the classifier cannot read, so
  the execution rides the dispatch the conflict arm already makes.
- `factory/DECISIONS/H-0527.md` in the same commit: the choice with what lost. The dispatched
  `drop_record` class (the prior tick's `stash@{1}`) -- a purposeful close tick per tombstone, a new
  dispatchable class in the rank/body/dispatch loop, and a misread live PR gets a unit told to close
  it -- lost to parking, which errs toward locking a record out until a person reads the row.
  Checkpoint `37c099dd0`. The adopted state is the second supervisor quarantine -- stash
  `edab4779e`, the measured superset of `e97716961` (the delta is the usage-text hunk in
  `factory/triage.sh` and the shim knob in `factory/selftest.sh`); both are mirrored in at-risk.
  The adoption is net-zero against the citation map: 72 insertions, 72 deletions across the five
  files the stash touched, plus the 614 leg and the entry itself.
- The selftest leg `factory/selftest.d/614-open-drop-record.sh`: the title arm, the body arm, the
  conflict control's `checks none run` detail, the draft ordering, the refused-read note and the
  garbage-payload degradation, the blind-copy control that loses both parks, and the shared
  vocabulary's one-definition shape. The shim gains the `CLAIM_OPEN_BODY_FAIL` knob the refuse-read
  leg runs through, net-zero in `factory/selftest.sh` against its citation map.
- Gate: `make verify` exit 0 at the docs head -- last line `factory/selftest.sh: 1371 passed, 0
  failed, 0 unknown`; `check-decisions` 361 owed / 0 refused.

## What is still owed

- Nothing from this unit. The ticket's three gaps -- the conflict arm dispatching open drop records,
  nothing executing the close-without-merging verdict, the disposition scan reading only the body --
  are all delivered.
- Deliberately not done, named so it is not re-filed silently: the `$JQ_CHECKS` "empty rollup is a
  pass" answer itself is unchanged, because every class reads it and the conflict arm's note is the
  bounded repair. A future unit that wants the checks program to answer `unknown` on an empty rollup
  owes legs for every class that reads it.
- The disposition scan's vocabulary is now the shared one, but the scan still reads CLOSED pull
  requests' bodies; an open record's verdict is executed by the conflict arm, not by the scan.

## Constraints a stranger would break

- The park arm is BELOW the draft arm and ABOVE the mergeability/review arms. Moving it above the
  draft arm steals the #285-shape draft fixture; moving it below the mergeability arms lets a
  tombstone read as `mergeability_pending` or worse.
- The vocabulary is one definition (`FACTORY_DROP_VOCAB` in `factory/common.sh`). A second copy in
  any reader is the #165 dialect drift this entry refuses; the 614 leg's last wiring leg pins it.
- The open-body read is fail-open by design: a refused read degrades to the title arm with one
  sentence on stderr. Making it fail-closed freezes the queue on one bad read -- the #139 shape.
- The conflict id_line's execution instruction is the anti-wait sentence: comment-and-wait is what
  cost 21 ticks. Do not replace the pr-close instruction with a refusal template.