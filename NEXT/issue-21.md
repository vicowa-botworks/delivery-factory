# NEXT — the fenced harness repair is trunk code the moment this merges; the live timer is not yet armed (`issue-21`, `H-0453`)

Written 2026-12-03 before the push. One unit, one issue (#21), one decision (`factory/DECISIONS/H-0453.md`,
checkpoint `fb851fa28`). Nothing here rewrites another wave's page (#337's honesty, `NEXT.md`'s index rule).

## What this unit ships

`factory/harness-ff.sh` and its wiring: the installed service gains one `ExecStartPost=` naming the same
tree as its `ExecStart=`, and `install.sh --verify` gains the `repair-hook` row that says whether the arm
is live. Two legs pin it — `factory/selftest.d/590-harness-ff-repairs-the-exec-tree.sh` (the move, the
silence at the trunk, the dry run, the rendered wiring, both `--verify` polarities) and
`factory/selftest.d/591-harness-ff-refuses-what-it-must.sh` (dirty, fork, a real `flock` holder, a live
claim, `HALT`, the stale `$FACTORY_HARNESS` export). Polarity measured against mutated copies, not
asserted.

## Done, in progress, waiting on a person

- **Done.** The component, the wiring, the diagnostic, the pins, the decision, the two guide pages.
- **In progress.** Review on the pull request for this branch.
- **Waiting on whoever holds the box.** The arm is only live after `install.sh --target
  /home/aibot/prj/delivery-factory` renders the new post-exec and `daemon-reload`s. That is deliberately
  not in this branch's hands: the unit must be re-armed at a moment no tick may be in flight, and the
  tree installed must be `origin/<trunk>` or `install-timer.sh` refuses with `#249`'s sentence. The check
  afterwards is one line: `install.sh --verify` reads `[pass] repair-hook` instead of the
  `[warn] repair-hook -- no ExecStartPost …` this box printed while the branch was open, and the next
  activation journals `HARNESS-FF from=<sha> to=<sha>` or a named refusal. Until then every merged
  harness fix re-opens the gap #21 priced, because the tree stays where a hand pull left it.

## Two trees, because a reader will meet both

The tree the repair moves is `$FACTORY_HARNESS` — on this box `/home/aibot/factories/delivery-factory-live`,
measured 3 Dec at `c76f91e`, level with `origin/main` **because a person pulled it by hand**, which is the
act #21 proved no automated component may take. The other checkout, `/home/aibot/prj/delivery-factory`, is
`$FACTORY_ROOT` — the repository being supervised — and it stood 1113 commits behind its last-fetched
`origin/main` at the same moment. Moving one does not move the other, and the repair never touches the
target: `ExecStartPost=@HARNESS@/factory/harness-ff.sh` and `factory/harness-ff.sh`'s `ff_tree` read
`$FACTORY_HARNESS`, pinned by the `not-this-tree` arm (#489's containment said about this file).
