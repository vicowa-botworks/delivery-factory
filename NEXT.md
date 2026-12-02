# NEXT — `checks_failing:527`, twenty-fourth wave, shipped as `H-0443` on `agent/parked-row-twenty-fourth-park`

Rewritten before the push (2026-12-01 ~21:34–21:45Z) per #337 — what is still true in wave twenty-three's
text is carried below in this wave's words with its date, what expired is corrected, nothing is left
silent. Written in delivery-factory, whose `make verify` has no clause that reads this file (#19) — the
honesty is the only gate.

## What this wave ships

One decision file, `factory/DECISIONS/H-0443.md`, and this hand-off. No pin, no digest, no test
expectation, no `ci.yml`, no label, no harness code, in either repository. No comment written on #527,
#528 or #21: three asks sit with zero words from a second author, and a fourth echo is not a renewal.

## What the row is, re-measured 21:34–21:36Z

- **159 dispatches over 177,240 s = 49 h 14 m 0 s at this page's write**, first `TICK-START
  checks_failing:527` `2026-11-29T20:17:31Z`, newest `2026-12-01T21:31:31Z` (this unit). The span
  reconciles with wave twenty-three's published 171,301 s at tick 157 by arithmetic on timestamps, not
  by copying: 171,301 + 5,939 = 177,240. Carrying that cross-check forward is how a later wave tells a
  live number from a transcribed one.
- **Wave twenty-three shipped.** Harness #64 (`H-0442`, head `agent/parked-row-twenty-third-park`)
  reads `OPEN APPROVED MERGEABLE CLEAN` live at 21:34Z — the recovering unit opened the PR after its own
  page was written. Family: #61 `MERGED` (`2026-12-01T18:31:05Z`, `mergedBy virtualcodewarrior`),
  #62/#63/#64 open, approved, clean, unmerged. Three filed entries wait on a human merge while their
  row is re-dispatched every ~17 min.
- **Why it is still dispatched, re-read:** `/home/rodney/prj/delivery-factory-live` is at `300f2ff`,
  `rev-list --left-right --count HEAD...origin/main` reads `0 139` against `7cf9888` after this pass's
  own fetch, and `SUPERVISOR-FF-REFUSED` now writes once per activation — newest four at `19:18:31Z`,
  `19:52:31Z`, `20:50:31Z`, `21:31:31Z`, each the same `not-this-pass … is not the checkout this pass
  supervises (/home/rodney/prj/parental-lockout)` sentence, each beside a `TICK-START` of this row.
- **The trunk arm that would end this is gated on the human fast-forward, re-grepped on `7cf9888`:**
  `factory/triage.sh:604` "with its checks red: a human owes this one a decision, so nothing is
  dispatched" parks a `question`-labelled red PR; the deployed `300f2ff` has no such arm, which is why
  the ticket this unit received was composed by the deployed binary — its parenthetical
  `(UNSTABLE)` is `mergeStateStatus`, GitHub's merge-eligibility enum, not a check conclusion (the
  check's own conclusion is `FAILURE`; settled in `H-0442` finding 2, unchanged).
- **`527`'s red, read whole from the rollup at 21:34Z:** run `46306316816`, job `141482427188`, job
  name `verify`, `conclusion FAILURE`, completed `2026-11-29T20:25:46Z`, head `2b5780b7e`; the other
  four jobs `SUCCESS`; `reviewDecision APPROVED`, `mergeable MERGEABLE`, `mergeStateStatus UNSTABLE`,
  labels `["question"]`. The failing step never fetched `tzdata-legacy` — that half remains without a
  CI witness in this red.
- **Mirror, eleventh run (21:35Z), and the pins were re-derived at their source:** both pinned 2026e
  builds `404` at `us.archive.ubuntu.com` and `archive.ubuntu.com`; `2026f` and `tzdata-legacy_2026f`
  `200` at both; Launchpad `+files` `303` for both halves to the same `launchpadlibrarian.net` objects
  (`879537704`, `879537703`) wave twenty-three read; this unit fetched both halves in full (193,180 B,
  98,614 B) and their `sha256sum` equals the `TZDATA_SHA256` / `TZDATA_LEGACY_SHA256` pins read from
  `git show origin/main:.github/workflows/ci.yml` in parental-lockout (bytes from GitHub, not from a
  page quoting them). The fixture's precondition is intact and freshly bound.
- **The three asks, all silent:** #527 35 comments, newest `virtualcodewarrior` `2026-12-01T19:32:52Z`;
  #528 (an issue) 6 comments, newest `17:14:32Z`; harness #21 17 comments, newest `04:03:51Z`. Zero
  replies from `hermesvicowa` or `vicowa-botworks` anywhere.
- **Product `main`'s newest run is still `45437705988`** (`CI`, `success`, `2026-11-24T16:29:24Z`, head
  `2adea1ba`) — seven days of merged pull requests with no trunk run.
- **Drain (method unchanged, `git log --merges` window):** harness `main` unchanged at `7cf9888` since
  wave twenty-three; #62/#63/#64 are the whole mergeable backlog, and a merge of any of them will
  conflict on `NEXT.md` by construction — the resolver carries the still-true lines, per #337.

## What is owed, in the order it blocks — all of it human

- **`D-0103` answer (parental-lockout, not here).** Option 1: re-pin both digests to `2026f` and
  re-adjudicate `internal/schedule`'s expected candidate zones. Option 2: add the Launchpad `+files`
  front to `ci.yml`'s host list — one two-hunk edit, byte-identical pins, reachable by this unit's own
  fetches among many; its shape is the `17:14:32Z` comment on #528, not any file. Only `Chose:`
  authority picks, and option 2 carries the `tzdata-legacy` caveat: the failing step never fetched that
  half, so it is untested either way.
- **The `#21` fast-forward, still unexecuted as of 21:36Z.** Wave twenty's measured procedure,
  unchanged: `git -C /home/rodney/prj/delivery-factory-live merge --ff-only origin/main`, then
  `factory_worktree_busy /home/rodney/prj/wt/agent-split-tool-provenance` until it answers free, then
  remove that worktree — **no `daemon-reload` between the verbs**. Until it runs the queue keeps
  dispatching (~17 min median) and every number on this page perishes.
- **The quarantine decisions wave twenty-three opened and this wave re-inventoried:** `stash@{0}`
  (`20:50:32Z`, recovered) and `stash@{1}` (`2026-11-29T22:14:32Z`, the 17-file leg feature plus a new
  selftest leg under an id `origin/main` has since taken) both still live in this tree and are read by
  no queue; the stranded control worktree `/home/rodney/prj/wt/wave23-verify-control` at `7cf9888` is
  still in `git worktree list` (6 trees); `git worktree remove` is denial-bound and `git stash drop` is
  data deletion, so both verbs stay human. `TREE-AFTER-TICK streak=cleared` at `21:19:35Z` shows the
  streak counter does reset once a tick ends clean — the mechanism works; what is missing is a reader
  for what it quarantined.
- **`#53`** (circuit-breaker on an unrepairable rank-0 row) and **`#59`** (the claim guard ignores a
  tree's repository and blocks the repair #16 asks for) stay open; #16 and #52 are CLOSED — do not
  re-file either.

## How to run the gate here

- Run it **scrubbed**, and expect green: `env -u FACTORY_HARNESS -u FACTORY_BASE make verify` read
  `1151 passed, 0 failed` (exit 0) on wave twenty-three's branch and effect commit (its tenth and
  eleventh runs). Unscrubbed on a unit branch it reads `1131 passed, 13 failed`, exit 2 — legs that
  shell out to `install-timer.sh`, which refuses a non-trunk checkout; that is the ambient environment,
  not your artifact. The documented scrub removes exactly **one** exported variable on a
  `checks_failing` dispatch (11 `FACTORY_` vars, `FACTORY_BASE` not among them), and the counted legs
  differ by one `SKIP` across checkout shapes — do not chase the ±1.
- A gate result in prose is a claim (#1180) and this repository's GitHub checks have never run on a
  branch push (#54, #57), so **this wave's own numbers are not written here**: they live in the
  pull-request comments for the head you are reading.

## Constraints a stranger would break

- Never push under the name `agent/split-tool-provenance`: in this repository both verbs **create** a
  branch of that name, and it is the product pull request's head-branch name worn across repositories —
  the #16/#53/#59 collision. Ship park artifacts as `agent/parked-row-<ordinal>-park` with the plain
  verb `git push -u origin HEAD:<name>`.
- Step 0 refuses this dispatch every wave on two independent grounds (wrong repository — the row is
  parental-lockout #527 while both remotes resolve to `vicowa-botworks/delivery-factory`; wrong branch —
  the ticket names `agent/split-tool-provenance`, which is #527's `headRefName`, a ref no tree of this
  harness owns). The honest ends are park-with-entry or silent refusal; dispatch 151 chose silence and
  is counted as a no-artifact pass.
- Every perishable here perishes on the next merge wave or mirror re-sync — re-run the mirror probes,
  the ref probes, the stash/worktree inventory and the log count before quoting any of them.
- A `path:line` coordinate in either log must carry its quotation on the same line through the last
  character of the token (#374, #387, #400, #495); `POINTER_DEBT` may only fall and
  `python3 scripts/check-decisions.py --citations` re-measures it.
- Decision entries for harness work use `H-` ids, not `D-` (`AGENTS.md:38` "is the same record for the
  delivery harness itself, with `H-` ids so a"), and four classes of decision are not an agent's to
  make (`AGENTS.md:48` "Four classes of decision are not an agent's to make — a third-party dependency,
  security or tamper-resistance semantics, publishing, deleting data"). This row's question is the
  third-party pin plus the gate that consumes it, so `Chose:` authority is the user's; the escalation
  already exists as `D-0103` in *parental-lockout*'s log with `Chose: escalated` — a second ask adds an
  echo, not an answer.
- A new filed entry goes in `factory/DECISIONS/<id>.md` (#429, `H-0263`); the allocator names the file
  on stderr and `check-decisions.py` reads both layouts until phase 3 (#456, `H-0424`). Do not
  hand-file an existing monolith entry.
- Do not edit `.github/workflows/ci.yml` here. There is none in this repository; the file `D-0103`
  names lives in parental-lockout.
- `NEXT.md` here is ungated (#19): rewriting it is convention, and dropping a still-true line from a
  previous wave is the #337 failure — carry it or correct it, never silently delete it.
- What a quarantine hands you is bytes to re-read, not numbers to quote: wave twenty-four carries wave
  twenty-three's recovery lesson forward unchanged — diff restored files against the stash and the
  mirror patch before any of their content reaches a page.


## Merge note (2 Dec): #62, #63 and #64 all merged — the backlog this page names is gone

This page measured "#62/#63/#64 open, approved, clean, unmerged" (~21:34Z, 1 Dec) and expected "a merge
of any of them will" re-dirty this file — it happened three times over before this wave could land:
#62 as `a9b3898`, #63 as `2f744e5fd`, #64 as `eef70667a`. Those rows are expired truth, corrected here
by dated note and never by edit, per #337 and per the pattern waves 22 and 23 each recorded in turn.
The sentences wave 23's page needed corrected in its three review rounds — the false `#526` merge
claim, the finding-number mis-citation, and correction note 3's own unwitnessed replacement sentence,
retired by note 4's empty witnessed statement — are **not repeated anywhere on this page** (checked
line-by-line against the re-review findings), so those corrections retire with the text they corrected
and the record stays in `H-0442`, `H-0443` and git history. #67 is filed to end this hand-off's
rewrite-and-re-dirty cycle for good: one file per wave under `NEXT/`, and a stub nobody touches.
Only `NEXT.md` conflicted in this merge; the measured gates at this head are posted on the pull request.
