# issue-32

## What this branch shipped

- The repair #32 asks for, in the vocabulary the ticket sketches: the three scanner helpers in
  `factory/selftest.sh` -- `status_arm`, `unit_verdict_calls`, and the same-shape
  `pos_verdict_calls` -- capture their scanner's stderr instead of discarding it through
  `2>/dev/null`, and on any death beyond grep's exit-1 "no match" they answer non-zero with a
  `SCANNER-FAILED` line carrying the scanner's own words and empty stdout, so no caller can
  read a dead scanner's emptiness as a content verdict.
- `scan_into` is now the one way the consumer legs run the helpers: a death becomes
  `leg_unknown` plus rc 2 before any of the leg's own greps run, and the scan's stdout lands
  in `SCAN_OUT`, read only on rc 0. All three consumer legs (`pos_call_sites`,
  `unit_call_sites`, `fp_leg_wired`) route every scan through it, controls included -- the
  negative controls that used to pass vacuously on empty input are the second half of the
  blast radius the ticket names.
- The tally gained the third verdict: `claim_leg` prints `UNKN`, counts it in a new `unknown`
  counter beside `pass`/`fail`, and the verdict tail prints `%d unknown` and exits non-zero on
  it as well as on fail. A dead scanner is never journalled as a code verdict, and a run that
  asked the question of nobody never reads green.
- New leg file `factory/selftest.d/032-scanner-fail-closed.sh` (four legs): the helpers under
  a planted dead awk and dead grep answer non-zero with `SCANNER-FAILED` and the words
  forwarded, and over the real tree answer 0 with content; `unit_call_sites` under a PATH with
  no awk -- the incident -- reaches the tally as UNKNOWN and prints none of the content strings
  the red leg used to print; the shipped `claim_leg` bytes count the three verdicts apart; and
  a census pins every `scan_into` call site to carry `|| return 2`.
- Decision entry `factory/DECISIONS/H-0471.md`, checkpoint `91f82d0f6` taken before the entry
  existed.

## What is still owed

- Gate: reduced, disclosed -- every `make verify` component except `scripts/check-shell.sh`,
  whose shellcheck 0.11.0 over the 1.68 MB `factory/selftest.sh` is measured to thrash this box
  (#461; a run started at this head was killed after ~3.5 min with the scanner in D state at
  1.3 GB RSS and 262,948 major page faults and climbing, 3.0 Gi available on a 6.7 Gi machine
  with 3.8 Gi of swap already in use; check-shell.sh's own comment records a 4,848,504 KB peak
  for this file, 30 Nov). The branch's only new shell file was checked directly instead:
  `factory/selftest.d/032-scanner-fail-closed.sh`, shellcheck 0.11.0, rc=0. The rest at the
  gated head `3900af198` (the merge; the page commit that follows touches no leg):
  `bash -n` ok, `check-close-verb.py --self-test` ok,
  `check-decisions.py` ok (525 entries, 1540 citations, 0 refused outright, debt 363 unmoved)
  and `--self-test` ok, `merge-decisions.py --self-test` ok, `check-commit-verbs.sh` ok (6
  messages, no claim outside the keyword set), and `factory/selftest.sh` in both envelopes:
  clean env (every `FACTORY_*` stripped, #99's control) -- `1203 passed, 0 failed, 0 unknown`
  (rc=0), reconciling leg-for-leg with the baseline's 1198 (1197 passed + the one leak
  failure) plus PR #98's one new 004 leg (measured: 8 -> 9 leg calls, the only suite file #98
  touched) plus this branch's four `032` legs; ambient tick env --
  `1195 passed, 8 failed, 0 unknown` (rc=1), whose failures are all the
  `005-agent-front-door` install family, one root cause: the tick shell exports
  `FACTORY_HARNESS`, the suite door's rebind keeps the export attribute, and the 005 leg's
  `h5_run` does not pin it, so install-timer's #249 check positions the real worktree
  (measured: `/home/aibot/prj/wt/issue-32 is at 3900af198 on issue-32: 0 commits behind
  origin/main, 6 ahead of it, 1 uncommitted`) instead of the fixture copy and refuses "a tree
  that is not the trunk". Filed as #99; the fix belongs to the 005 leg and is orthogonal to
  this ticket. The commit carrying this page touches no leg -- nothing reads `NEXT/` -- so the
  verdict carries to the pushed head unchanged.
- The other 17 `2>/dev/null` sites in `factory/selftest.sh`: the ticket scopes #32 to the
  helpers that produce the input a predicate reads, and the entry says so. A census of the
  rest -- which of them feed a verdict -- is its own ticket; none of the 17 feeds a scanner
  helper, but the class is the same and nobody has walked it yet.
- The falsification legs pin the helpers' contract, not the tree's content: a scanner that is
  alive but reads the wrong file still passes them. Stated in the leg file's header so nobody
  trusts it past its reach.

## Constraints a stranger would break

- Do not call `scan_into` without `|| return 2`: the UNKNOWN is only honest when the leg dies
  before its own greps run. Leg (d) of `032-scanner-fail-closed.sh` is the census that says
  so, and it reads the shipped bytes.
- Do not "simplify" a helper back to a pipe: the pipe is what hid the scanner's exit status
  behind grep's, and the mutation check measured that a death path answering 0 reddens exactly
  the two incident legs and nothing else.
- The `unknown` counter and `leg_verdict` are globals read by `claim_leg` and the verdict
  tail; a leg that sets `leg_verdict` outside `leg_unknown` spends the UNKN row on something
  else.

## Base sync 2026-12-07: origin/main at `10e9457b3` merged in (PR #98)

- Trunk moved while this unit gated: PR #98 (issue-41's readiness census) landed --
  `factory/factory.sh`, `docs/factory.md`, the 004 leg's census arms, and 64 decision-log
  files re-aimed by that wave.
- `git merge origin/main` conflicted in 11 files, every one a `factory/DECISIONS/*.md` entry
  and every hunk the digit-drift family: both waves had re-aimed the same anchored citations
  against different bases. No code conflict -- `factory/selftest.sh` is untouched by #98, so
  the scanner repair's bytes are the merged suite's bytes; `factory/factory.sh` and
  `docs/factory.md` are untouched by this branch, so #98's bytes are the merged files'.
- The resolution is the sweep `a32a6d8f3` recorded: all 15 differing digits re-aimed by
  looking each entry's own quoted fragment up in the merged file; the resolved files differ
  from the pre-merge tip's versions in digits alone. What lost, measured against the merged
  tree: taking this branch's side whole refuses 15 anchored citations at the gate, and taking
  origin/main's side whole refuses 15 as well -- neither layout's digits are right for the
  merged file. The gate gave the sweep's verdict: `scripts/check-decisions.py` rc 0 at the
  merge, 525 entries, 1540 citations, 0 refused outright, debt 363 unmoved (ratchet). The
  merge is mechanical, not a judgement call, so no decision entry rides it and no checkpoint
  precedes it -- the same reading `9fbd30da0` and the issue-41 sync recorded.
- The gate runs quoted above happened after this merge, at the merged head, so the numbers are
  the delivered bytes' numbers.