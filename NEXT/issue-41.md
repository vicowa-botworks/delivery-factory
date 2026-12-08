# issue-41

## What this branch shipped

- The readiness census issue #41 asked for, in the read shape it proposed:
  `factory_harness_review_sweep` reads every open harness pull through a single-PR
  `gh pr view --json reviewDecision,mergeable,mergeStateStatus,reviews` — the merge
  gate's own three fields, compared as the literals the gate compares — journals
  `HARNESS-READY pr:<n> repo:<repo> approved=<submittedAt>` for every pull that is
  APPROVED + MERGEABLE + CLEAN, and carries `ready=<n>` on the `HARNESS-POKE-SWEEP`
  summary line. The summary prints whenever the swept path runs to completion, so
  `ready=0` appears exactly as `open=0` already did: a sweep that quietly stopped
  counting is the silence the ticket exists to end.
- The census is read-only — it counts and journals, and merges nothing. No merge arm
  was added: issue #41's halt condition makes one an escalation, not a PR (H-0409's
  governance decision stands, and `docs/factory.md` still carries the sweep's
  "never merges against the harness" sentence).
- Decision `factory/DECISIONS/H-0470.md`, checkpoint `fa665aea6` taken before the
  read-shape judgement. The id history is in the entry's `Id:` bullet: the first
  dispatch's abandoned checkpoint (`73102a441`, labelled pre-H-0467) left H-0467
  unfiled while siblings took H-0465..H-0469, and the re-read after a fetch answered
  H-0470 with no PENDING entry above it.
- Leg 7 of `factory/selftest.d/004-harness-queue-gets-the-ask.sh` pins both polarities
  through the fixture shim's new `pr view` arm: a ready pull counts `ready=1` and
  journals the approval's `submittedAt`; a not-ready pull counts `ready=0` with no
  `HARNESS-READY` line; and no POST is issued against the ready pull.
- 128 anchored citations re-aimed in the effect commit (78 in `factory/factory.sh` by
  +26, 50 in `docs/factory.md` by +10); `POINTER_DEBT` measured 363 before and after,
  the ratchet unmoved.
