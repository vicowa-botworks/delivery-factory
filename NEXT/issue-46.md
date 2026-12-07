# issue-46 — the activation refresh fetches the target clone too, and a unit may not claim about a ref it did not just read

## Delivered

- The mechanism: `factory/factory.sh` grows `factory_refresh_activation`, which the pass body calls
  in place of the old two-call guard — the harness tree, the harness's primary checkout when it is
  a different tree, and the target clone when it is a third one, each through the same
  `factory_refresh_origin`: bounded by `FACTORY_FETCH_TIMEOUT`, advisory, one `REFRESH` journal
  line naming its tree. On the ordinary single-repository box all three names are one directory and
  H-0075's count stays at one fetch. Decision `H-0469`, checkpoint `c90a36b5f`.
- The unit's half: `.opencode/skills/factory/SKILL.md` Step 1 now carries the rule that a claim
  about `origin/<ref>` requires a fetch of that ref in that clone in the same breath, and
  `docs/factory.md` extends the H-0075 fetch paragraph and the `FACTORY_FETCH_TIMEOUT` row to the
  third tree.
- The suite: `factory/selftest.d/594-refresh-activation-target.sh` pins the two-repository fixture
  leg (the target's `REFRESH` line and the unit tree's moved read of the sibling push), the
  arm-deleted control (the unit tree must stay blind without the arm), and the one-tree count
  control (exactly one refresh line where all three names are one tree);
  `pass_one_fetch_per_activation` counts the target call site ahead of the triage read. The family
  was first appended to the tail of `factory/selftest.sh` and moved to its leg file in a second
  commit on this branch per the #428 leg-file contract; the 118 decision-log pointers the move
  shifts are re-aimed in that same commit (check-decisions rc=0, `POINTER_DEBT` unmoved at 363).

## Still owed

- Merging is the supervisor's; this branch stops at the open pull request, per the unit rule.
- The two false public claims on parental-lockout #527 live in the target repository, outside this
  ticket's diff; the issue carries the correction trail and this branch changes nothing there.
- The issue's "not established here" items stay unmeasured: whether any merge decision was ever
  taken off a stale target ref (the merge path re-reads through the `gh` API), and whether the
  `REFRESH` line's `0 moved` count is the right currency for "the target is current" — the census
  the new leg pins counts journal lines per path, which the shipped line already supports.

## Constraints a stranger would break

- Do not append a new leg to the tail of `factory/selftest.sh`: the #428 contract puts new legs in
  `factory/selftest.d/<n>-<slug>.sh`, one file per family. The 594 file is sourced by the suite,
  never executed standalone, and inherits `$HERE`, `$work`, `$pass`/`$fail` and `claim_leg`.
- Do not "simplify" `factory_refresh_activation` by dropping the tree guards: the one-tree control
  pins that a single-tree box keeps journalling exactly one `REFRESH` line (H-0075's count), and
  the cadence leg pins the target call site ahead of the triage read.