# NEXT — `checks_failing:527`, fourth wave, shipped as `H-0420` from `agent/checks-failing-527-repark`

Rewritten before the push (29 Nov 23:45–23:55Z), carrying every line of `H-0419`'s hand-off that is still
true, updating the numbers this tick re-measured, and adding the one thing the last three hand-offs did not
say: which work the stale harness tree can actually execute. Written in delivery-factory, whose `make verify`
has no clause that reads this file — see *Constraints a stranger would break*, because that is the thing a
newcomer gets wrong here.

## What this branch ships

`H-0420`: the fourth park of parental-lockout #527, and it changes no pin, no test expectation and no harness
code. Three findings, all measured on this tick:

1. **The vanished `tzdata` pair is pinned on the product repository's trunk, not on the branch.**
   `git -C /home/rodney/prj/parental-lockout show origin/main:.github/workflows/ci.yml` at
   `origin/main = 2adea1ba` prints `TZDATA_VERSION: 2026e-0ubuntu0.26.04.1` at line 114, and that pair
   answers **404 on six of six probes** (`archive.ubuntu.com`, `us.archive.ubuntu.com`,
   `old-releases.ubuntu.com`, both packages) while `2026f-0ubuntu0.26.04.1` answers 200 from both archive
   hosts. So the escalated re-pin is not one row's unblock: every CI run in that repository — every branch
   and every future push to `main` — dies at *Install the pinned tz database* before a test executes, and the
   supervisor merges only what reads clean and green. There is no red specimen on `main` because `main` has
   not run since run `45437705988` at 2026-11-24T16:29:24Z, so the breakage is invisible in `main`'s history
   and arrives with the next push. Today the queue there is one pull request wide (#527 is the only open
   one); the real cost is every row after it.
2. **The row's price, corrected: 5,661 s across nine dispatches, not 4,704 s.**
   `grep -nE 'TICK-(START|DONE|FAILED).*527' factory/log/supervisor.log` counts nine dispatches since
   20:17:31Z — 496 s (`TICK-FAILED exit=124`), 2,055 s, 150 s, 241 s, 591 s, 941 s, 230 s, 957 s, and this
   tick. `H-0419`'s 4,704 s is the first seven; quote 5,661 s.
3. **A stale harness tree damages supervisor-side and unit-side work unequally, and that decides what is
   worth shipping while it waits.** Supervisor-side code runs from the working tree, so trunk's merged fixes
   do not execute: `git show 300f2ff:factory/triage.sh | sed -n '146p'` answers a `gh pr list` projection
   ending `statusCheckRollup` with no `labels`, while this tree carries the same read with `,labels` — the
   park arm that would stop this row's dispatch is merged, shipped and unreachable from the tree that
   dispatches it. Unit-side files are read from the worktree, and a fresh tree is cut from the fetched ref
   (`factory_worktree`'s fallback is `git worktree add -b "$branch" "$path" origin/main`;
   `git merge-base --is-ancestor origin/main HEAD` answers true here). So a `SKILL.md` or `scripts/*` fix
   reaches the next unit today; a `factory/triage.sh` fix reaches nobody.

Also from this tick: **#25**, `check-decisions.py` reads `${REV}:path:line` coordinates, counts them in its
citation total, and never judges their anchors — proved by three probes in the entry, where falsifying a
revision-qualified quote answers `rc 0` while falsifying the same coordinate without its revision answers
`rc 1` naming the row. ~353 rows took that spelling at extraction, so those pointers cannot fail.

## What is still owed, in the order it blocks

1. **A person owes the box that runs the timer one command**: `git -C
   /home/rodney/prj/delivery-factory-live pull --ff-only`, under the claim protocol
   (`factory_tree_claim_check` first, H-0340). Live read at 23:25Z: `HEAD=300f2ff`, `origin/main=8febcf5`,
   `behind=40`, `supervisor.harness-streak=122`, `SUPERVISOR-FF-REFUSED` 377, `HARNESS-STALE` 0. No
   automated component can do this — #21 states the mechanism and three costed ways out. Until it happens
   every tick runs 40 commits of harness fixes behind, `H-0417`'s pull-request park included, so this row
   keeps being dispatched and every harness commit pushed today is inert.
2. **A maintainer owes the `tzdata` answer on parental-lockout #527**, and it has to be written against the
   comment thread, not against `D-0103`: that entry was never committed, so the four options live only in
   the question comment's text. Option 1 (re-cut the pin to `2026f-0ubuntu0.26.04.1`, digests
   `4310a039863c3dbc…` / `abdaa133463f25b4…`, third measurement in `H-0419`) is the only executable one, and
   it moves `internal/schedule`'s candidate-day expectations in the same change (the guard refuses 2026f at
   `America/Havana`). Read it with the blast radius in item 1 of *What this branch ships*: the answer gates
   the repository, not this row.
