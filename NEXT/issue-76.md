# issue-76 — the wave-page shape leg, the phantom mutations paragraph, and the port left to a person

## What this branch shipped

- The machine reader #76 recommended as option 1: `factory/selftest.d/597-next-page-shape.sh`. Over
  every page under `NEXT/` it refuses a missing `# ` heading, fewer than two `## ` sections, and a
  bullet above the first heading — the shape the hand-off contract has always named and nothing
  read. The heading check names the unit by the page's own stem with `/` normalised to `-`, because
  the non-issue pages (h0444, h-archive, rescue-salvage) name their wave by branch and the product
  gate's `issue-<n>|#<n>` predicate would fail them — that divergence is why the leg does not reuse
  the predicate. Leg 023 pins the layout; this leg pins the shape. Proven both directions before it
  was trusted: a positive harness over all 13 live pages under the suite's real `set -euo pipefail`,
  and a negative fixture where one malformed page fails beside one well-formed one.
- `.opencode/skills/factory/SKILL.md`, Step 2: the paragraph naming `make check-mutations` and
  `scripts/check-mutations.py` measured phantom at this head — no target, no script, no mutation
  directory anywhere in the tree — and replaced 4-for-4 with what `verify` actually runs beyond
  build and tests: `scripts/check-denies.py`, the deny-list reader of #217 round four, reachable
  alone through `make check-denies`. The other half of the issue's Finding 1 needed no edit: the
  sentence naming `check-denies.py` is true now, the #56 port (`7c9d5970d`) having landed it after
  #76 was measured. The swap preserves the file's 738-line count, so the anchored citations that
  point into it do not move; `check-decisions.py` green at this head, debt 361 unchanged.
- The Step 3 hand-off section's "nothing here reads a wave page's shape ... until #76 decides"
  sentence, corrected in the same commit: the shape is read now, and the port — option 2 — remains
  what the doc has always said it is, a person's call. Dated supersession, per the contract: the
  issue-58 page's "no gate reads a wave page's shape" was true when written and is not rewritten;
  this page is the correction.
- `factory/DECISIONS/H-0478.md` — the choice #76 reserved, recorded with what lost: the leg, not
  the port, and not the doc-only fix. Checkpoint `a4619f480` taken before the change, effect commit
  carries the `Decision: H-0478` trailer.

## What is still owed, all of it, none silent

- Option 2 — porting the product's gate into the harness — is not delivered and is not this unit's
  to deliver: SKILL.md reserves it to a person and H-0478 records the reservation. A person choosing
  it should start from the leg's stem-matching predicate, which is the part most likely to need
  re-thinking: a wave whose page stem stops matching its heading's word would fail the leg for a
  name, not a shape.
- The negative fixture that proves the leg bites lives in the dispatch scratch, not in the tree
  (#409 keeps throwaways out): nothing in the tree demonstrates the refusal today beyond the
  manual run. An in-tree fixture is the first thing to add if a future edit weakens the three
  rules and the suite stays green.
- The gate was measured at `6b4fb0eda` (this branch's effect-commit head), clean envelope — all 13
  ambient `FACTORY_*` unset, the #99 methodology, #104's precedent: suite **1216 passed, 0 failed,
  0 unknown** (rc=0, fixture root on tmpfs), every `make verify` clause rc=0. The +1 over the
  issue-58 page's 1215 is exactly leg 597; the baseline's one failing leg (`fence parses clean in
  systemd`, the 2 Dec measurement) is ok under this envelope. The check-shell
  clause ran as its derivation minus `factory/selftest.sh` — 52 scripts, batches of 8, rc=0 —
  because the solo lint of that 1.68 MB file is the measured box-thrasher on shellcheck 0.11.0
  (standalone probe killed at 20 minutes, rc=124; the first canary `make verify` died in the same
  step at 1 h). The file is untouched by this branch, and the script's own header records the
  4.85 GB peak that makes the solo call unexecutable on this 6.9 GB box. This page's commit adds
  this page to `NEXT/`, which leg 597 reads live: the page satisfies all three of that leg's rules
  (proven by sourcing the leg against a fixture of the 13 live pages plus this one before the
  commit), so the clause's verdict does not change with it.

## Constraints a stranger would break

- Leg 597 reads `NEXT/` live at suite time: a wave page missing any of the three rules turns
  `make verify` red. Write the page to the shape — heading naming the unit, at least two `## `
  sections, every bullet under one of them — before pushing.
- `SKILL.md`'s line count is load-bearing: anchored citations point into the file (line 635
  carries H-0478's quote, "and it stays a person's call"). Edit it with the swap-preserves-count
  discipline, or re-aim the pointers in the same commit.