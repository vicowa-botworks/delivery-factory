# NEXT — `checks_failing:527`, twenty-second wave, shipped as `H-0441` on `agent/parked-row-twenty-second-park`

Rewritten before the push (1 Dec 2026, measurements 19:18–19:35Z) per #337 — what is still true in the
previous wave's text is carried below in this wave's words with its date, what expired is corrected,
nothing is left silent. Written in delivery-factory, whose `make verify` has no clause that reads this
file (#19) — the honesty is the only gate. Wave 21's own hand-off is on the open #62, not on trunk; what
of it still stands is folded in here rather than inherited from a branch that may merge after this one.

## What this wave ships

One decision file, `factory/DECISIONS/H-0441.md`, this hand-off, and one re-issued ask as a comment on
parental-lockout #527. No pin, no digest, no test expectation, no `ci.yml`, no label, no harness code, in
either repository.

- **The fast-forward is now proven sufficient by execution, not by reading an emit line.** Two builds of
  `factory/triage.sh` — the installed checkout's `300f2ff` and trunk's `7cf9888` — were run side by side
  at 19:24Z against the same live queue in the unit's own environment, with `FACTORY_RUN`/`FACTORY_LOG`/
  `FACTORY_TREES` in scratch so neither tree was touched. Both exited 0 with 19 rows; `diff` of the two
  outputs is **one line**: deployed says `checks_failing` for 527, trunk says `parked` for 527
  ("a human owes this one a decision, so nothing is dispatched"). No other row differs, so `#21`'s
  fast-forward is the whole repair for the dispatches *and* carries no collateral class change today.
- **The wrong-repo guard was run against the tree this dispatch was handed.** Trunk's
  `factory/common.sh:6520` "refuse a tree that is not the target's", called from the reuse arm, exits 1
  on `/home/rodney/prj/wt/agent-split-tool-provenance` with target `/home/rodney/prj/parental-lockout`
  (the `-- #16` refusal, verbatim in `H-0441` finding 3). The deployed `factory/common.sh` has **0**
  occurrences of that function, which is why twenty-two waves have been handed a harness tree for a
  product ticket. Consequence for the order of the human's verbs: after the fast-forward the row stops
  dispatching; if the `question` marker is ever cleared before the repair is applied, the next dispatch
  journals a refusal instead of seizing the tree, and the row cannot get a correct tree at that slug until
  a person removes the colliding worktree — a verb denied to a tick.
- **The ask was unanswerable as written, and is re-issued here.** #527's escalation comment
  (29 Nov `20:24:08Z`) numbers the re-pin `1.` and calls re-pointing the fetch at a surviving host
  "measured dead"; #528's body numbers the surviving-host fallback `1.` (now a 12,002 B gate-verified
  diff at 1 Dec `17:14:32Z`) and the re-pin `2.`; `D-0103`'s `Awaiting:` recommends "option 1". A
  maintainer replying `Chose: 1` therefore means opposite things depending on which artifact is open —
  and the two differ in kind (what CI may download from vs what the schedule tests certify). The re-issued
  comment supersedes both numbering schemes and names each repair by what it changes.
- **The mirror, seventh run (19:30Z, HEAD only):** both `2026e` halves `404` at `us.archive.ubuntu.com`
  and `archive.ubuntu.com`, the `2026f` control `200` at both — removal, not outage — and both pinned
  halves `200` at `launchpad.net/ubuntu/+archive/primary/+files`. The digest→bytes binding rests on the
  three byte-exact full fetches of 1 Dec (13:31Z, 15:52Z, 17:29Z), earlier waves' measurement inherited
  as *claimed*; headers prove reachability, not byte-equality.
- **The price, recounted at 19:25Z: 156 dispatches over 47 h 01 m** — `supervisor.log`, first start
  `2026-11-29T20:17:31Z`, this pass `2026-12-01T19:18:31Z`, 155 terminal lines, dispatches ~17 min apart.
  Quote the count and the span, never a seconds-total: the totals this row has carried do not reproduce
  from `supervisor.log` under either pairing (`H-0439` finding 4). `SUPERVISOR-STALE origin/main is 139
  commits ahead` at `19:18:25Z` now agrees with this wave's own fetch (`300f2ff..origin/main` = 139)
  rather than the installed checkout's stale 131; `SUPERVISOR-FF-REFUSED` stands at 524 lines.
- **The absorption asymmetry — read this before writing another wave.** Delivery-factory #61 (the
  twentieth park artifact) is `MERGED`, `2026-12-01T18:31:05Z`, merge commit `7cf9888` = the tip of
  `origin/main`; #62 (the twenty-first) is `OPEN APPROVED MERGEABLE`. Meanwhile #527 and #528, the two
  artifacts that actually carry the asks, still have zero maintainer words between them, and product
  `main`'s newest run is still `45437705988` (2026-11-24, success) — the trunk-pin breakage has no red
  specimen on `main` itself. The meta-artifacts are read and merged; the two human moves are not taken.
  Treat that as evidence about the ask's *channel and wording*, not about its readership.

