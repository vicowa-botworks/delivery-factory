# issue-50 — the EXIT trap's status half

## What this branch shipped

- The fix #50 prescribes, in the issue's "one shape": `cleanup()` in `factory/selftest.sh`
  (+11 lines) forces a nonzero status when the suite died before its verdict — a zero-status
  death now exits 1, a nonzero death keeps its observed status, and the `died with exit %d`
  sentence keeps the observed status. The notice existed; the status was the hole.
- `factory/selftest.d/595-zero-exit-incomplete.sh`: four legs through the `SELFTEST_LEG_DIR`
  seam, all green at a4a1859d6 — the zero-status death exits non-zero, plus the three controls
  (complete green run stays 0, red run stays 1, the cut cleanup exits 0 again).
- `factory/DECISIONS/H-0474.md`: the decision entry — checkpoint a321020eb, what lost recorded,
  and no `path:line` citations, so the entry accrues no debt.
- 236 decision-log citations re-aimed +11 in the same commit as the insertion (the measured
  per-region shift); `check-decisions.py` green at this head: 526 entries, 363 debts matching
  the ratchet, 0 rejections.

## What is still owed, all of it, none silent

- `make verify` is not fully green on this box, and this branch cannot make it green: the
  selftest's failures are all `005:` install-timer front-door legs — **issue #99's signature,
  verbatim** (`h5_run` does not isolate `FACTORY_HARNESS`; the tick-env export leaks through the
  suite door's rebind and install-timer's #249 check refuses the real branch-ahead worktree).
  Measured here at two trees: head a4a1859d6 gives 1199 passed / 8 failed, the pre-fix checkpoint
  a321020eb in a detached worktree gives 1196 passed / 7 failed, same family, and the 7-vs-8
  difference is #99's `h5_stale_harness_refusal` tell. The fix belongs to #99 (the `005` leg),
  not to this branch. The clean-env control envelope (every `FACTORY_*`/`TRIGGER_UNIT` export
  stripped, #99's methodology) at this head: **1207 passed, 0 failed, 0 unknown**, rc=0 — the
  tally reconciles leg-for-leg against the tick-env run, and all four `595` legs pass in both
  envelopes.
- check-shell: the full step was not run on this box. Its solo lint of the 1.68MB
  `factory/selftest.sh` is the measured box-thrasher on shellcheck 0.11.0 (6 Dec: 1.8GB RSS,
  D-state, hour-plus; re-measured today in this session: killed at 1.37GB RSS / 941,714 majflt /
  load 9.38). Instead: check-shell's exact derivation minus that one file — 50 files, rc=0,
  clean, including the new 595 leg — and the +11 insertion linted clean via an extracted
  `cleanup()` fixture.
- The 595 legs pin the status deaths (zero-status exits non-zero, nonzero keeps its status) and
  the three unchanged controls; a leg file that kills the suite by *signal* mid-run is pinned by
  no leg — the trap's INT/TERM arm is exercised by the shell itself, not by a fixture. Out of
  scope here, noted.

## Constraints a stranger would break

- Any future insertion in `factory/selftest.sh` must re-measure the per-region line shift and
  re-aim every anchored citation in both decision trees in the same commit (the +11 here is
  measured, not assumed; `scripts/check-decisions.py --citations factory/selftest.sh` is the
  census).
- `NEXT.md` stays the written-once index; this page is this wave's hand-off.
- Do not run `scripts/check-shell.sh` on this box while anything else is loading it — the solo
  shellcheck of `factory/selftest.sh` starves the machine (measured, above).

## Dated note — 8 Dec: the base-sync merge of origin/main, and its gate at 9aac4203e

PR #103 came back CONFLICTING/DIRTY. The supervisor's `git merge origin/main` in this worktree
conflicted, and the conflict unit resolved it: 12 hunks across 10 per-entry decision logs, every
one a coordinate-digit war between this branch's +11 `factory/selftest.sh` re-aim and main's +13
`factory/common.sh` re-aim (PR #101, issue-47 trees-guard). Resolution is the union of both
re-aims — the only shape `check-decisions.py` accepts — recorded on the merge commit
`9aac4203e` (parents 3a77d4866 + 037f08f8c), no decision entry, per the precedent that settled
the same shape at 7adb2b05c. The union algorithm reproduces git's auto-merge byte-for-byte on
every non-conflicted touched path; the merge adds no shell bytes: `factory/selftest.sh` is
byte-identical to a4a1859d6, `factory/common.sh` and the 047 leg byte-identical to origin/main,
the 595 leg byte-identical to a4a1859d6.

Gate at 9aac4203e, every number measured on this box at this head:

- `check-decisions.py`: 527 entries, 1544 citations, 0 refused, POINTER_DEBT 363 — the ratchet
  matches exactly (main's H-0472 joins this branch's H-0474).
- Clean-env suite (the #99 control envelope, every `FACTORY_*`/`TRIGGER_UNIT` export stripped):
  **1210 passed, 0 failed, 0 unknown**, rc=0 — the a4a1859d6 tally of 1207 plus the three 047
  legs main brings; all four 595 legs and all three 047 legs green.
- Tick-env suite: **1202 passed, 8 failed**, rc=1 — the same 8 `005:` install-timer legs, #99's
  signature verbatim (the a4a1859d6 baseline was 1199/8; the +3 are the 047 legs, green here too).
- check-shell: the full step stays withheld per the thrasher measured above; the derivation minus
  `factory/selftest.sh` is 51 files, rc=0, clean (shellcheck 0.11.0), and the +11 insertion itself
  was linted clean via its extracted `cleanup()` fixture at a4a1859d6.

The numbers above this note (526 entries, 50 files, 1207/0, 1199/8) were the measurements at
a4a1859d6 and stand as written; this note supersedes them for the merged head. What is still owed
is unchanged and unchanged by the merge: the `005` legs are #99's, the solo `selftest.sh` lint is
the box's, and the signal-death leg remains out of scope.

## Dated note — 8 Dec: the second base-sync merge (origin/main b62f730) and its gate at 661aa7311

PR #103 came back CONFLICTING/DIRTY again: main had advanced four pull requests since the last
sync (#102, #104, #105, #106 — 14 commits from base 037f08f). The conflict unit merged
`origin/main` (`b62f730`) into `issue-50` at merge commit `661aa7311` (parents `b508bdc99` +
`b62f7302c`): nine hunks across nine per-entry decision logs, every one the same coordinate-digit
war as the 12-hunk sync above — this branch's +11 `factory/selftest.sh` re-aim against main's
`factory/factory.sh`/`factory/triage.sh` re-aims. Resolution is per-citation by file ownership:
each citation takes the digits of the side that owns the merged tree's version of the cited file,
and both cheap orders were run and refused — `--ours` answers rc 1 from `check-decisions.py` with
25 unopenable pointers, `--theirs` with 23. Two wrinkles a stranger should know: `origin/main`
moved mid-tick (PR #106 landed between the unit's first fetch and its merge — the first attempt
targeted the stale `2c3273978`, was aborted and redone against the re-fetched tip), and main's
new `H-0477` cites the suite at main's coordinates — the gate's pointer-opening measured the
anchor at 16047 against the cited 16036, and the merge re-aims it. The zero-loss census over
every path either parent touched answers rc 0. Decision `factory/DECISIONS/H-0480.md` — the
allocator first answered `H-0479`, but a sibling ref (`04a8a3657`, unmerged) carried that id by
the pre-commit re-read, so the entry yielded per the guide. Checkpoint `b508bdc99`, pre-merge.

Gate at 661aa7311, every number measured on this box at this head:

- `check-decisions.py`: 532 entries, 1551 citations, 361 debts, 0 refused — the ratchet matched.
- Suite, tick env: **1220 passed, 0 failed, 0 unknown**, rc=0 (fixture root on tmpfs, git
  2.53.0). Reconciles leg-for-leg against the 1210-leg baseline at 9aac4203e: +9 legs from the
  `596` file (PR #105) and +1 new leg in the `005` extension (PR #106). The eight `005:` failures
  are gone — main's `48d00cb3d` (H-0477) pins `h5_run`'s harness pair to the fixture, and #99
  reads CLOSED at 2026-12-08T14:50:11Z. The "still owed" line above that says the `005` legs are
  #99's is superseded by this note: the family is fixed on main and this merge carries it.
- check-shell: the full step stays withheld for the measured thrasher — the solo lint of the
  1.68MB suite peaks at 4.85GB RSS against this box's 4.1GB available, and the cgroup-scope fix
  (`04a8a3657`) is unmerged. check-shell's exact derivation minus that one file: 52 files, rc=0.
  The merged suite and the `595` leg are byte-identical to `a4a1859d6`, where the +11 insertion
  was linted clean via its extracted `cleanup()` fixture.
- Every other verify step green: `bash -n factory/*.sh`, check-close-verb (23 fixtures),
  check-decisions self-test (108 must-fail / 82 must-pass), merge-decisions (45 ok),
  check-commit-verbs, check-denies (24 rules / 42 commands, opencode v2.4.5).

Still owed after this note, none silent: the signal-death leg remains out of scope (unchanged),
and the solo `selftest.sh` lint remains this box's thrasher until `04a8a3657` merges.