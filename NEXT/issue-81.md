# issue-81 — the generator carries the ceiling pair and the write path journals what the overwrite costs

## What this branch shipped

- The defect #81 measured: the Environment= name-set reconcile arm regenerates the installed unit
  from the generator, and the generator's fixed template emitted no `Environment=` lines at all, so
  every regeneration collapsed operator runtime tuning back to the built-in defaults — the four-hour
  ceilings pinned by hand on 3 Dec were back to 2700/5400 nine hours later, with nothing in the
  journal naming the values lost. `install-timer.sh` is the sole writer of the installed unit and the
  pass only reports drift (`UNIT-ENV-STALE`), so the repair lands at the write, not in a second reader.
- `factory/install-timer.sh` now renders `Environment=FACTORY_TICK_TIMEOUT=` and
  `Environment=FACTORY_BUDGET=` from its own environment — it sources `common.sh` first, so the
  `@TICK_TIMEOUT@`/`@BUDGET@` substitutions resolve the same `$FACTORY_TICK_TIMEOUT` and
  `$FACTORY_BUDGET` the pass reads, through `common.sh`'s environment resolution at
  `factory/common.sh:220` and `factory/common.sh:238` — so a regeneration carries the ceiling pair
  instead of destroying it.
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
- The base-sync merge of `origin/main` (`7c6a8fc02`: PR #103 issue-50, PR #110 issue-25) at
  `8ee34305e` resolves the seven per-entry citation-reaim conflicts per-citation by file ownership:
  since the merge base main moved only `factory/selftest.sh` (+11) and this branch moved only
  `factory/common.sh` (+75) and `docs/factory.md` (+34), every hunk's citations name a file exactly
  one side moved, and the merged tree carries that side's bytes — census-proven byte-identical on
  both sides. Decision `H-0484`; checkpoint `d25e471a5` taken before the merge, per the issue-50
  precedent (`H-0480`).

## What is still owed, all of it, none silent

- The journal records the loss; it does not prevent it. A value tuned by hand outside the generator
  is still carried only by the drop-in. Whether the three polarities are the whole contract is open:
  an assignment shape the helper does not normalize would pass unjournaled, and widening
  `factory_unit_regen_lines`' name-set is the edit that reopens it (H-0481, "What would change this
  entry").
- The gate was measured at `8ee34305e` (the base-sync merge head onto origin/main `7c6a8fc02`);
  clean envelope — all ambient `FACTORY_*` unset, the #99 methodology, #104's precedent: suite
  1227 passed / 0 failed / 0 unknown, rc=0, fixture root on tmpfs, git 2.53.0; every `make verify`
  clause rc=0. The arithmetic: 1223 at `87ecb475d` (this branch's previous merge head) + 4 (leg
  595, the zero-exit-incomplete leg main's sync carried; its trap fix in `factory/selftest.sh` adds
  no claims) = 1227. The check-shell clause ran as its derivation minus `factory/selftest.sh` — 54
  scripts, batches of 8, rc=0 — because the solo lint of that 1.69 MB file is the measured
  box-thrasher on shellcheck 0.11.0 (the script's own header records the 4.85 GB peak); the merge
  carries main's `selftest.sh` byte-identical, so the file is still untouched by this branch. This
  page is again a docs-only delta committed after the gate: leg 597 reads `NEXT/` live, and the
  previous page rode the `87ecb475d` run in the working tree before being committed as `4e82f0116`.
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