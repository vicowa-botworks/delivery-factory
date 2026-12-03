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

## Round two on this branch (3 Dec, `H-0454`) — the repair was armed on paper and locked out in fact

The adversarial reading of the shipped diff found something the box could confirm: the pass takes
`factory/run/lock` on descriptor 9 and spawns the stop-window probe in the background, and an advisory
lock is held by every process with the descriptor open. Probe pid 2162171 still had `9 -> …/run/lock`
4h44m after the activation that spawned it, `flock -n` against that file refused, and `harness-ff.sh`
journalled `HARNESS-FF-REFUSED lock-held` with no supervisor running anywhere — and the queue's journal
has no vocabulary for being refused by a hook, so nothing asked. Three smaller inherited things came with
it: the claim was minted with a tick's ceiling (2760 s) by a writer that holds the tree for a fetch and a
merge; the merge ran with no bound of its own inside the unit's start job; and a `git revert` back to a
revision without the script would have failed the post-exec at exec (status 203) on every activation,
journalling nothing, because the journalling code is the missing file.

Fixed in `factory/factory.sh` (`9>&-` on both spawns), `factory/harness-ff.sh` (`FACTORY_CLAIM_WINDOW`
300 s, a `timeout` around the merge with `rc=` in the refusal), `factory/common.sh` (the window the mint
reads), `factory/install-timer.sh` (systemd's `-` prefix, and `TimeoutStartSec` rendered with the hook's
own headroom), `factory/install.sh` (the `repair-hook` row strips the prefix before pairing the trees).
New leg `factory/selftest.d/592-run-lock-dies-with-the-pass.sh` pins the spawns by text and proves the
descriptor arithmetic by behaviour; 590 grew the claim assertions and the `-` pin, 591 the literal-root
pair and an event-synced lock holder. Mutation controls are in the entry.

The one step still blocked on a person is unchanged and it is now also blocked on this: arming has to be
done from the MERGED trunk in the tree the unit execs — `cd /home/aibot/factories/delivery-factory-live
&& factory/install.sh --target /home/aibot/prj/delivery-factory` — at a moment no tick may be in flight,
and `install.sh --verify` must then read `repair-hook pass`. Until it does, this box's harness checkout
keeps waiting for a hand pull, and the hand pull keeps waiting on the leaked descriptor only for the
hook; a person pulls under the claim protocol as documented.

## Round three (3 Dec, this tick) — trunk merged, lint header, re-gated

The branch sat with commits and no pull request when this tick took it (`branch_without_pr` — the
state AGENTS.md calls paid-and-invisible). Nothing was re-derived: the two entries and their legs
shipped as written. What this round adds, each point its own measurement:

- merged `origin/main` `f92ec756c` into the branch; the file sets are disjoint (PR #82 touched
  `scripts/check-decisions.py`, `SKILL.md`, `H-0452` and one leg; this wave touches none of them),
  the merge is clean, and the delivered head shares trunk's lineage.
- `factory/selftest.d/592-run-lock-dies-with-the-pass.sh` gained `SC2016` in its header disable
  list — the refusal hints quote `9>&-` and `H-0454` as literal prose inside single quotes, and
  592 was the only one of the wave's three legs shipped without that header (590 and 591 carry it;
  every older leg carries it). `check-shell.sh` accumulates rc across batches, so the three info
  findings would have reddened the gate.
- full `make verify` re-run at this merged head, serialized against the other unit's gate on this
  box; the verdict the pull-request body quotes is the live timer's own gate, and the PR head is
  the sha printed there.
- the blocked-on-person step from round two is unchanged: re-render the unit from merged trunk
  (`install.sh --target`) at a tick-free moment and read `repair-hook pass` back.