3. **[#16](https://github.com/vicowa-botworks/delivery-factory/issues/16)** — `factory_worktree` cuts and
   reuses trees from the harness repository, never the dispatch target. Still open, still the reason a
   `checks_failing:527` tick is writing harness code: the dispatched branch name
   `agent/split-tool-provenance` is merged PR #17's head here and #527's head ref in parental-lockout,
   `factory/log/worktree.log` ends `fatal: invalid reference: origin/agent/split-tool-provenance` /
   `Preparing worktree (new branch 'agent/split-tool-provenance')` / `HEAD is now at 037d982`, and all nine
   dispatches of this row ran in that one directory.
4. **[#21](https://github.com/vicowa-botworks/delivery-factory/issues/21)** — no repair path for the
   post-split harness checkout. This tick added the asymmetry (supervisor-side inert, unit-side live) to its
   damage model, with the two commands that show each half.
5. **[#23](https://github.com/vicowa-botworks/delivery-factory/issues/23)** — every unit hits this one:
   Step 5 of this repository's `SKILL.md` cannot be satisfied, because `gh pr review --request` and the
   `gh api .../requested_reviewers` POST are both refused by the agent's permission configuration and
   `gh pr edit --add-reviewer` is `H-0010`'s dead verb. Post the ask as a `gh pr comment` and do not treat
   the missing ask as your slip. **Corrected this tick:** the consequence is not "nobody is asked" —
   `gh pr view 22 --json reviewRequests` at 23:26Z answers team `vicowa-botworks/workers`, so the
   supervisor's poke started the clock on #22 even though no unit could.
6. **[#18](https://github.com/vicowa-botworks/delivery-factory/issues/18)** — `factory/selftest.sh` lets the
   ambient `FACTORY_HARNESS` through `pos_install`, so a run from a tick reports the host instead of the code
   under test. Scrub `FACTORY_*` for the gate, as every unit before you has had to.
7. **[#19](https://github.com/vicowa-botworks/delivery-factory/issues/19)** — `.opencode/skills/factory/SKILL.md`
   tells every unit here to run `bash scripts/check-next-md.sh` and quote its verdict, and asserts two
   `make verify` clauses that read `NEXT.md`. Neither the script nor the clauses exist in this repository.
   This is the live example of item 3 above: a fix here is unit-side, so it would reach the next unit
   immediately — and it is still that unit's row to take, not this one's.
8. **[#25](https://github.com/vicowa-botworks/delivery-factory/issues/25)** — revision-qualified citation
   anchors are read and never judged. Opened by this tick; the cheapest repair (name the bucket, refuse an
   revision absent from `scripts/extraction-commit-map`) and a `factory/selftest.d/` leg that pins both
   directions are in the issue body.
9. **The 2,700 s ceiling** (#301's `exit=124` class) is untouched here, and the correction still stands: the
   `exit=124` tick on this row ran **496 s**, not 2,700 — the journal's `TICK-FAILED` line prints a canned
   ceiling sentence, and TICK-START to TICK-DONE is the number to quote.

## Constraints a stranger would break

- **Nothing in this repository reads `NEXT.md`.** The shape rules above (a heading naming the unit, at least
  two `## ` sections, every bullet under one) are convention here, not a gate — #19. A line another unit
  wrote that is still true belongs in *your* version of this file: deleting it because your branch did not
  write it is the #337 failure, and nothing catches it.
- **Ship on a new ref, never under `agent/split-tool-provenance`.** That name is merged PR #17's head in this
  repository, and pushing new content under a merged ref makes the work invisible to every queue that reads
  open pull requests (`AGENTS.md`'s "branch delivered" trap). This unit pushed to `agent/checks-failing-527-repark`
  (PR #22), whose head this tree's commit already was.
- **Do not push onto `agent/harness-stale-journalled`** (PR #20, `APPROVED` and `CLEAN` at 23:26Z) to add a
  second decision: a push spends the approval it already has. This branch is deliberately stacked on it, and
  pushing here does not touch it.
- **Do not `git pull` the harness checkout while a tick may be running**, and do not widen the #489
  `not-this-pass` gate inside the pass to make the pass do it: H-0056 and H-0408 chose report-without-
  repairing, and H-0418 weighed widening it and withheld it. Claim protocol, `--ff-only` only, never
  `--force` or a rebase.
- **Do not trust a `REV:path:line` anchor to be checked** — #25. If a sentence in a decision entry depends on
  a file this repository does not hold, write the command that opens it beside the coordinate, which is what
  `H-0420` does for `2adea1ba:.github/workflows/ci.yml:114`.
- Run the gate with `FACTORY_*` scrubbed (`env -u FACTORY_HARNESS -u FACTORY_ROOT … make verify`), or its
  selftest legs report this host rather than the code under test (#18).

## Open work this row now also owns: PR #40

The stdin fix itself (`H-0430`, `</dev/null` on the tick's model run) is a *live pull request* —
[#40](https://github.com/vicowa-botworks/delivery-factory/pull/40), branch `agent/tick-stdin-null`,
branched at `8febcf5` and now carrying this merge. It is not parked; it waits on review. A future
pass that rewrites this file must keep that line true or land the PR first — the row's parks above
describe the harness-streak work, which merged as `H-0418`; the stdin delta is separate and open.