- A defect the effect commit carried and this page's wave repairs: the census insertion
  dropped one word from the H-0409 sentence, leaving `docs/factory.md:770` reading
  "government decision" where trunk has always read "governance decision". The
  follow-up `docs(factory)` commit restores the established wording — the same one the
  sweep's own comment block above it uses, and the one H-0431 and issue #41's body use.
  The swap keeps line 770 a single line, so all 111 anchored citations into
  `docs/factory.md` keep their coordinates, and the fragment they quote ("and merging
  stays a human act here") was never touched — which is why `check-decisions.py` never
  saw it and a reader of the diff is the only defense that did.
- Trunk moved twice while this unit sat between dispatches (PRs #95 and #96 merged,
  bringing the repair-path docs rework, `H-0466`, and the run-lock legs); this wave
  merged `origin/main` back in (`34e204f62`). The merge auto-resolved — trunk's single
  `docs/factory.md` hunk is at line 3437 and net-zero lines, far from the census's +10
  at 767 — and no citation needed re-aiming: trunk's new entries cite
  `docs/factory.md` by path with no line coordinate, and `check-decisions.py` ran green
  on the merged tree.

## What is still owed

- The ticket's optional arm — "Optionally surface the same number in `--status`" — was
  not taken; `--status` still prints its verdict without a ready count. It was optional
  and the journal line is the durable half; whoever wants it in `--status` has the
  census's `ready_n` one variable away.
- The no-split silence (H-0470's residual finding): on a box where the harness checkout
  IS the target checkout the sweep stays silent by design — arm 2 is pinned by leg 4 of
  the 004 leg ("not even a list read"). Reversing it is a design decision about what
  the sweep means without a split, recorded rather than fixed.
- Review state at this writing (measured 2026-12-07T02:51Z): PR #98 carries no reviews
  at all (`reviews: []`), so its `REVIEW_REQUIRED` is the not-yet-asked state, not a
  push dismissal; the supervisor's poke owns the ask (AGENTS.md), and nobody has been
  asked yet.
- Gate: reduced, disclosed — every `make verify` component except
  `scripts/check-shell.sh`, whose shellcheck 0.11.0 over the 1.68 MB
  `factory/selftest.sh` is measured to thrash this box (#461/#104). The five shell
  files the branch and the merge touched were shellchecked directly instead:
  `factory/factory.sh`, the extended 004 leg, `factory/install.sh`, and the merged
  590/592 legs — all rc=0, at the merged head. The rest re-run at the merged head:
  `bash -n` ok, `check-close-verb.py --self-test` ok, `check-decisions.py` report-only
  (tallies and stale-id citations, the #393 report-first class),
  `check-decisions.py --self-test` ok, `merge-decisions.py --self-test` ok,
  `check-commit-verbs.sh` ok, and `factory/selftest.sh` — **1196 passed, 0 failed**
  (rc=0, fixture root on tmpfs, git 2.53.0), measured at the merged head `34e204f62`
  with every `FACTORY_*` stripped from the environment. The same tree under the ambient
  tick environment reddens 8 legs — all of them the `005-agent-front-door`
  install/uninstall family, one root cause: the tick shell exports `FACTORY_HARNESS`,
  the suite door's rebind (`factory/selftest.sh:145`) keeps the export attribute, and
  the 005 leg's `h5_run` (`factory/selftest.d/005-agent-front-door.sh:252`) pins every
  `FACTORY_*` the fixture cares about except `FACTORY_HARNESS` itself, so each fixture
  child positions install-timer's #249 check on the real worktree instead of the fixture
  copy. The clean envelope is the code's verdict; the tick envelope is the environment's.
  Filed as #99; the fix belongs to the 005 leg and is orthogonal to this ticket. The
  commit carrying this page touches no leg — 023 reads the `NEXT.md` index and its own
  fixture, nothing reads `NEXT/` — so the verdict carries to the pushed head unchanged.

## Constraints a stranger would break

- The census must keep the merge gate's read shape. The REST list endpoint answers
  `mergeable` null for every pull (measured on #82 and recorded again in H-0470's
  `Why:`), and only the single-PR GET answers approval and mergeability together; a
  census rebuilt on the list endpoint counts nothing.
- No merge arm in `factory_harness_review_sweep`, ever, without escalation: merges here
  are permanent (`allow_squash_merge=false`, `allow_rebase_merge=false`), and automatic
  harness merging is H-0409's recorded losing option.
- The `HARNESS-READY` / `ready=<n>` journal vocabulary is new: a reader or a later leg
  grepping the supervisor journal for it finds it only from this branch onward, and the
  no-split box will never emit it.

## Base sync 2026-12-07 (second wave on this branch): origin/main at `87ec9b9cb` merged in

- Trunk moved again while the unit waited: PR #97 landed six commits past the previous
  base-sync point (`180cea9`), bringing the activation-refresh fix (the target clone is
  fetched too -- H-0469), the move of the #46 leg family out of the shared suite tail
  into `factory/selftest.d/594-refresh-activation-target.sh`, the identity-scan repair,
  and trunk's own re-aim wave over the log files.
- `git merge origin/main` conflicted in 46 files, every one a `factory/DECISIONS/*.md`
  entry and every one the same shape: both waves had re-aimed the same anchored
  citations against different bases, so the two sides differ in citation digits alone.
  No code conflict -- `factory/factory.sh`, `docs/factory.md`,
  `.opencode/skills/factory/SKILL.md` and `factory/selftest.sh` auto-merged, and both
  intents are in the merged tree (measured: the census's `HARNESS-READY` loop and the
  refresh fix's target-clone fetch both sit in `factory/factory.sh`; the 004 leg's
  census polarities and the 594 leg both run).
- The resolution is mechanical, not a judgement call, so no decision entry rides the
  merge and no checkpoint precedes it: every conflict block was verified
  byte-identical between the two sides once citation digits are masked, and every
  anchored citation re-aimed to the unique line of the merged tree where its quoted
  fragment sits. The tie-break has one answer -- the gate's green -- and the gate gave
  it: `scripts/check-decisions.py` rc 0 at the merge, 524 entries, 1540 citations,
  0 refused outright, debt 363 unmoved (ratchet). The 222 stale-id citations are the
  #393 report-first class, reported not refused, unchanged by this merge. Precedent
  for a pure re-aim sync recorded this way: `9fbd30da0`.
- Supersedes the review-state bullet above (measured 02:51Z): at 12:45Z PR #98 reads
  `reviewDecision=APPROVED` (hermesvicowa, at head `06fe5c4`) and `mergeable=CONFLICTING`
  -- the conflict this wave resolves. A push on this repository spends a standing
  approval without touching either command's exit status (#269, measured), so the
  post-push read-back is the verdict on whether the approval survived, and the
  supervisor's poke owns any re-ask; neither is claimed here before it is measured.
- What this wave did NOT deliver: nothing new -- the census shipped in the first wave
  and is unchanged here. The optional `--status` arm and the no-split silence stay
  owed exactly as the sections above list them.
- The post-push read-back, measured 2026-12-07T12:55Z at head `08e921e03`: the push
  spent hermesvicowa's approval as #269 measured it would -- the review at `06fe5c4e3`
  now reads `DISMISSED`, `reviewDecision=REVIEW_REQUIRED`, and the pull request is
  `OPEN`/`MERGEABLE`/`BLOCKED` on review alone. The conflict this merge resolved is
  gone from the PR's state; the re-ask is the supervisor's poke to
  `FACTORY_REVIEWER_TEAM` (`vicowa-botworks/workers`), which the unit does not issue.