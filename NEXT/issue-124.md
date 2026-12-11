# issue-124

## What this branch shipped

- `factory/dashboard.sh` carries 100755 in the index: the README's `factory/dashboard.sh` and
  `factory/dashboard.sh --json` lines run again, which is the failure #124 reported.
- `factory/selftest.d/602-exec-bits.sh` pins the exec bits of the thirteen scripts the shipped
  tree runs by path, read from the index in both directions: a set member that loses its bit or
  leaves the index reddens the suite, and a script gaining 100755 outside the set reddens too, so
  a new executable surface is recorded in the commit that adds it.
- The audit #124 asked for, recorded in `factory/DECISIONS/H-0500.md`: every other mode in the
  tree is correct as shipped -- sourced libraries (`factory/common.sh`, `factory/watchlist.sh`,
  every `factory/selftest.d/` leg) and interpreter-run scripts (`bash X`, `python3 X` at every
  call site) keep 100644 on purpose. The defect was exactly one file.

## What is still owed

- Nothing measured and left open. The one limit, named: the leg cannot invent a name for a script
  nobody added yet -- a NEW script with a direct-run surface that ships 644 is caught by review,
  not by the gate; the gate catches every mode regression of a script already in the set, and the
  reverse direction records every new 100755 file.
- Environment, found while gating this branch (11 Dec 2026), not fixed here: `/tmp` is a tmpfs
  mounted `usrquota` and sat at ~100% of the aibot quota (1.0G free of 3.4G; 1.3G is
  `/tmp/opencode`, ~430M is dead selftest fixture state from Dec 2-11 runs). The first
  `make verify` died at 982 ok / 1 FAIL on `Disk quota exceeded` in a fixture clone; the
  re-run with `TMPDIR=/home/aibot/factory-verify-tmp` (selftest.sh:162 honors `TMPDIR`; `/` has
  18G free, no quota file) came back 1278 passed / 0 failed. Until a person clears the dead
  fixture state or lifts the quota, every tick that gates on the default `/tmp` can die the same
  way -- the unit has no `rm -rf` verb and the deletes were deliberately not routed around the
  denial.

## Constraints a stranger would break

- `scripts/split-decisions.py` is 100755 while its sibling `scripts/*.py` are 100644; the
  siblings are correct as they are (every call site runs `python3 X`), so do not "normalize" them
  up without a call site that needs it, and do not read split-decisions.py's bit as the rule for
  new scripts.
- A new script the README or a usage line wires for direct execution ships 100755 AND joins the
  set in `factory/selftest.d/602-exec-bits.sh` in the same commit -- the leg refuses both a lost
  bit and an unrecorded executable.