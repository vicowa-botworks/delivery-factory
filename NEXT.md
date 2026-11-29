# NEXT

Hand-off for `agent/split-tool-provenance`. Rewrite before the final push; an unchanged file is a
claim that nothing was learned.

## What this branch carries

`H-0417`: the escalation marker is now read on **pull requests**, not only on issues. `gh pr list`
gained `labels` as its eleventh field, the projection carries the label names as an eleventh
U+001F column, and a pull request carrying `$FACTORY_ESCALATION_LABEL` with red checks classifies
`parked` instead of `checks_failing`. The park is bounded on both sides toward the tick — conflicts
and review asks are untouched, a change request newer than the head commit keeps its dispatch, and
`merge_now`/`awaiting_merge` sit past the park so a forgotten marker cannot hold a mergeable pull
request out of the trunk. A payload that carried no `labels` at all says so on stderr and stays
dispatchable. Eight legs in `factory/selftest.d/520-parked-pull-request.sh`, one of them a control
that neutralises the park condition with one token.

## Where it stopped

Open pull request, nothing merged here. The merge is the supervisor's, and the two classes it reads
were deliberately left reachable.

## What is still owed, in the order it blocks

1. **The artifact this fix was found on is still red, and no tick may fix it.** parental-lockout
   #527's `verify` dies at `Install the pinned tz database`: the pinned `tzdata` pair returns 404 at
   both archive mirrors, so a re-pin to a pair a mirror still serves is a person's call (memory
   #3347). This branch only stops the queue re-dispatching it; the marker row now reads `parked`.
2. **The dispatch landed that tick in the wrong repository** — memory #3346, filed as
   delivery-factory #16. `factory_worktree` resolves branch names against the repo holding the
   harness and its tree-reuse arm compares no origin, so a `checks_failing` tick can run in a tree
   whose pins are not the artifact's pins. That is the reason the last tick reported "upstream
   tzdata pins are identical" about #527 truthfully and wrongly. One unit, and it gates any retry
   of (1).
3. **The 2,700 s ceiling** (#301's `exit=124` class) is untouched here: a parked row removes the
   repeat spend, not the ceiling itself.
4. `factory/selftest.d/520-parked-pull-request.sh` re-derives the "review newer than head"
   comparison instead of sharing the `CHANGES_REQUESTED` arm's copy, because #428's mutants anchor
   on that arm's exact bytes. A third caller should lift it into one helper; a second copy is
   already the shape #189 was written against.
