# Decision log

Every judgement call an unattended session made in this repository, with the options it was given
and the commit to roll back to. Written by the `factory` agent (`.opencode/skills/factory/SKILL.md`)
and checked by `scripts/check-decisions.py`, which runs in `make verify` and refuses an entry that
is missing a field, lists one option, or names a checkpoint that `git revert` cannot be pointed at.

The format exists because of how an autonomous loop fails. Not by choosing badly -- by choosing and
not saying so, so that six weeks later the only trace of a real decision is code that nobody can
explain and an issue that says nothing. An entry is therefore only useful if it records what lost.

Rolling one back:

```bash
git log --grep 'Decision: H-0007' --format='%H %s'   # the effect commit
git revert <that sha>                                 # a forward fix; no history rewrite
```

`Checkpoint:` is the commit taken *before* the decision, never after. That order is load-bearing: a
checkpoint taken afterwards records the state the decision produced, which is the thing you already
have. See the recorded hazard in the project rules -- restoring a backup taken before a later edit
silently un-does that edit, and the suite stays green because the tests were written against the
fixed file.

## Bootstrap entries

H-0001 through H-0005 were recorded in one commit rather than one each. They are one design, agreed
in one conversation before any of it existed, and splitting them across five commits would have put
a checkpoint in front of a decision that had already been taken -- which is the mistake the field
exists to prevent. From the first real tick onward, one decision is one commit.

### Why these ids are `H-` and the repository's are `D-`

Measured 6 Nov while merging `origin/main` into this branch: `main`'s `DECISIONS.md` carried
`D-0011`..`D-0015` as *product* decisions (a control's typeface, `:has()` reaching a tick box's words)
while this file carried `D-0011`..`D-0015` as *harness* decisions (the tick's `$PWD`, the worktree cut,
the deny keying). Neither was wrong: a tick numbers from the highest id it can see, and a worktree cut
before `DECISIONS.md` existed sees none of it -- so two unattended loops each opened the log at 11. The
harness log now lives here, at `factory/DECISIONS.md`, with its own prefix, and the product log keeps
`D-` where it was.

**Older text still cites these as `D-0001`..`D-0020`** -- pull-request bodies, commit messages, and the
occasional line in `docs/factory.md` that predates the split. `D-0013` in anything written before 6 Nov
means `H-0013` here. Nothing was renumbered out of existence; the numbers moved prefix, not order.

## H-0326 · The same two append tails came back thirty-four minutes after the sync that adjudicated them, and this time the drift split two ways: trunk's digits are false for the hand-off and TRUE for two files this branch never edited — inherit the newer side, or adjudicate every pointer against the tree the merge actually built?

- Question: `gh pr view 479` answered `OPEN`, `reviewDecision APPROVED`, `CONFLICTING`, `DIRTY`,
  head `29d214929dc7f7898f7e8de894f10290cfc4f33c` matching this checkout, base `main`, both type reads
  naming the pull before any write; `git fetch --prune origin` had `main` at `ae61064` — the #480
  merge, `H-0322` and `H-0323` — which is six commits and thirty-four minutes past the `7b47fad` that
  the `H-0324` sync was measured against, so the branch this unit is delivering was conflicted again
  by the trunk its own repair was written for. `git merge-tree --write-tree` counted the damage before
  anything was touched: exactly two files, `NEXT.md` as one head-to-head tail and
  `factory/DECISIONS.md` as twelve hunks. Eleven of the twelve are one carried sentence holding two
  digits, and those eleven are NOT one problem. Nine of them aim at `NEXT.md`, where both parents are
  false because the merged hand-off is a third file neither parent has; three pointers (two rows in
  `H-0313`'s `Effect:`, one in `H-0282`'s `Follow-up:`) aim at `factory/factory.sh` and
  `docs/factory.md`, where trunk's digits are the true ones for a reason that is a property of the
  merge and not a preference — this branch never edited either file, so the merged bytes ARE trunk's.
  The twelfth hunk is the tail junction: this branch's `H-0324` against trunk's `H-0322` and `H-0323`.
- Options: (a) `--ours` or `--theirs`, one side of each file whole | (b) union the tail, then inherit
  trunk's digits everywhere as "the newer side" | (c) union the tail by ascending id and adjudicate
  every pointer on the merged tree — the shipped gate's named landing line for the hand-off pointers,
  and for the two trunk-owned files the digit taken only after opening the cited line to check trunk's
  is the one the text answers | (d) rewrite the branch onto trunk instead of merging | (e) escalate
  the stack order and the digit rule as a maintainer's call
- Chose: (c) union the tail by ascending id and adjudicate every pointer on the merged tree — the
  shipped gate's named landing line for the hand-off pointers, and for the two trunk-owned files the
  digit taken only after opening the cited line to check trunk's is the one the text answers
