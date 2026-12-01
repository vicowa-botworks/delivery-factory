# NEXT — `checks_failing:527`, nineteenth wave, shipped as `H-0438` on `agent/parked-row-nineteenth-park`

Rewritten before the push (2026-12-01 ~15:45–16:10Z). The previous text was the thirteenth wave's
(`H-0429`) and five waves' stale; what is still true in it is carried below in this wave's words, what
expired is dropped, and nothing is left silent. Written in delivery-factory, whose `make verify` has
no clause that reads this file (#19) — the honesty is the only gate.

## What this wave ships

One decision file, `factory/DECISIONS/H-0438.md`, and this hand-off. No pin, no digest, no test
expectation, no `ci.yml`, no label, no harness code, in either.

- The pinned `tzdata 2026e` pair was re-fetched **byte-exact from
  `launchpad.net/ubuntu/+archive/primary/+files`** at 15:52–15:53Z by a run independent of the
  13:31Z receipt's: both sha256 digests matched the red run's own env values
  (`8859c96f…476c742`, `6fb2a6b7…8ff5908`), all four pool-mirror cells answered 404, and the
  `2026f` control answered 200. `D-0103`'s option 2 (add the host, change no pin) has its
  precondition confirmed by two runs ~2.3 h apart; option 1 still costs two semantic re-adjudications.
- The row's price is now **146 dispatches, 144 paired ticks, 210,899 s (58 h 35 m)** over 43.4 h,
  re-derived from `factory/log/supervisor.log` by H-0437's pairing program.
- H-0437's artifact shipped and merged (delivery-factory #55, 13:55:04Z). Both push verbs still
  **create** — `git ls-remote origin` matches no `parked-row` and no `split-tool-provenance` ref;
  do not re-quote any verb's old "Everything up-to-date" behavior without re-running the
  `--dry-run` probes.

## What is owed, in the order it blocks — all of it human

- **`D-0103` answer (parental-lockout).** Option 1: re-pin both digests to `2026f` and re-adjudicate
  `internal/schedule`'s expected candidate zones. Option 2: add the Launchpad front to `ci.yml`'s
  host list — one two-hunk edit, byte-identical pins, both digests verified reachable this tick and
  the previous one; its shape (whole-directory URLs, Launchpad last) is in the 13:31Z receipt on #527.
  Only `Chose:` authority picks.
- **The `#21` fast-forward.** `/home/rodney/prj/delivery-factory-live` reads `300f2ff`, 123 behind
  trunk even after fetch; trunk carries the `#16` origin guard (`factory/selftest.d/016-worktree-target.sh`)
  and the parked-pull-request classifier that would read this row `parked`, not `checks_failing`.
  `git -C /home/rodney/prj/delivery-factory-live merge --ff-only origin/main`, then
  `factory_worktree_busy /home/rodney/prj/wt/agent-split-tool-provenance` until it answers free, then
  remove that worktree; no `daemon-reload` between the verbs. Until that runs, the queue keeps
  dispatching roughly every 12 minutes and every later number in this file perishes.
- **`#53`** (circuit-breaker on an unrepairable rank-0 row) and **`#59`** (the claim guard ignores a
  tree's repository and blocks the repair #16 asks for) stay open; #16 and #52 are CLOSED — do not
  re-file either.

## Constraints a stranger would break

- Never push under the name `agent/split-tool-provenance`: in this repository both verbs **create** a
  branch of that name (H-0437 finding 2, re-confirmed by #55's delete-on-merge), and a branch wearing
  the pull request's head-branch name across repositories is the #16/#53/#59 collision all over again.
  Ship park artifacts as `agent/parked-row-<ordinal>-park` with `git push -u origin HEAD:<name>`.
- Step 0 refuses this dispatch every wave on two independent grounds (wrong repository, wrong branch);
  the honest ends so far are park-with-entry or silent refusal — three passes on 1 Dec refused in
  94–167 s and shipped nothing, which is permitted but unrecorded.
- Every perishable in `H-0437` and `H-0438` perishes on the next merge wave or mirror re-sync: re-run
  the mirror probes, the ref probes and the log count before quoting any of them.
- `NEXT.md` here is ungated (#19): rewriting it is convention, and dropping a still-true line from a
  previous wave is the #337 failure — carry it or correct it, never silently delete it.
