# issue-57 — the front door's handoff pins the harness pair to its fixture: the gate's verdict no longer follows the caller's remote-tracking topology

## What this branch shipped

- The fix #99 prescribes verbatim, at the handoff it names: `h5_run` in
  `factory/selftest.d/005-agent-front-door.sh` now passes `FACTORY_HARNESS="$h5_harness"` and
  `FACTORY_DIR="$h5_harness/factory"` into every fixture child, so install-timer's #249 position
  check positions the fixture's own trunk copy instead of whatever tree the caller's environment
  named. The supervisor unit exports the pair (`Environment=FACTORY_HARNESS=@HARNESS@`), the suite
  door re-binds it to the suite tree and never unsets it (H-0419), and a bare assignment keeps the
  export attribute — before this pin, every tick-env gate run positioned the caller's tree. Decision
  `H-0477`, checkpoint `3fa61ecb4`, effect commit `48d00cb3d`.
- The ratchet leg: `005: an ambient harness cannot answer for the fixture` — a decoy tree one commit
  AHEAD of a resolvable `origin/main` (the exact shape #57 died on: install-timer refuses a tree
  that is not the trunk whatever the content is worth), exported as the ambient `FACTORY_HARNESS`
  in a subshell, with the dry run demanded to answer for the fixture — rc 0, `harness-current ==
  "pass"`, `install-timer == "pass"`. Drop the pin and this leg reddens.
- The re-aimed `H-0410` citation (`005-agent-front-door.sh:595` → `:643`): the leg insertion shifted
  the line the entry's anchor names, and the rule re-aims in the same commit. `check-decisions.py`
  green at this head: 530 entries, 1551 citations, debt 361 matching the ratchet, 0 refused.

## What is still owed, all of it, none silent

- The acceptance measurement. First matrix attempt (`3b5332cc1`) died identically in all three rows
  at ~975 legs on `Disk quota exceeded` — `/tmp` is a tmpfs mounted `usrquota`, eaten by dead-run
  fixture roots from 29 Nov and 4 Dec (321M, proven dead per-PID via `/proc/*/fd`, cleared from a
  script file). The second matrix answered **1215 passed, 1 failed** in all three shapes — the one
  failure was `s000_identity_covers_dir` reddening on the ratchet leg's decoy init: the identity
  scan is textual on purpose (#360 / #428 / H-0410), every `git init` carries the line, bare or
  not, and the decoy's upstream had not. The identity line closed it. Final matrix at `48d00cb3d`:
  **1216 passed, 0 failed, 0 unknown** in all three shapes (origin/main lagging under the tick
  ambient, matched under the tick ambient, lagging with the pair stripped) — 1216 = trunk's 1215
  plus the ratchet leg, and the issue's discriminating pair is the same answer. Logged in
  `/tmp/opencode/issue-57-acceptance.log`; the full-output capture that named the identity-scan
  failure is `/tmp/opencode/issue-57-acceptance-full.log`.
- The issue reserved two structural hardenings to the maintainer and this branch chooses neither:
  making the trunk-arm refusal leg-visible (a named SKIP-with-reason, or the suite refusing to
  start) rather than fatal, and a supported non-destructive "copy of trunk for measurement" harness
  path. The pin removes the fixture's reason to stand on a non-trunk tree and the ratchet leg keeps
  it that way, but a future fixture that stands on one will still wear one refusal as N failures.
  H-0477 records what was chosen and what lost.
- Whether the `#527` fast-forward recommendation should be pre-checked on the installed checkout
  itself, with either hardening, is the maintainer's call. No unit may touch that checkout: it is
  the tree the supervisor execs.

## Constraints a stranger would break

- `h5_run`'s env line is the fixture's isolation boundary: every variable install-timer or
  `common.sh` reads must be pinned there (`env` is not `-i`, and the door's re-bind keeps the export
  attribute). A new leg that shells out through `h5_run` inherits the pin; one that shells out
  around it does not.
- The suite door re-binds `FACTORY_HARNESS`/`FACTORY_BASE` and must never unset them: a bare read
  under `set -u` inside a called function kills the suite mid-leg with no verdict line (#18's
  silent-death shape, H-0419's comment).
- Any future insertion in `factory/selftest.d/005-agent-front-door.sh` shifts the anchored
  citations aimed at it: re-measure and re-aim in the same commit
  (`python3 scripts/check-decisions.py --citations <path>` is the census for one file).
- Do not run `scripts/check-shell.sh` on this box while anything else is loading it — the solo
  shellcheck of `factory/selftest.sh` starves the machine (measured repeatedly, #461).
- `NEXT.md` stays the written-once index; this page is this wave's hand-off.