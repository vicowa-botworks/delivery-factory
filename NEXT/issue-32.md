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

- The full `make verify` verdict and the suite tally at the effect head: they are quoted in
  the pull request body, not here, because an effect written before the gate runs is a
  prophecy. If this page is read after the merge, the PR body carries the numbers.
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