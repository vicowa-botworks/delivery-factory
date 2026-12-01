# NEXT — `checks_failing:527`, twentieth wave, shipped as `H-0439` on `agent/parked-row-twentieth-park`

Rewritten before the push (2026-12-01 ~18:20–18:40Z) per #337 — what is still true in the previous
wave's text is carried below in this wave's words with its date, what expired is corrected, nothing is
left silent. Written in delivery-factory, whose `make verify` has no clause that reads this file (#19)
— the honesty is the only gate.

## What this wave ships

One decision file, `factory/DECISIONS/H-0439.md`, and this hand-off. No pin, no digest, no test
expectation, no `ci.yml`, no label, no harness code, in either repository.

- **The ff-sufficiency claim is now read, not inherited.** Trunk's pull arm at `factory/triage.sh:604`
  ("with its checks red: a human owes this one a decision, so nothing is dispatched") emits `parked` for
  an open pull request carrying `$FACTORY_ESCALATION_LABEL`, and `factory/selftest.d/520-parked-pull-request.sh`
  tests it. So the human fast-forward below is the whole repair for the dispatches; only the deployed
  `300f2ff`, whose arm reads labels on issues only (journal: `PARKED issue/528` at 16:57:12Z while the
  same pass next dispatched `checks_failing:527`), keeps re-offering the row.
- **The price, corrected: 152 dispatches over 45.7 h** (`supervisor.log`, first start
  `2026-11-29T20:17:31Z`), 151 terminal lines; quote the count and span, not a seconds-total — the
  previous wave's 210,899 s does not reproduce from `supervisor.log` under either pairing (both answer
  59,691 s; `H-0439` finding 4).
- **The mirror, fourth run (18:12Z):** both 2026e halves 404 at both pool hosts, 2026f control 200,
  both pinned halves 200 at Launchpad `+files` (headers); the digest→bytes binding rests on the three
  byte-exact full fetches at 13:31Z, 15:52Z and 17:29Z, not on this run.
- **Both artifacts still wait on their first maintainer word:** #527 `OPEN APPROVED MERGEABLE UNSTABLE
  question` head `2b5780b`; #528 `OPEN question`, six comments, all from the escalating identity, newest
  the 12,002 B gate-verified diff at 17:14:32Z, zero replies. Product `main`'s newest run is still
  2026-11-24's `45437705988` — the trunk-pin breakage has no red specimen on `main` itself.

## What is owed, in the order it blocks — all of it human

- **`D-0103` answer (parental-lockout).** Option 1: re-pin both digests to `2026f` and re-adjudicate
  `internal/schedule`'s expected candidate zones. Option 2: add the Launchpad front to `ci.yml`'s host
  list — one two-hunk edit, byte-identical pins, digests verified reachable by three independent fetches;
  its shape is in the 17:29:42Z receipt on #527. Only `Chose:` authority picks.
- **The `#21` fast-forward, still unexecuted as of 18:05Z:** `/home/rodney/prj/delivery-factory-live`
  reads `300f2ff`, **136** behind trunk `b28dddb` (fetched 18:04Z), ahead 0. Run
  `git -C /home/rodney/prj/delivery-factory-live merge --ff-only origin/main`, then
  `factory_worktree_busy /home/rodney/prj/wt/agent-split-tool-provenance` until it answers free, then
  remove that worktree; no `daemon-reload` between the verbs. The loop cannot do this itself and now
  says so in its journal — `SUPERVISOR-FF-REFUSED not-this-pass … is not the checkout this pass
  supervises (/home/rodney/prj/parental-lockout)` at 17:41:25Z and 17:58:25Z. Until the ff runs the
  queue keeps dispatching (~every 17 min) and every later number here perishes.
- **`#53`** (circuit-breaker on an unrepairable rank-0 row) and **`#59`** (the claim guard ignores a
  tree's repository and blocks the repair #16 asks for) stay open; #16 and #52 are CLOSED — do not
  re-file either.

## Constraints a stranger would break

- Never push under the name `agent/split-tool-provenance`: in this repository both verbs **create** a
  branch of that name (re-confirmed by #55's delete-on-merge; `git ls-remote origin` this wave matches
  no such ref), and a branch wearing the pull request's head-branch name across repositories is the
  #16/#53/#59 collision all over again. Ship park artifacts as `agent/parked-row-<ordinal>-park` with
  the plain verb `git push -u origin HEAD:<name>`; re-run the `--dry-run` probes before quoting any
  verb's behavior.
- Step 0 refuses this dispatch every wave on two independent grounds (wrong repository, wrong branch);
  the honest ends so far are park-with-entry or silent refusal — dispatch 151 (17:41:31Z) refused and
  shipped nothing, another silent pass, counted in `H-0439` finding 4.
- Every perishable in `H-0437`, `H-0438` and `H-0439` perishes on the next merge wave or mirror re-sync:
  re-run the mirror probes, the ref probes and the log count before quoting any of them.
- `NEXT.md` here is ungated (#19): rewriting it is convention, and dropping a still-true line from a
  previous wave is the #337 failure — carry it or correct it, never silently delete it.
- `make verify` must run with `FACTORY_HARNESS` and `FACTORY_BASE` scrubbed (`env -u FACTORY_HARNESS
  -u FACTORY_BASE make verify`), else the timer selftest fails for the exported-environment reason
  recorded in `H-0436`/`H-0438` finding 6, not because of anything your commit did.
