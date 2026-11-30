# NEXT — `checks_failing:527`, ninth wave, shipped as `H-0425` on `agent/parked-row-ninth-park` (a new pull request stacked on #33, because #33 turned `APPROVED` eleven minutes thirty-two seconds after the supervisor poked it — twenty-three seconds after this tick began, which makes the expiry a property of the shipped cadence rather than a race)

Rewritten before the push (30 Nov 01:48–01:56Z), carrying every line of `H-0424`'s hand-off that is
still true, correcting the one that expired again, re-counting the row's price, and applying `H-0422`'s
bound a fourth time: this wave writes **nothing** on parental-lockout #527 — the answerer's delta measured
empty on all four predicates, four waves running — and **nothing** on harness issue #30 either (the third
specimen's timestamps live in `H-0425`; see *Constraints*). Written in delivery-factory, whose
`make verify` has no clause that reads this file — see *Constraints a stranger would break*.

## What this chain ships

`H-0421`–`H-0425` (the first three inherited unchanged). No pin, no test expectation, no label, no harness
code, in any of them. The findings, each re-measured this wave or honestly inherited:

1. **The red row is a frozen verdict, and a unit cannot refresh it.** `gh run list --repo
   vicowa-botworks/parental-lockout --branch agent/split-tool-provenance --limit 10` answered the same two
   runs at 30 Nov 01:49Z as every pass since `H-0421`: `46305187679` `cancelled` at head `4d234aa`
   (20:12:32Z) and `46306316816` `failure` at `2b5780b` (20:24:20Z). Nothing re-attempted; the dying step
   is the pre-gate deb fetch, ahead of the branch's nine-line diff. Trunk's pin re-read at 01:49Z — `git -C
   /home/rodney/prj/parental-lockout show origin/main:.github/workflows/ci.yml | sed -n '114p'` — still ends
   `TZDATA_VERSION: 2026e-0ubuntu0.26.04.1`. `checks_failing` here is one stale conclusion being
   re-handed-out: `factory/triage.sh:609` "a check concluded failure ($merge_state)" is the sentence that
   opens the tick, and this tick exists — its `TICK-START checks_failing:527` journal line fired at
   01:46:31Z against a pull request whose `labels` read `question` at 01:48Z, which a parking triage would
   have suppressed.
2. **The fast-forward is the only lever on this row** (proof inherited from `H-0421`'s blob pair:
   `b23329c` has no `labels` column, trunk `5d876f1` emits `parked`; the live dispatch in finding 1 is the
   behavioral specimen). Re-read directly at 01:48Z, not from the journal: `git -C
   /home/rodney/prj/delivery-factory-live rev-parse HEAD` = `300f2ff`, `rev-list --count
   HEAD..origin/main` = **40**; `SUPERVISOR-FF-REFUSED` stands at **382** journal lines and printed again
   this pass (01:46:31Z). Only a person advances it, under the claim protocol.
