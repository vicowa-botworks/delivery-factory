# issue-81 — the generator carries the ceiling pair and the write path journals what the overwrite costs

## What this branch shipped

- The defect #81 measured: the Environment= name-set reconcile arm regenerates the installed unit
  from the generator, and the generator's fixed template emitted no `Environment=` lines at all, so
  every regeneration collapsed operator runtime tuning back to the built-in defaults — the four-hour
  ceilings pinned by hand on 3 Dec were back to 2700/5400 nine hours later, with nothing in the
  journal naming the values lost. `install-timer.sh` is the sole writer of the installed unit and the
  pass only reports drift (`UNIT-ENV-STALE`), so the repair lands at the write, not in a second reader.
- `factory/install-timer.sh` now renders `Environment=FACTORY_TICK_TIMEOUT=` and
  `Environment=FACTORY_BUDGET=` from its own environment — the `@TICK_TIMEOUT@`/`@BUDGET@`
  substitutions resolve from the same `factory_tick_timeout`/`factory_budget` the pass reads — so a
  regeneration carries the ceiling pair instead of destroying it.
- The write path journals what the overwrite costs: `factory_unit_regen_lines` in
  `factory/common.sh` normalizes both sides into the same space and answers one journal line per
  assignment the overwrite does not carry over unchanged — LOST, CHANGED or UNKNOWN. #228's polarity
  is kept: an unreadable old unit answers `UNIT-ENV-UNKNOWN` (a failed read is not evidence of a
  clean overwrite); an absent old unit — the first install — is silence by definition.
- `docs/factory.md`: the drop-in paragraph — the systemd drop-in
  `delivery-factory-factory.service.d/ceilings.conf` is the durable home for ceiling tuning — and the
  unit example's ceiling pair.
- `factory/selftest.d/598-regen-loss-journalled.sh`: six claims over the real write path — fixture
  stubs drive `install-timer.sh --install` directly, and all seven helper polarities were probed
  before the leg was trusted.
- `factory/DECISIONS/H-0481.md` in the effect commit, with what lost: carrying the tuning across
  (the second option) needs a marker convention the file cannot express; drift-only leaves the
  measured loss invisible. The 81 anchored citations the line shifts moved across 52 entry files were
  re-aimed in the same commit (debt 361 unchanged, measured green).

## What is still owed, all of it, none silent

- The journal records the loss; it does not prevent it. A value tuned by hand outside the generator
  is still carried only by the drop-in. Whether the three polarities are the whole contract is open:
  an assignment shape the helper does not normalize would pass unjournaled, and widening
  `factory_unit_regen_lines`' name-set is the edit that reopens it (H-0481, "What would change this
  entry").
- The gate was measured at `87ecb475d` (this branch's merge head after the sync onto origin/main
  `edea4486f`); this hand-off page itself rode in the working tree for the run — leg 597 reads
  `NEXT/` live — and was committed afterwards as `4e82f0116`, a docs-only delta. Clean envelope —
  all ambient `FACTORY_*` unset, the #99 methodology, #104's
  precedent: suite 1223 passed / 0 failed / 0 unknown, rc=0, fixture root on tmpfs; every `make verify`
  clause rc=0. The arithmetic: 1216 at this branch's dispatch base `b62f7302c` (the count the
  issue-57 page measured) + 1 (leg 597, via #107) + 6 (leg 598) = 1223; the diff against
  origin/main names exactly one suite file, `598`, and `factory/selftest.sh` is untouched.
  The check-shell clause ran as its derivation minus `factory/selftest.sh` — 53
  scripts, batches of 8, rc=0 — because the solo lint of that 1.68 MB file is the
  measured box-thrasher on shellcheck 0.11.0 (the script's own header records the 4.85 GB peak); the
  file is untouched by this branch.
- The live box: the installed unit still carries the hand-pinned values until its next regeneration.
  After this lands, that regeneration emits the pair and journals any further loss instead of
  silently destroying it; the `ceilings.conf` drop-in (3 Dec) remains the mechanism for ceilings.

## Constraints a stranger would break

- `factory_unit_regen_lines` normalizes both sides into the same space before comparing: a new
  assignment shape must join the helper in the same commit that adds the shape, or the journal stays
  silent about a loss it should name (H-0481).
- The journal lines carry a `log_event` timestamp prefix, so a leg counting them greps unanchored
  (`grep -F`), never `^UNIT-ENV-`: the anchor belongs to the raw helper output, not the journal file.
- Line shifts in `factory/common.sh`, `docs/factory.md` or `factory/install-timer.sh` move the
  anchored citations of the decision logs: re-aim them in the same commit. `check-decisions.py`
  refuses the gate otherwise, and the failure reads as a defect of the new entry when it is not.
- Leg 598 drives the real write path with fixture stubs: a change to the template's `Environment=`
  pair or to the write-path journal reddens it. That is the leg doing its job, not noise.