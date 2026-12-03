# issue-19 — the hand-off section of SKILL.md now describes the reader that exists here

## What this branch shipped

- `.opencode/skills/factory/SKILL.md`'s hand-off section and its phase-1 bullet describe the layout
  in force (#67: one page per wave under `NEXT/`, the index written once) and the one mechanical
  reader (`023-next-per-wave.sh`, inside `factory/selftest.sh`); the command block and the
  quote-a-verdict obligation for `scripts/check-next-md.sh` — which exists only in
  parental-lockout — are deleted, with the measured rc 127 stated where the promise stood. Both
  regions carry their original physical line counts (43 and 3; the file is 705 lines before and
  after) so the anchored decision-log pointers below them did not move.
- `factory/DECISIONS/H-0451.md` records the scoping decision, its measurements and its tie-breaks.
- Issue #76 is filed with the question #19 reserved to a person — whether this repository adopts a
  machine reader for hand-off instructions — three options, and the product gate's read-only sweep
  of this tree (8 problems, listed, including two artifacts a porter must not chase).

## What is still owed

- #76 is a person's call: port and adapt the product's gate (its option 2), grow a shape leg for
  `NEXT/*.md` (option 1), or keep convention (option 3). Until it lands, a wave page's shape —
  unit-naming heading, two sections, no bullet above the first heading — is reviewer convention.
- Two product-only sentences the sweep surfaced stand deliberately uncorrected, outside #19's named
  region: `scripts/check-denies.py` "run by `make verify`" (line 46) and Step 2's
  `scripts/check-mutations.py` (lines 139-141). They belong to whoever settles #76 — under option 2
  the adapted gate must refuse them, so they get corrected before any port lands; under the other
  options they are ordinary text work.
- The pull-request body, not this page, is where the shipped head's gate verdict and review read
  stand (#1180).

## Constraints this branch leaves a stranger

- Edits to `.opencode/skills/factory/SKILL.md` must be line-preserving: the gate's census counts 55
  `path:line` pointers aimed at that file, and the nearest anchored ones (`:613`, `:643`) sit just
  below the regions this branch rewrote. Ask with
  `python3 scripts/check-decisions.py --citations .opencode/skills/factory/SKILL.md` before editing.
- #19 closes with this branch's merge (its body names the number); do not reopen it to chase the
  gate port — that is #76's row now.