- Why: (a) deletes shipped content — in the log a whole entry or a whole round's head, in the hand-off
  one round's head — and this file's standing proof requirement is zero deleted rows from either
  parent. (d) is not a move a tick has: squash and rebase merge are off on this repository and
  force-push is denied here, so the sync resolves forward and is proved, never rewritten. (e) is
  refused by the class: `H-0320`, `H-0321`, `H-0324` and this entry resolved the same shape on this
  branch and its siblings inside one day each, and a fourth-class decision needs a question the merged
  tree cannot answer — this one answers by opening lines. (b) is the real temptation this round,
  because trunk genuinely owns the two code-doc pointers; it was refused on measurement, not by rule.
  Taking trunk's digits for the hand-off pointers ships 24 rows naming lines 2812 and 2916 of
  `NEXT.md`, and the shipped gate refuses all 24 by name on the merged bytes: the sentence both
  parents called 2812 sits at `088826b3:NEXT.md:720` "quoted from it must name its clock. And the row about"
  and the one they called 2916 sits at `088826b3:NEXT.md:723` "RED on its own shell. Do not close #425 on" —
  this head spent 63 lines above them and bought 212, so neither parent's arithmetic reaches. Taking
  this branch's digits would be the same mistake pointed the other way (its pair was 2906/3010, also
  118 lines off). The three trunk-owned pointers were NOT taken on the "newer side" theory either —
  each was opened: `factory/factory.sh:2531` "A queue that reports a thing once and" and
  `factory/factory.sh:2357` "The census of every tree this repository can see" are trunk's lines on
  the merged bytes, and `docs/factory.md:2617` "asserts where the lines are" is trunk's row. So the
  rule that ships is neither side: the merged tree is the ground and the gate is the surveyor.
  Tie-breaks: 1 silent, no `go.mod` line; 2 (`*bool`) does not bind harness prose; 3 is inverted here
  — the merged tree answers every pointer by opening, so nothing is a guess a human must weigh; 4
  (fewest files) is this choice, the two files that collided are the two touched; 5 reversible by one
  `git revert -m 1`; 6 (convention) is the union-and-re-aim the last five syncs on this branch and its
  siblings cut. What lost: the digits of NEITHER parent ship whole into the hand-off pointers;
  this branch's wording of the shared `issue-372` round-2 Record heading (it lacked trunk's leading
  "the ") is folded to trunk's copy, one line of ours spent; and two in-file prose rows naming the
  hazard digits came over from trunk rather than from ours, which is permitted because Record-body
  digits are stamped and read by no gate (#375) while the log's anchored ones are live and re-measured
  on every run.
- Checkpoint: 4a59e75
- Effect: written before the final gate run on these bytes, so it claims no verdict of its own — the
  `check-decisions`, `check-next-md` and `make verify` lines live in this pull's body, where the runs
  can be seen (#1180: an `Effect:` written before the gate runs is a prophecy). What is measured here
  is the shape. One merge commit of `origin/main` (`ae61064`, six commits over `7b47fad..ae61064`)
  into `issue-399`, carrying this entry. `factory/DECISIONS.md` ships 317 `## H-` headings, unique and
  ascending, from 314 at the merge base: the junction seats trunk's `H-0322` and `H-0323` first and
  this branch's `H-0324` last, blank line restored above the heading trunk's own append had omitted.
  `H-0325` is a hole this unit did not author and does not fill — the allocator answered `H-0326` on a
  `REFRESH 65s union` read before the checkpoint and repeated it on a `REFRESH 202s` re-read with no
  `PENDING` claimant, because `H-0325` lands on `refs/remotes/origin/issue-416`, off trunk. Zero-loss
  census by digit-folded line multiset, every total read with `wc -l` on `git show` so a reader
  reproduces it: ours 16531 lines, 81 absent from the merged log; trunk 16621,
  14 absent; every one of the 95 is the same sentence at a different digit and **0 rows are
  structurally absent from either parent**. 24 anchored pointers over 12 rows re-aimed (the nine
  conflict rows in `H-0252`, `H-0280`–`H-0284`, `H-0286` and `H-0313` twice, plus the three the
  auto-merge carried silently in `H-0320`, `H-0321` and trunk's own `H-0323`), each landing taken from
  the gate's own refusal and never from an offset — the two auto-merged rows are again the class no
  human pass would have caught, since they merged clean while being false. `NEXT.md` is 3728 lines:
  this round's head, `H-0324`'s head and trunk's `issue-415` head demoted to `## Record —` in place,
  the shared `issue-372` round-2 heading kept once in trunk's wording; the same census there finds 4
  of our 3610 lines absent (the demoted head, our wording of the folded shared heading, and the two
  stamped hazard-digit prose rows trunk carries) and 1 of trunk's 3516 (its demoted head), so the
  union spends two heads and one duplicate heading and no body. `python3 scripts/check-decisions.py
  --citations NEXT.md` reports 0 drifted rows on the shipped bytes. No merge, no label, no reviewer
  ask, no issue write; the queue belongs to the supervisor.
- Follow-up: four, named, none opened silently. One: the two hazard rows are owed their two-word fix
  for the fourth head running and this sync moved them again; the rows were left exactly as authored
  because the pointers that quote them are the claim, and a repair here would retire an openable
  sentence this merge did not pay for. Two: the `APPROVED` read at `29d21492` is spent by the push
  this commit carries — the #269/`H-0010` class for the second time on this branch — so the post-push
  review read belongs in the body and the re-ask is the supervisor's poke, not a word from here.
  Three: `H-0325` sits on one sibling ref and nowhere on trunk; if that branch never lands, this row is
  the only explanation of the hole, which is why it is written here rather than left to the journal.
  Four: this entry cites no `path:line` into this log itself, on purpose — a self-coordinate here is
  false the moment the next sync appends below it, and the gate would only learn that after the merge.


## H-0327 · A conflict fetch that fails defers with a pointer to a line that says nothing — is the cause written into the deferral's own sentence, into the FAILED line it points at, as a classification of the exit code, or by fixing the transport?

- Question: `CONFLICT-DEFERRED pr:405 … the reason is the line above` pointed at
  `FAILED (128) git -C <tree> fetch origin main`, and git answers 128 for a revoked key, a deleted
  repository, a full disk and a TCP timeout alike — remedies unrelated to each other, and the queue
  cannot tell which it waited on. Measured 16 Nov: five of eight conflict units deferred on one
  SSH-22 burst, 135 s a pop — 11m15s of a 5400 s budget — while `gh` merged over HTTPS seconds
  later on the same content (#417). The cause existed in the tick log, not the journal; and git's
  LAST line in that burst was `Please make sure you have the correct access rights`, the sentence
  that sends an operator hunting a rotated deploy key while the first line — `ssh: connect to host
  github.com port 22: Connection timed out` — named the real thing. Where does the cause go, and
  what bounds the wait?
- Options: (a) fix the line the pointer names — teach `run_action` to carry the failed command's
  first stderr line into every `FAILED` row, so every action's failure self-explains |
  (b) quote git's first stderr line verbatim into the deferral's own sentence under the harness's
  `git said:` marker, and run the fetch behind `FACTORY_FETCH_TIMEOUT` like the refresh arm's
  activation fetch |
  (c) classify the failure into cause tokens (transport / credentials / missing) and journal the
  classification instead of git's words |
  (d) change the transport — port 443 of `ssh.github.com` in the machine's `~/.ssh/config`
- Chose: (b) quote git's first stderr line verbatim into the deferral's own sentence under the
  harness's `git said:` marker, and run the fetch behind `FACTORY_FETCH_TIMEOUT` like the refresh
  arm's activation fetch
- Why: (a) rewrites every `FAILED` row in the journal for one arm's need, and it cannot be written
  honestly where it sits: `run_action` journals the command's true rc but answers a normalized
  `return 1` — measured while building this fix, when my first clause quoted `(1)` for a real 128
  because it read the return value instead of the journalled rc; the selftest control caught it.
  (c) contradicts the harness's own doctrine — `factory_git_said` and the `git said:` marker exist
  precisely to carry git's wording without paraphrasing it (`factory_git_incomplete`'s comment:
  "what this does NOT do is look at what git said"), and a classification is a paraphrase that
  goes stale silently on the first re-wrapped git message. (d) is a machine-level edit the issue
  itself says is not a unit's write from a tick. Within (b), the FIRST line is the cause and the
  LAST is the decoy — the fixture scripts both lines and the leg asserts the decoy's absence — and
  a 128 with no parseable cause still carries git's sentence, which beats a pointer. The bound:
  the ticket asked for `ssh -o ConnectTimeout=15`, and `FACTORY_FETCH_TIMEOUT` is the constant
  H-0075 already ruled every network read in a lock-holding pass rides behind — the refresh arm
  three screens above states its can-it-hurt (a killed fetch is 124, leaves no `.lock`, costs
  seconds), and it bounds the whole call rather than only the TCP handshake; this fetch was the
  one network read on the conflict path that had been missed. A parked connection writes nothing
  before it dies — measured at /tmp/opencode/pk417: `timeout … 10 git fetch` over a stub that
  parks 5 s answers rc 124 at 10.0 s with EMPTY stderr, and the ssh record shows TWO invocations,
  git retries a failed ssh once, so one burst costs 2x the park — so 124/137 with an empty stream
  is itself a cause sentence: `killed at the …s fetch bound with nothing written`. Removing
  `run_action` from this call is part of the choice, not collateral: it answers 1 for every failed
  command, and this arm must tell the parked connection (124) from git's own 128 to pick which
  sentence to write; the `ACTION`/`FAILED` pair is journalled here in the shape the refresh arm
  already gives its fetch.
- What it lost: (a) would make every failed action self-explaining in one line and needed no
  bespoke fetch in this arm; (c) would be machine-parsable at queue scale — if causes must ever be
  counted per activation, that is the open path; (d) actually stops the bursts, and it is still
  owed. (b)'s own costs, priced: the journal line now carries server-controlled text, the same
  bargain `factory_git_incomplete` and `factory_tree_dirt` already made (first line, capped,
  verbatim); this call site left `run_action`, so the dry-run print and the stream `rm` are
  duplicated here in the refresh arm's shape; and building the legs found a lie in the harness —
  a `proc_extra_env` entry lands BEFORE `proc_run`'s shipped env, so any name the shipped list
  re-spells silently keeps the shipped value, which is how the first pass of the bound legs ran
  under the 10 s default while the legs asserted the 1 s bound. A leg that needs to move a
  shipped name uses the `proc_*` knob pattern (now `proc_fetch_timeout`), not the array.
- Confidence: high on the journaling half — the shipped legs pass, and both are paired with
  blinded controls that keep the deferral and lose the sentence, so the clause cannot be
  accidentally satisfied by adjacent machinery; the bound leg is paired with a control that
  removes only the `timeout` prefix, keeps `FAKE_SSH_HOLD=4` as its floor, and must still see
  the late ssh line quoted where the shipped arm must never see it. Re-measure:
  `env -u OPENCODE_CONFIG_CONTENT bash factory/selftest.sh` (this round's suite green, counts in
  the `Effect:` below). Medium on coverage: this fixes the fetch arm's sentence, not the other
  `return 2` arms' wording, and #417's transport half stays open.
- Revisit: when the SSH burst recurs, the journal now says which silence it was — a `git said:`
  clause means git answered and quotes it; `killed at the …s fetch bound` means the connection
  parked — and #417's third proposal (port 443 of `ssh.github.com`) is the fix for whoever owns
  `~/.ssh/config`, not for a tick. If causes ever need counting per activation, (c) is the path,
  and it should grow from the clause this entry wrote, not replace it.
- Checkpoint: a92a8bc
- Effect: measured against the working tree with `git diff --numstat a92a8bc` before this entry
  was committed: `factory/common.sh` +10/-0 (the stream helper at `factory/common.sh:5909` "factory_fetch_stream()" beside its two siblings in the swept-directory rule),
  `factory/factory.sh` +48/-4 (the bounded fetch at `783666b7:factory/factory.sh:1065` "--signal=TERM --kill-after=5", the cause sentence at `factory/factory.sh:1358` "the fetch of origin/$base failed${fetch_why:+; $fetch_why}",
  the bound sentence at `factory/factory.sh:1356` "killed at the ${FACTORY_FETCH_TIMEOUT}s fetch bound",
  the sweep term, and the dispatcher's return-2 comment), `factory/selftest.sh`
  +310/-5 (the transport family at the file's tail, the fetch-sweep term leg and its control,
  the `proc_extra_env`/`proc_fetch_timeout` harness knobs, the knob line at
  `factory/selftest.sh:4008` "${proc_fetch_timeout:-}"), and
  re-aimed the 219 `path:line` pointers this round's inserts slid out of place in
  `factory/DECISIONS.md`, re-measured with `python3 scripts/check-decisions.py --citations` to
  the debt this entry's own citations leave behind.

## H-0328 · The third sync of the same append tails met a trunk hand-off that had changed shape — compressed to a 49-line overwrite carrying its own copy of the hazard rows, stacked over this branch's 3728-line append stack carrying an older copy: union the digits from either parent, or re-aim every live pointer at the third file the merge builds and demote both parents' heads in place?

- Question: `gh pr view 479` read back `OPEN`, `reviewDecision APPROVED` at head `a11a6a3`,
  `CONFLICTING`, `DIRTY`, `headRefOid` matching this checkout, and both type reads named the pull
  before any write; `git fetch --prune origin` had `main` at `0f343db` — the #481 merge, carrying
  `H-0325` — nine commits and twenty-three hours past the `ae61064` the round-2 sync adjudicated.
  `git merge origin/main` conflicted in exactly two files: `factory/DECISIONS.md` as thirteen hunks,
  twelve of them one carried sentence holding each parent's digits into its own copy of `NEXT.md`
  and the thirteenth the tail junction seating trunk's `H-0325` between this branch's `H-0324` and
  `H-0326`; and `NEXT.md`, which conflicted in a shape this branch had never met — trunk's round
  shipped the file as a 49-line overwrite, so the merge faced a 49-line trunk head against a 3728-line
  branch stack, and the two hazard rows the log's citations aim at existed on BOTH sides: trunk's
  `Carried forward` copy at 46/49, this branch's older carried copy at 3024/3128.
- Options: (a) `--ours` or `--theirs`, one side of each file whole | (b) union the tails and inherit
  each side's digits as written | (c) union every hunk, re-head the hand-off by the standing
  convention — this round on top, both parents' heads demoted to `## Record —` in place — and
  re-aim every un-pinned hazard citation onto the merged file's own rows inside trunk's demoted
  `issue-416` Record, destination opened before the digit is written | (d) stop and escalate the
  shape change itself
- Chose: (c) union every hunk, re-head the hand-off by the standing convention — this round on top,
  both parents' heads demoted to `## Record —` in place — and re-aim every un-pinned hazard citation
  onto the merged file's own rows inside trunk's demoted `issue-416` Record, destination opened
  before the digit is written
- Why: (a) deletes shipped content in both directions — trunk's whole new Record or this branch's
  whole stack. (b) is what the parents' own gate runs prove false: with each parent's
  `factory/DECISIONS.md` against the merged `NEXT.md`, `check-decisions.py` refused rc 1 on twelve
  hazard rows each side (20 Nov, `$FACTORY_SCRATCH/gate_head.txt`, `gate_trunk.txt`) — neither
  parent's digits survive the stack, because the merged hand-off is a third file neither parent has,
  and this round that is true of TRUNK's rows too for the first time: trunk re-aimed its fourteen
  onto its own 46/49, and its overwrite stacking under a new head moved them by +61. Inheriting
  would have shipped a red `make verify` — #161, #318, and the round-1/round-2 entries all measured
  the same trap. (d) is not a unit's call: nothing about the compression changes what the merge owes,
  and the owed repair (retire the rows themselves, #428/#440) is already on the owed list both
  parents carry. The junction is ascending id, never git's hunk alignment (#161). One sub-decision
  inside (c) was itself measured, not assumed: my first resolver folded the file's triple-blank runs
  at the seams, and HEAD legitimately carries two of them — the fold moved every self-coordinate
  above the fold site by −2 and the merged gate answered 20 drifted pointers, all uniformly −2,
  which is the signature of a blank-line edit and not of any content loss; the resolution was
  rebuilt from the conflicted index (`git checkout -m`) with the fold deleted and the two runs kept,
  and the same two runs stand in the shipped file. The re-aim rewrote exactly the un-pinned
  hand-off pointer citations of the shape path-COLON-digits followed by a hazard quote, and nothing
  else: revision-pinned rows are
  true of the revision they name and were left alone.
- Effect: one merge commit over two files, `Decision: H-0328` carried in the merge commit itself,
  checkpoint `a77ad82`; the allocator answered `H-0328` on a `REFRESH 23s union` read before the
  checkpoint, and `H-0327` is not a hole this unit authored — it lives on `refs/remotes/origin/issue-417`
  (read there on 20 Nov: `git show origin/issue-417:factory/DECISIONS.md` carries its heading at row
  16691), the same class `H-0306` recorded. Additivity, clamped
  multiset census over non-blank lines against BOTH parent blobs of BOTH files: `NEXT.md` loses ONE
  line per parent — its `# NEXT —` head row, the line the in-place demotion rewrites, and only that
  line; `factory/DECISIONS.md` loses SIXTEEN per parent, and the sixteen are exactly the citation
  rows the re-aim rewrote (full line report in the pull-request body). No third shape: every other
  parent row survives whole, which is the zero-deletion rule #331 proves per-side. Trunk's own
  `H-0325` `Effect:` row was among the re-aimed fourteen-plus-fourteen: its overwrite-local digits
  went false the moment its overwrite stacked under this head, so the shipped tree aims it at the
  two carried rows
  like every other live row — an entry edited afterwards is normally a gate offence, and the
  alternative, a log citing rows that no longer exist there, is the offence the census above exists
  to prevent; the entry's prose still narrates the digits IT read, which is what `H-0168`'s
  supersession pattern established. The 28 rewritten rows are 14 aimed at
  `088826b3:NEXT.md:720` "quoted from it must name its clock. And the row about", and 14 aimed at
  `088826b3:NEXT.md:723` "RED on its own shell. Do not close #425 on", each destination opened before its
  digit was written, and the shipped gate's own
  verdict is in the pull-request body, not here — a verdict written before the gate runs is a
  prophecy (#1180). `check-close-verb.py NEXT.md` stays rc 1 on the carried rows, baseline both
  sides; this entry and this head mint no new occurrence of either fragment, so the count this merge
  adds to the #440 ambiguity class is zero new fragments — it moves the two copies it was handed and
  nothing more.
- Checkpoint: a77ad82
- Follow-up: the hazard rows now stand TWICE in `NEXT.md` — trunk's carried pair inside the demoted
  `issue-416` Record, which the re-aim made the live anchor set, and the branch stack's older carried
  pair 3135/3239 below it, where the round-2 head's own demoted prose still narrates the old digits
  as history. A future union that stacks a fresh trunk overwrite onto a fresh branch append doubles
  them again; the two-word repair of the rows themselves (#428, #440, already owed in both parents'
  owed-lists) is what retires the class, and this file's head says a re-aim must aim at the newest
  Record copy, not at whichever row a search meets first. This entry cites no `path:line` into this
  log itself, on purpose: a self-coordinate here is false the moment the next sync appends below it.

## H-0329 · 2026-11-20 · a RuntimeMaxSec kill measures against the kill: does the reap read take systemd's `Main process exited` as the start point on a killed activation, and may a killed pass print hold=0 · issue #418

- Question: `factory_reap_read` (`factory/common.sh`) took `work` from the stream's last `Main process exited` line whenever one existed -- the arm H-0124 built for the NON-zero clean exit, where that line is the moment the process stopped. Does the same line carry that meaning when the activation was killed? The 16 Nov 04:43 activation, frozen 88 minutes on a hung `git fetch`, was RuntimeMaxSec-killed at 06:14:09: its `Main process exited, code=killed, status=15/TERM` stamp at 06:14:09.250275 sits 23 microseconds before the `Failed with result` row and 194 before the terminal `Failed to start` at 06:14:09.250469, so the subtraction measured the hold against the moment it ENDS -- the supervisor journaled `REAP-HELD hold=0s how=deadline ended=660s open=1` at 06:25:09, an 88-minute freeze of the whole queue read as a zero-second hold, the `HELD` word firing so nobody noticed the number was the H-0124 shape re-entering through the arm that HAS an exit line. Which start point does a killed activation owe, and what answers when that start point is not in the stream?
- Options: (a) subtract one second from the measured hold whenever the verdict is a kill -- a fudge
  that preserves the lie's shape: 194 microseconds rounds to zero at the field's resolution and no
  subtraction invents a start point the journal does not carry | (b) keep `Main process exited` as the
  kill's start point but floor the printed hold at 1 s -- refuses the same arithmetic H-0124 refused
  at the same resolution, a booked constant standing in for a measurement, and it still calls a
  91-minute freeze 1 s | (c) measure a killed activation from the pass's own last line,
  `factory_reap_lastword` -- the source H-0124 chose for the other arm, for the same reason -- and
  where no line from the pass beats the terminal stamp by a whole rounded second, return rc 2, arm 2
  of the contract: the journal holds the kill and nothing holds the moment work stopped
- Chose: (c) measure a killed activation from the pass's own last line, `factory_reap_lastword` --
  the source H-0124 chose for the other arm, for the same reason -- and where no line from the pass
  beats the terminal stamp by a whole rounded second, return rc 2, arm 2 of the contract: the journal
  holds the kill and nothing holds the moment work stopped
- Why: the kill arm is decided BEFORE the fallback, so the kill's own exit line is never consulted
  for `work` under `deadline`/`client`; after the hold is computed the arm gates on `hold > 0`,
  because the rounded second is the only resolution the field has and a zero that merely happens to
  carry a killed verdict is the one sentence H-0124 retired -- the gate reads the sentence, not the
  route that produced it. rc 2 rather than 1 s: the honest answer to "how long did it hold" when the
  last visible line sits inside the kill's own second is *this read does not know*, and the
  two-sentence contract already carries that answer (`REAP-UNKNOWN rc=2 a pass finished and nothing
  in the journal says when its work stopped` at `docs/factory.md:1041` "nothing in the journal says when its work stopped,").
  The ticket's own prohibition is the test -- `HELD 0s to the stop deadline` is a contradiction and
  must never be printed, and `unknown` always beats a wrong `0`. Options (a) and (b) both print a
  number this read did not measure. The margin's other side is pinned too: the live 16 Nov window
  DOES carry a pass line -- its last word at 04:45:58.377205, 5291 s before the kill -- and that
  reading is the only surviving account of the freeze, so an unconditional rc 2 for killed
  activations would erase it; the gate is the number's resolution, not a magic distance. `client`
  (a SIGKILL asked for by hand) takes the same arm because that exit line names the kill, not the
  stop; the `unexplained` and clean arms keep H-0124's shape verbatim. The live leg's premise -- "if
  this box's journal can produce a deadline it cannot produce a zero one" -- was falsified by this
  very journal at 06:25:09 on 17 Nov, when it produced exactly that zero; the invariant now lives in
  the read, and the leg keeps its live witness over both killed verdicts.
- Effect: measured before anything shipped, both code paths over the REAL 16 Nov 04:40-06:26 window (95 lines of `journalctl --user`), each probe a stub whose resolution was verified first (`command -v journalctl` answering the stub path — the supervisor's scratch dir carries a `:` in its name, which silently splits a PATH prepend and lets the real binary answer for the stub): trunk at `49f7fa1` answers rc 0 with hold 0 verdict deadline, the working tree answers rc 0 with hold 5291 verdict deadline — the 88-minute hold appears where the bug printed zero. The three new fixtures run through the trunk read beside the fixed one: the silent kill answers `0 deadline` rc 0 there (the bug's own witness) and rc 2 under the fix; on the armed kills the trunk read prints the forbidden zero too — the 400 µs margin reads `0 deadline` rc 0 and the 1.001 s margin reads `0 deadline` rc 0, and under the fix the first collapses to rc 2 (below the printed second) and the second reads `1 deadline`; the pre-existing armed fixtures (escalation, control, rounding) answer identically old and new, so no leg is a tautology of the fix. Committed figures, `git diff --numstat origin/main` at this commit: factory/common.sh +48 (rc-2 contract arm +6; kill arm, loop comment and resolution gate +42), factory/selftest.sh +103 (fixtures +37; both legs and the live-leg premise +57; live pairing and the quoted retired sentence +9), docs/factory.md +10 (START bullet +7, two-sentence bullet +3), factory/DECISIONS.md +161 (this entry +39; 122 re-aimed rows whose coordinates this commit's insertions slid, no fragment rewritten).
- Follow-up: the drifted anchor rows this commit re-aims -- log rows 15478, 15479, 15520 and 15521, whose quoted fragments left docs/factory.md when #481 rewrote the START bullets under H-0327 (the drift those rows carry predates this branch; #481 merged with them moved), plus every row this commit's inserted lines slide in factory/common.sh, factory/selftest.sh, docs/factory.md and this log -- are re-aimed to the lines their fragments actually sit on in the shipped tree, with no fragment rewritten.
- Checkpoint: 37f09b2

## H-0330 · The fourth sync met a second compressed overwrite of the hand-off, and this time git's own alignment retired an appended Record body with no conflict marker anywhere on it: take trunk's file, take ours, resolve only the marked hunks, or restore the stolen body and re-aim every pointer on the merged tree?

- Question: `gh pr view 479` read back `OPEN`, `APPROVED`, `CONFLICTING`, `DIRTY`, head
  `62653fc7a71573fb096dd6b3e52074c26c8a9247` matching this checkout, base `main`; both type reads
  named the pull before any write (`gh issue view 479 --json url` answers `…/pull/479`, `gh pr view
  479 --json headRefName` answers `issue-399`). After one `git fetch --prune origin` — `main` from
  `0f343db` to `49f7fa1`, the #483 merge carrying `H-0327` — `git merge` conflicted in exactly two
  files: `NEXT.md` head-to-head, `factory/DECISIONS.md` over fourteen hunks. Thirteen are the
  digit drift three rounds of re-aims have been carrying (this branch's `NEXT.md` coordinates
  against trunk's), one of them additionally holding two `factory/factory.sh` coordinates inside
  `H-0313`'s `Effect:` row. The damage no hunk named: trunk's adoption pass shipped `NEXT.md`
  again as a compressed overwrite (49 lines to 53) whose `Carried forward` tail is byte-identical
  to the one inside our demoted `issue-416` Record, so git aligned on that block and the
  auto-merged middle wrote trunk's new body over the Record's — thirty-six lines, `git show
  f4f9d6d:NEXT.md` 64-99, absent from the working file while every hunk on screen was a digit.
- Options: (a) `--ours` or `--theirs`, one side of each file whole | (b) resolve the marked hunks
  and trust the auto-merged middle, checked by the shipped gates as earlier rounds checked their
  auto-merges | (c) restore the `issue-416` Record byte-for-byte from this branch's parent, carry
  trunk's head and body as the demoted `issue-417` Record, union the tail junction by ascending id
  and re-aim every live pointer per citation on the merged tree | (d) rewrite the branch onto
  trunk instead of merging | (e) escalate.
- Chose: (c) restore the `issue-416` Record byte-for-byte from this branch's parent, carry trunk's
  head and body as the demoted `issue-417` Record, union the tail junction by ascending id and
  re-aim every live pointer per citation on the merged tree
- Why: (b) is what this merge measured the cost of: the stolen body sits inside the region git
  calls clean, so resolving marked hunks only ships a 36-line loss at rc 0 — and earlier rounds'
  "checked by the shipped gates" would not have caught this one either, because no gate reads
  whether `NEXT.md` still contains its own Records; what catches it is the both-parents multiset
  census (digits folded) of the merged file, and this entry is the record that an auto-merged
  region carried content loss here for the first time. (a) is content loss in either direction —
  trunk's shipped `H-0327` hand-off, or a 3788-line appended stack. (d) is not available:
  force-push is denied to a tick and a base-sync push is the only way a conflicting branch moves
  here. (e) is refused by tie-break 3 inverted: the merged tree answers every coordinate by
  open-and-compare and both parents' content stands restorable from its own blob, so nothing here
  is a guess a human must weigh. (c) is the cut the carried sync entries `H-0276` through `H-0328`
  recorded (tie-break 6), touches exactly the two files that collided (tie-break 4) and is
  reversible by one `git revert -m 1` (tie-break 5); tie-break 1 silent, no `go.mod` line;
  tie-break 2 (`*bool`) does not apply to harness prose. Re-aims land on the Carried-forward pair
  inside the newest Record copy — the `issue-417` Record, the section that names itself as the
  anchor for the next rewriter; the fragments answer on three rows of the hand-off and the gate
  accepts an anchor that sits on several rows (#440), so the convention, not a search, picks the
  copy. What lost: no parent's digits ship whole — the merged pair is true on this tree and false
  on both parents, the standing two-tree price `H-0168` and `H-0271` each paid; trunk's live head
  loses its live seat, recoverable at `git show 49f7fa1:NEXT.md`; the hazard pair stands three
  times in the hand-off and every future overwrite doubles it again — the two-word repair stays
  owed.
- Checkpoint: f4f9d6d
- Effect: one merge commit carrying this entry over fourteen resolved hunks: thirteen digit
  hunks taken to the merged coordinates — the carried hazard pair now reads
  `088826b3:NEXT.md:720` "quoted from it must name its clock" and `088826b3:NEXT.md:723` "RED on its own shell."
  at every live pointer, each destination opened before its digit was written — and the junction
  unioned by ascending id
  (`H-0326`, `H-0327`, `H-0328`; `H-0329` is journalled and landed on `refs/remotes/origin/issue-418`,
  a hole this merge neither authors nor retires). Two drifted rows this merge authored rather than
  inherited: the `H-0326` `Effect:` body carried round 2's two `factory/factory.sh` digits,
  re-aimed on these bytes to `factory/factory.sh:2531` "A queue that reports a thing once and" and
  `factory/factory.sh:2357` "The census of every tree this repository can see" — the merged file
  is trunk's for that path (`git diff origin/main -- factory/factory.sh` reads empty). `NEXT.md`
  ships 3971 lines: this round's head, the demoted `issue-417` Record carrying trunk's bytes whole,
  the demoted round-3 Record, the restored `issue-416` Record, the carried stack beneath. The
  zero-deletion census ran on BOTH parent blobs (digits folded, multiset): the hand-off loses one
  row to each parent and both rows are the level-1 head the Record demotion spends; the log
  loses no row to trunk and four rows to this branch's parent — two are rows trunk's own `H-0327`
  re-aim rewrote, arriving by clean auto-merge, two are rows this round re-aimed (`H-0313`'s seam
  row, `H-0326`'s carry row) — and with those four coordinates canonicalised the residual is zero
  both sides. The restore proof is that the merged `issue-416` Record body is byte-identical to
  `f4f9d6d:NEXT.md:64-99`, the thirty-six lines the alignment had retired. Gate numbers as this
  commit ships them: 400 entries across the two logs, 1301 `path:line` citations, 583 owing an
  anchor, 0 refused outright — the ratchet's number held, a re-aim onto the same anchor moves no
  debt; the `--citations NEXT.md` census the head-edit duty demands reads 32 pointers into the
  hand-off, all 32 anchored; `bash scripts/check-next-md.sh` ok at 3971 lines with one heading
  naming the unit; `python3 scripts/check-close-verb.py NEXT.md` ok; 322 `## H-` headings in this
  file. `make verify`'s verdict and the post-push review state are quoted in the pull-request
  body (#1180: an `Effect:` written before the gates run is prophecy). The allocator was asked
  after `git fetch --prune origin` and before the checkpoint (`H-0330`, journalled `REFRESH 61s
  union`, no `PENDING`, no `REFRESH-BLIND`), and re-read once both resolutions were staged:
  `REFRESH 0s union`, next free `H-0331`, and the `PENDING` line attributes `H-0330` to the log
  being written rather than to a sibling — `## H-0329` sits on a sibling's refs
  (`refs/heads/issue-418`, `refs/remotes/origin/issue-418`), `## H-0330` on none.
- Follow-up: one, named and not opened: the census that caught this swallow is hand-run — a
  merge-census leg (both parents' blobs, digits folded, multiset containment in the merged file,
  owed whenever the trunk side rewrote an append-tailed file) would make the next round's unmarked
  loss a leg rather than a discovery; #428's class houses the append-tail family, and the hazard
  pair's doubling is already carried in two owed lists.

## H-0331 · 2026-11-20 · the rc-2 reaping reason enumerates two absences the killed tails refute: split the code, carry a structured reason, or reword the enumeration to the fact every rc-2 state shares · issue #418

- Question: the #484 review measured that `factory_reap_line` renders rc 2 with one sentence —
  `no `Main process exited` from systemd and no line from the pass at or before that moment` —
  and H-0329's kill arm routed two NEW states through that sentence whose tails refute both of
  its halves: the silent kill carries systemd's `Main process exited, code=killed` (the line it
  denies), and the 400-microsecond margin carries that line AND a pass line at 06:14:09.250069
  inside the terminal 06:14:09.250469 — at or before, which is exactly why the margin gate
  refused it. Four states emit rc 2 (H-0124's no-`Main process exited` arm, the two kill states,
  an unparseable stamp) and the emitted reason is now false in two of them. Does the code, the
  reason, or the sentence move?
- Options: (a) split rc 2 into two exit codes, one per missing fact | (b) give rc 2 a
  structured reason the composer selects per state | (c) reword the enumeration to the one fact
  true of every rc-2 state — no pass line beats the terminal stamp by a whole rounded second, and
  a kill tail's exit line stamps the ending, not the stop
- Chose: (c) reword the enumeration to the one fact true of every rc-2 state — no pass line beats
  the terminal stamp by a whole rounded second, and a kill tail's exit line stamps the ending,
  not the stop
- Why: counted by contracts moved, (a) and (b) both rewrite the read's exit-code contract — the
  journal line's `REAP-UNKNOWN rc=` census, the two-sentence block in docs/factory.md, every
  process leg that pins rc, and every downstream reader of "outside its own contract of 0, 1 and
  2" — to hand callers a distinction none of them acts on: all four states send the reader to the
  same place, the unit's own stdout window, because in each one the hold is unread for the same
  practical purpose. (c) is one printf, its legs and the bullet that rests on the old wording; it
  reverses with `git revert` alone (tie-breaks 4 and 5). The old enumeration was never the fact —
  it was one state's accident wearing the reason's clothes, true only of the pre-#418 arm. The
  reworded sentence asserts no absence at all, so it stays true read over a tail that carries the
  lines it used to deny; the kill clause is conditional on a kill existing, so H-0124's state is
  not mis-described in the other direction either. That last risk is why `no-worker` renders
  through the same pin as the kills: the fix cannot trade one state's truth for another's.
- Effect: measured before the change, on head `8ff18fe` with the harness's own stubs (the scratch
  dir's `:` in its name shadowed by shell functions, not a PATH prepend, so no real `journalctl`
  could answer for a stub), the three rc-2 fixtures rendered byte-identical sentences each
  containing the false enumeration (grep -F count 1 per state); after, the old clause is absent
  from all three (grep -F count 0) and the reason at `factory/common.sh:1068` "stamp of the ending"
  renders verbatim on every state, each clause
  measured against its own tail: the silent kill has no pass line at all, the noise kill's single
  pass line misses the whole rounded second by 999.6 ms, `no-worker` has no pass line and no
  kill. The suite closes the width the review saw through: `rp_pin_unknown` at
  `factory/selftest.sh:22743` "rp_pin_unknown <fixture>" renders and pins the reason for all
  three emitting states, forbidding the retired enumeration by its exact text, and the noise
  fixture now renders a sentence at all: the leg pin at `factory/selftest.sh:22958` "the noise fixture never rendered a sentence" — the
  gap that let the false sentence ship was checking rc and never the words. The docs bullet ends
  at `docs/factory.md:1025` "the ending itself, not of the work stopping", now saying what the
  sentence says, replacing "which is exactly what the sentence says" over a claim two fixtures
  refuted. H-0329's Why is corrected in the same push
  per the review's non-blocking note: `client` is a hand-asked SIGKILL — its one arm in the read
  is the journal clause at `factory/common.sh:976` "with SIGKILL on client request." — not a
  SIGABRT/SIGSEGV self-fault; the same-arm reasoning is untouched. Committed figures,
  `git diff --numstat HEAD~1 HEAD` at this commit: factory/common.sh +1/-1 (the sentence),
  docs/factory.md +4/-3, factory/selftest.sh +57/-23 (the pin helper, and the three legs),
  factory/DECISIONS.md +171/-112 (this entry and the re-aimed rows together), NEXT.md +20/-1.
- Follow-up: none open. The 111 log rows this commit's inserted lines slide are re-aimed to the
  lines their quoted fragments actually sit on, no fragment rewritten; two of them
  (`783666b7:factory/selftest.sh:23586` "busy_guard_refuses_a_live_tree" and `docs/factory.md:1599` "what #351 called") carried ambiguity
  the first pass resolved to the wrong twin — a definition against its call-site, and #351's
  quoted phrase against a near-homonym bullet — and were re-aimed by reading both twins.
- Checkpoint: e909afb

## H-0332 · #483's census bounded the scan's reads and declared "every harness-owned git call", yet the conflict arm's mirror push — the one network WRITE a pass makes — still had no deadline and fails in exactly the shape #419 measured: share the fetch's constant, give the write its own bound and cause-naming arm, tune ssh instead of the wrapper, or move the push outside the pass?

- Question: #419's measured incident is a fetch parked for 98 minutes, but the same conflict arm
  ends with `git push origin HEAD:refs/heads/$branch` behind no wrapper at all — measured here
  before any edit: at trunk `49f7fa1`+ the arm read `run_action git -C "$tree" push origin
  "HEAD:refs/heads/$branch"`, and #483's own decision text claims the census covered every
  harness-owned git network call. A parked receive-pack costs the queue the same 135 s-a-pop the
  fetch cost, inside the same lock and the same budget, and the incident pass ran both the read
  and the write of that arm inside the one window that ate 5400 s. `run_action` also answers 1 for
  every failed command, so the arm could not tell a killed push (124) from git's own refusal (128)
  even if a bound existed. What is owed the write, and what may NOT change about it?
- Options: (a) reuse `FACTORY_FETCH_TIMEOUT` for the push — one constant, one knob |
  (b) give the write its own `FACTORY_PUSH_TIMEOUT` beside the fetch constant in
  `factory/common.sh`, wrap the push in `timeout --signal=TERM --kill-after=5` exactly like the
  fetch arm's, and leave `run_action` for a cause-naming arm that keeps the stderr in a swept
  stream (`factory_push_stream`) and writes the `git said:` / bound sentences the fetch arm writes
  |
  (c) tune ssh instead of the wrapper — `-c core.sshCommand='ssh -o ConnectTimeout=15
  -o ServerAliveInterval=15 -o ServerAliveCountMax=2'` (the ticket's own repair 1) |
  (d) move the push outside the serialized pass so no parked write holds the lock
- Chose: (b) give the write its own `FACTORY_PUSH_TIMEOUT` beside the fetch constant in
  `factory/common.sh`, wrap the push in `timeout --signal=TERM --kill-after=5` exactly like the
  fetch arm's, and leave `run_action` for a cause-naming arm that keeps the stderr in a swept
  stream (`factory_push_stream`) and writes the `git said:` / bound sentences the fetch arm writes
- Why: (a) merges two knobs whose worst cases can part — a slow-but-live link may deserve a
  different allowance for a write than for a read, and a rename that re-points a bound later must
  not silently move the other one; they share the DEFAULT (120) because a parked write costs the
  queue what a parked read costs, which is a measurement, not a merged name.
  (c) does not cover the whole park: `ConnectTimeout` bounds connection establishment only, and
  #417 measured parks whose first ssh attempt never wrote a line at all — `timeout` is the only
  wrapper that answers with an rc (`124`) no command of ours produced and names itself in the
  journal; and H-0327 already retired a transport-retuning option for the same reason — the fix
  must live where the harness can journal it.
  (d) is a correctness loss dressed as a latency win: the merge and its mirror push are one
  serialized act; pushing from outside the pass lets a second activation re-merge the same branch
  against a different `origin/main` while the first push is still parked, which is a split-brain
  mirror, and #419 asked for a bound, not a new writer.
  The verdicts the arm already made stay: a failed push is `CONFLICT-UNPUSHED`, return 2, retried
  next activation — the legs pin that naming the cause changed nothing about the deferral.
  What loses: a live-but-slow link whose push needs more than 120 s now fails and defers (the
  same thing the fetch has said since #483); a pass's worst case per conflicted branch grows from
  one bound to two (fetch + push, 240 s shipped), which is why both are journalled as `ACTION`
  before they start — a death between the two lines names which one was in flight; and the bound
  cannot distinguish a parked connection from a receive-pack legitimately busy with a huge push,
  which the sentence admits instead of claiming a cause it did not see.
- Checkpoint: 27f0eb7e92b9a08cb4f39b47ff3f3743ed7f3fcb

## H-0333 · #419's killed pass left 1h39m of silence with no `END rc=` at all, and a reader could not tell a death from a pass that never started: journal the death from inside the pass, infer it from activation boundaries outside, journal only the budget overrun, or accept the silence?

- Question: the incident row reads `1h39m with zero journal lines, no END rc, 0 units worked`.
  Every verdict in the journal is written by the planned path at the end of `factory_body`, so a
  pass stopped by systemd's start deadline — or by anything else that signals — dies between its
  last `NEXT` row and the END, leaving the two states (killed, never-started) with identical
  evidence. A repair exists for the slow half (#419 repair 1, `H-0332`) but a bounded pass can
  still outlive its budget, and the queue still gets no sentence explaining the gap. Measured on
  this bash (5.3.9) before choosing: a trapped TERM handler runs and execution CONTINUES (the
  handler must exit by hand), and a lone EXIT trap registered with no TERM trap STILL FIRES on a
  default-TERM death with `$?` zero — so a half-armed trap writes `END rc=0` over a pass that
  died 143, a verdict-shaped lie in the worst direction, and the control leg exists to pin that.
  What must a dying pass write, and what may it never claim?
- Options: (a) journal only the self-inflicted case — check the budget before dispatch and write
  an overrun line — which says nothing when the deadline arrives mid-command from outside |
  (b) a death sentence from inside: register EXIT/TERM/INT/HUP traps in `factory_body` after the
  lock, write one final `END rc=<128+n> ticks_started=N died=<cause> inside=<unit> after=<n>s`
  through `log_event`, carry `died=` always so a death cannot read as a verdict, and disarm at
  both deliberate stops before their lines | (c) an outside sentinel — a later activation scans
  for a missing END and journals the inference — which survives even SIGKILL but quotes the dead
  pass through a clock it does not share and can never name the unit it was in |
  (d) teach `--status` readers to infer death from activation boundaries and write nothing.
- Chose: (b) a death sentence from inside: register EXIT/TERM/INT/HUP traps in `factory_body`
  after the lock, write one final `END rc=<128+n> ticks_started=N died=<cause> inside=<unit>
  after=<n>s` through `log_event`, carry `died=` always so a death cannot read as a verdict, and
  disarm at both deliberate stops before their lines
- Why: the pass is the only writer that knows, at the instant of dying, which unit it was in
  and how long it had been alive — `inside=` is unrecoverable by any later reader, and (c)'s
  inference would be the journal's only sentence built from another process's clock. `died=` is
  the contract: the `END rc=` token keeps its readers (the reap pair keys on activation
  boundaries, measured before this entry, not on the END text) while no death can ever wear the
  shape of a verdict, and the 128+n rc is the number `systemctl` and coreutils already print for
  the same death, so one incident shows the same figure in all three places. Registration sits
  after `flock` on purpose: the refused activation exits 7 having done nothing, and nothing must
  read as a death. Both measured bash semantics are load-bearing and pinned by legs, not prose:
  the TERM arm exits by hand because execution would otherwise continue after the handler
  (`factory/selftest.sh:29701` "a pass TERMed at its own push writes its own death sentence"),
  and the disarm precedes the planned END because removing both guards forges a `died=EXIT` line
  over a clean pass -- pinned since `H-0335` by two legs:
  `factory/selftest.sh:29875` "a clean pass writes one verdict-shaped END and no death" fails
  when that forgery appears, and
  `factory/selftest.sh:29918` "the disarm pair is the guard" journalled the forgery itself.
  The ctl-noreg control `factory/selftest.sh:29764` "the death line is the traps" measures the
  half-armed registration, not this ordering. Two silences no trap outruns are stated in the
  function instead
  of hidden: SIGKILL, and a stop inside a child that ignores TERM until the cgroup escalates —
  which is why the bounds of `H-0330` and `H-0332` are the precondition that makes the handler
  reachable at all.
- Follow-up: a SIGKILL survivor still writes no line, and no in-pass code can change that; if
  the queue ever shows a death with no `died=` row, that is the cgroup escalation outrunning the
  traps, and the next shape to reach for is (c)'s sentinel beside this one, not instead of it.
- Checkpoint: ca9444d3609f0cac28c72e6cc1df59118db6ebf1

## H-0334 · The fifth sync of this family, and the first base sync of `issue-418`: the hand-off collided head-against-head — this branch's 72-line compressed overwrite carrying its own hazard pair at 69/72 against trunk's 3971-line Record stack carrying its pair at 127/130 — over fourteen log hunks, thirteen of them the same carried sentence holding each parent's digits into its own copy of the file: inherit either side's digits, re-aim every live pointer at the third file the merge builds, or stop?

- Question: `gh pr view 484` read back `OPEN`, `reviewDecision APPROVED` at head `3dff1a7`,
  `CONFLICTING`, `DIRTY`, `headRefOid` matching this checkout, both type reads naming the pull
  before any write; `git fetch --prune origin` had `main` at `5d0e6e2` — the #479 merge carrying
  `H-0330` — past the `49f7fa1` this branch forked at. `git merge origin/main` conflicted in
  exactly two files: `factory/DECISIONS.md` over fourteen hunks, and `NEXT.md` whole-file, git
  aligning the two level-1 heads against each other. Every parent's hazard digits are false on
  the merged tree — ours aimed a 72-line file, trunk's aimed a stack this merge re-heads — and
  this round had no measured history of its own to inherit. Which side's digits, or a third
  file's?
- Options: (a) `--ours` or `--theirs`, one side of each file whole | (b) resolve the marked hunks
  and trust the auto-merged middle, as `H-0330` measured that trust costing thirty-six lines |
  (c) union the junction by ascending id, re-head by the standing convention — this round on top,
  both parents' heads demoted to `## Record —` in place, trunk's full stack byte-kept above this
  branch's demoted `issue-418` Record — re-aim every un-pinned hazard citation per citation on the
  merged tree onto the newest Record copy, destination opened before the digit is written |
  (d) escalate the fifth recurrence itself.
- Chose: (c) union the junction by ascending id, re-head by the standing convention — this round on
  top, both parents' heads demoted to `## Record —` in place, trunk's full stack byte-kept above
  this branch's demoted `issue-418` Record — re-aim every un-pinned hazard citation per citation
  on the merged tree onto the newest Record copy, destination opened before the digit is written
- Why: the landing copy was the `issue-417` Record, newest by position and the section that names
  itself as the anchor for the next rewriter. The thirteen digit hunks were PROVEN digits-only
  before any side was taken — every paired row of git's own diff3 (`merge-file -p`) reads equal
  under digit-run normalization, so no hunk hid wording behind a number, which earlier rounds
  asserted and this round measured. (b) failed the same test as `H-0330`'s: the unmarked middle
  needed the both-parents multiset census to prove it clean this time — and it IS clean, one head
  row per parent spent on the demotion, which is the outcome, not a loss; the census ran
  digits-folded over both blobs of both files and every flagged row was classified: sixteen
  ours-parent rows are exactly the rows this round re-aimed, five trunk-parent rows are two
  fold-count artifacts (the row survives digit-equal) plus three rows this branch's own `H-0327`
  round rewrote (trunk carries them base-identical). (a) deletes a shipped side. (d) is not this
  unit's call and nothing here is a guess a human must weigh: the merged tree answers every
  coordinate by open-and-compare, and the repair that would retire the class — the two-word fix to
  the hazard rows themselves, #428/#440 — stays on the owed list both parents already carry.
  Tie-breaks: 1 silent, no `go.mod`; the merge is one `git revert -m 1`; only the two colliding
  files were hand-touched, and the three auto-merged files are byte-identical to their single
  touching parent, proved per file.
- Effect: measured on these bytes before the commit. Fourteen hunks resolved: thirteen taken to
  the merged coordinates and one tail junction unioned by ascending id (`H-0328`, `H-0329`,
  `H-0330`, `H-0331`). Re-aims rewrote exactly the un-pinned hazard citations and nothing else:
  sixteen rows to `088826b3:NEXT.md:720` "quoted from it must name its clock" and sixteen rows to
  `088826b3:NEXT.md:723` "RED on its own shell.", each destination opened before its digit was written;
  revision-pinned rows were left alone. One trunk-authored row outside the hunks went false on
  the merged tree and was re-aimed on the shipped gate's refusal: the `H-0326` `Effect:` row now
  reads `docs/factory.md:2617` "asserts where the lines are" (was 2460; the merged file is this
  branch's for that path, `git diff HEAD -- docs/factory.md` empty). `NEXT.md` ships 4113 lines:
  this round's head, trunk's demoted `issue-399` round-4 head with its full stack, this branch's
  demoted `issue-418` record; the hazard pair now stands FOUR times in the hand-off (the live
  anchor set, a second Record copy, a deeper stack copy, and this Record's own pair). Gate
  numbers as this commit ships them, this entry included: 403 entries, 1312 `path:line`
  citations, 583 owing an anchor, 0 refused outright — a re-aim onto the same anchor moved no debt;
  `bash scripts/check-next-md.sh` ok at 4113 lines, one heading naming the unit;
  `python3 scripts/check-close-verb.py NEXT.md` stays rc 1 on the carried rows, baseline both
  sides, and this entry and this head mint no new occurrence of either fragment. The allocator
  was asked after `git fetch --prune origin` and before the checkpoint (`H-0334`, journalled
  `REFRESH 103s union`) and re-read after both resolutions were staged (`REFRESH 0s union`, again
  `H-0334`, no `PENDING`, no `REFRESH-BLIND`); `H-0332` and `H-0333` are journalled to the
  sibling unit `unclaimed:419`, whose refs carry both entries (read 20 Nov on
  `refs/remotes/origin/issue-419`) — gaps in this merge path, not holes. `make verify`'s verdict
  and the post-push review state are quoted in the pull-request body, never here (#1180).
- Checkpoint: ecb6b0d
- Follow-up: none this round authored. The owed list survives intact on both parents and is
  carried unrenumbered in the new head: the merge-census leg (#428's class) is still hand-run —
  this round ran it by hand over both blobs and classified every flagged row; the two-word repair
  of the hazard rows themselves (#428, #440) is what retires the doubling, and this merge moved
  the two pairs it was handed and minted nothing new. This entry cites no `path:line` into this
  log itself, on purpose: a self-coordinate here is false the moment the next sync appends below
  it.

## H-0335 · The review planted a mutant in the guards H-0333 called load-bearing and the suite stayed green while a killed-pass `died=EXIT` END was stamped over a clean activation: restate H-0333's "pinned by the control" honestly, or grow legs that die under the mutant?

- Question: H-0333 and the pull-request body both say the disarm-before-the-planned-END ordering
  is "load-bearing and pinned by the control, not by prose". It is load-bearing; the control did
  not pin it. Measured at `2ed83b29` by the review and re-measured here: a mutant that removes
  both guards at the planned END (`factory_disarmed=1` and `trap - EXIT TERM INT HUP`) passes all
  five shipped legs and the whole suite, while a clean conflict pass journals a second
  `END rc=0 … died=EXIT inside=unclaimed:901 after=0s` under its verdict;
  `grep -rn SUPERVISOR-RERUN factory/selftest.sh` was empty, so that stop path had never run in a
  leg, armed or not; and three places of prose printed exit 8 while the stop exits
  `FACTORY_EXIT_RERUN`, which is `factory/common.sh:506` "FACTORY_EXIT_RERUN=9". The shipped
  control removes both registrations and asserts the ABSENCE of any END -- the easy direction,
  never the forgery. What makes the claim true?
- Options: (a) restate the prose -- amend H-0333 and the body to say what is actually measured --
  cheap and honest, but the invariant keeps no machine answer, and the next editor who deletes
  one guard learns it only from a forged line on a future clean activation, the incident class
  H-0333 exists to narrate | (b) pin the invariant with four legs: a clean conflict pass
  asserting exactly one `END rc=` and no `died=` anywhere (it dies on the review's both-guards
  mutant), the same forgery journalled to prove the mutant lives so the invariant leg cannot pass
  vacuously, a `SUPERVISOR-RERUN` box asserting the stop line is the journal's last word -- exit
  9, no `END rc=`, no `died=`, no tick -- and a RERUN-flag forgery pinning that flag as the guard
  | (c) a general mutation harness in the suite, so every prose claim gets a planted mutant --
  the repo has no mutant runner, and one claim is not the branch that invents one.
- Chose: (b) pin the invariant with four legs: a clean conflict pass asserting exactly one
  `END rc=` and no `died=` anywhere (it dies on the review's both-guards mutant), the same
  forgery journalled to prove the mutant lives so the invariant leg cannot pass vacuously, a
  `SUPERVISOR-RERUN` box asserting the stop line is the journal's last word -- exit 9, no
  `END rc=`, no `died=`, no tick -- and a RERUN-flag forgery pinning that flag as the guard
- Why: the review's rejection was a claim without a leg; restating the prose (a) keeps the merge
  honest and the invariant still unowned, and (a) is also the direction a tired unit takes --
  which is exactly why prose needed replacing here, not polishing. The four mutants that survive
  (remove the flag alone, remove `trap -` alone, move the flag below the END line, remove the
  RERUN stop's flag while its trap stays armed) are inside the invariant's boundary, not holes in
  it: the two guards are individually redundant, and the legs pin the PAIR and the observable --
  one END, no `died=`, the stop line last -- never a single line. The code says so now, in the
  leg's failure text. (c) lost on scope: one plant for one claim, not a framework. The exit-code
  correction rides with the legs because the review named it in the same sentence: the
  `factory/factory.sh` RERUN-stop comment now prints the constant, not 8, and the leg H-0333
  claimed existed finally exists: `factory/selftest.sh:30059` "SUPERVISOR-RERUN stops with no END"
  pins rc 9, and `factory/selftest.sh:30102` "the RERUN flag is the guard" kills the mutant that
  stands that stop's guard down.
- Effect: `factory/selftest.sh` gains one leg family after the ctl-noreg leg -- two boxes, two
  mutant plants, four `proc_leg` legs on the same proc driver the shipped legs use: the invariant
  `factory/selftest.sh:29875` "a clean pass writes one verdict-shaped END and no death" and its
  `factory/selftest.sh:29918` "the disarm pair is the guard" journalling the forgery, and the
  stop-path pair named in `Why` above; `factory/factory.sh` changes only inside the RERUN-stop
  comment; this log gains this entry and
  H-0333's self-citation for the disarm ordering is re-aimed at the new pair in the same commit.
  Two fixture constraints came out of measurement and stand in the helpers' comments: the unit
  must exec the SAME checkout the pass runs from -- a unit execing another tree answers
  `UNIT-DIVERGED` before the repair verdict (#260) -- and the RERUN mutant must hide from
  `SUPERVISOR-AT dirty=` behind `git update-index --assume-unchanged`, because a dirty installed
  tree is `SUPERVISOR-FF-REFUSED`, not a fast-forward; the behind-commit therefore touches only
  `behind.txt`, so the fast-forward cannot rewrite the file bash is running. The suite tally and
  `make verify`'s exit are quoted in the pull-request body from the run that ships these exact
  bytes (#1180). Rollback: `git revert` this commit -- the four legs go and no production line
  moves, the factory.sh change being a comment.
- Follow-up: the 124-vs-137 branch of `push_why` still has no leg (the fixture's ssh answers
  TERM -- the review's non-blocking note, a forensics gap only), and `died=EXIT` remains the
  shared token for internal aborts (`set -u`, a failed redirection), as H-0333 discloses.
- Checkpoint: bc9dab8906a8df7a9558d6ce31c58500554913a1

## H-0336 · One guarded marker makes a single `--status` print "and not re-probed since" on its `verdict:` line and "re-probed on every activation without release" on its `halt:` line: choose the clause at the verdict's call site, inside the composer's default, or behind a shared helper?

- Question: #420, found in PR #405's review as a non-blocking item and filed rather than folded in.
  `factory_halt_report` parameterised its asking clause for #341 — a default
  `factory/common.sh:754` "asked='and not re-probed since'" replaced by `probed`/`guarded` — and the
  `halt:` line of `factory.sh --status` applies the marker test before calling it: the zero-write
  `factory_halt_target` read answers 0 exactly when the marker carries the ` :: halt-target: ` field
  the harness always stamps, so `factory/factory.sh:91` "&& halt_asking=guarded" prints the guarded
  clause. `factory_verdict` never got that test: it called the composer with no argument, so every
  marker written since #341 landed printed the pre-#341 promise on the one line a person types.
  Measured on this branch's pre-fix head with the issue's planted marker: `verdict: HALTED cause
  recorded 0s ago, and not re-probed since: tree dirty at activation: kept for the person` beside
  `halt:    YES -- cause recorded 0s ago, re-probed on every activation without release:` — and the
  hand-written null variant (no field) printed the default clause on BOTH lines, which is why the
  legs #341 shipped, pinning the guarded `halt:` line and the hand-written shape, never saw it.
  Report-accuracy only: the halt, the release and the streak budget read the marker, not this
  sentence.
- Options: (a) at the verdict's HALTED arm, apply the same `factory_halt_target` test and pass
  `guarded` when it answers 0, default otherwise | (b) move the test into the composer's default
  clause, so every zero-argument call becomes marker-aware | (c) mint a shared
  `factory_halt_asking` helper both readers call, leaving one site of the test | (d) neutralize the
  default clause (drop the promise so no reader can falsify it) | (e) leave `verdict:` alone and
  delete the `halt:` line's test instead.
- Chose: (a) at the verdict's HALTED arm, apply the same `factory_halt_target` test and pass
  `guarded` when it answers 0, default otherwise
- Why: tie-break 6 — the surrounding code already takes this shape: the shipped `halt:` arm is the
  two-line idiom the verdict now repeats verbatim (test the marker, never the tree), and the test is
  the zero-write read #341 built for exactly this question; tie-break 4 — (a) edits one function in
  `factory/common.sh` and leaves `factory.sh` byte-identical, while (c) re-edits the `halt:` arm that
  was already right and (b) redefines the contract of the shared composer for the readers the issue
  measured as correct: (b) would also silently turn the dry-run `HALTED` journal line into a
  re-probe claim about a pass that in the very next line says the marker "was not re-asked and
  cannot be released by a dry run" — a shipped-sentence change no ticket asked for; tie-break 3 — an
  absent or unreadable target falls to the clause that claims no asking, never the reverse;
  tie-break 5 — one `git revert` of the effect commit restores both lines. (d) was refused because
  #237's default clause is the true sentence for a stampless marker, and the null variant pinned
  here is what keeps it. What lost: the two-line test now exists at two call sites, so the
  anti-drift guarantee is the new process-level pair leg, not one definition — (c) bought that and
  paid for it by widening the change into code the ticket measured as correct; the dry-run `HALTED`
  line's clause over a stamped marker stays in the same defect class and stays owed, scoped out by
  #420's blast-radius note that the journal lines are correct; and the composer's doc comment
  carrying the now-false "`--status` and `factory_verdict` take no argument" sentence was rewritten
  as this commit's part, past-dated here so no anchor rides on it.
- Checkpoint: 2c93e0d
- Effect: `factory_verdict`'s HALTED arm now reads
  `factory/common.sh:1208` "&& halt_asking=guarded" — the marker test — and hands the result to
  `factory_halt_report`, so the guarded clause `factory/common.sh:757` "guarded) asked='re-probed on every activation without release' ;;" is what a stamped marker says on all three readers; the
  composer's contract comment and the SC2120 call-site comment were corrected in the same commit
  (an empty argument is now an explicit call, not a zero-argument one).
  `factory/selftest.sh:8585` "one marker, one asking clause, across the" opens three new legs: the
  pair spawned over `factory.sh --status` for a guarded marker, the null variant for a hand-written
  one, and a control that plants the pre-#420 zero-argument call in a copy OUTSIDE the repository and
  refuses the legs unless that copy disagrees while an unmutated copy of the same two files agrees.

## H-0337 · The base moved to `2ec2f91` while #420's fix was on the desk, and `make verify` went red in two families neither of which the fix touched: sync with the anchors as the only coordinate authority, hand-adjudicate the 90 hunks one by one, or leave the branch behind trunk for the supervisor?
- Question: trunk merged #485 during this unit (merge base `5d0e6e2`, trunk now `2ec2f91`, nine
  commits), and the suite that ran on this branch failed six legs in two families: five supervisor
  legs whose sandboxed pass fast-forwarded the *installed* tree (`SUPERVISOR-FF 5d0e6e2 -> 2ec2f91
  commits=9`) and stopped at exit 9 by that repair's own contract before any tick, and one MCP-fence
  control whose mutant session still read a fence because this tick-dispatched unit exports
  `OPENCODE_CONFIG_CONTENT` and the fixture inherits it (#425's family: the suite certifies the
  code, never the caller). The branch owed a sync; `factory/DECISIONS.md` conflicted in 90 hunks —
  89 where both sides re-aimed the same coordinate row to their own tree's numbers, one at the
  entry tail. Which side's numbers survive the seam, and what does a unit owe a queue when its
  verification is red for reasons that live in the machine?
- Options: hand-adjudicate all 90 hunks against the merged tree one at a time | take ours through
  the seams and re-aim afterward | hold the branch at `5d0e6e2` and let CI and the supervisor sort
  the stale base out | take theirs mechanically on skeleton-identical hunks and re-derive every
  moved pointer from the merged tree by the anchored-citation gate
- Chose: take theirs mechanically on skeleton-identical hunks and re-derive every moved pointer
  from the merged tree by the anchored-citation gate
- How: the skeleton test normalised every `:N` before comparing, so only coordinate digits could
  differ across a hunk; 89 of the 90 passed it and took trunk's digits. The entry tail unions
  trunk-first so the ids stay ascending. The re-derivation re-aimed 202 drifted rows in this
  commit, 15 of them multi-home rows seated at the line the citing sentence itself names (the
  escalation fixture at the first byte-identical home, the busy guard at its leg, the SKIP printf
  at its own line), each seat also verified to be exactly the cited number plus that region's
  insertion delta.
- Why: neither side's numbers are true of the merged tree — mine carried +175 into `selftest.sh`
  and trunk carried +4 above the same region, so a hunk-level judgement would have shipped 178
  pointers a reader cannot open, and the gate — which reads the anchor text at the cited line —
  is the only thing in this repository that knows the merged positions. The delta rule is what
  makes the multi-home seats re-runnable rather than vibes: the seat must be both a printed home
  and cited-plus-delta, and every one of the 15 satisfied both. On the red families: the five
  supervisor legs red on this machine because its main checkout sat behind the shared
  `origin/main` my own fetch had advanced — the repair did what #414 designed (moved the tree,
  stopped the pass, refused to tick against code it had just replaced) and healed the condition
  for the next run; the fence control red because a fenced tick cannot run the fixture's "session
  reads nothing at all" mutant with its own export in the environment. Both are caller-state
  defects, neither is this diff, and this entry says so where a queue can read it instead of
  leaving the next unit to rediscover it.
- Checkpoint: afa65ff
- Effect: `factory/DECISIONS.md` ships as the union — 89 skeleton-identical hunks resolved to
  trunk's text, the tail holding `H-0332`, `H-0333`, `H-0335` then `H-0336` in id order, and the
  202-row re-aim over `factory/common.sh`, `factory/factory.sh` and `factory/selftest.sh` —
  measured on the staged splice before this entry at rc 0, 404 entries, 1315 citations, the debt
  unchanged at 583 and 0 rows a reader cannot open; this entry adds no `path:line` coordinate, so
  the debt is 583 again with it in. `bash -n` parses all three merged scripts. The full-suite
  verdict this sync unblocks, run with `OPENCODE_CONFIG_CONTENT` removed from the caller's
  environment, is quoted in the pull-request body and not here (#1180). Nothing was merged into
  `main`, no reviewer was asked, and only this branch's own ref is pushed.
- What lost: both sides' pre-merge coordinates — 89 rows took trunk's digits sight unseen, because
  the digits were about to be re-derived anyway and the skeleton test is what licensed not reading
  them; the queue's silence about caller-state red — this entry pays a debt the #425 preamble
  states but no leg enforces, and a leg that `env -u`s the fence name is owed and stays owed
  (#425's family; naming it here is the cheapest place it has ever been recorded).

## H-0338 · The sixth sync of this family and the second of `issue-418`: trunk moved nine commits, the hand-off merged CLEAN for the first time, and the log still collided in sixty-three hunks — and the mechanical union of those hunks is measurably RED, 168 anchored pointers unopenable where both parents measure zero: inherit a side, ship the union, or re-aim every moved pointer by the shipped gate's own refusals?

- Question: `gh pr view 484` read back `OPEN`, `reviewDecision APPROVED` at head `6b4d193`,
  `mergeable CONFLICTING`, `mergeStateStatus DIRTY`, `headRefOid` matching this checkout — both type
  reads naming the pull (`gh issue view 484 --json url` → `/pull/484`, `gh pr view 484 --json
  headRefName` → `issue-418`) before any write. `git fetch --prune origin` had `main` at `2ec2f91`,
  the #485 merge carrying `H-0332`, `H-0333` and `H-0335`, nine commits past the `5d0e6e2` this branch
  last carried. `git merge origin/main` conflicted in exactly ONE file, `factory/DECISIONS.md`, over
  sixty-three hunks: `git diff --name-only 5d0e6e2 2ec2f91` answers four paths and `NEXT.md` is not
  among them, so the whole-file head-against-head of rounds 4 and 5 is absent and the hand-off merged
  clean for the first round of this family. Neither parent's digits open on the merged tree, and this
  round has no measured history of its own to inherit: whose digits, or a third file's?
- Options: (a) `--ours` or `--theirs`, one side of the file whole | (b) ship the mechanical union of
  the marked hunks and trust the auto-merged middle, as every round of this family has done since the
  junction was first unioned | (c) measure the union first, then re-aim every pointer the merged tree
  makes false per citation against the shipped gate's own refusal list, several-landing cases
  adjudicated by the physical continuation from the newest tree that measures zero | (d) escalate the
  sixth recurrence itself.
- Chose: (c) measure the union first, then re-aim every pointer the merged tree makes false per
  citation against the shipped gate's own refusal list, several-landing cases adjudicated by the
  physical continuation from the newest tree that measures zero
- Why: (b) was REJECTED by measurement, which no earlier round of this family did — each parent was
  archived to its own clean tree (`git archive 9b9a692`, `git archive origin/main`) and
  `python3 scripts/check-decisions.py --citations` answers `0` moved and `0` unopenable on both, while
  the same gate on the union of the same two files, over trunk's code bytes, answers `168` moved in
  114 rows (60 into `factory/common.sh`, 21 into `factory/factory.sh`, 87 into
  `factory/selftest.sh`). Two correct files unioned is not a correct file, because each parent's
  digits aimed at its own copy of the hand-off and the merge built a third tree that neither describes.
  Sixty-two hunks are equal-length and fifty-nine read digit-equal on their paired rows under
  digit-run normalization before any side was taken; the other three differ only by this branch's
  `#440` repair — one sentence quoting the ambiguous anchor twice where trunk quotes it once, at
  one in `H-0230`'s `Effect:` row, two in the `busy_guard_refuses_a_live_tree` sentences of `H-0299`
  and `H-0303` — classified row by row instead of folded away, because a fold that
  swallows a wording change is the same error as inheriting a digit. Thirteen of the 168 name several
  lines where their anchor now sits, and that is `#440` again: the gate proves a citation opens, never
  WHICH copy it opens, and this file now carries the hazard pair four times (284/287, 395/398,
  3423/3527, 4196/4199), so those thirteen were settled by walking the continuation downward from
  `9b9a692`, the newest tree the gate reads as zero moved. Tie-breaks: no `go.mod` and no new
  dependency; one silent conflict class, the append tails; the rollback is one `git revert -m 1` of
  the merge commit; only the two colliding files were hand-touched and the three auto-merged paths
  were checked per file against the parent that touched them. (d) stays not-this-unit's call: the
  repair that retires the class is two words on the hazard rows (#428, #440) and is on the owed list
  both parents carry.
- Effect: measured on these bytes before the commit. Sixty-three hunks resolved: sixty-two taken to
  the merged coordinates, the tail junction unioned by ascending id (`H-0331`, `H-0332`, `H-0333`,
  `H-0334`, `H-0335`). 207 `path:line` tokens rewritten in 144 rows — 59 into `factory/common.sh`, 21
  into `factory/factory.sh`, 93 into `factory/selftest.sh`, 34 into this hand-off — each landing
  opened on the merged bytes before its digit was written. 114 of those rows are the gate's own
  findings; the other thirty carry sibling tokens in the same sentence, and twenty-two of those are
  `NEXT.md` pointers ONLY, which no gate can refuse: the fragment they quote answers on four rows, so
  a stale copy still opens and only the convention says which copy is meant — this round aims all of
  them at the `Carried forward` pair at `284`/`287`, the section that names itself as the anchor for
  the next rewriter. `factory/DECISIONS.md` keeps the union's own 17422 lines under this entry's 79,
  and the gate answers `0` moved, `0` unopenable, `583` anchor debt unmoved — a re-aim onto a live row
  moves no debt — at 407 entries and 1321 citations, this entry included. `NEXT.md` ships 4199 lines,
  `+86` net with one row rewritten (round 1's head, demoted to `## Record —` in place, body
  byte-identical); the both-parents multiset census (digits folded, `H-0330`'s shape) loses nothing of
  ours — 0 of its 16423 non-blank census rows, its one missing `NEXT.md` row being the head the
  demotion spends. Trunk's census misses five log rows and no wording: three carry this branch's
  repeated-anchor repair of the same sentence, two carry a re-aim this branch did earlier that git
  took from the unmarked middle — trunk's `66` against this branch's `101` in `factory/selftest.sh`,
  trunk's `991` against `1000` in `docs/factory.md` — and the shipped gate reads both new numbers open
  on the merged bytes, so a digit-count change is what the fold reports, which is why the census is a
  lead to open and never a verdict. Trunk's one missing `NEXT.md` row is its own spent head.
  `bash scripts/check-next-md.sh` ok at 4199 lines with one heading naming the unit;
  `python3 scripts/check-close-verb.py NEXT.md` stays rc 1 on the carried rows, baseline both sides,
  and this entry mints no new occurrence of either hazard fragment. The allocator was asked after
  `git fetch --prune origin` and before the checkpoint (`H-0338`, journalled `REFRESH 21s union` at
  `2026-11-20T13:23:35Z`, one row, this unit's own), and re-read with both resolutions staged after a
  fresh fetch: the ceiling had moved to `H-0339` because this entry is now the log's own ceiling, and
  the instruction at that read is to keep the id already taken.
- Follow-up: the reproduction of this whole class is now two commands and fifteen seconds — archive
  both parents, union the hunks, run the gate, read the count — so #428's leg should assert on that
  count rather than on a hand-run census, and the two-word repair (#428, #440) is what makes the count
  unraisable: thirteen of 168 findings this round were the four-row ambiguity alone, and the file
  gains another copy every time it is re-headed. Its `Why` cites no `path:line`: every coordinate this
  entry could stamp into the merged files is one the next merge moves, so it names sentences instead.
- Checkpoint: 9b9a69277d9be01eee7572ed560ff0f02573ef5f

## H-0339 · The seventh sync of this family and the third of `issue-418`: trunk moved six commits, both append tails collided, and `NEXT.md` conflicted again for the first time since round 1 — whose digits, and where do the hazard pair's pointers land after the re-head?

- Question: `gh pr view 484` read back `OPEN`, `reviewDecision APPROVED`, `mergeable CONFLICTING`,
  `mergeStateStatus DIRTY` at head `90fb705` — both type reads naming the pull (`gh issue view 484
  --json url` → `/pull/484`, `gh pr view 484 --json headRefName` → `issue-418`) before any write.
  `git fetch --prune origin` had `main` at `629fb5c`, the #486 merge carrying `H-0336` and `H-0337`,
  six commits past the `2ec2f91` this branch last carried, and `git diff --name-only 2ec2f91 629fb5c`
  answers four paths — `NEXT.md`, `factory/DECISIONS.md`, `factory/common.sh`, `factory/selftest.sh`
  — so unlike round 2 the hand-off file itself was among them and collided head-against-head:
  both parents re-headed while trunk rewrote the shared `## Constraints` rows underneath, and
  `git merge origin/main` marked 78 hunks in `factory/DECISIONS.md` and 2 regions in `NEXT.md`.
  The auto-merge of the two scripts could not be trusted uncounted either: rounds before this one
  lost 36 lines at rc 0 with no marker (#330). Whose digits in the log, whose head in the hand-off,
  and where do the 186 pointers the union breaks aim when the file they cite is about to be
  re-headed underneath them?
- Options: (a) `--ours` or `--theirs`, one side of a conflicted file whole | (b) ship the mechanical
  union of the marked hunks and trust the auto-merged middle, as the family did before `H-0330`
  demanded the census | (c) measure first — classify every hunk, run the zero-deletion census
  against both parents of all four paths, then ship the union with every broken pointer re-aimed on
  the merged bytes, heading the hand-off file BEFORE the re-aim so the pointers land on the shipped
  file | (d) defer: leave the pull CONFLICTING for a human.
- Chose: (c) measure first — classify every hunk, run the zero-deletion census
  against both parents of all four paths, then ship the union with every broken pointer re-aimed on
  the merged bytes, heading the hand-off file BEFORE the re-aim so the pointers land on the shipped
  file
- Why: The hazard pair was re-seated by the standing rule — the `issue-417` Record copy, newest
  Record copy by position — and the multi-home rows adjudicated at cited-plus-regional-delta
  intersected with the gate's printed homes, never at whichever row a search finds first.
  (a) was refuted by the hunk classification itself: of the 78 marked hunks 74 read
  digit-equal on their paired rows — the same coordinate row carrying each parent's digits into its
  own copy — and taking a side would retire real rows from the other; the 3 unequal equal-length
  hunks are this branch's repeated-anchor repair quoting the ambiguous anchor twice where trunk
  quotes it once, so HEAD is the repair there and the union keeps it; the 78th is the tail junction,
  unioned in ascending id order over the shared ancestor `H-0335`, seating `H-0336`, `H-0337`
  (trunk) then `H-0338` (ours). (b) is REJECTED by `H-0330`: the census ran against both blobs of
  all four paths, and the two AUTO-merged files each miss rows against a parent — seven against
  HEAD and fourteen against trunk in `factory/common.sh`, sixteen against trunk in
  `factory/selftest.sh` — every one a row the other parent deliberately rewrote there (trunk's
  `factory_halt_report` rework owns all seven of ours), which counting alone can distinguish from
  a swallow. (d) is the state the supervisor cannot drain: the branch is paid-for work invisible to
  the queues that read issues.
- Effect: measured on these bytes before the commit. The log ships as the union at 17608 lines;
  the census answers ours 0 log rows missing and one spent head row, trunk 3 log rows missing —
  all three rows this branch's repeated-anchor repair rewrote — and one spent head row. Pointers:
  the union refused 186, of which 141 landed on the gate's own single refusals and 45 sat on
  multi-home rows — adjudicated at the uniform regional deltas the singles themselves measured
  (`+11` in `factory/common.sh`, `+175` in `factory/selftest.sh`) intersected with the printed
  homes, which is how `c87bc953:factory/common.sh:1819` "$FACTORY_LOG/supervisor.log"
  took the journal read over the `rev-list` twins and
  `783666b7:factory/selftest.sh:23586` "busy_guard_refuses_a_live_tree" the leg over its definition — the
  definition line at
  `factory/selftest.sh:24526` "busy_guard_refuses_a_live_tree() {" carrying the same token as the
  gate's other printed home, so the seat went to the call line the entry's own wording named.
  `NEXT.md` re-headed first (101 lines, `check-next-md` one heading),
  which moved the hazard pair to `088826b3:NEXT.md:720` "quoted from it must name its clock. And the row about #425 says"
  and `088826b3:NEXT.md:723` "RED on its own shell." — the log's 45 citations re-aimed onto those after,
  and the fragments still answer on FOUR rows (#440 unowed). `python3 scripts/check-decisions.py`
  reads rc 0 over 409 entries and 1326 citations, `POINTER_DEBT` held at 583 — it did not move, so
  no anchor was dropped to buy the green.
- Follow-up: one, named and not opened. The head edit BEFORE the re-aim is now load-bearing and
  lives only in this entry and the constraint row this merge wrote into the hand-off: round 3
  nearly shipped the reverse order, which would have aimed 45 citations at pre-head line numbers.
  #428's census leg, when it lands, should refuse a re-aim taken while the hand-off file is
  dirty-against-itself.
- Checkpoint: b944cda17fd70a9304b6eb8a23e16f41dc0a7ac0

## H-0340 · The journal cannot witness an activation before its own first line, so what makes "who is writing to this tree right now" answerable the instant it is asked: a claim file minted at activation with a self-imposed expiry, a kernel flock for the tick's life, or a wider journal read?

- Question: #421, measured 16 Nov: a second unit was dispatched into `wt/issue-341`
  2m16s before a session started a merge in the same resolution -- 8m05s of two
  writers on one index -- and the busy guard did nothing wrong: it was asked at
  15:31:50 about a dispatch whose `TICK-START` was written at 15:31:50, BY that
  same dispatch, and the second writer (a session merging outside the harness)
  was never going to ask a journal at all. `factory_worktree_busy` answers "did a
  dispatch claim this tree and never release it"; nothing answered "does anything
  hold this tree THIS SECOND". What instant guard closes that, is answerable by a
  writer the harness does not run, and cannot outlive its owner as a permanent
  lock?
- Options: a kernel `flock` held for the tick's life (the OS releases it at death,
  so no expiry arithmetic) | a claim file under `$FACTORY_RUN/claim/` minted after
  the content verdict and before the first write, read by every later arrival,
  carrying a deadline the minting activation set for itself | widen the journal
  read to pre-activation lines so `factory_worktree_busy` can see intentions
  before `TICK-START`
- Chose: a claim file under `$FACTORY_RUN/claim/` minted after
  the content verdict and before the first write, read by every later arrival,
  carrying a deadline the minting activation set for itself
- Why: the third option is refuted by the measurement itself -- the collision is
  inside one second of the journal's own first line, and a session writes no
  `TICK-START` ever, so no widening of a journal read can witness either half.
  `flock` loses three ways, and every loss is the ticket's own ask. (1) It only
  exists between cooperating processes: the 16 Nov second writer is a session,
  and `flock -n` from a process that never took the lock names nothing -- the
  ticket asks the refusal to be journalled *in words* naming the holder, its pid
  and when it must be gone, and a file whose content every reader parses is the
  shape that can say that; the same file is why a session can also MINT its own
  claim (the helper is a verb, not a side effect of dispatch). (2) A lock dies
  with its fd, but the fd lives in the process that bash started: a tick that
  survives via `setsid`/reparenting keeps locks no journal can attribute, and a
  tree-repair path that removes files silently breaks locks -- this harness
  quarantines trees (#326) and must never fight a lock it cannot see. (3) The
  kernel releases at death, yes -- which is the dangerous direction, not the
  safe one: the cgroup start deadline fires TERM and the lock clears
  *before* the teardown quarantine has finished moving the tree's work to the
  stash and the mirror; the release point must be the activation's last touch of
  the tree (after quarantine, after inventory), not the kernel's idea of when
  the process ended. The deadline is why the file is safe to sweep: it is the
  minting activation's own bound on its own life -- ceiling plus grace
  (`FACTORY_TICK_TIMEOUT + FACTORY_CLAIM_SLACK`), bounded by the tick's own
  `timeout(1)` ceiling and the cgroup belt `TimeoutStartSec` -- so a reader past the deadline holds proof nobody can still
  be working there, which is exactly the licence the sweep needs and exactly
  what a pid could never give (a dead pid gets reused; a deadline does not).
  Identity is judged before matching inside the read -- a member whose fields
  cannot be parsed could BE this tree's claim, so it answers `unknown`, and
  `unknown` refuses: the same polarity the busy guard learned from #232, because
  a guard whose read failed answering free is the incident all over again.
- Checkpoint: a5ba03be90faf7396a5d00b40158dac90ebd068f
- Effect: `factory/common.sh` gains the family `factory_claim_dir|norm|file|write|held|tree_claim_check|release|release_active`
  and the knob `FACTORY_CLAIM_SLACK` (default 60); `factory_claim_held` answers
  0 held / 1 free / 2 unknown / 3 expired-and-swept. `factory/factory.sh` asks
  the guard on both dispatch paths -- the tick between the content verdict and
  `TICK-START` (refusal: `TREE-HELD` + `NOT-STARTED`, budget unchanged) and the
  inline conflict merge before `git merge` (refusal: `TREE-HELD` +
  `CONFLICT-DEFERRED`, no model run queued) -- mints on both, releases at the
  activation's teardown and inside the death traps. The claim's sweep safety
  rests on two ceilings that exist -- the tick's `timeout(1)` kill window and
  the unit's `TimeoutStartSec` belt -- neither of which this Effect originally
  named correctly: an earlier shape of these lines claimed `install-timer.sh`'s
  `RuntimeMaxSec` arithmetic "now reads the slack", and no such change was
  ever made or needed (`H-0341` re-states it with the measurement, and two
  legs pin the arithmetic). Journal vocabulary added:
  `TREE-CLAIM`, `TREE-HELD`, `TREE-CLAIM-EXPIRED`, `TREE-CLAIM-FOREIGN`,
  `TREE-CLAIM-FAILED`. `AGENTS.md` gains the writer-side rule at the end of its
  Worktrees section: any session, person, or tool writing into a harness tree
  checks the claim, mints `human:<name>` before the first write, and releases as
  its last act there. The suite gains the unit family (held/free/unknown/expired
  polarities, foreign-release, five-field mint, pinned deadline arithmetic, the
  directory-as-file shape) plus four supervisor boxes -- tick-held, tick
  mint+release, tick expiry sweep, conflict-held -- each with the mutant control
  that reproduces the 16 Nov collision (`return 5`/`return 2` stood down: the
  journal reads `TREE-HELD` and the writer runs anyway). <leg delta after the
  post-merge suite run>
- What lost, as measured: a claim refuses only writers that ask -- it stops both
  harness paths and any session using the shipped verbs, not a raw `git` in an
  unclaimed cwd; the collision window becomes the deadline grace
  (`FACTORY_TICK_TIMEOUT + FACTORY_CLAIM_SLACK` after a SIGKILL) instead of
  zero, traded deliberately against a permanent lock; there is no self-exclusion
  -- the unit that holds a live claim is refused by it too (pinned by a leg), so
  a same-unit double dispatch loses one retry past the deadline rather than
  trusting a pid it cannot prove; and a mint that fails dispatches UNCLAIMED
  with `TREE-CLAIM-FAILED` in words -- the pre-#421 posture, said out loud,
  because refusing every dispatch whose tempdir broke would hand #421's fix the
  power to halt the queue.

## H-0341 · The claim family's prose leaned on a `RuntimeMaxSec` the installer never wrote and the live unit does not have: restate the sweep's safety on the two ceilings that actually exist, or write the missing one · issue #421

- Question: `H-0340`'s Effect says `install-timer.sh`'s `RuntimeMaxSec` arithmetic
  "now reads the slack so the deadline can never expire while the cgroup can still be
  alive", and its Why bounds the deadline "against the shipped `RuntimeMaxSec`" -- but
  `git grep -c RuntimeMaxSec origin/main -- factory/install-timer.sh` answers rc 1
  (zero rows, measured 20 Nov on `a3681a6`), the file this branch ships has no such
  line either, and the live unit reads `TimeoutStartSec=5460` and `TimeoutStopSec=60`
  with no `RuntimeMaxSec` anywhere in the rendered `[Service]` block. The kill a tick
  actually takes is `timeout(1)`'s -- `783666b7:factory/factory.sh:1544` "timeout --signal=TERM --kill-after="
  -- and the cgroup's outer belt is the start deadline derived at
  `factory/install-timer.sh:153` "STOP=$((FACTORY_BUDGET + 60))", 5460 s on this
  machine. Which statement does the claim sweep's licence rest on once the invented
  ceiling is taken away, and what keeps the restated one from drifting?
- Options: restate the prose on the two ceilings that exist and pin each with a leg
  and a control of its own | change `install-timer.sh` to render a `RuntimeMaxSec`
  line the unit has never needed | leave the prose unamended and let every later
  reader re-derive the arithmetic from scratch
- Chose: restate the prose on the two ceilings that exist and pin each with a leg
  and a control of its own
- Why: the second option builds a deadline to justify a sentence about a deadline --
  `TimeoutStartSec` already bounds the whole cgroup, and tightening it toward the
  tick's 2760 s would put the belt INSIDE the budget the pass is allowed to use,
  killing live ticks mid-commit, the exact defect `#246` and `H-0292` retired. The
  third leaves a reader to discover, as this unit did, that a quoted constant in the
  log names no line in the tree. The measurement: the claim's deadline is minted at
  `factory/common.sh:2001` "deadline=$((now + FACTORY_TICK_TIMEOUT + FACTORY_CLAIM_SLACK))"
  with `factory/common.sh:234` "FACTORY_CLAIM_SLACK=${FACTORY_CLAIM_SLACK:-60}", while
  the tick's own kill window is `FACTORY_TICK_TIMEOUT` to TERM plus
  `FACTORY_TICK_KILL_AFTER` (default 60) to SIGKILL -- so the sweep is licensed exactly
  when the deadline passes, and it is SAFE exactly because `FACTORY_CLAIM_SLACK >=
  FACTORY_TICK_KILL_AFTER` puts that moment no earlier than the last way the writer can
  still be alive; the equality of the two defaults is load-bearing, and a knob that
  cuts the slack below the grace makes the guard declare a tree free over a tick
  systemd is still trying to stop. Above that window sits the real cgroup belt,
  5460 s > 2760 s, which is why the belt never reopens a swept claim: it fires after
  every death `timeout(1)` can deliver. Two legs pin the two inequalities --
  `factory/selftest.sh:30132` "claim_slack_covers_kill_grace() {" and
  `factory/selftest.sh:30155` "claim_belt_clears_tick_ceiling() {" -- reading shipped
  defaults and the rendered unit, never a literal, each with the control that plants
  one knob (slack 30 under grace 60; a belt rendered 3600 s below the budget) and must
  turn exactly its leg. The prose this corrects: the Effect sentence above, the Why
  line `H-0340` bounds the deadline by, the two comments in the claim family of the
  suite, the docs sentence that called the invented ceiling "the shipped" one, and the
  `common.sh` header comment. What this entry does NOT touch: `H-0329`'s title and
  question and the #418 fixture comment carry the same misnomer for the 16 Nov
  activation, but that activation's own journal row -- transcribed verbatim into that
  fixture -- says `start operation timed out. Terminating.`, which is the start
  deadline, and those records are #418's, merged on its own ref; a supervisor that
  wants the name gone there should dispatch it with the fixture as the subject.
- Checkpoint: ac4ea69edcfcef7e74e4bb1cefb198061fd40cb4
- Effect: five prose corrections, all line-count-neutral -- the docs claim-section
  passage included, which now states the deadline against `timeout(1)` and
  `TimeoutStartSec` with this entry named, and moves no pointer under it;
  `H-0340`'s Effect loses its false installer claim and says the
  claim plainly was wrong, pointing here. The suite grows four legs and three helpers
  at `factory/selftest.sh:30132` "claim_slack_covers_kill_grace() {",
  `factory/selftest.sh:30155` "claim_belt_clears_tick_ceiling() {" and the control
  wrapper `factory/selftest.sh:30181` "claim_control_refused() {", plus the re-armed
  generator render the belt legs read. Live unit read back after these lines were
  written: `TimeoutStartSec=5460`, `TimeoutStopSec=60`, no `RuntimeMaxSec` row; the
  probe box rendered 5460 shipped and 1800 under the planted STOP, and the four legs
  answered ok against both. `make verify` is quoted with its exit status in the
  pull-request body from the run that ships these bytes, never here.
- What lost, as measured: five commits become seven on a branch that already shipped
  the prose being corrected, and the log grows an entry to say a sentence was wrong
  rather than silently editing the sentence -- the trade `DECISIONS.md` exists to make;
  the slack leg pins the DEFAULTS, so an operator who exports `FACTORY_CLAIM_SLACK=10`
  still walks past both inequalities at runtime -- the belt legs read the rendered
  unit, which does take live env, but nothing in the tree refuses a hostile knob pair,
  same standing exposure as every other knob here; and the equality slack==grace==60
  is pinned as `>=`, so a future that raises the grace alone fails the leg loudly
  rather than sweeping silently -- the loudness is the purchase, and it costs whoever
  raises the grace a knob edit in the same commit.

## H-0342 · An idle check aimed at the wrong systemd manager answered `inactive`/`dead` at exit 0 while a pass stood `activating`: the new guard reads `LoadState` first and refuses to call `not-found` idle, and no single signal may answer the question alone

- Question: what may an idle check of the factory unit answer when the properties it reads came
  from a manager that has never loaded the unit -- and which signals are allowed to say `idle`?
  Measured 16 Nov at 11:14:56Z, inside an activation with `MainPID=3224807` and a live `git fetch`
  child: `systemctl show parental-lockout-factory.service -p ActiveState -p SubState` against the
  SYSTEM manager returned `ActiveState=inactive SubState=dead` at exit 0, while `systemctl --user`
  on the same unit returned `LoadState=loaded`, `ActiveState=activating`, `SubState=start`. The
  lying pair is the precondition this page's recipes act on -- fast-forward `main`, edit
  `factory/*.sh`, remove a worktree -- and the unit lives only in the user manager
  (`FragmentPath=` under `~/.config/systemd/user/`).
- Options: **(a)** document the `--user` scope as convention and leave the property read thin --
  cheapest, and it leaves the lie available to whoever types the obvious command, which is the
  command the failing shape *is* | **(b)** a guard function that reads `LoadState` before any
  verdict, refuses `not-found`, `masked` and `failed` as `unknown` at rc 2 (never 0), and grants
  `idle` only when three signals agree: the user manager's keyed properties, a non-blocking
  `flock` on the run lock, and a pass-shaped process-table entry -- with the journal deliberately
  excluded because #380 measured that a lock-refused start exits 7 with a stderr sentence and no
  journal line, so `END rc=` with nothing after it can sit beside an armed queue and a missing
  `END` beside a pass that only failed to speak | **(c)** option (b) and additionally route the
  `--status` readout's `live:` half through the same refusal.
- Chose: **(b)** a guard function that reads `LoadState` before any verdict, refuses `not-found`,
  `masked` and `failed` as `unknown` at rc 2 (never 0), and grants `idle` only when three signals
  agree: the user manager's keyed properties, a non-blocking `flock` on the run lock, and a
  pass-shaped process-table entry -- with the journal deliberately excluded because #380 measured
  that a lock-refused start exits 7 with a stderr sentence and no journal line, so `END rc=` with
  nothing after it can sit beside an armed queue and a missing `END` beside a pass that only
  failed to speak
- Why: each signal misses what another sees, and the measured failure is invisible to any one of
  them. The unit properties lie through the wrong manager (the receipt above) and see nothing of a
  hand-started `bash factory/factory.sh` where no unit is installed; the lock cannot be answered
  by the wrong manager because it is path-shaped, but it arms only after the self-report hoist
  runs (H-0191), so the forked-but-unlocked activation window is invisible to it; the process
  table sees that window, and a runner-shaped argv0 is what keeps a `tail -f factory/factory.sh`
  -- a person reading the file -- from being called a pass. `LoadState` is what `ActiveState`
  cannot be asked to mean: four of the five properties the `live:` readout already prints are
  identical for a healthy idle unit and a unit the manager never loaded.
- What each cost: (a) bought one paragraph and lost the whole defect class -- the ticket exists
  because a careful person typed the documented-obvious command; (c) was refused because `live:`
  is a display, not a check: the two-field hold reading (H-0118: `MainPID=0` beside
  `TasksCurrent=10`) needs properties the guard summarizes away, and a display that can print a
  verdict is a check a human will be tempted not to make, so the display keeps its fields and the
  check gets its own verb. The guard as shipped costs one more call sites discipline: an `idle`
  line is not a lock -- the timer can arm a new activation the instant after it prints, so a
  mutation of trunk still owes `factory_tree_claim_check` and a worktree still owes
  `factory_worktree_busy` -- and the property signal reads the local user manager only, so an
  idle answer says nothing about another host's installed service.
- Effect: `factory_unit_idle` ships at the foot of `factory/common.sh`; `docs/factory.md` carries
  the receipts block and the closing section, and the stop-the-timer recipe bullet that printed the
  old bare-property command now names the guard -- rewritten line-count-neutrally, because the
  file carries the cited range `949-977` and pointers at `928` and `958` that a shifted line
  would move; eleven legs pin it in `factory/selftest.sh`'s closing family -- the measured
  not-found shape refused rather than idled, its control (the identical `inactive`/`dead` pair
  under `LoadState=loaded` reads idle, so what separates the two legs is exactly the property a
  wrong manager cannot produce), a held lock outranking a dead-looking unit, a real
  `#!/usr/bin/env bash` pass process seen in procfs while the lock still reads free, its negative
  control (a live `tail -f` of the same path is a reader, not a pass), an unreachable bus and a
  `failed` unit and an unusable `pgrep` each landing `unknown`, and the missing-run-directory arm
  proved not to mkdir what it only reads. Every canned reply is written in reverse ask order,
  because `systemctl show` answers in its own order and a parser indexing lines must fail here
  rather than on a stranger's box. The journal mirror #380 measured stays open on its own terms;
  this entry closes no verb the ticket does not finish.
- Follow-up: the ticket's shape-guard leg (#423's "a wrong scope must be refused rather than
  reported idle") is pinned for the unit named by `factory_service_unit` through stubbed replies;
  nobody has yet run the guard against a second real manager on a box where both managers answer
  live -- this unit's session harness refused every `systemctl` invocation (`Permission denied:
  shell`), so the 16 Nov receipts on the ticket are the live evidence and the suite's stubs are
  the repeatable one. Say which is quoted whenever the shape is claimed.
- Checkpoint: 444ab00

## H-0343 · The post-merge close check reads REST and compares GraphQL, so all seven measured merges graded `CLOSE-CHECK-UNKNOWN` and no verdict arm ever printed: normalise once at the read boundary, or lowercase the four comparisons? · issue #424

- Question: `factory_close_read` is a REST read and REST answers `state` in lowercase --
  the helper's own comment said so from the first commit that shipped it,
  `factory/factory.sh:1064` "REST `state` a pull request carries is `closed`. The raw REST read" --
  yet the first-pass comparisons were written against GraphQL casing, and the
  suite planted its payloads in that same wrong casing, so every leg passed and
  nothing live could match. `#424` measured seven merge journal lines reading
  verbatim `CLOSE-CHECK-UNKNOWN pr:407 issue:345 read back state=closed, which
  is neither answer` (and the same shape for pr:395, 398, 400, 403, 408, 411)
  while `CLOSE-OPEN`, `CLOSE-LATE`, `CLOSE-UNTIMED` and `CLOSE-SETTLED` sat at
  zero rows across every journal on this box. Where does the casing get
  reconciled so a fifth consumer cannot reintroduce the split?
- Options: normalise once inside `factory_close_read` with `ascii_upcase` and re-plant the close-verb fixtures in the casing the API actually sends, sharpening two legs to refuse `CLOSE-CHECK-UNKNOWN` | leave the helper alone and lowercase the four `[ "$state" = ... ]` comparisons at the call sites | re-plant nothing and let UNKNOWN stay the only live answer
- Chose: normalise once inside `factory_close_read` with `ascii_upcase` and re-plant the close-verb fixtures in the casing the API actually sends, sharpening two legs to refuse `CLOSE-CHECK-UNKNOWN`
- Why: the third option is the defect restated. The second fixes today's four
  sites and leaves the contract -- which boundary answers which casing -- unwritten
  for the next one, and this branch found a second instance of exactly that kind
  within sixty lines of the first (`H-0344` decides it); the arm vocabulary this
  file journals is uppercase (`CLOSE-OPEN`, `CLOSE-LATE`), so a helper that hands
  out what the vocabulary says costs every later reader zero mapping, and
  `factory/factory.sh:1077` "normalise once at the boundary" puts the repair where
  a consumer cannot be written wrong. The fixtures are the load-bearing half:
  `factory/selftest.sh:23925` "States carry REST's lowercase" records the
  byte shape the live read returns, so each re-planted leg is now the control
  `#424` says was never possible -- planted lowercase `closed` inside the window
  grades silent, and through the re-probe
  `factory/selftest.sh:24079` "CLOSE-SETTLED pr:85 issue:10" must print while
  `factory/factory.sh:1168` "state=$state, which is neither answer" must not. The red control
  was run before the repair, outside the tree: the shipped bytes over the
  journal's own plant (`{"state":"closed","closed_at":"2026-11-16T13:42:57Z"}`,
  merged_at the same second) printed the UNKNOWN line; after, the same plant
  prints nothing, a +22623 s plant prints `CLOSE-LATE`, and an open plant
  prints `CLOSE-OPEN` past the re-probe -- three arms that had never been
  observable, made observable by the same one-line change.
- Checkpoint: bef74030db5743566000412217b03a700cc442ab
- Effect: `factory/factory.sh` line 790 upcases the state at the boundary and
  line 779 now records that the payload was later proved live rather than
  claiming "not by a live read"; sixteen close-verb plants in
  `factory/selftest.sh` carry lowercase `open`/`closed` (the `issues_95`/`issues_96`
  `MERGED` plants stay -- they are the neither-answer anomaly by design, and the
  `cdec` family's uppercase plants stay too, because those stand in for
  `gh issue view`, whose GraphQL projection genuinely answers `CLOSED`); the
  CLOSE-OPEN and re-probe-SETTLED legs each gained a not-UNKNOWN clause. Both
  files are line-count-neutral (2416 and 28662 before and after), so no decision
  pointer moved.
- What lost, as measured: the suite can no longer show what a GraphQL-cased
  payload does to the helper, because no close-verb leg plants uppercase any
  more -- `ascii_upcase` accepts both casings, but only the live one is pinned;
  and the journal grows verdict lines that were previously unreachable by
  construction (`CLOSE-OPEN` notes land on tickets for the first time), which
  `#334`'s size discipline accepts because each such line is a finding, the
  healthy path staying silent. `POINTER_DEBT` is quoted from the gate in the
  pull-request body, not here -- prose is never re-run.

## H-0344 · The merge verdict's second signal compares a REST read against `MERGED`, a value the REST `pulls/.state` field has never answered: drop the dead belt, re-aim it at `merged_at`, or lowercase it to `closed`? · issue #424

- Question: `H-0343` normalised the close check's state at its boundary, and this
  file carries the same mistake sixty lines earlier: as read on 20 Nov the belt
  was `[ "$merged" != "true" ] && [ "$state_now" != "MERGED" ]`, where
  `state_now` is `api_get "pulls/$pr" '.state'` -- and REST answers `open` or
  `closed` for a pull request, never `MERGED`; that is the same fact
  `factory/factory.sh:1064` "REST `state` a pull request carries is `closed`. The raw REST read"
  records, and `#424`'s blast radius item 4 names it a belt that is always true.
  Every MERGED journal line on this box prints `merged_field=true` and
  `MERGE-FAILED` appears nowhere in `supervisor.log`, so no merge was ever
  graded by the dead clause and none ever will be. What should the second
  signal become -- or should there be one at all?
- Options: drop the dead clause and keep `state_now` as the diagnostic the MERGE-FAILED line prints | re-aim the belt at a second read of `merged_at` | lowercase the comparison to `closed`
- Chose: drop the dead clause and keep `state_now` as the diagnostic the MERGE-FAILED line prints
- Why: lowercasing to `closed` trades a dead belt for a wrong one: a pull
  closed WITHOUT merging is exactly the failure the arm exists to print, and
  `state=closed, merged=false` would silence it. Re-aiming at `merged_at` looks
  like the honest second signal but inverts the failure mode: `api_get` hands
  back its default, the non-empty string `UNKNOWN`, whenever the read itself
  fails, so a pull whose merge state cannot be read at all would pass the belt
  silently -- a phantom success of the `#1180` shape, and the tie-break that
  refuses rather than proceeds on a missing input selects against it. Dropping
  the clause changes no measured behaviour (the clause never fired) and keeps
  `if [ "$merged" != "true" ]; then` refusing on `merged=unknown`, while the
  journal line still prints `state=$state_now`, which tells a reader whether the
  pull they failed to merge is still `open` or was closed under them.
- Checkpoint: 25b00661a1b5a56ee451a112ae4035b917e6acd1
- Effect: one line, `factory/factory.sh:900` "state_now below is diagnostic only", line-count-neutral; the
  MERGE-FAILED arm, its log text, and the `MERGED` arms are untouched. A
  genuinely working second signal -- retrying `.merged` once before refusing --
  is NOT delivered here and is not claimed; this entry only stops the arm from
  pretending it has one.
- What lost, as measured: the nominal protection against a false `MERGE-FAILED`
  when a merge landed but `.merged` misreads is gone -- it never existed, since
  the value compared could not occur, and the exposure (a skipped ledger clear
  and worktree removal, the `#221` shape) predates this change unchanged; the
  second-option belt, had it been taken, would have bought that same protection
  with a silent-success door, and this entry is the record of paying the known
  exposure instead.

## H-0345 · Four pushes to one branch queued four ~12-minute CI passes and GitHub cancels nothing on its own: a per-pull-request concurrency group replaces the run nobody will read, or a cheaper group that also cancels trunk

- Question: what bounds the volume of CI runs on a branch that takes four base syncs, when the
  trigger itself must stay unfiltered? Measured on PR #401 on 2026-11-16: four pushes to
  `issue-334` started four runs of ~12 min over four legs, none cancelled anything, and three of
  them were still running heads no reviewer could ever be shown at 15:09Z, when all three were
  cancelled by hand. There is no repository or organisation setting that does this, so the only
  lever is the `concurrency:` key this workflow file did not have.
- Options: **(a)** `concurrency:` grouped per pull request with `cancel-in-progress` true only for a
  `pull_request` event -- group `ci-<PR number>`, and `ci-<run_id>` for anything that has no PR
  number | **(b)** group on `github.ref` and let `cancel-in-progress: true` stand unconditionally --
  one line shorter to read | **(c)** a group with no `cancel-in-progress`, which queues a superseded
  run instead of stopping it | **(d)** no group, and cut the volume at the trigger with
  `on.pull_request.types` so a push-triggered event that carries no new head starts nothing |
  **(e)** option (a) and additionally a never-cancelling group on `release.yml`, so two tags cannot
  publish at once.
- Chose: **(a)** `concurrency:` grouped per pull request with `cancel-in-progress` true only for a
  `pull_request` event -- group `ci-<PR number>`, and `ci-<run_id>` for anything that has no PR
  number
- Why: tie-break 3 decides the shape of the key. An event the expression cannot read as a pull
  request must not end up inside another run's group, so the fallback is `run_id` -- a group of one,
  which fails toward *not cancelling* -- and that is the same direction the unfiltered
  `pull_request:` trigger below it was chosen for: a volume optimization never gets to decide that a
  check did not run. Keying by PR number is also what keeps stacked PRs apart, which is the property
  #85 bought with that comment, and the cancellation cannot erase a completed run: a stopped run is
  an in-flight run of a head that no longer exists, and the review that would have read it was
  already spent by the push that superseded it. Tie-break 6: `concurrency` is GitHub's own spelling
  of this and no other mechanism in this repository (not `factory.sh`, not the supervisor) can reach
  a queued runner.
- What each cost: (b) is the cheapest to write and puts `main`'s own run inside the group -- a trunk
  verdict is what the supervisor merges against and what the next dispatch reads, so that saving
  comes out of the one consumer that cannot afford a missing verdict. (c) buys a queue label and
  nothing else: the four runs of 2026-11-16 finish green on dead SHAs exactly as they did, which is
  the placebo the ticket's null variant exists to catch. (d) aimed at the wrong axis -- all four of
  those runs were `synchronize` events, so filtering event types cancels none of them, and it
  reopens the trigger whose comment is the record of what narrowing it cost. (e) serializes
  publishing to solve a race nobody measured, against a workflow whose only input is a tag; #426
  names publishing as the thing not to disturb and `release.yml` still carries no key. What (a)
  itself costs, stated because it is not free: a superseded head now shows `cancelled` where it used
  to show a green nobody could use; cancellation is cooperative, so the runner is not released
  instantly and the saving is bounded by the gap between pushes rather than by the run's length; and
  nobody has totalled the runner-minutes saved -- #426's own blast-radius paragraph says nothing
  reports them, and this entry does not invent the number.
- Effect: `concurrency:` ships under `name:` -- `2adea1ba:.github/workflows/ci.yml:18-20` "group: ci-${{ github.event.pull_request.number || github.run_id }}" is the key line, with `cancel-in-progress`
  true only for a `pull_request` event on the row below it, so a push to `main` and a
  `workflow_dispatch`ed debug run each land in a group of one and no later PR push stops them.
  `release.yml` is untouched. The 19 lines the block inserts moved four rows in this log that aim
  into that file and all four were re-aimed in the same commit -- H-0054's job range and its
  `.opencode/` comment line, H-0266's pinned-shellcheck line, H-0267's pinned-tz step -- each
  destination opened on the shipped bytes before its digit was written, and the census the gate
  prints still reads 583 owing an anchor with 0 refused, which this round neither raised nor paid
  down.
- Follow-up: the positive result is one `cancelled` row on a branch whose head carries the block,
  from two pushes inside a single run's duration; the receipts belong in the pull body, and the
  null reading has to stay on the table -- `b8b36f2` ("this pull request scheduled no run, so this
  commit exists to fire the event that does") is this repository's own record that an event can
  schedule nothing, so an absent run says nothing about the tree and is not a failed group either.
  Unmeasured here and owed to whoever next cares: how many runner-minutes a cancellation actually
  returns on this workflow, which depends on where in the fetch-heavy leg the stop lands. The two
  volume sources beside this one -- #425, where a tick that cannot read a green local verdict pushes
  and re-pushes -- keep their own tickets and are not closed by this key.
- Checkpoint: bf5c6cb
## H-0346 · The first base sync of `issue-424`: trunk moved four commits and both append tails collided again — eighteen digit-drift rows aimed each parent's own coordinates at the carried hazard pair, and the tail junction had to seat trunk's `H-0342` under this branch's `H-0343`/`H-0344`; where do the thirty-six tokens land once the re-headed file ships? · issue #424

- Question: what resolves a collision whose eighteen body rows are the SAME sentence holding
  each parent's `NEXT.md` coordinates, when the resolution itself re-shapes the file those
  coordinates point into — our head stays on top, trunk's head is demoted to a `## Record —`
  below it, and every line under the seam moves twice: `+51` by the demoted block, `-1` by this
  unit's head rewrite? Ours reads `536/539`, trunk reads `540/543`; the merged shape is neither.
- Options: take either parent's digits | re-aim by the shipped gate's own anchor refusals on the
  merged bytes, landing on the topmost Record copy | splice one side's whole log or whole head
  | rebase or force-push
- Chose: re-aim by the shipped gate's own anchor refusals on the merged bytes, landing on the topmost Record copy
- Why: either parent's digits are a prophecy about a tree that will not ship: `536/539` was true
  of this branch's pre-merge head, `540/543` of trunk's, and the merged stack moved again under
  both. The gate reads the tree, so its refusals — not arithmetic — named the landing, twice:
  the first pass aimed `587/590` from the splice alone, and this unit's own head edit (item 1
  re-headed 4 rows to 3, disclosed in `Effect:`) moved the pair once more until the refusals
  printed `586/589`, the newest Record copy by position — rows `088826b3:NEXT.md:723` "RED on its own shell." and
  `088826b3:NEXT.md:720` "quoted from it must name its clock". Taking one side's
  whole log deletes entries the other parent paid for; rebase and force-push are not moves a
  unit has here, and this repository cannot survive them (squash and rebase merge are both off,
  so every merge is permanent history). Tie-break 4 (fewest files): the splice cuts only the two
  collided files; tie-break 6: the two-blob union is the convention `H-0334`, `H-0337`, `H-0338`
  and `H-0339` all used for this family.
- Checkpoint: 1a0bee61a75cd7368b995f8d87c418965bc1b456
- Effect: measured on the bytes this entry ships. `factory/DECISIONS.md` 18052 lines after
  this entry lands (18003 before), junction
  unioned ascending (`H-0342` seated before `H-0343`/`H-0344` by heading, not by alignment);
  digit-folded both-parents multiset census: ours 17075 non-blank rows 0 absent, trunk 17051 0
  absent. `NEXT.md` 4501 lines: trunk 3953 misses exactly one row, the
  `# NEXT — issue-423` head line whose demotion to `## Record —` IS this resolution's named
  rewrite; ours 3948 misses exactly five — the superseded `State at push:` row and the four
  owed-item-1 rows this merge re-headed to three, a rewrite this entry signs, not a deletion. The auto-merged files were censused too, because git's silence is not a verdict:
  `docs/factory.md` misses 5 rows against ours — base-shape lines this branch never touched
  since the merge-base, replaced by trunk's guard-named recipe rewrite — and `factory/selftest.sh`
  misses 21 rows against trunk — exactly the uppercase close-verb plants this branch rewrote
  21-for-21 in `H-0343`; `factory/common.sh` 0/0. Thirty-six tokens re-aimed to rows
  `088826b3:NEXT.md:723` "RED on its own shell." and `088826b3:NEXT.md:720` "quoted from it must name its clock";
  `python3 scripts/check-decisions.py` rc 0, 415 entries, 583 debt unmoved, 0 refused;
  `bash scripts/check-next-md.sh` OK; `bash -n` clean on all three harness scripts; the
  `make verify` verdict is quoted in the pull-request body, never here (#1180).
- What lost, as measured: nothing from either parent's log rows. Retired: trunk's `540/543`
  digits (true only of a shape this merge does not ship) and this branch's `536/539` likewise.
  Disclosed slips: the head rewrite was first written 3 rows to 5, which moved the pair by two
  and earned 36 fresh refusals before the re-aim — the census and gate caught it, no shipped
  row lost. The census caught this entry's own first `Effect:` draft too — an `ours 0 absent`
  stale against the head rewrite that caused the move — amended into the shipped text before
  the push. Disclosed further: this push spends the `APPROVED` read taken at `45011c5` — the #269/`H-0010` class —
  and nobody has been re-asked: the ask is the supervisor's poke, not this unit's.

## H-0347 · DECISION-ID-UNEARNED judges only what the tick could have done

- Question: when a heading is new against trunk and carries no journalled allocation, what may the
  end-of-tick pass say about it, given that for entries older than the journalling itself the journal
  cannot hold an allocation line whether or not the allocator ran?
- Options: baseline the pre-feature set once as its own journal event enumerating every heading
  new-against-trunk at the journalling's own commit (`148a7e8`, 15 Nov 08:18) — the ticket's
  spelling; costs: a per-id arrival judgement built on `git log -S'## <id>'`, which #427 measured
  answers nothing for `H-0219` that `64c6580` plainly contains, so a 400-row baseline would rest on
  a pickaxe already proven blind to merge-introduced content | judge only what the tick could have
  done: inventory the tree's headings at `TICK-START`, carry option 3's two words, and report
  UNEARNED only for ids that appear during the tick; costs: one file per unit under the run
  directory, and the pass goes silent about ids no tick introduced | one read, two words
  (UNEARNED / UNJOURNALABLE), no snapshot; costs: choosing the word still needs an age or a
  pickaxe, i.e. option 1's archaeology by another name | change nothing and let operators learn to
  ignore the line; costs: #345's signal, bought with the `D-0058` collision, dies of noise — five
  lines on the first tick that ran it, seventeen more queued on eight of nine open branches
- Chose: judge only what the tick could have done: inventory the tree's headings at `TICK-START`,
  carry option 3's two words, and report UNEARNED only for ids that appear during the tick; costs:
  one file per unit under the run directory, and the pass goes silent about ids no tick introduced
- Why: the chosen shape, in mechanics: `factory_decision_provenance_snapshot` writes the heading
  inventory at `TICK-START` and journals `DECISION-ID-BASELINE n=…`; the end-of-tick pass splits the
  new-against-trunk set into headings the branch already carried — one counted
  `DECISION-ID-UNJOURNALABLE n … ids=…` line per unit per log, deduped under its own ledger key — and
  ids the unit itself introduced, which keep the `DECISION-ID-UNEARNED` line with
  `baseline=tick-start|none` on it. Tie-break 3 decides it — the pass refuses rather than proceeds
  on a missing input, because the
  failure being fixed was precisely an absent read being read as a verdict: an empty earned-set was
  answering "nobody earned these" when it could only mean "nothing could have". Every id is then
  judged exactly once, at the end of the tick that introduced it, which is the only instant its
  allocation can be in the journal; a tick killed before its own end-of-tick read is covered by the
  allocator's `PENDING` line, not here, and the entry says so rather than pretending otherwise.
  Keeping both words is what makes the exemption auditable instead of a silent branch in the loop,
  and keeping the backlog off `unearned-reported` is what stops seventeen inherited ids spending each
  real claim's single report. Tie-break 4: two harness files plus the legs, no new knob, nothing
  outside `factory/` touched. Tie-break 6: the ledger stays one line per fact and the list goes in a
  file, following the claim directory's precedent under the run directory.
- Checkpoint: 416388edc3fc4f6ef354f8fdc05b476f15c0545a
- Effect: measured on the bytes this entry ships. Three new legs — `inherited is not unearned` (the
  control #427 asked for: a heading committed before the tick began must NOT read UNEARNED, beside the
  mid-tick id that must), `each word dedupes alone`, and the baseline event assertion inside the
  first; the six pre-#427 legs in the same section were left untouched on purpose, because with no
  baseline file they are the only thing that exercises the `baseline=none` arm. `bash -n` clean on
  `factory/common.sh`, `factory/factory.sh` and `factory/selftest.sh`;
  `python3 scripts/check-decisions.py` and `bash scripts/check-next-md.sh` verdicts, and the
  `make verify` verdict, are quoted in the pull-request body, never here (#1180).
- Review repair, measured 20 Nov before being written: the first push's body and `NEXT.md` claimed
  the refused citations were "PRE-EXISTING on trunk" — the reviewer's control and my own re-run
  agree the base `401dbdc` answers `check-decisions.py` rc 0 with 0 refused, so all 250 refusals at
  that head were this branch's insertions. The selftest drift was reshaped away (stray blank line
  at 18409 removed, tally comment re-seated below the new legs, diff vs trunk one tail hunk), and
  the remaining rows were re-aimed by the shipped gate's own refusals. Shellcheck's two findings
  were both branch-introduced; SC2100 anchored on the bare `baseline=tick-start` assignment —
  shellcheck reads the dash as subtraction, and an `if` wrapper does NOT dodge it (measured on
  0.10.0: still reported inside `if`; the quoted value is what silenced it). The snapshot guard
  became `[ -s "$snap" ]`, not `-r`: every git read in `factory_decision_headings` is `|| true`, so
  a zero-byte snapshot is a failed inventory and must answer `none`, not `tick-start`.
- What lost: the check no longer flags an id introduced by a tick that died before its own end-of-tick
  read — it lands in the next unit's baseline and is never judged by this pass. Accepted: that id was
  in the tree while the dead tick ran, so the dead tick's own pass was the one that could have spoken,
  and the allocator's `PENDING` line is what protects the next unit from it. Not delivered here, and
  still open on #427: the exemption's other half — `earned` exempts an id outright, so the one id the
  journal has ever journalled, `H-0219`, is also the one id that cannot be flagged when re-issued, and
  whether the allocator's union contains the calling branch's own log under a dispatch is unanswered.

## H-0348 · The suite's append tail is the largest measured conflict artifact in the repository: phase 1 seats a leg-file runner, or the split is done in one pass, or the collision is merged silently

- Question: what shape removes the shared append tail from `factory/selftest.sh` without invalidating a
  single open branch? Measured on #428's table at `6ca61c3`: the file held 18,450 lines touched by 147
  trunk commits, and 3 of 8 open branches conflicted on it, each carrying a 67–197-line appended tail
  rather than a line; one merge resolution has already dropped a unit's hand-off once on the same defect
  at one-fifth the size (#337, recorded in `NEXT.md` since). The suite cannot keep two append targets
  forever, and the falsification the ticket demanded — two appended monolith tails must still CONFLICT —
  had never been executed anywhere before this unit ran it on a throwaway fixture on 20 Nov.
- Options: **(a)** phase 1 lands a runner at the end of the monolith body that sources
  `factory/selftest.d/*.sh` at maxdepth one in `LC_ALL=C` byte order, the first leg family ships as a
  file containing the falsification as its own first leg, every inline leg stays where it is, and
  `NEXT.md` stays one gated file until its own gate can read a directory | **(b)** the same runner and
  every leg moved into files in one pass — the cleanest end state | **(c)** the runner alone, with the
  witness leg deferred to phase 2 so phase 1 touches nothing but the tail | **(d)** phase 1 and the
  `NEXT.d/` hand-off directory together, the gate following later | **(e)** a `merge=union` driver on
  the monolith so two appends merge green
- Chose: **(a)** phase 1 lands a runner at the end of the monolith body that sources
  `factory/selftest.d/*.sh` at maxdepth one in `LC_ALL=C` byte order, the first leg family ships as a
  file containing the falsification as its own first leg, every inline leg stays where it is, and
  `NEXT.md` stays one gated file until its own gate can read a directory
- Why: tie-break 1 (do not destroy in-flight work) kills (b): #381's table measured 437 lines of legs
  appended on three open branches, and every one of them would rebase over a rewritten monolith. (e) is
  #381's own rejected answer — a silent union of two intentions is exactly the swallow #337 measured,
  and (a) keeps the same-name collision a visible `add/add`, now pinned by a leg so the driver cannot
  arrive quietly. (d) would ship a home without its gate: a claim written where `scripts/check-next-md.sh`
  does not read is the #337 defect re-imported, so the hand-off split waits for its gate in the same
  commit that gets its reader. (c) fails H-0189's measured class — an enforcement nobody has exercised:
  a discovery loop with zero files in it has never sourced anything, and the contract (byte order,
  `*.sh`, maxdepth one, silent-and-green empties) would be prose before it was pinned. The witness lands
  with the mechanism it witnesses, and it carries the falsification the ticket asked for, so the premise
  stays executable: the leg asserts two real appended tails answer `CONFLICT (content)` — measured rc=1
  on 20 Nov — and if that ever goes green the leg goes red and says the premise is dead. Ordering is the
  filename under `LC_ALL=C`, which is why the numbering is padded and why the leg extracts the shipped
  loop by text rather than transcribing it: `factory/selftest.sh:30484` "source every leg file, sorted; silent and green"
  is what the loop must stay, read from the file that ships it.
  The checkpoint `bd7d309` is empty because the decision preceded its first edit, per H-0245.
- What each cost: (b) buys one clean tree at the price of every open branch and every phase-2 batch's
  green-before-next discipline in one commit. (c) keeps phase 1 minimal and leaves the new loop's
  discovery pinned only by code that does not exist yet. (d) makes today's claims ungated. (e) restores
  the silent swallow. (a)'s cost is a suite living in two places for a stretch: the inline body and the
  directory lint differently (a sourced file must name its inherited variables for the standalone
  `scripts/check-shell.sh:118` "git ls-files -z '*.sh' 'deploy/packaging/deb/*'" pass), and the self-reading
  legs keep scanning the monolith until they move — which is why the witness also runs
  `pos_unconfigured_repos` over every file in the directory: `2adea1ba:scripts/check-scripts.py:408` "def shell_files():"
  walks `factory/` recursively for the shape gate and `check-shell.sh` takes the tracked `*.sh` set, so
  the new files enter every gate silently, and only this leg says the identity scan sees them too.
- Checkpoint: bd7d309
- Effect: `factory/selftest.sh` gains `run_selftest_d_legs` between the last inline leg and the tally,
  above every line the logs cite in that file — `--citations factory/selftest.sh` re-run after the edit
  names every pointer still live on the edited tree — and
  `factory/selftest.d/000-split-merge-clean.sh` "shellcheck shell=bash" is the first file it sources:
  eight legs, the fixture's null variants, the falsification, the clean-merge repair sentence, the kept
  `add/add` hazard, the extracted-loop ordering pins, the real-merge end-to-end, and the identity-scan
  coverage of the directory. The skill page gains the new-leg procedure at EOF, below its highest cited
  line; `NEXT.md` swapped its head line-for-line and rode the demoted head to the foot so the 40
  hazard-pair pointers into that ledger stayed live — `--citations NEXT.md` names zero problems on
  the tree that ships this entry. the full suite `bash factory/selftest.sh` in the sanitized env #482 demands answered 964 passed, 0 failed, rc 0 on 20 Nov, with all eight new legs green inside it; the standalone smoke that sources the file against a copied `pos_unconfigured_repos` answered 8 passed 0 failed; `check-shell` rc 1 over 34 scripts at `45154ca`, re-measured on the clean pushed tree 20 Nov -- the rc 0 this entry first printed here was run over 33 scripts, the pre-leg tree, and could not have seen the leg file, a miss the #494 review measured independently; the six findings were fixed the same day (4 SC1091 disables with the runtime-fixture reason at the call sites, 2 SC2015 arms rewritten De Morgan), and the corrected step answers `check-shell: 0.10.0 over 34 scripts` rc 0 at `ba92d75`, the full suite still `964 passed, 0 failed` there, `check-scripts.py` rc 0 over 29 shell scripts, `check-next-md` rc 0, and `--citations` names zero problems on both edited files `POINTER_DEBT` stays 583: every coordinate this
  entry writes carries its fragment on its own physical line, and none aims at a line any later append
  of this unit can slide.

## H-0349 · GitHub's mergeability read answered `UNKNOWN` and the queue read it as "not conflicting": a new quiet class, a clock per wait, and a notice that may only name who the live read names · issue #430

- Question: what may the queue say about a pull request whose `mergeable` and `mergeStateStatus`
  are both `UNKNOWN` — GitHub's spelling of *not computed yet* — when the shipped fallthrough sent
  such a row into the review arms and the one human-facing surface aged a shared clock into a
  comment telling a maintainer their decision was missing on a pull request with no review request
  outstanding?
- Options: a vacuous mergeability read becomes its own quiet wait class, `mergeability_pending`,
  classified ahead of the checks and review arms; the wait clock resets when the class changes; and
  a notice, when it ages, reads `/requested_reviewers` at the moment it writes and names either the
  requester it finds or plainly no person at all — costs: one more class in both classifiers, the
  dispatcher's wait list and the guide's table must stay in step, and a row whose checks concluded
  red under a vacuous read waits one more re-read before a tick goes | keep one `stuck-since` per
  unit across every class and only reword the comment — costs: the comment's own sentence
  "watched this since <stamp> in <class>" keeps quoting a stamp taken during a different wait, so
  the lie survives in the one place a human reads | raise `FACTORY_ESCALATE_AFTER` — costs: every
  genuinely stalled pull request waits longer behind a silence nobody complained about, and the
  misattributed notice is only postponed | read `UNKNOWN` as `CONFLICTING` and let a tick
  re-derive — costs: a 2700s ceiling dispatched at a row GitHub resolves on its own within minutes,
  and a conflict arm that may merge `main` into a tree that was never in conflict
- Chose: a vacuous mergeability read becomes its own quiet wait class, `mergeability_pending`,
  classified ahead of the checks and review arms; the wait clock resets when the class changes; and
  a notice, when it ages, reads `/requested_reviewers` at the moment it writes and names either the
  requester it finds or plainly no person at all — costs: one more class in both classifiers, the
  dispatcher's wait list and the guide's table must stay in step, and a row whose checks concluded
  red under a vacuous read waits one more re-read before a tick goes
- Why: the read is the queue's most load-bearing field and the least honest answer it can get.
  `UNKNOWN` is a fact about the API's computation, not the branch, so the classifier says exactly
  that in the row's detail and stops — the row stays visible and waits, and because the class is
  not in `workable` no tick can be dispatched at it and the dispatcher's wait arm carries it under
  the existing throttle and daily notice, which is where the comment defect lives. The clock is the
  other half of the measured failure: one `stuck-since` across several distinct waits compounded
  their ages, and the notice posted under the newest class quoted the first wait's stamp —
  `mergeability_pending` while GitHub computes, then `awaiting_review` when the verdict lands, is
  not one wait but two, and the comment is a sentence about one. The reset also clears
  `last-notice`, and the new stamp is computed at the reset and passed down rather than re-read,
  because a dry run no-ops every ledger write: a re-read would rehearse a notice the real pass
  would never post. The evidence line is the ticket's third rule made mechanical: the sentence
  about a person may only name a person the live read actually finds holding a request, which is
  why the notice is asserted in the legs for its words and not only for existing. Tie-break 4: no
  new knob, the class rides the machinery every other wait uses, and the change is two classifiers,
  one dispatcher arm, the notice, and the guide. Tie-break 3: the vacuous read outranks even a
  concluded check failure — a row whose central field is absent gets no action at all, and its
  detail carries `checks fail` so the wait says what it is sitting on.
- Checkpoint: 38bbab3
- Effect: measured on the bytes this entry ships. Eleven legs in one new selftest section: the
  vacuous specimen classified with both fields named; `CONFLICTING` still conflict and a returned
  verdict still `awaiting_merge`; a red check under a vacuous read waits and says so; the quiet
  wait leg asserting journal-and-nothing, plus a mutant that drops the class from the wait list and
  must answer `UNKNOWN-CLASS`; the class-change reset staying quiet, plus a mutant with the reset
  disabled that must post the live bug from the same ledger; the aged same-class notice asserted for
  its quoted stamp, its read-detail, and its refusal to blame a maintainer the fixture does not
  name; the asked-team notice naming `team:workers` read live; and a mutant inverting the
  evidence read that must produce the wrong sentence at both ends. The classifier control that
  blinds the new arm answers `awaiting_merge` — the class the live comment was posted under. Full
  suite: 971 passed, 1 failed — the failure is `and nothing else does`, the `OPENCODE_CONFIG_CONTENT`
  environment leg, red identically at this branch's checkpoint commit with this branch's changes
  absent.
- What lost: a pull request whose checks concluded red under a vacuous mergeability read waits one
  more re-read before a tick goes — bounded by GitHub's own computation, minutes, and the row names
  the red it is sitting on. And the reset means a unit oscillating between two wait classes can
  never age a notice at all: an accepted silence, because the notice is a claim that one state has
  stalled, and a unit flapping between states is not stalling in any state. Not delivered here:
  `checks_pending` and `awaiting_review` still share nothing but the throttle, so a wait that
  changes class and comes back re-ages from zero each trip — a notice that never fires for a unit
  whose states alternate faster than the bound, which is the honest direction of the same reset.

## H-0350 · #494's base sync collides on all three append tails: the union seats them ascending with the runner behind trunk's fresh legs, and both parents' spent heads demote in place

- Question: how does this branch absorb `origin/main` `b195a5e` → `eef3210` (the #493 merge, carrying `H-0347` and three new legs at the suite's tail) when every append tail collided — one hunk each at `NEXT.md`'s head, the `factory/DECISIONS.md` tail junction, and the `factory/selftest.sh` tail before its tally — and the log's hazard-pair citations aim into this hand-off's own body, so a head edit that ships past this point moves forty pointers?
- Options: **(a)** take this branch's side of every hunk | **(b)** take trunk's side of every hunk | **(c)** union every hunk: the log's tail junction in ascending id order, trunk's legs inline in the suite tail with this branch's leg-file runner seated behind them before the tally, and `NEXT.md`'s head swapped line-for-line with both parents' heads demoted in place to `## Record —` and every body byte-kept | **(d)** the same union, but with this round's head prepended above `NEXT.md` (the rounds-3/4 demote-in-place shape) | **(e)** a `merge=union` driver on the monoliths so these tails never collide again
- Chose: **(c)** union every hunk: the log's tail junction in ascending id order, trunk's legs inline in the suite tail with this branch's leg-file runner seated behind them before the tally, and `NEXT.md`'s head swapped line-for-line with both parents' heads demoted in place to `## Record —` and every body byte-kept
- Why: (a) and (b) each retire content the other parent paid for — (a) deletes trunk's three baseline legs, `H-0347` and the `issue-427` hand-off; (b) deletes the leg-file runner, `H-0348` and the round-1 hand-off — and tie-break 3 refuses to proceed on a missing input whose loss the record has already measured once as an unmarked swallow (#337). The junction order is enforced, not chosen: `scripts/check-decisions.py`'s ascending-heading rule seats `H-0347` before `H-0348`, and the merged file answers `factory/DECISIONS.md:1408` "## H-0347 · DECISION-ID-UNEARNED judges only what the tick could have done" directly under `H-0346` with `factory/DECISIONS.md:1473` "## H-0348 · The suite's append tail is the largest measured conflict artifact" directly below it. Trunk's legs stay inline ahead of the runner because the block the runner ships with states its own contract: new legs arrive as files, in-flight branches keep appending to the old body until they merge, and the runner is the last block before the tally. (e) is #381's weighed-and-rejected answer — a silent union of two intentions — and this branch's first leg file pins the same-name collision as a visible `add/add` so no driver can arrive quietly. (d) moves trunk's sixty-seven-line head block above the hazard pair, drifting forty log pointers sixty-seven lines; (c) drifts them four — tie-break 4, fewest lines moved. Tie-break 6: the line-for-line head swap with the demoted head riding on this branch's own round-1 practice, written at this file's foot. Tie-breaks 1 and 2 are silent: no Go file and no config decode is in a merge whose changed paths are markdown and shell. Disclosed allocator slip, measured before this entry was written: the allocator answered `H-0350` on a `REFRESH 153s` read with no `PENDING` line, which means some ref already carries the id this branch held — the interrupted tick checkpointed `pre-H-0349` and `issue-430`'s pushed entry (commit `783666b`) took it — so this unit yields and follows `H-0297`'s precedent that an allocated-but-uncommitted id is invisible to the union; the checkpoint message keeps `H-0349` and this entry names why.
- Checkpoint: 3a91850
- Effect: measured on the bytes this entry ships. `NEXT.md`'s head region replaced 72 lines with 72, so only the uniform `+4` the gate's own refusals named moved the hazard pair: `2293e98:NEXT.md:771` "quoted from it must name its clock" and `2293e98:NEXT.md:774` "RED on its own shell." now answer inside the `issue-417` Record copy — the newest-Record landing the constraint rows name — and the forty re-aimed citations moved digits only. The runner block slid one hundred seven trunk lines plus one blank behind them and `H-0348`'s runner citation re-aimed by that much: `factory/selftest.sh:30484` "source every leg file, sorted; silent and green". Marker census of all three shapes answers 0 in all three files; `bash -n` is clean on `factory/selftest.sh`; the zero-deletion census (digit-folded multiset against both parent blobs) answers zero absent rows in both directions for `factory/DECISIONS.md` and `factory/selftest.sh`, and exactly one absent row per parent in `NEXT.md` — each the raw `# ` head line the demotion re-wrote, the spent head row this family's rounds disclose. `python3 scripts/check-decisions.py` reads rc 0 on this tree with `POINTER_DEBT` 583 unmoved — no anchor was traded away to buy the green. The suite tally and the `make verify` verdict are quoted in the pull-request body, never here (#1180).
- What lost: the id this unit was handed — the interrupted tick checkpointed `H-0349`, `issue-430` took it, this entry takes `H-0350` (measured 21 Nov before writing: `factory/next-decision-id.sh factory/DECISIONS.md` answered `H-0350`, `REFRESH 153s`, no `PENDING`). No content was traded: both sides' legs, entries and hand-off bodies ship. And the raw parent head lines are spent by their demotions, disclosed above.

## H-0351 · A row glues a commit token to a `(PR #N` reference and no gate opens either number: a rule resolves the commit and holds the pair to the commit's own message, or the pair keeps riding green gates

- Id: `bash factory/next-decision-id.sh --prefix H factory/DECISIONS.md` answered `H-0351` on two
  reads and journalled both: supervisor journal line 18054, `2026-11-21T03:00:44Z DECISION-ID H-0351
  unit=unclaimed:433 branch=issue-433 (allocator, factory/DECISIONS.md, REFRESH 205s union)`, and line
  18055, `2026-11-21T03:00:56Z DECISION-ID H-0351 unit=session:433-prov branch=issue-433 (allocator,
  factory/DECISIONS.md, REFRESH 217s union)` — both reads carried the allocator's own staleness
  warning (the union behind the number was 205s and 217s old against a 300s bound), which this entry
  records rather than absorbs. count_at was 340 `## H-` headings before this entry was appended.
- Question: a row of either log can glue a commit token to a pull-request reference — #433 measured
  it read `(PR #427, `H-0235`)` beside `cf00b44` for two review rounds on `issue-334`, every token
  false and each one command from checked at that head — and neither number is a `path:line`
  citation or a `Checkpoint:` field, so the gate read rc 0 and counted nothing that could fail. What
  should the gate do, and where is the boundary that lets a correction quote a false pair without
  being refused for quoting it?
- Options: classify `(PR #N)` as a citation kind in the existing machinery; costs: a pull-request
  number has no path to open and no row to anchor, and reclassifying these tokens would raise the
  counted `POINTER_DEBT`, which may only fall — the ticket names that cost itself
  | a separate rule over the raw text: a commit token GLUED to a `(<PR #` reference resolves through
  git and is held to the commit's own message — the merge subject naming one of the asserted numbers,
  or an asserted number appearing in the message, exactly the ticket's step 2 — and both git questions
  fail closed as `checkpoint_problems` already does; costs: the gate now asks git a second question
  per log, the glue must span a line-wrap or the wrapped half of the corpus hides, and a false claim
  phrased without the glue is out of the rule's reach by construction
  | count the pairs and print the number, the `Effect:`-tally shape #389 shipped; costs: the shipped
  row keeps lying, a count names no line, and `make verify` stays where #433 found it
  | adjudicate class 2 — a row's own row-number — in the same pass; costs: a row number has no
  external referent to open (this rule exists because a commit message IS an artefact a sync cannot
  rewrite), and #433 files that shape's design under `NEXT.md`'s row-level sibling, item 51 — refused
  before choosing
- Chose: a separate rule over the raw text: a commit token GLUED to a `(<PR #` reference resolves through
  git and is held to the commit's own message — the merge subject naming one of the asserted numbers,
  or an asserted number appearing in the message, exactly the ticket's step 2 — and both git questions
  fail closed as `checkpoint_problems` already does; costs: the gate now asks git a second question
  per log, the glue must span a line-wrap or the wrapped half of the corpus hides, and a false claim
  phrased without the glue is out of the rule's reach by construction
- Why: the mechanics, with the measurements that shaped each clause. The glue is whitespace-only but
  wraps: these logs reflow at ~110 columns, and the first matcher pinned to same-line glue let a
  wrapped pair through — the selftest row `pair-line-wrap` pins the fix. A bare (unbackticked) token
  needs boundaries on both sides so no word tail and no longer object name half-binds. A multi-number
  message, an asserted number like PR #432 beside `883b5e8` passes when ANY asserted number agrees —
  one landing named
  from two angles is what that spelling means, and requiring all of them would refuse `H-0241` for a
  style choice. A quotation binds nothing: `H-0237`'s own Correction bullet carries the false pair as
  quoted material, and a gate that refuses corrections gets corrected away — the row would be edited
  into a lie to quiet the gate, which is the failure #2694 prices. Both injectables are `None`
  fail-closed, the `checkpoint_problems` pattern, so the selftest asserts the refusal and the pass and
  both blind answers without git. The message reader keys on the token the row asserts, not the
  expanded name the object prints — an abbreviated lookup only finds its answer in request order,
  measured on this rule's first live run when a map keyed on the full name refused all fourteen
  shipped pairs "unreadable" at once. And the subcommand is the object question `the gate reads no
  branch refs` (#253) permits: the first live draft asked `git log --no-walk` and that leg refused
  it at this branch's first `make verify`, so the shipped reader parses `git cat-file --batch`
  records by size and returns the whole batch unreadable rather than guess past a stream that
  will not parse.
- Checkpoint: 468f80495cbca4e4813c037c3e5218e9c66c6175
- Effect: the rule, the row repair, and the corpus it had to leave true. The one genuinely mis-glued
  row in the tree (11533, `H-0213`) asserted `(PR #403 merged: ...)` beside the merge base token whose
  own landing is PR #402; measured before rewriting: `git rev-list --count 620bcb1..535e80c` answers 5,
  so "the PR #403 merge is one of the 5" is true, and `git show` answers both fresh headings
  (`H-0191`, `H-0208`) present in that landing and absent at the base, so the parenthetical's facts
  stand — the row now attaches them to what they describe and names the token's own PR. 63 anchored
  citations drifted when this script grew by ~230 lines, ALL of them this edit's doing: the base at
  `468f804` re-measured rc 0 with 0 drifted rows (stash, re-run, unstash — H-0347's review repaired
  exactly this claim made unmeasured, so it was measured here), and every row was re-aimed at the line
  the shipped rule's own refusal named. Four anchors matched several rows and each was disambiguated
  by reading the candidate rows and the citing sentence — `H-0271`'s constant pointer went to the
  `POINTER_DEBT` definition-comment row, not to the four prose copies of its fragment. Mutation
  probes against the real log, each restored byte-identically (md5 `18e223e2f5d63cbe44cd87ad673694db`
  both sides): restoring the false 11533 shape refuses rc 1 naming 11533; a dead token `deadbeef1`
  asserted as PR #99999 refuses as "not a commit in this repository"; the ticket's own specimen —
  `(PR #427, `H-0235`)` re-glued onto `cf00b44` at 12654 — refuses rc 1 naming 12654; the control
  restore reads rc 0. That closes the ticket's "no mutation probe has been run against a proposed
  check". Cost, measured as the whole-repo gate over both logs, three paired runs: 2.89–2.92 s with
  the rule against 2.78–2.81 s without, thirteen bound pairs and one resolver call plus one batched
  message read per log. `POINTER_DEBT` unmoved at 583 across the base run and the shipped run — this
  rule classifies nothing as a citation, so the ratchet never sees these tokens and cannot be raised
  by them. Twelve new selftest rows: seven must-refuse (the shipped drift, the dead object, a
  non-merge whose message lacks the number, the wrapped pair, both blind arms, the unreadable message)
  and five must-pass (agreement, the multi-number landing, the non-merge whose message carries the
  number, the unbound quotation, and a log with no pairs facing a blind git). The repair at 11533
  keeps the row's facts and un-glues its pair — the sha no longer sits on the parenthesis — and this
  entry cites its own specimen un-glued for the same reason a correction may quote one; the shipped
  log therefore binds thirteen pairs, all inherited. Gate, selftest and
  `make verify` verdicts on the bytes this ships are quoted in the pull-request body, never here
  (#1180).
- What lost: a false claim phrased WITHOUT the glue reads clean — "`cf00b44` — its landing is PR
  #427" is prose to this gate — because the glue is what makes a row assert a pair, and loosening it
  to any same-sentence `PR #N` would re-aim at whatever reference the sentence happens to contain,
  the within-the-sentence boundary `scan_citations` has refused since #318. A non-merge commit whose
  message mentions an asserted number in unrelated prose passes the second clause — that clause is
  the ticket's own step 2, and refusing it would refuse honest squash receipts. And class 2 — a row
  numbering itself — stays open with no gate, per the refused option (d): its coordinate has no
  artefact to open, and inventing one is item 51's decision, not this row's.
- Correction (`H-0355`, 21 Nov, on #498's review of `323ee8b`): two clauses of the `Why:` above are
  narrower than what they describe. "The glue is whitespace-only but wraps" calls `PROV_PAIR`'s window
  a line break; the pattern's glue is `\s*`, so a commit token at the foot of one paragraph and a
  `(PR #N` at the head of the next ARE a bound pair. Measured on the shipped corpus at this commit:
  thirteen bound pairs, zero of them bound across a blank line, so the window binds nothing today that
  this row did not intend and the repair is this sentence rather than a narrower regex, which would
  refuse nothing and buy nothing. And "the shipped reader parses `git cat-file --batch` records by size
  and returns the whole batch unreadable rather than guess past a stream that will not parse" described
  a reader whose size was wrong in a way this row could not see: the size is a BYTE count and the stream
  was char-decoded, so a true pair on a merge whose body carries an em dash answered "the provenance
  rule did not run" — `323ee8b:scripts/check-decisions.py:848` and `323ee8b:scripts/check-decisions.py:874`
  are the two lines that did it, and `H-0355` fixes it. Its arms are now pinned without git at
  `2adea1ba:scripts/check-decisions.py:840` "def parse_pair_batch(shas, raw):", which leaves the reader's one
  subprocess line unpinned; `H-0355`'s `What lost:` says so rather than this bullet. Nothing above is
  rewritten.

## H-0352 · #437 re-measured: the park is alive on trunk, so what is left of the ticket is the two sentences that still deny it

- Question: with H-0250 having replaced the name the park reads with one every repository is created
  with, and #313 having made `parked` a real class, which parts of #437's three-part proposed repair
  remain owed, and how does the residue land on a page 89 decision-log citations point at?
- Options: ship item 1 (an escalation-record column in `triage.sh`'s detail plus a prompt carry in
  `factory.sh`) and item 3's `--status` parked count as written; costs: two surfaces no reader reads
  since H-0250 -- a `parked` row starts no tick for a column to inform, and "the park has been dead
  for N days" is already a journal read (`PARKED` and `TRIAGE-STDERR` lines; measured 20 Nov: 134
  `PARKED` lines since H-0250 merged, and the pass in flight parks #334, #393 and #476) | close #437
  as satisfied by main and ship nothing; costs: `docs/factory.md` still carries, in the present tense,
  that the classifier "reads no label at all" and that the marker "is a signal for a person and
  nothing else" -- the live pass contradicts both (three `parked` rows emitted, and the supervisor's
  `parked` arm is a class that starts no tick), and that sentence is the false purpose #437's item 2
  asked to retire | re-aim the two stale sentences inside `docs/factory.md` with an edit that holds
  the page's line count and record items 1 and the `--status` count as retired by measurement beside
  this entry and in #437's close evidence; costs: nothing new ships, and a retired proposal is
  recoverable -- the reopen verb is named on the issue
- Chose: re-aim the two stale sentences inside `docs/factory.md` with an edit that holds the page's
  line count and record items 1 and the `--status` count as retired by measurement beside this entry
  and in #437's close evidence; costs: nothing new ships, and a retired proposal is recoverable --
  the reopen verb is named on the issue
- Why: the ticket's own finding is measured dead on `origin/main`, and that measurement is what
  decides -- a live `bash factory/triage.sh` parks #334, #393 and #476 under `question` and prints no
  missing-label sentence, `gh issue list --state open --label blocked` answers 0, and the parked arm
  in `factory/factory.sh` writes one journal line and dispatches nothing. The proposals that aimed at
  a live burn (a cheap dispatch for an escalated ticket; a count of parked rows) aim today at a queue
  that dispatches neither and journals the latter already, and shipping them anyway would reproduce
  the ticket's own pathology -- a unit spending its ceiling on a premise that is false. Tie-break 4
  then picks the one-file prose edit: no flag, no column, no leg, reversible by one `git revert`. The
  line-count condition is that page's own hazard (#373: a line added there moves citations below it):
  the census answers 89 pointers aimed at the page, none at either edited paragraph, so both edits
  replace equal line counts and no digit under the log moves. Tie-break 6: the surrounding page
  already repairs stale measurements by dating them and past-tensing them, and the replacement copies
  that form for the zero-count sentence and the #313 one.
- Checkpoint: adb4ab7233803c17991a339d91675b4f094e056f
- Effect: measured on the bytes this entry ships -- `docs/factory.md` stands at the same line count
  it held before the edits, `python3 scripts/check-decisions.py --citations docs/factory.md` answers
  the same 89 pointers with nothing newly refused, and the `make verify` verdict and the read-backs
  of #437 are quoted in the pull-request body, never here (#1180). One rewording cost is disclosed
  here because it was real: the first replacement dropped the whole clause `the unit is parked or
  released`, and the leg `esc_guide_agrees` reads that phrase as the guide half of the #272 pair --
  H-0141's own census records that such anchors break on a rewording by design. The shipped paragraph
  carries the clause again as the prohibition it is: what the marker forbids concluding about the
  unit is unchanged; what changed is what it states about the ticket.
- What lost: the replaced paragraphs carried two claims this entry retires without deleting the
  history they were measured in -- the grep the page quoted (`grep -c label factory/triage.sh`
  answered 0 on 12 Nov, and 39 on 20 Nov), and the blanket refusal of the word in the classifier
  H-0140 shipped, of which what survives is the window rule the replacement names. The retired items
  are recorded here rather than re-filed as tickets: a filed proposal whose premise is measured dead
  is exactly the re-dispatch cost #437 was filed against.

## H-0353 · #494 re-conflicts against a fourth trunk move: twenty digit-only hunks ride trunk's side, the tail junction interleaves H-0349 between our entries by id, and the census catches two swallows this unit authored before staging

- Question: how does this branch absorb `origin/main` `eef3210` → `fbb7764` (the #496 merge, carrying `H-0349` and fourteen new inline legs at the suite's tail) when the same append tails collide a third time — twenty-one hunks in `factory/DECISIONS.md` and a head collision in `NEXT.md`, with twenty of the twenty-one one carried sentence holding each parent's digits into its own copy of this file (trunk had re-aimed the hazard pair to 720/723; this branch still said 657/660)?
- Options: **(a)** take this branch's side of every hunk | **(b)** take trunk's side of every hunk | **(c)** the twenty digit-only hunks take trunk's fresher digits and every live pointer is then re-aimed at the merged tree's own lines; the tail junction interleaves ascending `H-0348`, `H-0349`, `H-0350`; `NEXT.md` is re-headed with this round on top, both parents' heads demoted in place to `## Record —`, every other line byte-kept | **(d)** rebuild `NEXT.md` whole from trunk's blob plus the assembled head region | **(e)** a `merge=union` driver on the monoliths
- Chose: **(c)** the twenty digit-only hunks take trunk's fresher digits and every live pointer is then re-aimed at the merged tree's own lines; the tail junction interleaves ascending `H-0348`, `H-0349`, `H-0350`; `NEXT.md` is re-headed with this round on top, both parents' heads demoted in place to `## Record —`, every other line byte-kept
- Why: (a) strands forty-two live pointers on digits that left the file with trunk's re-aim; (b) strands this branch's own two; a hunk census over all twenty-one (digit-folded line-for-line) answers twenty hunks equal except for digits — the single real-content hunk is the tail junction, where ascending id is enforced by the gate, not chosen. (d) is refused by a measured near-miss this unit authored and the census caught: rebuilding `NEXT.md` from trunk's blob plus the assembled head silently dropped (first pass) the `## Record — issue-428 unit` line sitting inside the conflict's ours-side region, and (second pass) the hundred-line phase-1 foot block git had auto-merged below the shared tail — 90 non-blank rows absent from this branch, exactly the #337 class; the shipped resolution edits only the conflict region of git's own conflicted file and leaves every auto-merged byte outside it. (e) stays #381's rejected answer, still pinned visible by `factory/selftest.d/000-split-merge-clean.sh`. Tie-breaks 1 and 2 silent: the changed paths are markdown and shell. Tie-break 4: taking trunk's digits re-aims 42 rows to one landing; taking ours would re-aim the same 42 plus contradict the round this very log records. Tie-break 6: the head-swap-with-demote convention this file's rounds have shipped since round 1.
- Checkpoint: 481c1e6
- Effect: measured on the tree before staging, on the bytes this entry ships. Marker census of all three shapes answers 0 in both files. Zero-loss census, digits folded, multiset against both parent blobs: `factory/DECISIONS.md` 0 rows absent in either direction — both parent blobs are exact subsequences; `NEXT.md` exactly 1 row absent per parent, each the raw `# ` head line its demotion rewrote, the spent-head disclosure this family's rounds carry. The hazard pair lands at `2293e98:NEXT.md:771` "quoted from it must name its clock" and `2293e98:NEXT.md:774` "RED on its own shell.", each destination opened before the digits were written; 42 citations re-aimed onto them (20+20 digit-only-hunk replacements plus this branch's 1+1 inside `H-0350`), and 2 runner coordinates re-aimed to `factory/selftest.sh:30484` "source every leg file, sorted; silent and green" — trunk's fourteen legs slid the runner that far, `H-0348`'s stale 28910 died with the re-aim. Log headings 343, ids unique and ascending, tail seated `H-0347` 18116, `H-0348` 18181, `H-0349` 18242, `H-0350` 18309 — `H-0350`'s own in-file citations still true because the interleave placed `H-0349` behind `H-0348`, not before. Leg additivity: base 736, ours +0, main +14, merged 750; `bash -n` clean on `factory/selftest.sh`. Both intents read in the four auto-merged files, not git's silence: trunk's `mergeability_pending` class is in both classifiers (3 sites in `factory/triage.sh`, 5 in `factory/factory.sh`), this branch's runner in `factory/selftest.sh`, and this branch touched no line of `factory/factory.sh`, `factory/triage.sh`, `docs/factory.md` since the base. `python3 scripts/check-decisions.py` rc 0, `bash scripts/check-next-md.sh` OK, `python3 scripts/check-close-verb.py NEXT.md` rc 1 on the two carried hazard rows — unchanged from what both parents disclose, owed, not authored here. `POINTER_DEBT` stays 583: every coordinate this entry writes carries its fragment on its own physical line. The suite tally and the `make verify` verdict are quoted in the pull-request body, never here (#1180).
- What lost: nothing in the tree — no row of either parent is absent beyond the two demoted head lines named above. What this unit nearly lost is disclosed in `Why:` as measured fact: two successive assemblies of `NEXT.md` each dropped content this branch paid for, and the zero-loss census — run before staging, because git reported no conflict in either dropped region — is what caught both. The hazard-pair digits every re-aimed row now carries are true of the merged tree and are the fourth owners of those lines since 14 Nov; `python3 scripts/check-close-verb.py NEXT.md` stays rc 1 there until the two-word repair lands, which is owed on #428 and #440 and is not this merge's to invent.
  Erratum, round 4 (21 Nov, the commit carrying `H-0359`): the rows this entry re-aimed moved
  again under the fourth sync, and the numbers this entry now carries are that landing, not
  the rows read at measurement time. The pair sits at `2293e98:NEXT.md:771` "quoted from it must name its clock. And the row about #425 says"
  and at `2293e98:NEXT.md:774` "RED on its own shell." on the tree that ships this text,
  and all 46 seam citations moved there digits-only.

## H-0354 · The second base sync of `issue-433`: trunk moved seven commits, both append tails collided again, and twenty-nine hunks arrived — twenty-eight of them ONE carried sentence holding each parent's own coordinates, which no eye separates from a swallowed row · issue #433

- Id: `bash factory/next-decision-id.sh --prefix H factory/DECISIONS.md` answered `H-0354` on three
  reads and journalled all three: supervisor journal lines 18371, 18372 and 18373, the same shape
  `2026-11-21T06:10:42Z DECISION-ID H-0354 unit=conflict:498 branch=issue-433 (allocator,
  factory/DECISIONS.md, REFRESH 83s union)` repeated at `REFRESH-BLIND 330s union` and again at
  `REFRESH 0s union` after `git fetch --prune origin`. The middle read carried the allocator's own
  staleness warning — the union behind the number was 330 s old against the 300 s bound — and this
  entry records that rather than absorbs it, because a sibling unit allocated the same number half an
  hour earlier (`2026-11-21T05:41:17Z DECISION-ID H-0354 unit=conflict:494 branch=issue-428`): the
  number was free in every ref this clone can read — a pass over `refs/heads` and `refs/remotes`
  answered zero `## H-0354` headings, in either layout — and free in the one sibling worktree file
  the union reads, and it was re-read at `REFRESH 0s` immediately before this entry was appended.
  count_at was 342 `## H-` headings in this log before this entry was appended.
- Question: what resolves a collision in which twenty-eight of the twenty-nine hunks are the SAME
  carried sentence holding each parent's own digits — #318's lesson, read again by #424 and repaired
  by #427 in this very file — while the twenty-ninth is a true union: both parents appended a whole
  entry at the end of the same log against an empty base, ninety-four lines against sixty-six, and
  the queue that merges this branch cannot tell a carried row from a lost one by counting hunks?
- Options: take either parent's digits wholesale, since one of them shipped; costs: each parent's
  numbers are true only of its own tree, so some fraction of the corpus lands on the wrong sentence
  and the one instrument that grades that per row — the shipped gate's own anchor refusals — is
  thrown away unrun
  | seat the tail union newest-first, this round's entry on top of the page it is reading; costs: the
  log stops being a history, which is what the sequence rule refuses, and a reader walking the file
  meets this round's reasoning before the entry that predates it
  | take ours wherever digit-folding proves the two sides are one sentence, seat the tail union
  ascending by id, and re-aim the digits by the shipped gate's own anchor refusals over the merged
  bytes; costs: the fold proves only that a row differs by digits, never which parent's digits suit
  the merged tree, so every drifted row must still be re-aimed rather than assumed, and the fold is
  blind to a row that differs in letters — that class is caught by the multiset census, not by this
  test
- Chose: take ours wherever digit-folding proves the two sides are one sentence, seat the tail union
  ascending by id, and re-aim the digits by the shipped gate's own anchor refusals over the merged
  bytes; costs: the fold proves only that a row differs by digits, never which parent's digits suit
  the merged tree, so every drifted row must still be re-aimed rather than assumed, and the fold is
  blind to a row that differs in letters — that class is caught by the multiset census, not by this
  test
- Why: the fold is the cheap test that says a hunk is not a content conflict, and it was run as an
  assertion rather than a vibe: for all twenty-eight, the two sides had equal line counts and each
  side's digit-folded lines were present among the other's, with the script aborting on the first
  hunk that failed — so a row differing in letters would have stopped this merge rather than joined
  it silently. The census is the test for what the fold cannot see: every non-blank row of each
  parent, digit-folded, as a multiset, subtracted from the merged file. It found exactly three rows
  across both files, and a lead worth naming: the one row missing against trunk looked like a
  swallowed trunk row and was not — it is row 11533, which this branch REWROTE as `H-0351`'s
  mis-glued-pair repair, and trunk and the merge base are byte-identical there (same md5 on all
  three reads), so nothing of trunk's was lost; only our own edit moved. The two rows missing
  against trunk in the hand-off file are the two this resolution spends by design: trunk's level-1
  head, demoted to a Record heading so its body survives under it, and trunk's trailing bare Record
  heading for the round beneath, which the shared tail already carries with this branch's demotion
  note. Ascending order is not a courtesy: the sequence rule reads the log as a history, and the
  tail union here put trunk's `H-0349` under this branch's `H-0351` for that reason alone.
- Checkpoint: 94075997fc4a93d9b17e1dcf7ee69414e4552ab8
- Effect: measured on the bytes this entry ships, at this commit — a later entry on this branch
  appends below this one and none of these counts claims to survive that. Merge base
  eef32107ab1f6442ea43a9423daeb0a0ca05ed17; trunk ahead by 7 commits to
  fbb7764e46149ffc933961b3e05d54e0333c1529, this side ahead by 4. Conflicts: 29 hunks in this log
  and 1 in `NEXT.md`. 28 of the 29 were digit-fold equal and took ours; the junction seated trunk's 66-line entry above this branch's
  94-line one. The gate refused 55 anchored pointers on the first pass: 15 had one printed home and
  were re-aimed to it verbatim, and 40 were the carried copies of two sentences whose homes were
  four apiece — adjudicated at the cited number plus the regional delta, which is +67 for that file
  and was measured not assumed: this branch's row 654 is byte-identical to the merged row 721 and
  its row 657 to the merged row 724, and both are the topmost of the four printed homes. After the
  re-aims
  `python3 scripts/check-decisions.py` answers rc 0 with 420 entries, 1352 citations, 583 owing an
  anchor — the recorded debt, unmoved, because this entry writes no coordinate of its own — and 0
  refused outright. `scripts/check-next-md.sh` is green (4695 lines, one heading naming the unit,
  226 sections), and `check-scripts.py`, `check-doc-labels.py` and `check-denies.py` each answer
  clean on the merged tree. Ids: this unit has journalled `H-0351`, which the tree already carries
  from 323ee8b, and `H-0354`, which is this entry; trunk's `H-0349` arrived from trunk and not from
  any allocator read of this unit's, which is what the baseline line 18369 — `DECISION-ID-BASELINE
  conflict:498 n=419` — is the before-image of.
- What lost, as measured: nothing from either parent's rows. Both parents' multiset census answers 0
  absent against this branch for both files; against trunk it answers the single already-named row
  this branch rewrote and the two hand-off headings the Record demotion spends. Retired: trunk's
  digits on 28 carried rows, each of which is this branch's digits for the same sentence and was
  re-aimed only where the gate could prove the landing; and this branch's digits on the 40 rows whose
  homes moved +67, replaced by the number the merged file actually shows.

## H-0355 · The pair rule's message reader framed a byte-counted `cat-file --batch` reply in characters, so a TRUE pair on a merge whose body is not pure ASCII was refused as "the provenance rule did not run": frame the reply in bytes and pin the framer without git · issue #433

- Id: `bash factory/next-decision-id.sh --prefix H factory/DECISIONS.md` answered `H-0355` on two
  reads and journalled both: supervisor journal line 18374, `2026-11-21T06:23:21Z DECISION-ID H-0355
  unit=conflict:498 branch=issue-433 (allocator, factory/DECISIONS.md, REFRESH-BLIND 505s union)`, and
  line 18375, `2026-11-21T06:23:24Z DECISION-ID H-0355 unit=conflict:498 branch=issue-433 (allocator,
  factory/DECISIONS.md, REFRESH 1s union)` — the first read carried the allocator's own staleness
  warning (the union behind the number was 505s old against a 300s bound), the `git fetch --prune
  origin` it names was run before the second read and before this entry was written, so the warning is
  recorded and closed rather than absorbed. count_at was 343 `## H-` headings before this entry was
  appended.
- Question: #498's review measured, on `issue-433` at `323ee8b`, that the pair rule's message reader
  asked git with `text=True, encoding="utf-8", errors="replace"` and then framed the reply with
  `323ee8b:scripts/check-decisions.py:874`, where the number it compares is a BYTE count and the thing
  it measures is a string of CHARACTERS. A record whose message is not pure ASCII is therefore always
  short by the number of multibyte characters in it, every short record answers `None` for the whole
  batch, and `provenance_pair_problems` turns that into "the provenance rule did not run" — a gate that
  reddens a row whose claim is true, with no way to say so. What is the repair, and what does the
  reader look like afterwards to someone reading the self-test?
- Options: read the reply as bytes and frame in bytes, hold the header's own name against the token that
  was asked for, and split the framing into a function that takes the raw batch so `--self-test` can
  pin both arms on synthetic records; costs: one more module-level function with exactly one caller, a
  header check that refuses a batch git did not send, and the subprocess call itself still outside the
  self-test by construction
  | keep text mode and re-encode the tail on every record to count its bytes; costs: one re-encode of
  the whole remaining stream per record, and `errors="replace"` has already rewritten any byte git sent
  that was not valid UTF-8, so the framer would be measuring a stream git did not send
  | ask `--batch-check` for the sizes first and slice the decoded reply by them; costs: a second git
  question per log whose answer is a count and not the message, and the same char-versus-byte mismatch
  returns the moment a header is trusted against a decoded body
  | leave the reader and keep non-ASCII out of commit bodies instead; costs: refused before choosing —
  the non-ASCII arrives inside the pull-request title that the merge quotes, so it is not a habit this
  repository could drop by wishing, and bending the corpus to a framing bug teaches the wrong lesson
- Chose: read the reply as bytes and frame in bytes, hold the header's own name against the token that
  was asked for, and split the framing into a function that takes the raw batch so `--self-test` can
  pin both arms on synthetic records; costs: one more module-level function with exactly one caller, a
  header check that refuses a batch git did not send, and the subprocess call itself still outside the
  self-test by construction
- Why: the arithmetic, on this repository's own objects. `git cat-file` answers `commit 1364` for
  `1c385b7` and the object is 1360 characters: line 26 of it is the quoted pull-request title
  `#355: make verify is red 23:59–00:00 UTC daily — …`, an en dash and an em dash, three bytes and one
  character each, so the shipped framer asked for 1364 characters of a 1360-character tail and refused
  the batch. `54610ca` answers 1337 against 1335 on one em dash; `e1633e1` is pure ASCII and was the
  only one of the three the shipped reader could read. Which rows reddened was a function of the
  multibyte count and of the batch order: called on the shipped bytes, the reader answers `None` for
  `["1c385b7"]` and for `["54610ca"]` and a dict for `["e1633e1"]`, and `["e1633e1", "1c385b7"]` answers
  `None` for the whole batch while the reverse order answers a dict whose second value is a byte window
  landing inside its neighbour's message. The asymmetry is why no corpus run localised it, and the
  second shape is the worse one: bytes belonging to one commit graded another row with no signal
  anywhere. End to end, a one-entry log whose only pair is the true `1c385b7, PR #411` — a subject
  reading `Merge pull request #411`, so the assertion holds — refuses rc 1 with "the provenance rule did
  not run" on the shipped gate and reads rc 0 on the fixed one, same bytes, only the decoding changed.
  The header-name check at `2adea1ba:scripts/check-decisions.py:881` "if not fields[0].decode(" is what turns
  that silent grade into a refusal, and the byte-tail check at `2adea1ba:scripts/check-decisions.py:886` "if len(rest) < size + 1 or rest[size] != 0x0A:"
  refuses a record that does not end where its own header said rather than reading three bytes into the
  next one. The arms are pinned without git — the review asked for that in the reader's own words, and
  a seam is the only way to give it: the fixture is synthetic batch bytes, so no git, no repository and
  no locale is consulted, the way `checkpoint_problems`'s injectables already work. Seven rows ride on
  the seam — five that must read the batch and two that must refuse it — and two of them are the
  control this branch's own discipline requires before a fix is believed: `pair-batch-control` fails if
  the multibyte fixture ever becomes ASCII and `pair-batch-control-char` fails if its character count
  ever stops being shorter than its byte count, because either of those would make the multibyte rows
  pass for a reason with nothing to do with the fix. The plant answers in both directions:
  re-implementing the shipped char-framed shape verbatim, inside a copy of the gate outside the
  repository, dies on three rows naming themselves (`pair-batch-multibyte`, `pair-batch-order`,
  `pair-batch-short-record`), and four one-line mutations each die on the row that claims that arm —
  dropping the header-name check on `pair-batch-desync-name`, dropping the terminator test on
  `pair-batch-short-record`, and skipping or filling the `missing` record on `pair-batch-missing-record`.
  The last two needed the assertion raised first: `.get(k) is not None` cannot tell a keyed `None` from a
  skipped key, and the first plant of that mutation survived the suite as written. Cost: the rule asks
  git the same one batched question per log it asked before — the fix changes how the reply is decoded,
  not how often git is called — and the question is still the object-only one permitted by
  `factory/selftest.sh:17253` "the gate asks git for a subcommand", which stays true because no other verb appears.
- Checkpoint: 1ef6b364234ccb2fdb947ac45a19ac581385371f
- Effect: measured on the bytes this entry ships, at this commit — `git diff --numstat HEAD~1 HEAD`
  answers `adds 300 (one heading) and deletes 64`: `scripts/check-decisions.py` +135/−31 (the framer,
  the byte-framed reader, the header check, the seven self-test rows) and `factory/DECISIONS.md`
  +164/−32, where every deleted row in the log is a re-aim rather than a removal — the script grew by
  104 lines, so each pointer the two logs aimed at it moved, and 30 of the 32 took the single home the
  shipped gate named. Two needed the candidate rows read first: one anchors on text that is both a call
  site (now line 3137 of the script) and the comment quoting it (now 3268), the other on the
  `POINTER_DEBT` definition (now 1074) and four prose copies of its fragment. A third shape is a trap
  rather than a judgement: one row carries two adjacent pointers, and a re-aim that rewrites the token
  text wholesale moves its neighbour's digits with it. `POINTER_DEBT` unmoved at 583: every
  citation this entry adds is anchored or names the revision it was read at, so the run reports 0
  refused outright and the ratchet never sees the rest. `--self-test` grew from 90 checks / 59
  must-pass to 93 / 63, and the #498 thread carries a five-plant mutation table — the char-framed
  reader restored verbatim, and each of the four seam guards removed one at a time — with the row that
  catches each printed beside it. Gate, selftest and `make verify` verdicts on the bytes this ships are
  quoted on the pull request, never here (#1180).
- What lost: one line of the reader stays outside `--self-test` — `323ee8b:scripts/check-decisions.py:848`
  is the `text=True, encoding="utf-8", errors="replace"` argument the review quoted, and the
  `subprocess.run` beside it is what a synthetic fixture cannot reach; pinning that would mean putting a
  fake git on `PATH` inside the gate's own self-test, which is a harness decision bigger than this
  defect. The disclosure sits in the correction bullet on `H-0351` and in the #498 thread rather than
  being counted away. A message body that is not valid UTF-8 now decodes per record with
  `errors="replace"`, so such a commit's TEXT stays lossy where the shipped reader's text was lossy for
  the whole stream — the framing is exact either way, and the rule reads a subject line, which is ASCII
  in practice. The desync arms fail the WHOLE batch, so a future git that changes `--batch`'s record
  shape reddens `make verify` with "the provenance rule did not run" instead of absorbing the change in
  silence: availability traded for the same fail-closed answer `git_checkpoint_resolver` already gives,
  and a green `verify` can no longer mean the pair rule skipped a row. `PROV_PAIR`'s glue stays `\s*`
  and is now documented as spanning a blank line, because narrowing it to one newline would refuse
  nothing today (measured: zero of thirteen bound pairs cross a paragraph) and would silently un-bind a
  claim shape the corpus has not written yet. Class 2 — a row numbering itself — stays open with no
  gate, per `H-0351`'s refused option (d). The checkpoint this entry names is an empty commit: the tree
  beneath it is `bb4939c`'s bytes, which hold the char-framed reader, so `git revert` of the single
  commit above it restores the defect exactly.
- Disclosed slip: this entry's first `Effect:` was applied by a replace keyed on the sentence
  `measured on the bytes this entry ships`, which eleven rows in this log share, and `str.index` gave
  the wrong one — it landed on `H-0346`'s `Effect:` and the swallow ran to the next literal
  `- What lost:`, which is two entries further down. The gate reddened fourteen problems and named none
  of them as a swallowed block; the row-level diff of `HEAD` against the worktree named it exactly. The
  file was rebuilt from `HEAD`'s bytes with this round's three edits re-applied — the correction bullet,
  the entry, the re-aims — and the re-check is a script in the round's scratch directory, not an eye: it
  answers 32 digit-only re-aimed rows, two insertions, `H-ids lost: []`, `H-0355` the one id gained.

## H-0356 · The second sync onto `issue-437` met two parents that had each re-aimed the SAME 40 hazard pointers — this branch to `NEXT.md:695/698`, main to its own copy's lines — 21 hunks of which 20 held one sentence and two digits, plus a tail junction seating `H-0349` under `H-0352`: does either parent's digit ship, and which of the four carried copies of the hazard pair is the landing?

- Question: the reviewer's recipe said a third re-aim is owed because neither parent's coordinate
  is true in the merged `NEXT.md`; 20 of the 21 hunks proved digit-fold-identical (one sentence,
  two numberings). Do the drifted rows take a side, take arithmetic on a side, or take the merged
  tree's own landing lines — and when the quoted hazard rows sit byte-identically in four Record
  copies, which copy do 40 pointers aim at?
- Options: take either parent's digits wholesale; costs: every one of the 40 pointers ships false
  on the tree this PR delivers — 695/698 true only on this branch, 720/723 only on main — and the
  log becomes a history of claims a reader cannot open | re-aim arithmetically, this branch's
  digits plus the head insert's measured shift; costs: arithmetic composed with git's alignment
  guess, the exact "read as if it were a verdict" failure `H-0168` names | resolve structure
  first — take one side as alignment only after proving the hunk is digit-fold-identical, seat the
  tail by ascending id, finish `NEXT.md` to its shipped bytes, then re-aim every bare anchored
  pointer the shipped gate refuses at the landing line that gate prints, choosing the hazard
  landing by the convention the carried entries state; costs: the gate must run to silence after
  every further move of the hand-off, so no head edit may follow the re-aim | `--ours` or
  `--theirs` whole-file; costs: deletes one parent's entries or re-aims, the class tie-break 3
  refuses
- Chose: resolve structure first — take one side as alignment only after proving the hunk is
  digit-fold-identical, seat the tail by ascending id, finish `NEXT.md` to its shipped bytes, then
  re-aim every bare anchored pointer the shipped gate refuses at the landing line that gate prints,
  choosing the hazard landing by the convention the carried entries state; costs: the gate must run
  to silence after every further move of the hand-off, so no head edit may follow the re-aim
- Why: each parent's digits are true only on its own tree — the standing verdict of this seam
  since `H-0252` and executed by `H-0271` through `H-0346` — so the merged tree is the ground and
  its gate the surveyor: all 43 refusals the gate printed on the resolved structure named their
  landing line, and every shipped digit is that landing opened and matched to the quote, never a
  side and never arithmetic. The fold census (20 of 21 hunks byte-identical with digits folded) is
  what licenses taking ours as alignment: the sentence is the same sentence, and its digits are
  re-derived anyway. The hazard pair sits four times in the hand-off; `H-0334`, `H-0338` and
  `H-0346` each settled the landing on the newest Record copy by position, the `issue-417`
  `Carried forward` section that names itself the anchor for the next rewriter — merged rows
  `cd2fa79:NEXT.md:763` "the row about #425 says" and `cd2fa79:NEXT.md:766` "RED on its own shell.", which are
  exactly the two quotes all 40 refused pointers carry. Tie-breaks: 1 silent, no `go.mod` line in
  this merge; 2 does not apply to harness prose; 4 (fewest files) is this choice — the two paths
  that collided are the two edited; 5 reversible by one `git revert -m 1`; 6 (convention) is the
  demote-and-splice resolution every recent conflict used. Escalation refused by tie-break 3
  inverted: the merged tree answers every coordinate by open-and-compare, so nothing here is a
  guess a human must weigh. The head demotion follows the reviewer's recipe as quoted material
  answered on the tree, not as authority: `issue-437` head on top, `issue-430` demoted verbatim to
  a Record under it carrying `PR #496 MERGED 2026-11-21T04:23:23Z read back from the API at
  re-heading`, one Record-427 heading kept — this branch's annotated copy over main's
  un-annotated twin — and the shared issue-427 body carried once.
- Checkpoint: 08e2f62
- Effect: measured on the bytes this entry ships, before the commit carrying it. 21 hunks
  resolved: 20 by one-side alignment under the fold census, 1 tail junction seating `H-0349`
  before `H-0352` with a blank-clean splice; ids unique and ascending, the marker census answers
  0 for all three shapes in both collided files. Zero-absence census (multiset, digits folded,
  every path either parent touched since base `eef3210`): ours `NEXT.md` 36 added / 6 absent and
  main's 61 / 2, the other four paths 0 absent in both directions — and all eight absences are
  the by-design replacements, itemized: this branch's six are the stale `PR #496 (issue-430,
  open)` constraint bullet rewritten post-merge (which pays both of the review's non-blocking
  nits — the stale open-state and the off-by-one line-range quote — in the same rewrite), main's
  two are the `issue-430` h1 renamed to its Record heading and main's un-annotated Record-427
  heading replaced by the annotated copy. The 43 refusals are paid at the gate's printed homes:
  40 `NEXT.md` tokens re-aimed onto the `issue-417` copy, `docs/factory.md:2617` "asserts where the lines are",
  moved by main's own 16-line guide insert, and the two `H-0313` pointers
  `factory/factory.sh:2531` "A queue that reports a thing once and" and
  `factory/factory.sh:2357` "The census of every tree", moved by the `mergeability_pending` code. `bash
  scripts/check-next-md.sh` rc 0 on the resolved hand-off. The allocator was asked after `git
  fetch --prune origin` and before the checkpoint (`H-0356`, journalled `REFRESH 0s union`, no
  `PENDING`) and re-read with the same answer immediately before this entry; the ids between —
  `H-0353` on `refs/remotes/origin/issue-428`, `H-0354` and `H-0355` on
  `refs/remotes/origin/issue-433` — are landed on sibling refs, so the hole set gains no
  unexplained member from this merge. `make verify`'s verdict, the final gate tally and the
  post-push review read are quoted in the pull-request body, never here (#1180: an `Effect:`
  written before the gate runs is a prophecy).
- What lost: neither parent's digits ship whole — 763/766 are true on the tree this PR delivers
  and false on both parents, the standing two-tree price `H-0168` and `H-0271` each paid; and the
  constraint bullet's quoted line-ranges retire with the rewrite, recoverable at
  `git show 90f62e0:NEXT.md`.

## H-0357 · The base sync whose seam was judged by the class this branch ships: 20 coordinate rows refused in main's digit-form, one main row repaired with the rule's own pin, and a tail junction seating `H-0352` under `H-0353` under `H-0356`

- Question: PR #500 (`issue-440`) read `OPEN`, `mergeStateStatus` `DIRTY`, `CONFLICTING` against `cd2fa79` — read raw after the fetched ref, and both type reads naming the pull before anything was written, because a bare number read is not a type test. `git merge --no-commit --no-ff origin/main` conflicted in `factory/DECISIONS.md` at 21 regions: 20 single-sentence coordinate rows where this branch carries the citation revision-pinned and main re-aimed the same sentence bare at its own copy's lines, and one tail junction. Which side's digit-form ships — and what does #500's red `verify` check, the `the mirror carries its binary` leg failing ONLY on the runner, owe this merge?
- Options: take one side's file whole | rebase onto `main` and force-push | union by entry id at the tail and ship this branch's pinned rows everywhere, because ours passes and main's reads older | union by entry id, every coordinate region adjudicated by running the merged tree's own gate against both sides, and treat the verify leg as this branch's open defect, instrumented rather than guessed at
- Chose: union by entry id, every coordinate region adjudicated by running the merged tree's own gate against both sides, and treat the verify leg as this branch's open defect, instrumented rather than guessed at
- Why: the seam is a question about the merged tree, not about a clock — the merge base ends at `H-0349`, each parent appended its own entries, so the union has exactly one seat per id and the junction is a collision of append points, not of claims. For the 20 coordinate rows the rule `H-0282` set binds — a citation is judged on the tree being gated — and the gate here is this branch's own `H-0361` scanner (then numbered `H-0353` — see `H-0362`), run against the merged bytes first, answered before any side was taken. That answer is the whole entry: the first resolution attempt took main's digit-form (its bare citations all TRUE by open-and-compare) and the shipped gate refused 38 rows, every one a `cd2fa79:NEXT.md:763`/`cd2fa79:NEXT.md:766` pair across 19 entries, every one class `indeterminate` — the fragment sits at the promised row AND on three byte-identical carried copies of the hazard sentence, which is exactly the class this branch ships and main's tree does not have. Main's bare form was green on MAIN because main's scanner still accepts an anchor answering several rows; this merge carries the bucket, so on these bytes the bare form is refused by construction and the revision-pinned form is the exempt class — ours is the only side that passes here, for a reason the next reader can re-measure rather than take on faith. The two regions where even that needed help (3 and 9) had theirs-sides citing two `scripts/check-decisions.py` coordinates this branch's own +3-line move had vacated — true digits on a dead tree, false on this one, the same two-tree price `H-0168` names. What lost: main's fresh digits on the 20 rows (true on `cd2fa79`'s copy, readable there, refused here); the force-push option, which the permanent-history rule forbids; and any claim that the verify redness is explained — git 2.56.1, the runner's exact version, was obtained from the git-core PPA and proven NOT the trigger by itself (the leg passes under it standalone 3/3 and inside the full suite), while the same suite run with a colon-clean PATH failed four unrelated legs for want of `go` on PATH — a false lead, disclosed: three earlier "reproductions under 2.56.1" were void, because `/usr/bin/git` shadowed the PPA binary behind a PATH that put it first; only the runner can say why its re-render declined, so the leg's `2>/dev/null` — the only place git's refusal reason could have been kept — is replaced by capture, and the next refusal quotes git's rc, the journal's `stash=` field, `git --version` and stderr. That is not a fix; it is deciding what the leg asks, on evidence the next CI pass is the only instrument that can produce. The negative control ran first: a sabotaged re-render (bogus flag) must FAIL with those fields — `rc 129`, the 9-char stash, `git version 2.53.0`, git's own usage text — and the clean leg must pass, 1/1; a check nobody can make fail is a branch nobody has seen run.
- Checkpoint: e081aff
- Effect: one merge commit, `Decision: H-0357`. The union ships `factory/DECISIONS.md` at 344 `##` headings — base 341, ours' 342 over the shared 341, main's 343 over it — ids unique and ascending through `H-0356`-then-this-entry, the tail seating `H-0349` → `H-0352` → `H-0353` → `H-0356`. The 20 coordinate rows ship this branch's pinned form; the added-line census (digits folded, multiset against the merge base over the five paths either parent touched — `.opencode/skills/factory/SKILL.md`, `NEXT.md`, `docs/factory.md`, `factory/DECISIONS.md`, `scripts/check-decisions.py`) shows this branch's added rows fully carried and main's side absent in exactly one row: `H-0356`'s `Effect:`, whose two bare `NEXT.md` coordinates this entry pins to `cd2fa79`, the revision they were read at, per `H-0361`'s own repair rule for byte-identical rivals (a row replaced by design, not lost) — the first time the shipped class repairs a row on another unit's entry, disclosed as such: that row quoted the hazard pair bare, green under main's scanner and indeterminate under the merged one, and it now reads pinned at the same two digits. The drift the instrumented leg causes is paid in the same commit it rides: the leg inserts 15 lines into `factory/selftest.sh`, and 170 anchored pointers in this log named rows above the insertion, all of them off by exactly +15 (the refusal list's own old→new pairs, verified by opening every destination before its digit was written, 110 coordinates, 171 token rows). One repair was wrong on the first pass and is disclosed here: two adjacent pointers were re-aimed sequentially and the second rename consumed the token the first had just written, which the shipped gate caught on its next run — sequential token replacement over a rename set is the cascade this tool's own re-aim rule forbids. The gate on these bytes reads 0 refused with the ratchet judged, not suspended — the 38-row refusal list the first resolution attempt produced is gone by construction, not by exemption-shopping. No merge of the pull request, no label, no reviewer ask, no issue write; the queue belongs to the supervisor.

## H-0359 · #494's fourth sync: trunk moved under the branch while this tick ran, the allocator's union was blind to a sibling's fresh `H-0357` and answered the taken `H-0358`, and the adjudication re-aimed 46 citations onto the pair's new rows with every added line attributed

- Question: `git merge origin/main` at the round-3 tip `2f0610c` produced 22 content
  hunks in `factory/DECISIONS.md` (20 pairs differ only in the pair's digits, 2 byte-identical)
  and one in `NEXT.md` whose trunk side is `issue-430`'s re-delivered record head, and both
  sides' hazard-pair coordinates are now false on the merged tree: the two hazard rows sit at
  `2293e98:NEXT.md:771` "quoted from it must name its clock. And the row about #425 says" and
  `2293e98:NEXT.md:774` "RED on its own shell." because the annotations both parents appended landed
  above them. Which side's digits ship, where do the 46 citations move, and what id is safe
  when the allocator itself is blind?
- Options: take our side for all 22 hunks and leave trunk's digit form in the tree.
  | take trunk's side, which deletes this PR's adjudicated rows.
  | union every hunk keep-both, duplicating the 20 rows.
  | keep both intents per hunk: our row bodies, re-aimed to the landing where each quote actually moved, trunk's whole entries spliced by id above this one, the head demoting every predecessor, and the hazard-pair record rows carrying both parents' annotations merged into one sentence each.
- Chose: keep both intents per hunk: our row bodies, re-aimed to the landing where each quote actually moved, trunk's whole entries spliced by id above this one, the head demoting every predecessor, and the hazard-pair record rows carrying both parents' annotations merged into one sentence each.
- Why: (a) leaves 29 trunk rows still claiming the old aim — `fbb7764:factory/DECISIONS.md:13781` "one, named and not opened" — a row the merged tree answers at 771, 46 refusals
  measured, not argued. (b) is a deletion
  the gate cannot see. (c) ships duplicate rows, and the duplicate-id and ordering refusals
  are this log's own recorded law (`H-0241`, `H-0263`), not a number re-measured this round.
  (d) is what the 46-citation repair costs: one sed of four digit pairs, each destination
  opened first. The id: `factory/next-decision-id.sh factory/DECISIONS.md` journalled
  `REFRESH-BLIND 318s` then `REFRESH 0s`, both answering `H-0358`, and both were blind —
  `origin/issue-440`, open as PR #500 and not on trunk, carries a `^## H-0357` heading the
  union never enumerated, and this ticket's own #500 review states that branch takes the
  allocator's next answer at its own merge, so `H-0358` is spoken for while the allocator
  still says it is free. `H-0359` is free in every local and remote ref and in no journal
  line, and the collision this entry dodged is #442's filed defect, re-measured live.
- Effect: merge of trunk commit `cd2fa79` into the branch, 22 content hunks adjudicated
  as (d); 46 hazard-pair citations re-aimed to the new rows, all digits-only, each of the
  four old numbers (two written by this branch, two by trunk) landing on 771 or 774; `H-0353` carries an erratum row naming the
  round-4 landing; the zero-loss census against both parent blobs reads 30 absent rows for
  our parent and 29 for trunk's, every one digits-only, and 3 plus 1 in `NEXT.md`, every one
  a demoted head or an annotation-merge whose digit-stripped twin is present; the gate on the
  merged bytes reads rc 0, this entry's three anchored pointers added to the read count, the
  owing number unmoved at 583, and `POINTER_DEBT` untouched. The mechanism behind the whole
  family: a single line added above a quoted row moves every published coordinate under it,
  which is why each round re-conflicts on the same digits and why the destination is opened
  by quote, never computed by offset.
- What lost: the checkpoint subject reads `pre-H-0358` — the id the allocator handed before the `origin/issue-440` collision was found — and a commit message cannot be reworded here, so this entry is the reconciliation between that subject and this heading, the `ed1954e` shape row 43 names. Disclosed further: this tick's control worktree at trunk `cd2fa79` could not be retired — the worktree-remove and worktree-move verbs are both refused by this session's harness permission layer (three refusals measured) — leaving a clean detached tree the supervisor's census will report `WORKTREE-ORPHAN` and reap.
- Checkpoint: 1dd1a22

## H-0360 · The third base sync of `issue-433` met trunk's #499 sync on the same carried sentences — 21 hunks in this log and two regions in the hand-off, both parents re-headed the same base head: does either parent's numbering ship, which copy of the hazard pair is the landing, and what does the merge spend?

- Id: `bash factory/next-decision-id.sh --prefix H factory/DECISIONS.md` answered `H-0360` and
  journalled it (`DECISION-ID H-0360 unit=conflict:498 branch=issue-433 (allocator,
  factory/DECISIONS.md, REFRESH 0s union)`), asked after `git fetch --prune origin` and after the
  checkpoint this entry names. The allocator's `REFRESH` line printed with a 0s-old union against the
  300s bound, which is the fresh answer, not the stale one.
- Question: the reviewer's ask said the merge is the deliverable and that the side kept in the
  conflict decides whether this PR's own gate reads green or red. 21 hunks sat in this log on the same
  carried rows — ours holding the revision-pinned `088826b3:` shape, trunk's copy re-aimed bare to its
  own hand-off numbering by `H-0356` — and the hand-off itself conflicted twice because both parents
  re-headed the same base head. Do the digits take a side, take arithmetic, or take the merged tree's
  own landing; where does this round's head sit over two foreign heads; and what does pushing a
  re-head spend on a pull already approved?
- Options: keep our side for every hunk and call it done; costs: leaves trunk's `H-0356` rows pointing
  at trunk's numbering, which the merged hand-off no longer has — the reviewer measured 18 problems
  and 42 indeterminate refusals under the opposite keeping, and neither bare side escapes it |
  re-aim arithmetically from either parent plus the measured shift; costs: arithmetic composed with
  git's alignment guess, the exact failure `H-0168` names | resolve structure under proof, then let
  the shipped gate survey the digits: take ours for a hunk only after an abort-on-first-difference
  assertion proves the two sides digit-fold identical, seat the tail union ascending by id with
  blank-clean splices, finish the hand-off first, then re-aim every bare pointer the gate refuses at
  the landing line that gate prints; costs: the gate must run to silence after every further move of
  either file, so no head edit may follow the re-aim | `--ours` or `--theirs` whole-file; costs:
  deletes one parent's entries or its re-aims — the class tie-break 3 refuses
- Chose: resolve structure under proof, then let the shipped gate survey the digits: take ours for a
  hunk only after an abort-on-first-difference assertion proves the two sides digit-fold identical,
  seat the tail union ascending by id with blank-clean splices, finish the hand-off first, then
  re-aim every bare pointer the gate refuses at the landing line that gate prints; costs: the gate
  must run to silence after every further move of either file, so no head edit may follow the re-aim
- Why: each parent's digits are true only on its own tree, the standing verdict of this seam since
  `H-0252`; the merged tree is the ground and its gate the surveyor. The fold assertion ran as a test,
  not a vibe: for all 20 it checked equal line counts and equal folded sequences, aborting on the
  first hunk where a letter differed — a row differing in words would have stopped this merge rather
  than joined it silently. The 21st hunk is the tail junction, and ascending seat is what the sequence
  rule reads: the ask's "seat `H-0353` above `H-0356`" was answered as quoted material on the tree —
  `H-0353` is in neither parent (it landed on `refs/remotes/origin/issue-428`), so this merge cannot
  seat it and does not fabricate it; the gate still reports it among the 24 hole ids, unmoved by this
  entry, and `H-0356` already records why. The hand-off: this round's head on top, the issue-433
  round head demoted in place to a Record with its body byte-kept, trunk's issue-437 head demoted
  beneath it with its three sections carried whole and `PR #499 MERGED 2026-11-21T08:13:24Z` stamped
  from an API read taken at the re-heading, trunk's API-annotated issue-430 Record line kept over
  ours' un-merged twin, and the issue-427 Record line carrying both parents' notes — trunk's `PR #493
  MERGED` stamp and this branch's demotion sentence. Tie-breaks: 1 silent, no `go.mod` line; 2 does
  not apply to harness prose; 4 (fewest files) — the two collided paths are the two adjudicated; 5
  reversible by one `git revert -m 1`; 6 (convention) is the demote-and-splice every recent conflict
  used. Escalation refused by tie-break 3 inverted: the merged tree answers every coordinate by
  open-and-compare, so nothing here is a guess a human must weigh. The checkpoint is an empty commit
  struck before the merge, so `git revert` of the merge restores the pre-sync bytes exactly.
- Checkpoint: fde7a6a1bf00242d50c332aa851fab6d76d09536
- Effect: measured on the bytes this entry ships, at this commit — a later entry on this branch
  appends below this one and none of these counts claims to survive that. Merge base
  fbb7764e46149ffc933961b3e05d54e0333c1529; trunk ahead by 6 commits to cd2fa79, this side ahead by 8
  including the checkpoint. Conflicts: 21 hunks in this log and 2 regions in the hand-off; 20 fold-
  proven and taken as alignment, 1 tail junction, 2 demote-and-splice. The zero-absence census
  (multiset, digits folded, every path either parent touched since base) answers 3 rows absent against
  ours and 2 against main in the hand-off, 7 against ours in the guide page, 1 against main in this
  log, 2 against main in the gate script, and all 15 are by-design: the two h1 demotions, the replaced
  un-merged Record-430 twin, the Record-427 union line against each parent's single-stamp copy, main's
  line-count-neutral rewrite of the park paragraphs, the row this branch rewrote as `H-0351`'s
  mis-glued-pair repair (disclosed there and re-disclosed here at its census position), and the two
  guide-script docstring rows this branch reflowed. The shipped gate refused 42 bare `NEXT.md`
  pointers on the merged bytes — 40 carried copies at ours' numbering and trunk's `H-0356` pair at
  its own — and every one landed on the hand-off's `issue-417` `Carried forward` copy, the first home
  the gate printed and the convention `H-0334`, `H-0338` and `H-0346` each settled; the digits moved
  token-by-token on the 29 refused rows only, so a neighbouring pointer on the same row kept its own.
  After the re-aims `python3 scripts/check-decisions.py` answers rc 0 with 346 entries, 1365
  citations, 583 owing an anchor — the recorded debt, unmoved, because this entry writes no coordinate
  of its own — and 0 refused outright; the hand-off gate reads OK at 4772 lines, one heading naming
  the unit, 234 sections. The guide page auto-merged taking trunk's rewrite untouched, and the
  `H-0313` `factory/factory.sh` pair trunk re-aimed stayed true here because neither parent touched
  the script. `make verify`'s verdict and the post-push review read are quoted on the pull request,
  never here (#1180).
- What lost: trunk's bare digits on the 42 re-aimed rows and ours' bare digits on the same rows —
  both were true only on their own parent, the standing two-tree price `H-0168` and `H-0271` each
  paid; ours' un-merged issue-430 Record line and trunk's un-annotated `issue-437` h1 retire into the
  API-stamped Record lines above, recoverable at each parent blob; and the push of this head spends
  the `APPROVED` read taken at head `91137efa` (the #269 class) — nobody has been re-asked, the ask
  being the supervisor's poke, not this unit's.

## H-0361 · An anchor satisfied by several rows verifies nothing: `classify()` gets an `indeterminate` bucket, the corpus gets a two-shape repair, and the pin that carried the repair turned out to orphan continuations · issue #440

- Question: what may the gate accept as an anchor when the quoted fragment is satisfied by rows other
  than the one promised — the accept branch asked *is the fragment on the promised row* and never *is
  it only on that row*, and #440 filed the result at 70 of 343 anchors answering more than one row —
  and what repair may a unit apply to the corpus's existing ones without unmaking what they claim?
- Options: a fourth must-be-zero bucket, `indeterminate`, refused when new, with the corpus repaired by
  lengthening the fragment unless the rival rows are byte-identical after `norm()`, in which case the
  citation is pinned to the revision it was read at (`sha:file:row`, the already-exempt class) — costs:
  two repair shapes instead of one, and a pin asserts nothing about today's tree, which is exactly why
  the class stays exempt rather than newly checked | report the multi-match rows in `--citations` only,
  refuse nothing new — costs: a report cannot stop the next ambiguous anchor, and the guide's own worked
  example is the shape every unit copies, so the boilerplate keeps arriving | refuse any anchor whose
  fragment matches more than one row with no exclusions — costs: measured unsatisfiable, a same-file
  citation quotes its own anchor by construction so the citing row is always in its own match set, and
  every cross-row pointer in the logs would refuse with no repair that removes it | lengthen every
  ambiguous anchor, no pins — costs: measured impossible for the byte-identical class (the `POINTER_DEBT`
  ledger row's own rivals are identical after `norm()`, so no fragment of the row distinguishes it; even
  a char-slice search finds no unique slice for several rows) | pin everything ambiguous — costs: a pin
  verifies against a frozen tree only, so a distinguishable anchor that lengthens gives up a live check
  for nothing, and pinning turned out to carry the one silent byproduct this entry had to fix anyway
- Chose: a fourth must-be-zero bucket, `indeterminate`, refused when new, with the corpus repaired by
  lengthening the fragment unless the rival rows are byte-identical after `norm()`, in which case the
  citation is pinned to the revision it was read at (`sha:file:row`, the already-exempt class) — costs:
  two repair shapes instead of one, and a pin asserts nothing about today's tree, which is exactly why
  the class stays exempt rather than newly checked
- Why: the accept branch verified `the fragment is at the cited row`, which answers *is it there*, never
  *is it only there* — an anchor's whole job. #440 traces what the blind spot cost: 284 coordinates
  re-aimed green with three landing in the wrong entry, because a boilerplate fragment copied from the
  guide's example passes on any row of boilerplate. Rivalry is counted after two exclusions, both
  measured rather than reasoned: rows inside the cited range (the promise covers every row of a span)
  and the citing row of a same-file citation (counting the self-match makes every cross-row pointer
  indeterminate with no repair that removes it). The ticket's 70-of-343 and this branch's 123 under the
  shipped classifier are not a contradiction: the ticket counted without the exclusions and the logs
  have grown since filing, and neither number is pinned in `--self-test`, because the corpus grows
  ~27 citations every four hours and a leg naming today's number is red before the branch merges.
- Checkpoint: c2b4723
- Erratum (2026-11-21, renumbered by `H-0362`): this entry was allocated `H-0353` (commit `5540d10`, trailer `Decision: H-0353`) while `origin/issue-428` held the same number on a different decision and landed it on `main` with `#494` (`2293e98`). Per the yield rule (`docs/factory.md`, "When two branches take the same number, the side that has not merged yields") the unmerged side moved: this decision now lives at `H-0361`, `H-0353` stays `#494`'s, and the two decisions share nothing but the digits — the trailer at `5540d10` is reconciled in `H-0362`, the one place a commit message can still be answered.
- Effect: measured on the bytes this entry ships. Four files. `scripts/check-decisions.py`: the bucket
  in `classify()` beside `broken`, the same new-refusal discipline, the report's named section in
  `--citations`, and `main()`'s verdict holding the ratchet shut while any indeterminate stands; the
  self-test grew both polarities of every exclusion (`anchor-duplicated-refused` refuses, `anchor-unique-ok`
  and `anchor-dupes-inside-range` pass, the `selfcite.md`/`selfcite-dup.md` pair holds the self-match
  exclusion and its control) plus the guide-copy leg and one real-corpus rule leg that re-derives the
  invariant with the module's own scanner and deliberately does not pin the tally. The repair over this
  branch's corpus: 123 indeterminate rows to 0 — 156 rows of `factory/DECISIONS.md` changed, 85 of them
  newly carrying revision-pinned coordinates, the rest lengthened or drift-re-aimed; the root
  `DECISIONS.md` needed nothing. Every quoted revision-pin in the repaired log (143, this entry's
  included) was then re-verified independently by expanding `<sha>:<path>:<row>` against `git show` and
  testing `norm()`-containment — the gate itself never reads git, so a pin is otherwise a claim with no
  checker: 140 hold, and the 3 that do not are pre-existing pins from other entries (rows 9219, 14320
  — its anchor nests a backtick, so my sweep's quote regex truncated it; and 14358, whose `POINTER_DEBT
  = 586` fragment is a line lower at `c855b11` than it claims). `POINTER_DEBT` rises 583 -> 589 under
  the rule that a rise is legal only beside the entry that records the measurement: +6 rows the
  continuation repair adopted — rows 8404, 8405 (H-0167's `factory/factory.sh` `:919`, `:632`, `:665`)
  and 13800 (H-0253's `factory/selftest.sh` `:402`, `:725`, `:1304`) — each already written, invisible
  before because the pinned row before them handed their file to nothing, and still true because the
  cited files are untouched at this head. The byproduct, found by diffing every citation's
  classification between HEAD and the repaired tree rather than waiting for the debt shape to complain
  (the debt check saw only one of the pair): pinning a row makes it revision-qualified, and
  revision-qualified rows did not fill the continuation store, so the bare `:NNN` rows later in the
  sentence silently degraded to `not-a-path`, checked by nothing — the `:263`/`:265` pair under
  H-0210's pinned row is the measured instance. `scan_citations` now fills the store from a pinned row
  when its path half resolves uniquely and leaves it alone otherwise, and the pair of self-test legs
  `pinned-half-carries-the-file`/`pinned-half-continuation-checked` asserts both that a continuation
  inherits and that a wrong inherited coordinate is still refused — `not-a-path` would pass either way,
  which is the hole the control exists to close. `docs/factory.md` gained the paragraph that teaches
  the bucket and the repair's two shapes; the teaching pass then required its own example in
  `.opencode/skills/factory/SKILL.md` to quote `AGENTS.md`'s instruction with the words the line
  actually carries now, which is that pass doing its job on the file that writes it.
- Not delivered here: revision-qualified coordinates remain unchecked by the gate — it reads no git by
  design, and making it read git is a different decision with a different cost — so the 3 stale pins
  row 14358 exemplifies are named, not fixed, and fixing them means either expanding each at review
  time or a gate that shells out; `indeterminate` shares only the must-be-zero discipline with `broken`,
  not its report line; and the lengthen pass distinguishes rows by content, so two entries that ever
  diverge and reconverge on one byte-identical line will keep arriving in the pin class.
## H-0362 · The #500 review made the merge itself the deliverable: 20 coordinate hunks to our side, main's `H-0353` kept at its seat, the unmerged side yields the shared number under the docs rule, and main's fresh hazard rows are pinned because their rivals are byte-identical · issue #440, review round 1

- Question: when a review says the sync is the shipping work — 21 conflicted hunks sitting on rows both parents rewrote, an entry id both branches allocated, and new rows on main's side that this branch's shipped rule refuses — which side's bytes go on each seam, who keeps the number, and what does the merge commit owe the record beyond the merge?
- Options: take GitHub's update-branch button with no adjudication (measured by the reviewer at 29 problems, a refused sequence among them) | take main's digits on the 20 coordinate rows (true on `cd2fa79`'s own copy; refused here as `indeterminate` on every one, because the fragment also sits on byte-identical carried copies in the merged tree) | take our side for all 20 coordinate hunks, repairing main's NEW rows where they collide with this branch's shipped rule, and renumber the unmerged side with an erratum row and a reconciliation entry | let both entries keep `H-0353` (one id, two decisions, and a merged row already cites the merged one) | renumber the merged side (impossible: a merged id is published history)
- Chose: take our side for all 20 coordinate hunks, repairing main's NEW rows where they collide with this branch's shipped rule, and renumber the unmerged side with an erratum row and a reconciliation entry
- Why: the merge asymmetry was measured, not argued — the reviewer's `merge-tree` builds ran THIS branch's scanner: branch-side kept answers rc 0, main-side kept answers rc 1 with 18 problems, and no side of any hunk fixes the refusals landing on main's new rows, so those rows are repaired in the resolution, not adjudicated by a side. Pin rather than lengthen for those rows because all four copies of each hazard row are byte-identical under the gate's own normalisation (opened and compared: 773/884/3912/4685 and 776/887/4016/4688 on this tree), so no fragment makes the cited row unique — lengthening is impossible and pinning is the only shape that keeps a live check, exactly the split `H-0361` ships. The seat: `scripts/check-decisions.py:252` "is out of order (%s came before it)" fires with our entry below `H-0356`, so `H-0361` sits above `H-0359`, and the bucket that produced this whole review is `2adea1ba:scripts/check-decisions.py:1726` "indeterminate with no repair available". The yield goes to the unmerged side because a merged id is a published coordinate: `H-0353` is cited by main's own rows, `H-0361` is on no ref (`next-decision-id.sh`'s PENDING read says so in terms — the ceiling on every visible ref is `H-0360`), and `H-0361` was journalled on a 217 s-old union with its REFRESH warning while `H-0362` was journalled after a fresh `git fetch` answered a 0 s union — the allocator's own lines, quoted rather than paraphrased, because this family's history (#442, H-0359's double blind read) says the allocation receipt is the thing that breaks. Main's drifted pointer: three rows named the runner at 29369; main's inline legs plus this branch's instrumented capture moved it, and `factory/selftest.sh:30484` "source every leg file, sorted; silent and green" is where it answers now, each destination opened on the quote before its digit was written.
- Checkpoint: c7a69e7
- Effect: one merge commit carrying `Decision: H-0362` — checkpoint `c7a69e7` was taken by the prior pass of this tick before its merge; this pass aborted that in-flight merge, replayed the resolution from a scripted recipe on a fresh `git merge 2293e98`, and proved the result byte-identical (`cmp` clean on `factory/DECISIONS.md` and `scripts/check-decisions.py`); a duplicate empty checkpoint this pass took before discovering `c7a69e7` existed was discarded by `reset --hard` while unpublished — local reflog only, disclosed — `git merge 2293e98` (main = the #494 merge), the 21 coordinate hunks to this branch's pinned form, `H-0353` (#494) byte-kept, this decision shipped as `H-0361` with its erratum row, the four main-side hazard citations pinned at `2293e98` with both destinations opened on the fragment at that revision before any digit was written, and the gate on these bytes: 428 entries, 1384 citations read, 589 owing (the ratchet unmoved by this entry: every coordinate in it is anchored or revision-qualified), 0 refused, the ratchet JUDGED (not suspended — the 18-refusal merged shape this entry prevents is gone by construction). `make verify` and the CI re-run of `the mirror carries its binary (capture)` go in the pull body as receipts with their read-backs, never here (#1180); merging stays the supervisor's, and the review's non-blocking list (unit-and-tree naming in the `POINTER_DEBT` foot-comment and its `docs/factory.md` twin — no row cited by number to avoid drifting either — the 143-pin sweep as a report-only script, the leg's hand-copied rival loop, the under-counting refusal message) is recorded as owed to the issue, not silently dropped.




## H-0363 · The fourth base sync of `issue-433` met trunk's #494 and #500 syncs on one carried sentence — 64 hunks in this log and one in the hand-off, 39 spans where both parents had rewritten the same pointer and each side was true on its own tree: is the union keyed by row or by entry, whose spelling survives, and do the pinned rows get re-aimed?

- Id: `bash factory/next-decision-id.sh --prefix H factory/DECISIONS.md` answered `H-0363` and
  journalled it (`DECISION-ID H-0363 unit=conflict:498 branch=issue-433 (allocator,
  factory/DECISIONS.md, REFRESH 75s union)`), asked after `git fetch --prune origin` and before the
  checkpoint this entry names. A mid-round re-read answered `REFRESH-BLIND 378s union` and was
  journalled too — both answers on the record, the blind one never taken as the grant — and the
  allocator was re-read with this entry in the working file immediately before the commit.
- Question: the supervisor's own `git merge origin/main` had already failed in this tree, and the
  live read said `OPEN`, base `main`, `reviewDecision APPROVED`, `mergeable CONFLICTING`,
  `mergeStateStatus DIRTY`, checks green. Sixty-four hunks sat in this log — thirty-nine of them a
  single carried sentence holding each parent's digits, its own revision-pin, or a wider anchor cut
  into the same pointer — and the hand-off collided in its head region because both parents had
  re-headed the same base head. Does the union key by row or by entry, does a side win where both
  sides' digits are true where they were written, and do trunk's pinned hazard rows get re-aimed
  onto this tree?
- Options: keep our side per hunk and call it done; costs: this branch's bare row-number spelling of
  the hazard pair is exactly what trunk's later rounds re-pinned, because the pair's copies are
  byte-identical under the gate's own normalisation and no fragment makes a cited row unique — so our
  side ships pointers this round's own tree refuses — and it drops trunk's seven ids this branch never
  saw (`H-0348`, `H-0350`, `H-0353`, `H-0357`, `H-0359`, `H-0361`, `H-0362`), #301's defect in the
  other direction | keep their side; costs: this branch's four ids since the merge base (`H-0351`,
  `H-0354`, `H-0355`, `H-0360`) are published entries, and deleting a published record is the failure
  `H-0180` refuses | replay the row-level git union the earlier rounds used; costs: every resolution
  was a read of its own merged tree (`H-0279`), and a row-union emits both parents' digits in both
  rows, so the same row would assert two different landings thirty-nine times | re-aim every
  coordinate onto today's tree, pinned or bare; costs: the pinned rows are claims about the tree they
  name (`H-0177`'s pointer-versus-claim test) and `H-0362` pinned the hazard pair as its measurement
  that lengthening is impossible; a bare re-aim of them lands in `H-0361`'s indeterminate bucket,
  which the shipped gate refuses outright | adjudicate the 64 hunks by hand; costs: that is the shape
  whose double-asserted rows the replay option refuses, and one deterministic id-keyed splice whose 39
  hand-off spans are logged with both parents' rows beside each other beats 64 silent picks | an id-keyed three-way union at entry level — ids one side lacks are carried byte-kept; ids both sides edited are merged span by span against the merge base as ancestor: a span byte-equal to one parent's base takes the other parent (35 spans), a span differing from both sides by digits alone takes this branch and enters the gate's re-aim pass (30 spans), a span neither relation reaches takes trunk's revision-pinned spelling (39 spans across 32 entries); then every bare coordinate the merged tree refuses lands on the row the shipped gate's own refusal prints, digits-only, anchors byte-kept; costs: the gate must run to silence after every further move of either file, so no head edit may follow the re-aim, and the 39 manual spans are judgement that must each be logged with both parents' rows beside it | park the
  branch for a person; costs: the resolution IS the ticket, the supervisor cannot merge CONFLICTING,
  and triage re-dispatches the class anyway
- Chose: an id-keyed three-way union at entry level — ids one side lacks are carried byte-kept; ids both sides edited are merged span by span against the merge base as ancestor: a span byte-equal to one parent's base takes the other parent (35 spans), a span differing from both sides by digits alone takes this branch and enters the gate's re-aim pass (30 spans), a span neither relation reaches takes trunk's revision-pinned spelling (39 spans across 32 entries); then every bare coordinate the merged tree refuses lands on the row the shipped gate's own refusal prints, digits-only, anchors byte-kept; costs: the gate must run to silence after every further move of either file, so no head edit may follow the re-aim, and the 39 manual spans are judgement that must each be logged with both parents' rows beside it
- Why: Tie-breaks: 1 stdlib only, no new dependency, nothing user-visible; 2 does not apply, this decides no lockout; 3 decides the side-keeping and parking options — each deletes somebody's published record or somebody's measurement; 4 (fewest files) is this choice — the two files the conflict named, nothing else; 5 a single merge commit reverts whole; 6 (convention) is this PR's own rounds one to three and `H-0353`/`H-0362`'s pinned-repair convention on trunk.  354 ids unique and ascending — the order arm at `scripts/check-decisions.py:252` "is out of order (%s came before it)"
  leaves exactly one seat per id — of which 306 are byte-kept from a
  parent and 48 recomposed by span: 39 of those recompositions equal one parent byte for byte span by
  span, 9 (`H-0172`, `H-0206`, `H-0208`, `H-0210`, `H-0216`, `H-0237`, `H-0263`, `H-0268`, `H-0276`)
  mix spans because both sides edited different sentences of one entry, and no span is authored —
  every run is verbatim from a parent. The gate then did the digits: its first pass refused 72
  pointers as "point at text that is not there", printed a landing for each, and a second pass showed
  `classify()` answers 0 rows in the `indeterminate` bucket on these bytes; all 72 were re-aimed
  digits-only in one simultaneous pass over 58 rows, each destination opened on its quote before its
  digit was written. No refusal ever named `NEXT.md` — taking trunk's pinned spelling for the manual
  spans had already retired every stale bare hazard-pair pointer, which is the whole argument for the
  pinned side made arithmetic instead of argued. The ratchet is unmoved: the number at
  `2adea1ba:scripts/check-decisions.py:1083` "citations that owe an anchor; may only fall" ships at 589 and the
  merged corpus answers 589 owing, so this entry and this merge book no rise. The zero-swallow census
  ran over all seven merged paths against both parents, pins stripped and digits folded: this side's
  69 absent rows are 63 base rows the other parent reworded (the auto-merge applied the reword) plus
  6 this adjudication replaced — one spent head and five re-aimed rows; trunk's 19 are 4 base rows
  this branch had already reworded plus 15 this adjudication replaced — one spent head and fourteen
  re-aimed rows; zero unaccounted swallows either direction. The rows no parent authored are eighteen
  in the hand-off — this round's head and its three sections — and one here: `H-0177`'s Why row, whose
  re-aim `866`→`1056` grew a digit no parent's shape held. The hand-off is re-headed by convention:
  this round on top, this branch's round-3 head and trunk's `issue-440` round-2 head demoted in place
  to `## Record —` with every body byte-kept, trunk's `issue-428` Record stack carried beneath whole.
  One disclosure in this entry's own shape: the first census script listed three paths
  (`scripts/check-selftest-shape.py`, `scripts/check-decisions-lib.py`, `docs/agent-factory.md`) as
  "gone in the merge"; all three are absent from the merge base, from both parents and from the merged
  tree — that line was the script's over-broad path list, not a merge event, and the seven real
  merged paths above are what the census actually adjudicated.
- Checkpoint: e23b11a
- Effect: one merge commit of `origin/main` (`7ebb4fa`, merge base `cd2fa79`, the #494 and #500 merges
  inside it) carrying `Decision: H-0363` in the commit itself, over the two conflicted files;
  `factory/selftest.sh`, `scripts/check-decisions.py`, `docs/factory.md` and
  `.opencode/skills/factory/SKILL.md` auto-merged, and trunk's new leg file
  `factory/selftest.d/000-split-merge-clean.sh` arrived with them. Gate on these bytes: `check-decisions`
  rc 0 at 433 entries, 1394 citations read, 589 owing an anchor (the ratchet, unmoved)
  and 0 refused; `bash scripts/check-next-md.sh` rc 0 with `NEXT.md` at 4917 lines, one heading;
  `python3 scripts/check-close-verb.py NEXT.md` still rc 1 on the carried hazard rows — re-measured on
  `git show origin/main:NEXT.md`, which answers the identical four lines at rc 1, so the refusal is
  trunk's, carried, disclosed and owed, not this merge's. `make verify` and `make check-mutations`
  verdicts ride the pull-request body as receipts with their read-backs, never here (#1180); the
  post-push review-state read rides there too (#269); merging stays the supervisor's.

## H-0364 · The allocator consumes its own journal: an id already journalled is taken while its branch lives, a claim expires with its branch, and the answer names what it stepped over and whose it was · issue #442

- Question: #442 measured the allocator writing a `DECISION-ID` claim line and then consulting
  nothing of the sort: the taken-set was log headings, a heading lands only when the unit commits,
  and the window between -- up to a whole `FACTORY_TICK_TIMEOUT` -- let one id reach three units in
  53 minutes, once on a `REFRESH 0s union` read. What does a journalled allocation cost the next
  reader, and for how long?
- Options: a journalled id is taken while its branch exists as a ref, expiring on branch existence |
  a claim is bounded by a clock window on the journal (`FACTORY_LOG_TAIL`-shaped) | dispensing ids
  at claim time, a lease the unit must redeem | staying blind and only reporting step-overs after
  the answer
- Chose: a journalled id is taken while its branch exists as a ref, expiring on branch existence
- Why: the clock loses to the ref on both edges, and the clock was the issue's own alternative: a
  live unit may legitimately outlast any fixed window, so the window either eats a working unit's
  id or outlives the dead -- while `issue-365`, the ticket's expiry case, is exactly a claim whose
  branch never existed, dead by the only signal the claim itself emits. Claim-time dispensing is
  not reopened: #345 refused it and measured why (`H-0195` "claim-time dispensing loses to
  measurement, not taste"), and this repair stays a read -- no reservation is minted, nothing is
  written early, and a claim journalled on another machine stays invisible exactly as a heading
  there does. Report-only loses because the collision still spends a full unit before
  `check-decisions` refuses the second entry -- the loser re-aimed 284 citation coordinates on the
  branch that found this. Same-unit idempotence is not a cost here: `unit=` is the key the line
  already carried, equality with `FACTORY_TICK_UNIT` keeps the owner its id, and #320's re-read is
  a leg, not a hope.
- Checkpoint: 3bcc9b7
- Effect: one commit carrying the claim read in `factory/next-decision-id.sh`
  (`factory/next-decision-id.sh:663` "claim_scan # the call is the read: the journal is asked before the answer is handed out"),
  the five polarities #442 asked for in
  `factory/selftest.d/442-journal-claims.sh` -- (a) two units one journal answer different ids,
  (b) one unit two reads keep their id, (c) a claim with no branch stops being taken, (d) the map
  reads the journal file, (control) the neutered call reproduces the collision verbatim -- and a
  `docs/factory.md` section appended at EOF so no existing citation pointer moved. Gate verdicts
  ride the pull-request body as receipts with their read-backs, never here (#1180); merging stays
  the supervisor's.

## H-0365 · The flag census asserted a range it could not read and the position test called a continued argument a command: split at unquoted control operators, retire names that store `$?`, judge position on the folded command · issue #447

- Id: `bash factory/next-decision-id.sh factory/DECISIONS.md` answered `H-0365` and journalled it
  (`REFRESH 0s union`), asked after `git fetch --prune origin` and before the checkpoint this entry
  names, and re-read immediately before this commit with the entry already in the working file —
  same answer, `REFRESH 165s union`, no PENDING line, nothing taken above the number held.
- Question: the shape guard printed `$X only ever holds 0 or 1 here` and appended the repair
  `Say [ "$X" = "1" ]` from a census anchored at the line head, so the status-capture idiom —
  `rc=0` opening a line where the anchored regex can see it, `cmd >out 2>&1 || rc=$?` hiding the
  write that decides the range — made an assertion about a value out of the initialiser alone.
  Measured 21 Nov against the shipped guard on this tree: 18 of the 55 names it called flags carry
  a real exit status through a mid-line `|| name=$?` (`proc_rc`, `rc_tick`, `sup_repair_rc`,
  `pos_rc`, `unit_rc`, `inst_rc`, `stop_rc` among them), and this repository's own suite compares
  `proc_rc` against 3 and against 8 — the file contradicts the sentence the guard prints about that
  name (the ticket measured 17 of 41 on `main` on 18 Nov; the tree has grown since). The same scan
  read one physical line at a time: a continued row's head is its indentation, indentation strips
  to nothing, the empty head is a member of the set that opens real commands, and the guard refused
  the house `printf '… %s …' \` continued onto `"$flag" "x"` — bash runs that printf; the variable
  is data (the ticket's leg A). How wide does the census read, what happens to a name whose range
  cannot be read, and how does position wake up without silencing the continuation that really is
  commanded?
- Options: narrow the census and blunt the message: keep the head-anchored assignment read and
  strike the 0-or-1 clause from the sentence; costs: the 18 status variables stay classed as flags
  and keep receiving the appended repair, so `[ "$X" = "1" ]` still converts their real contracts
  (`= 3`, `= 8`) into tests that are silently false — #440's wrong-advice-as-a-green-check with a
  hedged lead-in | widen the anchored regex only, so an assignment may follow anything on the line,
  and never cut the line; costs: the value then runs to end of line — `rc=$? ; echo hi` reads its
  value as `$? ; echo hi` and `x=1; y=2` never says `1` — so every mid-line flag write
  mis-classifies as other by accident and retires names the guard could have kept | read every
  write the line holds and judge position on the whole command: split the line at the shell's
  control operators that live outside quotes, match each segment head against the assignment
  shapes, let any name whose writes store `$?` classify as other and drop out of the census, and
  fold backslash continuations into one logical line joined with one space, carrying a
  per-character owner map so a finding still names the physical row the use sits on | exempt the
  empty head for rows that continue an open command and leave the rest of the position reading
  alone; costs: measured 21 Nov, `test -f x && \` continued onto `"$flag"` runs the flag for real,
  and an empty head cannot tell that continuation from an argument one, so the exemption silences
  the commanded row as thoroughly as the false one | parse the shell with a third-party parser;
  costs: a dependency is the user's (#856), `make verify` would carry it into every edit round,
  and nothing in the deny-table witness set could install it.
- Chose: read every write the line holds and judge position on the whole command: split the line at
  the shell's control operators that live outside quotes, match each segment head against the
  assignment shapes, let any name whose writes store `$?` classify as other and drop out of the
  census, and fold backslash continuations into one logical line joined with one space, carrying a
  per-character owner map so a finding still names the physical row the use sits on
- Why: Tie-breaks: 1 separates only against the parser, which dies at that rule; 3 decides the
  shape of both halves — a guard that cannot read a range goes SILENT (the name leaves the census
  and no sentence is printed about it), which is the rule #440 asks for, and the fold keeps the
  false shape red while accepting the true one: `continued-cmd.sh` (refused) and
  `continued-arg.sh` (accepted) now ship in the guard's own `--self-test`, which `make verify`
  already runs, beside the ticket's leg-B pair with its precondition asserted first — `pre.sh` must
  keep its census bite before `hid.sh` may prove the change. The rivals lost on measured ground:
  the struck-sentence option keeps shipping `[ "$X" = "1" ]` advice to 18 status variables; the
  regex-widen option mis-reads values as just shown; the exempt-empty-head option drops the
  `&&`-continued row leg A names. The census drift was audited both directions, not asserted: the
  set moved 55 to 53 — 19 names retired, the 18 that carry `$?` plus `open`, which
  `factory/selftest.sh:18213` "local open=$1 committed=$2 d" assigns to whatever a caller passes —
  and 17 enlisted that the head-anchored read had never seen (`local`-prefixed writes, a case arm,
  and the `cmd && X=1 || X=0` spelling). Every enlisted name was re-audited against a grep of all
  textual `NAME=` writes in the tree and holds only 0/1 writes; the class the ticket measured —
  names classed as flags while carrying a real exit status — is now 0, and the tree verdict is
  unchanged at 0 problems before and after. The repair
  measured its own first draft: the naive delimiter split enlisted a `skip` flag from a `skip=1`
  inside the awk program at `factory/selftest.sh:24288` "/^factory_verify_closure\(\) \{/ {print"
  — a write no shell performs, and the enlisting direction is the one "other-is-only-silence" cannot cover —
  so the splitter tracks quoting, and both directions of that slip ship as `--self-test` controls.
  Two blind spots stay disclosed rather than claimed away: a multi-assignment `local a=1 b=$?` line
  still exposes only its first name to the assignment match, which is pre-existing behaviour of the
  single-match reader, and a write inside `$(...)` counts for retirement even though the parent
  never sees it — retirement is silence, the conservative side. The position machinery is the
  house's own: this file already reads continuations for the #329 split-literal guard, and the
  readers this repair adds, `2adea1ba:scripts/check-scripts.py:114` "def _segments(cut):" and
  `2adea1ba:scripts/check-scripts.py:290` "def _logical_lines(text):", sit beside it. The repair also moved
  a coordinate the log had pinned: `scripts/check-scripts.py` grew 192 lines before the shell-files
  walker, so H-0348's pointer to it was re-aimed from line 216 to line 408 in the same commit, its
  quote re-opened first. A local adversarial round before the push found four fail-open seams and
  one false refusal in the first fold, each reproduced against `origin/main` and each now a
  `--self-test` leg: rows bash does not continue — an even trailing backslash run, a backslash
  escaping trailing whitespace, a backslash behind an unquoted `#` — folded as continuations and
  silently blessed fresh commands the pre-#447 guard caught; `&` and `|&` were missing from
  `COMMAND_WORD_BEFORE`, so the async operator's continued spelling went silent too; and a comment
  behind a continued command was scanned as code. The fold now asks a quote-tracking walker
  (`_continues`, `_comment_cut`) instead of `endswith`, and `NAME+=value` retires a name — it
  stores a status or ARITHMETICALLY adds, so even `+=1` can carry a flag past 1. Blind spots stay
  disclosed rather than claimed away: a multi-assignment `local a=1 b=$?` line still exposes only
  its first name to the assignment match (pre-existing single-match behaviour), a write inside
  `$(...)` counts for retirement even though the parent never sees it — retirement is silence, the
  conservative side — and writes outside the `NAME=`/`NAME+=` family (`read -r NAME`,
  `printf -v NAME`) are still invisible to the census; re-run at this commit over every
  unquoted segment of the shipped scripts: 0 sites of that family for any census name (the
  only grep hit is the English word `read` inside a quoted echo sentence).
- Checkpoint: 8b3cf50

## H-0367 · A host-dependent fixture takes the guard that asks the shipped discovery itself, from the fixture's own path, and answers SKIP with #371's one condition and one message · issue #448

- Question: #371's guarded in-repo matrix left two FAILs of one shape and one host condition (measured on `ffb0c43`, sanitized env, `TMPDIR` pointed inside a repository checkout: `975 passed, 2 failed`, git 2.53.0). Both fixtures are paths git must not read as a checkout -- a planted empty `.git` under `$FACTORY_TREES`, a plain `ghost` directory naming an install -- and both read THROUGH the enclosing repository the moment one exists: measured on git 2.53.0, from a planted empty `.git` inside a repository `rev-parse --git-dir` and `--abbrev-ref HEAD` answer the enclosing path at rc 0, while the same shape under no repository answers `fatal: not a git repository` at rc 128. So the tick's own read names a real tree, the `DELIVERED-TREE-UNREADABLE` row is never written, the unreadable arm counts, and the streak moves -- a FAIL about where the scratch sat, not about the shipped code. When does such a leg say SKIP, and against what condition?
- Options: wrap the claim in the shipped #371 guard -- same condition, same message, asked of the fixture path | pin discovery away with `GIT_CEILING_DIRECTORIES` over the fixture tree | move both fixtures out of `$TMPDIR` to a root that is no repository | leave the FAILs and document the host restriction in `docs/factory.md`
- Chose: wrap the claim in the shipped #371 guard -- same condition, same message, asked of the fixture path
- Why: the ceiling is the stronger mechanism and loses on what the legs actually run: every process inside them is the shipped tick inheriting the suite's environment, and a ceiling the suite sets and no shipped timer ever does makes the leg test an environment nobody ships -- discovery pinned by the test bench, not by the host. Moving out of `$TMPDIR` escapes the operator's scratch placement -- exactly the thing #371's guards exist to honor -- and abandons the cleanup contract that roots every fixture under `$work`. Documenting the FAIL keeps the cost #448 opened with: an operator points scratch at a repository and is sent to read `factory/common.sh` for a problem the environment made. What won is what the log already owns: the guard asks `git -C <path> rev-parse --git-dir`, the shipped read's own discovery, from the very path the fixture stands -- for the ghost, which the predicate builds after the claim opens, from the predicate's own root, because the nearest `.git` above any path under it is the ghost's -- so the guard cannot disagree with the leg it skips, and the message is #371's one line, not a third wording.
- Checkpoint: face774
- Effect: two claims in `factory/selftest.sh` wrapped in the guard, no shipped read changed -- `proc_leg` behind `factory/selftest.sh:12886` "printf '  SKIP  %-34s $TMPDIR is inside a work tree\n' 'the stale entry under the trees root'", and `gen_leg` behind `factory/selftest.sh:21689` "printf '  SKIP  %-34s $TMPDIR is inside a work tree\n' 'an activation that saw nothing'"; a FAIL that flips to `ok` on a plain host is a fixture escaping its enclosing repository, which is exactly the verdict these two lines refuse to render on such a host. The residual-class matrix the ticket asks for (the two `TMPDIR` states x the two environment states, bare and worktree, before and after) rides the pull-request body as receipts with their read-backs, never here (#1180). One disclosure in this entry's own shape: this unit's first baseline printed 29 FAILs and a crash, and the cause was the environment, not the tree -- the supervisor's scratch directory name embeds a `:` (`plock-unclaimed:448-XXXX`), which splits the `PATH="$shim:$PATH"` entry every `shim_install` leg depends on; measured 21 Nov, a shim planted under a colon-bearing path is not found (`command -v git` answers `/usr/bin/git`) while the colon-free control finds it, so a debug run pointing `TMPDIR` at a minted scratch reproduces a shadow class that is neither this ticket nor #371's; it is named to the queue as sibling issue #503, not fixed here. Merging stays the supervisor's.

## H-0370 · The branch carries a number and the body must name it back: `check-close-verb.py` refuses a body on an `issue-<N>` branch that names N with nothing, and a bare `#N` link is not a name-back · issue #457

- Question: #457 measured the pull request that delivered #375 while its body named that ticket
  with nothing. Re-derived 21 Nov from the live merged body: `#375` occurs zero times -- `375`
  occurs three times, twice as the branch string `issue-375` and once as a coincidence inside a
  quoted `factory/selftest.sh` line number -- GitHub registered no closing reference at the merge,
  `factory/triage.sh` counted the merged pull as claiming nothing (correctly, by its design), and
  a fresh unit was dispatched onto the ticket eight minutes after its delivery. Every reader of
  claims in the loop asks at merge time; nothing at write time required a body to name the ticket
  its own branch carries. What closes the window, and where?
- Options: unit-side refusal in `scripts/check-close-verb.py`: the same call that scans a body for
  forbidden closer derivations refuses, on a branch whose name claims a number, a body naming that
  number with nothing -- and a bare `#N` is not a name-back | supervisor-side: `factory/triage.sh`
  reports an OPEN pull whose head branch is `issue-<N>` and whose body names N with nothing, so a
  body edited after create is still caught | both halves in one unit | prose only: the skill tells
  writers to name their ticket and no code reads name and body together
- Chose: unit-side refusal in `scripts/check-close-verb.py`: the same call that scans a body for
  forbidden closer derivations refuses, on a branch whose name claims a number, a body naming that
  number with nothing -- and a bare `#N` is not a name-back
- Why: the checker is already the write-time gate the delivery contract makes every unit run
  against the body file before `gh pr create`, so the refusal needs no new call site -- and the
  Step 5 instruction to run it in the worktree is exactly where a HEAD read has an answer. The
  bare-link exclusion is the fact the tool has always printed as its escape hatch ("a bare `#N`
  here is a reference this tool does not look at"); #454 wore that shape, so the same fact now
  refuses it. Losses, all named: a branch whose name lies about its ticket passes while the body
  matches the lie, because the leg reads the name and not the intent; a body edited after create
  to drop the reference is re-checked by nothing -- only the supervisor-side arm catches that, and
  it loses because it touches the supervisor, which `AGENTS.md` "The queue belongs to the
  supervisor" assigns to whoever installed the timer, outside any unit's fence; a branch not named
  `issue-<N>` claims nothing, so triage-claimed deliveries on other branch spellings stay outside
  this leg, which is why the hand-off keeps that row owed. Prose-only loses because #457 IS the
  prose that did not hold.
- Id: `bash factory/next-decision-id.sh factory/DECISIONS.md` answered `H-0370` after
  `git fetch --prune origin` (the journalled line reads `REFRESH 1s union`), with stderr
  `STEPPED-OVER H-0368 -- journalled 2026-11-21T15:20:30Z by unclaimed:448, whose branch
  issue-448 still exists` and `STEPPED-OVER H-0369 -- journalled 2026-11-21T16:13:09Z by
  unclaimed:456, whose branch issue-456 still exists`. The pre-commit re-read, taken after this
  heading was written, answered the moved digits WITH the PENDING exculpation the contract
  promises: `PENDING H-0370 is in factory/DECISIONS.md and on no ref this clone can see` …
  `if H-0370 is the entry you are about to commit, H-0371 above it is what a SECOND entry would
  take, not a claim on yours: keep the id you already took` -- so this commit keeps H-0370 and
  H-0371 is nobody's claim here.
- Checkpoint: 4051831
- Effect: `scripts/check-close-verb.py` gained `BRANCH_ISSUE`, `branch_numbers`,
  `unnamed_branch_numbers`, `current_branch`, a `branch` argument to `report` with the refusal
  sentence and exit code, and `--branch NAME` parsing that `--branch ''` silences and
  `--span-blind` never reads -- self-test now carries eleven branch-name rows, ten name-back
  rows and four report rows; `factory/selftest.d/457-branch-body-claims.sh` is six new legs,
  its fixture leg first pinning the premise that `rev-parse --abbrev-ref HEAD` answers on a
  *committed* fixture branch (an unborn HEAD answers 128 with "HEAD" on stdout, measured 21 Nov,
  and the checker refuses to guess a branch it cannot read), and falsified 21 Nov against a
  scratch copy with `or missing` deleted from the verdict: the four refusal legs went red while
  the prose still printed and the three controls stayed green. `NEXT.md` and
  `.opencode/skills/factory/SKILL.md` gained EOF sections so no existing line moved. Gate
  verdicts ride the pull-request body with their read-backs, never here (#1180); merging and
  the supervisor-side row stay the timer owner's.
