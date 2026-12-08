# NEXT — `issue-25`, the wave that made the gate judge the pinned half, shipped as `H-0455` on branch `issue-25`

Written before the push (2026-12-05Z) per #337 — what this branch shipped, what it did not ship,
what is owed, and the constraints a stranger would break. The index at `NEXT.md` stays an index;
this page is this wave's alone (#67, H-0445).

## Merge note — 2026-12-05, the conflict unit (PR #89, decision `H-0465`)

PR #89 read `CONFLICTING`/`DIRTY` against `main`. The merge base (`dfb6c66dc`) predates both
hand-off pages: `main` carries the original wave's page at this path — delivered by PR #84 at
`4978ec2fc`, written at head `80e8c18c8` — and the recovered branch added its own page here
(`6c25d36c9`), an add/add conflict on the one file both sides wrote. Both intents are kept: this
page's sections carry the recovered wave's account as written, and "The original wave's page,
carried forward" below preserves what the original page carries that this page does not repeat.
The fix itself already rides `main` through PR #84; issue #25 was finished by that merge (state
read back from the API: closed at 2026-12-04T04:19:06Z). What this branch ships now is this page
and the merge that reconciles it.

The entry's id moved between the two allocator reads: the first answered `H-0464`, the re-read
taken before the entry answered `H-0465` — local branch `issue-28` (`f2c94b7f1`) had committed
`H-0464` into the shared `refs/heads` in between — and the number yielded rather than collided
(recorded in `H-0465`'s `Id:` bullet). At the merged head the gate's own honesty line reads: 589
rows name a revision — 177 judged against those exact bytes, 72 openable without an anchor, 334
named but not judged from this clone, 6 naming a moving head; the numbers in the sections above
are each wave's own measurement at its own head.

## What this wave ships

- **The fix.** `scripts/check-decisions.py` read `${REV}:path:line` coordinates and never judged
  them: `scan_citations` classified them revision-qualified, `citation_problems` returned them
  unjudged, and a falsified anchor on a pinned row answered rc 0 (#25). The pinned half is now
  opened with the one git verb `gate_reads_no_refs` already allows — `git cat-file --batch-check`
  resolving `<rev>:<path>` through `scripts/extraction-commit-map` first, the object store second —
  and the same anchor rule grades the blob. Ok-and-anchored rows are refused when the bytes
  contradict them; rows no clone of this repository can open (loose heads, dropped map rows, paths
  past the graft, unresolvable tokens) are NAMED every run with the reason and the
  `git fetch --prune origin` instruction, never silently exempt and never refused for
  indistinguishable reasons; a run that cannot ask git at all refuses outright.
- **The measurement at this head.** The run prints its own honesty line: 588 revision-qualified
  rows — 176 judged against those exact bytes (before the fix: none), 72 openable without anchors,
  334 named but unjudgeable from this clone, 6 naming moving heads. `POINTER_DEBT` holds at 363
  unchanged; the ratchet ran green over the repaired corpus without touching the constant.
  `--self-test` is green at 108 cases that must fail and 82 that must pass, with the pinned
  polarities: an intact anchor passes while the same fragment one line off is refused against one
  shared blob (the non-vacuity), and unprovable, dropped and loose revisions are named with nothing
  refused.
- **The repairs the first judging run forced**, each verified by opening the named blob: `H-0180`
  15086→15073 and its newline-cut anchor re-wrapped; `H-0268` 699-702→709-712; `H-0275` re-quoted
  to line 1907's own words; `H-0280` 586→585 with the falsified digit confessed (the exemption had
  hidden it); `H-0407`'s three uncarriable quotes detached into prose; `H-0256`'s newline-cut
  anchor re-wrapped; `H-0412`'s two bare pointers re-aimed over this file's growth.
- **The decision.** `factory/DECISIONS/H-0455.md`, committed with the fix under its `Decision:`
  trailer; checkpoint `b4d162306` is the rollback target.

## What this wave did not ship

- **An invented revision token still answers rc 0.** It lands named in the report, counted in the
  summary line, never judged. Refusing it was the option that caught fabricators and red-balled the
  dropped map rows (`4750e2a67`, `323ee8b` — commits the extraction proves and did not carry) in
  the same stroke; the trade is recorded in `H-0455`'s `Lost:` and is knowingly taken.
- **#440 and #495 stay quiet inside frozen blobs** (`classify(frozen=True)`): a pinned anchor that
  matches several rows of a historical monolith passes where the same shape in the tree is refused.
  An immutable object cannot drift, and the alternative refused 53 true rows with no repair
  available against bytes that will never change.
- **The 334 named-but-unjudgeable rows stay that way** until their bytes arrive: they live in the
  parent repository or in grafts this clone never received. No fetch verb available to a unit
  widens that; the names in the report are the list.

## Constraints a stranger would break

- The resolver depends on `scripts/extraction-commit-map`'s coverage. A future parent import that
  forgets the map gets its rows named-unjudgeable rather than judged — silent in verdict, loud in
  the report, by design.
- The batch format `%(objectname) %(objecttype) %(objectsize)` is load-bearing: a custom
  `--batch-check` format prints NO input echo for objects that exist — only the `missing` line
  names its input. The first version of the resolver dropped the echo and called every real
  revision missing, refusing 582 carried rows. Measured, and pinned by the self-test's injected
  `RevisionBlobs` fixtures (git stays outside `--self-test`).
- `NEXT.md` stays a written-once index; this wave's page is `NEXT/issue-25.md` and nothing edits
  another wave's file.

## The original wave's page, carried forward (written at head `80e8c18c8`, delivered by PR #84)

The bullets below are the original wave's own text — the parts its page carries that this page
does not repeat — kept verbatim so its measurements stay readable as they were written. "This
head" inside them is head `80e8c18c8`, the head the original wave measured at.

- A falsified anchor on an openable pinned row now reddens; measured at head `80e8c18c8` by
  retyping `585` to `586` in `H-0280`'s pinned row: rc=1 naming the blob's own row back
  ("line 771 reads: POINTER_DEBT = 585"), and green again when restored.
- The ticket's probe row (`2adea1ba:.github/workflows/ci.yml:114`) still answers rc 0 when
  falsified — by design, recorded in `H-0455`: those bytes live past the graft (`ci.yml` is not a
  path inside the carried commit `2033ff1f`), and unopenable rows are named with their reason in
  `--citations` and counted in the summary line, never silently exempt.
- `factory/selftest.d/590-pinned-anchor-judged.sh` (H-0457) carries the pair the ticket asked for
  at gate level over a whole probe repository: falsified pinned anchor reddens quoting the blob's
  row, intact anchor stays green having counted the row; the pair is non-vacuous because both
  fixtures share one blob and differ in the anchor words only.
- Surfaces at this head: 1529 citations, debt 363 unchanged; 589 rows name a revision — 177 judged
  against those exact bytes (before: none), 72 openable without an anchor, 334 named unjudgeable
  from this clone, 6 naming moving heads.
- The named-but-unjudgeable rows are printed per-row only under `--citations`; a default run shows
  the bucket count. If the queue later wants every unopenable row named on the console each run,
  that is a print-site change, not a rule change.
- The rev pass runs on the **default invocation only** — `--log` narrows the corpus and leaves the
  pinned rows judged by nothing; the leg drives whole-repo runs for that reason.

## Incident note (this tick, 2026-12-05Z)

The worktree `/home/aibot/prj/wt/issue-25` and the branch `issue-25` were reclaimed externally
during a server restart: `git worktree list` lost the tree, the ref was gone, and nothing had been
pushed to origin. The two commits (`dfb6c66dc` effect, `b4d162306` checkpoint) survived as loose
objects in the shared store. The branch ref and worktree were recreated from `dfb6c66dc` under a
fresh claim (`human:issue-25-recovery`, journal `TREE-CLAIM`), the tree verified clean at the
recovered head, and the unit resumed from the gate. No work was lost; the reap itself is unexplained
and is owed to whoever owns the supervisor's inventory pass.
## Assessment note — 2026-12-08Z, the stranded-branch tick (`branch_without_pr:issue-25`)

- The supervisor's triage reported this branch as `branch_without_pr`: commits ahead of `main`,
  no open pull request, the work already written. This tick's dispatch: assess against the
  gate, then open the pull request; say so in the body if the work should be dropped instead.
- Assessment: the judging fix itself already rides `main` through PR #84 (issue #25 reads back
  from the API as closed at 2026-12-04T04:19:06Z); PR #89, the duplicate the reclaim produced,
  is closed. What the branch adds over `main` is exactly this page and
  `factory/DECISIONS/H-0465.md` — the reconciliation that keeps both waves' intents. Verdict:
  keep, not drop — the recovered wave's hand-off content (the retype probe at `80e8c18c8`, the
  ticket probe row's rc-0 disclosure, the leg-590 pair, the per-row-naming caveat, the `--log`
  narrowing constraint) exists nowhere else; `main` carries only the original page.
