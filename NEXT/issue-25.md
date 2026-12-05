# NEXT — `issue-25`, the wave that made the gate judge the pinned half, shipped as `H-0455` on branch `issue-25`

Written before the push (2026-12-05Z) per #337 — what this branch shipped, what it did not ship,
what is owed, and the constraints a stranger would break. The index at `NEXT.md` stays an index;
this page is this wave's alone (#67, H-0445).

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

## Incident note (this tick, 2026-12-05Z)

The worktree `/home/aibot/prj/wt/issue-25` and the branch `issue-25` were reclaimed externally
during a server restart: `git worktree list` lost the tree, the ref was gone, and nothing had been
pushed to origin. The two commits (`dfb6c66dc` effect, `b4d162306` checkpoint) survived as loose
objects in the shared store. The branch ref and worktree were recreated from `dfb6c66dc` under a
fresh claim (`human:issue-25-recovery`, journal `TREE-CLAIM`), the tree verified clean at the
recovered head, and the unit resumed from the gate. No work was lost; the reap itself is unexplained
and is owed to whoever owns the supervisor's inventory pass.
