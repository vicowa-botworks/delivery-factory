# archive/main-pre-sync-20261201 — branch_without_pr unit hand-off, 2 Dec 2026

## What this branch shipped

- Nothing new to main. The branch is the pre-sync history archive (root 12 Oct 2026, tip 25 Nov 2026, 1098 commits); its tip tree `23c3e5c41e11eac0a207a81c6df18f90c779b9d0` equals the tree of main's own lineage commits `2033ff1fd` and `d69e96e94`, so every byte is already inside main's history (measured 2 Dec 2026).
- The unit added exactly two files: the decision record `factory/DECISIONS/H-0448.md` and this hand-off page. No code, script, or harness behaviour changed.

## What is owed

- Close the pull request UNMERGED. A merge would resurrect the retired `factory/DECISIONS.md` monolith (all 359 of its headings already stand as filed entries on main) and roll 20 harness files back to their 24 Nov state; with no merge base, GitHub can only see add/add conflicts on shared paths.
- Keep the branch ref on origin. The 114 pre-rewrite commit subjects (merge, checkpoint, base-sync messages) exist only here; deleting the ref destroys the archive, which is the one thing this unit does not recommend.
- Gate verdicts as measured 2 Dec: `make verify` dies at the verify target's second clause on `scripts/check-scripts.py`, a path that never existed in this branch's history (mid-extraction snapshot; the Makefile adaptation landed in main's lineage). Standalone clauses: the decision-log check refuses the absent product `DECISIONS.md`; the commit-message guard names two pre-existing messages `9db832a4e` and `d87089f17`; the factory selftest verdict is recorded in the pull-request body.

## Constraints a stranger would break

- Do not merge, cherry-pick, or rebase this branch into main for any reason: its files are the 24 Nov side of main's own lineage, and its log carries the pre-split monolith main retired.
- Do not delete the branch ref or "clean up" the `archive/*` namespace to silence the queue report; the queue row is answered by the closed pull request, not by deletion.
- This tree predates the per-wave `NEXT/` layout: the hand-off lives in this root file, and `scripts/check-next-md.sh` does not exist in this tree, so no clause gates this page here — write it back by its rules if you touch it.
