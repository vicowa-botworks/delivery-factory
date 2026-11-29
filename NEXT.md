# NEXT — `checks_failing:527`, fifth wave, shipped as `H-0421` from `agent/parked-row-quiet-park`

Rewritten before the push (29 Nov 23:55–00:05Z), carrying every line of `H-0420`'s hand-off that is still
true, correcting the row's price with a real count, and adding the thing four hand-offs did not say: this
row's red check is a **frozen** conclusion, and one named person-command — not a fifth receipt — is what
ends it. Written in delivery-factory, whose `make verify` has no clause that reads this file — see
*Constraints a stranger would break*.

## What this branch ships

`H-0421`: the fifth park of parental-lockout #527. No pin, no test expectation, no label, no harness code.
Four findings, all measured on this tick (23:49–23:59Z):

1. **The red row is a frozen verdict, and a unit cannot refresh it.**
   `gh run list --repo vicowa-botworks/parental-lockout --branch agent/split-tool-provenance --limit 5`
   answers two runs: `46305187679` `cancelled` at head `4d234aa` (20:12:32Z) and `46306316816` `failure` at
   `2b5780b` (20:24:20Z). Nothing has been re-attempted since, and nothing can be from this side — the step
   that dies is the pre-gate deb fetch, ahead of the branch's nine-line diff. So `checks_failing` here is
   one 3 h 25 m-old conclusion being re-handed-out, which is why
   `factory/triage.sh:609` "a check concluded failure ($merge_state)" is the sentence that opens the tick.
2. **The fast-forward is the only lever on this row, proved from bytes.** The `factory/triage.sh` the
   running tree checks out is blob `b23329c`; `git -C /home/rodney/prj/delivery-factory-live cat-file -p
   b23329c | sed -n '146p'` ends `statusCheckRollup 2>/dev/null) ||` — no `labels` field, so the park arm
   has no marker column. Trunk's file is blob `5d876f1`: its projection is
   `factory/triage.sh:157` ",statusCheckRollup,labels 2>/dev/null) ||" and its arm reaches
   `factory/triage.sh:604` "with its checks red: a human owes this one a decision, so nothing is dispatched"
   — `emit pr … parked` then `continue`. #527 meets all three predicates (checks red, marker =
   `bash factory/escalation-label.sh` = `question`, `reviewDecision=APPROVED` so no change request postdates
   the head). The harness says it too: `factory/common.sh:4843` "parental-lockout #527 was parked by
   `8febcf5`," — PR #17's merge, the current `origin/main`.
3. **#16, caught inside a single tick.** This tick's prompt carried triage's `branch_without_pr` rows for
   **eight** branches with content ahead of `main` and no open PR — `local/e2e-rig` largest at 58 files
   across 11 commits — while fencing the tick to a harness-repository tree. Seven of the eight names are in
   the product checkout (`git -C /home/rodney/prj/parental-lockout branch --list 'backup*' 'local/*'
   'preserve/*' 'wip/*'`) and none in `/home/rodney/prj/delivery-factory-live`; the eighth
   (`wip/issue-204-nav-preserved`) is the row the scan marks `(origin)`. The class is workable —
   `factory/factory.sh:23` "branch_without_pr  assess stranded work    one tick" — so there is dispatchable
   stranded work in the product repository this tree cannot reach.
4. **`gh api` is refused whole, for reads too.** `gh api repos/.../issues/527/comments` answers `Permission
   denied: shell`, and a chain in which only the *third* stage held `gh api` printed nothing at all — the
   refusal is textual and kills every stage. The surviving thread read is `gh pr view <n> --json
   comments,reviews`. This widens #23 beyond the reviewer ask.

Also corrected: the row's price, counted by pairing `TICK-START`/`TICK-DONE` rather than `grep -c` —
**nine completed dispatches, 6,535 s** (496 s `TICK-FAILED exit=124`, 2,055, 150, 241, 591, 941, 230, 957,
874), plus this tenth. `H-0420`'s 5,661 s is the first eight of those nine.

## What is still owed, in the order it blocks

1. **A person owes the box that runs the timer one command**: `git -C
   /home/rodney/prj/delivery-factory-live pull --ff-only`, under the claim protocol
   (`factory_tree_claim_check` first, H-0340). Read at 23:25Z: `HEAD=300f2ff`, `origin/main=8febcf5`,
   `behind=40`, `supervisor.harness-streak=122`, `SUPERVISOR-FF-REFUSED` 377+, `HARNESS-STALE` 0 — the
   marker `H-0418` added exists only in trunk, so nothing running writes it. No automated component can do
   this (#21 states the mechanism and three costed ways out). Finding 2 above is the new sentence: this
   command is not hygiene, it is what converts `checks_failing:527` into `parked`.
2. **A maintainer owes the `tzdata` answer on parental-lockout #527**, written against the comment thread,
   not against `D-0103` — that entry was never committed (`check-decisions.py` now lists `D-0103` among the
   ids no entry carries), so the four options live only in the question comment's text. Option 1 (re-cut the
   pin to `2026f-0ubuntu0.26.04.1`, digests `4310a039863c3dbc…` / `abdaa133463f25b4…`, third measurement in
   `H-0419`) is the only executable one and moves `internal/schedule`'s candidate-day expectations in the
   same change (the guard refuses 2026f at `America/Havana`). Re-probed this tick: `2026e` 404 on six of six,
   `2026f` 200 from both archive hosts and 404 from `old-releases`, which carries no 26.04 row. The blast
   radius is that repository's whole CI, not this row — the pin is on its trunk
   (`git -C /home/rodney/prj/parental-lockout show origin/main:.github/workflows/ci.yml | sed -n '114p'` at
   `2adea1ba`, `TZDATA_VERSION: 2026e-0ubuntu0.26.04.1`).
   **Readability budget for the next pass:** that thread is 16,756 characters across seven comments against
   a 2,028-character question. Do not add a copy of the option list.
