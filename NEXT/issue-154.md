# issue-154 -- the dashboard's local probe reads the #112 state box; the legacy paths are gated to the tree's own origin (H-0521)

## What this branch delivered

- The local probe resolves the state box with the same expression `factory_state_home`
  derives -- the origin URL under `factory_repo_key` under `factory_slug`, `!` folded --
  and reads the box's HALT, run lock and journal first. The checkout-local
  `factory/{log,run,HALT}` paths stay as the fallback for a tree that has never
  moved: read, never adopt, never create. The slug comes from the SAME target URL
  the row's `repo` field derives from, so a row's box and its repository can never
  name different repositories.
- The ownership gate (`factory/dashboard.sh:381`): the legacy fallback is set only
  when the target URL is empty or equals the checkout's own origin. A unit whose
  `FACTORY_ROOT` names another repo reads that repo's box and never the legacy paths
  beside the code it runs from -- #112's ownership rule on the read side.
- Decision H-0521 (checkpoint `b8f8b84f4`): the probe MIRRORS common.sh's derivation
  rather than sourcing it -- sourcing common.sh from a linked worktree can exit at
  its no-target door, and a dashboard is a reader. What lost: sourcing common.sh,
  a hand-set state-home knob, and box-only reading (which darkens every tree that
  has not moved). The mirror is pinned against `factory_slug`/`factory_repo_key`
  themselves in the new leg.
- New leg `factory/selftest.d/610-dashboard-state-box.sh`, five legs: the slug mirror
  on both URL dialects, case and the empty answer; a box whose content differs from
  its legacy decoys answering the BOX (HALT reason, last TICK line rather than the
  last journal line, lock holder); the no-box fallback; the empty-state-home control
  (H-0184 shape); and the gate -- a repointed target reads its own box, and with no
  box for it the checkout's legacy HALT does not answer.
- Measured after the change, from this worktree, the probe answering the live
  checkout: `last_tick` = `2026-12-19T17:44:57Z TICK-START unclaimed:154`,
  `pass_running` = true, `lock_holder` = `2052570:bash` -- the very row that
  answered `?` and `idle` before. The legacy paths answer neither: the checkout's
  journal is 8 days stale and its `run/lock` and `HALT` do not exist (measured
  against `~/.local/state/factory/github.com-vicowa-botworks-delivery-factory/`,
  which holds the live journal and the lock).
- Line-count neutrality: the only citation to `factory/dashboard.sh` in either log
  is H-0500's at `:1203` ("usage: factory/dashboard.sh [flags]"). The diff above it
  is line-count neutral (151 added / 151 removed, the additions bought back from
  uncited comment zones); the usage line reads 1203 before and after, and
  `check-decisions.py` answers rc 0 with the debt holding at 361.

## What this branch did not deliver

- No write side: the dashboard still never adopts, re-points or creates. The remote
  rows and the `--publish` path are untouched, and the `repo`/`repo_source` fields
  keep their existing derivation.
- Issue #154 is not closed here: a unit stops at the open pull request, and the
  merge belongs to the supervisor.
- The branch is NOT synced onto the current `origin/main`: PR #155 (the registry,
  H-0520) landed while this unit was in flight. Zero file overlap -- #155 touched
  `NEXT/issue-153.md`, `factory/DECISIONS/H-0520.md` and
  `factory/dashboard-registry.conf` -- so the merge is expected clean.

## What is still owed

- The merge and the issue's close belong to the supervisor.
- The gate compares the two origin URLs VERBATIM: a repoint across URL dialects
  (SSH vs HTTPS for the same repo) closes the fallback. That is the conservative
  side -- the box still resolves from the target -- but if it ever answers wrong,
  normalising the comparison is a follow-up decision, not a silent change.

## Constraints a stranger would break

- `factory/dashboard.sh` carries H-0500's citation at `:1203`: any edit above it
  must be line-count neutral inside the cited range, or `check-decisions.py`
  refuses the entry (no line window exists for anchored citations).
- The 610 leg pins the slug mirror against common.sh's own `factory_slug` /
  `factory_repo_key`: changing the derivation in `common.sh` without re-pinning the
  mirror reddens the suite instead of silently re-keying every box.
- Leg fixtures live under the suite's `$work` and the dispatch's scratch only;
  nothing untracked inside the tree (#415's class froze the queue 7h39m).
