# issue-58 — the approved red that does not gate the merge sorts below the work that does, and the journal names it

## What this branch shipped

- The fix the issue recommends verbatim — "2, with 3 as its sentence, and no change to
  `factory_merge`". `factory/triage.sh`: the `checks == fail` short-circuit is not reordered and the
  merge gate is not loosened; the `checks_failing` class stays (the field is the vocabulary, the
  detail carries the per-instance shape — H-0097, H-0007) and now names the field, so an
  `APPROVED` + `MERGEABLE` pull request whose red is not required (`mergeStateStatus=UNSTABLE`)
  earns a detail carrying the token, while `BLOCKED`/`DIRTY`/`BEHIND` keep the old detail.
  `factory/factory.sh`: `factory_class_rank` gains an optional detail argument — the non-gating red
  ranks 1 (dispatch when a slot is free), gating reds keep 0, a bare call with no detail reads as
  the gating shape (fail closed); `factory_checks_unstable_note` journals one `CHECKS-UNSTABLE`
  line per pass in the queue loop's workable arm — the same view the `awaiting_merge` pile reads
  from — naming whether GitHub gates on the red. Decision `H-0476`, checkpoint `a5134b8a6`, effect
  commit `79e5080e4`.
- The leg: `factory/selftest.d/596-checks-unstable-not-gating.sh`, nine legs — classifier both
  polarities off a deliberate `mergeStateStatus=UNSTABLE` fixture (never inherited from the shim's
  `UNKNOWN` default, the hazard the issue named), rank across every shape including the bare call,
  journal both ways, and two controls that remove the one token each leg depends on and demand the
  verdict flip.
- 106 anchored citations across both decision logs re-aimed in the same commit as the line shifts
  (per-region +1/+30/+35 in `factory/factory.sh`, measured against the gate's own moved-list, not
  assumed); `check-decisions.py` green at this head: 529 entries, 1547 citations, debt 361 matching
  the ratchet, 0 refused outright.

## What is still owed, all of it, none silent

- The gate was measured at `79e5080e4` (the tree this page's commit sits on top of adds no clause
  input — no gate reads a wave page's shape): suite **1215 passed, 0 failed, 0 unknown**, rc=0,
  clean envelope (all 13 ambient `FACTORY_*` unset — #99's methodology, #104's precedent); trunk's
  baseline tally is 1206 and the 9 `596` legs reconcile it leg-for-leg. Every `make verify` clause
  rc=0, with the two standing walls disclosed the way #104 and the issue-50 page disclose them:
  check-shell's solo lint of the 1.68 MB `factory/selftest.sh` is the measured box-thrasher on
  shellcheck 0.11.0 (this session re-measured the D-state death at ~410 majflt/s decay before
  killing it), so the step ran as check-shell's exact derivation minus that one file — 51 scripts,
  rc=0, batches of 8. The 005 install family passes on an even tree: the earlier 8-leg failure set
  on this branch was issue #99's signature verbatim (position dependence, `pos_behind != 0 ||
  pos_ahead != 0`), not a defect of the diff.
- The one read that would settle `UNSTABLE` = non-gating (the branch-protection endpoint) is
  refused to a tick by the deny table; H-0476 records the inference as an inference and names the
  control read the issue prescribes. If that read ever answers otherwise, the rank-1 sort needs
  re-thinking before anyone builds on it.
- Issue #99 (the 005 legs' `h5_run` does not isolate `FACTORY_HARNESS`) stays open and owns the
  tick-env failure family this branch observed and worked around, not fixed.

## Constraints a stranger would break

- `factory_class_rank`'s second argument is the contract: the token `mergeStateStatus=UNSTABLE` in
  a detail string is what ranks a row 1. A caller that synthesizes a detail without the token gets
  the gating shape; a caller that invents a near-token gets neither. The token is the vocabulary,
  the detail is the shape (H-0097).
- Any future insertion in `factory/factory.sh` or `factory/triage.sh` shifts the anchored
  citations aimed at them: re-measure the per-region shift and re-aim every pointer in both
  decision trees in the same commit (`python3 scripts/check-decisions.py --citations <path>` is
  the census for one file).
- Do not run `scripts/check-shell.sh` on this box while anything else is loading it — the solo
  shellcheck of `factory/selftest.sh` starves the machine (measured twice in this session).
- `NEXT.md` stays the written-once index; this page is this wave's hand-off.
