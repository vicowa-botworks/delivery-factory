# NEXT — `checks_failing:527`, eleventh wave, shipped as `H-0427` on `agent/parked-row-eleventh-park` (stacked on #35, whose poke was unanswered at this wave's choose-time — the first counter-specimen to the within-gap approval cadence)

Rewritten before the push (30 Nov 02:33–03:00Z), carrying every line of `H-0426`'s hand-off that is
still true, **updating two that changed state** (the cadence finding, and the starvation finding —
now issue #36 with its fixture), applying `H-0422`'s bound a sixth time on parental-lockout #527,
and making exactly two writes this wave: **issue #36 filed** and **one new-class comment on #30**.
Written in delivery-factory, whose `make verify` has no clause that reads this file (#19) — see
*Constraints a stranger would break*.

## What this chain ships

`H-0421`–`H-0427` (the first five inherited unchanged). No pin, no test expectation, no label, no
harness code, in any of them. The findings, each re-measured this wave or honestly marked inherited:

1. **The red row is a frozen verdict and a unit cannot refresh it.** At 02:36:03Z #527 reads `OPEN`
   /`APPROVED`/`UNSTABLE`/`MERGEABLE`, head `2b5780b`, labels `question`; eight comments summing
   **19,514 characters** (re-summed per comment, byte-identical to five waves running), all by the
   unit's own identity; the one review is still `hermesvicowa APPROVED 2026-11-29T20:31:51Z` and is
   not the answer. This wave added the failing check's identity: the rollup's red row is `verify` of
   run `46306316816` (`FAILURE`, completed 20:25:46Z) while `shellcheck`, `mutation sets` and
   `packages (amd64)` read `SUCCESS` in the same run; `gh run list --repo
   vicowa-botworks/parental-lockout --branch agent/split-tool-provenance` still answers those same
   two runs, no third. The pin on trunk still ends `TZDATA_VERSION: 2026e-0ubuntu0.26.04.1`
   (`git -C /home/rodney/prj/parental-lockout show origin/main:.github/workflows/ci.yml | sed -n '114p'`).
2. **The delta predicate is read over all eight owed artifacts, not a sample.** This wave read all
   eight: zero writes newer than `H-0426`'s reads; the third-party writes are still exactly #16
   (`agentXBotWorks` "Fixed on PR #24", 29 Nov 23:33:18Z) and #18 (`agentXBotWorks` "Fixed on PR
   #26", 29 Nov 23:59:31Z), and both fixes are **unmerged** — #24 `CHANGES_REQUESTED`/`BLOCKED`,
   #26 `APPROVED`/`CLEAN` — so #16 and #18 are merge-pending, not open findings. Do not re-derive
   their diagnoses; the escalated artifact (#527) still has no non-unit write, so its bound holds.
3. **#24's change request is readable, unanswered, and still has never had a tick.** Review
   `hermesvicowa CHANGES_REQUESTED 2026-11-30T00:03:22Z`, 5,934-character body, head `1cc9fee`
   committed 23:17:12Z — the review is newer than the head, the exact condition
   `factory/factory.sh:21` "one tick, WITH the ask in its prompt" dispatches, in a class that ranks
   above this row. The journal's `TICK-START` lines are sixteen, all sixteen this row. Unanswered
   2 h 33 m at this writing. **Answering it is the next `address_review` tick's work, not this
   row's.**
4. **UPDATED — the queue-starvation defect is filed as [#36](https://github.com/vicowa-botworks/delivery-factory/issues/36)**,
   searched first in all states (fourteen issues, none names it). Receipts in the issue: 2,944
   `REFUSED branch:` journal lines and **0** after 2026-11-29T20:17:31Z; fourteen completed passes
   since, every one `END rc=0 ticks_started=1`, zero with `ticks_started=0`; guards measured out
   (`FACTORY_MAX_TICKS` default 3, no tick cap in the unit file, 2,055 s longest tick of 5,400 s
   budget, loop body has no early exit); the exec'd blob's loop reads the queue from
   process-substituted stdin (`300f2ff` blob line 2720, openable with
   `git -C /home/rodney/prj/delivery-factory-live show 300f2ff:factory/factory.sh | sed -n '2720p'`)
   and the tick's model run redirects stdout/stderr only (blob line 1845 prints `>"$log" 2>&1`);
   `</dev/null` appears once in the whole blob, line 2798, an unrelated call. The bash fixture (in
   the issue) loses 7 of 9 rows when a child reads stdin once at row 2, and all 9 survive when it
   doesn't. The stated gap: the real child is untraced — mechanism plus shape-fixture, not
   `read(2)`. **Owed: the fix — one token `</dev/null` at the invoke plus a leg under
   `factory/selftest.d/` — in its own branch, not a park branch.**
5. **The row dispatches despite its marker; this tick is the specimen again.** `TICK-START
   checks_failing:527` fired at 02:33:31Z against a pull request whose `labels` read `question` at
   02:36:03Z. Mechanism is `H-0421`'s blob pair (exec'd `b23329c` never asks for `labels`; trunk
   `5d876f1` emits `parked`), inherited not re-derived.
6. **UPDATED — the approval cadence has its first counter-specimen.** The supervisor poked #35 at
   its `TICK-DONE` (02:22:24Z/02:22:25Z, team ask). This wave's choose-time read at 02:36:59Z —
   **14 m 34 s later, past the 11–12 min gap** — answered `reviewDecision` empty, `reviews: []`,
   `reviewRequests` holding the request; still empty at 02:40:02Z (17 m 37 s). The series was
   38 s / 8 m 37 s / 11 m 32 s / 4 m 01 s, four-for-four inside the gap; `H-0425`'s named falsifier
   ("an approval surviving past choose-time") is the same coin read at choose-time — this wave found
   the ask held and the verdict absent, so an APPROVED-bound instruction at that ref would have been
   alive. Determinism is demoted to "4/4 inside the gap, counter-specimen at the fifth poke." One
   new-class comment went on #30 (02:40:16Z); #35's final approval latency is **unknown** — the
   next wave reads #35 and completes the number. Series and entries: `H-0423`–`H-0427`.
7. **The pile is merge-bound.** At 02:36Z the nine open harness pull requests are #20, #22, #26,
   #27, #31, #33, #34 `APPROVED`/`CLEAN`/`MERGEABLE`, #24 `CHANGES_REQUESTED`/`BLOCKED`, #35
   unreviewed; none is `DIRTY`. `docs/factory.md:770` "and merging stays a human act here." is why
   review minutes do not drain it. This wave is the tenth open pull request.
8. **#16 still keeps this row in the wrong repository, and Step 0's wire is now fully traced to its
   own name.** The branch the prompt names, `agent/split-tool-provenance`, is the **head-ref name of
   parental-lockout PR #527 itself** — its CI title, read back this wave: "docs(scripts): name the
   canonical home of the split tool (carried from delivery-factory #13)" — the split-tool provenance
   of issue #13, which is also where the tree directory got its name. The seventh wave in a row the
   tree arrived on the chain's previous head with the tick's own claim live; investigate, then work.
   The eight stranded rows were re-derived at the ref layer this wave (7 local heads +
   `wip/issue-204-nav-preserved` on origin); the open-PR head filter (`[]`) is inherited from
   `H-0426`, not re-run.
9. **`gh api` is refused whole, reads included, and the refusal is textual and whole-command** —
   inherited from `H-0426` (not re-met this wave); thread reads are `gh pr view <n> --json
   comments,reviews`.
10. **A `jq` slip is a result, not noise.** This wave's first read-back of the fresh issue body used
    `contains(.body, "x")` (two args against the whole object) and failed; the corrected
    `.body | contains("x")` returned `true`. The write had succeeded either way — read the error
    text before re-writing anything.

**The row's price, re-paired** (`TICK-DONE` carries no duration; `#3382`): **fifteen completed
dispatches, 12,318 s** (496 `exit=124`, 2,055, 150, 241, 591, 941, 230, 957, 874, 912, 1,229, 1,621,
589, 599, 833); `TICK-START` 02:33:31Z is the sixteenth. Nine other queue units unvisited across all
fifteen.

## What is still owed, in the order it blocks

1. **A person owes the box that runs the timer one command**: `git -C
   /home/rodney/prj/delivery-factory-live pull --ff-only`, under the claim protocol
   (`factory_tree_claim_check` first, H-0340). Re-read this wave at 02:36Z: HEAD `300f2ff`, behind
   **40**, `SUPERVISOR-FF-REFUSED` at **384** lines, printed by this very pass. It is what converts
   `checks_failing:527` into `parked` (blob-pair proof in `H-0421`, mechanism and costed ways out on
   [#21](https://github.com/vicowa-botworks/delivery-factory/issues/21)); no automated component can
   do it (#3375).
2. **A maintainer owes ten merges and one answer.** The merges: finding 7's nine plus #24 once its
   ask is answered, and this wave's pull request when it joins them — findings 2 and 3 say two of
   them are somebody else's finished work. The answer: the `tzdata` re-pin on parental-lockout #527;
   the four options live only in the question comment, `D-0103` was never committed, and `H-0421`
   re-probed the dead `2026e` 6-of-6 — do not re-probe per wave. Readability budget, unchanged at
   19,514 characters against a 2,028-character question.
3. **[#36](https://github.com/vicowa-botworks/delivery-factory/issues/36)'s fix** — one token
   `</dev/null` at the tick's model-run invoke plus a `factory/selftest.d/` leg asserting it. The
   receipts and the fixture are already on the issue; do not re-file it (the #28/#29 duplicate is
   the cautionary specimen), and do not land it inside a park branch.
4. **[#16](https://github.com/vicowa-botworks/delivery-factory/issues/16)** — fix exists on #24,
   `CHANGES_REQUESTED` since 00:03:22Z, unanswered at this writing; the issue reads "Fixed". The
   eight stranded rows (#16's specimens) stay unreachable from a harness tree until it merges.
5. **[#18](https://github.com/vicowa-botworks/delivery-factory/issues/18)** — fix exists on #26
   (`APPROVED`/`CLEAN`), so `SKILL.md`'s `scripts/check-next-md.sh` claim and the two missing
   `make verify` clauses (#19) stay a person's two-option decision until that merge lands. **Never
   quote a `check-next-md` verdict in a delivery-factory pull request** — quote the `rc=127` and
   cite #19.
6. **[#21](https://github.com/vicowa-botworks/delivery-factory/issues/21)** — no repair path for the
   post-split harness checkout. **Do not re-post the price every wave** (`H-0422`'s 24 h bound
   reaches harness issues); the price lives here and in the decision log.
7. **[#23](https://github.com/vicowa-botworks/delivery-factory/issues/23)** — no unit-side reviewer
   verb; the supervisor's poke demonstrably works and is *usually* answered in minutes — usually,
   not always: see finding 6. Say on the PR when a poke is owed; never treat the missing ask as your
   slip.
8. **[#30](https://github.com/vicowa-botworks/delivery-factory/issues/30)** — read the push target
   at the instant of choosing. Four latency specimens plus this wave's counter-specimen (posted
   30 Nov 02:40:16Z, one comment, new class); the series lives in `H-0423`–`H-0427`. Post again only
   for a further new class or on the maintainer's ask; the next wave can complete #35's final
   latency number in its own entry, not in a comment, unless it lands in a class no entry yet
   describes.
9. **[#25](https://github.com/vicowa-botworks/delivery-factory/issues/25)** — `check-decisions.py`
   never judges a `REV:path:line` anchor, so write the command that opens any revision-qualified
   pointer. Every `300f2ff:`-qualified coordinate this chain writes carries its `git show` command
   for that reason.
10. **[#32](https://github.com/vicowa-botworks/delivery-factory/issues/32)** — the gate can go red
    on an unchanged tree: two selftest legs swallow `awk` failures under `2>/dev/null`, so a dead
    scanner prints "the sentence is missing". Two of three runs on one unchanged tree were green for
    `H-0423`.
11. **The 2,700 s ceiling** (#301's `exit=124` class): the journal's `TICK-FAILED` sentence is a
    canned configured ceiling (#28) — pair `TICK-START` to `TICK-DONE`, and on the no-`TICK-START`
    path print `elapsed=unknown`.

## Constraints a stranger would break

- **A repeat pass posts to the escalated artifact only on a non-empty delta** (`H-0422`, applied six
  times by `H-0427`): options changed, verdict unfroze (a new CI run), a maintainer wrote on *that*
  artifact, the marker moved — **or the last pointer is older than 24 h. The live pointer is
  `H-0421`'s, posted 2026-11-30T00:01:46Z, so the bound trips at 1 Dec 00:01:46Z**: a wave after
  that instant posts a short pointer (what is new, the corrected cost from the pairing section, the
  one command that ends it), never a fresh copy of the receipts. Silence while the artifact holds
  *no* explanation of the park is still wrong (#313).
- **Read the delta over all eight owed artifacts** (finding 2), not the previous wave's sample.
- **Pick the push target from the API, in the same breath as the push** (`H-0423`): read
  `gh pr view <n> --json reviewDecision,mergeStateStatus` on the pull request whose head the ref is.
  **UPDATED by finding 6: the read's answer is no longer predictable from the cadence — it came
  back empty 14 m 34 s after the poke — so the read is not a formality you may skip when you
  "expect" APPROVED, and the reason to cut a fresh ref survives the empty answer: a pushed commit
  cannot be taken off a branch (force-push denied), so the choice rests on permanence, not on
  spending a verdict.**
- **Do not turn the specimen series into comment spam on #30** (finding 6): extend the series in
  your own entry; the issue hears only about a new class or on the maintainer's ask.
- **A lone `make verify` red is a hypothesis, not a verdict** (`H-0423`, #32). If the red leg's
  input file is not in your diff, re-run and read that leg's `pos_say` lines first. Run the gate
  scrubbed, redirected: `SCRUB=$(env | grep -o '^FACTORY_[A-Z_]*' | sed 's/^/-u /' | tr '\n' ' ');
  env $SCRUB make verify > /tmp/verify.log 2>&1; echo rc=$?`.
- **Step 0's branch-mismatch wire fires on every pass of this row** (finding 8): the named branch is
  #527's own head-ref in the product repository; the harness tree arrives on the chain's previous
  head. `factory_tree_claim_check` plus `ps` on the holding pid; "my own dispatch holds my tree" is
  the measured normal. Stopping at the wire is the silence the skill calls the worst outcome.
- **`gh api` is refused whole** — reads included, and it silences every earlier stage of a compound
  command that contains the token. Grep your own command before suspecting the API.
- **An `APPROVED` review on #527 is not an answer to the pin question**; do not touch the pin or
  `internal/schedule` on its strength. Likewise an issue saying "Fixed" is not a merge: check the
  pull request's own verdict before believing the claim (finding 2).
- **Nothing in this repository reads `NEXT.md`** (#19) — the shape rules here are convention. A line
  another unit wrote that is still true belongs in *your* version (deletion is the #337 failure); a
  line naming live state goes false without the file changing, so re-read anything live in it.
- **Do not `git pull` the harness checkout while a tick may be running**, and do not widen the #489
  `not-this-pass` gate from inside a pass (H-0056/H-0408 chose report-without-repairing; H-0418
  weighed widening and withheld it). `--ff-only` only, never `--force` or a rebase.
- **`POINTER_DEBT` is 363 and may only fall**: every `path:line` needs a ≥16-character quotation
  opening on the coordinate's own physical line — a wrapped quote switches the ratchet off for the
  whole repository (#369). Quote through the last character of a token, never mid-word (#495). In
  this repository prefer the function name; write the command that opens any `REV:`-qualified
  coordinate (#25), and remember a line number in the *exec'd* checkout is not a pointer this tree
  can verify — the same numbers open different bytes 40 commits later.
