# issue-30

## What this branch shipped

- The repair issue #30 asks for, in the placement it proposes:
  `.opencode/skills/factory/SKILL.md` Step 5 gains the subsection "The ref you are about to
  push to is a fact about the API, not about the hand-off." beside the existing post-push read
  -- before pushing to a ref that an open pull request already has as its head, read that pull
  request at the instant of choosing (`gh pr list --state open` to map ref to number, then the
  single-PR `gh pr view` for `reviewDecision,mergeStateStatus`); an `APPROVED` head is answered
  with a new ref stacked on it, never a push. A hand-off's "safe to add to this ref" is now
  named a hint to check, never a permission.
- The +21-line shift the insertion moves on anchored `SKILL.md` citations: the five entries
  carrying them (H-0256, H-0274, H-0285, H-0393, H-0451) are re-aimed in the same commit as
  the edit, the shift measured from the edit itself.
- Decision entry `factory/DECISIONS/H-0463.md`, checkpoint `5098c4e3e` taken before the
  judgement call. The id history is in the entry's `Id:` bullet: a blind pre-fetch read had
  stepped over the id for a sibling's journalled allocation, and the re-read before the entry
  commit answered one higher with no PENDING line -- `origin/main` had moved to `0e196eb7a`
  carrying the salvage adjudication's own `H-0462` (`0f97cc4d5`) -- so this entry yields
  `H-0462` and takes `H-0463`.

## What is still owed

- The full `make verify` verdict, and the `scripts/check-decisions.py` verdict at the effect
  head. The earlier phase of this unit (the same dispatch: claim
  `home-aibot-prj-wt-issue-30.3096820854.claim`, dispatched 2026-12-04T23:31:04Z) authored the
  entry, this page and the effect, and ended before any of it was committed; the resumed phase
  found the tree exactly as it was left -- effect in the working tree, entry and page
  untracked -- verified the effect against the ticket, and is committing and gating it here.
  The verdicts ride the dated note that follows this commit on this page, never a prophecy
  (#1180).
- The draft of this page claimed the branch "was pushed" and dated the unit to a dispatch of
  2026-12-05T00:19:24Z. Both were false at the correction: `git ls-remote origin
  refs/heads/issue-30` answered nothing at 00:35 EST -- no ref, no push, no pull request --
  and this unit's claim carries dispatched 2026-12-04T23:31:04Z, deadline 03:32:04 EST. The
  correction is written here, in the page itself, because the draft was never committed and
  never readable by another wave.
- The entry was first refused by `scripts/check-decisions.py` for its shape: `Options:`
  separated with `; ` where the log's convention is ` | `, and a `Chose:` truncated before the
  option's recorded cost, so the gate could not match it to any recorded option. Both are
  fixed in the committed bytes; the gate re-run at the edited tree is quoted in the note below.
- The dismissal itself is deliberately untested, per #30's own scoping ("Deliberately not
  tested"); the requirement is inherited from the parental-lockout #269 measurement and is
  stated as inherited in the entry.

## Constraints a stranger would break

- Do not re-run the dismissal to test the rule: the only specimens are merge-ready pull
  requests, and spending one is the exact harm this rule exists to prevent (#30).
- The re-aimed coordinates in H-0256, H-0274, H-0285, H-0393 and H-0451 sit +21 lines from
  where they were; if a later edit moves `SKILL.md` again, re-aim from
  `scripts/check-decisions.py --citations`'s own report, not by hand, and stage everything
  before the commit.
- This unit's push follows the new rule it ships: at the instant of choosing, `issue-30` was
  re-read as a fresh ref -- `git ls-remote` answers no `refs/heads/issue-30` on origin, and no
  open pull request names it as head -- so there is no standing approval to spend. Re-check
  both at the push instant; the state moves between reads.