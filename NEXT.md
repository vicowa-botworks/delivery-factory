# NEXT — `checks_failing:527`, twenty-first wave, shipped as `H-0440` on `agent/parked-row-twenty-first-park`

Rewritten before the push (2026-12-01, this pass started 18:18:31Z, clock reads 18:2xZ) per #337 — what
is still true in the previous wave's text is carried below in this wave's words with its date, what
expired is corrected, nothing is left silent. Written in delivery-factory, whose `make verify` has no
clause that reads this file (#19) — the honesty is the only gate.

## What this wave ships

One decision file, `factory/DECISIONS/H-0440.md`, and this hand-off. No pin, no digest, no test
expectation, no `ci.yml`, no label, no harness code, in either repository.

- **The previous wave's time-stamps are corrected, not carried.** `H-0439` stamps its mirror run 18:12Z
  and its allocator read 18:16Z, and wave-20's `NEXT.md` claimed a 18:20–18:40Z rewrite window — but the
  commit carrying both files (`f9a1761`) has committer date `2026-12-01T18:05:39Z` and wave 20's receipt
  comment on #527 reads back `18:05:56Z`. The artifacts exist; the prose times cannot. Quote wave-20 and
  wave-21 events by artifact id (commit date, comment `createdAt`), never by a prose clock-time —
  `H-0440` finding 2.
- **#61, the twentieth park artifact, is `OPEN APPROVED CLEAN`** — `hermesvicowa` approved it at
  `2026-12-01T18:08:32Z`, the first maintainer word any artifact in this chain has drawn — while #527 and
  #528, which carry the actual asks, still have zero maintainer replies. This wave therefore ships on its
  own branch: pushing onto #61's branch would spend that approval (the Step 5 dismissal is measured).
- **#527's red `verify` is two days stale**: run 46306316816's job log stamps end `2026-11-29T20:25:44Z`
  (`pinned fetch: no host served tzdata_2026e-0ubuntu0.26.04.1_all.deb (last curl exit 22)`) and GitHub
  has not re-run it on the unchanged head `2b5780b`. Re-derive the failure from the mirror probes, not
  from the red row.
- **The price, counted: 153 dispatches, 46 h 01 m** from first start `2026-11-29T20:17:31Z` to this pass
  (`2026-12-01T18:18:31Z`), ~17 min apart. Quote the count and the span, not a seconds-total (carried:
  the totals are method-dependent and do not reproduce).
- **The mirror, fifth run (18:21:27Z):** both 2026e halves `404` at both pool hosts, `2026f` control
  `200` at both, both pinned halves `200` at Launchpad `+files`. The digest→bytes binding rests on the
  three byte-exact full fetches wave 20 recorded at 13:31Z/15:52Z/17:29Z — inherited as *claimed*, not
  re-fetched this wave.
- **The ff-sufficiency arm re-opened, not inherited:** the pull arm at `factory/triage.sh:604` "with its
  checks red: a human owes this one a decision, so nothing is dispatched" emits `parked` for an open pull
  request carrying `$FACTORY_ESCALATION_LABEL` (read again this pass at trunk `b28dddb`), and
  `factory/selftest.d/520-parked-pull-request.sh` tests it. So the human fast-forward below is the whole
  repair for the dispatches; only the deployed `300f2ff`, whose arm reads labels on issues only, keeps
  re-offering the row.

## What is owed, in the order it blocks — all of it human

- **The `#21` fast-forward, still unexecuted as of 18:21Z:** `/home/rodney/prj/delivery-factory-live`
  reads `300f2ff`, **136** behind trunk `b28dddb`, ahead 0. Run
  `git -C /home/rodney/prj/delivery-factory-live merge --ff-only origin/main`, then
  `factory_worktree_busy /home/rodney/prj/wt/agent-split-tool-provenance` until it answers free, then
  remove that worktree; no `daemon-reload` between the verbs. The loop cannot do this itself —
  `SUPERVISOR-FF-REFUSED not-this-pass … is not the checkout this pass supervises (/home/rodney/prj/parental-lockout)`
  at 17:41:25Z and 17:58:25Z. Until the ff runs the queue keeps dispatching (~every 17 min) and every
  perishable number in this file perishes.
- **The merges:** #61 is `APPROVED CLEAN` and needs only a human merge (the loop never self-merges a
  harness pull request — H-0409 keeps the harness sweep asks-only); this wave's stacked pull request
  needs review, then its merge resolves the stack.
- **`D-0103` answer (parental-lockout).** Option 1: re-pin both digests to `2026f` and re-adjudicate
  `internal/schedule`'s expected candidate zones. Option 2: add the Launchpad front to `ci.yml`'s host
  list — one two-hunk edit, byte-identical pins. Option 2's shape is in the 12,002 B receipt comment on
  #528 (`createdAt` 17:14:32Z) and the receipt on #527 at `createdAt` 17:29:42Z. Only `Chose:` authority
  picks; both issues read labels `question`, both threads are single-identity, zero replies.
- **`#53`** (circuit-breaker on an unrepairable rank-0 row) and **`#59`** (the claim guard ignores a
  tree's repository and blocks the repair #16 asks for) stay open; #16 and #52 are CLOSED — do not
  re-file either.

## Constraints a stranger would break

- Never push under the name `agent/split-tool-provenance`: in this repository both verbs **create** a
  branch of that name (`git ls-remote origin` re-checked this pass matches no such ref), and a branch
  wearing the pull request's head-branch name across repositories is the #16/#53/#59 collision again.
  Ship park artifacts as `agent/parked-row-<ordinal>-park` with the plain verb
  `git push -u origin HEAD:<name>`.
- Do not push a new wave's commit onto an earlier park branch that has drawn a review — the approval
  dies on the push (measured #269, live on #61's `hermesvicowa` APPROVED row at 18:08:32Z).
- Step 0 refuses this dispatch every wave on two independent grounds (wrong repository, wrong branch);
  the honest ends so far are park-with-entry or silent refusal — dispatch 151 refused and shipped
  nothing, and silent passes are counted (`H-0439` finding 4); the dispatch total as of this wave is 153.
- Every perishable in `H-0437`–`H-0440` perishes on the next merge wave or mirror re-sync: re-run the
  mirror probes, the ref probes and the log count before quoting any of them, and read
  `date -u` before claiming a time.
- `NEXT.md` here is ungated (#19): rewriting it is convention, and dropping a still-true line from a
  previous wave is the #337 failure — carry it or correct it, never silently delete it.
- `make verify` must run with `FACTORY_HARNESS` and `FACTORY_BASE` scrubbed (`env -u FACTORY_HARNESS
  -u FACTORY_BASE make verify`), else the timer selftest fails for the exported-environment reason
  recorded in `H-0436`/`H-0438` finding 6, not because of anything your commit did.