3. **[#16](https://github.com/vicowa-botworks/delivery-factory/issues/16)** — `factory_worktree` cuts and
   reuses trees from the harness repository, never the dispatch target. Still open, PR #24 in review;
   finding 3 is this defect observed inside one tick (scan of the product repository, tree of the harness
   repository), and it is on that issue now.
4. **[#21](https://github.com/vicowa-botworks/delivery-factory/issues/21)** — no repair path for the
   post-split harness checkout. Carries the supervisor-side/unit-side asymmetry (`H-0420`) and now the
   blob-pair proof that the fast-forward is the only lever on this row.
5. **[#23](https://github.com/vicowa-botworks/delivery-factory/issues/23)** — Step 5 of this repository's
   `SKILL.md` is unsatisfiable: `gh pr review --request` and the `gh api .../requested_reviewers` POST are
   refused by the agent's permission configuration and `gh pr edit --add-reviewer` is `H-0010`'s dead verb.
   Post the ask as a `gh pr comment` and do not treat the missing ask as your slip; the supervisor's poke has
   been observed landing (`gh pr view 22 --json reviewRequests` answers team `vicowa-botworks/workers`).
   This tick widened it to read-only `gh api` GETs — finding 4.
6. **[#18](https://github.com/vicowa-botworks/delivery-factory/issues/18)** — `factory/selftest.sh` lets the
   ambient `FACTORY_HARNESS` through `pos_install`, so a run from a tick reports the host instead of the code
   under test. Scrub `FACTORY_*` for the gate, as every unit before you has had to.
7. **[#19](https://github.com/vicowa-botworks/delivery-factory/issues/19)** — `.opencode/skills/factory/SKILL.md`
   tells every unit here to run `bash scripts/check-next-md.sh` and quote its verdict, and asserts two
   `make verify` clauses (`==> hand-off contract`, `==> hand-off file`). Neither the script nor the clauses
   exist in this repository (`rc=127`; `Makefile:9-17` is the whole `verify` target). **This is a person's
   decision, not a tick's** — the issue says so in terms, because either repair changes what every future
   unit's gate is. So never quote a `check-next-md` verdict in a delivery-factory pull request, and do not
   "help" by picking either option in a `checks_failing` tick.
8. **[#25](https://github.com/vicowa-botworks/delivery-factory/issues/25)** — `check-decisions.py` reads
   `${REV}:path:line` coordinates and never judges their anchors (falsify one, rc 0; falsify the same
   coordinate without its revision, rc 1). Until it is fixed, any `REV:` pointer you write is unguarded:
   write the command that opens it beside the coordinate.
9. **The 2,700 s ceiling** (#301's `exit=124` class) is untouched here, and the correction still stands: the
   `exit=124` tick on this row ran **496 s**, not 2,700 — the journal's `TICK-FAILED` line prints a canned
   ceiling sentence, and TICK-START to TICK-DONE is the number to quote.

## Constraints a stranger would break

- **A repeat pass on a parked row posts only what the answerer does not already have** (`H-0421`). The first
  pass's obligation from #313 — comment, marker, read-back — stands; what a fifth pass owes is a pointer, not
  another wall. Silence on the artifact is also wrong: a `question` label carries no reason.
- **`gh api` is refused whole.** A compound command that merely contains it runs *nothing* — no stage, not
  even the allowed ones before it. Read threads with `gh pr view <n> --json comments,reviews`.
- **Nothing in this repository reads `NEXT.md`.** The shape rules in this file are convention here, not a
  gate — #19. A line another unit wrote that is still true belongs in *your* version: deleting it because
  your branch did not write it is the #337 failure, and nothing catches it.
- **Ship on a new ref.** `agent/split-tool-provenance` is merged PR #17's head here — pushing new content
  under a merged ref is `AGENTS.md`'s "branch delivered" trap. Do not push onto `agent/checks-failing-527-repark`
  (PR #22, `APPROVED`/`CLEAN`) or `agent/harness-stale-journalled` (PR #20, `APPROVED`/`CLEAN`) either: a push
  spends the approval that row already has. This unit stacked a third ref,
  `agent/parked-row-quiet-park`, on #22's head.
- **Do not `git pull` the harness checkout while a tick may be running**, and do not widen the #489
  `not-this-pass` gate inside the pass to make the pass do it: H-0056 and H-0408 chose report-without-
  repairing, H-0418 weighed widening it and withheld it, and `factory/factory.sh:2430` "no tick has been
  dispatched -- and the tree is clean by the #228 content" is the instant only a person can be inside. Claim
  protocol, `--ff-only` only, never `--force` or a rebase.
- **Do not trust a `REV:path:line` anchor to be checked** — #25. If a sentence depends on a file this
  repository does not hold, write the command that opens it beside the coordinate.
- Run the gate with `FACTORY_*` scrubbed (`env -u FACTORY_HARNESS -u FACTORY_ROOT … make verify`), or its
  selftest legs report this host rather than the code under test (#18). `POINTER_DEBT` is 363 and may only
  fall: every `path:line` you write needs a ≥16-character quotation of the line it points at.
