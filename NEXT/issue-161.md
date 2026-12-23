# issue-161 — the dispatch-arm comment counts the arm as it is: "the other four classes"

## What this branch shipped

- The one word #161 prescribed, at effect commit d0c3e9638: `factory/factory.sh:2707` now reads
  "the other four classes pass through untouched" — the arm at :2703 has carried five classes
  since #160's `continue_branch` joined it, and the comment still counted the four-class arm
  PR #160 left it. Line-count neutral; the diff against checkpoint `15a359513` is that one
  word plus the entry below.
- `factory/DECISIONS/H-0525.md` in the same commit: the choice with what lost — the count-free
  rewrite is the more durable shape against the drift the ticket itself names, and passed over
  because the ticket prescribed the one word, the line-count neutrality protects 219 citations
  into `factory/factory.sh` (measured with `scripts/check-decisions.py --citations`), and the
  house style is concrete counts.
- The recount verified semantically before the edit, not just counted: the helper
  (`factory_checks_unstable_note`, `factory/factory.sh:458`) journals only on the
  `mergeStateStatus=UNSTABLE` detail, and the classifier emits that detail only from the
  `checks_failing` branch (`factory/triage.sh:620`), so the four non-`checks_failing` arm
  classes cannot carry it and "pass through untouched" stays a true sentence.
- Gate: `python3 scripts/check-decisions.py` rc 0 (577 entries; debt 361 owed, 0 refused);
  `scripts/check-commit-verbs.sh origin/main` rc 0; `make verify` run twice -- the first
  piped through `tail`, whose status is not make's, gave the tally; the second captured the
  true rc, **VERIFY_RC=0** on identical bytes, with
  `factory/selftest.sh: 1337 passed, 0 failed, 0 unknown` as its last line.

## What is still owed

- Nothing from this unit. The ticket is comment-only by its own framing and the branch
  delivers all of it.
- Deliberately not done, named so it is not re-filed silently: `factory/factory.sh:288`
  ("the other three lines") is a different claim — the activation's announcement lines, not
  dispatch classes — and was checked against the tree and left alone as outside the ticket's
  scope.
- The count-free rewrite stays available as the durable shape if a future class addition
  re-drifts the count; H-0525 records why it lost here, and the comment's number is now the
  one a reader can check against the arm line above it.

## Constraints a stranger would break

- The next unit that adds a class to the dispatch arm at `factory/factory.sh:2703` must update
  the count in the comment at :2707 in the same commit — that is the drift this ticket priced,
  and no gate reads the count.
- Phase-marker discipline note, recorded here because the page is where the next tick reads
  first: this tick's `implement` markers were emitted after the fact (the edit and commit ran
  inside the `decision` span without a boundary), so the phase report shows a near-zero
  implement span that is an artifact of the late emission, not of the work.