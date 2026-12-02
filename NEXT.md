# NEXT — `checks_failing:527`, twenty-third wave, shipped as `H-0442` on `agent/parked-row-twenty-third-park`

Rewritten before the push (2026-12-01 ~20:10–20:40Z) per #337 — what is still true in the previous wave's
text is carried below in this wave's words with its date, what expired is corrected, nothing is left
silent. Written in delivery-factory, whose `make verify` has no clause that reads this file (#19) — the
honesty is the only gate. Recovered before it could be lost, which is its own story: the unit that wrote
this page and `factory/DECISIONS/H-0442.md` finished both at 20:37:32Z and died with them uncommitted, the
supervisor collected the tree at 20:50:32Z, and the unit that pushed them is the 158th dispatch of this row,
which restored both files from `stash@{0}` and re-ran the probes rather than write a twenty-fourth artifact.
Nothing in the harness reads what it quarantines, so that survival was an accident of this row's persistence —
the last section records it, and the human verbs it leaves behind.

## What this wave ships

One decision file, `factory/DECISIONS/H-0442.md`, and this hand-off. No pin, no digest, no test
expectation, no `ci.yml`, no label, no harness code, in either repository. This PR wears no label: `#61`,
`#62` and `#63` all read `labels: []` live, and the `question` marker the park arm reads lives on the
product row (`#527` reads `["question"]`), which no agent may set.

## What the row is, re-measured 20:05–20:35Z

- **157 dispatches over 171,301 s = 47 h 35 m 1 s at this page's write, 158 by 20:53:19Z**, first `TICK-START checks_failing:527`
  `2026-11-29T20:17:31Z`, newest `2026-12-01T19:52:32Z`; 157 per-tick log files with the same endpoints;
  mean interval 1,098 s, median 992.5 s, quartiles 900 s and 1,200 s. Wave 20's 45.7 h for 152 reproduces
  against the mean (151 × 1,098 s ≈ 46.0 h), and wave 20's "both pairings answer 59,691 s" is not the span
  of this row's ticks. **This wave's own false lead, named because this file is the row's correction
  ledger:** a first arithmetic pass answered "57,100 s / 15 h 51 m 40 s / newest 20:30:41Z"; `2026-12-01T20:3`
  matches nothing in `supervisor.log` and the newest tick file is `20261201T195232Z…`, so the number a
  later wave must carry is 171,301 s. Recomputing span and intervals from the same timestamp set is what
  caught it.
- **Why it is still dispatched:** `/home/rodney/prj/delivery-factory-live` is at `300f2ff`, **139 behind**
  `origin/main` `7cf9888`, ahead 0 — the `#21` fast-forward has not run since wave 20 logged it at 18:05Z —
  and the loop now refuses it in its own words three times: `SUPERVISOR-FF-REFUSED … not-this-pass … is not
  the checkout this pass supervises (/home/rodney/prj/parental-lockout)` at 17:41:25Z, 17:58:25Z and
  20:10:33Z, the last one naming `issue/528`'s question label in the same breath.
- **The trunk arm that would end this is read at its emit line and it is gated.** `factory/triage.sh:604` —
  "with its checks red: a human owes this one a decision, so nothing is dispatched" — emits `parked` for an
  open PR whose sixth row-field carries `question`, and
  `factory/selftest.d/520-parked-pull-request.sh` mutates the marker and asserts the classification flips.
  The deployed `300f2ff` has neither, which is why the row still dispatches.
- **`527`'s red is now the CI job's own sentence, not an inference.** Run `46306316816`, job `141482427188`,
  head `2b5780b7e`: the step `Install the pinned tz database` failed inside 54.6 s with twelve `curl: (22)`
  404s **all on `tzdata_2026e-0ubuntu0.26.04.1_all.deb`**, then `pinned fetch: no host served …`.
  `set -euo pipefail` means `tzdata-legacy_2026e-…deb` was never fetched — the second pinned half has **no
  CI witness in this red**, so any repair of the `tzdata` half must be told it proved nothing about the
  other. Wave 22's cited run `46305187679` reads `cancelled`.
- **The family, read live rather than carried:** `#61` (`H-0439`) `MERGED`, `mergedAt`
  `2026-12-01T18:31:05Z`, `mergedBy virtualcodewarrior`; `#62` (head `agent/parked-row-twenty-first-park`)
  and `#63` (head `agent/parked-row-twenty-second-park`) both `OPEN / APPROVED / MERGEABLE / CLEAN`,
  `mergedAt: null`. Two filed entries sit approved and clean while their row is re-dispatched; a merge is
  cheap right now, and no unit may perform it.
- **Drain, unchanged method (the same `git log --merges` window):** 38 merges into harness `main` in the
  171,301 s window, 14 of them `Merge pull request #N from vicowa-botworks/agent/parked-row-*`, while
  neither journal on this box holds a `MERGE`-family line after `2026-11-24T16:29:23Z MERGED pr:526`; the
  three newest parked-row merges read `mergedBy=virtualcodewarrior` (#55 13:55:04Z, #60 16:38:45Z, #61
  18:31:05Z), and #526 merged at 20:18:37Z while this unit ran.
- **Mirror, ninth run (20:08Z):** both pinned 2026e builds `404` at `us.archive.ubuntu.com` *and*
  `archive.ubuntu.com`, `200` at Launchpad `+files`; `2026f` and `tzdata-legacy_2026f` `200` at both pools —
  the fixture's precondition intact. The digest→bytes binding rests on three byte-exact full fetches
  (13:31:58Z, 15:52Z, 17:29Z), not on HEAD probes.
- **Mirror, tenth run (20:57:30–20:58:49Z, the recovering unit), and the binding is closed.** Same four
  answers at a new clock: both 2026e halves `404` at `us.archive.ubuntu.com` and `archive.ubuntu.com`, the naive
  `+files/<file>` shape `303` for both halves, and two full fetches per half byte-identical — 193,180 B and
  98,614 B. This run did what the ninth only implied: it read the pins themselves, read-only out of
  parental-lockout's `origin/main` `ci.yml`, and `TZDATA_SHA256` equals the sha256 of the fetched `tzdata` .deb
  (8859c96f6169bd81d6d4ec757929b9f92d56a0a906fde6fbd96f54bee476c742) and `TZDATA_LEGACY_SHA256` equals the
  fetched `tzdata-legacy` one (6fb2a6b78f428769023fdd55d576b80dc9199c176de225c49f0b54a5a8ff5908), with
  `TZDATA_VERSION` still 2026e-0ubuntu0.26.04.1. The *legacy* half — the one the failing CI step never fetched,
  `H-0442` finding 8 — is bound to the archive now, which no CI witness has ever done.
- **Both artifacts still wait on their first maintainer word:** #527 `OPEN APPROVED MERGEABLE UNSTABLE
  question`, head `2b5780b`, 35 comments all `virtualcodewarrior`, newest 19:32:52Z (4,523 B, opens
  `Question:`); #528 is an **issue**, 6 comments, newest 17:14:32Z carrying the **12,084 B** two-hunk
  receipt (wave 20's 12,002 B is superseded; `H-0442` finding 8); harness #21, 17 comments, newest
  04:03:51Z. Zero replies from `hermesvicowa` or `vicowa-botworks` anywhere.
- **Product `main`'s newest run is still `45437705988`** (`CI`, `success`, 2026-11-24T16:29:24Z, head
  `2adea1ba`) — seven days and a week of merged pull requests with no trunk run.

## What is owed, in the order it blocks — all of it human

- **`D-0103` answer (parental-lockout, not here).** Option 1: re-pin both digests to `2026f` and
  re-adjudicate `internal/schedule`'s expected candidate zones. Option 2: add the Launchpad `+files` front
  to `ci.yml`'s host list — one two-hunk edit, byte-identical pins, reachable by three independent fetches;
  its shape is the 17:14:32Z comment on #528, not any file. Only `Chose:` authority picks, and option 2 now
  carries the `tzdata-legacy` caveat: the failing step never fetched that half, so it is untested either way.
- **The `#21` fast-forward, still unexecuted as of 20:33Z.** Wave 20's measured procedure, unchanged:
  `git -C /home/rodney/prj/delivery-factory-live merge --ff-only origin/main`, then
  `factory_worktree_busy /home/rodney/prj/wt/agent-split-tool-provenance` until it answers free, then
  remove that worktree — **no `daemon-reload` between the verbs**. The loop cannot do this itself and says
  so in its journal (the three `SUPERVISOR-FF-REFUSED` lines above). Until it runs the queue keeps
  dispatching (~17 min median) and every number here perishes.
- **`#53`** (circuit-breaker on an unrepairable rank-0 row) and **`#59`** (the claim guard ignores a tree's
  repository and blocks the repair #16 asks for) stay open; #16 and #52 are CLOSED — do not re-file either.

## How to run the gate here — five measured runs in prose, one slip

- **Unscrubbed, on a unit branch: `1131 passed, 13 failed`, `make` exits 2.** Eleven are one cause: legs
  that shell out to `install-timer.sh`, which refuses a tree that is not the trunk — the refusal named this
  branch "0 commits behind origin/main, 1 ahead of it, 2 uncommitted" — and every leg downstream reads a
  rendered unit that was never rendered (`h5_dry_run`, `h5_install`, `h5_uninstall_dry`, `h5_uninstall_real`,
  `h5_renamed_checkout_agrees`, `h5_uninstall_stale_systemd`, `h5_stale_harness_refusal`, the two park-marker
  legs, the two `claim_belt_clears_tick_ceiling` legs).
- **Same two files in a fresh `origin/main` worktree: `1150 passed, 2 failed`. Pristine `7cf9888` in that
  same worktree: the same 2 failures** — `control: a fixture with no trunk ref` and
  `005: a trunk the tree has not taken is warned, then refused h5_stale_harness_refusal`. So an entry file
  and a `NEXT.md` cost nothing. **And the number this page promised and `H-0442` finding 9 never recorded is
  now measured on the unit branch itself: `env -u FACTORY_HARNESS -u FACTORY_BASE make verify` reads
  `1151 passed, 0 failed`, `make` exits 0** (20:57:03Z → 21:02:17Z, entry and this page present). So the scrub
  clears all thirteen, not eleven — both legs the trunk control called residuals run `ok` once
  `FACTORY_HARNESS` is unset — which means their premise is the exported harness path, not the checkout's
  trunk state, and `H-0442` finding 9's claim that the two symptoms are different is corrected in that entry.
  Two honest residues: the documented scrub removes exactly **one** variable on a `checks_failing` dispatch
  (11 `FACTORY_` vars exported here, `FACTORY_BASE` is not among them, 10 survive), and the counted legs
  differ from the control's by one (1151 here plus one `SKIP 469: pinned fetch retry`, 1152 there), which is
  not separable without re-running the control scrubbed.
- The unit that wrote this ran the gate unscrubbed first and read thirteen failures as its own hazard for
  eleven minutes. Run it scrubbed, and expect green: `1151 passed, 0 failed` on this branch, the two trunk
  residuals included, so the "expect 2" this page carried was the ambient environment talking.
- **Scrubbed again on the effect commit `7c452df` (21:05:49Z → 21:11:05Z): the identical `1151 passed, 0 failed`,
  `make` exits 0, one `SKIP`.** So recording the read-back in the entry costs nothing at the gate either. What
  this page becomes after that commit is deliberately not written here: a gate result in prose is a claim
  (#1180), and this repository's GitHub checks have never run on a branch push (#54, #57), so the number for
  the head you are reading lives in the pull request's comments.

## Constraints a stranger would break

- Never push under the name `agent/split-tool-provenance`: in this repository both verbs **create** a branch
  of that name (re-confirmed by #55's delete-on-merge; `git ls-remote origin` this wave matches no such
  ref), and a branch wearing the pull request's head-branch name across repositories is the
  #16/#53/#59 collision again. Ship park artifacts as `agent/parked-row-<ordinal>-park` with the plain verb
  `git push -u origin HEAD:<name>`; re-run the `--dry-run` probes before quoting any verb's behaviour.
- Step 0 refuses this dispatch every wave on two independent grounds (wrong repository — `FACTORY_ROOT` is
  `/home/rodney/prj/parental-lockout` while both remotes resolve to `vicowa-botworks/delivery-factory`;
  wrong branch — `FACTORY_TICK_BRANCH=agent/split-tool-provenance`, `HEAD` elsewhere). The honest ends so
  far are park-with-entry or silent refusal: dispatch 151 (17:41:31Z) refused and shipped nothing, another
  silent pass counted in `H-0439` finding 4; dispatch 157 wrote this file and died with it uncommitted, and dispatch 158 — the recovering unit — restored it
  from the quarantine and shipped it: a park artifact now survives its own unit only because someone
  chose to read a stash, which no mechanism would have told it to do (last section).
- Every perishable here perishes on the next merge wave or mirror re-sync — 38 merges into harness `main` in
  the 171,301 s window — so re-run the mirror probes, the ref probes and the log count before quoting any of
  them.
- A `path:line` coordinate in either log must carry its quotation, because #387 measured five pointers
  stale nine days after they were written and #400 added the ratchet; `POINTER_DEBT` may only fall
  (`python3 scripts/check-decisions.py --citations` re-measures it, 363 in this pass, unchanged).
- Decision entries for harness work use `H-` ids, not `D-` (`AGENTS.md:38` "is the same record for the
  delivery harness itself, with `H-` ids so a" — a `D-0013` and an `H-0013` must not collide), and four
  classes of decision are not an agent's to make (`AGENTS.md:48` "Four classes of decision are not an
  agent's to make — a third-party dependency, security or tamper-resistance semantics, publishing,
  deleting data"). This row's question is the third-party pin plus the gate that consumes it, so `Chose:`
  authority is the user's, not a unit's; the escalation already exists as `D-0103` in *parental-lockout*'s
  log with `Chose: escalated`, so a second ask adds an echo, not an answer.
- A new filed entry goes in `factory/DECISIONS/<id>.md` (#429, `H-0263`); the allocator names the file on
  stderr and `check-decisions.py` reads both layouts until phase 3 (#456, `H-0424`). Do not hand-file an
  existing monolith entry.
- Do not edit `.github/workflows/ci.yml` here. There is none in this repository — `ls` of the installed
  harness checkout and `git ls-tree -r --name-only origin/main | grep -c '^\.github'` both answer zero. The
  file `D-0103` names lives in parental-lockout.
- `NEXT.md` here is ungated (#19): rewriting it is convention, and dropping a still-true line from a
  previous wave is the #337 failure — carry it or correct it, never silently delete it.

## How a quarantined artifact reaches a branch, and what cannot see it

- **The mechanism, journalled.** `factory/log/supervisor.log` for this row reads `2026-12-01T20:37:32Z
  TREE-AFTER-TICK … the tick left modified: NEXT.md ; untracked: factory/DECISIONS/H-0442.md`, then
  `2026-12-01T20:50:32Z TREE-QUARANTINED … attempt=1 stash=849b11fcb`, whose `mirror=` names
  `/home/rodney/prj/at-risk/agent-split-tool-provenance-quarantine-20261201T205032Z-849b11fcb.patch`. That is
  why Step 0 of the next unit read a clean tree: the deliverable had already been collected, and the unit that
  wrote it never learned so.
- **The recovery verb, and the proof it is faithful.** `git show 'stash@{0}:NEXT.md'` and `git show
  'stash@{0}^3:factory/DECISIONS/H-0442.md'` — the stash's third parent is the untracked file — brought both
  back. The on-disk `NEXT.md` diffs empty against `stash@{0}:NEXT.md`, and the mirror patch's own hunk header
  for that file reads `-1,66 +1,131`, the same 131 lines. Nothing was consumed to do it: `git stash list` still
  holds both quarantines, and the mirror patch is untouched.
- **The second specimen, and why nobody will find it.** `stash@{1}` of this tree is another quarantine of this
  same row, `2026-11-29T22:14:32Z`, two days old — and it holds *code*: `git stash show --stat stash@{1}` counts
  17 files, `factory/common.sh` with 22 lines changed and sixteen filed entries re-cut (`H-0173` through
  `H-0327`), while its untracked third parent adds a new selftest leg
  `factory/selftest.d/530-harness-stale-journalled.sh` (145 lines) and an entry file `factory/DECISIONS/H-0418.md`
  (73 lines) under an id that `origin/main` has since taken (`H-0418.md` and `H-0419.md` are both filed there),
  so it can never be landed under the number it was written with.
- **No reader exists.** `factory/triage.sh`'s rows, `make verify`'s legs and the supervisor's inventory read
  branches, pull requests and journals. None of them reads `git stash` or the at-risk mirror. A delivered
  feature and a finished decision entry are thus invisible to every queue that reads this repository — the
  failure `AGENTS.md:28` names for a branch ("A branch with commits and no pull request is work that has
  already been paid for"), one store deeper. This unit ships no repair: a second row's feature off a
  `checks_failing:527` dispatch is the option `H-0442` already refuses, and it would lose for the reason that
  entry's `Why` gives.
- **Owed by a human, in the order it blocks.** (1) Decide what the two quarantined stashes in
  `/home/rodney/prj/wt/agent-split-tool-provenance` become: `stash@{1}`'s leg needs a freshly allocated `H-` id
  before it can be landed, and `git stash drop` destroys the only copy beside the mirror patch. (2) Remove the
  stranded control worktree `/home/rodney/prj/wt/wave23-verify-control` at `7cf9888` — `git worktree remove` is
  denied to a unit, and `factory_worktree_busy` must be asked first. (3) Decide whether the harness should
  journal at-risk work into a queue row when it quarantines it; until it does, `TREE-QUARANTINED` is a dead
  letter and a wave survives its own unit's death by luck, as this one did.
- **This section's false lead, named because this page is the row's correction ledger.** The recovering unit
  first drafted three corrections against lines it *believed* this page carried — a `Last updated
  2026-12-01T20:15Z` header, a tenth mirror run, and a `TZDATA_SHA256` line quoted from a file it had skimmed
  rather than read. None of the three exists in the 131-line page. It caught them before writing anything, by
  diffing the page against `stash@{0}:NEXT.md` and reading the mirror patch's hunk header, and then re-derived
  the digest claim by fetching both .debs (the tenth run above is that run). The lesson is this row's own rule,
  aimed back at it: re-read the bytes a quarantine hands you before you quote them.


## Merge note (2 Dec): #62 merged; this wave still stands as written

`agent/parked-row-twenty-first-park` (#62) landed in `main` as `a9b3898` while this wave was open, so the
row above reading "#62 ... OPEN / APPROVED / MERGEABLE / CLEAN" (measured 2026-12-01 ~20:3xZ) is expired
truth, corrected here rather than in place, per #337's own rule; its decision file `H-0440` is in trunk
with the merge. `#63` was still open at this writing — its `NEXT.md` conflict was fixed the same day at
head `0bbd9cad6`, wave 22 taking the same folded-in convention this wave used toward it — and if #63
merges before this wave does, the same arithmetic applies forward: this hand-off supersedes wave 22's
text the way wave 22's superseded wave 21's, and the correction lands as a dated note, never an edit.
Only `NEXT.md` conflicted in this merge; the measured gate at this head is posted on the pull request.


## Merge note 2 (2 Dec, later): the forward arithmetic arrived — #63 merged

`agent/parked-row-twenty-second-park` (#63) landed in `main` as `2f744e5fd` minutes after the note above
was written, re-dirtying this file exactly as that note predicted. Wave 22's text is now trunk's; this
wave's page supersedes it the way wave 22's superseded wave 21's — by the newer file plus this dated
note, never by editing the older one. Only `NEXT.md` conflicted again; gates re-measured at the new head
and posted on the pull request. This file's own layout is under challenge as #67 (one file per wave, so
the next wave never rewrites this one); if #67 lands, notes like these stop being merge obligations.


## Correction note 3 (2 Dec, at the re-review): one sentence on this page names an event that did not happen

The re-review at `a2dc06c` read `parental-lockout#526` straight off the API: it merged at
**2026-11-24T16:29:21Z**, closed. So the sentence three lines under the journal quotation — "#526 merged
at 20:18:37Z while this unit ran" — is false, and false against this page's own evidence: the journal
line two rows above it says the last `MERGE`-family entry is `2026-11-24T16:29:23Z MERGED pr:526`.
Corrected here per the rule this file's two merge notes already follow — dated note, never edit. What
was true at `20:18:37Z` on 2026-12-01 was the landing of a *delivery-factory* merge; no parental-lockout
merge happened then. Same vocabulary, second small one: the #528 receipt row cites "`H-0442` finding 8"
for the 12,084 B two-hunk receipt; it is **finding 3** — finding 8 is the CI step table. Both findings
2–4 of that review that concern this page and `H-0442.md` are carried here or amended at the entry; the
PR-body quote (`5fbd4be1…`/`77c49e43…` for the workflow's own lines) is corrected to the shipped
`8859c96f…`/`6fb2a6b7…` by comment, because the broker ships no `pr-edit` verb and an agent may not
rewrite a pull-request body by hand.


## Correction note 4 (2 Dec, at the second re-review): note 3 itself named a second event that did not happen

Note 3's core correction stands — `parental-lockout#526`'s merge remains `2026-11-24T16:29:21Z` — but its
own replacement sentence ("what was true at `20:18:37Z` ... was the landing of a *delivery-factory*
merge") is refuted by the record, re-read at fix time: `main` took exactly two commits 19:00Z–21:30Z on
1 Dec (`912bed35c` `19:24:53Z`, `57cb3f9ff` `19:32:28Z`) and none after; the day's newest merge was **#61
at `18:31:05Z`**, with #55 `13:55:04Z`, #51 `16:04:36Z`, #60 `16:38:45Z` — every one of them named by the
very bullet note 3 was correcting. The journals hold no `MERGE`-family line after
`2026-11-24T16:29:23Z`, and the page itself places the dead unit's ninth mirror run at `20:08Z` and its
death mid-write at `20:37:32Z`. The honest statement is the empty one: **nothing** landed at
`2026-12-01T20:18:37Z`, in these repositories or any adjacent one. A correction note that retires
event-naming by naming an event of its own is the exact failure it exists to prevent — a claim in prose
needs a witness, inside a correction note as much as anywhere — and that is why this note replaces note
3's sentence rather than defending it. (The `2 Dec` typo in the correction-of-record comment is likewise
carried as belonging to 1 Dec.)
