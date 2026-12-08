# conflict:108 -- PR #108's base-sync on h-containment, 8 Dec 2026

This page is the h-containment wave's hand-off. The branch's feature delivery is PR #108
(H-0479: tick-ceiling containment -- the marker reaper, the pass-start dead-letter sweep, the
capped solo lint); this wave added the base-sync of `origin/main` onto the branch and nothing
else.

## What this wave shipped

- The merge of `origin/main` (`ba9b11bd0`, carrying PR #103 and #107) into `h-containment`,
  commit `f533659b3`: twelve conflicted decision logs, every hunk a coordinate-digit war between
  the two sides' re-aims of the same lines, resolved per-citation from the merged tree -- eighty
  anchored citations re-pointed, digits only, every anchor located and asserted to sit at exactly
  one line before the digit moved. `factory/DECISIONS/H-0483.md` carries the decision.
- The measurements behind the resolution, all run rather than asserted: both cheap orders run as
  mutants and refused by the gate (`--ours` on the twelve logs: rc 1, 39 refused citations;
  `--theirs`: rc 1, 32; the restored per-citation re-point: rc 0, 0 refused, debt held at 361);
  a zero-loss census over every path either parent touched (37 ours-only and 70 main-only paths
  byte-identical to the side that moved them, 30 both-side paths with every added line contained
  digits-folded, rc 0); the decision gate at the merge commit (535 entries, 1559 citations, 361
  debts, 0 refused); and the full gate at the merge commit: `make verify` green end to end, `bash factory/selftest.sh` answering 1231 passed, 0 failed, 0 unknown.

## What is still owed

- Re-review, and nobody has been re-asked yet: hermesvicowa's APPROVED was filed at `eec8efcea`,
  and the sync push moves the head off that commit, which spends the approval -- the row reads
  DISMISSED and `mergeStateStatus` stays BLOCKED until a reviewer is asked again. The re-ask is
  the supervisor's poke, not this unit's; read the review state back from the API before
  trusting any claim about it.
- The merge stays the supervisor's action. This unit stopped at the updated pull request, as the
  factory skill requires.

## Constraints a stranger would break

- Two leg files now carry the `597-` prefix (`597-next-page-shape.sh` from main,
  `597-reap-leftovers.sh` from this branch). The leg runner sources every `*.sh` under
  `factory/selftest.d/` in byte order with no uniqueness check on the numeric prefix -- the
  collision is real and harmless; do not "fix" it by renaming, because renaming moves the run
  order and edits another unit's file.
- A loud SKIP from the capped solo lint is the design (H-0479): the cap exists because the
  uncapped lint thrashed this box to a 4.8 GB D-state and full swap on 7 Dec.
  `SHELLCHECK_REQUIRED=1` turns the skip into a failure; do not remove the cgroup cap to make a
  lint "pass".
- The decision log is one file per entry under `factory/DECISIONS/`; never append to a monolith,
  and take ids from `factory/next-decision-id.sh`, never by eye.
- Do not re-run `git merge origin/main` on this branch because it "looks conflicted" in some old
  report: the sync is done at `f533659b3`. If main has moved again since, sync again with the
  same per-citation rule -- a fresh checkpoint first, and the allocator re-read immediately
  before the entry.
