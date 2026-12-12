# issue-126 — the split tool's self-test reads its target from the gate's LOG_REL, not a hardcoded path

## What this branch shipped

- The defect #126 measured: `scripts/split-decisions.py --self-test` hardcoded its fixture's target
  log as `factory/DECISIONS.md` while `split()` refuses any log the importing gate's `LOG_REL` does
  not carry. The tool exists byte-identically in two repositories whose gates read different
  `LOG_REL`s, so the same bytes were green here (20 assertions, 0 failures) and red there
  (`Refuse: not-a-monolith factory/DECISIONS.md is not one of DECISIONS.md`, exit 1) -- reproduced
  11 Dec against a scratch pairing the tool with parental-lockout's own gate (`LOG_REL` of one
  entry since the harness extraction, D-0103). No gate runs the self-test in either repository, so
  nothing had noticed.
- The fix, in one file at effect commit `1213a3477`: the target is `gate.LOG_REL[-1]` read at run
  time, every fixture path is an `@log@` token filled from it, the entry dir is derived from the
  target's stem, and the second-log fixture is written and its pointer asserted only when the gate
  carries a second log. Both refusal scenarios derive from the same target. The derivation reads
  the same gate object `main()`'s `--log` choices already read, and a gate shape it cannot answer
  for fails loudly (a refusal or an exception), never silently.
- `factory/DECISIONS/H-0501.md` in the effect commit, per the issue's own instruction: the entry
  with what lost -- the skip shape passes by refusing the fixture's own log, the first-entry
  re-point inverts this repository's fixture for no coverage, and the Makefile wiring is a later
  unit by prescription (#536 and D-0109 both say the fix lands first).
- The two gates' shared machinery -- `parse`, `scan_citations`, `tree_files`, `tree_index`,
  `log_paths`, `entry_dir_files`, `resolve_citation`, `CITATION`, `ENTRY`, and the
  revision-qualification rule -- was compared function by function (AST) and found identical, so
  `LOG_REL` is the whole difference the self-test can observe.

## Measured, at the fix's head

- Criterion 1: `python3 scripts/split-decisions.py --self-test` in this repository --
  `self-test: 20 assertion(s), 0 failure(s)`, exit 0.
- Criterion 2: the same bytes against a one-entry `LOG_REL` gate shape (parental-lockout's shape
  today, its own `check-decisions.py` paired with the fixed tool in a scratch tree) --
  `self-test: 19 assertion(s), 0 failure(s)`, exit 0. The 19-vs-20 is the cross-log scenario, the
  one shape a one-entry gate cannot express; H-0501 and the docstring name it in as many words.
- Full gate: `make verify` -- `factory/selftest.sh: 1278 passed, 0 failed, 0 unknown`, make rc=0,
  run twice, the second run capturing the true rc (the first was piped through `tail`, whose status
  is not make's). `python3 scripts/check-decisions.py` -- 553 entries, every one with its fields;
  citation debt unchanged at 361 owed / 0 refused (the entry adds no `path:line` citations); rc=0.
- The entry's first draft carried a `Chose:` defect the gate caught at the standalone run *after*
  the effect commit: commentary ran `;` straight off the recorded option -- the rule is verbatim
  option plus a space. The fix lands in a follow-up commit together with this page's correction of
  that sentence; `check-decisions.py` was re-measured green at the corrected tree, and the full
  suite re-run at the corrected head (the measurements below are that head's).

## What is still owed, all of it, none silent

- Wiring: no gate runs `--self-test` in either repository. That is a later unit by prescription
  (#126 itself, parental-lockout #536, D-0109); this branch is the fix the wiring would guard.
- The carry: parental-lockout's vendored `scripts/split-decisions.py` still carries the old bytes
  and stays red under its own gate until the carry lands. The H-0416 carry rule keeps the two copies
  byte-identical; the maintainer directive on #536 ("we no longer maintain delivery factory or
  delivery-factory like elements in this repo") puts the hand-back decision outside this unit.
- Environment, not code: this box's aibot usrquota on the `/tmp` tmpfs is near-full (recorded in
  `NEXT/issue-124.md`). Any run that mktemps needs `TMPDIR` on `/` -- the id allocator's blob temp
  (`next-decision-id.sh` honours it) and the self-test's own `mkdtemp` both do. A run without it
  fails with thousands of `printf: write error: Disk quota exceeded` lines and a union computed
  blind; the clean re-run with `TMPDIR=/home/aibot/factory-verify-tmp` answered the same id.

## Constraints a stranger would break

- The self-test's target and entry dir come from the gate's `LOG_REL` and its stem. A fixture that
  hardcodes either path is red under the other gate shape -- that is the defect #126 fixed, and the
  self-test is now the tripwire for a regression in it.
- Under a one-entry gate the cross-log assertion does not run: 19 assertions against 20 is that
  scenario, not a regression. The docstring and H-0501 say so; a count that changes shape-to-shape
  reads as a defect unless the entry names which scenario differs.
- A `Chose:` line must be a recorded option verbatim followed by a space, commentary after;
  `scripts/check-decisions.py` refuses any drift and the refusal names the option list.