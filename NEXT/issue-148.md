# conflict:150 -- the conflict-resolution wave on branch issue-148 (PR #150)

The wave dispatched 2026-12-16T19:33Z as unit conflict:150: clear PR #150's merge conflict
against main, keeping both intents. During the wave the reviewer's review landed
(CHANGES_REQUESTED at head dcbe260, two points); both points are addressed before the push.
The branch's previous wave (the issue #148 phase-marker mechanism, PR #150's head) never wrote
a page here; this is the first, and it names the unit that wrote it so a later wave can read
the staleness.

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
- The review-response commit 700c6c79e (checkpoint d9c3a3c33, decision H-0518,
  factory/DECISIONS/H-0518.md): the phase emitter validates the dispatch unit's character set
  -- the review's second point -- with leg 608 pinning the fifth refusal case and
  docs/factory.md recording the total refusal contract.
- The gate re-measured on the exact bytes that were pushed: `scripts/check-decisions.py` and
  the full `make verify` -- the verdicts are quoted in the PR comment and the hand-off, not
  here, so this page does not age into a stale claim.

## What this wave did not ship

- No merge of PR #150 itself -- merging belongs to the supervisor, and the unit is denied it.
- No reviewer request: the poke is the supervisor's component, and this unit has no verb for it.
- No rebase of the branch to match the review's wording: the merge commit is the only door
  this repository leaves (H-0517), and a rebase would rewrite the very history the entries cite.
- No phase markers for the recon reads that happened before this process emitted its first
  marker, and no `decision start` for the first judgement: that span opened before the first
  marker of this process, so the reporter counts the first decision end as one stray. The
  second judgement (H-0518) carries its own span, start and end both. Markers were never
  backfilled with typed epochs -- the mechanism's own rule.

## What is still owed

- PR #150's review: hermesvicowa's CHANGES_REQUESTED (19:40:20Z, at dcbe260) named two points,
  both addressed by this wave (point 1: the merge; point 2: H-0518); the reviewer's re-review
  and any approval are owed, and they are not the unit's to grant.
- #149 -- the supervisor's TICK-PHASES journal line, filed by the previous wave, untouched here.
- The phase-marker mechanism has never been read back from a full dispatched tick's transcript
  end to end; this wave's own transcript is its first partial witness (the supervisor can run
  `factory/phase-report.sh --line conflict:150 <transcript>`).

## Constraints a stranger would break

- The two trailing sections of .opencode/skills/factory/SKILL.md are append-only landing
  history: later sections append after them; do not re-order the #141 and #148 sections.
- Merge commit 370c2da36 is the resolution record; the rollback target for the resolution
  alone is checkpoint 0a451092b, and reverting the merge would re-conflict the branch with main.
- The review asked for a rebase; do not perform one -- this repository lands work only as
  merge commits, and force-pushing rewritten history over the pushed head is denied.
- The claim file for this tree (`FACTORY_TICK_CLAIM` in the dispatch env) belongs to the
  supervisor's dispatch; do not delete it while its holder pid is live.