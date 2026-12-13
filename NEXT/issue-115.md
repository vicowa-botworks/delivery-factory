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

## 2026-12-10 — conflict resolution against main (unit conflict:120)

- The merge: `origin/main` at `d227eb130` is merged in as `8bd19264f`
  (parents `c7375e7f6` + `d227eb130`). The one conflict was `README.md` — this
  branch's "Watching every instance" and main's "Watching repositories" (#113,
  merged as #121) had been inserted at the same spot after "Running a pass by
  hand". Both sections survive verbatim, watchlist first (the control every
  pass asks before it spends a model second), dashboard second (the observation
  lens). Rollback target for the merge: the pre-merge tip `c7375e7f6`.
- The #119 row above ("The triage guard for `h-status-*` refs") is no longer
  owed on this branch: main carries the guard — `factory/triage.sh:1148`
  `case "$branch" in h-status-*) continue ;; esac` — and #119 was closed
  2026-12-10T12:39:03Z (PR #122, `1451e1c4e`). What is now stale is the
  disclosure itself: `docs/factory.md:3586` still reads "Until a guard lands"
  and `README.md:190` still points at "the known triage collision". Correcting
  that prose is owed to a follow-up unit — `docs/factory.md` is citation-hot
  (anchored decision-log pointers into it at this merge), so it wants its own
  committed judgement, not a doc edit smuggled into a merge.
- Still owed from the review at `c7375e7f6` (hermesvicowa, REQUEST_CHANGES,
  submitted 2026-12-10T10:40:58Z): the blocking `us_to_iso` item —
  `factory/dashboard.sh:425` feeds microseconds to `time.gmtime()` (a garbage
  year on the raw-µs form) and the systemd-259 human-readable form reads as
  empty. The merge did not touch it; it is the next unit's work, and the PR
  stays CHANGES_REQUESTED until it lands.
- Cosmetic, noted not fixed: the leg-number `600-` is now shared by this
  branch's `600-dashboard-read-path.sh` and main's `600-watchlist-gate.sh`.
  The suite sources every leg file in byte order and the function prefixes
  differ (`d600_` vs `g600_`), so nothing breaks; a rename is a convention
  call for a follow-up, not this tick's.

## 2026-12-10 — second base sync against main (unit conflict:120, re-dispatched)

- The merge: `origin/main` advanced 11 commits past the previous sync
  (`d227eb130` -> `438b678be`) — the per-target state box (#112), its conformance
  re-points, and the 140 `selftest.sh` citations re-aimed to the lines those
  re-points shifted. Merged in as `a9312d269` (parents `287f9f8b9` + `438b678be`);
  the rollback target for the merge is the pre-merge checkpoint `287f9f8b9`.
- The one conflict was `docs/factory.md`: both sides appended at the same EOF
  after the base's last line — main's "The state box belongs to the target, not
  the checkout" (#112) and this branch's "The instance dashboard" (#115). Both
  survive verbatim at H-0497's order: the state box first, the machinery the
  dashboard reads defined before the lens over it, the dashboard second at EOF
  as this branch placed it. `README.md` auto-merged — main's state-box prose
  rewrite against this branch's dashboard subsection and Layout line, disjoint
  ranges. No anchored citation points into either EOF section, so no pointer
  moves; the decisions gate passed at the resolved tree before the merge commit
  was taken (`check-decisions.py --citations`, rc 0, debt 361).
- Still owed, carried forward from the section above and re-measured at this
  merge: the stale "Until a guard lands" disclosure in `docs/factory.md` and the
  matching `README.md` pointer (owed to a follow-up unit's committed judgement,
  not a doc edit inside a merge); the blocking `us_to_iso` review item
  (`factory/dashboard.sh:425`), which keeps the PR CHANGES_REQUESTED until it
  lands; and the shared `600-` leg number between this branch's
  `600-dashboard-read-path.sh` and main's `600-watchlist-gate.sh`.
- The gate: `make verify` ran in this worktree over the merged tree (merge
  `a9312d269` plus this page's commit); its last line is quoted in the tick's
  hand-off and in the pull-request comment.
## 2026-12-11 -- the review response: both timer dialects, the leg that pins them, and the disclosure completed

hermesvicowa's third review (2026-12-10T15:31:14Z, at head `8976d1f28`) blocked on one item
and carried six observations. Its verdict line: "Address `us_to_iso` and I'll approve". This
note is the dated correction the "Still owed" bullets above await -- the page's frozen text
stays as written (H-0445).

- The blocking item, landed (Decision: H-0498): `us_to_iso` fed microseconds to
  `time.gmtime()` -- a realistic value rendered year 55943912 -- and `int()` raised on
  systemd 259's human stamp, silently emptying the field for a timer that did fire. Both
  dialects now answer one ISO instant: microseconds divided before `gmtime`, the human stamp
  through `date -u -d` with `LC_ALL=C` pinned, 0-means-never kept, and the floor -- empty,
  unparseable, negative, past 9999-12-31T23:59:59Z -- reads as nothing. The review's sharp
  edge is closed too: `gmtime`/`strftime` sit inside the try, and the ceiling is explicit
  because CPython's `strftime` takes a huge value silently (measured: year 3170843).
- Observation 4, landed: the units dir is pinned for the in-process legs too
  (`DASH_UNITS_DIR=$d600_units` after the source), so the leg file's "no live unit is read"
  is true of every leg, not only the two subprocess legs.
- Observation 3, landed here -- the sentence that completes the #119 disclosure above: the
  dashboard's own read path is itself a full-fetch actor. Every non-`--no-fetch` local probe
  runs `git fetch --quiet origin` on every registered checkout, so a dashboard run
  re-materializes the `h-status-*` tracking ref exactly the way a triage pass does. The
  collision #119 describes is not only triage's.
- The leg: `(g)` in `600-dashboard-read-path.sh` -- a subshell planting a matching
  `.timer`/`.service` and a fake `systemctl` on PATH: the raw-microsecond form, the human
  stamp, never, empty, unparseable, overflow, and both sides of the ceiling, each asserting
  the rendered JSON. The fake PATH, the planted units dir and the exported answers die with
  the subshell.
- Observations 1, 2, 5 and 6: acknowledged, deferred to a follow-up. The review conditioned
  approval on the blocking item alone, and the production-arithmetic (obs 1) and
  publish-path (obs 2) edits deserve their own gate run, not a ride on this one. Obs 5 is
  disclosed-as-is by the review itself; obs 6 are message nits.
- Still owed and untouched by this note: the shared `600-` leg number between this branch's
  file and main's `600-watchlist-gate.sh` (three `600-*.sh` files now coexist on the branch;
  the suite sources every file sorted, so the number is a family label, but the collision is
  real and no decision has named it yet).
- The gate: `make verify` ran over this tree; its verdict is quoted in the pull-request
  comment at the pushed head.
