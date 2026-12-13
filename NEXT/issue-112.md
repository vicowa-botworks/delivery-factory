# NEXT — `issue-112`, the per-target state box, shipped as `H-0491` on `issue-112`

Written 10 Dec 2026 from the worktree `/home/aibot/prj/wt/issue-112`, branch `issue-112`, off `origin/main` `059c4db9e`, then base-synced the same day to `origin/main` `3542bfc34` by merge `498b272e3`, which brought #114's context brief in. This page is this wave's one file under `NEXT/`; it edits no other wave's. Corrected in place the same day, before the first push: the base-sync facts below, and the two debts the merge and the gate discharged.

## What this wave ships

- The state box — journal, ledger, run directory, worktree claims, HALT — defaults into a per-target home `$FACTORY_STATE_DIR/<repo>/` (`~/.local/state/factory/<repo>/`, honouring `XDG_STATE_HOME`), keyed by `factory_repo_key` under the slug expression the target cache and the #114 brief use. The four knobs keep their answers for anyone who sets them; an owned legacy box beside the code is honoured component by component and never migrated; a foreign box is never adopted; a nameless box keeps today's default exactly.
- `factory/DECISIONS/H-0491.md` (checkpoint `51f3a15c2`) and this hand-off. The migration option and the per-target harness clone are recorded as lost, with the reason each lost.
- `factory/selftest.d/600-per-target-state.sh` — seven legs: disjoint boxes, halt isolation, the upgrade path, the foreign box, the explicit knob, the nameless box, and the belt control (re-default block rewritten away in a copy, same paths for both targets). The file carries the house's `SC2016` disable beside `SC2154,SC2317`: the single-quoted `bash -c` and sed bodies are the inner shell's, and check-shell's first run over the branch named the six places before the header carried it (`a908da1f0`).

## What is owed

- Nothing by this wave. The full `make verify` verdict at the push head rides in the pull request body, per the standing gate rule; the leg-count baseline on this box carries the one environmental systemd leg (`fence parses clean in systemd`, 476-cgroup-constraints) — diff FAIL sets by label, not by count.
- Discharged, measured 10 Dec: #114's `FACTORY_STATE_DIR` binding debt — the sibling branch landed first (PR #118, merged 05:30Z) and the base-sync merge found the blocks identical, not conflicting: the binding is byte-for-byte the same line, at `factory/common.sh:492` on this branch and `:487` on `origin/main`. The line offset is this wave's own five-line snapshot block above it.

## Constraints a stranger would break

- Do not add a migration: the no-auto-move rule is the design (H-0491). An upgrade loses nothing without one.
- Do not unset `FACTORY_STATE_DIR` at the suite door without the re-pin at `factory/selftest.sh`'s fixture box: an unset name still defaults, and the default is the live path (#18's shape, H-0419).
- Leg numbers: this wave takes 600; the next unit counts from 602. (Corrected twice 10 Dec, before the first push. First: #114 merged via PR #118 so main carries 597-599 itself, ceiling 599 not the 598 this line first read. Second: #113 merged via PR #121 carrying 599-watch-verb and 600-watchlist-gate — the 600 number is now shared with this wave's 600-per-target-state, the filenames differ so both are sourced, exactly as main's two 599 files show — while issue-119's open PR #122 reserves 601-h-status-scan-exclusion, so 602 is the next free slot.)