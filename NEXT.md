# NEXT — `checks_failing:527`, sixth wave, shipped as `H-0422` on `agent/parked-row-quiet-park` (updates PR #27)

Rewritten before the push (30 Nov 00:20–00:30Z), carrying every line of `H-0421`'s hand-off that is still
true, correcting the row's price again with a real count, adding the stale-dispatch-name measurement, and
applying the rule `H-0421` set: this wave posts **nothing** on parental-lockout #527, because the delta
for the answerer was measured empty eighteen minutes after the last pointer. Written in delivery-factory,
whose `make verify` has no clause that reads this file — see *Constraints a stranger would break*.

## What this chain ships

`H-0421` (fifth park) plus `H-0422` (sixth park, this wave). No pin, no test expectation, no label, no
harness code, in either. The five findings from `H-0421`, all still true and all re-measured or inherited
honestly:

1. **The red row is a frozen verdict, and a unit cannot refresh it.**
   `gh run list --repo vicowa-botworks/parental-lockout --branch agent/split-tool-provenance --limit 5`
   answered two runs on 30 Nov 00:20Z as it did at `H-0421`: `46305187679` `cancelled` at head `4d234aa`
   (20:12:32Z) and `46306316816` `failure` at `2b5780b` (20:24:20Z). Nothing has been re-attempted since,
   and nothing can be from this side — the step that dies is the pre-gate deb fetch, ahead of the branch's
   nine-line diff. So `checks_failing` here is one stale conclusion being re-handed-out, which is why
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
3. **#16, caught inside a single tick.** `H-0421`'s prompt carried triage's `branch_without_pr` rows for
   **eight** product-repository branches ahead of `main` with no open PR — `local/e2e-rig` largest at 58
   files across 11 commits — while fencing the tick to a harness-repository tree; this wave's prompt
   carried the same eight rows again. Seven of the eight names are in the product checkout
   (`git -C /home/rodney/prj/parental-lockout branch --list 'backup*' 'local/*' 'preserve/*' 'wip/*'`) and
   none in `/home/rodney/prj/delivery-factory-live`. The class is workable — `factory/factory.sh:23`
   "branch_without_pr  assess stranded work    one tick" — so there is dispatchable stranded work in the
   product repository this tree cannot reach.
4. **`gh api` is refused whole, for reads too.** `gh api repos/.../issues/527/comments` answers `Permission
   denied: shell`, and a chain in which only the *third* stage held `gh api` printed nothing at all — the
   refusal is textual and kills every stage. The surviving thread read is `gh pr view <n> --json
   comments,reviews`. This widens #23 beyond the reviewer ask.
5. **New this wave: the dispatched branch name is deleted on `origin`, and that trips Step 0 on every
   future pass of this row.** The prompt named `agent/split-tool-provenance` again; `git ls-remote origin
   refs/heads/agent/split-tool-provenance` answered empty, the local branch of that name tracks the also-
   gone `origin/agent/checks-failing-527-repark`, and the tree arrived with HEAD on the previous tick's
   `agent/parked-row-quiet-park` — so `SKILL.md`'s Step 0 "branch in your instruction does not match
   `git rev-parse --abbrev-ref HEAD`" wire fires on arrival, and a tick that stops at that wire without
   investigating ends silent with nothing delivered. The supervisor kept handing out the name: its journal
   wrote `DECISION-ID … branch=agent/split-tool-provenance` for `H-0421` (23:53:08Z) and for `H-0422`
   (00:18:30Z), and the unit env carries it in `FACTORY_TICK_BRANCH`. What saved this wave: the claim
   guard `factory_tree_claim_check` answered `TREE-HELD … held-by=checks_failing:527`, and `ps` traced the
   holding pid to this tick's own dispatch lineage — the tree was the tick's, the mismatch was a deleted
   name, and the wave shipped on the ref `H-0421` cut. Measured, root-caused, commented on #16.

Also corrected: the row's price, same pairing method — **ten completed dispatches, 7,447 s** (496 s
`TICK-FAILED exit=124`, 2,055, 150, 241, 591, 941, 230, 957, 874, then 912 s for `H-0421` itself:
TICK-START 23:49:31Z → TICK-DONE 00:04:43Z), plus this eleventh (`TICK-START` 00:15:31Z). `H-0421`'s
6,535 s is the first nine.

## What is still owed, in the order it blocks

