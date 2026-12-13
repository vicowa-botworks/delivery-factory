# NEXT — issue-114: the per-project context brief ships; the state home it lives in is #112's to adopt

Written 2026-12-09 before the push. One unit, one issue (#114), one decision
(`factory/DECISIONS/H-0490.md`, checkpoint `d9819c20a`). Nothing here rewrites another
wave's page (#337's honesty, `NEXT.md`'s index rule).

## What this unit ships

The brief's home, its read, and its injection: `$FACTORY_STATE_DIR/<repo>/brief.md`
(default `~/.local/state/factory/<repo>/brief.md`), keyed by `factory_repo_key` — the
identity the #16 family already answers "same repository?" with — and spliced into the
tick's instruction by `factory_tick` at dispatch time as framed quoted material: it
informs the work and authorises nothing, in the shape the reviewer ask's framing already
takes. Every absence shape — no target, no file, unreadable, empty, whitespace-only —
answers nothing with rc 0, so #114's second criterion holds by construction: a missing or
empty brief leaves the instruction byte-identical to today's. One `BRIEF-INJECTED` journal
line names the target and the file per injection. Leg
`factory/selftest.d/599-project-brief.sh` pins both ends: a planted brief reaching its
own target and no other (two targets planted, each keeping its own words), the absence
shapes, the origin-to-note chain over a real checkout, and the shipped `factory_tick`
wiring with a belt control that deletes the lines and demands the scan go red.

## Done, waiting on a person

- **Done.** The component, the injection, the journal line, the five legs, the decision,
  the README and `docs/factory.md` updates, and the re-aim of the 170 anchored citations
  the line shifts moved across the two logs — taken from the gate's own report in one
  pass, debt 361 unchanged, `check-decisions` green.
- **Waiting on whoever holds the box.** Nothing to arm: the feature reads its state home
  lazily at dispatch, so it is live the moment the tree it runs from is trunk. A project
  gets a brief by writing `$FACTORY_STATE_DIR/<repo-key>/brief.md` (the directory is
  created by whoever plants the first brief); the journal then answers whether it reached
  the tick.
- **Not done, by design.** No `factory watch`/`unwatch` verb and no per-target clones:
  that is #112/#113, still open. The state home is bound here so #112 adopts it instead
  of inventing a second one; nothing in this branch creates the directory eagerly.

## Constraints a stranger would break

- The directory name is `factory_slug "$key" | tr '!' '-'` — the target cache's exact
  expression (`factory_target_checkout` in `factory/common.sh`). A different slug splits
  the brief from the cache #112 will move under the same home, and the split is silent:
  both paths "work", neither finds the other's file.
- `factory_brief_note`'s framing sentence is the security boundary, not prose: the brief
  is the project's words arriving inside a model's instructions, and the note says around
  it that it authorises nothing and overrides neither the skill nor AGENTS.md. Paraphrasing
  it away re-opens the class the ask arm was rewritten for (#240's column).
- Every read stays fail-soft. A future edit that turns a missing brief into a dispatch
  failure violates #114's acceptance criterion 2, and leg 599's absence arms are the pin.
- The re-aim in this commit was taken in ONE pass from the gate's report. Re-running a
  re-aim against a stale report cascades: a citation's NEW can be another citation's OLD
  (H-0240 carries the measured specimen — `factory/factory.sh:2097`→`2115`→`2133`), and
  the second run shifts it twice. Regenerate the report, then run once.

## Still owed

- Nothing for #114 itself. The three acceptance criteria are: leg-pinned X≠Y delivery
  (legs "a brief reaches its own target", "each target keeps its own brief"),
  leg-pinned absence (legs "absent/empty/blank change nothing", "the origin keys the brief
  end to end"), and `make verify` green at the push head with the README updated in the
  same PR — the body quotes this run's verdict.
- #112 owes the state home the rest of its documented contents; #114 leaves the binding
  (`FACTORY_STATE_DIR`) and the one file that lives there today.
