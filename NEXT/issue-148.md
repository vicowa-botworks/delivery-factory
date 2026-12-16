# conflict:150 -- the conflict-resolution wave on branch issue-148 (PR #150)

The wave dispatched 2026-12-16T19:33Z as unit conflict:150: clear PR #150's merge conflict
against main, keeping both intents. The branch's previous wave (the issue #148 phase-marker
mechanism, PR #150's head) never wrote a page here; this is the first, and it names the unit
that wrote it so a later wave can read the staleness.

## What this wave shipped

- The base-sync merge of origin/main (923496ed3, PR #147) into issue-148 as merge commit
  370c2da36 on top of checkpoint 0a451092b -- the only door this repository leaves: squash and
  rebase merges are banned, force-push is denied, history is never rewritten.
- The one content conflict kept both ways: the factory skill's two EOF-appended sections,
  trunk's comment-thread section (#141) first and this branch's phase-marker section (#148)
  second, each byte-identical to its parent's append (diff-verified before staging).
  docs/factory.md, NEXT/issue-141.md and H-0515.md took the auto-merge's result.
- The decision entry H-0517 (factory/DECISIONS/H-0517.md), committed in the same commit as
  the merge it decides.
- The gate re-measured on the exact bytes that were pushed: `scripts/check-decisions.py`
  (569 entries, 0 refused, debt 361 held) and the full `make verify` -- the verdict is quoted
  in the PR comment and the hand-off, not here, so this page does not age into a stale claim.

## What this wave did not ship

- No merge of PR #150 itself -- merging belongs to the supervisor, and the unit is denied it.
- No reviewer request: the poke is the supervisor's component, and this unit has no verb for it.
- No phase markers for the recon reads that happened before this process emitted its first
  marker, and no `decision start`: the decision span opened before the first marker of this
  process, so the reporter counts the decision end as one stray. Markers were not backfilled
  with typed epochs -- the mechanism's own rule.

## What is still owed

- PR #150's review: at dispatch it read REVIEW_REQUIRED with no reviews; the push updates the
  head, and the supervisor's sweep and review poke own the next move.
- #149 -- the supervisor's TICK-PHASES journal line, filed by the previous wave, untouched here.
- The phase-marker mechanism has never been read back from a full dispatched tick's transcript
  end to end; this wave's own transcript is its first partial witness (the supervisor can run
  `factory/phase-report.sh --line conflict:150 <transcript>`).

## Constraints a stranger would break

- The two trailing sections of .opencode/skills/factory/SKILL.md are append-only landing
  history: later sections append after them; do not re-order the #141 and #148 sections.
- Merge commit 370c2da36 is the resolution record; the rollback target for the resolution
  alone is checkpoint 0a451092b, and reverting the merge would re-conflict the branch with main.
- The claim file for this tree (`FACTORY_TICK_CLAIM` in the dispatch env) belongs to the
  supervisor's dispatch; do not delete it while its holder pid is live.