# agent/restore-113-checkpoints -- PR #138's conflict resolution (H-0509)

## What this branch delivered

- The base-sync merge of `origin/main` (`6fb926b08`, PR #137) into the branch, resolving all three
  conflicts -- `factory/watchlist.sh` (add/add), `factory/DECISIONS/H-0487.md` (add/add),
  `factory/common.sh` (content) -- to main's side, each resolved file verified byte-identical to
  `origin/main`'s blob (`git hash-object`), and the whole resolved tree measured equal to
  `origin/main`'s tree `b3888ab38` before this entry and this page were added.
- Both intents kept, as the supervisor's directive required: main's delivered evolution survives
  untouched (no revert of H-0488/H-0489, no resurrection of the #369 newline-cut citation the gate
  refuses), and the branch's carrier role is preserved by the merge itself -- `871f46391` (cited by
  `factory/DECISIONS/H-0487.md`) and `e9ac118df` (cited by `factory/DECISIONS/H-0488.md`) become
  ancestors of the branch, hence of main when the supervisor merges PR #138.
- The decision entry `factory/DECISIONS/H-0509.md` (checkpoint `201768e76`, taken before the merge)
  and the gate re-measurement, quoted in the PR comment of record
  (https://github.com/vicowa-botworks/delivery-factory/pull/138#issuecomment-7665661941 -- the
  broker on this box carries no PR-body-edit verb, so the PR body still reads as the earlier unit
  wrote it and the comment is the update of record).

## What this branch did not deliver

- The merge of PR #138 itself: merging belongs to the supervisor and is denied to units. Until the
  supervisor merges, the two checkpoint commits are reachable from the branch ref and this merge
  commit, but NOT from main.
- Any change to the branch's tree beyond the resolution: the branch contributes nothing to the tree
  (its content is fully subsumed by main's supersets); the only added files are the H-0509 entry and
  this page.

## What is still owed

- The supervisor's disposition of PR #138: merge (which lands the two checkpoints in main's
  ancestry, the outcome the resolution was built for) or drop (which must first give `871f46391` and
  `e9ac118df` another remote carrier -- tagging is not a unit verb -- before the branch is deleted).
  The earlier unit's "drop, do not merge" verdict stands on the PR body, which no unit can rewrite
  on this box -- the broker carries no body-edit verb, so the update of record is the PR comment
  linked above -- and the disposition itself remains the supervisor's call.
- Nothing else: the full gate ran green at every pushed head, and its last line is quoted in the
  PR comment of record and in the follow-up comment at the final head.

## Constraints a stranger would break

- Do not delete `agent/restore-113-checkpoints` (local or origin) before PR #138 is merged or the
  two checkpoint shas have another carrier: main's frozen H-0487/H-0488 entries cite them and the
  decision gate checks their existence in the object store.
- Do not "restore" the branch's pre-fix `factory/watchlist.sh` (99 lines) or `factory/DECISIONS/H-0487.md`
  over main's versions: they are the superseded twins, and the H-0487 copy carries the #369
  citation defect the gate refuses.