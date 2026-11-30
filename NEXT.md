# NEXT — `checks_failing:527`, fourteenth wave, and it ships a diff instead of a park: `H-0430` closes the tick's inherited stdin with `</dev/null` on its own branch `agent/tick-stdin-null`, based on `origin/main` (`8febcf5`), deliberately **not** stacked on the thirteen-deep park chain

Rewritten before the push on 30 Nov (04:20–04:35Z) in a tree that belongs to this row but holds none
of its parks. Carrying every still-true line of `H-0429`'s hand-off that a stranger would otherwise
break, correcting one mechanism that wave stated loosely, and reporting the delta read over all nine
owed artifacts — empty a ninth pass on parental-lockout #527 and a fifth across the nine.

## What this branch ships, and what it deliberately does not

- **Shipped:** one token — `</dev/null` on the dispatcher's tick invoke in `factory/factory.sh` —
  plus `factory/selftest.d/560-tick-stdin-null.sh` (three legs: the fixture proves it can leak, the
  shipped invoke carries the token, the closed-stdin arm dispatches every row and reads none) and
  `factory/DECISIONS/H-0430.md`. Nothing else in `factory/` moved.
- **Why this is the wave that codes instead of parking:** thirteen park branches are open as pull
  requests and not one changed behaviour, the mechanism was already traced by `H-0429` and re-derived
  independently here, and the change is one token whose only proven consumer is the model run.
- **Not shipped, on purpose:** no pin, no test expectation, no label, no `factory/triage.sh` change,
  no tzdata re-pin, and no second redirect on the loop body's `git`/`gh` arms — see the reach section
  for why the trunk edit is not yet a live behaviour change.
- **Base choice, so nobody "fixes" it:** this branch is stacked on `origin/main`, not on
  `agent/parked-row-thirteenth-park` (PR #39). The fix must be mergeable without the doc pile behind
  it; a repair buried at the top of thirteen unmerged parks is a repair nobody can take.
- **Gate:** `make verify` run with the tick's `FACTORY_*` environment stripped (memory: inherited
  `FACTORY_*` changes what the gate checks). It printed `GATE: verify: OK` —
  `factory/selftest.sh: 1135 passed, 0 failed  (fixture root /tmp/plock-factoryselftest-3fU2wa on
  tmpfs, git 2.53.0)`, `make verify` rc=0, run after the commit at `e4d6218`, and the three new legs
  are inside that count. The same command at an earlier commit read `Error 1` / `rc=2`, and that red
  was this branch's own doing: a 21-line comment above the invoke slid 46 `path:line` pointers the
  decision logs aim at `factory/factory.sh`. `H-0430` carries both the rule and the cost.

## What is still owed, all of it

- **The one command that makes this fix real.** The supervisor execs `/home/rodney/prj/delivery-factory-live`
  at `300f2ff` and journals `SUPERVISOR-STALE origin/main is 40 commits ahead; the loop is not running
  merged code` every activation, so until a person runs
  `git -C /home/rodney/prj/delivery-factory-live fetch --prune origin && git -C /home/rodney/prj/delivery-factory-live merge --ff-only origin/main`
  the starvation keeps running the old code. A unit may not write the supervisor's own tree, and the
  pass refuses to do it itself: `SUPERVISOR-FF-REFUSED not-this-pass … is not the checkout this pass
  supervises (/home/rodney/prj/parental-lockout)`, 387 times in the journal, which is the repair path
  `#21` stands open for.
- **The row itself, unchanged and unparkable.** parental-lockout #527 reads `OPEN`/`APPROVED`/
  `UNSTABLE`/`MERGEABLE`, head `2b5780b`, label `question`, `updatedAt 2026-11-30T00:01:46Z` — the
  escalated ask is a tzdata re-pin on the product's trunk, which is not a tick's call. `H-0421`'s
  24 h no-reprint bound on that artifact runs to **2026-12-01T00:01:46Z**; nothing was written on #527
  this wave and nothing should be before that moment except an answer to the question.
- **The delta read, over all nine artifacts, not a sample** (#16 #18 #19 #21 #23 #25 #30 #32 #36,
  comment-by-comment at 03:55Z): the newest write on any of them is #36's 03:32:27Z comment written by
  this row's own identity, so not a delta; the third-party writes are still exactly two — #16
  `agentXBotWorks` "Fixed on PR #24 (H-0418)" (29 Nov 23:33:18Z) and #18 "Fixed on PR #26 (H-0419)"
  (29 Nov 23:59:31Z) — and both remain **unmerged** (#24 `CHANGES_REQUESTED`/`BLOCKED`, #26
  `APPROVED`/`CLEAN`), so #16 and #18 are merge-pending. Do not re-derive either diagnosis.
- **The pile is the queue's other half and no tick can reach it.** Fourteen open harness pull
  requests, eleven of them `APPROVED`/`CLEAN` and merging by hand only, because `factory/triage.sh`
  runs `gh pr list --state open --limit 100` with no `--repo`: the pull-request half of the queue is
  whatever repository the pass stands in, so none of these is a row and no `address_review` tick can
  ever run for them. #24's 5,934-character change request has now waited since 2026-11-30T00:03:22Z.
  Approvals are still landing while this is written (#38 re-approved 03:49:57Z), which means a person
  is working the stack from the top — the fastest route to making this branch land is to merge
  `main`'s own queue, not to add a fifteenth PR.
- **A residual hazard this branch does not close:** the redirect is on the model invoke because the
  live arithmetic (nine workable rows − one read = the eight that arrived) proves nothing earlier in
  `factory_tick` consumed fd 0. That is one night's specimen, not a proof. If a pass ever appends
  *fewer* rows than the queue says are outstanding, widen the redirect to the whole `factory_tick`
  call in the loop and say why.
- **The reviewer ask is still the supervisor's, not anyone's unit.** This branch opened with no
  reviewer request and no verb exists to add one (`FACTORY_REVIEWER=hermesvicowa`,
  `FACTORY_REVIEWER_TEAM=workers`, `#23`).

## Constraints a stranger would break

- **Do not restack this branch onto a park branch.** It is a code change on `origin/main`'s `factory.sh`
  and the parks touch only markdown; restacking it behind them makes the fix unmergeable on its own.
- **Do not "repair" the branch-name mismatch by checking out `agent/split-tool-provenance`.** That is
  parental-lockout #527's head ref name (measured: `gh pr view 527 --repo vicowa-botworks/parental-lockout
  --json headRefName`), merged into *that* repository's trunk as its PR #17; the harness worktree of
  the same name is what the dispatch reuses (issue #16). The instruction's branch is therefore not
  stale-supervisor noise and never was — it is a product-PR branch name applied to a harness tree, and
  the tree's HEAD is whatever the last park left there.
- **Queue rows at the end of a hand-off are harness noise, not work.** This unit's instruction again
  ended with eight `branch_without_pr` rows (seven repo `1692123`, one `1413294`). That is this branch's
  own bug, now fixed in the trunk and not yet in the exec'd checkout; acting on those rows would run
  another unit's ticket in this tree.
- **`make verify` needs the environment scrubbed** (`env $SCRUB make verify`, `SCRUB` over
  `FACTORY_*`) or the gate answers about the installed harness instead of the tree in front of it.
- **Scratch lives only in `$FACTORY_SCRATCH`** (`/tmp/plock-checks_failing-527-*`): the fixtures, the
  mutant copy used as the leg's negative control and the verify log were all outside the tree, because
  one unit's untracked directory froze the whole queue for 7h39m (#415).
