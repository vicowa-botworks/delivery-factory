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