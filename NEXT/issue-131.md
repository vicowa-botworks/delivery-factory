# issue-131 -- the merge-commit-only ruling gets its local gate

## What this branch shipped

- `factory/selftest.d/606-merge-commit-only.sh`: two sweeps over the shipped
  surface -- no executable line may spell `--squash`, `--rebase`, or a `--style`
  whose line does not carry the word merge, and every `run_action` pull-request
  merge call in `factory/*.sh` must spell `--merge` -- plus a scan-set
  precondition (named files must exist; the set must hold at least 15 files where
  this tree holds 23) and two planted mutants through the suite's own `dpn_mut`
  that witness both sweeps bite.
- `factory/DECISIONS/H-0508.md`: the decision entry. Checkpoint 2823a009a,
  effect commit 1a1913303.
- Nothing else: the Makefile is untouched, and the suite's leg loop runs the new
  legs with no wiring change.

## What is still owed

- The GitHub half of the ruling (`allow_squash_merge=false`,
  `allow_rebase_merge=false`) is a repo restriction this box cannot re-read: the
  anonymous API filters the merge-style fields out of its answers (measured 12
  Dec on this repo and on git/git, where only `allow_forking` answers). It is
  enforced upstream; leg 606 does not cover it and a reader should not read it
  as covering it.
- The review is the supervisor's: the reviewer poke is `factory_request_review`'
  (H-0010 measured `gh pr edit --add-reviewer` as a verb that fails while looking
  like it works), and merging is denied to units.

## Constraints a stranger would break

- Leg 606's scan set is `factory/*.sh` (top level), `scripts/*.sh`,
  `scripts/*.py` and the `Makefile`. `factory/selftest.d/` sits outside it on
  purpose: the legs there carry the forbidden shapes as scan literals and as
  scratch fixtures that never merge into real history.
- Comment lines are stripped by the sweeps, but a TRAILING comment on an
  executable line is not. A fixture that must mention a forbidden flag in prose
  gives it its own comment line.
- The second sweep keys on `run_action gh pr merge`: a new merge call spelled
  without that wrapper is invisible to it. Sweep 1 still forbids the wrong styles
  everywhere, so the gap narrows the style pin rather than reopening the ruling.