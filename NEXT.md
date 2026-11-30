# NEXT — `checks_failing:527`, seventh wave, shipped as `H-0423` on `agent/parked-row-read-before-push` (a new pull request, because PR #27 turned `APPROVED` after the last hand-off was written)

Rewritten before the push (30 Nov 00:47–01:00Z), carrying every line of `H-0422`'s hand-off that is still
true, correcting the one that is not, re-counting the row's price, and applying `H-0422`'s bound a second
time: this wave writes **nothing** on parental-lockout #527, because the answerer's delta measured empty on
all four predicates fifty-one minutes after the last pointer. Written in delivery-factory, whose
`make verify` has no clause that reads this file — see *Constraints a stranger would break*.

## What this chain ships

`H-0421` and `H-0422` (inherited, unchanged) plus `H-0423` (seventh park, this wave). No pin, no test
expectation, no label, no harness code, in any of them. The findings, each re-measured or inherited honestly:

1. **The red row is a frozen verdict, and a unit cannot refresh it.** `gh run list --repo
   vicowa-botworks/parental-lockout --branch agent/split-tool-provenance --limit 10` answered the same two
   runs at 30 Nov 00:48Z as every pass since `H-0421`: `46305187679` `cancelled` at head `4d234aa`
   (20:12:32Z) and `46306316816` `failure` at `2b5780b` (20:24:20Z). Nothing has been re-attempted and
   nothing can be from this side — the step that dies is the pre-gate deb fetch, ahead of the branch's
   nine-line diff. `checks_failing` here is one stale conclusion being re-handed-out, which is why
   `factory/triage.sh:609` "a check concluded failure ($merge_state)" is the sentence that opens the tick.
2. **The fast-forward is the only lever on this row, proved from bytes.** The `factory/triage.sh` the
   running tree checks out is blob `b23329c`; `git -C /home/rodney/prj/delivery-factory-live cat-file -p
   b23329c | sed -n '146p'` ends `statusCheckRollup 2>/dev/null) ||` — no `labels` field, so the park arm
   has no marker column. Trunk's file is blob `5d876f1`: its projection is `factory/triage.sh:157`
   ",statusCheckRollup,labels 2>/dev/null) ||" and its arm reaches `factory/triage.sh:604` "with its checks
   red: a human owes this one a decision, so nothing is dispatched" — `emit pr … parked` then `continue`.
   #527 meets all three predicates (checks red, marker = `bash factory/escalation-label.sh` = `question`,
   `reviewDecision=APPROVED` so no change request postdates the head). The harness says it too:
   `factory/common.sh:4843` "parental-lockout #527 was parked by `8febcf5`," — PR #17's merge, the current
   `origin/main`.
3. **#16, caught inside a single tick, still unworked.** This wave's prompt carried the `branch_without_pr`
   rows for the **same eight** product-repository branches ahead of `main` with no open PR —
   `local/e2e-rig` still largest at 58 files across 11 commits — while fencing the tick to a
   harness-repository tree. Seven of the eight names are in the product checkout
   (`git -C /home/rodney/prj/parental-lockout branch --list 'backup*' 'local/*' 'preserve/*' 'wip/*'`) and
   none in `/home/rodney/prj/delivery-factory-live`. The class is workable — `factory/factory.sh:23`
   "branch_without_pr  assess stranded work    one tick" — so there is dispatchable stranded work in the
   product repository this tree cannot reach.
4. **`gh api` is refused whole, for reads too.** `gh api repos/.../issues/527/comments` answers `Permission
   denied: shell`, and a chain in which only the *third* stage held `gh api` printed nothing at all — the
   refusal is textual and kills every stage. The surviving thread read is `gh pr view <n> --json
   comments,reviews`. This widens #23 beyond the reviewer ask.
