# NEXT — `issue-112`, the per-target state box, shipped as `H-0491` on `issue-112`

Written 10 Dec 2026 from the worktree `/home/aibot/prj/wt/issue-112`, branch `issue-112`, off `origin/main` `059c4db9e`. This page is this wave's one file under `NEXT/`; it edits no other wave's.

## What this wave ships

- The state box — journal, ledger, run directory, worktree claims, HALT — defaults into a per-target home `$FACTORY_STATE_DIR/<repo>/` (`~/.local/state/factory/<repo>/`, honouring `XDG_STATE_HOME`), keyed by `factory_repo_key` under the slug expression the target cache and the #114 brief use. The four knobs keep their answers for anyone who sets them; an owned legacy box beside the code is honoured component by component and never migrated; a foreign box is never adopted; a nameless box keeps today's default exactly.
- `factory/DECISIONS/H-0491.md` (checkpoint `51f3a15c2`) and this hand-off. The migration option and the per-target harness clone are recorded as lost, with the reason each lost.
- `factory/selftest.d/600-per-target-state.sh` — seven legs: disjoint boxes, halt isolation, the upgrade path, the foreign box, the explicit knob, the nameless box, and the belt control (re-default block rewritten away in a copy, same paths for both targets).

## What is owed

- The full `make verify` verdict at the push head is owed to the pull request as a comment, per the standing gate rule; the leg-count baseline on this box carries the one environmental systemd leg (`fence parses clean in systemd`, 476-cgroup-constraints) — diff FAIL sets by label, not by count.
- #114 (the project brief) carries its own `FACTORY_STATE_DIR` binding on the sibling branch; this wave's binding is copied byte-for-byte from it so the two merge clean. Whichever merges second should find the block identical, not conflicting.

## Constraints a stranger would break

- Do not add a migration: the no-auto-move rule is the design (H-0491). An upgrade loses nothing without one.
- Do not unset `FACTORY_STATE_DIR` at the suite door without the re-pin at `factory/selftest.sh`'s fixture box: an unset name still defaults, and the default is the live path (#18's shape, H-0419).
- Leg numbers: main's ceiling is 598, the #114 branch carries 597-599, this wave takes 600. The next unit counts from 601.