- Sync: `origin/main` (`edea4486f`) merged into the branch clean at `4c98fdf24` — no conflicts;
  `main` touches neither of the two files. The diff against `main` remains the two files above.
- Gate at `4c98fdf24` (clean envelope, all ambient `FACTORY_*` unset, #99's methodology): the
  full `make verify` canary ran green through its fifth step (`check-decisions`: 1553 citations,
  361 debt, 0 refused; both self-tests green) and died at `check-shell`'s solo lint of the
  `factory/selftest.sh` monolith — `Error 137`, the measured box class (#461; the script's own
  header records the 4.85 GB peak). The check-shell clause then ran as its derivation minus that
  untouched file: 52 scripts, rc=0. `check-commit-verbs`, `check-denies` ×2 green.
  `bash factory/selftest.sh`: **1217 passed, 0 failed, 0 unknown**, rc=0.
- The pull request is opened from `issue-25`; this note rides as a docs-only commit after the
  gate run (the gate head is `4c98fdf24`), and leg 597's shape verdict is re-proven against a
  fixture of the live pages plus this note. Merging belongs to the supervisor; this unit stops
  at the open pull request.
- Still owed: nothing this branch can close. The named-but-unjudgeable rows and the rc-0-on-
  invented-token trade are unchanged from the sections above — recorded limits, not open work.