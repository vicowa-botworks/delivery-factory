# NEXT — `checks_failing:527`, tenth wave, shipped as `H-0426` on `agent/parked-row-tenth-park` (a new pull request stacked on #34, whose `APPROVED` landed 4 m 01 s after the poke and 7 m 59 s before this tick began — the fourth specimen, and the falsifier `H-0425` named did not arrive)

Rewritten before the push (30 Nov 02:08–02:50Z), carrying every line of `H-0425`'s hand-off that is
still true, **correcting two that went false**, and applying `H-0422`'s bound a fifth time: this wave
writes **nothing** on parental-lockout #527 (delta empty on all four predicates), and nothing on #30,
#16, #18 or #24. Written in delivery-factory, whose `make verify` has no clause that reads this file
(#19) — see *Constraints a stranger would break*.

## What this chain ships

`H-0421`–`H-0426` (the first five inherited unchanged). No pin, no test expectation, no label, no
harness code, in any of them. The findings, each re-measured this wave or honestly inherited:

1. **The red row is a frozen verdict and a unit cannot refresh it.** At 02:09Z #527 reads `OPEN` /
   `APPROVED`/`UNSTABLE`, head `2b5780b`, labels `question`; eight comments summing **19,514
   characters** (re-summed per comment, byte-identical to four waves running), all by the unit's own
   identity; the one review is still `hermesvicowa APPROVED 2026-11-29T20:31:51Z` and says in its own
   words it is not the answer. `gh run list --repo vicowa-botworks/parental-lockout --branch
   agent/split-tool-provenance` answers the same two runs — `46305187679` `cancelled`, `46306316816`
   `failure` — no third attempt. `factory/triage.sh:609` "a check concluded failure ($merge_state)" is
   the sentence that opens the tick; the pin on trunk still ends `TZDATA_VERSION:
   2026e-0ubuntu0.26.04.1` (`git -C /home/rodney/prj/parental-lockout show origin/main:.github/workflows/ci.yml
   | sed -n '114p'`).
2. **CORRECTED — the delta predicate must be read over every artifact the hand-off owes, not the last
   wave's sample.** `H-0425` wrote "No maintainer write on any harness-side issue either" over four
   issues; read over the eight this file owes, two carry third-party writes: **#16** `agentXBotWorks`
   "Fixed on PR #24 (`H-0418`)" (29 Nov 23:33:18Z) and **#18** `agentXBotWorks` "Fixed on PR #26
   (`H-0419`)" (29 Nov 23:59:31Z). Both fixes are unmerged (#24 `CHANGES_REQUESTED`/`BLOCKED`, #26
   `APPROVED`/`CLEAN`), so #16 and #18 are **merge-pending, not open findings** — do not re-derive their
   diagnoses. This does not unfreeze the #527 bound: the escalated artifact still has no non-unit write.
