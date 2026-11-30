# NEXT — `checks_failing:527`, shipped as `H-0418` from `agent/harness-stale-journalled`

Rewritten before the final push; an unchanged file is a claim that nothing was learned. Written in
delivery-factory, whose `make verify` has no clause that reads this file — see the last item under
*What is still owed*, because that is a constraint a stranger would break.

## Why a new ref

This unit was dispatched as `checks_failing:527` and handed the branch `agent/split-tool-provenance`.
In this repository that ref name is the head of **merged** PR #17 — a delivery, not open work — so
pushing new content under it would make this work invisible to every queue that reads open pull
requests, which is the trap `AGENTS.md` names ("the same ref name with a merged pull request behind
it"). The tree itself is the wrong repository for the row it was dispatched at, and that is
[#16](https://github.com/vicowa-botworks/delivery-factory/issues/16), not a thing this branch fixes. So
the work ships on its own ref, off `8febcf5`, and says so here.

## What this branch carries

`H-0418`: the escalated harness streak is **journalled**, not only verdicted. `factory_verdict` has
printed `HARNESS-STALE` since #3/H-0408, but only from `factory.sh --status` — a verb the loop, the
unit and the timer never call, so the escalation number a person owes the harness checkout never
reached a journal: measured 29 Nov on the box that runs the timer, `supervisor.harness-streak` read
118 then 119 against reason `harness-behind=40` while `grep -c HARNESS-STALE factory/log/supervisor.log`
read 0 and the same journal carried 374 `SUPERVISOR-FF-REFUSED` lines, all of them the `not-this-pass`
arm. `factory_supervisor_repair` now prints the streak in that arm once it reaches
`FACTORY_STALE_ESCALATE`, naming the command and the protocol, and reads the count *before*
`factory_harness_tally` so a `--dry-run` prints the number the pass it rehearses would print — the
delivery is the refusal's own path (`sup_repair=$(factory_supervisor_repair)`, then `log_event`). Three
legs in `factory/selftest.d/530-harness-stale-journalled.sh`: at the threshold, quiet under it, and
disarmed on a current tree; measured against both builds of the function (parent commit 1 failed of 3,
this commit 3 of 3), so the fixture is shown to plant its own precondition. Twenty-three rows citing
`factory/common.sh` moved +20 with the twenty lines this adds and are re-aimed in the same commit.

## Where it stopped

Open pull request, nothing merged here. The merge is the supervisor's. No reviewer was asked by this
unit: `gh pr edit` is dead wholesale on this account (H-0010, #3348) and the poke owns the ask.

## What is still owed, in the order it blocks

1. **A person owes the box that runs the timer one command**: `git -C
   /home/rodney/prj/delivery-factory-live pull --ff-only`, under the claim protocol, because the pass
   refuses to move a tree it does not own (H-0056) and #489's gate is what enforces that. Live read at
   22:23Z: `HEAD=300f2ff`, `origin/main=8febcf5`, `behind=40`, `streak=119`, `HARNESS-STALE=0`. Every
   activation since the park merged has run 40 commits behind it, and re-dispatched parental-lockout
   #527 twice from that tree (21:54Z, 591 s finished; 22:14Z, this unit).
2. **`H-0417`'s pull-request park is merged but not executed**, so parental-lockout #527 — `OPEN`,
   `APPROVED`, `MERGEABLE`, labelled `question`, checks red on the dead `tzdata` mirror pair — is still
   a row the running triage cannot see the marker on: its `gh pr list` request does not even ask for
   `labels`. One consequence: the escalation this branch adds cannot report from the checkout it is
   meant to fix. After the pull in (1), `grep -c HARNESS-STALE factory/log/supervisor.log` starts
   counting; before it, it reads 0 whatever this code says. The `tzdata` re-pin itself is a maintainer
   call (D-0103, memory #3347 with the measured sha256 pair in #3357).
3. **[#16](https://github.com/vicowa-botworks/delivery-factory/issues/16)** — `factory_worktree` cuts
   and reuses trees from the harness repository, never the dispatch target. Still open, still the
   reason a `checks_failing:527` tick is writing harness code, and it gates any retry of the tz pin.
4. **[#18](https://github.com/vicowa-botworks/delivery-factory/issues/18)** — `factory/selftest.sh`
   lets the ambient `FACTORY_HARNESS` through `pos_install`, so a run from a tick reports the host
   instead of the code under test. This unit's gate had to be taken with `FACTORY_*` scrubbed from the
   environment to be a statement about the code at all; until #18 is fixed, so does every other unit's.
5. **The 2,700 s ceiling** (#301's `exit=124` class) is untouched here. Measured correction worth
   carrying: the `exit=124` tick on this row ran 496 s, not 2,700 — the journal's `TICK-FAILED` line
   prints a canned ceiling sentence, and TICK-START to TICK-DONE is the number to quote.
6. **`.opencode/skills/factory/SKILL.md` tells every unit in this repository to run a script that is
   not in this repository.** Lines 592-602 say to run `bash scripts/check-next-md.sh` before pushing
   and to quote its verdict in the pull-request body, and assert that two clauses of `make verify`
   (`==> hand-off contract`, `==> hand-off file`) run it. Measured 29 Nov at `8febcf5`: that command
   exits 127, `scripts/` holds no such file, `Makefile:9-17` is the whole `verify` target and prints no
   `==>` clause, and `grep -rn 'NEXT.md' Makefile scripts/*.sh` is empty. The script and both clauses do
   exist in parental-lockout (`scripts/check-next-md.sh`, `Makefile:123-124`), which is where this skill
   page was copied from at H-0406. Consequence, stated because the page forbids the wrong reaction: a
   unit that obeys the line either invents a verdict — the #1180 failure the same page names — or spends
   ceiling finding rc=127, and nothing in this repository reads `NEXT.md`, so the shape rules above are
   convention here, not a gate. Filed as delivery-factory #19; porting the checker and its two clauses,
   or scoping the paragraph to say the harness has no machine reader, is a person's call because it
   changes what every future unit's gate means.

## Open work this row now also owns: PR #40

The stdin fix itself (`H-0430`, `</dev/null` on the tick's model run) is a *live pull request* —
[#40](https://github.com/vicowa-botworks/delivery-factory/pull/40), branch `agent/tick-stdin-null`,
branched at `8febcf5` and now carrying this merge. It is not parked; it waits on review. A future
pass that rewrites this file must keep that line true or land the PR first — the row's parks above
describe the harness-streak work, which merged as `H-0418`; the stdin delta is separate and open.
