# issue-139 -- the closed-PR disposition read fails closed (H-0510)

## What this branch delivered

- The fail-closed mark for #139. When the closed-PR disposition read fails -- `gh pr list
  --state closed` answering empty, or the jq scan refusing -- the classifier now prefixes every
  ordinary `branch_without_pr` row with `[disposition-unread]`, and the dispatch loop's fourth arm
  refuses the unit with a journaled `REFUSED branch:... the closed-PR disposition read failed this
  pass ... reported, not worked`. A row carrying the disposition or content mark keeps it: that
  refusal's own read did not fail. The mark travels with the row, so the first pass whose read
  succeeds re-dispatches everything -- fail-closed for the pass, never a permanent stall.
- The wiring, at the citation budget the merged logs allow: `FACTORY_DISPO_UNREAD_MARK` appended
  past the last anchor in `factory/common.sh` (#771 append-only ground); both refusal arms raising
  the same flag in `factory/triage.sh` (unread read and refused scan); the emit site marking the
  ordinary row and only it; the new arm in `factory/factory.sh`'s dispatch loop. `factory/triage.sh`
  and `factory/factory.sh` are net-zero inside their cited ranges -- comment compressions against
  the new lines, and the `factory/factory.sh:2855` anchor amended in place with H-0507's quoted
  fragment intact. `python3 scripts/check-decisions.py` rc=0 with the entry in, zero refused,
  pointer debt unmoved at 361.
- The leg `factory/selftest.d/606-disposition-scan.sh` inverted and extended: (a) now pins the
  three new wiring literals; (g) reads the refused read as failing closed on EVERY ordinary row --
  the five specimens included; a second leg plants a shape-trap payload -- a row whose `body` is a
  number, the fixture's door to the scan-refusal arm, because unparseable bytes never reach it:
  the fixture's gh shim refuses those first -- so the scan-refusal arm is
  pinned too; (i) is the control -- blinding the mark in a mutant takes the refusal back off, so
  the leg that pins this decision can go red.
- The decision entry `factory/DECISIONS/H-0510.md` (checkpoint `a50127faa`, taken before the
  first edit), recording what lost: H-0507's fail-open direction for the read-failure case, and
  the two measured re-dispatches of parental-lockout `issue-248` that paid for it. H-0507's entry
  is merged ground and is not edited.

## What this branch did not deliver

- The merge of the pull request: merging belongs to the supervisor and is denied to units.
- Deployment to the parental-lockout box: the fix reaches that box through the harness's own
  fast-forward path (`factory/harness-ff.sh`, the installed service's success arm and its
  `OnFailure=` companion), not through anything this branch does. Until then the box's sweep
  keeps failing in whatever direction its checkout says, and the measured loop stays paused only
  while the please-close-this pull requests sit open.
- A process-level pin of the dispatch refusal: the proc fixture's shim serves a planted `[]` for
  the closed read, so a failed-read proc leg would need a new plant. The DISPO arm itself ships
  with only the (a) text pin and the unread arm ships at the same level; the behavioural pins
  live on the triage side, where the fixture can fail the read.

## What is still owed

- Supervisor: merge the pull request when it is approved and clean, then confirm
  `install.sh --verify` still answers its rows and the harness fast-forward carries the branch to
  the boxes that run it.
- Operator, after deployment: watch one sweep pass on parental-lockout. A degraded read must now
  journal `REFUSED branch:issue-248 ... the closed-PR disposition read failed this pass` and
  dispatch nothing; a healthy read must keep marking issue-248 with its recorded verdict. The
  residual gap this branch leaves, stated plainly: during a degraded pass a TRULY stranded branch
  waits one pass instead of being dispatched -- that is the chosen direction, journaled per row,
  and the first healthy pass clears it.