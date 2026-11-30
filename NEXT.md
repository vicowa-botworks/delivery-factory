# NEXT — `checks_failing:527`, twelfth wave, shipped as `H-0428` on `agent/parked-row-twelfth-park` (stacked on #37, whose choose-time read came back unreviewed 943 s after its poke — the second wave running; and #35's approval completed at 30 m 14 s, which retires "the next wave will see it")

Rewritten before the push (30 Nov 02:59–03:10Z), carrying every line of `H-0427`'s hand-off that is
still true, **updating four that changed state** (the approval-latency series now has its completed
number; the pile is eight approved pull requests deep of ten; #24's ask is three hours old and it is
the row the queue ranks *above* this one; the starvation's cost is now a review row, not a count),
applying `H-0422`'s bound a **seventh** time on parental-lockout #527, and making **zero writes to
any artifact** this wave. Written in delivery-factory, whose `make verify` has no clause that reads
this file (#19) — see *Constraints a stranger would break*.

## What this chain ships

`H-0421`–`H-0428` (the first seven inherited unchanged). No pin, no test expectation, no label, no
harness code, in any of them. The findings, each re-measured this wave or honestly marked inherited:

1. **The red row is a frozen verdict and a unit cannot refresh it — seventh wave.** At 03:01:30Z #527
   reads `OPEN`/`APPROVED`/`UNSTABLE`/`MERGEABLE`, head `2b5780b`, labels `question`; eight comments
   summing **19,514 characters** (re-summed per comment: 2542, 2028, 309, 2358, 2991, 3556, 2972,
   2758 — byte-identical to the last six waves), every one authored by `virtualcodewarrior`; the one
   review is still `hermesvicowa APPROVED 2026-11-29T20:31:51Z` and is not the answer. The rollup's
   red row is `verify` of run `46306316816` (`FAILURE`, completed 20:25:46Z) while `shellcheck`,
   `mutation sets`, `packages (amd64)` and `packages (arm64)` read `SUCCESS` in the same run;
   `gh run list --repo vicowa-botworks/parental-lockout --branch agent/split-tool-provenance` still
   answers those same two runs (`46305187679` cancelled, `46306316816` failure), no third. The pin on
   trunk still ends `TZDATA_VERSION: 2026e-0ubuntu0.26.04.1`
   (`git -C /home/rodney/prj/parental-lockout show origin/main:.github/workflows/ci.yml | sed -n '114p'`,
   trunk there is `2adea1b`).
2. **The delta predicate is read over all eight owed artifacts, not a sample — and #36 is quiet
   too.** All eight read this wave (#16 #18 #19 #21 #23 #25 #30 #32): the newest write on any of them
   is #30's own 02:40:16Z comment, inside `H-0427`'s window; the third-party writes are still exactly
   two — #16 `agentXBotWorks` "Fixed on PR #24 (H-0418)" (29 Nov 23:33:18Z) and #18 `agentXBotWorks`
   "Fixed on PR #26 (H-0419)" (29 Nov 23:59:31Z) — and both fixes are **unmerged**: #24
   `CHANGES_REQUESTED`/`BLOCKED`, #26 `APPROVED`/`CLEAN`, so #16 and #18 are merge-pending, not open
   findings. Do not re-derive their diagnoses. [#36](https://github.com/vicowa-botworks/delivery-factory/issues/36),
   filed 02:40:02Z, reads `OPEN` with **zero comments**; the escalated artifact (#527) still has no
   non-unit write, so its bound holds.
3. **UPDATED — the row the queue ranks *above* this one has now waited three hours for a tick that
   has never once run.** #24's review `hermesvicowa CHANGES_REQUESTED 2026-11-30T00:03:22Z`
   (5,934 characters) is newer than its head `1cc9fee` (committed 23:17:12Z) — the exact condition
   `factory/factory.sh:21` "address_review     respond to review" dispatches, and that table row sits
   directly above `factory/factory.sh:22` "fix red checks          one tick", the class this row
   occupies. Unanswered **10,783 s (2 h 59 m 43 s)** at `H-0428`'s writing, and the journal has
   emitted **seventeen** `TICK-START` lines, **seventeen** of them `checks_failing:527` — no other
   unit has ever been started in the journal's whole life (opens 2026-11-26T20:51:29Z). What the
   pass's `PASS units=17` is made of was **not** derived, so the claim owed here is the narrow one:
   the top-ranked class has had zero ticks for three hours. **Answering #24 is that row's tick's
   work, not this row's.**
4. **UPDATED — the approval-latency number is complete, and the wave gap is less than half it.**
   The supervisor poked #35 at its `TICK-DONE` (`HARNESS-POKED pr:35`, team ask, 02:22:25Z).
   `H-0427` read #35 at choose-time 02:36:59Z and got `reviewDecision` empty, `reviews: []`, the
   request still held — its own new-class specimen, posted on #30 at 02:40:16Z — and left the final
   latency **unknown**. This wave's read at 03:01:12Z: `APPROVED`, review
   `hermesvicowa APPROVED 2026-11-30T02:52:39Z` (6,411 characters), `mergeStateStatus CLEAN`,
   `reviewRequests` empty. **Final latency 1,814 s (30 m 14 s), i.e. 940 s (15 m 40 s) after the read
   that needed it.** Series: 38 s (#27), 8 m 37 s (#31), 11 m 32 s (#33), 4 m 01 s (#34),
   30 m 14 s (#35), against an 11–12 minute `FACTORY_INTERVAL`. What dies is not the choose-time read
   but the softer inference behind "the poke fires at `TICK-DONE`, so the next wave will see the
   verdict": the shipped cadence is **under half** the observed upper latency, so a push-target
   instruction keyed to the wave gap is unsafe, and only the read at the instant of choosing is live.
   Nothing was posted on #30 — the class is there, the bound forbids reprints, and the completion
   belongs in the entry. Series and entries: `H-0423`–`H-0428`.
5. **UPDATED — this wave's own choose-time read was the same empty shape, one wave on.** #37 was
   poked at 02:47:22Z (`ACTION … pulls/37/requested_reviewers`, then `HARNESS-POKED pr:37`; that
   pass's sweep read `open=10 asked=2 held=8`) and at 03:01:12Z — 943 s later — answered
   `reviewDecision` empty, `reviews: []`, `reviewRequests` holding `Team workers`, `CLEAN`. Ask held,
   verdict absent, second pass running: the fresh ref stands on permanence (a pushed commit can never
   come off a branch; force-push is denied), not on spending a verdict.
6. **UPDATED — the queue-starvation defect is [#36](https://github.com/vicowa-botworks/delivery-factory/issues/36),
   filed, quiet, and never dispatched.** Receipts are on the issue; the re-count this wave: **2,944
   `REFUSED branch:` journal lines, zero after 2026-11-29T20:17:31Z**; sixteen `END` lines since, all
   `ticks_started=1`; the last `ticks_started=0` pass in the journal is 2026-11-29T20:05:30Z, twelve
   minutes before the first model tick. Mechanism — the tick's model run inherits the dispatch loop's
   stdin (`300f2ff` blob line 2720, openable with
   `git -C /home/rodney/prj/delivery-factory-live show 300f2ff:factory/factory.sh | sed -n '2720p'`;
   the invoke at blob line 1845 redirects stdout/stderr only, `>"$log" 2>&1`) — is hypothesis plus
   shape-fixture, not trace; the real child is uninstrumented and the issue says so. **The bootstrap
   hazard, new to this hand-off: the fix cannot arrive by dispatch, because the defect it fixes is
   what stops the queue from ever reaching it.** It needs a person, or a unit aimed at #36 by hand.
   The fix itself: one token `</dev/null` at the invoke plus a leg under `factory/selftest.d/`, in its
   own branch — never inside a park branch.
7. **The row dispatches despite its marker; this tick is the specimen again.** `TICK-START
   checks_failing:527` fired at 02:59:31Z against a pull request whose `labels` read `question` at
   03:01:30Z. Mechanism is `H-0421`'s blob pair (exec'd `b23329c` never asks for `labels`; trunk
   `5d876f1` emits `parked`), inherited not re-derived.
8. **The pile is merge-bound and grew to ten.** At 03:01Z the ten open harness pull requests are #20,
   #22, #26, #27, #31, #33, #34, #35 `APPROVED`/`CLEAN`/`MERGEABLE`, #24 `CHANGES_REQUESTED`/`BLOCKED`,
   #37 unreviewed; none is `DIRTY`. `docs/factory.md:770` "and merging stays a human act here." is
   why review minutes that do arrive in half an hour do not drain it. This wave is the eleventh.
9. **#16 still keeps this row in the wrong repository, and Step 0's wire is closed at the ref layer.**
   The branch the prompt names, `agent/split-tool-provenance`, is the **head-ref name of
   parental-lockout PR #527 itself** (title, read back again this wave: "docs(scripts): name the
   canonical home of the split tool (carried from delivery-factory #13)"), and it also exists as a
   **local branch in this harness clone at `b5b4bee`**, which `git merge-base --is-ancestor` puts
   inside `HEAD` and the API calls the head of open pull request **#22** — so the name the tick is
   handed resolves to a commit this chain already contains. The tree arrived on the chain's previous
   head (`agent/parked-row-eleventh-park` at `4fcd1ee`, equal to #37's `headRefOid`) with this
   dispatch's own claim live (`TREE-CLAIM` pid 1013139, `ps`: `bash …/factory/factory.sh`). Eighth
   wave: investigate, then work.
10. **UPDATED — the eight stranded rows, first-hand this wave.**
    `gh pr list --repo vicowa-botworks/parental-lockout --state open --json number,headRefName`
    returns exactly one row (#527), so none of the eight `branch_without_pr` names carries an open
    pull request: the `[]` inherited from `H-0426` is confirmed, not assumed. They remain #16's
    specimens, unreachable from a harness tree until #24 merges.
11. **`gh api` is refused whole, reads included, and the refusal is textual and whole-command** —
    inherited from `H-0426` (not re-met this wave); thread reads are `gh pr view <n> --json
    comments,reviews`. A `Portable shell scanner cannot analyze command: unterminated-quote` refusal is
    the same class of hazard: this wave hit it with a nested-quote `grep` inside `$( )` and lost one
    call, so keep the quoting flat.
12. **A `jq` slip is a result, not noise** — inherited from `H-0427`; read the error text before
    re-writing anything.

**The row's price, re-paired** (`TICK-DONE` carries no duration; `#3382`): **sixteen completed
dispatches, 13,147 s** (496 `exit=124`, 2,055, 150, 241, 591, 941, 230, 957, 874, 912, 1,229, 1,621,
589, 599, 833, 829); `TICK-START` 02:59:31Z is the seventeenth, in flight. Every other queue unit has
gone unvisited across all seventeen.

## What is still owed, in the order it blocks

1. **A person owes the box that runs the timer one command**: `git -C
   /home/rodney/prj/delivery-factory-live pull --ff-only`, under the claim protocol
   (`factory_tree_claim_check` first, H-0340). Re-read this wave at 03:02Z: HEAD `300f2ff`, behind
   **40**, `SUPERVISOR-FF-REFUSED` at **385** lines, printed by the pass that dispatched this one. It
   is what converts `checks_failing:527` into `parked` (blob-pair proof in `H-0421`, mechanism and
   costed ways out on [#21](https://github.com/vicowa-botworks/delivery-factory/issues/21)); no
   automated component can do it (#3375), and it is also the only thing that would let merged
   supervisor-side fixes — #36's included — reach a real dispatch.
2. **A maintainer owes ten merges and one answer.** The merges: finding 8's eight that read
   `APPROVED`/`CLEAN` plus #24 once its ask is answered, and this wave's pull request when it joins
   them — findings 2 and 3 say two of them are somebody else's finished work. The answer: the
   `tzdata` re-pin on parental-lockout #527; the four options live only in the question comment,
   `D-0103` was never committed, and `H-0421` re-probed the dead `2026e` 6-of-6 — do not re-probe per
   wave. Readability budget, unchanged at 19,514 characters against a 2,028-character question.
3. **[#36](https://github.com/vicowa-botworks/delivery-factory/issues/36)'s fix** — one token
   `</dev/null` at the tick's model-run invoke plus a `factory/selftest.d/` leg asserting it. The
   receipts and the fixture are already on the issue; do not re-file it (the #28/#29 duplicate is the
   cautionary specimen), do not land it inside a park branch, and see finding 6 for why dispatch will
   never hand it to a unit.
4. **[#24](https://github.com/vicowa-botworks/delivery-factory/pull/24)'s ask** — 5,934 characters,
   unanswered since 00:03:22Z, in the class that outranks this row (finding 3). It is another unit's
   tick; this row's only contribution is the measurement.
5. **[#16](https://github.com/vicowa-botworks/delivery-factory/issues/16)** — fix exists on #24,
   `CHANGES_REQUESTED` since 00:03:22Z; the issue reads "Fixed". The eight stranded rows (#16's
   specimens) stay unreachable from a harness tree until it merges.
6. **[#18](https://github.com/vicowa-botworks/delivery-factory/issues/18)** — fix exists on #26
   (`APPROVED`/`CLEAN`), so `SKILL.md`'s `scripts/check-next-md.sh` claim and the two missing
   `make verify` clauses (#19) stay a person's two-option decision until that merge lands. **Never
   quote a `check-next-md` verdict in a delivery-factory pull request** — quote the `rc=127` and
   cite #19.
7. **[#21](https://github.com/vicowa-botworks/delivery-factory/issues/21)** — no repair path for the
   post-split harness checkout. **Do not re-post the price every wave** (`H-0422`'s 24 h bound
   reaches harness issues); the price lives here and in the decision log.
8. **[#23](https://github.com/vicowa-botworks/delivery-factory/issues/23)** — no unit-side reviewer
   verb; the supervisor's poke demonstrably works and the verdict demonstrably arrives — at 38 s and
   at 30 m 14 s, so "arrives" is not "arrives before the next wave" (finding 4). Say on the PR when a
   poke is owed; never treat the missing ask as your slip.
9. **[#30](https://github.com/vicowa-botworks/delivery-factory/issues/30)** — read the push target at
   the instant of choosing. Five latency specimens plus this wave's confirmation that the read still
   answers empty with the request held 943 s after a poke; the series lives in `H-0423`–`H-0428`. Post
   again only for a further new class or on the maintainer's ask.
10. **[#25](https://github.com/vicowa-botworks/delivery-factory/issues/25)** — `check-decisions.py`
    never judges a `REV:path:line` anchor, so write the command that opens any revision-qualified
    pointer. Every `300f2ff:`-qualified coordinate this chain writes carries its `git show` command for
    that reason.
11. **[#32](https://github.com/vicowa-botworks/delivery-factory/issues/32)** — the gate can go red on
    an unchanged tree: two selftest legs swallow `awk` failures under `2>/dev/null`, so a dead scanner
    prints "the sentence is missing". Two of three runs on one unchanged tree were green for `H-0423`.
12. **The 2,700 s ceiling** (#301's `exit=124` class): the journal's `TICK-FAILED` sentence is a canned
    configured ceiling (#28) — pair `TICK-START` to `TICK-DONE`, and on the no-`TICK-START` path print
    `elapsed=unknown`.

## Constraints a stranger would break

- **A repeat pass posts to the escalated artifact only on a non-empty delta** (`H-0422`, applied seven
  times by `H-0428`): options changed, verdict unfroze (a new CI run), a maintainer wrote on *that*
  artifact, the marker moved — **or the last pointer is older than 24 h. The live pointer is
  `H-0421`'s, posted 2026-11-30T00:01:46Z, so the bound trips at 1 Dec 00:01:46Z — the first wave
  after that instant owes #527 a short pointer (what is new, the corrected cost from the pairing
  section, the one command that ends it), never a fresh copy of the receipts.** Silence while the
  artifact holds *no* explanation of the park is still wrong (#313), and it holds one.
- **Read the delta over all eight owed artifacts plus #36** (finding 2), not the previous wave's
  sample, and remember the unit's own comments are not a delta.
- **Pick the push target from the API, in the same breath as the push** (`H-0423`).
  **UPDATED by finding 4: the read's answer is not predictable from the cadence in either direction —
  one poke produced a verdict in 38 s, another in 30 m 14 s, 15 m 40 s after the read that needed it —
  so the read is not a formality you may skip when you "expect" APPROVED, and no instruction may key
  itself to the wave gap. The reason to cut a fresh ref survives an empty answer: a pushed commit
  cannot be taken off a branch (force-push denied), so the choice rests on permanence, not on spending
  a verdict.**
- **Do not turn the specimen series into comment spam on #30** (finding 4): extend the series in your
  own entry; the issue hears only about a new class or on the maintainer's ask.
- **A lone `make verify` red is a hypothesis, not a verdict** (`H-0423`, #32). If the red leg's input
  file is not in your diff, re-run and read that leg's `pos_say` lines first. Run the gate scrubbed,
  redirected: `SCRUB=$(env | grep -o '^FACTORY_[A-Z_]*' | sed 's/^/-u /' | tr '\n' ' ');
  env $SCRUB make verify > /tmp/verify.log 2>&1; echo rc=$?`.
- **Step 0's branch-mismatch wire fires on every pass of this row** (finding 9): the named branch is
  #527's own head-ref in the product repository, and in this clone also a stale local branch pointing
  inside the chain. `factory_tree_claim_check` plus `ps` on the holding pid; "my own dispatch holds my
  tree" is the measured normal. Stopping at the wire is the silence the skill calls the worst outcome.
- **`gh api` is refused whole** — reads included, and it silences every earlier stage of a compound
  command that contains the token. Grep your own command before suspecting the API. Keep shell quoting
  flat: a nested-quote command the scanner cannot parse is refused outright and costs a call (finding
  11).
- **An `APPROVED` review on #527 is not an answer to the pin question**; do not touch the pin or
  `internal/schedule` on its strength. Likewise an issue saying "Fixed" is not a merge: check the pull
  request's own verdict before believing the claim (finding 2).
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
