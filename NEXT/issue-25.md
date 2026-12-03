# issue-25 — revision-qualified anchors are judged against the exact bytes they name

## Delivered

- `scripts/check-decisions.py` judges a revision-qualified coordinate `` `<rev>:<path>:<line>` "quote" ``
  against the blob that coordinate names (H-0455): `scripts/extraction-commit-map` first, the object
  store second, one batched `git cat-file` per run — the one git verb `gate_reads_no_refs` already
  allows. A falsified anchor on an openable pinned row now reddens; measured at head `80e8c18c8` by
  retyping `585` to `586` in `H-0280`'s pinned row: rc=1 naming the blob's own row back
  ("line 771 reads: POINTER_DEBT = 585"), and green again when restored. The ticket's probe row
  (`2adea1ba:.github/workflows/ci.yml:114`) still answers rc 0 when falsified — by design, recorded
  in `H-0455`: those bytes live past the graft (`ci.yml` is not a path inside the carried commit
  `2033ff1f`), and unopenable rows are named with their reason in `--citations` and counted in the
  summary line, never silently exempt. An invented revision token therefore still answers rc 0;
  the entry's `Lost:` owns that trade.
- Seven shipped rows carried falsified pinned anchors before this fix — the first judging run
  refused them; all seven re-aimed or re-quoted against the bytes, plus two newline-cut pinned rows
  (`H-0180`, `H-0256`) re-wrapped into the anchor's reach.
- `factory/selftest.d/590-pinned-anchor-judged.sh` (H-0457) carries the pair the ticket asked for at
  gate level over a whole probe repository: falsified pinned anchor reddens quoting the blob's row,
  intact anchor stays green having counted the row; the pair is non-vacuous because both fixtures
  share one blob and differ in the anchor words only.
- Surfaces at this head: 1529 citations, debt 363 unchanged; 589 rows name a revision — 177 judged
  against those exact bytes (before: none), 72 openable without an anchor, 334 named unjudgeable
  from this clone, 6 naming moving heads.

## Still owed

- The named-but-unjudgeable rows are printed per-row only under `--citations`; a default run shows
  the bucket count. If the queue later wants every unopenable row named on the console each run,
  that is a print-site change, not a rule change.
- An invented revision indistinguishable from a dropped/pruned commit cannot be refused from this
  clone's store (`H-0455` `Lost:`); the strongest available promise is the named bucket plus the
  `git fetch --prune origin` instruction beside it.

## Constraints a stranger would carry

- The rev pass runs on the **default invocation only** — `--log` narrows the corpus and leaves the
  pinned rows judged by nothing; the leg drives whole-repo runs for that reason.
- `classify(frozen=True)` keeps the #440 (rival rows) and #495 (mid-token cut) arms quiet inside
  frozen blobs — an immutable object cannot drift, and applying them refused 53 true rows against
  12k-line monolith blobs. Do not "fix" that asymmetry.
- `git_object_types` must keep `%(objectname)` first in the batch format: a custom format prints no
  input echo for objects that exist, and a resolver that reads only the `missing` line calls every
  real revision missing (the first version refused 582 carried rows).
