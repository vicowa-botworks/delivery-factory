# NEXT — `checks_failing:527`, twenty-third wave, shipped as `H-0442` on `agent/parked-row-twenty-third-park`

Rewritten before the push (2026-12-01 ~20:10–20:40Z) per #337 — what is still true in the previous wave's
text is carried below in this wave's words with its date, what expired is corrected, nothing is left
silent. Written in delivery-factory, whose `make verify` has no clause that reads this file (#19) — the
honesty is the only gate.

## What this wave ships

One decision file, `factory/DECISIONS/H-0442.md`, and this hand-off. No pin, no digest, no test
expectation, no `ci.yml`, no label, no harness code, in either repository. This PR wears no label: `#61`,
`#62` and `#63` all read `labels: []` live, and the `question` marker the park arm reads lives on the
product row (`#527` reads `["question"]`), which no agent may set.

## What the row is, re-measured 20:05–20:35Z

- **157 dispatches over 171,301 s = 47 h 35 m 1 s**, first `TICK-START checks_failing:527`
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

## How to run the gate here — three measured runs, one slip

- **Unscrubbed, on a unit branch: `1131 passed, 13 failed`, `make` exits 2.** Eleven are one cause: legs
  that shell out to `install-timer.sh`, which refuses a tree that is not the trunk — the refusal named this
  branch "0 commits behind origin/main, 1 ahead of it, 2 uncommitted" — and every leg downstream reads a
  rendered unit that was never rendered (`h5_dry_run`, `h5_install`, `h5_uninstall_dry`, `h5_uninstall_real`,
  `h5_renamed_checkout_agrees`, `h5_uninstall_stale_systemd`, `h5_stale_harness_refusal`, the two park-marker
  legs, the two `claim_belt_clears_tick_ceiling` legs).
- **Same two files in a fresh `origin/main` worktree: `1150 passed, 2 failed`. Pristine `7cf9888` in that
  same worktree: the same 2 failures** — `control: a fixture with no trunk ref` and
  `005: a trunk the tree has not taken is warned, then refused h5_stale_harness_refusal`. So an entry file
  and a `NEXT.md` cost nothing, and those two are the residuals to expect on a trunk tree regardless of
  what a unit commits. Whether scrubbing (`env -u FACTORY_HARNESS -u FACTORY_BASE make verify`, as this
  file's previous wave prescribed) moves the eleven is in `H-0442` finding 9 with its own number — that
  rule names the exported-environment failure of `H-0436`/`H-0438` finding 6, which is a *different*
  symptom from the trunk-refusal above, and a later wave should not assume one explains the other.
- The unit that wrote this ran the gate unscrubbed first and read thirteen failures as its own hazard for
  eleven minutes. Run it scrubbed, and expect 2 on a trunk tree.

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
  silent pass counted in `H-0439` finding 4; dispatch 157 shipped this file.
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