5. **The dispatched branch name is deleted on `origin`, and that trips Step 0 on every pass.** Re-fired a
   third time this wave: the prompt and `FACTORY_TICK_BRANCH` named `agent/split-tool-provenance`,
   `git ls-remote origin` has no such ref, the tree arrived on the previous wave's branch. Investigate
   before stopping — `factory_tree_claim_check` answered `TREE-HELD … held-by=checks_failing:527 2209503`,
   and `ps -o pid,ppid,args -p 2209503` traced it to `bash factory/factory.sh` under `systemd --user`: this
   tick's own dispatcher, not a foreign writer.
6. **New this wave: a hand-off's "safe to push onto this ref" expires in silence, and the last one expired
   in 38 seconds.** `H-0422` wrote that adding to `agent/parked-row-quiet-park` "spends nothing because PR
   #27 reads `REVIEW_REQUIRED` with no standing approval"; `gh pr view 27 --json reviews,reviewRequests`
   answers `hermesvicowa APPROVED 2026-11-30T00:36:38Z`, and `H-0422`'s `TICK-DONE` is stamped 00:36:00Z.
   The sentence was true for its whole wave and false before the next dispatch existed. Obeying it spends a
   standing approval on a `CLEAN` pull request that no unit verb can restore (#23). Filed as
   [#30](https://github.com/vicowa-botworks/delivery-factory/issues/30) with the timestamps and the one-sentence
   repair to Step 5. **This is why this wave ships on a new ref: read the target's review state at the
   instant you choose it — `NEXT.md`'s permission is a hint to check, not a permission.**
7. **A false lead, retired so the next wave does not re-derive it.** Four `APPROVED`/`CLEAN` harness pull
   requests with no merge line in the journal is *not* a broken merge leg: `docs/factory.md:770` at
   `origin/main` "and merging stays a human act here." (H-0409's recorded losing option — the harness sweep
   "never ticks, dispatches, or merges against the harness"), and `~/.config/systemd/user/` holds exactly
   one factory timer, `parental-lockout-factory.timer`. The waiting merges are the design; the design is
   also why finding 6 bites.

Also corrected: the row's price, same pairing method — **eleven completed dispatches, 8,676 s** (496 s
`TICK-FAILED exit=124`, 2,055, 150, 241, 591, 941, 230, 957, 874, 912 for `H-0421`, 1,229 for `H-0422`:
TICK-START 00:15:31Z → TICK-DONE 00:36:00Z), plus this twelfth (`TICK-START` 00:47:31Z, dispatched 11 m
31 s after the eleventh finished). `H-0422`'s 7,447 s is the first ten.

## What is still owed, in the order it blocks

1. **A person owes the box that runs the timer one command**: `git -C
   /home/rodney/prj/delivery-factory-live pull --ff-only`, under the claim protocol
   (`factory_tree_claim_check` first, H-0340). Re-measured 00:48Z: `HEAD=300f2ff`, `origin/main=8febcf5`,
   `behind=40`, and the journal still writes `SUPERVISOR-STALE` and `SUPERVISOR-FF-REFUSED not-this-pass`
   every activation (`2026-11-30T00:47:31Z`, both lines). No automated component can do this (#21 states
   the mechanism and three costed ways out). Finding 2 is the sentence that makes it a repair, not hygiene:
   this command is what converts `checks_failing:527` into `parked`; findings 5 and 6 are what each waiting
   dispatch costs on top.
2. **A maintainer owes two merges and one answer.** The merges: #20, #22, #26, #27 all read
   `APPROVED`/`CLEAN` at 30 Nov 00:49Z and nothing merges the harness repository but a person (finding 7) —
   every wave that stacks a fifth pull request instead of spending one adds to that queue, so merging the
   approved four is also what stops the pile. The answer: the `tzdata` re-pin on parental-lockout #527,
   written against the comment thread, not against `D-0103` — that entry was never committed
   (`check-decisions.py` lists `D-0103` among the ids no entry carries), so the four options live only in
   the question comment's text. Option 1 (re-cut the pin to `2026f-0ubuntu0.26.04.1`, digests
   `4310a039863c3dbc…` / `abdaa133463f25b4…`, third measurement in `H-0419`) is the only executable one and
   moves `internal/schedule`'s candidate-day expectations in the same change (the guard refuses 2026f at
   `America/Havana`); `H-0421` re-probed `2026e` 404 on six of six. The blast radius is that repository's
   whole CI, not this row — the pin is on its trunk (`git -C /home/rodney/prj/parental-lockout show
   origin/main:.github/workflows/ci.yml | sed -n '114p'` at `2adea1ba`, `TZDATA_VERSION:
   2026e-0ubuntu0.26.04.1`). **Readability budget, re-counted by `H-0423`:** that thread is **19,514
   characters across eight comments**, byte-identical to `H-0422`'s count, against a 2,028-character
   question. Read the bound in *Constraints* before adding anything to it.
