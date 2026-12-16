# issue-143 -- the claim guard reads an open PR's branch and GitHub's closing link, never its prose (H-0514)

## What this branch delivered

- The rewrite of the open-claim relation in `factory/triage.sh`: an issue is claimed on the open
  channel only by GitHub's own closing reference (`closingIssuesReferences`) or by a PR standing on
  the issue's work-branch head `issue-<N>` -- the one branch shape the dispatcher cuts for an issue
  unit. `branch_claimed` extracts those heads from the PR JSON already in hand; the body read
  (`body_json`/`mentioned_issues`) is gone with the channel. `CLAIM_RE` survives for the MERGED
  scan only, where a body is evidence about work that landed (#1256's umbrella form, and the
  sole-claim / `Part of` refusals). `closing_issues` stays the closing-only list so the draft
  tombstone valve can still tell a tombstone from work in progress; `draft_only_map` is rebuilt on
  the same two channels.
- The measured cost this retires: parental-lockout #566 was frozen by #569's body line `Refs #566`
  while #569 waited on a human decision, and the decision a human settled could not be acted on --
  a docs-only or escalation-receipt PR that merely mentions an issue retires it from the queue
  silently, permanently once the mentioning PR is itself parked. The over-claim measurement stands
  too (5 Nov: #213, #212, #202, #149, #206/#209/#214/#215 all mentioned without being claimed).
- The leg `factory/selftest.d/607-mention-is-not-a-claim.sh`, three polarities run end to end
  through the shipped `triage.sh` over the claim fixture: a receipt that only mentions stays on the
  queue (`ck143_mention_does_not_freeze`), a closing reference still claims
  (`ck143_closing_reference_claims`), and the work-branch head claims its issue
  (`ck143_work_branch_claims`). All three green in the gate run below.
- The claim-section legs in `factory/selftest.sh` re-aimed net-zero (the file carries anchored
  `path:line` citations the decision gate checks line for line): `an open mention does not claim
  #213` and `…an open verb mention does not claim #212` now pass, and the two proc-pass legs whose
  fixture plants a conflict PR on `issue-900` were re-aimed with measurement -- under the new
  relation that head claims #900, so the pass ticks #901 once, not twice (`ticks_started=2` becomes
  `ticks_started=1`, measured in two identical runs before the edit; the gate re-run answers
  `END rc=0 ticks_started=1` on both legs).
- `docs/factory.md` net-zero: the `unclaimed` class row and the draft-valve narrative now speak
  branch-claim semantics; the merged-channel paragraphs keep `CLAIM_RE` legitimately.
- The decision entry `factory/DECISIONS/H-0514.md` (checkpoint `f25abb790`, taken before the first
  edit; the tree was clean at it, so the checkpoint IS the rollback target), recording the question,
  the three options, the choice, and what lost: the body-mention channel, and the head-shape-alone
  option that would drop GitHub's own closing link.
- The branch was merged with current main, which had moved to carry #142/H-0513 (the conflict arm's
  broker push). The one conflict -- `factory/selftest.sh`'s proc-leg call site, where H-0513 changed
  the push path to the broker and this branch changed the expected tick count -- was resolved by
  combining both: main's four-argument broker call, this branch's `ticks_started=1`.
- The gate, measured on this head (the merge with main included): `make verify` rc=0 --
  `factory/selftest.sh` 1316 passed, 0 failed, 0 unknown; `python3 scripts/check-decisions.py`
  rc=0 with H-0514 in: 565 entries, 1639 `path:line` citations read, 361 owing an anchor, 0
  refused; `check-commit-verbs.sh` clean over the 3 messages between origin/main and HEAD, and the
  merge message tested neutral against the checker directly (`-: no closing keyword and no
  Refs/Part of line`).

## What this branch did not deliver

- The pull-request merge: merging belongs to the supervisor and is denied to units. The standing
  approval sweep is the route.
- A reviewer ask: the poke is the supervisor's (the timer's `factory_request_review` toward
  `FACTORY_REVIEWER_TEAM`); a unit never requests reviewers, and `gh pr edit --add-reviewer` is
  dead on this account anyway (H-0010).
- Deployment to the live factory checkout: the timer runs
  `/home/aibot/factories/delivery-factory-live/factory/factory.sh` (the tick that dispatched this
  unit), and that checkout still carries the old relation until `factory/harness-ff.sh` carries the
  merged branch there. Until then the live queue keeps the old semantics.

## What is still owed

- Supervisor: merge the pull request when it is approved and mergeable-clean, re-verifying at the
  moment of merge through the API (H-0447). Nothing else is owed from this branch.
- After the merge, one tick on the live factory should show the #566 shape resolved: an issue whose
  only open link is a `Refs #N` mention in a parked receipt PR reads `unclaimed` again, while a
  closing reference or an `issue-<N>` head still claims.
- The supervisor's quarantine stash `stash@{0}` (`On issue-143: supervisor quarantine unclaimed:143
  2026-12-16T05:07:07Z`) was adopted whole into commit `e489bbbc2` -- the triage.sh rewrite, the
  selftest re-aims, leg 607, the docs edits and H-0514. It remains in the stash list as a duplicate
  of committed content; it is droppable after the merge, and this unit left it alone (it is the
  supervisor's artifact, not the unit's).
- A residual gap, stated plainly: the MERGED channel still reads bodies through `CLAIM_RE` -- by
  design, for #1256's umbrella form and the sole-claim refusals. A merged PR whose body mentions an
  issue therefore still claims it; only the open channel stopped reading prose. And a PR whose body
  carries GitHub's own closing keyword claims its issue even off an `issue-<N>` head -- that is
  GitHub's relation, and the unambiguous one.

## Constraints a stranger would break

- Do not re-add a body read to the open channel -- that is #143's regression, and leg 607's three
  polarities go red on it.
- Do not delete `CLAIM_RE` from the merged scan: #1256's umbrella form, `delivered`, and the
  sole-claim / `Part of` refusals all ride on it.
- The claim fixture's `claims` field maps to `closingIssuesReferences.nodes` in
  `factory/selftest.sh`'s `claim_graphql` helper; a fixture change must keep that mapping or leg
  607's closing-reference polarity tests nothing.
- `factory/triage.sh` and `factory/selftest.sh` carry anchored `path:line` citations from merged
  decision entries: any further edit must stay net-zero inside the cited ranges (the gate refuses a
  shifted anchor -- there is no window).
- Scratch for this unit lives in `/tmp/plock-unclaimed-143-eEix62` (the tick's `$FACTORY_SCRATCH`),
  never in the tree (#415). The tree must stay clean of untracked bytes.