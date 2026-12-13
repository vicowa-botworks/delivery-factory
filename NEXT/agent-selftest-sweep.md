# agent-selftest-sweep — branch_without_pr disposition, 12 Dec 2026

## What this tick measured

- The dispatch premise is stale. `agent/selftest-sweep` was not stranded: its work reached
  trunk through PR #132. Measured at tick time: `gh pr view 132` reads `state=MERGED`, head
  `56c62a8d6`, `reviewDecision=APPROVED` (hermesvicowa, submitted against that head);
  `git merge-base --is-ancestor 56c62a8d6 origin/main` succeeds; `git diff origin/main
  56c62a8d6` is empty; merge commit `ec9c29c05` is the tip of `origin/main`.
- The remote branch is gone (`git ls-remote origin` carries no sweep ref — deleted after the
  merge), and this worktree's local branch was re-cut from `origin/main` (reflog: `branch:
  Created from origin/main`), so there was nothing left to push or rebase here.
- The open-PR queue is empty (`gh pr list --state open` answers `[]`): the dispatch's "no
  open PR" is true only because #132 is merged, not because the work is undelivered.
- The dispatch counted 3 file(s) across 2 commit(s); the two commits that landed (empty
  checkpoint `fee7cbb87` + fix `56c62a8d6`) touch 4 files: `Makefile`,
  `factory/DECISIONS/H-0504.md`, `factory/selftest.d/603-sweep-stale-fixtures.sh`,
  `scripts/sweep-stale-fixtures.sh`.
- Gate re-measured in this worktree at `ec9c29c05` — the merged state, not quoted from #132's
  body: `factory/selftest.sh: 1280 passed, 0 failed, 0 unknown`, verify-rc=0 (12 Dec 2026).

## What shipped, via #132 (not by this tick)

- `scripts/sweep-stale-fixtures.sh` + its `verify` recipe line (`Makefile:10`) + selftest leg
  `factory/selftest.d/603-sweep-stale-fixtures.sh` + decision entry `H-0504`: reclaims the /tmp
  usrquota a signal-killed suite run leaked (measured then: one killed run left 372 MB in a
  single `plock-factoryselftest-*` root, and the NEXT run died on EDQUOT inside check-shell.sh).
- This tick adds only this page and the PR carrying it: the delivering wave left no handoff
  page under `NEXT/`, and the dispatch rule ("a branch that is dropped only in a local log is
  indistinguishable from one that was never attempted") is met by a committed disposition, not
  by silence and not by a duplicate PR against an already-merged head.

## Still owed, carried forward

- H-0504's deferred companion diagnostic: `scripts/check-shell.sh` naming the disk, not the git
  tree, when its file-list read dies — deferred because `check-shell.sh` is cited by line from
  merged entries (H-0348, H-0479) and the edit would move their anchors.
- parental-lockout#542: the product-side `testing/capture/manifest.py` fixture leak (~99 MB per
  gate run) — a separate repository, a separate fix, named in H-0504.
- Review nit on #132 (non-blocking, merged): `scripts/sweep-stale-fixtures.sh`,
  `factory/selftest.d/603-sweep-stale-fixtures.sh` and `factory/DECISIONS/H-0504.md` lack a
  trailing newline (measured 12 Dec: last bytes `0`, `t`, `.`). Cosmetic; left alone rather
  than reopening merged files without a ticket.
- Queue hygiene: triage should now classify this ref `branch delivered` (content is on trunk);
  if the queue still dispatches it, the merge of #132 is the evidence.

## Constraints a stranger might break

- Do not re-push or re-open #132's content: it is on trunk. A second PR carrying the same diff
  is the #299 duplicate failure (a duplicate opened against an already-merged head).
- The local branch `agent/selftest-sweep` exists in this worktree only as the base of this
  disposition page; once the page merges, delete the branch the usual way — check for commits
  absent from main first (#280).
- `NEXT.md` stays frozen: this page is a wave page, not an index entry.