3. **NEW — #24's change request is readable, unanswered, and being answered with a poke.** Review
   `hermesvicowa CHANGES_REQUESTED 2026-11-30T00:03:22Z`, **5,934-character** body ("## Review — #16: a
   dispatch cuts trees of its own repository"), head `1cc9fee` committed 23:17:12Z → the review is newer
   than the head, the exact condition `factory/factory.sh:21` "one tick, WITH the ask in its prompt"
   dispatches, in a class that ranks above this row. No tick has ever run for #24; the journal shows
   `HARNESS-POKED pr:24` twice, the second 32 m 43 s after the change request. **Answering it is the
   next `address_review` tick's work, not this row's.**
4. **NEW — the queue behind this row has gone silent since the first tick, and the tick is the
   difference.** 2,944 `REFUSED branch:` journal lines, **0** of them after 20:17:31Z, when this row's
   first tick began; before it a no-tick pass printed all eight refusals. Since then, fifteen passes each
   print `NEXT checks_failing 527` → `QUEUED 9 unit(s) remain after 1 tick(s)` → `END rc=0
   ticks_started=1`, with no `NEXT`/`DEFERRED`/`REFUSED`/`NOT-STARTED` for any other row. Tick cap
   (`factory/common.sh:235` "FACTORY_MAX_TICKS=${FACTORY_MAX_TICKS:-3}", unset in the installed unit) and
   pass budget (599 s of 5400 s) are both far from their guards. Best surviving explanation, stated as a
   hypothesis with one gap: the tick's model run inherits the dispatch loop's stdin (`done < <(printf
   '%s\n' "$ranked" | sort …)`) and drains the unread rows — no `</dev/null` redirect exists anywhere in
   `factory_tick`'s body in the exec'd blob. **File it next wave with its receipts, searched first in all
   states (#3373); searched 30 Nov 02:35Z, nothing covers it.**
5. **The row dispatches despite its marker; this tick is the specimen again.** `TICK-START
   checks_failing:527` fired at 02:08:31Z against a pull request whose `labels` read `question` at
   02:09Z. Mechanism is `H-0421`'s blob pair (exec'd `b23329c` never asks for `labels`; trunk `5d876f1`
   emits `parked`), inherited not re-derived.
6. **The expiring-ref defect, fourth specimen; cadence determinism stands.** Poke at `TICK-DONE`
   (01:56:31Z) → `APPROVED` 02:00:32Z = **4 m 01 s**, before this tick's `TICK-START`; choose-time read at
   02:16Z answered `APPROVED`/`CLEAN`, so a fresh ref was cut again. Series 38 s / 8 m 37 s / 11 m 32 s /
   4 m 01 s, all inside the 11–12 min wave gap. The falsifier (an approval surviving past choose-time)
   has not arrived; if it ever does, that is the *new-class* specimen #30 is owed.
7. **The pile is merge-bound.** At 02:11Z the open harness pull requests are #20, #22, #26, #27, #31,
   #33, #34 all `APPROVED`/`CLEAN`/`MERGEABLE` and #24 `CHANGES_REQUESTED`/`BLOCKED`; none is `DIRTY`.
   `docs/factory.md:770` "and merging stays a human act here." is why review minutes do not drain it.
   This wave is the ninth open pull request.
8. **#16 still keeps this row in the wrong repository, and the eight stranded rows are re-derived, not
   remembered.** Seven are local heads of the product checkout, one (`wip/issue-204-nav-preserved`, 1
   commit ahead) is an origin head; commits ahead in the prompt's order 5, 3, 1, 6, 11, 2, 1, 2; no open
   parental-lockout pull request heads any of them (`gh pr list … | []`). `wip/issue-204-page-comparison-preserved`
   is absent from the eight correctly — `git rev-list --count origin/main..origin/…` answers `0`.
9. **`gh api` is refused whole, reads included, and the refusal is textual and whole-command** — re-met
   this wave when a probe chain naming the token printed nothing at all, including the stages before it.
   Thread reads are `gh pr view <n> --json comments,reviews`.
10. **Step 0's branch-mismatch wire, sixth time, innocent again.** Prompt named
    `agent/split-tool-provenance`; `git ls-remote origin` returned zero lines; the tree arrived on
    `agent/parked-row-ninth-park` at `154bdbf`; `factory_tree_claim_check` → `TREE-HELD …
    held-by=checks_failing:527 227213`, `ps` → this tick's own `factory.sh`. Investigate, then work.

**The row's price, re-paired** (`TICK-DONE` carries no duration; `#3382`): **fourteen completed
dispatches, 11,485 s** (496 `exit=124`, 2,055, 150, 241, 591, 941, 230, 957, 874, 912, 1,229, 1,621,
589, 599); `TICK-START` 02:08:31Z is the fifteenth. Cross-check: 15 `TICK-START` lines in the journal,
all this row, and 15 per-tick logs all named `checks_failing:527.log`.

## What is still owed, in the order it blocks

1. **A person owes the box that runs the timer one command**: `git -C
   /home/rodney/prj/delivery-factory-live pull --ff-only`, under the claim protocol
   (`factory_tree_claim_check` first, H-0340). Re-read this wave at 02:14Z: HEAD `300f2ff`, behind
   **40**, `SUPERVISOR-FF-REFUSED` at **383** lines, printed by this very pass. It is what converts
   `checks_failing:527` into `parked` (blob-pair proof in `H-0421`, mechanism and costed ways out on
   [#21](https://github.com/vicowa-botworks/delivery-factory/issues/21)); no automated component can do
   it (#3375).
2. **A maintainer owes eight merges and one answer.** The merges: finding 7 (#20, #22, #26, #27, #31,
   #33, #34) plus #24 once its ask is answered — findings 2 and 3 say two of them are somebody else's
   finished work. The answer: the `tzdata` re-pin on parental-lockout #527; the four options live only in
   the question comment, `D-0103` was never committed, and `H-0421` re-probed the dead `2026e` 6-of-6 —
   do not re-probe per wave. Readability budget, unchanged at 19,514 characters against a 2,028-character
   question.
3. **File the queue-stdin defect (finding 4)** — search all states first (#3373), carry the 2,944/0
   split, the tick-cap and budget numbers, and the `awk` probe that shows no `</dev/null` in
   `factory_tick`. It is a harness-code fix of one token plus a leg under `factory/selftest.d/`, and it
   is worth more in its own branch than inside a park branch.
4. **[#16](https://github.com/vicowa-botworks/delivery-factory/issues/16)** — fix exists on #24,
   `CHANGES_REQUESTED` since 00:03:22Z, unanswered for 2 h 15 m at this writing; the issue reads "Fixed".
   The eight stranded rows (#16's specimens) stay unreachable from a harness tree until it merges.
5. **[#18](https://github.com/vicowa-botworks/delivery-factory/issues/18)** — fix exists on #26
   (`APPROVED`/`CLEAN`), so `SKILL.md`'s `scripts/check-next-md.sh` claim and the two missing `make
   verify` clauses (#19) stay a person's two-option decision until that merge lands. **Never quote a
   `check-next-md` verdict in a delivery-factory pull request** — quote the `rc=127` and cite #19.
6. **[#21](https://github.com/vicowa-botworks/delivery-factory/issues/21)** — no repair path for the
   post-split harness checkout. **Do not re-post the price every wave** (`H-0422`'s 24 h bound reaches
   harness issues); the price lives here and in the decision log.
7. **[#23](https://github.com/vicowa-botworks/delivery-factory/issues/23)** — no unit-side reviewer verb;
   the supervisor's poke demonstrably works and is answered in minutes (finding 6's series). Say on the
   PR when a poke is owed; never treat the missing ask as your slip.
8. **[#30](https://github.com/vicowa-botworks/delivery-factory/issues/30)** — read the push target at the
   instant of choosing. Four specimens; the series and the cadence-determinism finding live in
   `H-0423`–`H-0426`, not in per-wave comments. Post again only for a new-class specimen or on the
   maintainer's ask.
9. **[#25](https://github.com/vicowa-botworks/delivery-factory/issues/25)** — `check-decisions.py` never
   judges a `REV:path:line` anchor, so write the command that opens any revision-qualified pointer.
10. **[#32](https://github.com/vicowa-botworks/delivery-factory/issues/32)** — the gate can go red on an
    unchanged tree: two selftest legs swallow `awk` failures under `2>/dev/null`, so a dead scanner
    prints "the sentence is missing". Two of three runs on one unchanged tree were green for `H-0423`.
11. **The 2,700 s ceiling** (#301's `exit=124` class): the journal's `TICK-FAILED` sentence is a canned
    configured ceiling (#28) — pair `TICK-START` to `TICK-DONE`, and on the no-`TICK-START` path print
    `elapsed=unknown`.

## Constraints a stranger would break

- **A repeat pass posts to the escalated artifact only on a non-empty delta** (`H-0422`, applied five
  times by `H-0426`): options changed, verdict unfroze (a new CI run), a maintainer wrote on *that*
  artifact, the marker moved — **or the last pointer is older than 24 h. The live pointer is
  `H-0421`'s, posted 2026-11-30T00:01:46Z, so the bound trips at 1 Dec 00:01:46Z**: a wave after that
  instant posts a short pointer (what is new, the corrected cost from the pairing section, the one
  command that ends it), never a fresh copy of the receipts. Silence while the artifact holds *no*
  explanation of the park is still wrong (#313).
- **Read the delta over all eight owed artifacts** (finding 2), not the previous wave's four: the two
  third-party writes this repository has are on #16 and #18 and both were missed.
- **Pick the push target from the API, in the same breath as the push** (`H-0423`, four waves running):
  `gh pr view <n> --json reviewDecision,mergeStateStatus` on the pull request whose head the ref is; if
  it answers `APPROVED`, cut a new ref stacked on its head. Re-read *this* file's own ref
  (`agent/parked-row-tenth-park`, opened by this very wave) — its permission is a hint to check, not a
  permission.
- **Do not turn the specimen series into comment spam on #30** (finding 6): extend the series in your own
  entry; the issue hears only about a new class or on the maintainer's ask.
- **A lone `make verify` red is a hypothesis, not a verdict** (`H-0423`, #32). If the red leg's input
  file is not in your diff, re-run and read that leg's `pos_say` lines first. Run the gate scrubbed,
  redirected: `SCRUB=$(env | grep -o '^FACTORY_[A-Z_]*' | sed 's/^/-u /' | tr '\n' ' '); env $SCRUB make
  verify > /tmp/verify.log 2>&1; echo rc=$?`.
- **Step 0's branch-mismatch wire fires on every pass of this row** (finding 10): `factory_tree_claim_check`
  plus `ps` on the holding pid; "my own dispatch holds my tree" is the measured normal case. Stopping at
  the wire is the silence the skill calls the worst outcome.
- **`gh api` is refused whole** — reads included, and it silences every earlier stage of a compound
  command that contains the token. Grep your own command before suspecting the API.
- **An `APPROVED` review on #527 is not an answer to the pin question**; do not touch the pin or
  `internal/schedule` on its strength. Likewise an issue saying "Fixed" is not a merge: check the pull
  request's own verdict before believing the claim (finding 2).
- **Nothing in this repository reads `NEXT.md`** (#19) — the shape rules here are convention. A line
  another unit wrote that is still true belongs in *your* version (deletion is the #337 failure); a line
  naming live state goes false without the file changing, so re-read anything live in it.
- **Do not `git pull` the harness checkout while a tick may be running**, and do not widen the #489
  `not-this-pass` gate from inside a pass (H-0056/H-0408 chose report-without-repairing; H-0418 weighed
  widening and withheld it). `--ff-only` only, never `--force` or a rebase.
- **`POINTER_DEBT` is 363 and may only fall**: every `path:line` needs a ≥16-character quotation opening
  on the coordinate's own physical line — a wrapped quote switches the ratchet off for the whole
  repository (#369). In this repository prefer the function name, and write the command that opens a
  coordinate the gate cannot read (a line number in the *exec'd* checkout is not a pointer this tree can
  verify).
