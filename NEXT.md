# NEXT — `checks_failing:527`, third wave, shipped as `H-0419` from `agent/checks-failing-527-repark`

Rewritten before the push, carrying every line from `H-0418`'s hand-off that is still true and updating
the numbers this tick re-measured (29 Nov 22:56–23:35Z). Written in delivery-factory, whose `make verify`
has no clause that reads this file — see *Constraints a stranger would break*, because that is the thing
a newcomer gets wrong here.

## What this branch ships

`H-0419`: the third park of parental-lockout #527, with the option set corrected rather than restated.
Three findings, all measured on this tick: the pinned `2026e-0ubuntu0.26.04.1` pair now answers **404 on
six of six probes** across `archive.ubuntu.com`, `us.archive.ubuntu.com` and `old-releases.ubuntu.com`,
so the "keep a `2026e` database" answer is dead and only the `2026f` re-pin is executable — its two
authorised digests re-fetched and byte-identical, third independent measurement; the escalated question
on #527 **points at `DECISIONS/D-0103.md`, which exists on no ref this box holds** (the branch's whole
diff against `main` is nine added lines in `scripts/split-decisions.py`), because the tick that wrote the
ask died on `TICK-FAILED exit=124` between its comment and its commit; and the repair the harness prints
for its own stale tree is unreachable for every automated component — the pass by
`SUPERVISOR-FF-REFUSED not-this-pass`, a unit by the fact that a fast-forward is only safe at the instant
no tick exists. Filed as delivery-factory **#21** with the cost attached: this row was dispatched **eight
times** between 20:17Z and 22:56Z, 4,704 s of ceiling before this tick started.

No code changed here, and no pin: the pin is the escalated decision and the marker on #527 says so.

## What is still owed, in the order it blocks

1. **A person owes the box that runs the timer one command**: `git -C
   /home/rodney/prj/delivery-factory-live pull --ff-only`, under the claim protocol (`factory_tree_claim_check`
   first, H-0340). Live read at 23:10Z: `HEAD=300f2ff`, `origin/main=8febcf5`, `behind=40`,
   `supervisor.harness-streak=121`, `HARNESS-STALE=0`, `SUPERVISOR-FF-REFUSED not-this-pass=376`; the
   checkout's reflog stops at a hand move on 28 Nov 21:45Z. No automated component can do this — #21
   states the mechanism and the three costed ways out. Until it happens every tick runs 40 commits of
   harness fixes behind, `H-0417`'s pull-request park included, so this row keeps being dispatched.
2. **A maintainer owes the `tzdata` answer on parental-lockout #527**, and the answer has to be written
   against the comment, not against `D-0103`: that entry was never committed, so the four options live
   only in the question comment's own text. Option 1 (re-cut the pin to `2026f-0ubuntu0.26.04.1`, digests
   `4310a039863c3dbc…` / `abdaa133463f25b4…`, re-measured 29 Nov 22:58Z) is the only executable one, and
   it still moves `internal/schedule`'s candidate-day expectations in the same change (the guard refuses
   2026f at America/Havana).
3. **[#21](https://github.com/vicowa-botworks/delivery-factory/issues/21)** — the post-split harness
   checkout has no repair path. Opened by this unit, labelled `bug`, three options costed.
4. **[#23](https://github.com/vicowa-botworks/delivery-factory/issues/23)** — **every unit hits this one**:
   Step 5 of this repository's `SKILL.md` cannot be satisfied, because `gh pr review --request` and the
   `gh api .../requested_reviewers` POST are both refused by the agent's permission configuration and
   `gh pr edit --add-reviewer` is `H-0010`'s dead verb. So your pull request will open with an empty
   `requested_reviewers` list no matter what you do: post the ask as a `gh pr comment` naming the reviewer,
   say so in the hand-off, and do not treat the missing ask as your slip. #22's comment thread carries the
   receipts.
5. **[#16](https://github.com/vicowa-botworks/delivery-factory/issues/16)** — `factory_worktree` cuts and
   reuses trees from the harness repository, never the dispatch target. Still open, still the reason a
   `checks_failing:527` tick is writing harness code: the branch this tick was handed is
   `agent/split-tool-provenance`, which is merged PR #17's head here and #527's head ref over in
   parental-lockout, and the tree's upstream is `origin/agent/harness-stale-journalled`, another unit's
   pull request.
6. **[#18](https://github.com/vicowa-botworks/delivery-factory/issues/18)** — `factory/selftest.sh` lets
   the ambient `FACTORY_HARNESS` through `pos_install`, so a run from a tick reports the host instead of
   the code under test. This unit's gate had to be taken with `FACTORY_*` scrubbed from the environment;
   until #18 is fixed, so does every other unit's.
7. **[#19](https://github.com/vicowa-botworks/delivery-factory/issues/19)** — `.opencode/skills/factory/SKILL.md`
   tells every unit here to run `bash scripts/check-next-md.sh` and quote its verdict, and asserts two
   `make verify` clauses that read `NEXT.md`. Neither the script nor the clauses exist in this repository
   (`ls scripts/check-next-md.sh` → no such file; the whole `verify` target is `Makefile:9-17`); both live
   in parental-lockout, where the page was copied from. So never quote a verdict from that script in a
   delivery-factory pull request — quote `rc=127` and cite #19.
8. **The 2,700 s ceiling** (#301's `exit=124` class) is untouched here. Carry the correction: the
   `exit=124` tick on this row ran **496 s**, not 2,700 — the journal's `TICK-FAILED` line prints a canned
   ceiling sentence, and TICK-START to TICK-DONE is the number to quote.

## Constraints a stranger would break

- **Nothing in this repository reads `NEXT.md`.** The shape rules above (a heading naming the unit, at
  least two `## ` sections, every bullet under one) are convention here, not a gate — #19. A line another
  unit wrote that is still true belongs in *your* version of this file: deleting it because your branch
  did not write it is the #337 failure, and nothing catches it.
- **Ship on a new ref, never under `agent/split-tool-provenance`.** That name is merged PR #17's head in
  this repository, and pushing new content under a merged ref makes the work invisible to every queue
  that reads open pull requests (`AGENTS.md`'s "branch delivered" trap).
- **Do not push onto `agent/harness-stale-journalled`** (PR #20, `APPROVED`, `CLEAN` at 22:46Z) to add a
  second decision: a push spends the approval it already has. This branch is deliberately stacked on it
  — its own content is the one commit `H-0419` — and the pull-request body says so.
- **Do not `git pull` the harness checkout while a tick may be running**, and do not widen the #489
  `not-this-pass` gate inside the pass to make the pass do it: H-0056 and H-0408 chose report-without-
  repairing, and H-0418 weighed widening it and withheld it. Claim protocol, `--ff-only` only, never
  `--force` or a rebase.
- Run the gate with `FACTORY_*` scrubbed (`env -u FACTORY_HARNESS -u FACTORY_ROOT … make verify`), or its
  selftest legs report this host rather than the code under test (#18).
