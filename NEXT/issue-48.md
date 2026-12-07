# issue-48 — approvals voided with no push: root cause measured, no harness change owed

This page is written by the `issue-48` unit. It answers delivery-factory#48, which reports that
PR #22 carried three `Approve` reviews at one commit `b5b4bee` across 14h39m, all dismissed, "so the
queue cannot hold an approval." The deliverable is the diagnosis, not a diff.

## What this branch shipped

- `factory/DECISIONS/H-0473.md` — the root-cause entry. The four `review_dismissed` events on #22
  are all attributed to `virtualcodewarrior` with the dismissal message "The merge-base changed after
  approval." #22 was stacked on PR #20; #20 merged at 2026-11-30T13:50:46Z and the first dismissal
  sits 13 s after it. The head `b5b4bee` never moved (hence "no push"), but the merge-base under the
  stacked branch did, and the maintainer dismissed each approval as stale. That is the issue's own
  first hypothesis; a machine actor is excluded (`abox repo-view` answers `admin:false, maintain:false`
  for the broker's push account, and dismissing requires admin/write), and auto-dismiss-on-push is
  excluded by the only ruleset on the repository (`28111522`, `pull_request: null`).
- The queue did hold: after the last dismissal the reviewer pushed a real trunk sync (head `e0c5688`,
  content byte-identical), the approval survived, and auto-merge landed #22. A re-sweep on 2026-12-07
  finds the misnamed `agent/*` refs gone and no open PR carrying the phenomenon.

## What it did not ship, and what is still owed

- No harness change. The dismissals were a deliberate human act against a real state change (the
  merge-base moved); the merge gate already re-verifies approval at the moment of merge, and a
  supervisor that re-requested review after a dismissal would re-ask into the same voided state.
  Recorded in H-0473's `Lost:` so the next reader does not re-litigate it.
- Issue #48 is referenced with `Refs`, not closed. The diagnosis is delivered by this branch; whether
  the row is closed is the supervisor's / maintainer's call once the pull request is reviewed and
  merged, and the issue's premise ("the queue cannot hold an approval") deserves a human confirming the
  queue recovered. `gh issue reopen` is the whole reason that ending is permitted.
- The root-cause measurement is posted on the issue as a comment and lives durably in H-0473. If a
  second PR ever shows approvals dismissed by an actor that is NOT `virtualcodewarrior`, or with a
  different dismissal message, H-0473's "What would change this entry" names the reopened diagnosis.

## Constraints a stranger would break

- Do not read the dismissals as a platform fault or a harness bug. The actor and the trigger are both
  measured in the anonymous public timeline (`issues/22/timeline`); re-run that read before assuming
  anything new. A dismissal with a different actor or message reopens H-0473.
- This branch ships one decision entry and one hand-off page and touches no code, no `go.mod`, and no
  test. `make verify` is the whole gate; quote its last line in the hand-off.