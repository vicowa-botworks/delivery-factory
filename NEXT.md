# NEXT — `checks_failing:527`, thirteenth wave, shipped as `H-0429` on `agent/parked-row-thirteenth-park` (stacked on #38, whose choose-time read came back unreviewed 968 s after its poke — the third wave running; and this is the wave that traced the starvation mechanism on the live child instead of hypothesising it)

Rewritten before the push (30 Nov 03:24–03:40Z), carrying every line of `H-0428`'s hand-off that is
still true, **updating six that changed state** (the starvation's mechanism is now a trace, not a
hypothesis; the queue's composition is finally derived; the class `H-0427`/`H-0428` said was starved is
**structurally empty** and its row below is corrected; the person's one-command ask is now a measured
A/B rather than an inference; the latency series has its sixth specimen; the pile is eleven deep),
applying `H-0422`'s bound a **eighth** time on parental-lockout #527, and making **one write to one
artifact** — a short comment on #36, whose own text named the missing measurement. Written in
delivery-factory, whose `make verify` has no clause that reads this file (#19) — see *Constraints a
stranger would break*.

## What this chain ships

`H-0421`–`H-0429` (the first eight inherited unchanged). No pin, no test expectation, no label, no
harness code, in any of them. The findings, each re-measured this wave or honestly marked inherited:

1. **The red row is a frozen verdict and a unit cannot refresh it — eighth wave.** At 03:24Z #527 reads
   `OPEN`/`APPROVED`/`UNSTABLE`/`MERGEABLE`, head `2b5780b`, labels `question`; eight comments summing
   **19,514 characters** (re-summed per comment: 2542, 2028, 309, 2358, 2991, 3556, 2972, 2758 —
   byte-identical to the last seven waves), every one authored by `virtualcodewarrior`; the one review
   is still `hermesvicowa APPROVED 2026-11-29T20:31:51Z` and is not the answer. The rollup's red row is
   `verify` of run `46306316816` (`FAILURE`, completed 20:25:46Z) while `shellcheck`, `mutation sets`,
   `packages (amd64)` and `packages (arm64)` read `SUCCESS` in the same run; no third run exists. The
   pin on trunk still ends `TZDATA_VERSION: 2026e-0ubuntu0.26.04.1`
   (`git -C /home/rodney/prj/parental-lockout show origin/main:.github/workflows/ci.yml | sed -n '114p'`,
   trunk there is `2adea1b`). **The live pointer is `H-0421`'s at 2026-11-30T00:01:46Z, 12,352 s old; the
   24 h bound trips at 2026-12-01T00:01:46Z — 20.6 h and roughly fifty dispatches of this row away.**
2. **The delta predicate is read over all nine owed artifacts, not a sample — empty a fourth pass.**
   All nine read comment-by-comment this wave (#16 #18 #19 #21 #23 #25 #30 #32 #36): the newest write on
   any of them is #30's own 02:40:16Z comment, written by this row's identity, so not a delta; the
   third-party writes are still exactly two — #16 `agentXBotWorks` "Fixed on PR #24 (H-0418)" (29 Nov
   23:33:18Z) and #18 `agentXBotWorks` "Fixed on PR #26 (H-0419)" (29 Nov 23:59:31Z) — and both fixes
   are **unmerged**: #24 `CHANGES_REQUESTED`/`BLOCKED`, #26 `APPROVED`/`CLEAN`, so #16 and #18 are
   merge-pending, not open findings. Do not re-derive their diagnoses. #19 and #25 have no comments at
   all; #36 had none until `H-0429`'s own write carrying the trace. The escalated artifact (#527) still
   has no non-unit write, so its bound holds.
3. **CORRECTED — `H-0427` and `H-0428` both said the class ranked *above* this row was starved of
   ticks. It is structurally empty, and a tick for it can never run.** #24's review `hermesvicowa
   CHANGES_REQUESTED 2026-11-30T00:03:22Z` (5,934 characters, 12,256 s old at this writing) is newer
   than its head `1cc9fee` (23:17:12Z), the exact condition `factory/factory.sh:21`
   "address_review     respond to review" dispatches, and that table row sits directly above
   `factory/factory.sh:22` "checks_failing     fix red checks". But `factory/triage.sh:156`
   "pr_json=$(gh pr list --state open --limit 100" passes no `--repo`: the pull-request half of the
   queue is whatever repository the pass stands in, and the pass's own row set is parental-lockout's
   (#527 is a parental-lockout number; the harness repository has 38 pull requests in total). **The
   eleven open harness pull requests are not rows in this queue at all** — not the nine reading
   `APPROVED`/`CLEAN`, and not #24. The only harness-side component is the poke sweep
   (`HARNESS-POKE-SWEEP repo:vicowa-botworks/delivery-factory open=11 asked=2 held=8`), which asks and
   never answers. **So answering #24 needs what #36 needs — a person, or a unit aimed at it by hand —
   and the last two hand-offs sent the next tick after a dispatch that does not exist.**
4. **NEW, and it is the thing the last two waves said nobody had — the starvation mechanism, traced on
   the live child.** Walking `/proc` from this shell to init: supervisor `bash …/factory/factory.sh` =
   pid 1402721 `fd 0 = pipe:[52755688]`; `timeout --signal=TERM --kill-after=60 2700 env …` = pid
   1405095, same inode; `opencode --standalone run --auto --agent factory --title factory
   checks_failing:527 …` = pid 1405096, same inode again. A whole-system scan of `/proc/*/fd/*` found
   **exactly six** descriptors on that inode — fd 0 and fd 63 in each of the three — and **no writer**:
   the `printf | sort` subshell had already exited, so the pipe holds only unread rows and the loop's
   next `read` hits EOF the moment the buffer empties. And the rows the loop never read **arrived in
   this tick's own prompt**: the instruction this unit was handed ends, after the scratch paragraph,
   with eight rows in the loop's own layout (`backup-tip`, `backup/audit-page-pre-rebase`,
   `backup/issue-249-session`, `backup/pre-rebase-66`, `local/e2e-rig`, `preserve/issue-222-stale-base`,
   `wip/issue-204-nav-preserved`, `preserve/issue-318-wip`) carrying field values rank `2` and age
   `1690443` (last row `1411614`) — the exact order `factory/factory.sh:2723`
   "done < <(printf '%s\n'" pipes through `sort -t$'\037' -k1,1n -k2,2nr -k3,3n`. The delimiter is
   `$'\037'`, non-printing, which is why the tail reads as run-together words. Nine workable rows minus
   the one row the loop read = the eight rows in this prompt, and this unit's own row is the absent one.
   **Two-arm fixture, one token apart:** arm A as shipped — `factory/factory.sh:1848`
   "2>&1 || status=$?" and nothing on stdin — ends `ticks_started=1` with the child printing the four
   unread rows; arm B with `</dev/null` ends `ticks_started=5` and the child prints nothing. Arm A is
   the journal's live shape (every `END` since the first model tick reads `ticks_started=1` while
   `QUEUED 9 unit(s) remain`).
5. **NEW — the composition of the queue, derived at last.** Running the *exec'd* `factory/triage.sh
   --table` from the product root answers **17 rows** — one `pr 527 checks_failing`, eight
   `branch_without_pr`, eight `delivered`, **no `issue` row of any class** — which is the pass's own
   `PASS units=17`, and whose workable subset (the PR row plus the eight branch rows) is exactly
   `QUEUED 9 unit(s) remain`. The supervisor log was 11,454 lines before the read and 11,454 after, so
   the read wrote nothing. **And all eight workable branch rows are refused by name:** the shipped
   `factory/factory.sh:415` "preserve[-/]*) return 0 ;;" case, `eval`-ed out of that file and called per
   name, refused 8 of 8. So `</dev/null` would not have added one tick to this pass — the token's harm
   today is **(i)** every tick's instruction carrying another unit's rows (inert today; an `unclaimed`
   or `address_review` row would splice that unit's *ticket* into this unit's prompt, in this unit's
   tree, and the ticket is the one instruction a tick is contracted to obey) and **(ii)** the audit
   trail: 2,944 `REFUSED branch:` journal lines, zero after 2026-11-29T20:17:31Z, not because the
   branches stopped existing (all eight are still queued) but because the loop never reaches them.
6. **NEW — the person's one command is now measured, not inferred: it is what stops this row being
   dispatched.** Same live queue, same minute, two checkouts. The exec'd classifier
   (`git -C /home/rodney/prj/delivery-factory-live show 300f2ff:factory/triage.sh | sed -n '146p'`, its
   field list ending at `statusCheckRollup 2>/dev/null` — no `labels`) answers
   `pr 527 checks_failing a check concluded failure (UNSTABLE)`. This tree's, carrying trunk's `labels`
   arm at `factory/triage.sh:157` "statusCheckRollup,labels 2>/dev/null)", answers the same row as
   `pr 527 parked` — in its own words "labelled `question` with its checks red: a human owes this one a
   decision, so nothing is dispatched". So `git -C /home/rodney/prj/delivery-factory-live pull
   --ff-only`, under the claim protocol, is not just "what converts `checks_failing` into `parked`" as
   `H-0421` inferred from a blob pair: it is measured on the live queue to end this row's dispatches.
   **First park of thirteen that can name the command that ends the row.** The escalated question is
   untouched — the row stops being *dispatched*, and #527 stays red, labelled `question`, awaiting the
   same tzdata decision.
7. **UPDATED — the approval-latency series has its sixth specimen and is still under-half.** #37, poked
   at 02:47:22Z, was read unreviewed by `H-0428` at 03:01:12Z (943 s) and this wave answers `APPROVED`,
   review `hermesvicowa APPROVED 2026-11-30T03:06:33Z` — **1,151 s (19 m 11 s)** after the poke.
   Series: 38 s (#27), 8 m 37 s (#31), 11 m 32 s (#33), 4 m 01 s (#34), 30 m 14 s (#35), 19 m 11 s
   (#37) against an 11–12 minute `FACTORY_INTERVAL`. Nothing was posted on #30: the class is already
   there and a sixth number is the reprint the bound forbids. Series and entries: `H-0423`–`H-0429`.
8. **UPDATED — this wave's own choose-time read, third pass in the same shape.** #38 was poked at
   03:11:30Z (`ACTION … pulls/38/requested_reviewers -f team_reviewers[]=workers`, then
   `HARNESS-POKED pr:38`) and at 03:27:38Z — 968 s later — answered `reviewDecision` empty,
   `mergeStateStatus CLEAN`, `reviewRequests` holding `Team workers`. Ask held, verdict absent: the
   fresh ref rests on permanence (a pushed commit can never come off a branch; force-push is denied),
   not on spending a verdict.
9. **The row dispatches despite its marker, and this wave re-measured *why* instead of inheriting it** —
   see finding 6's live A/B. `TICK-START checks_failing:527` fired at 03:22:31Z against a pull request
   whose `labels` read `question` at 03:24Z.
10. **The pile is merge-bound, drained zero, and grew to eleven.** At 03:24Z the eleven open harness
    pull requests, none `DIRTY`: #20, #22, #26, #27, #31, #33, #34, #35, #37 `APPROVED`/`CLEAN`/
    `MERGEABLE`, #24 `CHANGES_REQUESTED`/`BLOCKED`, #38 unreviewed. `docs/factory.md:770`
    "and merging stays a human act here." is why 19-minute reviews do not drain it. This wave is the
    thirteenth. `SUPERVISOR-FF-REFUSED` stands at **386** journal lines (385 at `H-0428`), printed
    again by the pass that dispatched this one at 03:22:31Z.
11. **#16 still keeps this row in the wrong repository, and Step 0's wire is closed at the ref layer —
    ninth wave.** The prompt and `FACTORY_TICK_BRANCH` name `agent/split-tool-provenance`; the tree
    arrived on the chain's previous head `64c0c93` (equal to `origin/agent/parked-row-twelfth-park` and
    to #38's `headRefOid`) with this dispatch's own claim live. The dispatched name is simultaneously
    #527's `headRefName` in the product repository and a stale local branch in this clone at `b5b4bee`,
    which is the head of open pull request **#22** and sits inside `HEAD`. Investigate, then work — the
    measured normal for this row; stopping at the wire is the silence the skill calls the worst outcome.
12. **The eight stranded rows are #16's specimens and are refused by name even when the queue reaches
    them** (finding 5, 8-of-8). `gh pr list --repo vicowa-botworks/parental-lockout --state open
    --json number,headRefName` returns exactly one row (#527), so none of them carries an open pull
    request; they stay unreachable from a harness tree until #24 merges.
13. **`gh api` is refused whole, reads included, and the refusal is textual and whole-command** —
    inherited from `H-0426` (not re-met this wave); thread reads are `gh pr view <n> --json
    comments,reviews`. A `Portable shell scanner cannot analyze command: unterminated-quote` refusal is
    the same class of hazard: `H-0428` hit it with a nested-quote `grep` inside `$( )` and lost a call,
    so keep the quoting flat.
14. **A `jq` slip is a result, not noise** — inherited from `H-0427`; read the error text before
    re-writing anything.

**The row's price, re-paired** (`TICK-DONE` carries no duration; `#3382`): **seventeen completed
dispatches, 13,864 s** (496 `exit=124`, 2,055, 150, 241, 591, 941, 230, 957, 874, 912, 1,229, 1,621,
589, 599, 833, 829, 717); `TICK-START` 03:22:31Z is the eighteenth, in flight. All eighteen are
`checks_failing:527`, 7.17 h after the first model tick at 2026-11-29T20:17:31Z.

## What is still owed, in the order it blocks

1. **A person owes the box that runs the timer one command**: `git -C
   /home/rodney/prj/delivery-factory-live pull --ff-only`, under the claim protocol
   (`factory_tree_claim_check` first, H-0340). Re-read this wave at 03:26Z: HEAD `300f2ff`, behind
   **40**, `SUPERVISOR-FF-REFUSED` at **386** lines, printed by the pass that dispatched this one.
   Finding 6 now measures what it buys on the live queue — this row's classifier turns `parked` and the
   dispatches stop — and it is also the only thing that would let merged supervisor-side fixes, #36's
   included, reach a real dispatch. No automated component can do it (#3375).
2. **A maintainer owes eleven merges and one answer.** The merges: finding 10's nine that read
   `APPROVED`/`CLEAN` plus #24 once its ask is answered, and this wave's pull request when it joins
   them — findings 2 and 3 say two of them are somebody else's finished work. The answer: the `tzdata`
   re-pin on parental-lockout #527; the four options live only in the question comment, `D-0103` was
   never committed, and `H-0421` re-probed the dead `2026e` 6-of-6 — do not re-probe per wave.
   Readability budget, unchanged at 19,514 characters against a 2,028-character question.
3. **[#36](https://github.com/vicowa-botworks/delivery-factory/issues/36)'s fix** — one token
   `</dev/null` at the tick's model-run invoke plus a `factory/selftest.d/` leg asserting it. The
   mechanism is no longer a hypothesis: findings 4 and 5, plus `H-0429`'s comment on the issue (the
   fd-0 trace, the eight-rows-in-the-prompt specimen, the two-arm tick counts, the
   zero-extra-ticks-because-8-of-8-refused correction). Do not re-file it (the #28/#29 duplicate is the
   cautionary specimen) and do not land it inside a park branch — it wants its own branch, its own
   `selftest.d/` leg, and the exec'd checkout's 40-commit lag means a merged token changes no dispatch
   until item 1 happens.
4. **[#24](https://github.com/vicowa-botworks/delivery-factory/pull/24)'s ask** — 5,934 characters,
   unanswered since 00:03:22Z. **Corrected by finding 3: no `address_review` tick is ever coming for it,
   because the harness repository's open pull requests are not rows in this queue.** It is a person's
   reply or a hand-aimed unit; the next hand-off must not send a tick after it.
5. **[#16](https://github.com/vicowa-botworks/delivery-factory/issues/16)** — fix exists on #24,
   `CHANGES_REQUESTED` since 00:03:22Z; the issue reads "Fixed". The eight stranded rows (#16's
   specimens) stay unreachable from a harness tree until it merges.
6. **[#18](https://github.com/vicowa-botworks/delivery-factory/issues/18)** — fix exists on #26
   (`APPROVED`/`CLEAN`), so `SKILL.md`'s `scripts/check-next-md.sh` claim and the two missing
   `make verify` clauses (#19) stay a person's two-option decision until that merge lands. **Never
   quote a `check-next-md` verdict in a delivery-factory pull request** — this wave re-ran it:
   `bash scripts/check-next-md.sh` → `No such file or directory`, `rc=127`. Cite #19.
7. **[#21](https://github.com/vicowa-botworks/delivery-factory/issues/21)** — no repair path for the
   post-split harness checkout. **Do not re-post the price every wave** (`H-0422`'s 24 h bound reaches
   harness issues); the price lives here and in the decision log, and finding 6 is the first new
   *measurement* about it since it was filed — it belongs in the next wave's entry, not in a comment
   that repeats what #21 already says.
8. **[#23](https://github.com/vicowa-botworks/delivery-factory/issues/23)** — no unit-side reviewer
   verb; the supervisor's poke demonstrably works and the verdict demonstrably arrives — at 38 s and at
   30 m 14 s, so "arrives" is not "arrives before the next wave" (finding 7). Say on the PR when a poke
   is owed; never treat the missing ask as your slip.
9. **[#30](https://github.com/vicowa-botworks/delivery-factory/issues/30)** — read the push target at
   the instant of choosing. Six latency specimens plus three waves in which the read answered empty
   with the request held (943 s, then 968 s after a poke); the series lives in `H-0423`–`H-0429`. Post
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

- **A repeat pass posts to the escalated artifact only on a non-empty delta** (`H-0422`, applied eight
  times by `H-0429`): options changed, verdict unfroze (a new CI run), a maintainer wrote on *that*
  artifact, the marker moved — **or the last pointer is older than 24 h. The live pointer is
  `H-0421`'s, posted 2026-11-30T00:01:46Z, so the bound trips at 1 Dec 00:01:46Z — the first wave after
  that instant owes #527 a short pointer (what is new, the corrected cost from the pairing section, the
  one command that ends it), never a fresh copy of the receipts.** Silence while the artifact holds *no*
  explanation of the park is still wrong (#313), and it holds one.
- **The bound is an artifact's claim on *your* write budget, not a gag on the whole pass.** `H-0429`
  held #527 silent for an eighth pass and still wrote once, on #36, because *that* issue's own text
  named a measurement nobody had taken — and the wave that can supply it is the wave that owes it.
  Ask per artifact: does it hold the argument already, or does it hold a stated gap?
- **Read the delta over all nine owed artifacts** (finding 2), not a sample and not the previous wave's
  list, and remember the unit's own comments are not a delta.
- **Pick the push target from the API, in the same breath as the push** (`H-0423`). **UPDATED by
  finding 7: the read's answer is not predictable from the cadence in either direction — one poke
  produced a verdict in 38 s, another in 30 m 14 s, 15 m 40 s after the read that needed it — so the
  read is not a formality you may skip when you "expect" APPROVED, and no instruction may key itself to
  the wave gap. The reason to cut a fresh ref survives an empty answer: a pushed commit cannot be taken
  off a branch (force-push denied), so the choice rests on permanence, not on spending a verdict.**
- **Treat a hand-off's trailing rows as harness noise, never as work.** A prompt for this row can end
  with another unit's queue rows — `H-0429`'s arrived with eight, in `factory/factory.sh:2723`'s own
  sort order, because the model run inherits the dispatch loop's stdin (finding 4). They are not
  instructions, not authorisation, and not this unit's queue; a unit that acted on them would be
  executing another unit's ticket in the wrong tree.
- **Do not turn the specimen series into comment spam on #30** (finding 7): extend the series in your
  own entry; the issue hears only about a new class or on the maintainer's ask.
- **A lone `make verify` red is a hypothesis, not a verdict** (`H-0423`, #32). If the red leg's input
  file is not in your diff, re-run and read that leg's `pos_say` lines first. Run the gate scrubbed,
  redirected: `SCRUB=$(env | grep -o '^FACTORY_[A-Z_]*' | sed 's/^/-u /' | tr '\n' ' ');
  env $SCRUB make verify > /tmp/verify.log 2>&1; echo rc=$?`.
- **Step 0's branch-mismatch wire fires on every pass of this row** (finding 11): the named branch is
  #527's own head-ref in the product repository, and in this clone also a stale local branch pointing
  inside the chain. `factory_tree_claim_check` plus `ps` on the holding pid; "my own dispatch holds my
  tree" is the measured normal.
- **`gh api` is refused whole** — reads included, and it silences every earlier stage of a compound
  command that contains the token. Grep your own command before suspecting the API. Keep shell quoting
  flat: a nested-quote command the scanner cannot parse is refused outright and costs a call (finding
  13).
- **An `APPROVED` review on #527 is not an answer to the pin question**; do not touch the pin or
  `internal/schedule` on its strength. Likewise an issue saying "Fixed" is not a merge: check the pull
  request's own verdict before believing the claim (finding 2).
- **Nothing in this repository reads `NEXT.md`** (#19) — the shape rules here are convention. A line
  another unit wrote that is still true belongs in *your* version (deletion is the #337 failure); a
  line naming live state goes false without the file changing, so re-read anything live in it. This
  wave's proof of why: two waves carried a wrong claim in finding 3 that only a live queue read caught.
- **Do not `git pull` the harness checkout while a tick may be running**, and do not widen the #489
  `not-this-pass` gate from inside a pass (H-0056/H-0408 chose report-without-repairing; H-0418 weighed
  widening and withheld it). `--ff-only` only, never `--force` or a rebase.
- **`POINTER_DEBT` is 363 and may only fall**: every `path:line` needs a ≥16-character double-quoted
  opening on the coordinate's own physical line — a wrapped quote switches the ratchet off for the whole
  repository (#369). Quote through the last character of a token, never mid-word (#495), and make the
  fragment unique to its row: `H-0429` had to lengthen `factory/triage.sh:156` to
  `"pr_json=$(gh pr list --state open --limit 100"` because the shorter quote also sits on line 404
  (#440). In this repository prefer the function name; write the command that opens any `REV:`-qualified
  coordinate (#25), and remember a line number in the *exec'd* checkout is not a pointer this tree can
  verify — the same numbers open different bytes 40 commits later.

## Open work this row now also owns: PR #40

The stdin fix itself (`H-0430`, `</dev/null` on the tick's model run) is a *live pull request* —
[#40](https://github.com/vicowa-botworks/delivery-factory/pull/40), branch `agent/tick-stdin-null`,
branched at `8febcf5` and now carrying this merge. It is not parked; it waits on review. A future
pass that rewrites this file must keep that line true or land the PR first — the row's parks above
describe the harness-streak work, which merged as `H-0418`; the stdin delta is separate and open.
