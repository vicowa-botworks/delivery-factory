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
- Two base-sync merges carry `main` in. The first, `origin/main` at `7c6a8fc02` (the merge of PR
  #110; PR #103 landed one commit earlier, at `ba9b11bd0`) at `8ee34305e`, resolves the seven
  per-entry citation-reaim conflicts per-citation by file ownership: since the merge base main moved
  only `factory/selftest.sh` (+11) and this branch moved only `factory/common.sh` (+75) and
  `docs/factory.md` (+34), every hunk's citations name a file exactly one side moved, and the merged
  tree carries that side's bytes — census-proven byte-identical on both sides. Decision `H-0484`;
  checkpoint `d25e471a5` taken before the merge, per the issue-50 precedent (`H-0480`).
- The second, `origin/main` at `ebe4e204c` (PR #108 h-containment) at `5e4e7af4d`, resolves 23
  per-entry citation-reaim conflicts — 29 blocks — per-citation from the merged tree's own anchors:
  main's +129 `factory/common.sh` reaper block and +23 `factory/factory.sh` census re-aimed the same
  physical lines this branch's +75/+34 had. The census from merge base `7c6a8fc02` says the only
  production file both sides touched is `factory/common.sh`, and the merged bytes prove the rest
  (`factory/factory.sh` byte-identical to main's, `docs/factory.md` to this branch's, both by `cmp`).
  Every resolution is the anchor fragment's true line in the merged file, by the gate's own regexes,
  cross-checked against the measured insertion geometry (`common.sh` = ours+129, `factory.sh` =
  theirs, `docs` = ours); 53 resolutions, every one agreed under both, the resolver halting on any
  bare citation or disagreement. Both cheap orders were run from the parent blobs and refused: ours
  rc 1 with 57 anchored citations a reader cannot open, theirs rc 1 with 35. The gate also caught two
  stale citations in `H-0484.md` itself — the last sync's own anchors, 129 short in the merged tree,
  in a file git auto-merged because only this branch touched it — re-aimed in the same commit.
  Decision `H-0485`; checkpoint `31bd16f56` taken before the merge.

## What is still owed, all of it, none silent

- The journal records the loss; it does not prevent it. A value tuned by hand outside the generator
  is still carried only by the drop-in. Whether the three polarities are the whole contract is open:
  an assignment shape the helper does not normalize would pass unjournaled, and widening
  `factory_unit_regen_lines`' name-set is the edit that reopens it (H-0481, "What would change this
  entry").
- The gate was measured at `5e4e7af4d` (the base-sync merge head onto origin/main `ebe4e204c`);
  clean envelope — all ambient `FACTORY_*` unset, the #99 methodology, #104's precedent: suite
  1237 passed / 0 failed / 0 unknown, rc=0, fixture root on tmpfs, git 2.53.0; every `make verify`
  clause plus `check-commit-verbs.sh` over `origin/main..HEAD`, `check-denies.py` and its
  `--self-test`: rc=0. The arithmetic: 1227 at `8ee34305e` (the previous base-sync head) + 10 main's
  legs carry (022 +3, 477 +1, 597-reap-leftovers +6, counted from the registration lines the merge
  brings) = 1237; the run's `ok` lines name each new claim. The check-shell clause ran as its
  derivation minus `factory/selftest.sh` — 55 scripts, batches of 8, rc=0 — because the
  solo lint of that 1.69 MB file is the measured box-thrasher on shellcheck 0.11.0 (the script's own
  header records the 4.85 GB peak; the merge carries main's memory governance, which caps the solo
  call at a fraction of MemAvailable and reads a lint the ceiling kills as a loud skip, not a
  verdict, so the file stays out of the derivation and the skip is said here instead). This page is
  again a docs-only delta committed after the gate: leg
  597 reads `NEXT/` live, and the run saw this page's predecessor shape — one heading, sections, no
  bullet above the first — in the working tree.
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
  A base sync is the same arithmetic at merge-head scale: the true digit is wherever the anchor
  lands in the merged tree, not in either parent (H-0484, H-0485).
- Leg 598 drives the real write path with fixture stubs: a change to the template's `Environment=`
  pair or to the write-path journal reddens it. That is the leg doing its job, not noise.
