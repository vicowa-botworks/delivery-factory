# issue-163 — the worktree reclamation arm: merged+clean trees are taken, not just reported

## What this branch shipped

- `factory_worktree_reclaim` (`factory/common.sh`), the reclamation arm #163 asked for, at effect
  commit `57efc30ce`: a direct child of `$FACTORY_TREES` whose head is an ancestor of `origin/main`
  and which `factory_tree_dirt` answers clean is removed with a plain `git worktree remove` — never
  `--force` — gated by #421's claim file and #361's busy journal before anything is touched. It runs
  after the census in the same tick (`factory/factory.sh`). The branch the tree carried goes with it
  by `git branch -d`, never `-D`, only when git proves the trunk holds it; a refusal keeps the branch
  and journals `WORKTREE-RECLAIM-BRANCH-KEPT`. Off-convention, misnested and locked trees are left
  for #348's person's call; a `DRY_RUN` pass names the tree and takes nothing.
- `factory/DECISIONS/H-0526.md` in the same commit: the choice with what lost. Extending the census
  to remove lifts #348's report-only boundary — a tree off the convention may be a person's working
  directory — and extending the merge-time cleanup is keyed to the merged branch's slug and reaches a
  tree only by dispatch; both lost to the separate convention-scoped arm. Checkpoint `ef6273bce`.
- The selftest leg `factory/selftest.d/613-worktree-reclaim.sh`: the dead tree and its branch are
  taken, and the issue's controls — dirty, unmerged, claimed, busy, off-convention, misnested,
  locked, dry-run — each survive the pass and go red if their gate is widened.
- Ignored-file safety was read from git's `check_clean_worktree` and `factory_tree_dirt`'s
  `ls-files --others --exclude-standard`, not assumed: a tree whose only differences are ignored
  build artifacts reads clean to both verdicts, so the arm removes it without `--force`.
- Gate: `make verify` exit 0 — last line `factory/selftest.sh: 1345 passed, 0 failed, 0 unknown`;
  `check-decisions` 361 owed / 0 refused; all eight `rec163` leg lines green.

## What is still owed

- Nothing from this unit. The ticket's three deliverables — the scoped, gated reclaim arm, the
  decision entry, and the selftest leg with the controls that go red — are all delivered.
- Deliberately not done, named so it is not re-filed silently: the external stopgap
  (`factory-disk-cleanup.timer`) is now redundant for the in-factory path, but retiring it is an
  out-of-factory action and is left to whoever installed it.
- The census stays report-only (#348): the arm is a separate pass that follows it, so a tree the
  census reports but the arm's guards hold is still only reported.

## Constraints a stranger would break

- The reclaim arm's scope is the convention's: only direct children of `$FACTORY_TREES`. A tree off
  the convention, misnested, or locked is a person's call (#348, H-0200) and the arm must not widen
  to it.
- The arm's deadness is the census's own two tests (ancestor + clean); do not loosen them. The claim
  (#421) and busy (#361) guards are instant guards the merge-time cleanup never had — keep them
  ahead of any removal.
- The branch delete is `-d`, never `-D`: a refusal keeps the branch and is journaled, not forced.
- `DRY_RUN` is the safety valve: a change to the arm's guards should be exercised under `DRY_RUN`
  first, which names the tree and takes nothing.