## What is owed, in the order it blocks — all of it human

1. **`D-0103`'s answer (parental-lockout #527), and only one of its two repairs may be chosen there.**
   Either re-pin both digests to `2026f-0ubuntu0.26.04.1` *and* re-adjudicate `internal/schedule`'s
   expected candidate zones in the same change (the bounds guard refuses 2026f — measured rc 1 on
   America/Havana — so a pin-only bump moves the red from the fetch to `go test`); or add the surviving
   Launchpad `+files` front to `ci.yml`'s host list behind the existing digest gate, the two-hunk
   gate-verified diff on #528 at `17:14:32Z`, byte-identical pins. Both are ready; neither is a unit's to
   pick — third-party dependency and CI-security-gate class, `D-0103` committed `Chose: escalated`.
2. **Delivery-factory issue #21's fast-forward — an issue, not a pull request (type read 19:25Z), and
   now provably the verb that stops this row.** `/home/rodney/prj/delivery-factory-live` read `300f2ff`,
   **139** behind `origin/main` (fetched 19:22Z this wave), ahead 0. Run
   `git -C /home/rodney/prj/delivery-factory-live fetch --prune origin` then
   `git -C /home/rodney/prj/delivery-factory-live merge --ff-only origin/main`, then
   `factory_worktree_busy /home/rodney/prj/wt/agent-split-tool-provenance` until it answers free and
   remove that worktree; no `daemon-reload` between the verbs. The loop cannot do this itself and says so
   every pass — 524 `SUPERVISOR-FF-REFUSED not-this-pass` lines, newest `2026-12-01T19:18:31Z`. Removing
   the colliding worktree is the verb that lets a future dispatch get a *product* tree at that slug
   instead of the trunk guard's refusal (`H-0441` finding 3). Until the fast-forward runs, the queue
   keeps dispatching ~every 17 min and every perishable number here perishes.
3. **`#53`** (no circuit-breaker on an unrepairable rank-0 row) and **`#59`** (the claim guard never asks
   which repository a tree belongs to, and blocks the repair #16 asks for) stay open — #59's ask is
   exactly the guard `H-0441` finding 3 executed on trunk and found absent from the deployed build, so
   the fast-forward is also what makes #59's fix real. #16 and #52 are CLOSED — do not re-file either.

## Constraints a stranger would break

- Never push under the name `agent/split-tool-provenance`: in this repository both verbs **create** a
  branch of that name (re-confirmed by #55's delete-on-merge; `git ls-remote origin` this wave matches no
  such ref), and a branch wearing the pull request's head-branch name across repositories is the
  #16/#53/#59 collision all over again. Ship park artifacts as `agent/parked-row-<ordinal>-park` with the
  plain verb `git push -u origin HEAD:<name>`; re-run the `--dry-run` probes before quoting any verb's
  behavior.
- Step 0 refuses this dispatch every wave on two independent grounds (wrong repository, wrong branch),
  and the trunk guard adds a third after the fast-forward. The honest ends so far are park-with-entry or
  silent refusal — dispatch 151 (17:41:31Z on 1 Dec) refused and shipped nothing, another silent pass,
  counted in `H-0439` finding 4.
- A push onto the branch of an *approved* park artifact spends the approval (the `DISMISSED` row measured
  on #269). #61 is merged and #62 is approved; a new wave takes a new branch off `main`.
- Every perishable in `H-0437`, `H-0438`, `H-0439`, `H-0440` and `H-0441` perishes on the next merge wave
  or mirror re-sync: re-run the mirror probes, the ref probes, the log count and the two-arm `diff` before
  quoting any of them. Re-running the A/B is cheap and is the only measurement that shows the
  fast-forward has finally landed.
- `NEXT.md` here is ungated (#19): rewriting it is convention, and dropping a still-true line from a
  previous wave is the #337 failure — carry it or correct it, never silently delete it.
- `make verify` must run with `FACTORY_HARNESS` and `FACTORY_BASE` scrubbed (`env -u FACTORY_HARNESS
  -u FACTORY_BASE make verify`), else the timer selftest fails for the exported-environment reason
  recorded in `H-0436`/`H-0438` finding 6, not because of anything your commit did.
- Quote a clock from `date -u` beside any time you assert, and prefer a bound to a stamp: `H-0440`
  finding 2 caught wave 20's prose time-stamps running *after* the commit and the comment that quote
  them, which is the `H-0237`/`#2694` shape (a time in prose is a claim, and prose is never re-run).

## Merge note (2 Dec): #62 merged, this wave stands as written

`agent/parked-row-twenty-first-park` (#62) landed in `main` as `a9b3898` while this wave was open. Its
hand-off content is not lost by taking this file: wave 22 was written against #62's text on purpose —
"Wave 21's own hand-off is on the open #62 ... what of it still stands is folded in here rather than
inherited from a branch that may merge after this one" — and #62's decision file `H-0440` merges with it
independently of this hand-off. The sentence above naming #62 "open" is now expired truth, corrected here
rather than in place, per #337's own rule.