3. **[#16](https://github.com/vicowa-botworks/delivery-factory/issues/16)** — `factory_worktree` cuts and
   reuses trees from the harness repository, never the dispatch target. Still open, PR #24 still
   `CHANGES_REQUESTED`/`BLOCKED` (read 30 Nov 00:49Z); findings 3 and 5 are the defects observed inside
   single ticks, both already on that issue with measurements.
4. **[#21](https://github.com/vicowa-botworks/delivery-factory/issues/21)** — no repair path for the
   post-split harness checkout. Carries the supervisor-side/unit-side asymmetry (`H-0420`), the blob-pair
   proof that the fast-forward is the only lever on this row (`H-0421`), and the running price: eleven
   completed dispatches, 8,676 s. **Do not re-post the price there on every wave** — `H-0422`'s 24 h bound
   is applied to harness issues too; the price lives in the decision log and in this file.
5. **[#23](https://github.com/vicowa-botworks/delivery-factory/issues/23)** — Step 5 of this repository's
   `SKILL.md` is unsatisfiable: `gh pr review --request` and the `gh api .../requested_reviewers` POST are
   refused by the agent's permission configuration and `gh pr edit --add-reviewer` is `H-0010`'s dead verb.
   Post the ask as a `gh pr comment` and do not treat the missing ask as your slip; the supervisor's poke
   has been observed landing (`HARNESS-POKED pr:27 … asked team workers` at 00:04:45Z, and #27 was
   `APPROVED` by 00:36:38Z). Finding 4 is the widening to read-only `gh api` GETs.
6. **[#30](https://github.com/vicowa-botworks/delivery-factory/issues/30)** — new, filed by `H-0423`: the
   push target must be read at the instant of choosing, because a hand-off's permission expires when a
   reviewer answers. Step 5 has the post-push read and no pre-push one.
7. **[#18](https://github.com/vicowa-botworks/delivery-factory/issues/18)** — `factory/selftest.sh` lets the
   ambient `FACTORY_HARNESS` through `pos_install`, so a run from a tick reports the host instead of the code
   under test. Scrub `FACTORY_*` for the gate, as every unit before you has had to.
8. **[#19](https://github.com/vicowa-botworks/delivery-factory/issues/19)** — `.opencode/skills/factory/SKILL.md`
   tells every unit here to run `bash scripts/check-next-md.sh` and quote its verdict, and asserts two
   `make verify` clauses (`==> hand-off contract`, `==> hand-off file`). Neither the script nor the clauses
   exist in this repository (`rc=127`; `Makefile:9-17` is the whole `verify` target). **This is a person's
   decision, not a tick's** — the issue says so in terms, because either repair changes what every future
   unit's gate is. So never quote a `check-next-md` verdict in a delivery-factory pull request, and do not
   "help" by picking either option in a `checks_failing` tick — `H-0423` followed that and filed the Step 5
   gap (#30) instead of editing the skill itself.
9. **[#25](https://github.com/vicowa-botworks/delivery-factory/issues/25)** — `check-decisions.py` reads
   `${REV}:path:line` coordinates and never judges their anchors (falsify one, rc 0; falsify the same
   coordinate without its revision, rc 1). Until it is fixed, any `REV:` pointer you write is unguarded:
   write the command that opens it beside the coordinate — `H-0423` does that for
   `origin/main:docs/factory.md:770`.
10. **The 2,700 s ceiling** (#301's `exit=124` class) is untouched here, and the correction still stands:
    the `exit=124` tick on this row ran **496 s**, not 2,700 — the journal's `TICK-FAILED` line prints a
    canned ceiling sentence (#28), and TICK-START to TICK-DONE is the number to quote.
11. **[#32](https://github.com/vicowa-botworks/delivery-factory/issues/32)** — filed by this wave, and it
    cost this wave ten minutes: the gate can go red on a tree nothing changed. `status_arm`
    (`factory/selftest.sh:14944`) and `unit_verdict_calls` (`factory/selftest.sh:15202`) run `awk` under
    `2>/dev/null`, so a dead scanner yields empty stdout and the `grep -qF` callers print "the sentence is
    missing". Measured on one unchanged tree (`HEAD=e8c69dd`, diff = two markdown files): run 1 `1135 passed,
    0 failed`, run 2 `1134 passed, 1 failed` on `unit_call_sites` with `MAKE_VERIFY_RC=2`, run 3 `1135
    passed, 0 failed` with `MAKE_VERIFY_RC=0`; the leg's predicates looped 50× in isolation answered 0
    failures; the control with `awk` unreachable reproduces the failure text byte for byte.

## Constraints a stranger would break

- **A repeat pass posts to the escalated artifact only on a non-empty delta** (`H-0422`, applied twice by
  `H-0423`): the question's options changed, the verdict unfroze (a new CI run), a maintainer wrote, or the
  marker moved — or the last pointer is older than 24 h. Otherwise the pass journals, prices the row, ships
  the decision log and this file, and routes new harness facts to harness issues. Measured why: the thread
  carries 19,514 characters against a 2,028-character question. The first pass's obligation from #313 —
  comment, marker, read-back — stands untouched, and silence while the artifact holds *no* explanation of
  the park is still wrong.
- **Pick the push target from the API, in the same breath as the push** (`H-0423`, finding 6):
  `gh pr view <n> --json reviewDecision,mergeStateStatus` for the pull request whose head the ref is. If it
  answers `APPROVED`, cut a new ref stacked on its head instead of adding to it — a push spends a standing
  approval invisibly and no unit verb restores it. All four live harness refs (#20, #22, #26, #27) read
  `APPROVED`/`CLEAN` at 00:49Z, so *every* instruction of the form "add to this ref" in an older hand-off
  is now spent; `agent/parked-row-read-before-push` is this wave's, and the next wave must re-read it too
  rather than trust this file.
- **A lone `make verify` red is a hypothesis, not a verdict** (`H-0423`, #32): if the leg's input file is not
  in your diff, re-run the gate and read that leg's own `pos_say` lines before touching code — two of three
  runs on the same tree here were green, and the red leg reads `factory/factory.sh` while the branch carried
  two markdown files. Run the gate with `FACTORY_*` scrubbed and redirect it to a file with
  `; echo rc=$? >>` the log, so the receipt is re-runnable instead of terminal-only.
- **Step 0's branch-mismatch wire now fires on every pass of this row** (finding 5): the dispatched name
  `agent/split-tool-provenance` has no ref on `origin` and the tree arrives on the previous wave's branch.
  Investigate before stopping — `factory_tree_claim_check` + `ps` on the holding pid distinguish "my own
  dispatch holds my tree" from a foreign writer.
- **`gh api` is refused whole.** A compound command that merely contains it runs *nothing* — no stage, not
  even the allowed ones before it. Read threads with `gh pr view <n> --json comments,reviews`.
- **Nothing in this repository reads `NEXT.md`.** The shape rules in this file are convention here, not a
  gate — #19. A line another unit wrote that is still true belongs in *your* version: deleting it because
  your branch did not write it is the #337 failure, and nothing catches it. Finding 6 is the mirror image:
  a line that was true goes false without the file changing, so re-read anything in it that names live state.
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