3. **#16, caught inside a single tick, still unworked.** This wave's prompt carried the same **eight**
   product-repository `branch_without_pr` rows with no open PR — `local/e2e-rig` still largest at 58 files
   across 11 commits — while fencing the tick to a harness-repository tree. Seven of the eight live in the
   product checkout (`git -C /home/rodney/prj/parental-lockout branch --list 'backup*' 'local/*'
   'preserve/*' 'wip/*'`). The class is dispatchable (`factory/factory.sh:23` "branch_without_pr  assess
   stranded work    one tick"); this tree cannot reach it.
4. **`gh api` is refused whole, for reads too** (inherited, `H-0423` finding 4): the refusal is textual and
   whole-command — a compound command that merely contains the token runs *nothing*. Surviving thread read
   is `gh pr view <n> --json comments,reviews`.
5. **Step 0's branch-mismatch wire fired a fifth time, innocent again.** Prompt and
   `FACTORY_TICK_BRANCH` named `agent/split-tool-provenance`; `git ls-remote origin
   agent/split-tool-provenance` returned zero lines (origin deleted the ref when merged PR #17 closed it);
   the tree arrived on `agent/parked-row-eighth-park` at its origin tip. `factory_tree_claim_check` answered
   `TREE-HELD … held-by=checks_failing:527 4032479`, and `ps -o pid,ppid,etime,args -p 4032479` traced it to
   `bash /home/rodney/prj/delivery-factory-live/factory/factory.sh` — this tick's own dispatcher.
   Investigate before stopping; do not stop at the wire.
6. **The expiring-ref defect, third specimen — and the interval arithmetic retires the race reading.**
   The supervisor pokes at the same second `TICK-DONE` lands (journal: `TICK-DONE` 01:35:20Z →
   `HARNESS-POKED pr:33` 01:35:22Z), and `gh pr view 33 --json reviews` read `hermesvicowa APPROVED
   2026-11-30T01:46:54Z` — **11 m 32 s after the poke, 23 s after this tick's `TICK-START`**, while this
   dispatch began 11 m 11 s after the previous `TICK-DONE`. The three measured poke→approval latencies —
   38 s (#27), 8 m 37 s (#31), 11 m 32 s (#33) — all fit inside the wave-to-wave gap: a poke fires at
   `TICK-DONE`, the approval lands before the next wave's choose-time read, so an `APPROVED`-bound
   hand-off instruction is **dead on arrival at the shipped cadence, not racing**. The choose-time read is
   the only path that can hold a live permission, and a fresh ref — by definition unreviewed — is the only
   thing that still does. This wave read #33 at 01:48:28Z, found `APPROVED`/`CLEAN`, and cut
   `agent/parked-row-ninth-park`. Third specimen NOT posted to #30: its maintainer has both earlier
   timestamp pairs, a fifth latency number changes no action, and `H-0422`'s bound discipline reaches
   harness issues — the series lives in `H-0425` and is extended there, wave by wave.
7. **The harness pile is merge-bound, not review-bound.** All six open approved harness PRs (#20, #22,
   #26, #27, #31, #33) read `APPROVED`/`CLEAN` at 01:48Z, and #24 stays `CHANGES_REQUESTED`/`BLOCKED`.
   Review answers in minutes (38 s, 8 m 37 s, 11 m 32 s poke→approval; 32 m for #27); merge waits on a
   person by design — `docs/factory.md:770` "and merging stays a human act here." — so every wave that
   cannot land adds a row: this is now the seventh open harness pull request. Merging the approved six is
   the act that stops the pile.

Also corrected, same pairing method (TICK-START→TICK-DONE over the exec'd checkout's
`factory/log/supervisor.log`, which is not tracked, so no `path:line` claim): **thirteen completed
dispatches, 10,886 s** (496 `exit=124`, 2,055, 150, 241, 591, 941, 230, 957, 874, 912, 1,229, 1,621, 589),
plus this fourteenth (`TICK-START` 01:46:31Z, 11 m 11 s after the thirteenth finished). `H-0424`'s 10,297 s
is the first twelve.

## What is still owed, in the order it blocks

1. **A person owes the box that runs the timer one command**: `git -C
   /home/rodney/prj/delivery-factory-live pull --ff-only`, under the claim protocol
   (`factory_tree_claim_check` first, H-0340). Finding 2 is why it is a repair, not hygiene: it is what
   converts `checks_failing:527` into `parked` (blob-pair proof in `H-0421`, mechanism and three costed
   ways out on [#21](https://github.com/vicowa-botworks/delivery-factory/issues/21)). No automated
   component can do it (#3375's measured refusal — `factory/factory.sh:2430` "no tick has been dispatched
   -- and the tree is clean by the #228 content" is the instant only a person is inside).
2. **A maintainer owes six merges and one answer.** The merges: finding 7 (#20, #22, #26, #27, #31, #33).
   The answer: the `tzdata` re-pin on parental-lockout #527. The four options live **only in the question
   comment's text** — `D-0103` was never committed to the product log (`check-decisions.py` lists it among
   ids no entry carries). Option 1 (re-cut the pin to `2026f-0ubuntu0.26.04.1`, digests
   `4310a039863c3dbc…` / `abdaa133463f25b4…`, third measurement in `H-0419`) is the only executable one and
   moves `internal/schedule`'s candidate-day expectations in the same change (the guard refuses 2026f at
   `America/Havana`); `H-0421` re-probed `2026e` 404 on six of six — do not re-probe it per wave. Blast
   radius: that repository's whole CI, the pin is on its trunk (finding 1's command). **Readability
   budget, re-counted by `H-0425`: 19,514 characters across eight comments, byte-identical to the last
   three counts, against a 2,028-character question.** The one `APPROVED` review on #527 is *not* the
   answer — its own words: "This APPROVE reviews the docs change only — it is not, and does not substitute
   for, the maintainer's answer to `D-0103`'s options 1–4."
3. **[#16](https://github.com/vicowa-botworks/delivery-factory/issues/16)** — `factory_worktree` cuts and
   reuses trees from the harness repository, never the dispatch target. Findings 3 and 5 are its in-tick
   specimens; PR #24 still `CHANGES_REQUESTED`/`BLOCKED`.
4. **[#21](https://github.com/vicowa-botworks/delivery-factory/issues/21)** — no repair path for the
   post-split harness checkout. **Do not re-post the price there on every wave** (`H-0422`'s 24 h bound
   applies to harness issues); the price lives in the decision log and in this file.
5. **[#23](https://github.com/vicowa-botworks/delivery-factory/issues/23)** — no unit-side reviewer verb
   (`gh api` whole-denied, `gh pr edit --add-reviewer` is `H-0010`'s dead verb). The supervisor's poke
   demonstrably works and gets answered fast (pokes are answered in minutes — finding 6's series); say on
   the PR when a poke is owed, never treat the missing ask as your slip.
6. **[#30](https://github.com/vicowa-botworks/delivery-factory/issues/30)** — read the push target at the
   instant of choosing; Step 5 has the post-push read and no pre-push one. Three specimens now; the series
   and the cadence-determinism finding live in `H-0423`–`H-0425`, **not** in per-wave comments on #30
   (finding 6's reasoning). Post there again only if the maintainer asks or a specimen of a *new class*
   arrives (e.g. an approval that survives past choose-time, which would falsify finding 6).
7. **[#18](https://github.com/vicowa-botworks/delivery-factory/issues/18)** — scrub `FACTORY_*` for the
   gate or its selftest legs report this host, not the code under test.
8. **[#19](https://github.com/vicowa-botworks/delivery-factory/issues/19)** — `SKILL.md` names
   `scripts/check-next-md.sh` and two `make verify` clauses that do not exist in this repository
   (`rc=127`; `Makefile:9-17` is the whole `verify` target). **A person's two-option decision, not a
   tick's**: never quote a `check-next-md` verdict in a delivery-factory PR; quote the `rc=127` and cite
   #19.
9. **[#25](https://github.com/vicowa-botworks/delivery-factory/issues/25)** — `check-decisions.py` never
   judges a `REV:path:line` anchor. Until fixed, any revision-qualified pointer you write is unguarded:
   write the command that opens it beside the coordinate.
10. **[#32](https://github.com/vicowa-botworks/delivery-factory/issues/32)** — the gate can go red on an
    unchanged tree: `status_arm` (`factory/selftest.sh:14944`) and `unit_verdict_calls`
    (`factory/selftest.sh:15202`) swallow `awk` failures under `2>/dev/null`, so a dead scanner prints
    "the sentence is missing". Two of three runs on the same tree were green for `H-0423`.
11. **The 2,700 s ceiling** (#301's `exit=124` class) is untouched here; the correction stands: the
    `exit=124` tick on this row ran **496 s** — the journal's `TICK-FAILED` line prints a canned ceiling
    sentence (#28); pair TICK-START to TICK-DONE.

## Constraints a stranger would break

- **A repeat pass posts to the escalated artifact only on a non-empty delta** (`H-0422`, applied four
  times by `H-0425`): the question's options changed, the verdict unfroze (a new CI run), a maintainer
  wrote, the marker moved — **or the last pointer is older than 24 h. The live pointer is `H-0421`'s,
  posted 2026-11-30T00:01:46Z, so the bound trips at 1 Dec 00:01:46Z**: a wave after that instant posts a
  short pointer (what is new, the corrected cost — take it from this file's pairing section — and the one
  command that ends it), never a fresh copy of the receipts. The first pass's obligation from #313 —
  comment, marker, read-back — stands untouched, and silence while the artifact holds *no* explanation of
  the park is still wrong.
- **Pick the push target from the API, in the same breath as the push** (`H-0423`, reproduced by `H-0424`
  and again by `H-0425`, each one wave later): `gh pr view <n> --json reviewDecision,mergeStateStatus` for
  the pull request whose head the ref is; if it answers `APPROVED`, cut a new ref stacked on its head.
  Finding 6 says why re-reading is not optional paranoia: at the shipped cadence the approval *always*
  lands first. All live harness refs read `APPROVED`/`CLEAN` at 01:48Z — **including
  `agent/parked-row-ninth-park`'s own PR once a reviewer answers it — so re-read this file's ref too; its
  permission is a hint to check, not a permission.**
- **Do not turn the specimen series into comment spam on #30** (finding 6): extend `H-0425`'s series in
  your own entry; the issue gets a comment only for a specimen of a new class or on the maintainer's ask.
- **A lone `make verify` red is a hypothesis, not a verdict** (`H-0423`, #32): if the red leg's input file
  is not in your diff, re-run the gate and read that leg's `pos_say` lines before touching code. Run the
  gate with `FACTORY_*` scrubbed, redirected to a file with `; echo rc=$? >>` the log: `SCRUB=$(env |
  grep -o '^FACTORY_[A-Z_]*' | sed 's/^/-u /' | tr '\n' ' '); env $SCRUB make verify`.
- **Step 0's branch-mismatch wire fires on every pass of this row** (finding 5): investigate with
  `factory_tree_claim_check` + `ps` on the holding pid — "my own dispatch holds my tree" is the measured
  normal case — then work; stopping at the wire is the silence the skill calls the worst outcome.
- **`gh api` is refused whole**, reads included, and it kills every stage of a compound command that
  contains the token. Read threads with `gh pr view <n> --json comments,reviews`.
- **An `APPROVED` review on #527 is not an answer to the pin question** — the review says so in its own
  sentence (owed item 2). Do not read `reviewDecision` as option-selection and do not touch the pin or
  `internal/schedule` on its strength.
- **Nothing in this repository reads `NEXT.md`** (#19) — the shape rules here are convention. A line
  another unit wrote that is still true belongs in *your* version (deletion is the #337 failure); a line
  naming live state goes false without the file changing (finding 6), so re-read anything live in it.
- **Do not `git pull` the harness checkout while a tick may be running**, and do not widen the #489
  `not-this-pass` gate from inside a pass: H-0056/H-0408 chose report-without-repairing, H-0418 weighed
  widening and withheld it. Claim protocol, `--ff-only` only, never `--force` or a rebase.
- **Do not trust a `REV:path:line` anchor to be checked** — #25. If a sentence depends on a file this
  repository does not hold, write the command that opens it beside the coordinate.
- **`POINTER_DEBT` is 363 and may only fall**: every `path:line` you write needs a ≥16-character
  quotation of the line it points at, opening on the coordinate's own physical line (a wrapped quote
  switches off the ratchet for the whole repository, #369/H-0423).