1. **A person owes the box that runs the timer one command**: `git -C
   /home/rodney/prj/delivery-factory-live pull --ff-only`, under the claim protocol
   (`factory_tree_claim_check` first, H-0340). Read at 23:25Z: `HEAD=300f2ff`, `origin/main=8febcf5`,
   `behind=40`, `supervisor.harness-streak=122`, `SUPERVISOR-FF-REFUSED` 377+, `HARNESS-STALE` 0 — the
   marker `H-0418` added exists only in trunk, so nothing running writes it. No automated component can do
   this (#21 states the mechanism and three costed ways out). Finding 2 is the sentence that makes it a
   repair, not hygiene: this command is what converts `checks_failing:527` into `parked`, and finding 5 is
   why each waiting dispatch also re-runs a Step 0 trap.
2. **A maintainer owes the `tzdata` answer on parental-lockout #527**, written against the comment thread,
   not against `D-0103` — that entry was never committed (`check-decisions.py` now lists `D-0103` among the
   ids no entry carries), so the four options live only in the question comment's text. Option 1 (re-cut
   the pin to `2026f-0ubuntu0.26.04.1`, digests `4310a039863c3dbc…` / `abdaa133463f25b4…`, third
   measurement in `H-0419`) is the only executable one and moves `internal/schedule`'s candidate-day
   expectations in the same change (the guard refuses 2026f at `America/Havana`). `H-0421` re-probed:
   `2026e` 404 on six of six, `2026f` 200 from both archive hosts and 404 from `old-releases`, which
   carries no 26.04 row. The blast radius is that repository's whole CI, not this row — the pin is on its
   trunk (`git -C /home/rodney/prj/parental-lockout show origin/main:.github/workflows/ci.yml | sed -n
   '114p'` at `2adea1ba`, `TZDATA_VERSION: 2026e-0ubuntu0.26.04.1`).
   **Readability budget, re-counted by `H-0422`:** that thread is **19,514 characters across eight
   comments** against a 2,028-character question — and the +2,758 since `H-0421`'s count is `H-0421`'s own
   pointer. Do not add a copy of the option list, and see the amended constraint below before adding any
   comment at all.
3. **[#16](https://github.com/vicowa-botworks/delivery-factory/issues/16)** — `factory_worktree` cuts and
   reuses trees from the harness repository, never the dispatch target. Still open, PR #24 still in review
   (`OPEN`/`BLOCKED`, read 30 Nov 00:20Z); finding 3 is the defect observed inside one tick, and finding 5
   is its sibling — the dispatch *name* outliving its ref — now on that issue with measurements.
4. **[#21](https://github.com/vicowa-botworks/delivery-factory/issues/21)** — no repair path for the
   post-split harness checkout. Carries the supervisor-side/unit-side asymmetry (`H-0420`), the blob-pair
   proof that the fast-forward is the only lever on this row (`H-0421`), and now the running price: ten
   completed dispatches, 7,447 s.
5. **[#23](https://github.com/vicowa-botworks/delivery-factory/issues/23)** — Step 5 of this repository's
   `SKILL.md` is unsatisfiable: `gh pr review --request` and the `gh api .../requested_reviewers` POST are
   refused by the agent's permission configuration and `gh pr edit --add-reviewer` is `H-0010`'s dead verb.
   Post the ask as a `gh pr comment` and do not treat the missing ask as your slip; the supervisor's poke has
   been observed landing (`gh pr view 22 --json reviewRequests` answers team `vicowa-botworks/workers`).
   `H-0421` widened it to read-only `gh api` GETs — finding 4.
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

- **A repeat pass posts to the escalated artifact only on a non-empty delta** (`H-0422`, amending
  `H-0421`): the question's options changed, the verdict unfroze (a new CI run), a maintainer wrote, or the
  marker moved — or the last pointer is older than 24 h. Otherwise the pass journals, prices the row, ships
  the decision log and this file, and routes new harness facts to harness issues. Measured why: the thread
  carries 19,514 characters against a 2,028-character question, and +2,758 of it is the last pointer,
  posted 26 minutes before the next tick arrived. The first pass's obligation from #313 — comment, marker,
  read-back — stands untouched, and silence while the artifact holds *no* explanation of the park is still
  wrong.
- **Step 0's branch-mismatch wire now fires on every pass of this row** (finding 5): the dispatched name
  `agent/split-tool-provenance` has no ref on `origin` and the tree arrives on the previous wave's branch.
  Investigate before stopping — `factory_tree_claim_check` + `ps` on the holding pid distinguish "my own
  dispatch holds my tree" from a foreign writer. Ship on `agent/parked-row-quiet-park` (PR #27) while it is
  the chain's ref.
- **`gh api` is refused whole.** A compound command that merely contains it runs *nothing* — no stage, not
  even the allowed ones before it. Read threads with `gh pr view <n> --json comments,reviews`.
- **Nothing in this repository reads `NEXT.md`.** The shape rules in this file are convention here, not a
  gate — #19. A line another unit wrote that is still true belongs in *your* version: deleting it because
  your branch did not write it is the #337 failure, and nothing catches it.
- **Ship on a new ref, and know which new refs are spent.** `agent/split-tool-provenance` is merged PR #17's
  head here and now deleted on `origin` — pushing new content under it is `AGENTS.md`'s "branch delivered"
  trap. Do not push onto `agent/checks-failing-527-repark` (PR #22, `APPROVED`/`CLEAN`) or
  `agent/harness-stale-journalled` (PR #20, `APPROVED`/`CLEAN`) either: a push spends the approval that row
  already has. `H-0421` stacked `agent/parked-row-quiet-park` on #22's head (PR #27); this wave adds to it,
  which spends nothing because PR #27 reads `REVIEW_REQUIRED` with no standing approval.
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
