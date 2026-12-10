# issue-115 — the instance dashboard branch

## What this branch shipped

- `factory/dashboard.sh` — the read-only instance dashboard: one table or `--json`
  over every registered instance and every project's queue. Per instance: pass
  running, HALT, armed timer state, last tick, origin state, queue depth. Per
  project: open issues and PRs, last activity, the anonymous rate budget (C1,
  `45a1ce481`, H-0492).
- `factory/dashboard-registry.conf` — the registry file. The read is fail-closed: a
  line the dashboard cannot read is refused with its line number, because a registry
  line the operator believes must not pass silently.
- `c1c90cf8f` — the armed unit's service is named only on a match: a loop variable
  that survived the loop unmatched let every checkout read some other instance's
  unit; the fixture saw the live box's `FACTORY_ROOT` as its own before this landed.
- The publish path and the remote reads (C2, `e3f9eff7a`, H-0493): `--publish`
  chains a JSON snapshot onto `refs/heads/h-status-<name>`, append-only, never
  forced, git-first with the broker's push as the fallback door; a remote instance is
  read through a throwaway fetch into FETCH_HEAD and rendered as-of its publish with
  its age labelled; an unreachable ref is an error row, not an empty one.
- The rate budget (C3, `f90bab473`, H-0494): a run-wide `X-RateLimit-Remaining`
  ledger, a per-box labelled cache under the state home with a 600 s TTL,
  `--cache-only` and `--fresh` as the two explicit answers to cache-or-not, and a
  refusal that names both the budget and the cache's state.
- Leg `factory/selftest.d/600-dashboard-read-path.sh` — six legs against fixtures
  only (empty units dir, dead API port, scratch registry and cache): the registry's
  refusals, the fixture checkout's fields, the budget arithmetic, the cache's TTL,
  `--cache-only`'s answer, and the read-only pin with a mutant control that demands
  the scan can go red.
- Docs: the "Watching every instance" subsection of `README.md` and the
  `## The instance dashboard` section of `docs/factory.md`, placed at EOF — the
  decision logs cite into the middle of that file and an append there moves no line;
  the first placement landed mid-file and the citation gate refused 31 anchored
  pointers, measured before the move.

## What is still owed

- The triage guard for `h-status-*` refs: measured collision — an orphan status ref
  materialized by a full fetch reads as `branch_without_pr` ("content not comparable
  to main") in `factory/triage.sh` on every pass after the first publish. Filed as
  #119; deliberately left out of this branch's scope by H-0493.
- No cadence is wired: the dashboard is an operator-run tool. A timer running
  `--publish` on an interval is an operator decision and is not shipped here.
- The broker's fallback door is measured only as its contract: `abox push` to a real
  `owner/name` origin has not been exercised from this branch (the fixture exercised
  the git path against a local bare origin; publishing to a real origin is an
  operator act, and the allowlist's `refs/heads/h-*` coverage is read, not pushed).

## Constraints a stranger would break

- Never `--force` the status ref: the append-only chain is the race-loss design
  (H-0493), and leg 600's read-only pin refuses a force push in text and in a
  mutant.
- The registry read is fail-closed: do not loosen the parse to admit a line you do
  not like — the refusal naming the line is the feature.
- The cache lives under the state home, never inside a tree: a probe that writes
  into a checkout can leave untracked dirt, and untracked dirt in a worktree halts
  every queued unit (#415).
- A cached or published row is never presented as live: the label (`cache(<age>s)`,
  as-of publish) is the honesty, and the leg pins it.
- `docs/factory.md` is cited by the decision logs: append at EOF, or run
  `python3 scripts/check-decisions.py --citations docs/factory.md` first — the
  "ask what you are about to move" rule of AGENTS.md, measured on this branch.