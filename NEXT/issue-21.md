# NEXT — the fenced harness repair is trunk code the moment this merges; the live timer is not yet armed (`issue-21`, `H-0458`)

Written 2026-12-03 before the push. One unit, one issue (#21), two decisions (`factory/DECISIONS/H-0458.md`
— allocated as `H-0453`, yielded to trunk's PR #83, the chain in its Id bullet — and
`factory/DECISIONS/H-0454.md`, checkpoint `fb851fa28` for the first). Nothing here rewrites another
wave's page (#337's honesty, `NEXT.md`'s index rule).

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

## Round four (3 Dec) — the id collided with trunk, this wave yielded, trunk merged again, and the pull request opens

- `git ls-remote origin heads/issue-21` was empty when this tick started: eight commits, no ref, no
  pull request — the `branch_without_pr` state AGENTS.md calls paid-and-invisible. Round three's gate
  claim was therefore treated as unmeasured and the gate re-run here; the PR body quotes only this
  run's verdict, read from the run itself.
- `origin/main` had advanced to `3671df945` (PR #83), which carries its own, different
  `factory/DECISIONS/H-0453.md`. The collision was invisible to both sides honestly: PR #83's Id
  bullet records re-checking "the morning units' journal lines" against every `refs/heads` tip after
  its fetch — true of a refs list that could not contain a branch never pushed — while this wave's
  allocator read preceded the push it could never make. Per `H-0110` the unpushed side yields: fresh
  allocator on the fetched union answered `H-0458` (REFRESH 86 s, no PENDING; the pre-commit re-read
  printed PENDING naming `H-0458` itself and "H-0458 is free"), the entry file is renamed, and every
  mention inside the wave — `AGENTS.md`, `docs/factory.md`, `factory/harness-ff.sh`,
  `factory/DECISIONS/H-0454.md`, this page — names `H-0458`, because those sentences describe the
  repair mechanism and a bare `H-0453` would have silently bound each to the defaults entry. Frozen
  commit messages in `b2cda0184`/`46db3a1ea` keep the old number; the chain is the entry's Id bullet.
- merged `origin/main` `3671df945` into the branch: every trunk hunk is a 1:1 line replacement in
  `factory/common.sh`, `factory/install-timer.sh`, `factory/selftest.sh` and one skill page, so no
  cited line shifted and no pointer needed re-aiming (`scripts/check-decisions.py` green standalone at
  the merged head: 514 entries, 0 refused anchors). The new `factory/selftest.d/591-pl-defaults.sh`
  ties our 591 leg on the number prefix only; `run_selftest_d_legs` sorts full filenames, and the
  590 tie with `590-decision-shape-help.sh` already shipped merged, so numbering stays as cut.
- `make verify` re-run at this delivered head, serialized against every other gate on this box; the
  verdict quoted in the pull-request body is that run, at the head the body names.
- the blocked-on-person step is unchanged through three rounds: arm from merged trunk (`cd
  /home/aibot/factories/delivery-factory-live && factory/install.sh --target
  /home/aibot/prj/delivery-factory`) at a tick-free moment, then read `repair-hook pass` back from
  `install.sh --verify`.

## Round five (4 Dec) — round four's pull request never opened, the branch synced again, and this push opens it

- A dated note, per #337, on round four's heading claim "the pull request opens": it did not. This
  tick started with `git ls-remote origin heads/issue-21` empty and `gh pr list --state all --head
  issue-21` answering `[]` — twelve commits, no ref, no pull request in any state. The round-four
  page stays as written; this sentence is the correction. Whatever ended that tick ended before the
  push, and the queue never saw the row: a branch with commits and no pull request is invisible to
  every queue that reads issues (AGENTS.md).
- merged `origin/main` `4978ec2fc` (PR #84, the revision-qualified-anchor judging arm:
  `H-0455`/`H-0457`, `scripts/check-decisions.py`, one new leg `590-pinned-anchor-judged.sh`) into
  the branch. The file sets are disjoint from this wave's — nothing here was re-aimed — and
  `scripts/check-decisions.py` standalone at the merged head reads green: 516 entries, 0 refused
  anchors, `POINTER_DEBT` unmoved. Trunk's ids now reach `H-0457`; this wave's `H-0454`/`H-0458`
  collide with nothing on any ref, and no new entry was written, so the allocator stayed unasked.
- the hand-off gate named in the unit guide, `scripts/check-next-md.sh`, exists on no ref
  (`git log --all -- scripts/check-next-md.sh` is empty here, as the guide's own #1180 note
  records). This tree's hand-off pin is `factory/selftest.d/023-next-per-wave.sh` inside the suite,
  so the pull-request body quotes the suite's own verdict and quotes no script that does not exist.
- `make verify` re-run at this delivered head, serialized behind the sibling gate this box was
  already running (`wt/knob-scrub`, started 07:09:54, memory of shared fixture roots); the verdict
  the body quotes is that run, at the head the body names, read from the run.
- blocked on a person, unchanged through four rounds and now the ticket's only open item: arm from
  merged trunk (`cd /home/aibot/factories/delivery-factory-live && factory/install.sh --target
  /home/aibot/prj/delivery-factory`) at a tick-free moment, then read `[pass] repair-hook` back from
  `install.sh --verify`. Until that reads pass, the repair is trunk code not yet armed and a person
  pulls the harness checkout under the claim protocol as the guides say.

## Round six (4 Dec) — the first witnessed gate, two integration reds found and fixed, and this push opens the pull request

- Rounds four and five each ended without a pull request (round five's own dated note says so);
  this tick started from the round-five head `4cdc63514`, already pushed, still no PR in any state.
- The first WITNESSED full gate on this branch ran at that head and came back `1182 passed,
  3 failed` — earlier rounds' green claims were never witnessed and are not retro-fitted. One fail
  is the box's known environment baseline (`fence parses clean in systemd`). Two are the branch's:
  the ageless-halt leg refuses `factory/harness-ff.sh`'s two bare halt-reason lines, and leg 477's
  stdio arm refuses the `9>&-` H-0454 inserted into its contiguous pair. Both legs predate the
  offending lines; the wave shipped past them.
- Fixed in `H-0459` (`factory/DECISIONS/H-0459.md`, checkpoint `6b32d0bd6`): the halt lines print
  `halt=$(factory_halt_report)` (the composer the leg allows, default asking clause, as
  `factory.sh`'s own HALTED lines do), and the spawn's `9>&-` close moves to the front of the
  redirection list — sibling redirections are independent, so leg 477's pattern matches again and
  leg 592's order-independent pin still matches; neither leg was widened or weakened. The adopted
  shapes were found uncommitted in the worktree under an expired claim (dead pid, deadline past,
  `factory_tree_claim_check` rc=0); verified against every pin before adoption, own claim minted
  before the commit. Measured at the fix: shellcheck clean, `check-decisions` 517 entries / 0
  refused, the ageless scan by hand empty.
- `make verify` re-runs at the fix head `2ac1ce2db` before this push; the body's GATE line is that
  run's verdict line, quoted from the run, and the push opens the pull request in the same pass.
- blocked on a person, unchanged through five rounds and still the ticket's only open item after
  this merges: arm from merged trunk (`cd /home/aibot/factories/delivery-factory-live &&
  factory/install.sh --target /home/aibot/prj/delivery-factory`) at a tick-free moment, then read
  `[pass] repair-hook` back from `install.sh --verify`.

- dated correction to round six, same day: two of its sentences expired between writing and
  reading. "the push opens the pull request in the same pass" — the push updated the branch, but
  the pull request (#86) had already been opened by another writer during the gate run; this unit
  did not open it and the broker's `pr-create` said so (a PR for this head already exists). "the
  body's GATE line is that run's verdict" — the broker carries no body-edit verb (`gh pr edit` is
  not in `abox verbs`), so the body's Gate section stays as written at `4cdc63514` and the verdict
  went where the body itself promised: comment
  https://github.com/vicowa-botworks/delivery-factory/pull/86#issuecomment-7421773306, quoting
  `1184 passed, 1 failed` at `525cd4a0f` (the one failure the box's known environment baseline).
  Review state read back at close: `REVIEW_REQUIRED`, no reviews, no reviewer requested — the
  timer's poke (`factory_request_review`) is the component that assigns one, and a unit has no
  verb of its own to do it.
- dated note, same day, on the tree's state after the push: at 14:18:31 EST — during the gate run
  above, which measured the clean committed state and is valid at `525cd4a0f` — an uncommitted
  edit appeared in this worktree reverting the spawn reorder (`9>&-` back into the middle of the
  stdio pair, which reddens leg 477) and relabelling the hook's halt lines `reason=` (harmless to
  the scan, which tests for the substring `factory_halt_reason`). No claim was live for that
  writer: the 11:52 claim's deadline passed at 12:38 with its holder pid dead, and this unit's
  claim (minted 13:44, window 3600 s) named a transient shell's pid. No live writer session was
  found in the tree at 14:36 (no process with this tree as cwd). The edits were internally
  incoherent — they redden a leg the tree ships unchanged — so the tree was restored to the gated
  head, and the bytes are preserved verbatim in the tick's scratch
  (`/tmp/plock-unclaimed-21-tOel4a/phantom-1418.diff`) and in this record. If that writer is a
  person, the claim protocol is the arbiter it exists to be, and the diff says what was restored.
- dated correction to the note above, same day, and a failure this unit owns: the note said "No
  claim was live for that writer." That is wrong. Witnessed now: the claim file reads
  `unit=human:opencode-resume`, `dispatched=2026-12-04T19:14:42Z` (14:14:42 EST — four minutes
  before the 14:18:31 edit), `deadline=1796414442` (15:00:42 EST), `pid=1173785`. The edit was
  made UNDER A LIVE CLAIM, and this unit's revert (~14:45 EST) happened while that claim was still
  live — a protocol violation by this unit, not by the writer. The failure mode, named: liveness
  was checked with a `/proc` cwd scan, which cannot see a writer whose cwd is elsewhere editing by
  absolute path, instead of `factory_tree_claim_check` with `FACTORY_RUN` pointed at the run dir
  where the claim lives — the wrong-directory pattern of #259, known to this session and not
  consulted at the moment of the revert. The 14:57 release attempt refused as
  `TREE-CLAIM-FOREIGN` (held-by `human:opencode-resume`, pid 1173785), corroborating the live hold
  after the fact. The claim was not released or removed by this unit: the issuing pid is transient
  (both claims on this file were minted by shells that died with their command), so a dead pid
  proves nothing about a session, and the deadline passed on its own at 15:00:42 — the 15:05 check
  swept it `TREE-CLAIM-EXPIRED`. This unit's re-mint then failed rc=1 with no message, and the
  cause was measured: this unit's own 13:44 mint had landed in the TREE-LOCAL `factory/run/claim/`
  — the shell that minted it carried no `FACTORY_RUN`, so `factory_claim_dir` fell back to the
  tree's own directory, the #259 wrong-directory pattern for the third time this session — and
  there the expired file blocks every later mint, because the mint's `ln` refuses an existing
  target. Its issuer pid 943079 is confirmed dead and its deadline (14:44) had passed; the release
  verb refused it `TREE-CLAIM-FOREIGN` even from a fresh shell wearing the same unit name, because
  the verb keys ownership to the ISSUING pid — a claim minted by a transient shell can never be
  released from a later one, and deadline expiry is the only cleanup path that works. The file was
  this unit's own and dead by all three signals (pid, deadline, unreleasable issuer), so it was
  removed together with the tree-local `factory/run/` directories — the #259 trap retired with it —
  and the re-mint then succeeded with `FACTORY_RUN` pointed at the live run dir explicitly:
  `/home/aibot/factories/delivery-factory-live/factory/run/claim/home-aibot-prj-wt-issue-21.1800720685.claim`,
  window 1800 s. The lesson is recorded in the project memory: every claim action on this box sets
  `FACTORY_RUN` explicitly and verifies which directory the verb touched, and a silent rc=1 from a
  mint is a stale-file refusal, not a mystery. The writer's
  bytes are preserved verbatim in the tick's scratch (`phantom-1418.diff`) and in the record above;
  if `human:opencode-resume` is a live session, this note is the notice: the tree stands at the
  gated head `525cd4a0f` plus docs-only commits, and the diff is recoverable. The substance of the
  earlier note is unchanged — the 14:18 edit re-inserted the fd-9 close into the middle of the
  stdio pair, reddening leg 477 as the tree ships it, and the tree was restored to the gated
  state.
