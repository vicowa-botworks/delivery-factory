# Decision log

Every judgement call an unattended session made in this repository, with the options it was given
and the commit to roll back to. Written by the `factory` agent (`.opencode/skills/factory/SKILL.md`)
and checked by `scripts/check-decisions.py`, which runs in `make verify` and refuses an entry that
is missing a field, lists one option, or names a checkpoint that `git revert` cannot be pointed at.

The format exists because of how an autonomous loop fails. Not by choosing badly -- by choosing and
not saying so, so that six weeks later the only trace of a real decision is code that nobody can
explain and an issue that says nothing. An entry is therefore only useful if it records what lost.

Rolling one back:

```bash
git log --grep 'Decision: H-0007' --format='%H %s'   # the effect commit
git revert <that sha>                                 # a forward fix; no history rewrite
```

`Checkpoint:` is the commit taken *before* the decision, never after. That order is load-bearing: a
checkpoint taken afterwards records the state the decision produced, which is the thing you already
have. See the recorded hazard in the project rules -- restoring a backup taken before a later edit
silently un-does that edit, and the suite stays green because the tests were written against the
fixed file.

## Bootstrap entries

H-0001 through H-0005 were recorded in one commit rather than one each. They are one design, agreed
in one conversation before any of it existed, and splitting them across five commits would have put
a checkpoint in front of a decision that had already been taken -- which is the mistake the field
exists to prevent. From the first real tick onward, one decision is one commit.

### Why these ids are `H-` and the repository's are `D-`

Measured 6 Nov while merging `origin/main` into this branch: `main`'s `DECISIONS.md` carried
`D-0011`..`D-0015` as *product* decisions (a control's typeface, `:has()` reaching a tick box's words)
while this file carried `D-0011`..`D-0015` as *harness* decisions (the tick's `$PWD`, the worktree cut,
the deny keying). Neither was wrong: a tick numbers from the highest id it can see, and a worktree cut
before `DECISIONS.md` existed sees none of it -- so two unattended loops each opened the log at 11. The
harness log now lives here, at `factory/DECISIONS.md`, with its own prefix, and the product log keeps
`D-` where it was.

**Older text still cites these as `D-0001`..`D-0020`** -- pull-request bodies, commit messages, and the
occasional line in `docs/factory.md` that predates the split. `D-0013` in anything written before 6 Nov
means `H-0013` here. Nothing was renumbered out of existence; the numbers moved prefix, not order.

## H-0243 · A conflicted path has no stage 0, so the leg that guards the timer's exec bits called a 0755 script `not 100755 in the index` — the leg reads stage 0 alone now and an unmerged path gets a verdict word of its own (#368)

- Id: `H-0243`, from `factory/next-decision-id.sh factory/DECISIONS.md` after `git fetch --prune
  origin`, which journalled it on a `REFRESH 1s union` with the union's ceiling at `H-0242`. The
  first read this turn came back `REFRESH-BLIND 934s union` and said in words that a sibling's
  pushed entry would be invisible here, which is what the refresh is for. The ceiling is three above
  this branch's own last heading `H-0239`, and that gap is the allocator's union across every
  `refs/remotes/origin` copy of this log, not a lost entry.
- Question: `git ls-files -s` answers an unmerged path with three stage rows and no stage 0. What may
  the leg `the timer's scripts are executable` say about a name whose staged mode does not exist
  yet, and what must it still refuse?
- Options: read stage 0 alone, report a path that has stage rows and no stage 0 as `unmerged` with
  every stage and every mode git does hold printed beside it, and still refuse it | skip paths git
  reports unmerged and say which ones were skipped | dedupe the collected modes and refuse only a
  distinct value that is not 100755 | change nothing, because staging the resolution before the gate
  is the documented repair
- Chose: read stage 0 alone, report a path that has stage rows and no stage 0 as `unmerged` with
  every stage and every mode git does hold printed beside it, and still refuse it
- Why: the ticket's arithmetic was reproduced before any edit, on git 2.53.0, twice and by different
  instruments -- a scratch repo whose index was written with `git update-index --index-info` (stages
  1, 2 and 3, no stage 0), and a real `git merge` conflict in a throwaway clone. The shipped
  predicate answered `triage.sh(100755 100755 100755)` under both: one mode collected per index
  ENTRY, compared as a three-line string with `100755`. Four sightings are on the record and none of
  them repaired it. `H-0090` printed `367 passed, 1 failed` on a tree "while the index still held the
  three conflict stages" and answered it that "the gate has to be run after `git add`"; `H-0111`
  recorded `407 passed, 1 failed` on the same leg for the same three rows and warned that a tick
  which does not read them "will go hunting for a lost chmod"; `H-0168` ran one identical tree both
  ways -- `630 passed, 1 failed` with the conflict in the index, `631 passed, 0 failed` after
  staging, its own words "the file's mode never having been anything but 0755" -- named the repair as
  "one stage-0 read plus an `unmerged` verdict word", and filed it; `H-0228` met `factory.sh(100755
  100755 100755)` on its first gate and wrote "no leg was touched to clear it", carrying it as
  `NEXT.md` item 28. Three answered it with procedure and the fourth filed it for someone else, and
  that is what the defect costs: item 28 is a row the next conflict tick reads before it starts, and a
  red that names a permissions defect no permissions change caused is exactly the hunt `H-0111`
  named. This is the fifth sighting and the first repair. Skip is refused because the leg exists so a
  `0644 factory.sh` cannot reach `main`, and the leg's own header is the measurement of what that
  costs -- the sweep that wrote `factory/factory.sh` back at 0644 left "every leg still read green
  except two, and those two died with `Permission denied`", which is a tick that never starts. A
  conflict is when a mode is most likely to arrive wrong, since `git checkout --ours` and a
  hand-written file both land unmerged, so silence for the path mid-merge is the leg reading nothing
  and reporting a verdict. Dedupe is refused one layer down, and it is the same category error that
  produced the defect: three stages at 100755 with no stage 0 means the index holds no staged mode
  for that path, so a deduped `{100755}` certifies a mode that does not exist. Change nothing is
  refused by tie-break 3 -- a refusal to proceed on input that is missing beats a quieter file -- and
  it is also the status quo that four ticks have already paid for. So the timing does not change: a
  conflict tick still cannot pass the gate before it stages, because it does not yet know the mode it
  will commit. What changes is the word, and the word is not invented
  here -- `factory/common.sh:3030` "is the read that answers: it prints the state itself" already
  treats `git ls-files -u` as the state itself, and the new sentence keeps printing every stage mode
  so a real 0644 inside a conflict is named rather than swallowed.
- Checkpoint: cd10690b42f54c8519925b43e89d7b332515d40b
- Effect: `factory/selftest.sh:22057` "index_exec_problems() { # <repo>" now takes the held mode from
  stage 0 alone at `factory/selftest.sh:22074` "$3 == 0 { held = $1; next }", so a path with stage rows
  and no stage 0 reads  `triage.sh(unmerged at stage 1/2/3, mode 100755)` instead of three identical modes. The refusal
  sentence moved into its own function, `factory/selftest.sh:22088` "exec_index_verdict() {", so a leg
  can pin the WORD rather
  than the shape of a paren, and the long-standing arm is untouched for a held 0644: the leg
  `fixture: a held 0644 is still named` pins `factory.sh(100644)` beside `absent-script.sh(untracked)`.
  Five legs in one block after the leg that was already there -- `fixture: a clean index says nothing`
  (stage 0 held, no line: the control that stops a stage-0-only read from calling every held file
  missing), `fixture: three stages read unmerged` pins `factory/selftest.sh:22185` ", mode 100755)') ix_shape=ok",
  and `fixture: both stage modes are
  reported` pins `factory/selftest.sh:22207` "'triage.sh(unmerged at stage 1/2/3, mode 100644,100755)"
  so a 0644 stage is named and not skipped, and `fixture: each verdict keeps its
  word`, whose arms are planted strings rather than fixtures because the claim is about a sentence --
  `factory/selftest.sh:22246` "*'not 100755'*) ix_says=contradicts ;;" is what makes the old refusal
  red against an `unmerged` input, and the same leg demands a real mode for a 0644. Three fixture
  writers were added beside the repo builder: `factory/selftest.sh:22145` "idx_exec_stage() { # <dir> <path> <mode> <stage>",
  whose rows go in through `git update-index --index-info`, then `factory/selftest.sh:22151` "idx_exec_unmerge() { # <dir> <path>",
  which drops stage 0 with `--force-remove` and plants the three conflict stages, so the shape comes
  from git's own reader and not from a hand-written index,
  and `idx_exec_stages`, which asserts the planting before any arm reads it. Discrimination, not just
  green: the change lives inside the suite's own file, so running the new file at the checkpoint would
  run the new code, and the control is a mutant instead -- this branch's `factory/selftest.sh` with
  both functions, the predicate and the refusal printer, replaced by their `cd10690` text, so the five
  legs run against the behaviour that shipped. It answers `808 passed, 3 failed`, the three defect arms
  red (`stages=[1 2 3] reported [triage.sh(100755`, `stages=[1 2 3] reported [triage.sh(100644`,
  `unmerged arm contradicts; mode arm ok`) and both property arms green under either predicate. The
  first mutant under-reported -- `809 passed, 2 failed` -- because the splice left the new file
  re-defining the verdict printer after the stub and bash keeps the last definition, so leg E passed
  for the wrong reason until that second definition went; a control that cannot fail is this defect's
  own shape, and the mis-run is recorded rather than dropped. Three breaks were then planted in the
  shipped code, each run whole: dropping the modes from the unmerged verdict turns two legs red
  (`three stages read unmerged`, `both stage modes are reported`), deleting the verdict's unmerged
  case turns one red (`each verdict keeps its word`, `unmerged arm contradicts; mode arm ok`), and
  stopping the held arm refuse turns one red (`a held 0644 is still named`,
  `reported=[absent-script.sh(untracked)]`, the 0644 no longer named at all). The totals account
  exactly -- 811 green, then 809/2, 810/1, 810/1, 808/3 -- and every pass restored the file and proved
  the restore with a byte compare before the next break was planted. Citation churn measured
  rather than estimated: the block is +171 lines, so every pointer below its insertion point drifts;
  `python3 scripts/check-decisions.py --citations factory/selftest.sh` run before and after names 21
  pointers moved, the repair is digits-only over 18 rows, and digits-only is asserted by construction
  (every digit replaced by `#`, the two sides byte-identical at equal length, 21 numbers moved and 26
  numbers on the same rows untouched) and by the checker going from 21 refusals to exit 0.
  `POINTER_DEBT` does not move: every token this entry mints carries its quote. Gate, both ways,
  because the second half is not this ticket's to fix -- `env -u FACTORY_TICK_UNIT make verify` prints
  `factory/selftest.sh: 811 passed, 0 failed` and `verify: OK` at rc 0; the same gate in the timer's
  own environment, which exports `FACTORY_TICK_UNIT` as the unit name for issue 368 here, prints `810
  passed, 2 failed`, and the two reds are `a bare run journals nothing` and
  `control: one note can suppress the other` -- the two legs #425's title names, whose repair is the
  allocator's journal path, not this leg. Both passes print the identical set of 880 leg lines, so
  those two legs are the whole difference. Their headline totals differ by one rather than two because
  the second leg counts a red and does not count its green: `factory/selftest.sh:18095` "on the reach printf replaces the blind line"
  is reached with no `pass` increment while every red arm of that leg does `fail=$((fail + 1))`. That asymmetry belongs to #327's leg and is reported rather than edited
  here. The classifier in this ticket's title was read and not believed. It names PR #354 as the
  delivery of this repair; `gh pr view 354 --json number,title,state,mergedAt,headRefName,files` read
  back MERGED at 2026-11-14T13:41:48Z, head `issue-313`, six files. `gh pr diff 354` at 105971 bytes
  names `index_exec_problems` twice, both times inside `factory/DECISIONS.md` prose where `H-0168`
  files this defect, and its five `100755` lines are three of git's own `index <sha>..<sha> 100755`
  executable headers, one each for `factory.sh`, `selftest.sh` and `triage.sh` -- scripts #354 edited
  while already executable, not modes it set -- plus those two prose rows. Trunk-wide is stronger than
  any diff: of the 180 commits on `origin/main` that touch `factory/selftest.sh`, 136 hold the
  function byte-identical to the ticket's specimen and 44 do not contain it at all -- `md5sum` over
  the extracted body answers two values across the whole history, and the second is
  `d41d8cd98f00b204e9800998ecf8427e`, what `md5sum` gives an empty extraction. What #354 did with this
  defect was file it: `H-0168` is that branch's entry and its own text says "Filed as #368". So the
  requirement was open, and this entry is its delivery. What lost: a conflict tick still reads red
  until it stages, because the chosen option refuses rather than guesses; the leg's sentence is
  produced by two functions where one used to print it, which is one more name to keep in step; +171
  lines moved 21 published pointers, the price #381 still owns; and the block plants four scratch
  repos per run, which is what a fixture that asks git rather than trusting a string literal costs.
  Merging is the supervisor's read, not this entry's.

## H-0244 · The conflict arm wrote the stream #351's sweep exists to preserve into `mktemp`, so a killed conflict pass lost the reason twice — one helper names the file now, and a real conflict activation killed by SIGKILL proves which directory holds it

- Question: `factory_worktree`'s stderr has two homes — `factory_tick` writes `$FACTORY_RUN/worktree-stderr.$$`
  and `factory_resolve_conflict` writes `$(mktemp)` — and the `-mmin +180` sweep reads only the first, so
  #351's backstop for the pass that dies between writing the stream and reading it covers the arm that
  succeeds and skips the arm that blocks. Preserve the conflict arm's stream, and prove the preservation
  rather than assert it?
- Options: bind the stream to the box and delete it on `RETURN`/`EXIT` so nothing is left to sweep | journal
  the refusal the moment the tree command fails, ahead of the read, and let the sweep's conflict case go |
  give both call sites one helper in `common.sh` that returns the path the sweep already matches inside
  `$FACTORY_RUN`, and pin it with a conflict activation SIGKILLed at the journal line beside a control that
  puts the `mktemp` line back | widen the sweep with a second `find` over `$TMPDIR`
- Chose: give both call sites one helper in `common.sh` that returns the path the sweep already matches
  inside `$FACTORY_RUN`, and pin it with a conflict activation SIGKILLed at the journal line beside a
  control that puts the `mktemp` line back
- Why: the two claims #351 shipped are "the run directory holds a stream, not a verdict" and that the sweep
  is "the backstop for the one pass that cannot delete anything", and the conflict arm satisfied neither: it
  wrote outside the swept directory, and it is the arm whose stream is the reason's only copy, because `die`
  inside a command substitution dies the subshell so nothing but `CONFLICT-BLOCKED` ever reads the file. A
  pass killed there loses the reason in the directory nobody opens and in the journal, which is the same
  outage as never writing it. Option 1 is refused on mechanism: `RETURN` and `EXIT` traps do not run on
  SIGKILL, the death under test, so a cleanup trap narrows the window without closing it, and doing it
  properly inside the function needs `set -o functrace` — a per-command cost across the whole arm, paid for
  a window the signal ignores anyway. Option 2 is refused because the journal line is a rendering: the
  shipped `CONFLICT-BLOCKED` line folds the stream's newlines and cuts the result at 220 characters, so
  writing a line earlier does not preserve the bytes — and a second class emitted ahead of the read would
  put two lines in front of one blocked branch while leaving the uncut stream, which is what the ticket asks
  to keep, nowhere to be found. Option
  4 is refused because `$TMPDIR` is not the repository's directory: it is whatever the environment says at
  the moment `mktemp` runs, so a sweeper can only guess at it, and a `find -delete` over a directory shared
  with every other program on the box removes files this harness did not create. It also leaves the two
  names in place, which is the drift the ticket is about: one writer, one name, and the sweep matching that
  same name, is what makes the fix and the backstop unable to part again. What lost, stated as measured:
  `mktemp`'s collision safety is traded for `$FACTORY_RUN/worktree-stderr.$$`, and the cost is nil — `$$` is
  unique among concurrent passes and the sweep's pattern already reserves the name — but the *permissions*
  move and that is a real loss: `mktemp` made the stream `0600` in `$TMPDIR`, and the new file is `0664` in
  `$FACTORY_RUN`, measured on this box as the same mode and directory the pass already gives `run/lock` and
  `factory/log/supervisor.log` (`0664` in `0775`), so the bytes newly readable outside the owner are git's
  own stderr past the 220 characters the journal line keeps, and only until the arm reads it or the sweep
  takes it; the helper is indirection over a parameter that used to be spelled inline, and the conflict arm
  now asks `common.sh` for a path it used to compute itself; and the three new legs are among the slowest in
  the suite, because two of them build a real conflict activation and let the supervisor run, which is the
  only way to ask a question about a filesystem after a kill. The
  kill is a `DEBUG` trap delivered by `BASH_ENV` with `set -o functrace`, guarded on `$0` so the child `bash`
  running `triage.sh` cannot pull it, and SIGKILL because it is the signal the ticket names and the one a
  shell cannot catch, forgive or unwind — measured on this machine's bash 5.3.9 before it went into a
  fixture, standalone and then inside the box: the trap fires on the `CONFLICT-BLOCKED` line inside
  `factory_resolve_conflict`, the pass dies at 137, and the stream is still in the directory. Two traps in
  the fixture itself were measured out first: a `DEBUG` trap without `functrace` fires only in top-level
  code, so it would have passed both legs as a fixture that never exercised anything, and `proc_new`'s
  cleanup refuses to remove a clone that holds a registered worktree outside itself, so the sibling tree the
  fixture creates goes out by `worktree remove --force` before the next box — without that, the leg after a
  green leg turns red over a tree it never made. Two notes on the record itself: this entry is H-0244 and
  the checkpoint's subject reads `pre-H-0242` because the checkpoint was taken on the id believed before the
  allocator ran — the allocator journalled H-0244 for unit unclaimed:364 at 13:57Z, 14:12Z and 14:19Z, and a
  scan of every refs/heads and refs/remotes after `git fetch --prune origin` finds the ceiling at H-0243 (on
  issue-368) with H-0242 published on issue-362, so H-0244 is the first free id above the ceiling, not a gap
  nobody has to account for. The two `docs/factory.md` pointers below were re-checked after the documentation
  section was written, because the first draft cited line numbers that the new section had already moved.
- Checkpoint: 1c656b542ede0f7e9cf24701972c64012eff8127
- Effect: `factory/common.sh:5899` "factory_worktree_stream() {" answers the path and creates nothing, with
  `factory/common.sh:5906` "printf '%s/worktree-stderr.%s" naming the directory and the pattern in one place;
  `factory/factory.sh:1258` "worktree_err=$(factory_worktree_stream)" is the conflict arm and
  `factory/factory.sh:1567` "werr=$(factory_worktree_stream)" is the tick, both on the same helper, with the
  sweep at `factory/factory.sh:345` "-maxdepth 1 \( -name 'worktree-stderr" unchanged and now covering both. In the suite,
  `factory/selftest.sh:7457` "proc_kill_enable() { # <needle>" writes the `BASH_ENV` kill file,
  `factory/selftest.sh:7473` "proc_branch_elsewhere() {" holds the box's branch in a tree the supervisor did
  not build so the refusal is `factory_worktree`'s own words, the row
  `factory/selftest.sh:7487` "proc_conflict_row() {" puts the `CONFLICTING` pr:900 case through the
  fixture's `gh`, and
  `factory/selftest.sh:7507` "proc_kill_teardown() {" takes the sibling out before the next box. The leg
  `factory/selftest.sh:7534` "proc_killed_conflict_pass_keeps_its_reason() {" requires rc 137, no
  `CONFLICT-` line, and exactly one `worktree-stderr.<pid>` holding the sentence `branch issue-900 is checked
  out in`; `factory/selftest.sh:7605` "proc_mktemp_is_the_difference() {" is the W-control, the shipped line
  put back verbatim in the same fixture, requiring the swept directory to be EMPTY;
  `factory/selftest.sh:7641` "proc_both_arms_name_one_stream() {" refuses a call site that spells the path
  out, a `mktemp` on a code line of `factory/factory.sh`, and a helper answering outside `$FACTORY_RUN` or
  with a name the sweep will not match. The operator's half is the section
  `docs/factory.md:1588` "conflict arm's stream lived outside", and it sits beside
  `783666b7:docs/factory.md:1513` "the backstop for the one pass that cannot delete anything", the sentence it
  narrows.

## H-0245 · Three append-only files conflict in this round instead of two, so the union is keyed per file -- entry id, whole leg, section -- and every pointer is re-aimed from the tree where it was true

- Id: two allocator reads, both journalled, a census of every ref, and a collision the allocator cannot see. `bash factory/next-decision-id.sh factory/DECISIONS.md` at 15:27:22Z and again at 15:33:43Z answered `H-0245`, journalled as `2026-11-17T15:27:22Z DECISION-ID H-0245 unit=conflict:431 branch=issue-334 (allocator, factory/DECISIONS.md, REFRESH 18s union)` and `2026-11-17T15:33:51Z DECISION-ID H-0245 unit=conflict:431 branch=issue-334 (allocator, factory/DECISIONS.md, REFRESH 8s union)`, and each read was paired with the same call against the root log, which answered `D-0086` at 15:27:22Z and 15:33:52Z, so the two logs cannot collide on a number. That the two reads agreed is itself the check: a fetch between them pulled in `54610ca`, and an answer that moved after a fetch would have been the sign to stop and re-cut the checkpoint. The union was then tested against refs rather than trusted -- `git for-each-ref refs/heads refs/remotes` names **82** refs, **71** local heads and **11** remotes, and `git grep '^## H-0245'` over every one answers **nobody**, while `H-0243` stands on `refs/heads/issue-368` and its `origin` twin and `H-0244` on `refs/heads/issue-364` and its twin. What no ref shows is in the journal: the same `supervisor.log` carries `2026-11-17T15:11:16Z DECISION-ID H-0245 unit=unclaimed:365 branch=issue-365`, the same id handed to a live sibling **966s before** this unit's first read, on a branch (`refs/heads/issue-365` at `7659ccc`, no pull request yet -- `gh pr view 437 --json headRefName` answers `Could not resolve to a PullRequest with the number of 437`) whose log does not yet carry the heading. That is the allocator's documented shape and not its failure: its own header says "This is a collision-free read, not a lock", the journalled line exists so the end-of-tick pass can call an unearned heading `DECISION-ID-UNEARNED` rather than to reserve a number, and the precedent sits four rows above this one, inside `H-0242` -- the very entry the shipped parser cannot read, named in `What lost:` below: "ids are owned only when committed, the blind read was 17 minutes stale, and if `issue-364` lands its own `H-0242` first the duplicate-id rule at merge decides, as it did for `H-0240` itself". Same shape, one round earlier: a sibling's allocation, a fetched read, and the gate as the arbiter. Both timestamps are on this row so that unit renumbers without re-deriving any of it.
- Question: `main` moved from `883b5e8` (PR #432, the eighth sync's base) to `54610ca` (PR #434, the `#362` unit, carrying `H-0240` and `H-0242`) while this branch sat `APPROVED` on head `fba73df`, and PR #431 reads `CONFLICTING`/`DIRTY` on **five** paths of which **three** actually conflict -- `factory/DECISIONS.md`, `factory/selftest.sh`, `NEXT.md`, every one append-only, grown on both sides, one hunk each. What resolution leaves every unit's work in the tree, every citation openable, and the suite's own tally a single sentence?
- Options: take one parent whole per file (`git checkout --ours` or `--theirs`) | concatenate each hunk's two sides in hunk order, markers stripped, and let the next reader sort it out | a union keyed per file by what each side actually appends -- entry id in the decision log, whole-leg block in the suite, section in the hand-off -- each side carried byte-identical from its own parent, and every pointer whose landing row the merge moved re-aimed by row identity from the tree where that pointer was true
- Chose: a union keyed per file by what each side actually appends -- entry id in the decision log, whole-leg block in the suite, section in the hand-off -- each side carried byte-identical from its own parent, and every pointer whose landing row the merge moved re-aimed by row identity from the tree where that pointer was true
- Why: a side taken is a deletion with a merge commit in front of it, and the census sizes it. `^## H-` headings: **231** at the base, **236** on this branch, **233** on trunk, **238** in the union -- so trunk's copy of the log retires five entries this branch shipped and paid review for (`H-0234`, `H-0235`, `H-0237`, `H-0238`, `H-0241`) and this branch's copy retires the two that arrived with #434 (`H-0240`, `H-0242`). The same instrument read against the suite says the same thing about legs instead of entries: ours' side of the `factory/selftest.sh` hunk is the 316-row `#334` journal-retention block and trunk's is the 293-row `#362` block, disjoint whole legs, so taking a side deletes 293 or 316 rows of somebody's gate. Concatenation looked like the cheap correct answer this round and is not: the two sides do not end in the same shape -- this branch's log ends with no final newline at all, trunk's with exactly one -- so joining them blind hands the last entry to the parser in whichever shape happens to land last, and neither order repairs the 37 citations that still name rows the merge moved. The re-aim, not the splice, is the expensive half, which is the sentence #318 and `H-0237` were written to buy. It was run by row identity and never by a delta, and the reason is measured in this tree rather than argued: the 37 pointers carry **two different deltas inside one file**, `+25` twenty-eight times and `+317` nine times, so any file-wide offset puts one family on its row and the other family on a row that also holds its quoted text -- and the shipped anchor rule compares the quoted text at the row named, so a pointer that lands on a copy of its own quote passes the gate while naming a different statement. Identity also answered *which parent to re-aim from*, a question an offset cannot ask: **28** of the 37 were true at this branch's tip and **9** were true only on trunk, which had written them into the block it appended, so each was matched from the tree that made it true, by the pointed-at row plus three context rows on each side, and **37 of 37** matched exactly one row of the merged file. The premise was read before the repair, not after: `python3 scripts/check-decisions.py` on the resolved bytes exited 1 with **37 unopenable** citations and 0 broken anchors, and all 37 were inside the 37 this unit re-aimed -- the failure count and the repair's scope agreeing before either was believed.
- Checkpoint: 43943de
- Effect: five paths differ between the parents and all five move in this commit; three are resolved by hand here (`factory/DECISIONS.md`, `factory/selftest.sh`, `NEXT.md`), two arrive from trunk whole (`docs/factory.md`, `factory/factory.sh`), and `factory/common.sh` is identical on both sides so it never conflicted. The non-deletion proof is one identity, true of all five files: merged rows = base + ours + trunk, no remainder -- `NEXT.md` 882+163+24=1069, `docs/factory.md` 2341+101+25=2467, `factory/DECISIONS.md` 12652+250+223=13125, `factory/factory.sh` 1861+0+98=1959, `factory/selftest.sh` 21974+317+319=22610. Counted a second way, by unique non-blank rows added over the base: `docs/factory.md` ours +87 trunk +24, `factory/factory.sh` ours +0 trunk +103, `factory/selftest.sh` ours +234 trunk +250, `NEXT.md` ours +242 trunk +21, every one present in the merged tree, **0** absent; `factory/DECISIONS.md` ours +234 with **11** absent and trunk +272 with **9** absent, and those 20 are exactly the rows this unit re-aimed -- 11 in this branch's entries (`H-0234` 3, `H-0235` 4, `H-0237` 2, `H-0238` 2), 9 in trunk's (`H-0240` 8, `H-0242` 1) -- all 20 present digit-folded. The hunk geometry is not remembered off a terminal: re-run `git merge-file -p` over the three blobs (`git show 883b5e8:<path>`, `43943de:<path>`, `54610ca:<path>`) and it prints one hunk per file, markers at 12893/12904/13127 in the log (ours 10 rows, trunk 222), 21982/22299/22593 in the suite (ours 316, trunk 293) and 1022/1047/1071 in the hand-off (ours 24, trunk 23). Union shape, per file. Log: ids ascending, one blank row at the seam, **238** `^## H-` headings in the union = 231 base + 5 ours + 2 trunk, **239** with this entry, **0** duplicates and **0** out of order, and the EOF shape decided rather than inherited -- trunk's single final newline, because the union's last entry is trunk's and this branch's copy has no final newline to carry. Suite: ours' block, one blank row, trunk's block, both verbatim, and `^reached_verdict=1$` still occurs **exactly once** across base, ours, trunk and merged, because a second copy of the suite's closer would print the tally twice and the tally is the one number the suite tells the operator. Hand-off: ours' five hard-rule bullets, one blank row, trunk's `#362` section, and then this unit's own write-up on the union's bytes -- the stale queue section (rows 76-95, still advertising #424/#426/#428) replaced whole by the ninth sync's read, owed items **54**, **55**, **56** appended to the list, and the ninth re-measurement section after the eighth, which takes the file from the union's 1069 rows to **1169**; zero-loss measured the only way that works here, every non-blank row of the pre-write-up file outside the deleted section counted against the shipped file: **970** carried rows, **0** absent, owed numbering contiguous **1..56**, one level-1 heading, **16** sections. `bash scripts/check-next-md.sh` rc 0 and its self-test **18 cases** rc 0 on these bytes. The word "ninth" is the hand-off's own sequence, not this pull's: the sixth section is this branch's at `883b5e8:NEXT.md` and the seventh and eighth arrive from trunk at `54610ca:NEXT.md`, so it is a lineage count four branches share, and the ordinals in this family are artifact-local -- `H-0241` titles itself this pull's second base sync while #431's body calls the `H-0237` round this branch's seventh base sync, three counts of one stretch of work in two files. That is why this round's own hand-off heading names its two parents, `fba73df` and `54610ca`, instead of an ordinal: the pair is re-runnable, the ordinal is not. Entry fidelity, origin-attributed -- each merged entry compared with the tree that wrote it, the merge base for an inherited entry and the appending parent for one that is new there, trailing blank rows stripped: of the 238 union entries **196** are inherited and byte-identical to the base; **35** are inherited entries at least one parent had re-aimed, and the union carries **trunk's** digits for **33** of them and **ours** for **2** (`H-0096`, `H-0169`); the **5** entries this branch appended are byte-identical to its copy except **4** that differ only in the digits of this unit's re-aim (`H-0234` 3 rows, `H-0235` 4, `H-0237` 2, `H-0238` 2); the **2** trunk appended differ only in digits (`H-0240` 8 rows, `H-0242` 1); and **0** entries match neither parent, so nothing was rewritten in any other way. A first census of the same tree said "232 of 238 byte-identical to the parent that wrote them" and is withdrawn here rather than left standing: it compared every inherited entry against this branch's copy, so it booked the **33** entries where the union kept *trunk's* re-aim as if this unit had rewritten them -- and a fidelity number that cannot say whose digits it is quoting is not a fidelity number. Pointers: 37 anchored citations re-aimed across 20 rows, 36 of them into `factory/selftest.sh` and 1 into `docs/factory.md`, and the repair touched nothing else -- the pre-repair and post-repair logs differ on exactly those 20 rows and their digit-folded diff is empty, **0** rows whose non-digit text moved. GATE on these bytes: `python3 scripts/check-decisions.py` reads rc 0 -- **309** entries, **905** citations, **546** owing an anchor, **0** unopenable, **0** broken anchors, `POINTER_DEBT` held at the recorded 546 with nothing added -- and `make verify`, run with `FACTORY_TICK_UNIT`, `FACTORY_TICK_BRANCH` and `FACTORY_LOG` unset from the tick environment, has its exit code and its last line quoted in the pull-request comment beside the sanitization named, per the `H-0230` practice, never from memory (#1180). The unsanitized run happened first and its three failures are named here rather than buried, because two of them are the leak and one is a red herring: with the tick environment inherited, `factory/selftest.sh` reported **818 passed, 3 failed** and exited 1 on `a bare run journals nothing` and `control: one note can suppress the other`, both allocator legs, with the real supervisor journal in `FACTORY_LOG` (read back: the `H-0245` line quoted in `Id:` above) sitting inside the fixtures' `PENDING` and journal-shape computations -- `H-0230`'s sanitization, re-measured as still live -- and on `the timer's scripts are executable`, which is the half-merged index and not these bytes: that leg compares `git ls-files -s -- factory/selftest.sh` against `100755`, and mid-merge the command answers **three** stage rows, so the leg's `[ "$mode" = "100755" ]` is handed a three-line value and refuses -- the mode is not the cause and that theory was falsified rather than inherited, because `git ls-tree` holds `factory/selftest.sh` at `100755` in the merge base and in both parents, and the leg's own shell re-run says one row of `100755` passes where three rows of `100755` do not. It is the count of index rows: the leg fails on any tree in the middle of a merge with a conflicted file, and answered one row at `100755` once the resolution was staged. The push into a pull request that reads `APPROVED` spends that approval without either command saying so; the post-push `gh pr view 431 --json reviewDecision,reviews,mergeable,mergeStateStatus` is quoted in the same comment, and re-asking a reviewer is the supervisor's poke (`factory_request_review`), not this unit's to write. Nothing merged, no label written, no reviewer asked, no machine-level configuration touched, and only this branch's own ref pushed. Roll back with `git revert -m 1` of the commit this row rides; `43943de` is the checkpoint beneath it.
- What lost: the ascending rule's usual toll, and a prediction that came true. Trunk's `H-0240` now reads *above* this entry while `H-0242` reads below it, so a reader following a forward reference can be sent upward for a number written later -- what ordering by id has always cost. `H-0241`'s `Effect` claim "`H-0240` absent here by design (it stands on `refs/heads/issue-362`, one above this id)" is false on this tree and answers **present, below `H-0241`**: #434 landed it, and `H-0241`'s own forecast -- "whichever of #434 and #431 lands second, trunk receives `H-0240` before `H-0241` and the merged sequence stays ascending" -- came true exactly as written, which is the first time in this log a renumber prediction has been closed rather than inherited. Its companion row in the hand-off, that merge order costs nobody a renumber, is now history, and the queue read replacing it is this sync's, under the hand-off's ninth heading: **3** open pull requests, **51** open issues, and all three pull requests `CONFLICTING`/`DIRTY` -- #431, #435 (`issue-368`, `APPROVED` at 15:18:53Z) and #436 (`issue-364`, `reviewDecision` empty, no review asked or given). The 51 is a `--limit 1000` read and the same call at gh's default page answers **30** issues at exit 0, so a bare sweep under-reports this queue by 21 and never says a page ended. That is the sentence the next unit needs: the same three append-only files are under all three branches, `H-0243` and `H-0244` sit on those branches *below* this id, so whoever syncs them next splices by entry id instead of appending, and `scripts/check-decisions.py` refuses both `is out of order` and a re-used id -- the cheap append is the one that cannot merge. Two findings survive this commit unfixed and are named in the hand-off as owed items 54 and 55; a third, owed item 56, records the two selftest legs that fail on a correct tree because they read the index and the inherited journal rather than the ref they describe. First, **the shipped checker cannot see one entry in `factory/DECISIONS.md`**: trunk's `H-0242` heading separates id from title with U+2014, `ENTRY` admits only `·`, `|` and `-`, so the file's **239** `^## [DH]-\d{4}` rows yield **238** parsed entries and `H-0242` is the only heading in either log the shipped parser skips -- the root log's **71** rows all parse -- so neither the duplicate-id rule nor the ordering rule can look at an entry that never parsed. Falsified rather than assumed, twice: a copy with that single character replaced by `·` makes the same shipped checker read **239** entries and then refuse the log at that row (`H-0242 is missing Question, Options, Chose, Why, Checkpoint`), so the separator is what silences it; and that entry's fields are bare `Question:` lines with no `- ` bullet, which `FIELD` requires too, so the separator is necessary and not sufficient -- fixing one character leaves the entry refused in a different way rather than invisible. Not repaired here, because a conflict resolution carries only the resolution (`H-0143`, `H-0144`), and because a duplicate id landing on trunk tomorrow would be called clean by a gate that is not looking. Second, **27 bare pointers**: the census over every unanchored `path:line` in the log resolves **364**, of which **337** land on a row identical in both parents and **27** land on a row this branch's tip did not have, **0** against both parents; the 27 are **23** into `factory/selftest.sh` and **4** into `factory/factory.sh`, they sit in only **8** entries (`H-0112` 3, `H-0130` 2, `H-0136` 1, `H-0139` 6, `H-0142` 2, `H-0145` 1, `H-0169` 9, `H-0200` 3), and **7** of those 8 entries are byte-identical to the merge base -- the eighth is `H-0169`, which carries this branch's copy. So the displacement is not text either parent edited: it is old unanchored coordinates whose targets moved under the union's numbering, and nothing in this tree can say whether any of the 27 still reads true, because a bare pointer carries no quoted text and every one of the 27 names a row of ordinary code (`\t}`, `\t\treturn 1`, a comment fragment) rather than a blank or out-of-range row -- which is what makes triage a human read and not a filter. `make verify` reads none of them, so they survive only here and in owed item 55. And the dates pin: the union cut at 13125 log rows (12652+250+223) with one seam blank beneath it and this entry takes the file to **13136**; 239 headings of which the shipped parser reads 238; 37 re-aims across 20 rows; 22610 suite rows; the hand-off at 1069 union rows and **1169** as shipped; 27 displaced bare pointers and 1 entry the gate cannot parse -- all against `origin/main` `54610ca` on 2026-11-17; the instruments, not the numbers, are the durable thing, and the `git merge-file` and census commands named above are how the next reader re-derives them without believing this row. One read this unit carried in its own working notes is refuted here and recorded rather than dropped: a pull-request head named `12f70b1`, approved at 12:25:56Z. `git cat-file -t 12f70b1` answers `fatal: Not a valid object name`; `git ls-remote origin refs/heads/issue-334` answers `fba73df`, the same sha `gh pr view 431 --json headRefOid` answers; and this store's remote-tracking reflog for the branch reads `4d81c15`, `670df88`, `fba73df` with nothing between. A commit this worktree had pushed would be an object here and a line in that reflog, and it is neither, so the named sha is a commit that has never existed in this repository and the approval the notes date at 12:25:56Z is the one the API dates at 14:18:30Z. That is #1180's failure class -- a receipt that reads like a read -- and the only remedy measured against it is the one used here: ask the artifact again, in a call of its own, and quote what the answer says.

## H-0246 · PR #435's base sync conflicts in ONE file where the checkpoint implied two, the merged coordinate belongs to NEITHER parent for 55 of 64 pointers, and the tail order that deletes this branch's whole entry passes the gate at rc 0

- Id: `H-0246`, from `factory/next-decision-id.sh factory/DECISIONS.md` twice: the first read answered `REFRESH 228s union`, and after the `git fetch --prune origin` the allocator's own line names, `REFRESH 0s union` with no `PENDING` note and the ceiling unmoved -- nothing was taken. Re-read a third time immediately before this row went in, same answer.
- Question: PR #435 read back before anything was written: `state=OPEN`, `baseRefName=main`, `mergeable=CONFLICTING`, `mergeStateStatus=DIRTY`, `reviewDecision=APPROVED`, `headRefOid=f133da6`. The rollback target `92bb18e648b854a44bcf495734fae739bbb7935e` is a `pre-H-0246` checkpoint a previous tick took and died on, one commit ahead of the pushed head, and it names `origin/main` at `54610ca`; this tick's own `git fetch --prune origin` had already moved `origin/main` to `449d6e7` (PR #431 merged), so the conflict was re-measured at the base it will actually merge into rather than inherited from the checkpoint's prediction. `git merge-tree --write-tree` names ONE conflicted path, `factory/DECISIONS.md` -- `factory/selftest.sh`, `NEXT.md`, `docs/factory.md` and `factory/factory.sh` arrive from `ort` without a word. The checkpoint's 15-drags-plus-one-seam split held at the new base (16 hunks, same census); its implied two-file shape did not. The seam is ours' 122-row `H-0243`, absent from `origin/main` so nothing is renumbered, against main's fresh 244-row run `H-0240` `H-0241` `H-0242` `H-0245` -- `H-0244` is held on the sibling `issue-364`, which is why main's run jumps. Where does ours seat, and which digits does a merged pointer carry when both parents re-aimed the same anchor at their own syncs?
- Options: union the seam by entry id, ours between main's `H-0242` and `H-0245`, and re-aim every coordinate the union moved from the merged tree | take main's tail whole | append ours' entry after main's run | keep one parent's digits on the 15 drags and leave the rest for the next sync | renumber `H-0243` to sit past main's run
- Chose: union the seam by entry id, ours between main's `H-0242` and `H-0245`, and re-aim every coordinate the union moved from the merged tree
- Why: the seam's three orders were RUN against the shipped bytes, not argued. Appending ours' entry after main's run is refused by the gate at rc 1 with `H-0243 is out of order (H-0245 came before it)`. Taking main's tail whole is the finding this entry exists to record: it reads **rc 0** -- `check-decisions: 238 entries`, 718 anchored citations, nothing to refuse -- while deleting all 122 rows of `H-0243` and one whole decision record, 238 entries against the union's 239 and 718 citations against 728. The gate is blind to the deletion half of a wrong merge, exactly as `H-0225` found from the other side, so the zero-loss census and not the green is the evidence here. The union itself: 240 `H-` headings before this row and 241 with it, unique and ascending, no descent. Digits were then taken from the merged tree alone. On the resolved-but-unrepaired tree the citation gate named 64 pointers in 45 rows that a reader cannot open, and every one of the 64 points at `factory/selftest.sh`; each was re-aimed by row identity, and the publishing parent was chosen by the only test that means anything -- the parent whose blob line at the cited number still holds the quoted anchor, since a coordinate is a promise true on the tree that published it. That test answered exactly once for all 64 (55 `origin/main`, 9 this branch, 0 ambiguous): the 55 move +171 from main's number and the 9 move +25 from ours. For the 55 this branch had already published main+146, so the merged number equals neither parent's in 55 of 55 cases -- a merge that took either side whole would ship a pointer to a line that does not hold the text. All 64 substitutions are digit-only over those 45 rows, each row asserted unchanged with its digits stripped and unchanged in length. Two of the four cases my first pass got wrong are worth naming, because both were caught by a census and neither by an argument: three pointers sit in this branch's own `H-0243`, so main's blob is not the tree they were true on and row-matching against it aimed them 25 lines low; and one of the four anchors (`2026-11-12T10:00:01.000000+00:00 h factory.sh[1]`, a padded journal fixture) occurs twice in the merged file, so it needed row identity rather than nearest-number. The sweep's reach was measured, not assumed: 27 of the 45 rows sat inside conflict hunks, where git at least asked, and **18 auto-merged with no word from anyone** and were named only by the citation gate. Tie-break 1: no `go.mod` line, stdlib and shell only. Tie-break 2: nothing here decides when a lockout starts or ends -- the only product-adjacent surface in this merge is the leg `H-0243` fixed at `factory/selftest.sh:22057` "index_exec_problems() { # <repo>", which refuses rather than proceeds when it cannot read a staged mode, and its unmerged verdict word is `factory/selftest.sh:22081` "unmerged at stage %s, mode %s". Tie-break 3: it is the only option under which every citation in the merged tree opens. Tie-break 4: one file resolved by hand, no product diff moves. Tie-break 5: `git revert -m 1` of the merge retires the whole sync and this entry with it; the checkpoint pre-dates the merge, so the resolution can be redone from the same conflicted bytes. Tie-break 6: `H-0173`, `H-0174`, `H-0176`, `H-0177`, `H-0180`, `H-0181`, `H-0221`, `H-0222`, `H-0245` and the rest of the family all carry their base-sync record on the merge commit, and this keeps that shape.
- Checkpoint: 92bb18e648b854a44bcf495734fae739bbb7935e
- Effect: the merge of `origin/main` (`449d6e7`) into `issue-368`, one file resolved by hand and four carried by `ort`, measured on the bytes this entry ships. The five paths either parent touched since the base are `NEXT.md`, `docs/factory.md`, `factory/DECISIONS.md`, `factory/factory.sh`, `factory/selftest.sh`; zero-loss census over all five on digit-folded `+` lines against the working copy: **0 of this branch's 320 added rows absent and 0 of main's 1798 added rows absent**, and 0 non-blank rows authored by neither parent in `factory/DECISIONS.md` and `factory/selftest.sh`. Both shell files parse (`bash -n`). The union keeps both intents: this branch's exec-bit fix is present in the merged suite intact -- `factory/selftest.sh:22088` "exec_index_verdict() { # <what index_exec_problems returned" and the four planted arms behind it -- and main's fresh run keeps its own rows at their published numbers above it at `factory/DECISIONS.md:46` "## H-0243 · A conflicted path has no stage 0" and `783666b7:factory/DECISIONS.md:13356` "## H-0245 · Three append-only files conflict in this round instead of ". `python3 scripts/check-decisions.py` on these bytes reads rc 0 over 915 `path:line` citations with 546 owing an anchor and **0 pointing somewhere a reader cannot open**, and `POINTER_DEBT` is 546 as it was on both parents -- no anchor was traded away to buy the green, which is the only reason the ratchet's silence would have meant anything. One slip of this unit's, disclosed: the first splice sliced one row too far and carried the `>>>>>>> origin/main` marker itself into the log; a marker census (16 `>>>>>>>` against 15 `=======`) caught it before staging, and the marker count is now 0 for all three shapes. The index is staged, which is the condition #368 is about: with all five paths staged, `git ls-files -s` answers one stage-0 row per path again, so the leg reads one mode per path -- and had this tick left any path unmerged to find out, the shipped code now says `unmerged` where it used to print `not 100755` beside a mode of `100755`, which is the defect `H-0243` exists to stop. The suite tally and `make verify` are quoted from the run that ships these bytes, in the pull-request body, never here (#1180).
- What lost: 55 rows of `main`'s published entries and 9 of this branch's own had their digits rewritten by this hand -- digit-only, each opened on the publishing parent first -- and the measurements beside those digits stay stamped on the trees they were taken on, so no re-read of that prose is implied by moving them. 18 of the 45 rows were drift this merge authored silently through `ort`, and nothing in `git` would ever have said so: #381 still owns that price, and this sync is its ninth measurement. Neither parent's fresh behaviour was re-derived here -- main's 16 commits and this branch's stage-0 read were checked for parse and for the additive census only, so the merged behaviour is unverified until `make verify` reports, and no leg asserts this branch's exec-bit arms against main's fresh `#346` and footprint blocks together. Trunk's `H-0244` is still held on `issue-364` and off trunk, a gap this merge neither authored nor can close. Rollback: `git revert` of this entry's commit retires the record alone, `git revert -m 1` of the merge retires the whole sync, and the checkpoint pre-dates the merge. No GitHub write beyond the pull request this branch already has, no label, no merge, no issue write, no governing file edited by this decision. Refs #368.

## H-0247 · PR #436's seam is forty-six regions in ONE file where forty-five are pure digit drift, and the re-aim instrument's symmetric window has no match for a pointer whose heading the seam itself spliced under -- so union by entry id wins again, and the instrument grows a forward-biased fallback

- Id: `H-0247`, from `factory/next-decision-id.sh factory/DECISIONS.md` three times: the first read on the clean pre-merge tree answered `H-0247` from the fresh union, the second -- after the resolve, on a union whose refs were 347s stale -- answered `H-0247` with a `REFRESH-BLIND` warning that names the rule this unit follows (refresh and re-read before the entry commits), and the read after `git fetch --prune origin` journalled it at `REFRESH 1s union` with no `PENDING` collision. Trunk did not move: `origin/main` was `d602854` at both reads.
- Question: PR #436 read back before any byte of this sync was written: `state=OPEN`, `baseRefName=main`, `mergeable=CONFLICTING`, `mergeStateStatus=DIRTY`, head `5d3a227`, main at `d602854`, merge base `883b5e8`. `git merge origin/main --no-edit` produced 46 conflict regions and every one sat in `factory/DECISIONS.md` -- no other path conflicted -- while this branch's `H-0244` and trunk's six fresh entries (`H-0240` through `H-0246`) both sit under the base's last entry, `H-0239`, so the two tails are interleaved by id and the log's ascending rule is what decides the shape of the merge.
- Options: union the seam by entry id, ours seated between trunk's `H-0243` and `H-0245`, and re-aim every coordinate the union moved from the merged tree | take trunk's digits for the 45 drift hunks and append ours' entry last -- refused by the ascending rule that `H-0246` ran against the shipped gate and got rc 1 | hand-resolve the hunks one by one -- forty-five of them differ only in digits, which is an instruction to script, not to eyeball.
- Chose: union the seam by entry id, ours seated between trunk's `H-0243` and `H-0245`, and re-aim every coordinate the union moved from the merged tree
- Why: the hunk classifier ran before the choice was made, not after: with markers stripped and digits folded, 45 of the 46 regions had ours-identical-to-theirs content -- pure coordinate drift from trunk's 30 commits -- and only the tail differed (`factory/DECISIONS.md:169` "## H-0244 · The conflict arm wrote the stream", 82 rows ours against trunk's 379 rows of six entries under `fe210232:factory/DECISIONS.md:13356` "## H-0245 · Three append-only files conflict in this round instead of "). The drift hunks take trunk's digits as the starting point because 140 of the 147 pointers the union broke were published in trunk's blob -- the same neither-parent-belongs-to-the-merged-coordinate shape `H-0246` measured, at the same skew. The tail splices by id because `H-0244`'s number seats it between `H-0243` and `H-0245`, and both assertions the resolver makes before writing -- each side's tail starts at a heading, no id appears twice -- are the cheap version of the census that later proves the whole merge.
- Checkpoint: ed47ff245a48e7aa6c939f8cc525df6e5476caf6
- Effect: one file resolved by hand-script, four carried by `ort`, measured on the bytes this entry ships. The union is 242 entries: a fidelity pass against both parents' blobs reads 198 byte-identical to the parent that wrote them, 44 digit-only, 0 differing otherwise; 242 headings, unique, ascending; zero-loss census over all five paths the parents touched since the base (`NEXT.md` ours +0 / theirs +393, `docs/factory.md` +25/+113, `factory/DECISIONS.md` +149/+645, `factory/factory.sh` +8/+106, `factory/selftest.sh` +261/+781): 0 rows absent digit-folded for either parent, 0 non-blank rows authored by neither parent. Both intents stand in the merged tree: trunk's stage-0 fix at `factory/selftest.sh:22088` "exec_index_verdict() { # <what index_exec_problems returned" with its verdict word at `factory/selftest.sh:22081` "unmerged at stage %s, mode %s", and this branch's helper at `factory/common.sh:5899` "factory_worktree_stream() {" feeding both call sites. 147 pointers across 42 entries were re-aimed, digits only (a per-line digit-fold identity assertion refuses any other edit), each chosen by which parent's blob held the anchor at the cited number -- 140 from trunk, 7 from ours' tip -- every one settled by a unique ±3-row context-window match. One pointer needed the fallback this sync ships: `H-0246`'s pointer at `783666b7:factory/DECISIONS.md:13375` "- Effect: the merge of" aimed at trunk's row of the `H-0245` heading, and the symmetric window is the one the seam itself broke -- the three context rows above that heading are `H-0243`'s tail in trunk but abut `H-0244` here -- so identity fell back to the heading plus six forward rows, which the splice never touches. A sync that splices entries below a cited heading breaks backward context by construction; the instrument now says so in code. `bash -n` is clean on all three shell files, the marker census is 0 for all three shapes in all five paths, and `python3 scripts/check-decisions.py` on the resolved bytes before this entry reads rc 0 over 934 citations with 546 owing an anchor and 0 pointing somewhere a reader cannot open -- debt unchanged, no anchor traded for the green. The suite tally and `make verify` are quoted in the pull-request body from the run that ships these bytes, never here (#1180).
- What lost: 147 rows across 42 entries had their digits rewritten -- digit-only, each one opened on the publishing parent before and after -- and the ascending rule again beat the cheap append, as `H-0246` proved by running the refusal. `NEXT.md` came from trunk whole (ours added 0 rows, so the hand-off replaced issue-334's head block per the contract, with that unit's record held whole by `git show 449d6e7:NEXT.md`). The `APPROVED` read on #436 is spent by the push into it, both commands silent about it, and the post-push review read is quoted in the body, not here. Nothing was merged, no label written, no reviewer asked, nothing pushed but this branch's own ref.

## H-0248 · Every clause of the retention contract assumes a bound already knows what "7 days" means, and one sentence about seven days spans 0, 11 and 19 files at one read of one directory -- so the contract gains a fifth clause that names the clock and refuses an answer that does not, and this unit still chooses no number

- Id: `bash factory/next-decision-id.sh factory/DECISIONS.md` answered `H-0248` on both reads and journalled each: `2026-11-17T19:34:09Z DECISION-ID H-0248 unit=unclaimed:334 branch=issue-334 (allocator, factory/DECISIONS.md, REFRESH 0s union)`, then the re-read immediately before this row was written, `2026-11-17T19:36:00Z DECISION-ID H-0248 unit=unclaimed:334 branch=issue-334 (allocator, factory/DECISIONS.md, REFRESH 111s union)` -- the answer did not move and neither read carried a `PENDING` note, so no id was taken above the one held. Worth naming in the row: the same id was handed to another unit tonight, `2026-11-17T17:55:07Z DECISION-ID H-0248 unit=conflict:436 branch=issue-364`, and that unit's entry landed as `H-0247`, so no ref carries `H-0248` and the union's answer is true twice over. It is still a read and not a reservation: a sibling that allocated this id and has not committed is invisible here, and the merge stays the arbiter.
- Question: the bytes and generations #334 still owes are `H-0188`'s, and this is the eighth dispatch on that ticket. The seventh posted a correction to the sixth at 2026-11-17T19:00:46Z, because with no clock named in an answer "7 days" spans 0, 10 and 19 files. What does a unit owe that ticket while the number itself is owed by someone else -- and when the correction its own work produced exists only as an issue comment?
- Options: post nothing and stop, leaving the correction in `#334`'s comment thread where the seventh unit put it | write the clock into the contract, a fifth clause in `docs/factory.md`'s retention section with its own re-measure, choosing neither a number nor a clock | ship the bound disabled by default behind two env knobs so the human's answer becomes a config write instead of a dispatch | widen `factory_worktree_busy` to `supervisor.log*` now, the safe half of clause 1, so whichever rotation is eventually chosen is already survivable
- Chose: write the clock into the contract, a fifth clause in `docs/factory.md`'s retention section with its own re-measure, choosing neither a number nor a clock
- Why: the thread is not where a contract lives. `docs/factory.md:2889` "The journal's retention contract, written down before anything bounds it" is the home `H-0234` chose for exactly this reason -- a rule that exists only in the prose that produced it is read by nobody who has to obey it -- and a comment is worse-placed than that prose: `check-decisions.py` opens every `path:line` in these logs on every `make verify`, and nothing anywhere re-opens a comment. Measured, the thread is already stale in the way the file is not, and the seventh unit's numbers survive re-derivation while its table does not: re-supplying its own cut, 2026-11-10T18:58:41Z, answers 10 by the filename stamp and 9 by `mtime`, exactly as reported; the same two sets at this unit's cut 39 minutes later answer 11 and 11. The joiners are named by that read: `20261110T191723Z.unclaimed:272.log` (named 19:17:23Z, `mtime` 19:26:28Z) enters both clocks and `20261110T183919Z.conflict:269.log` (named 18:39:19Z, `mtime` 19:04:40Z) enters the `mtime` clock only, so the two counts separate by one file in 39 minutes. So the durable artifact is not the table, it is the probe that re-derives it: run verbatim from the repository root it answers `total 227, A 11, B 11, C 19, D 0, E 0, F 19` at that instant, and A 12 / B 11 86 seconds later. The second option beat the third on the same ground `H-0234` withheld landing a bound: the *shape* is what clause 1 makes an obligation -- rotate at a tick boundary, or widen the guard to the whole generation set -- and that turns on whether the bound moves the file or truncates it, so shipping machinery picks the shape before anyone has the number. A rotator switched off by default is also a deletion path whose authorisation waits on one `Environment=` line, where this harness's rule for a missing input is to refuse; and it buys no parking either, because what the queue does with a waiting escalation is #437's open question, measured there as 6 dispatches and 3.06 h. The fourth option is the one `H-0234`'s `What lost:` deliberately left un-taken -- widening the busy guard pre-empts the shape the person picks -- and this unit found no fact that overturns it. The first option is the state `H-0234` was written against, "prose without something that fails", here prose without a coordinate anything re-opens. Tie-breaks in order: nothing here touches `go.mod`; the config rule that an ambiguity resolves toward locking the child out is a product rule, but its direction transfers -- an unset value must never mean "delete at zero"; the deciding one is that the chosen clause's obligation is to refuse an answer that names only a number rather than default the rest; then fewest files, one, docs only; then reversibility, one `git revert` of one commit; then convention, since the section already ends in a "Re-measure the inventory rather than trusting this page" block and the new probe is that shape.
- Checkpoint: 406d1b5cddaf9fa9fe533d71d68eb10c6a39d0aa
- Effect: one file, `docs/factory.md`, and nothing executable -- no script, no test, no production behaviour. `git diff --numstat 406d1b5cddaf9fa9fe533d71d68eb10c6a39d0aa -- docs/factory.md` answers `54 0` at head, and `54 0` for the effect commit `3131977` taken alone; the read is pinned to the checkpoint sha rather than to a moving ref on purpose, because a figure quoted beside a moving ref is a figure that goes false. The `48 0` this row shipped is retracted, and it was never a moving-ref problem: the same command against every state this commit passed through answers `51` at the first commit `83c8ca6` and `54` from `22d1bf0` onward, so `48` corresponded to no tree that was ever committed -- it was read off the worktree mid-append and quoted into the row that ships it. A figure pinned to a sha is only as honest as the minute it was read. The clause at `docs/factory.md:2977` "Name the clock, and the zone, or refuse the answer"; the re-measure at `docs/factory.md:2999` "because those numbers are of one minute rather than of a head"; the precondition at `docs/factory.md:3014` "printed because the block's worst answer is a quiet one"; the clocks' own divergence at `docs/factory.md:3022` "A and B are one predicate under two clocks". The ratchet caught this row moving its own ground twice, which is the guard doing its job on the unit that wrote it: the clause growing two lines put `2505`/`2520` one line low and appending three more to the precondition paragraph put `2527` three lines low, both refused with the true number named and both re-aimed rather than deleted. That refusal is measured, not assumed, because a warning that looks like a gate is the failure this repository keeps paying for: the same log copied to a scratch file with that one pointer set back to `2527` exits **1** naming 2530, and the identical copy carrying `2530` exits **0** -- `--log`, so the run narrows the corpus and does not judge the debt number, which is what that flag documents and nothing to do with the anchor rule. Measurements, one directory and one instant -- read 2026-11-17T19:37:42Z against cut 2026-11-10T19:37:42Z, the cut taken once into one variable, 227 transcripts and 58,792,819 B: filename-stamp seconds 11 files / 2,766,311 B; `TZ=UTC find ! -newermt` the same 11 files and bytes; `YYYYMMDD` prefix `<=` cut-day 19 files / 4,579,380 B; the same with `<` 0; `find -mtime +7` 0; `find ! -newermt` with the cut stamped bare 19. Then the same block again 86 seconds later, at 19:39:08Z against cut 2026-11-10T19:39:08Z: A 12, B 11, C 19, D 0, E 0, F 19 -- and the one file that separated the two clocks is named by `stat`, `20261110T193817Z.conflict:269.log`, stamped 19:38:17Z and last written 20:05:48Z, 27 minutes of appending after its own stamp, so a cut anywhere in that window calls it old by name and young by `mtime` and the shipped page carries that instance instead of a hypothetical. Two controls, both run before the claim was kept: `-mtime +6` names the `mtime` predicate's exact set -- two sorted lists `diff`-identical and asserted non-empty first -- so `+7` is an eight-day predicate and not a rounding, and its own `-mtime +7` list was asserted empty rather than assumed so; and the same `! -newermt` stamp under `TZ=UTC`, and written `2026-11-10T19:37:42+00:00`, answers 11 against the naive read's 19 on a box at `-0500` with `/etc/localtime` pointing at `America/Toronto`, so three characters of suffix are eight files. The unit's own zone is not readable from here and that is recorded rather than smoothed: `systemctl --user show-environment` is refused in this session by the harness's permission layer (`permission.rejected`, no HTTP, no output), so the shipped evidence is the file -- five `Environment=` lines in `~/.config/systemd/user/parental-lockout-factory.service` and zero occurrences of `TZ` in it. Owned as found: a python parse fed `'%Y%m%dT%H%M%SZ'` a stamp with the `T` and `Z` already stripped died at rc 1 twice before it measured anything; and a first glob of `2*T*Z.log` matched nothing -- transcripts are `<stamp>.<unit>.log` -- which made a `-mtime +6`-versus-seconds "identity" out of two empty sets, so that leg was re-run with `2*T*Z.*.log` and a non-empty assertion. The shipped block's own worst answer was demonstrated by accident and is why `total` is printed: issued with the wrong cwd, its `cd factory/log` fails, the `&&` chain dies, and all six predicates answer 0 at exit 0. The insert sits after clause 4 so that no existing coordinate moves, and that claim was written to survive its own commit, and did not survive it whole: pin the read to the checkpoint rather than to a moving ref, because a row that cites line numbers is itself a row of pointers -- `git show 406d1b5cddaf9fa9fe533d71d68eb10c6a39d0aa:factory/DECISIONS.md` and the same for `DECISIONS.md`, each through `grep -oE 'docs/factory\.md:[0-9]+' | awk -F: '$2>=2485' | wc -l`, answer `0` and `0` at the checkpoint -- and that is where the claim stops, because at head the same two greps answer `4` and `0`: the committed row contains this entry's own four pointers, and the root log still holds none. The invariant the sentence was reaching for does survive the commit, and the command that demonstrates it has to exclude the row it stands in -- `git show a798c45c73e5f86003a3f35855a51e6686e2ab3d:factory/DECISIONS.md` put through `sed '/^## H-0248/,$d'` ahead of the same grep answers `0` -- so nothing that existed before this entry sat at or below the insert. `python3 scripts/check-decisions.py --citations docs/factory.md` on this tree prints `citations pointing at docs/factory.md (51)`, every one of them in `factory/DECISIONS.md` -- the root log holds none -- so 47 were written before this entry and the four aimed at or below the insert are this entry's own, `2485`, `2507`, `2522` and `2530`, which is the arithmetic the row should have printed: 47 + 4 = 51, not 47 + 3 = 50. Owned as retracted, and it is one failure rather than three slips: `48 0`, `(50)` and the `0`/`0` read as an invariant across the commit were each quoted from a read taken while the append was still moving and none was re-grepped against the bytes that ship it, which is the precise failure this row elsewhere claims to have guarded by pinning its reads to shas -- a sha pins the tree, not the moment of the read. All three were caught by an outside read at 2026-11-17T20:02:07Z against head `a798c45`, and this row is that correction: the fix is this file and nothing else, the clause's own anchors at `2485`/`2507`/`2522`/`2530` cannot move because no line of `docs/factory.md` changes here, and `check-decisions.py` keeps the result honest on every later run.
- What lost: the clause is prose, and unlike `H-0234`'s two hazards there is no shipped line to mutate into a failing leg -- a bound that silently defaults its clock stays green until the day it deletes the wrong cohort, and the probe is documentation that `make verify` never runs. Its numbers are of one minute, the seventh unit's went stale in 39 minutes, and a reader who copies "11 files" into an implementation has copied a date; the row says so, which is all that is available. It constrains the answer and not the queue: #334 will be dispatched again because nothing parks a waiting escalation (#437), and this is the eighth dispatch's record of choosing nothing on purpose. And it is 48 more lines in a file the merge loop already re-fights every trunk merge (#381, #428) -- appended inside that file's last section precisely because a sibling branch that has already written a pointer into the shifted region will conflict at merge, which no read from this tree can rule out.

## H-0249 · The six clocks clause 5 asks for are a tool now, with refusals where it printed zeroes

- Question: clause 5 of "The journal's retention contract" makes an implementer evaluate six named clock
  expressions and price a proposed bound against each, and `H-0248` shipped that block as documentation
  only -- its own hand-off records that the probe "fails quietly rather than loudly", printing zeroes at
  exit 0 in any directory that is not the journal. Should the six become a gated script, and should those
  zeroes become refusals?
- Options: (a) leave the block as documentation and let whoever implements the bound type it in, the way
  `H-0248` chose for its own reasons, a docs branch where the number was the only thing owed | (b) ship
  `factory/retention-census.sh`, pricing the six in one pass over one snapshot and refusing where the
  block printed zeroes | (c) ship that script and replace the page's block with a pointer to it, so the
  six arithmetic spellings live in exactly one artifact
- Chose: (b) ship `factory/retention-census.sh`, pricing the six in one pass over one snapshot and
  refusing where the block printed zeroes
- Why: the refusals are the half a page cannot carry. No `--days` or `--bytes` is exit 2, because a
  census that invented a bound would be the very policy clause 5 refuses; a directory with no
  `2*T*Z.*.log` behind it is exit 3 naming the glob, because `factory/log` is untracked and a fresh
  clone, a sibling worktree and a wrong `--dir` all answer nothing; and a `--now` that would price row E
  is exit 2, because `find -mtime` reads the real clock and takes no reference time, so that row would be
  arithmetic wearing a measurement's clothes. `H-0234` chose prose over the script `H-0187`'s `:status`
  would have been, and that reasoning still holds for a *bound*; it never held for an *instrument*, and
  clause 5's own worst answer is zeroes beside a `total 0` that is the reader's own working directory.
  Option (c) loses where `H-0234` stands: the page records what each clock *means* and why `mtime` is the
  one an implementation must name, and a page that cites a script instead of showing the arithmetic
  leaves a reader nothing to audit the script against. Option (a) loses on measurement -- the block
  printed `0` from all six arms in an empty directory at this head, and `total` was the only line saying
  so.
- Checkpoint: 64ec65e

  The checkpoint is empty by design, so `git revert` points at a tree rather than at a diff: it is the
  tree whose escalation asks for a retention number priced only in prose.

- Effect: `factory/retention-census.sh`, 751 lines, 32 functions counting with
  `grep -cE '^[a-z_0-9-]+\(\)' factory/retention-census.sh`, whose `--self-test` is one `make verify`
  step at `2adea1ba:Makefile:127` "journal retention census"; 46 lines in `docs/factory.md` beginning at
  `docs/factory.md:3044` "That block is now a tool, and the tool is gated"; NEXT.md's header and owed
  items 5-7; and this entry. Every one of the six clocks disagrees on live data at
  2026-11-18T00:11:40Z -- 240 transcripts, 61,383,549 B, a 7-day cut answering 20 files 4,950,258 B by
  the name, 19 by pinned `mtime`, 66 by the day-string `<=`, 0 by `find -mtime +7` and 28 by an
  unqualified stamp read in `-0500`, a 3.3x spread between the cheapest and dearest spelling of one
  policy -- which is clause 5's claim measured by the tool instead of asserted by prose. The self-test is
  falsified, not merely green: a seventeen-mutant battery -- row E's `>`, the transcript glob, row C's
  `<=`, the eviction sort's direction, a renamed `quiet:` line, a renamed `pinned:` line, the
  empty-directory refusal's exit code, the deleted `--days`/`--bytes` guard, a stray warning on stderr,
  the un-pinned zone on row F, the `differ:` arithmetic and the xtrace guard's uppercase `$-` arm --
  forces a non-zero `--self-test` on every mutant while the unmutated control stays green, and two of the
  seventeen were rebuilt after first shipping as no-ops that mutated nothing (an anchor replacing itself,
  an insertion leaving the value it claimed to overwrite in place). Seven `rc_clock` row assertions and
  four `rc_rows-differ` controls sit on a fixture whose planted total is asserted before any clock is
  read, so a glob drift moves the precondition rather than passing underneath it. The leg pins its own
  wiring at `factory/retention-census.sh:388` "rc_leg_makefile() { # <path to Makefile>", which refuses
  a `verify` recipe that dropped the step or carries it twice -- `H-0243`'s shape, learned twice on this
  harness. Three pointers this commit moved were re-aimed in it, digits-only with their anchors re-opened
  on the row each now names: root `DECISIONS.md` `2adea1ba:Makefile:155` "fixture window guard", `H-0190`'s
  `2adea1ba:Makefile:136` "python3 scripts/attack-manifest-self-test.py" and `H-0229`'s
  `2adea1ba:Makefile:155` "fixture window guard", each digits-only and re-opened on the row it now names.
  Cost measured: the `--self-test` in 0.51 s and a live census of 240 transcripts in 0.04 s, so
  the step belongs in `verify`; `POINTER_DEBT = 546` unchanged at
  `d4559fd:scripts/check-decisions.py:595` "POINTER_DEBT = 546".
- Decision: H-0249
- What lost: option (c)'s single source. The six arithmetic spellings now live in two artifacts, the page
  and the script, and they can disagree. The self-test defends the agreement only where the shipped
  `find` and the script's own `awk` are both runnable -- the live-fault leg runs `find` itself against a
  fixture whose mtimes it stamps from the real clock, so drift in a predicate is caught and drift in the
  page's prose is not. `H-0248`'s probe stays in the page for that reason, and a unit that retires it
  should carry the comparison, not only the pointer. What also lost is a `--self-test` under `bash -x`,
  refused at `factory/retention-census.sh:738` "rc_refuse_xtrace() {" before `rc_self_test` runs: a
  traced function returns its trace on stdout, because `rc_row` and `rc_find_cut` are command
  substitutions, so the legs read trace lines as rows -- measured 13 legs failing 67 of 79 row
  assertions under `bash -x` in the same minute the untraced run read green. A census under `bash -x` is
  still unguarded, so the assertion is refused, not the tool.

## H-0250 · The escalation marker's name resolves to nothing in this repository, so six days of honest escalations parked zero issues and the refusal that proves it went to journald

- Id: `bash factory/next-decision-id.sh factory/DECISIONS.md` answered `H-0250` twice for this unit, at
  `2026-11-17T21:18:21Z` and again at `2026-11-18T00:57:15Z`, each journalled as
  `unit=session:esc-label branch=fix/escalation-label-question`. Both reads are honest about the refs
  they could see and both are now stale in the same way, and saying so here is the point of the field:
  the supervisor's journal holds **six** allocations of this one id across **three** units by 01:36:30Z:
  mine at `2026-11-17T21:18:21Z` and `2026-11-18T00:57:15Z`, `unclaimed:334` at `00:52:29Z` (its union
  REFRESH-BLIND, 325s), and `unclaimed:365` four times between `01:08:25Z` and `01:36:30Z`. A read at
  `01:39:56Z` after a full `+refs/heads/*` fetch still answers `H-0250`, because `git grep -c
  '^## H-0250' <every origin ref> -- factory/DECISIONS.md` answers zero refs: all three have allocated
  and none has pushed, so the id is free by the allocator's own rule and the duplicate gate is what
  decides at merge which of the three keeps it. This is `D-0058`
  exactly (#303: two units, one id, "the gate found the alias where the two logs finally met"), and the
  allocator's own header names the arbiter: "This is a collision-free read, not a lock... the harness
  fixes that by cutting each unit from an up-to-date trunk and re-reading immediately before the entry is
  committed." Re-reading cannot see an unpushed sibling, so the entry that lands second is refused by the
  duplicate-id rule and re-aims. What made hand-numbering to `H-0251` worse is recorded nowhere else: an
  id taken by eye has no journalled allocation, so it prints a real `DECISION-ID-UNEARNED` line against
  this branch and quietly retires the allocator's authority to avoid one re-aim.
- Question: which label parks an escalated issue, when the name seven files told a stopped unit to apply
  is not a label this repository has? #311 asked it on 12 Nov and it was never answered; #437 counted the
  bill on 17 Nov -- six dispatches and 3.06 h of tick budget to ask two one-line questions. The directive
  to settle it came from the repository's owner on 17 Nov: use `question`, and change every place that
  says otherwise.
- Options: keep `needs-human`, the name the instructions already spelled out | create `needs-human` with
  `gh label create` and leave every instruction alone | add a dedicated park marker named after the
  queue's own class, `parked` | move the shipped default to GitHub's built-in `question` label, a name every repository is created with
- Chose: move the shipped default to GitHub's built-in `question` label, a name every repository is created with
- Why: the first option is not a default, it is a park arm that cannot fire, and the measurement is the
  whole finding: `gh label list` answers eighteen names and `needs-human` is not among them -- three
  verbs agree on eighteen, and `question` is one of them, which is why the repair is a rename and not a
  write to GitHub's configuration -- while `PARKED` has **0 journal events** in `factory/log/supervisor.log`
  and in the 284 rotated tick transcripts beside it across the harness's whole history, units having
  escalated honestly since #301. The STRING `PARKED` appears 78 times in those files, and every one of
  the 78 is an echo: the `log_event` line quoted back by a transcript, or prose about the gap. Nothing
  has ever been parked. The sentence that names the cause is emitted **8** times -- as a bare `^triage:
  nothing is parked` line -- into **6** tick transcripts, and **0** times into the supervisor's journal,
  where it surfaces exactly once, quoted inside another unit's last line in a `TICK-UNDELIVERED` detail
  at 2026-11-17T22:15:45Z. The reason is mechanical: the queue read runs inside a command substitution
  and its stderr goes to the service's stderr, which is journald,
  while #248 exists to point a person at `supervisor.log`. So the queue re-dispatched escalations forever:
  #334, position 1, three ticks at the 2700 s ceiling, 8400 s of pass budget re-deriving a decision its
  unit is forbidden to make. Creating the name (option 2) is what the skill forbids in as many words --
  "not with `gh label create`" -- and a unit that manufactures the marker it was told to read moves the
  queue's decisions into a write no gate reads, which is what #315 asked by name this fix not become.
  Option 3 collides with the queue's own vocabulary: `parked` is already the *class* the row prints
  (`factory/triage.sh:74` "unclaimed | parked | delivered | branch_without_pr"), and #416 is this
  repository's filed lesson about one label meaning two things to two parties. `question` is a label
  every repository is created with, so an escalation needs no administrator and no write to GitHub's
  configuration; it exists here today, which the old name did not, and it is the name the owner chose.
- Checkpoint: a35657b1fc71a15927a87b3a2c0654360f4ed91e
- Effect: one assignment moves, `FACTORY_ESCALATION_LABEL` in `factory/common.sh`, and the reader
  `factory/escalation-label.sh` -- whose whole job is to print that value and refuse loudly when it is
  empty -- needed no edit and now prints a name the repository carries. `AGENTS.md` and `docs/factory.md`
  already named the variable rather than the value, which is #315's one-home rule holding under the
  rename it was written for; the places that had to change are the prose that asserted the name was still
  owed -- `docs/factory.md`'s `parked` row, its escalation section, its run-directory section, two
  `SKILL.md` paragraphs, and this file's census header. Executable effects, all of them: the queue read's
  stderr now has a home (`factory_triage_stream`, `factory/run/triage-stderr.<pid>`, journalled as
  `TRIAGE-STDERR`, bounded at 25 lines, deleted on both paths, swept with the worktree stream at the same
  age) so a park arm that cannot fire is visible in the file a person is told to read; two activation legs
  pin both polarities of that line, the plant being a state -- a configured name the fixture's label list
  does not carry -- rather than a stub; and the one-home census was re-derived, not re-tuned, because the
  name it policed is now an ordinary English word. The rename also *moves* lines, so the mover's duty came
  with it: 284 `path:line` pointers in this file now name a different line than they did on
  `origin/main`. 280 of them sit on lines whose only difference from `origin/main` is their digits --
  197 such lines, paired revision against revision with difflib on the raw text and admitted only where
  the digit-masked line is identical, so the number counts coordinates and never prose. The other 4 sit
  on sentences this change rewrote for its own reason: each quoted the assignment whose VALUE moved, and
  each keeps its promise by shortening the quote to the half that did not move, keeping the coordinate
  the gate reports rather than editing what the old entry asserted. `H-0247`'s precedent is the rule
  that made this a duty: re-aim every coordinate the union moved, from the merged tree.
- What lost: two things, and both are the rename's price rather than a mistake in it. (1) `question` is
  GitHub's conventional "Further information is requested", so a maintainer who puts it on an issue to ask
  that issue's reporter for more information takes that issue out of the queue. Measured before the edit:
  **0** open issues carry it, so nothing was silently parked by this change, and `blocked` -- which no
  code reads, and which #416 files as the same two-parties-one-label hazard -- stays the person's word for
  "a human owes this one". The attended half of #311, whether `blocked` is also a park marker, is still
  nobody's to answer and no code here reads it. (2) The census `esc_one_home` could no longer be a
  substring scan. It required zero hits of the name across nine instruction files and it was the guard
  #315 shipped; `grep -ci question` finds the name on 173 lines of those nine files -- eight of them
  carry it (`factory/selftest.sh` 66, `factory/common.sh` 37, `docs/factory.md` 27, `factory/triage.sh`
  15, `factory/factory.sh` 12, `SKILL.md` 10, `NEXT.md` 5, `AGENTS.md` 1; the ninth, the reader script,
  holds none) -- so a substring scan is red before anyone edits anything and
  loosening it to "anywhere is fine" reopens #315. It now polices the POSITION instead: the name may not
  appear at a label write, because that is the byte-string handed to `gh` (`--add-label
  zzprobe-does-not-exist` exiting 1 is the measured failure), and its control leg plants a label write in
  a copy of each live file and requires red. What that trade stops seeing, stated so nobody inherits it as
  a fact: a stale copy of the name in prose, with no flag beside it, is invisible to the gate now. Three
  receipts were re-flowed to pay the tax -- a `D-0047` command in `SKILL.md` that quoted
  `--remove-label blocked --remove-label question` and is now described rather than pasted, one sentence
  of this entry that tripped the new scan against itself, and the `common.sh` comment that named the
  control leg by its literal -- and one claim was corrected by measurement: the census header said `gh
  label list` answers eighteen names. Re-counted at this commit three verbs agree on eighteen (`--json
  name -q length`, `--limit 300`, and `gh api --paginate` over `repos/.../labels`), and the newest label
  here was created 8 Nov, so the nineteen written into an earlier draft of this sentence is a count of
  live state that no call reproduces any more: the number a reader needs is the one their own call gives.

  A second number in this entry, repeated in both code comments the change adds, was wrong in the same
  direction and is corrected here: `28` was the count of every line in `factory/log/*.log` carrying the
  quoted sentence -- which includes the `printf` line echoed back by a transcript and prose quoting the
  finding -- while the finding itself is an emission count. `grep -h '^triage: nothing is parked'
  factory/log/*.log | wc -l` answers 8, in 6 transcripts, and all three places now print 8 and 6.

  A third number needed a different kind of check, and the gate could not give it. Re-pointing 284
  coordinates is a scripted edit, and a scripted edit is judged by what it leaves pointing at nothing,
  which is what the gate reports as 0. But "nothing" means only "no anchor at that row": where the
  anchor fragment occurs on more than one row, the check passes on whichever row the script stopped at.
  Three of the 284 were wrong that way, and each would have led a reader into a different entry than
  the citation claims -- two `factory/DECISIONS.md` pointers whose anchor is the boilerplate opening of
  an `Effect` line, a string that begins dozens of entries, both re-aimed off their own entries' rows
  onto `H-0106`'s at 3565; and one `factory/selftest.sh` journal-fixture pointer whose anchor is a bare
  timestamp shared by every fixture row in its block, naming the `PASS` row while the prose is about
  the padded `LOG-AT` row that `git diff --cached --check` flags. The check that finds them is not the
  anchor: compare the BYTES at the old coordinate in `origin/main`'s copy of the target with the bytes
  at the new coordinate here. Pure drift leaves them identical, so 284 pointers reduce to 12 that
  differ, and 12 fit on one screen -- 4 naming the assignment whose VALUE this change moved, 8 whose
  cited line carries a coordinate this change re-aimed -- every one of them intended. So the rule for
  the next mover is: an anchor proves a row says what the citation claims, never that it is THE row; a
  re-aim is verified by content identity against the base revision, and only then by the gate.

## H-0251 · #366 reads `H-0159`'s two `README.md` 588 rows as one coordinate taken two incompatible ways four lines apart and says one of the two sentences is false: which file does the coordinate name, and which sentence carries the correction

- Id: `bash factory/next-decision-id.sh factory/DECISIONS.md` answered `H-0251` on three reads and
  journalled each -- `2026-11-18T02:07:15Z` at `REFRESH 1s union`, `02:12:55Z` at `REFRESH 194s` after
  the allocator's own warning said the union was stale, `02:12:57Z` at `REFRESH 0s union` after the
  `git fetch --prune origin` that warning names. No `PENDING` note on any read.
  `git log --all -S'## H-0251' -- factory/DECISIONS.md` answers empty, and a census of every live head
  (`git ls-remote --heads origin` answers 9) puts the highest id on any of them at `H-0250`, sitting
  unmerged on `fix/escalation-label-question`. Worth naming in the row: the journal handed `H-0250` to
  three different units before anyone committed it, so the allocator's answer is a read shared by every
  tree that asks, not a reservation -- the merge stays the arbiter.
- Question: the ticket files two readings of `H-0159` and refuses the pair. Read back at `3c09d6b`
  before anything was written: `git blame -L 7544,7550 -- factory/DECISIONS.md` says both rows were last
  written by `bc1c08cd` in one pass, inside an entry this branch took whole from `eee02eff`; the
  product-log row they describe is `3c09d6b:DECISIONS.md:1020`, and the token's only author is
  `4750e2a67`, which wrote it bare at `4750e2a67:DECISIONS.md:919`. Option one needs the coordinate to
  have meant the root `README.md` from the day it was written; option two needs each clause true of its
  own file. Which file does the coordinate name, which sentence is false, and what goes in the record so
  the next merge of these two logs does not re-open it?
- Options: the provenance clause is the false one and the coordinate meant the root README throughout |
  the census clause is the false one and the coordinate meant the capture README throughout | both
  clauses are true, one per file, and a clarifying sentence naming which row reads which is all that is
  owed | leave it unadjudicated and let the next merge of these two files re-open it
- Chose: the census clause is the false one and the coordinate meant the capture README throughout
- Why: content settles it, and the content is one `git show` deep. At the revision that wrote the token,
  `4750e2a67:testing/capture/README.md:588` is the line that reads "byte for byte — `lock.png`
  `b59bb2be…`, `testlock.png` `acc5ba4d…` — and `manifest.py check` passes" -- the two digests the
  product-log sentence is about -- and `4750e2a67:testing/capture/README.md:661-662` is the digest table
  that same sentence points at. The root `README.md` was 341 lines there, 349 at its longest in any
  revision it has ever had, and it names neither digest. So option one fails its own test: the
  provenance clause cannot be about a file that never had a 588th line. Option three fails because the
  two clauses disagree about ONE coordinate at ONE revision, not about two files -- a line cannot be a
  true target in one sentence and past the end of itself in the next. What is left is the census: a
  bare basename resolves to the first candidate, which is the root, so "inside a 349-line README" and
  "past the end" report what the instrument did, not what the record said. That is the ambiguity #367
  made a rule about and the reason `bc1c08cd` spelled every one of these rows out; `H-0162`'s `Why` at
  `3c09d6b:factory/DECISIONS.md:7797` already says the EOF verdict holds only under the root reading,
  and stopped short of calling a sentence false. Naming it is what #366 was for. The length test is
  stated here as a fact about two files, not filed as a gate: #318's option still owns that decision.
- Checkpoint: eb4c2cc20a3b8f79c6c2df3ce14a18651596b39f
- Effect: two files, nothing executable. `factory/DECISIONS.md`: a 22-line bullet at the foot of `H-0159`'s
  entry naming the referent and the false clause, then this entry. The append moves every coordinate
  below it by 22 lines, so 39 anchored pointers in this log were re-aimed by the mechanical rule -- each
  replacement made only after that pointer's own anchor text was found on line old+22, and the diff
  against the checkpoint answers 111 lines added and 18 changed, every one of the 18 differing in digits
  and in nothing else. `NEXT.md` re-headed for this unit with the sections that are still instructions
  carried forward. Neither `README.md` touched, no script, no test, no production behaviour.
  `python3 scripts/check-decisions.py` exits 0 on this tree: 315 entries, 955 `path:line` citations, 546
  owing an anchor -- the debt unmoved, because all 10 citations this unit adds name their own revision --
  0 a reader cannot open, 0 anchored and moved, and 67 revision-qualified exempt where the checkpoint had
  57.
- What lost: the ticket's two options both lose, and that is the finding, not a dodge: it filed a two-way question
  about rows that name one file. Also lost: the repair of `H-0152`'s and `H-0161`'s root-reading rows,
  which #366 does not let this unit make and `H-0143`/`H-0144` -- the objection `H-0159` itself files --
  forbids doing in place to another side's measurement. The guide's own summary, the paragraph that calls
  this "the token this log argues about most", stays as written: its sentence, that the root reading is
  past EOF, is true, and it stops at "reads the same token both ways" without saying which way was wrong;
  correcting it is the Follow-up below, not this unit's edit, because #366 names two files. And the 8-row
  census is not re-derived: the instrument was throwaway and nothing under `factory/run` exists in this
  worktree (`ls factory/run` answers no such directory), so this entry calls the 8 an instrument reading
  and does not restate it as a fact about the record. #318's length-check gate stays unmade and the 546
  stays owed.
- Refs: #366, #318 (the issue whose count both rows carry), #367 (the review whose one pass wrote both
  spellings), H-0152, H-0159 (the entry adjudicated), H-0161, H-0162
- Follow-up: one, named and not opened. The guide's summary of this token -- the paragraph in
  `docs/factory.md` that begins "the token this log argues about most" -- still closes at "reads the same
  token both ways" and points at `H-0162`'s Effect for the repair. Whoever next edits that file should
  end the sentence with the verdict: one coordinate, the capture README, and the census clause the false
  one. #366 names two files and `docs/factory.md` is not one of them, and no new issue is this unit's to
  open.

## H-0252 · PR #443's base sync is a TAIL seam of one fresh entry per side and a MID row whose six coordinates BOTH parents re-aimed their own way, so neither side's row can ship whole -- the merged coordinate is adjudicated by opening it on the merged tree, and the gate names one false pointer for the side that was refused and five for the other

- Id: `bash factory/next-decision-id.sh factory/DECISIONS.md` answered `H-0252` on both reads of this
  dispatch: the first before the checkpoint at `REFRESH 67s union`, the re-read immediately before this
  entry at `2026-11-18T03:25:48Z` answering `REFRESH 0s union` after the `git fetch --prune origin` that
  line names, which moved nothing (`origin/main` still `38a1fe4`, this branch still 3 ahead / 6 behind).
  No `PENDING` note on either read, so nothing of mine sat on a ref. The journal is the receipt for
  both reads and it refutes the comfortable reading of them: `grep 'DECISION-ID H-0252'
  $FACTORY_LOG/supervisor.log` answers **3** lines and the earliest is `2026-11-18T02:48:36Z
  DECISION-ID H-0252 unit=unclaimed:365 branch=issue-365 (allocator, factory/DECISIONS.md, REFRESH
  0s union)`, 33 m 53 s before this dispatch's first read -- this id had been handed to another
  unit before it was handed here. The union could not have said otherwise: `origin/issue-365`'s
  log ends at `H-0250` at the fetch this entry names, so the entry that id was read for has never
  been on a ref this side can open. `PENDING` reports an id this branch already holds and says
  nothing about an id another unit holds in a commit it has not pushed, and that asymmetry is the
  collision #442 journals re-measured at a new id, with the journal as its witness. The hole the
  merged sequence shows at `H-0250` is not this splice's, and it is not empty for long: two OPEN
  pull requests already carry a `## H-0250 ` heading on their heads -- `origin/fix/escalation-
  label-question` (#441) and `origin/issue-365` (#444) -- and `git log --all -S'## H-0250'`
  answers 2 commits, `431b24b` and `f7afafd`. So the id was handed out at least twice on top of
  the third time #442 journals, and whichever of those two merges second takes a renumber under
  `docs/factory.md:1930` "A gap in a log is".
- Question: PR #443 (`issue-366`) reads `OPEN`, `mergeable=CONFLICTING`, `mergeStateStatus=DIRTY`,
  `reviewDecision=APPROVED`, `baseRefName=main`, `headRefOid=2dd751a` -- one call, raw JSON, read back
  before anything below was claimed. Head is 2 commits over merge base `3c09d6b`; `origin/main` is
  `38a1fe4`, the merge of the sibling #439, six commits on, with this branch 3 ahead of it once the
  checkpoint landed. `git merge --no-edit origin/main` conflicts in TWO files and carries FOUR by `ort`.
  `factory/DECISIONS.md` in TWO hunks: a tail seam where this branch's fresh `H-0251` and main's fresh
  `H-0249` each append above the same `H-0248` closer, and ONE mid-file row inside `H-0229`'s Effect whose
  two sides are the same length and differ in exactly six coordinates -- the `Makefile` fixture-window
  guard at 152 on this branch against 153 on main, and five pointers into this log's own body at
  11529/11719/12274/12283/12292 against main's 11507/11697/12252/12261/12270 -- because this branch moved
  those five rows by +22 for its own insert while main moved the guard line and never saw that insert.
  `NEXT.md` conflicts as ONE region spanning the whole file, because a hand-off is overwritten rather
  than appended and both units overwrote it. Whose block heads the tail, which parent's digits does the
  shared row keep, and what does the hand-off owe when both sides rewrote it?
- Options: union the log by entry id -- main's `H-0249` then this branch's `H-0251`, ascending -- and
  adjudicate the shared row coordinate by coordinate against the merged tree, splicing the hand-off as
  this branch's head over main's tail | `git checkout --theirs` at both conflicted files |
  `git checkout --ours` at both | take one parent's shared row whole and let the other side's
  coordinates ship false | renumber this branch's `H-0251` above main's run so the tail needs no
  interleave
- Chose: union the log by entry id -- main's `H-0249` then this branch's `H-0251`, ascending -- and
  adjudicate the shared row coordinate by coordinate against the merged tree, splicing the hand-off as
  this branch's head over main's tail
- Why: the cheap orders were run against the shipped bytes, not argued. Deleting either side's entry is
  the deletion the zero-loss census exists to catch -- main's `H-0249` is 70 rows the trunk has already
  published and this branch's `H-0251` is the 109 rows this branch exists to deliver -- so both whole-side
  orders were refused on content, not on taste. Keeping this branch's block above main's was run through
  the checker and refused in its own words: H-0249 is out of order (H-0251 came before it); the log is a
  history and a history that jumps around cannot be bisected. The shared row is the interesting seam,
  because each parent is right about its own half and wrong about the other's: main's row kept whole is
  refused at rc 1 naming FIVE pointers (its 11507-family no longer holds that text -- this branch's
  22-line insert pushed the rows down), while this branch's row kept whole is refused at rc 1 naming ONE
  (the fixture-window guard, whose `Makefile` line moved from 152 to 153 when main added the census step
  to `verify`). The shipped row therefore takes main's guard number and this branch's five log numbers,
  and every one of the six was opened on the merged tree before it was kept; the same checker reads rc 0
  over it. Tie-break 4 (fewest files) separates the rest: the union edits the two conflicted files and
  nothing else -- no code, no script, no `Makefile` line, no page line, four paths arriving from main
  byte-for-byte. Tie-break 5: `git revert -m 1` of the merge retires the whole sync and this entry with
  it, the shape `H-0229`'s `What lost` row states as its own rollback. Tie-break 6: union by entry id is the family's own seam rule
  (the `H-0247` heading says "union by entry id wins again", and `H-0229`'s Options take "union both logs
  ascending by id"), and the hand-off rule is that a line another unit wrote and
  still true belongs in YOUR copy -- which is why the tail here is main's, owed items 5-7 and the
  stranger-warning about a branch left red by its own last commit included, rather than this branch's
  older four-item list. Renumbering this branch's `H-0251` was refused on the page's own rule --
  `docs/factory.md:1702` "a retired or renumbered id remains the thing a historical citation means" --
  because `H-0251` is already a durable citation on `issue-366` at `2dd751a` and in #366's delivery
  comment, and no id of mine collided with main's: the two runs here are disjoint, which is the case the
  page's renumber step (its step 3) does not describe.
- Checkpoint: fbd9474c693c002e343265c600ae35a2116c0cbe
- Effect: two files resolved by hand, four paths carried by `ort` (`DECISIONS.md`, `Makefile`,
  `docs/factory.md`, `factory/retention-census.sh`), measured on the bytes this entry ships. Zero conflict
  markers; 247 `H-` entries with this one and 246 without, ids unique and ascending, the five before this
  entry ending 246, 247, 248, 249, 251 with the 250 hole named above; the headings that have a non-blank
  line above hold at seven (2315, 3737, 4907, 6936, 8692, 9020, 9037 -- main's entry landed with a blank
  line added above its heading and this branch's kept its own, so the splice authored no eighth). Main's
  entry sits at `factory/DECISIONS.md:295` "## H-0249 · The six clocks clause 5 asks for are a tool"
  and this branch's at `factory/DECISIONS.md:489` "which file does the coordinate name"; the
  adjudicated row is the single `factory/DECISIONS/H-0229.md:8` "two files resolved by hand and twenty other".
  Zero-loss census over all six paths either parent touched since `3c09d6b` -- every non-blank added line
  of `git diff -U0 3c09d6b..<side>` compared against the working copy: the four `ort` paths lose nothing
  from either side; this log loses nothing once digits are folded (ours' 109 added rows show 1 row not
  byte-identical, main's 70 the same one, and that row IS the adjudicated row); `NEXT.md` accounts to two
  disclosed windows and nowhere else -- all 58 of main's absent rows are inside `38a1fe4`'s hand-off
  lines 1-67, its head and its shipped section, both named in this file's prune section, and all 9 of
  this branch's absent rows are inside its own old prune section at `2dd751a`'s `NEXT.md` lines 43-52,
  which this merge rewrote because those sentences said ONE hand-off had been dropped where now two have
  been. Against `2dd751a`'s tree the log is +180/-2 -- the 180 carries main's `H-0249` leg, this entry and
 the separator -- and both changed rows differ from their parent in digits
  alone; against `38a1fe4` it is +217/-18 and all 18 differ in digits alone -- so across the pair of logs
  this merge authors exactly one content change, that single shared row, and authored it from
  measurement. `python3 scripts/check-decisions.py` over the pair reads rc 0, 317 entries, 968
  `path:line` citations and `POINTER_DEBT` held at 546 -- unmoved, so no anchor was lost to buy a green
  and none added to buy this entry -- with 0 pointers a reader cannot open and 0 anchored and moved; the
  seven citations this entry adds each carry an anchor and every one of them was opened on these bytes
  before it was written.
  `make verify` and `bash scripts/check-next-md.sh` are quoted with their exit statuses in the
  pull-request comment on #443 from the runs that ship these bytes, never here (#1180).
- What lost: this entry decides only this sync. Neither side's measurement was re-derived for behaviour:
  the census tool, its `verify` step and clause 5's four paragraphs arrive from main unrun by this unit
  beyond what `make verify` runs, and `H-0251`'s adjudication arrives from this branch unchanged -- a
  `git revert -m 1` of this merge retires both together, which is the price of riding a merge commit and
  is why the checkpoint pre-dates it. Six coordinates in another unit's row were decided here, five to
  this branch's number and one to main's; each was opened on both parents and on the merged tree before
  it was kept, and that is another unit's prose edited here, owned here. `NEXT.md` drops two hand-offs'
  heads, each named with the revision and line window that recovers it, and rewrites nine lines of this
  branch's own previous hand-off -- the only place this merge deletes its own author's words, because
  those words counted one dropped hand-off where the merge makes two. The `H-0250` hole is left as found:
  #442 owns what the allocator journals, and renumbering is the refused option, not a repair.
  `POINTER_DEBT` stays 546, #318's length gate stays unmade, and the review this pull request already had
  is spent by the push this resolution forces -- nobody has been re-asked yet, and asking is not this
  unit's verb.
- Refs: #366 (the ticket this branch delivers), #381 and #428 (the re-conflict price this sync is one
  instance of), #442 (`H-0250` handed out three times), H-0249 (main's entry at the seam), H-0251 (this
  branch's), H-0229 (whose row was adjudicated here), H-0181 (the coordinate rule that row follows)
- Follow-up: one, named and not opened. `088826b3:NEXT.md:720` "the row about #425 says" and
  `088826b3:NEXT.md:723` "RED on its own shell." put the documented keyword in plain text immediately before a
  ticket number, in sentences whose whole point is that the number must stay open -- so the hand-off
  file refuses `python3 scripts/check-close-verb.py` with rc 1 on two rows, and this merge did not make
  that finding: each parent's copy refuses identically (`git show 38a1fe4:NEXT.md` and
  `git show 2dd751a:NEXT.md`, each piped to the same tool), and the merged file carries main's tail from
  its `## What is still owed` heading to the last line byte-identical -- what the prune section claims,
  and what a `diff` proved. Nothing in `make verify` runs that tool over `NEXT.md`, which is how the row
  rides trunk. It is a hazard and not a curiosity, because the hand-off is the text a unit pastes into a
  pull-request body, and there a negation buys nothing: #95 is the measurement where a sentence saying a
  ticket must stay open took the ticket down. Whoever edits this page next moves both rows off the
  keyword, and it is a two-word edit -- `Do not take #425 on this branch's measurement alone`.
## H-0253 · The `:NNN` continuation was aimed by its physical line, and a wrapped log entry is several sentences naming several files -- so the boundary moves to the sentence, and the wide candidates lose on their own rows

- Question: #365 measures the shape on `bc1c08c`: the scanner inherits the file of a bare `:NNN` from "the last file resolved on the same line", the logs are markdown wrapped at ~110 columns, so one physical line is often a whole paragraph naming several files, and the continuation lands on whichever file the paragraph happened to cite first. Re-measured on the sync-merge tree against the shipped scanner: four rows sit past EOF on the strength of a mis-aim -- f2ca7e1:factory/DECISIONS.md:3742 "at `:2766`" and "and `:3731`" resolve to scripts/check-decisions.py (1919 lines) because the same paragraph cites check-decisions.py:161, and f2ca7e1:factory/DECISIONS.md:3759 "`:2853`" and "`:3833`" resolve to factory/triage.sh for the same reason -- and 199 bare rows sit on lines carrying no citation at all, invisible: not debt, not checked, not refused. What is the boundary that is a sentence and not a line, and what does moving it cost on the live rows?
- Options: inherit across the whole entry (a log entry is one claim) | inherit within the paragraph, breaking on a blank line | inherit within the sentence: sentence-final `.` plus a line-initial markdown block marker | the same, plus `;` and ` -- ` as terminators | the same, plus a bare backticked path as an antecedent | refuse every bare `:NNN` the line rule aimed and move the nine mis-aimed rows by hand
- Why: each wider candidate was refused by the rows it breaks, not by taste. Whole-entry and paragraph inheritance keep every mis-aim this issue names -- all four sit inside one bullet or one paragraph, so no blank line saves them. Adding `;` un-aims 17 rows the dot set places, among one where "manifest.py:31 states and manifest.py:314 implements; record writes the field at :480" -- a semicolon joining one sentence -- and gains only 36 of its 52; adding ` -- ` un-aims 16 for 42, including "profiles.tmpl:101 and :204 as form-field labels", the ticket's own coordinate-list shape. Admitting a bare backticked path as the antecedent is worse than the bug: it hands the `:760` of `D-0038` to docs/screenshots/360/lock.png -- the bare path nearest the coordinate, not the manifest.py the sentence runs on about --. (`H-0111`'s `:336` was cited here as second evidence and the review of #444 caught the inversion: the quoted sentence reads "Main's 45 new `triage.sh` lines moved the `requested_reviewers` read" and names its file only as a bare `triage.sh`, so that coordinate's row was pointed AT the file the sentence means, and the narrow rule drops the correct aim instead of fixing it -- the cost is disclosed under Effect, not argued away from this row.) Hand-moving the nine buys the four this page's own audit named and re-aims nothing of the 199 invisible ones, which is the larger half of the issue's hidden title. The narrow rule is not free and the cost is named: 10 aimed rows (9 coordinates keyed) fall to the open shape (unplaced, counted, not refused), because their sentences name the intended file only as a backticked path with no coordinate or name no file at all -- every one of the four the audit named is among them, so the rule stops mis-aiming them by declining to aim rather than by guessing. Masking backtick contents before finding breaks changes zero rows on either terminator set: a `.` inside code never sits between a coordinate and its continuation. Tie-breaks 1-3 have nothing to bite on -- no dependency, no security semantics, no publish, nothing deleted; this is the gate's own grammar, and `AGENTS.md` files a decision per judgement call, so the constant's rise lives in this entry and nowhere else.
- Chose: inherit within the sentence: sentence-final `.` plus a line-initial markdown block marker
- Checkpoint: 3d8ff711ef2d405105eb572da9b468ceaa0fae3f
- Effect: SENTENCE_BREAK (`2adea1ba:scripts/check-decisions.py:1125` "Where a citation's sentence ends, for the continuation rule") is the whole rule: a sentence-final `.` before whitespace or end-of-text, plus a bullet, blockquote, enumeration or heading marker opening a line; `scan_citations` keeps a per-sentence store keyed by the break offset (`2adea1ba:scripts/check-decisions.py:1360` "sid = bisect.bisect_left(breaks, m.start())") instead of the per-line `last`, and the scan now runs over the whole text, skipping a span the code itself calls `2adea1ba:scripts/check-decisions.py:1352` "A range whose dash swallowed a line break is not one coordinate" -- a span the per-line scan could not see in either direction. Both halves of #365 re-measured by running the two shipped scanners over the same two logs -- old read out of `git show HEAD:scripts/check-decisions.py`, new from this tree -- on the sync-merge tree `adddacc`, counting OCCURRENCES: aimed 95 -> 137, unplaced 199 -> 157, of 294 bare rows; 52 wrapped continuations became aimed and counted, 10 aimed rows fell to the open shape, and 0 rows were re-aimed at a different file -- every aim the sentence rule keeps is the aim the line rule already gave it. `H-0111`'s "`:336`" is the row this claim was invented from and the review of #444 caught it: the coordinate sits twice on one line, the skill-file aim is identical under both rules, and what the move did was DROP the other row's aim at factory/triage.sh -- and that aim is what the sentence means, since its quote reads "Main's 45 new `triage.sh` lines moved the `requested_reviewers` read" with the file named only as a bare `triage.sh`. One sentence naming both frames: keyed by (file, line, low, high) the same census reads 94 -> 136 aimed and 9 fell, of 293 keys -- the frames differ exactly where that coordinate pair shares a number, and every headline here now says which frame it is in. The composition of the fall is in the `Why:` above. The past-EOF census swaps without changing size: 9 rows before, 9 after -- the 4 mis-aims above left, and 4 rows the line rule never aimed entered. They are not all honest rows, and the review of #444 would not let this entry keep saying so: the docs/factory.md:5985 history row in `H-0159` is aimed at the file its sentence names and reports itself as history, but the :5875, :6521 and :6638 trio in `H-0121` is MIS-aimed -- its enumeration sentence names `factory/selftest.sh` only as a bare path, so the store inherits the last coordinate-named file two clauses earlier, factory/install-timer.sh (617 lines, hence three past-EOF rows) -- and the coordinates are drifted even against the intended file: those three lines of selftest.sh at this head are a `return 1`, a proc-journal leg and an unrelated comment, while `H-0121`'s prose reads as current. The honest disclosure is that the boundary narrows the mis-aim and does not eliminate it -- three rows entered the census mis-aimed -- and `docs/factory.md` now says exactly that instead of certifying all four as reported-against-another-revision rows. Debt consequence, the shape the ratchet message itself prescribes: 52 newly-aimed rows are unanchored, so `POINTER_DEBT` moves 546 + 52 - 10 = 588 and stays there (`e66dc85d:scripts/check-decisions.py:596` "POINTER_DEBT = 588") -- every step measured, not inferred: the shipped classifier run over `adddacc`'s own logs answers 546 with the old scanner and 588 with the new one, the 52 new rows are unanchored debt and the 10 dropped rows were counted debt under the old aim -- and this entry is the measurement that pays for it; `python3 scripts/check-decisions.py` answers "1002 `path:line` citations read out of the two logs, 588 of them owing an anchor and 0 pointing somewhere a reader cannot open" at exit 0 at `e66dc85d`, the head this correction shipped into, measured on that tree per the `H-0229` precedent of labeling a headline to a tree -- the figure written here before the review ("995", with 294/137/157 called "at this head") was the pre-sync number while the shipped tree already answered 1000: the entry disagreed with a command it quoted, which is the failure mode this ticket exists to catch; and `--self-test` answers 65 must-fail / 35 must-pass -- the 4 added legs are continuation-wrapped-is-aimed, continuation-nearest-antecedent, continuation-period-cuts and continuation-bullet-cuts, each one the shape the line rule got wrong or this rule could get wrong, so a store that leaked across sentences or across a period fails at once. My own edits moved 29 pointers and every one is re-aimed or revision-qualified here, per `H-0180`: 19 by the code change (the `bisect` import slid everything below it by one and the scan region by more), one token ":708-708" to ":709-709", two that quoted the constant's own digits -- `H-0228`'s and `H-0249`'s `:596` "POINTER_DEBT = 546" now read `f2ca7e1:scripts/check-decisions.py:595` "POINTER_DEBT = 546", the precedent `f2ca7e1` set for exactly this pointer when it moved the value -- and 7 by the `docs/factory.md` rewrite's +10. `docs/factory.md` keeps its own record straight: the table row, the past-the-end paragraph (now naming the `H-0121` trio as the mis-aims they are), the open-shape limit (175 of 312 at `e66dc85d`, 157 of 294 at `adddacc`) and the third finding (the re-aim claim replaced by the measured 0-re-aims) all state the sentence rule and its measured cost. What lost. The 10 rows that used to ride a paragraph's earlier citation (9 coordinates keyed) are now unplaced -- honest, but they read as unchecked until someone anchors or rewrites them, and they are two shapes, not one, and they do not cluster on two entries: `H-0111` holds 3 (`:2853`, `:3833`, and the dropped `:336` row), `H-0110` and `H-0107` hold 2 each, `H-0142`, `H-0153` and `H-0169` one each. `H-0110`'s pair and `H-0111`'s `:336` sit in sentences naming the intended file as a bare backticked path; `H-0107`'s pair is explicitly base-relative ("resolve exactly against BASE `d34c85c`") and its checked spelling already exists in the corpus, `d34c85c:factory/selftest.sh:1675`; `H-0142`'s `:402`, `H-0153`'s `:725` and `H-0169`'s `:1304` sit in sentences naming no file at all -- three repair shapes, named in `docs/factory.md`. The two terminators that felt right (`;`, ` -- `) are refused with named rows but might bite a future prose style that leans on them inside sentences; the open shape absorbs that silently rather than red. `factory/selftest.sh` answers 827 passed / 2 failed on the committed tree exactly as it does on this one -- the legs are "control: one note can suppress the other" and "a bare run journals nothing", allocator legs untouched by anything here, a pre-existing red named so this entry does not read as shipping them.
  Id re-derived at `5224a68`'s child, per the `H-0231` precedent (allocator answered an id twice; re-read all refs, bump, say so in the entry): `H-0250` is taken twice across refs. `origin/fix/escalation-label-question` -- OPEN PR #441, head `431b24b`, last updated 2026-11-18T02:38Z, before this pull request was created -- carries its own `## H-0250` ("The escalation marker's name resolves to nothing"), and `H-0251`/`H-0252` sit on `issue-366` (PR #443), so the allocator over the union of `refs/heads` and `refs/remotes` after a fresh `git fetch --prune origin` answered `H-0253` with a clean `REFRESH` line. Whichever of #441 and #444 merges second would otherwise inherit a duplicate id in one log, and a re-derivation at merge is not a move this unit has -- merging belongs to the supervisor. What cannot be corrected: `f7afafd`'s commit trailer still reads `Decision: H-0250` -- history here is append-only and force-push is denied -- so that trailer names this entry under its first number.

## H-0254 · A review found five false sentences inside the entry that documents the last false sentences -- the corrections were re-measured from the two shipped scanners before being written, and the log now records its own second-order failure
- Question: the review of #444 (review `5950561270`, hermesvicowa) verifies #365's mechanism and asks for no code change, but five of H-0253's audit-trail sentences are false against the trees they cite: the `:336` re-aim runs backwards, the `H-0121` past-EOF trio is called honest while mis-aimed, the headline numbers measure a pre-sync tree, the id is taken twice across refs, and the keyed and occurrence counts are mixed unnamed. Does this unit rewrite prose it committed two hours ago, and how much does it re-measure first?
- Options: Refuse the review -- the mechanism shipped green and the numbers are near enough. | Re-derive every flagged number in-tree from both shipped scanners over both logs at both trees, rewrite the narrative and the two mirrors from those measurements, and record the review cycle in the log itself. | Apply the reviewer's corrections on their authority and move on.
- Chose: Re-derive every flagged number in-tree from both shipped scanners over both logs at both trees, rewrite the narrative and the two mirrors from those measurements, and record the review cycle in the log itself.
- Why: the reviewer's control paragraphs stated what they had measured, not what they inferred -- the drop set, the twice-on-one-line coordinate, the old scanner's direction -- and each reproduced here exactly from the two shipped scanners run over both trees (the corrected census is in H-0253's Effect), so applying them meant re-measuring, not copying. What the corrections exposed in this unit's own work is the finding worth logging: the "995 at this head" pair was written before the sync-merge and never re-run -- `H-0229` was recorded for exactly this and did not bind a sentence two commits later -- and the re-aim sentence asserts a direction no census was ever asked: the story was pattern-completed from the drop set instead of diffing the two stores' aims. A narrative about measurements is itself a claim, and this gate exists because coordinates that are not re-run rot; prose is the same disease with a longer fuse. It also says something about the review loop that a cold reader caught in one pass what two green selftest legs missed: legs verify the rule, prose is where a rule is *claimed*, and nothing fenced the claims.
- Checkpoint: 2e4fc78
- Effect: C3 checkpoint `2e4fc78`; shipped at this commit: H-0253's Why and Effect corrected (census both-frames: occurrences 95->137 aimed, 199->157 unplaced, of 294, keyed 94->136 of 293, 0 re-aims, the 10 drops named by entry and coordinate with their two shapes, the "`:336`" sentence rewritten as the drop it is, the `H-0121` trio re-disclosed as mis-aimed -- bare-path antecedent, store inheriting the last coordinate-named file, coordinates drifted even against the intended file); the SENTENCE_BREAK comment, the `scan_citations` limits paragraph and the three docs/factory.md passages re-mirrored to the same frame discipline; "995" replaced by the gate line measured on this tree. Debt: the corrections add 12 citations and move no debt -- measured at `e66dc85d` against `2e4fc78` with the same classifier, row by row: 2 self-anchor (H-0253's revision-qualified selftest pointer, and this entry's own quotation of the debt constant, whose anchor sits on the line it quotes -- the re-review counted the multiset between `2e4fc78` and `e66dc85d` and found the audit entry had missed its own row, named in H-0255) and the other 10 are bare `:NNN` rows landing in the open shape the classifier does not count (the named coordinates of the corrected drop list and the two entries' `:336` mentions) -- so `POINTER_DEBT` stays 588 (`e66dc85d:scripts/check-decisions.py:596` "POINTER_DEBT = 588") and this entry says so rather than letting the flat number read as an oversight. The gate at `e66dc85d` answers "1002 `path:line` citations read out of the two logs, 588 of them owing an anchor and 0 pointing somewhere a reader cannot open" at exit 0, and `--self-test` holds 65 must-fail / 35 must-pass -- this commit changes no rule's behavior, only what the logs and comments claim about it. The id re-derivation (H-0250 taken twice across refs) is recorded in the entry above at C2; the review thread on #444 carries the correction reply, read back after posting. What lost: the correction doubles H-0253's audit trail and this entry doubles it again -- a log that documents its own corrections is longer and slower to read than a log that quietly rewrites them, and the quiet version was option (1)'s temptation. The reviewer's non-blocking notes are folded in (the `H-0107` sha-anchored form named as the repair shape for base-relative pairs); one known-stale number stays in `docs/factory.md` -- the H-0240-era "re-measured at this head: 535" -- because that claim is H-0240's, and this unit certifies only its own numbers.

## H-0255 · The correction that documented the unlabeled-head failure reintroduced it in four sentences, and its own audit missed a row -- every census figure now names the sha it was measured at

- Question: the re-review at `e66dc85d` confirms all five prior items fixed but blocks on the correction's own regressions: four sentences labeled "at this head" or "the head that ships" carry the mid-push `7fbb7ee4`'s numbers, because H-0254's prose moved the very log it measured -- the shipped scanner over the head's own logs answers 312 bare rows, 137 aimed, 175 open, and the gate answers 1002 owing 588, while the sentences say 302/165 and "8 added rows", true only through `7fbb7ee4` -- and H-0254's row-by-row says the corrections added 11 citations where the multiset diff over the same two trees says 12, the missed row being H-0254's own quotation of the debt constant. Pin the old numbers to `7fbb7ee4`, or re-measure and pin the head's numbers at `e66dc85d`?
- Options: Keep 302/165/8 and label them as measuring `7fbb7ee4`. | Re-measure with the shipped scanner over the head's own logs and ship 312/175/18 pinned to the sha `e66dc85d`, the way the body already labels its own head as its tree. | Re-run the census after this correction and write "at this head" again with fresh numbers.
- Chose: Re-measure with the shipped scanner over the head's own logs and ship 312/175/18 pinned to the sha `e66dc85d`, the way the body already labels its own head as its tree.
- Why: the third option is the defect itself -- correction prose has now moved its own headline census three times on one branch (995 on the new scanner at `adddacc`, 1000 through `7fbb7ee4`, 1002 at `e66dc85d`), so a relative label is spent by the very commit that honors it; between the two pinned options the tie-break is what a reader can re-run -- the re-review measured the head's numbers and certified the method on them, `e66dc85d` is a head a reviewer stands on, while `7fbb7ee4` is a mid-push tree no reader arrives at by following the page. The entry holds its own prose to the standard it fixes: H-0255 adds zero counted citations and zero bare continuation rows -- no path-and-line coordinates, no bare colon-digit tokens -- measured before the commit rather than hoped: the census on the tree that ships this entry answers 312/137/175 and the gate answers 1002 owing 588, unchanged, because a correction that moves the census re-indicts itself, the second-order trap H-0254 named and then walked into by exactly one row. The re-review's figures reproduced here before any edit ran: 312/137/175 at the head; 302/137/165 at both `2e4fc78` and `7fbb7ee4`, whose trees diff empty; 294/137/157 on the new scanner at `adddacc`; gate 1000 at the two pre-correction heads and 1002 at the head; and the counted-multiset diff `2e4fc78` to `e66dc85d` adding exactly two rows, one revision-qualifying selftest pointer and one constant quotation in the audit entry itself.
- Checkpoint: f037d09
- Effect: four sentences pinned to `e66dc85d` -- the scan_citations docstring's open-shape counts (175 of 312) and its added-rows count (18, not the 8 that held through `7fbb7ee4`), the docs/factory.md open-shape-limit passage (175 rows, 312 bare, 137 inheriting), H-0253's Effect open-shape-limit line (175 of 312), and H-0253's gate quote, now labeled `e66dc85d` instead of "the commit that ships this correction" -- plus H-0254's row-by-row closed to 12 = 2 self-qualifying rows (one revision-qualified, one anchored on the line it quotes) + 10 bare rows in the open shape, and the debt constant's comment re-counted to match, because the comment is code that outlives the entry it summarizes. What lost: a pinned number buys no claim about the merge tree, and the merge tree will read larger -- main has moved past this branch's base and its own entries add counted rows, so a reader who wants the number for the tree under their feet runs the gate instead of trusting a sentence, which is exactly the trade a sha pin makes: true at the tree it names, silent about every tree after. The re-count of H-0254's miss is recorded inside H-0254's Effect, not only here, because the false sentence lives there and a reader meets it first.

## H-0256 · a quotation the newline cut from its coordinate was counted as POINTER_DEBT with no word about the newline -- the classifier now refuses both cut shapes by name, holds the ratchet while one exists, and the two live rows it caught had BOTH defects the silence was accused of: a number that moved, and a pointer that drifted

- Id: `bash factory/next-decision-id.sh factory/DECISIONS.md` answered `H-0256` twice, journalled
  both times -- once at the checkpoint, once at
  `REFRESH 0s union` after the `git fetch --prune origin` the allocator's own staleness warning
  names; no `PENDING` note on either read. `git log --all -S'## H-0256' -- factory/DECISIONS.md`
  answers empty; a census of every live head after one batched fetch puts the highest id anywhere
  at `H-0255` on `origin/issue-365`, and the file's own max at `H-0252`.
- Question: when a `path:line` citation's quoted anchor is cut from its coordinate by a newline --
  the fragment opening on the NEXT physical line, or opening right after the closing backtick and
  left unclosed at end of line -- is that row a stated refusal, or unanchored debt?
- Options: leave it as silent debt, which is the documented state since #367 and the state the
  ticket refutes -- the row moves the number and the message says only that there was no anchor |
  refuse both cut shapes as citations a reader cannot open, each refusal naming the newline, a
  quotation two or more lines below staying in the debt, a wrapped tail inside an open code span
  staying debt, and the ratchet held shut while any cut row exists | widen the anchor window to
  read the following line and honour the fragment there | escalate: four classes are not a unit's
  to decide
- Chose: refuse both cut shapes as citations a reader cannot open, each refusal naming the newline,
  a quotation two or more lines below staying in the debt, a wrapped tail inside an open code span
  staying debt, and the ratchet held shut while any cut row exists
- Why: the first live run of the refusal caught two rows, and they carried the ticket's whole
  indictment between them: `dcd5d28a:factory/DECISIONS.md:5309` "A queue that reports a thing once and" had
  been counted as unanchored debt while the comment it names moved from 1143 to its current row,
  and `399b7160:factory/DECISIONS.md:10646` "The census of every tree" had drifted the same way from 1411
  -- a checked pointer would have refused both moves when they happened, which is the exact class
  of failure #318 was filed about, purchased here for the price of two refusals. Widening was
  refused on #367's measurement, not caution: it reclassifies 3 pointers in other units' entries
  for a 0.6% dent and buys a rule that accepts the neighbouring sentence's quotation; this entry
  changes what the classifier SAYS about those rows, not which rows are debt. The code-span arm is
  measured the same way: the `H-0142` shape -- a coordinate followed by wrapped shell inside an
  open code span -- flipped from debt to cut-refusal before the arm was added, which would have
  turned another unit's true pointer into a false refusal; it stays debt now, asserted by a leg.
  Holding the ratchet is inherited policy, not new policy: a number measured against a tree that
  holds a pointer nobody can open says nothing about the logs, and #367 shipped that hold for the
  three unopenable classes -- a cut row is a fourth one. Escalation was refused because none of the
  four classes is present: nothing is added, deleted, published, or loosened -- the gate refuses
  strictly more than before and the debt number only fell.
- Checkpoint: dc5968c56dadd07d1977ad88cfddf705c3c471f4
- Effect: `2adea1ba:scripts/check-decisions.py:1162` "ANCHOR_DANGLING = re.compile" names the classifier's
  new arm; the refusal text is the string at
  `2adea1ba:scripts/check-decisions.py:1804` "which #369 refuses instead of counting as debt"; the guide
  paragraph is `docs/factory.md:2597` "since #369 both newline-cut shapes" and the teaching bullet
  is `.opencode/skills/factory/SKILL.md:643` "is not an anchor, and since #369 it is REFUSED" --
  and since the guides are themselves taught-at, a guide that DEMONSTRATED the cut shape is now
  refused too, asserted by a leg rather than by eye. The constant fell 546 to 544 because the two
  cut rows left the debt and became checked anchors: `d4559fd:scripts/check-decisions.py:595`
  "POINTER_DEBT = 546" is where the old number stays openable, and the two earlier entries that
  quoted it (`H-0228` and `H-0249`) are re-qualified to that revision in this same commit rather
  than rewritten. Nine log rows were edited to ship this: the two cut rows re-wrapped, and seven
  digit-only re-aims that this branch's own edits to the classifier moved -- the drift the rule
  exists to price, incurred by its own repair and paid in the same commit (775 to 798, 1058 to
  1117, 1000 and 1001 to 1059 and 1060, 646 to 656, and 688-691 to 699-702 on two rows).
- Check: `python3 scripts/check-decisions.py --self-test` answers rc 0 and its legs now include
  `anchor-next-line-refused`, `anchor-cut-midquote-refused`, `quote-below-not-cut-anchor`,
  `code-span-wrap-stays-debt`, `guide-wrapped-anchor` and the inverted `wrapped-anchor-refused` --
  each of the last four is a MUST-NOT-be-refused leg, so the class is pinned from both sides.
  To re-run the ticket's premise directly: import this file with importlib, build a fixture whose
  line 3 holds `the escalation label is printed by exactly one script`, and feed
  `citation_problems` the body whose coordinate sits on line 1 and whose quotation opens on line 2
  -- before this commit that returned `measured=1` with an empty `problems`; it now returns
  `measured=0` with a refusal containing `NEWLINE` and `NEXT physical line`, and `judged=False`
  because a row the number cannot see holds the ratchet shut. `python3 scripts/check-decisions.py`
  over the pair answers rc 0 with `POINTER_DEBT` at 544 and no row a reader cannot open.
- Refs: #369 (the ticket); #318 (the drift class both live rows had silently accumulated); #367
  and `H-0171` (the measurement this entry inherits and the entry whose authors hit the silence
  twice and read it as the ratchet rising -- the pull request #367 that carries that measurement
  is MERGED on branch `issue-318` at `2026-11-14T10:37:21Z` and names this issue in its title,
  which the classifier here declined to read as this issue's delivery, so this branch is
  independent work and says so); `H-0131` and `H-0200` (the two repaired rows); `H-0228` and
  `H-0249` (the two rows re-qualified to `d4559fd` above).
- Follow-up: one, measured here and left unmade. The ticket's literal example -- `:12339` as a bare
  coordinate continuation whose line names no file -- is a SILENTER hole than the one this entry
  refused: measured on a fixture, such a span resolves to `not-a-path`, is counted nowhere, and
  refuses nothing, so the coordinate itself vanishes rather than joining the debt. It is a
  different defect class (the #367 docstring assigns its repair to a sentence-rule, not a
  line-rule), and this entry names the measurement instead of widening scope mid-delivery.

## H-0257 · Nothing read the trunk's own CI verdict, so `main` carried a FAILURE for 1h49m04s under 36 `DELIVERED` rows and one `MERGED` -- the repair reads it once per activation and says it, and the gate question stays open because a red trunk refusing a merge is not this harness's call

- Question: #370 measured 16 Nov: `main`'s push workflow run `44110925937` queued 17:06:06Z and completed 18:55:10Z with `failure` -- 1h49m04s -- while the supervisor journalled 36 `DELIVERED` rows and one `MERGED` over the top of it, and the merge-gap exposure the ticket measures is 16.47h. Nothing in the harness reads the trunk's own CI, and no existing read could have: every check read is aimed at a pull request (`factory_checks` asks `gh pr view --json statusCheckRollup`, and #274's re-check reads a rollup again), and a `pull_request` check run executes on a MERGE of the head with the base tip -- so a green rollup is no evidence about the trunk at its own head. The ticket names two possible reaches: report-only, or let a red trunk refuse a `MERGE`. It also carries a proposed field set that did not survive contact with this box: the prose names `workflowName,name,displayTitle,event,url`, measured 18 Nov at `/usr/bin/gh` (2.46.0) `name` and `displayTitle` are not valid `run list --json` fields and the call dies; the working five are `databaseId,headSha,conclusion,status,createdAt`, and the same read split a harness precedent: `gh api` answers `status`/`conclusion` uppercase where `run list --json` answers lowercase, measured side by side. Where does the read live, how often does it run, what must each arm print, and what may a red trunk DO?
- Options: read once per activation in `factory_body`, report-only | gate `MERGE` on a green trunk | halt the loop while the trunk reads red | read once per unit beside the per-PR `CHECKS` line | widen #274's re-check to also read the trunk's rollup
- Chose: read once per activation in `factory_body`, report-only
- Why: the wiring site is behind the last fetch, before triage, inside the lock and the budget, and every arm prints exactly one line. The gate arms are #370 item 3, and the ticket files it as a question, not a spec: a halt is the posture `H-0056` refused for unhealthy-elsewhere conditions and #341 measured what a standing halt costs a queue, while a merge-gate change moves the one boundary the whole permissions story is built around (`.opencode/opencode.jsonc`, "What it is not allowed to do") -- that is a human's `DECISIONS.md` entry, so the shipped line says `report-only` and names the open item in its own text, and the docs boundary gained a sentence that a `TRUNK-RED` line grants no unit new authority. Once per activation, not per unit: the question "is the trunk red" cannot change inside one pass, and per-unit would pay one bound API call per unit for a repeat answer; per-activation is what the legs count. Per-PR widening is refused on the measurement above -- the pull-request rollup is structurally blind to a trunk red at its own head, which is the whole class. Every arm printing is `H-0045`'s rule ported with #228's polarity: before this read, an activation could not distinguish "the trunk is green" from "nobody asked", and an empty array -- a branch with no push runs -- is said as `TRUNK-CI-UNKNOWN rc=3`, a numbered sentence, never an absence. The bounded call is `REFRESH-TIMEOUT`'s convention copied exactly (`timeout --signal=TERM --kill-after=5 "$FACTORY_FETCH_TIMEOUT"`, `TERM` lands inside the call and never reaches the `EXIT` trap), and the rc vocabulary is `LOG-AT`'s (#359): rc=1 timeout, rc=2 gh's own exit quoted with gh's first error line, rc=3 empty, rc=4 body off contract (jq refuses, verdict class off enum, missing field, unreadable date), rc=5 no gh. The bad-conclusion vocabulary is the shared `JQ_BAD_CONCLUSIONS` list built from `factory_rollup_rules`' bad list plus `cancelled` and `error`, so the trunk verdict and the PR verdict cannot drift apart by vocabulary while still being able to DISAGREE about a branch; `cancelled` is red because the rollup calls `CANCELLED` a fail, `skipped` and `neutral` are not because the rollup does not say they are. The wiring could not extend `factory_body`'s `local` line, and the reason is this log's own: `H-0225` publishes the anchor `factory/factory.sh:2311` "local rows rc=0 started=0 census_line", and a published coordinate may be re-pointed, never rewritten (`H-0143`/`H-0144`) -- so `trunk_line` is declared inside its own block, and the merge that grafts this in keeps line 1607 byte-stable. The pointer ground this branch's own insertions moved was re-aimed before any new prose was written: 240 digits over the two logs, every one by line identity with three context lines either side and a unique-match rule (ambiguous or missing targets were a hard stop, and exactly one was ambiguous until the `local`-line restore above made it vanish); four of them are ranges the single-line pass deliberately refused and were repaired separately after their ranges were proven byte-identical at the new rows (`git diff` of HEAD's rows 18320-18327 against the shipped `factory/selftest.sh:22057` "the names git does not hold at 100755": identical), and one -- `H-0235`'s operand pointer, stamped two lines below the sentence it quotes -- was found pointing at a line it never named on the tree it landed on (the quoted text sits on the tree at the line this branch ships it at, and the sibling guard was cited one line below), a pre-existing mis-stamp repaired there;
- Checkpoint: eac1d20
- Effect: six files -- `factory/common.sh`, `factory/factory.sh`, `factory/selftest.sh`, `docs/factory.md`, `NEXT.md` and this log -- no production Go and no governing file. `factory/common.sh` gains `JQ_TRUNK_CI` and `factory_trunk_ci_lines` beside `factory_checks` (the placement #370 named) and the `JQ_BAD_CONCLUSIONS` extraction both reads now share; `factory/factory.sh` gains the once-per-activation wiring between the worktree census and triage; `factory/selftest.sh` gains 21 legs -- 16 function legs over a seeded payload family (green, red, all six bad conclusions drawn from the SHARED list rather than restated, `cancelled` red because the rollup says so, `skipped`/`neutral` not, the uppercase/`gh api` shape reading identical, `queued` and completed-with-unwritten-conclusion pending, gh refusal rc=2, `FACTORY_FETCH_TIMEOUT` kill rc=1 with the pass not held, empty array rc=3, three off-contract bodies rc=4, the #228 polarity sweep over every arm, dry-run printing the bounded ask and calling gh nothing, branch argument and `FACTORY_BASE` default, plus the `tci_asked` control leg that makes every answer leg mean the stub was really asked) and 5 real-activation legs over the proc driver (exactly one verdict line per activation and journalled before unit work, all four fields surviving into `supervisor.log`, three activations making three `run list` calls and not one per unit, the red activation ticking its units and ending 0 -- the report-only contract as a RUN verdict, not prose -- and a refused read journalling `TRUNK-CI-UNKNOWN rc=2` with no verdict line, that last leg anchored to `^[^ ]+Z TRUNK-CI ` because the UNKNOWN sentence's own prose contains the phrase "TRUNK-CI line" and a bare substring grep matches the disclaimer -- measured 18 Nov, the rc=2 leg went red on the very journalled line that refuted it, and the three verdict-counting legs are anchored for the same reason so a lone UNKNOWN cannot false-pass them); `docs/factory.md` gains the section "The trunk's own verdict is read once per activation (#370)" with the journal-line shape, the measured field set, the arm table and the report-only boundary, plus a sentence in "What it is not allowed to do" that a `TRUNK-RED` line grants no unit new authority; `NEXT.md` gains rows 57 (item 3 stays open) and 58 (the two allocator legs' leak adjudication). The pointer repair above lands in this same commit: `python3 scripts/check-decisions.py` on these bytes answers "318 entries across 2 log(s)" and "972 `path:line` citations read ... 546 of them owing an anchor and 0 pointing somewhere a reader cannot open" with rc 0, `POINTER_DEBT` untouched at its recorded 546 (the ratchet may only fall, and this entry moves no digit of it). Suite tally and `make verify`'s exit are quoted in the pull-request body from the run that ships these exact bytes (#1180: an `Effect:` written before the gate runs is a prophecy), and that body names which red is whose: `control: one note can suppress the other` and `a bare run journals nothing` are NEXT row 56's leak, measured in this unit's session env (`FACTORY_LOG`, `FACTORY_TICK_UNIT`, `FACTORY_TICK_BRANCH` set, the journalled line carrying `unit=unclaimed:370 branch=issue-370`, which the fixture never plants) and re-measured failing on HEAD in a clean worktree under the same env -- not caused by this diff, and not fixed here. What lost: the ticket's proposed `--json` field set (dead on this gh), a per-unit read (paid for nothing), gating or halting on red (kept as the open question the ticket itself files -- and with it any use of this line as merge evidence until a human entry says otherwise), and `factory_body`'s one-line `local` (the declaration moved into the block, because the published anchor outranks the tidier spelling). Rollback: `git revert` of the commit this row rides; `eac1d20` is the checkpoint beneath it. No GitHub write beyond the pull request this branch carries; no merge, no label, no issue write, no governing file edited by this decision.

## H-0258 · A fifth "at this head" census sentence sat in the gate's own self-test comment, and the review's fallback label measures false too -- the numbers it carried had never reproduced on any tree's own scanner

- Question: the re-review at `2968c29` closes both blockers of the `e66dc85d` round and keeps approval behind one sentence: the self-test comment above the open-shape must-pass leg still reads "Measured at this head on the two logs: 294 rows carry a bare `:NNN` … and 157 name no antecedent … Refusing the 157 refuses 157", while the head's shipped scanner over the head's own logs answers 312 bare / 137 inherit / 175 open -- and the sentence was false at the head that wrote it, because the `f7afafd` tree answers 302/137/165, eight rows above the census the comment states. The review offered two fixes: re-measure and ship 312/175 labeled `e66dc85d`, or keep 294/157 and name `adddacc`, "where they are exactly right". Which tree may the sentence name?
- Options: Keep 294/137/157 and name `adddacc`, where the review vouched they are exactly right. | Re-measure with each tree's own shipped scanner over that tree's own logs and ship 312/137/175 labeled `e66dc85d`, matching the same census already labeled in the docstring above. | Re-run the census after this correction and write "at this head" again with fresh numbers.
- Chose: Re-measure with each tree's own shipped scanner over that tree's own logs and ship 312/137/175 labeled `e66dc85d`, matching the same census already labeled in the docstring above.
- Why: option one was measured first and it is false: `adddacc`'s own scanner over `adddacc`'s own logs answers 294/95/199, and 294/137/157 reproduces only when a post-boundary scanner reads `adddacc`'s logs -- the after column of this pull request's own before-and-after table, "aimed 95 → 137, unplaced 199 → 157, of 294" is what the body names it -- and the comment had shipped that after column as the census of whatever tree was shipping the comment. Every other tree the review certified was read by the tree's own shipped scanner over its own logs; under that method a reader standing on `adddacc` reads 95 inherited and 199 open and the sentence fails, so pinning 294/157 to `adddacc` would have shipped a sixth sentence no tree reproduces, inside the sentence class this ticket exists to end. Option three is the spent-label H-0255 rejected, and this comment is the exhibit: a relative label is spent by every commit that edits either log, and "this head" here was true at zero heads -- false at `f7afafd` the day it was committed, false at every head since -- so the next merge would have falsified fresh numbers too. Option two is the only option whose figures reproduce under the certification method: measured in clean `git archive` copies, `e66dc85d`'s own scanner over its own logs answers exactly 312/137/175 -- the same census the docstring at `2adea1ba:scripts/check-decisions.py:1329` "names no file inherits nothing" carries -- and those numbers hold unchanged at `4da2acd` and at `2968c29`, while `f7afafd`, `2e4fc78` and `7fbb7ee4` answer 302/137/165 and `adddacc` answers 294/95/199. The corrected comment at `2adea1ba:scripts/check-decisions.py:3010` "never a paragraph that wrapped" now names its tree and its method in the same breath, so the pair and the proof site travel together. The second-order discipline H-0255 stated is held: this entry adds two anchored citations and zero debt, no bare continuation rows and no unanchored coordinate, so the census moves in neither direction because of the correcting entry -- measured before the commit rather than hoped, because H-0254 was indicted for exactly one hopeful row. The re-run recipe is recorded because the first probe here fell into the trap and a reader deserves the map: the shipped `scan_citations` output is the classifier -- inherit = rows with `continued` set (a store hit inside the row's own sentence), open = rows still spelling no file, bare = the sum -- and a probe that counts only rows spelling no file sees the open half alone, because an inherited row has its `written` replaced by the inherited path before the row is appended (such a probe answers 175, not 312, at `2968c29`).
- Checkpoint: c762dd1
- Effect: the self-test comment above the open-shape must-pass leg names its tree -- "Measured at `e66dc85d` by that tree's own scanner over its own two logs" -- ships 312/137/175 with both 175s in the refusal clause, keeps the `H-0153` "158 rows" note and the must-pass pin note verbatim, and records where the old numbers came from inside the same parenthetical ("that rule over `adddacc`'s logs, whose own scanner answers 294/95/199"). The block grew two lines and moves no pointer: the highest resolvable line either log aims at this file is 1098, counted with `--citations` before the edit. The gate on the tree shipping this entry answers 321 entries, 1021 citations, 588 owing, 0 unopenable, exit 0, and the census on the same tree still answers 312/137/175, because the entry adds zero rows to it; `--self-test` answers 65 must-fail / 35 must-pass, legs unchanged. What lost: the review's offered fallback was measured false and refused, which owes a one-line correction on the pull request -- "where they are exactly right" holds only for a later scanner reading `adddacc`'s logs, and saying so there is this entry's disclosure, because a vouched label that fails re-measurement is the same defect one level up; a number pinned to `e66dc85d` claims nothing about the tree under a reader's feet, which is the trade H-0255 named and this entry pays again; and the comment now carries its provenance inline, longer than the review asked, because the comment is what a reader meets while editing the leg and H-0255 set that precedent on the debt constant.
## H-0259 · A review finding says the exit code a negated test stores is the command's; four probes from a file say `$?` reports the negation and nothing else, so the shipped `|| rc=$?` was right, the claim this branch made about the block form was wrong, and the suite now refuses the idiom in any shipped script and proves the fail path with a plant the two green legs could not have seen

- Id: two reads, and the first is the one worth recording. The bare call
  `bash factory/next-decision-id.sh`, with no `--prefix` and no path, answered `D-0086` under
  `REFRESH-BLIND 1319s union` and journalled it. That id is #442's worst-measured collision — 15
  allocation lines across 6 branches — and the prefix is the half of the answer a caller must name:
  `D` ids live in the root log, `H` ids in this one, and a bare call reads the wrong half. So the refs
  were refreshed (`timeout 240 git fetch -q --prune origin '+refs/heads/*:refs/remotes/origin/*'`,
  rc 0) and the call re-run as `--prefix H factory/DECISIONS.md`, which answered `H-0258` at
  `REFRESH 0s union`, journalled `unit=session:rc-legs branch=fix/escalation-label-question`. No
  `PENDING` note, so nothing of mine raised that ceiling. The stray `D-0086` allocation line stays in
  the journal: an id read for a log this entry is not in, which is exactly the noise #427's earned-set
  will one day have to explain.
- Question: #441's review came back `CHANGES_REQUESTED` naming `factory/factory.sh:2396` "$FACTORY_DIR/triage.sh" —
  `if ! rows=$("$FACTORY_DIR/triage.sh" 2>"$triage_err"); then triage_rc=$?; fi` — and asserting that
  inside the `then` arm of a `!`-negated condition `$?` is the *negated* status, always `0`, so
  `triage_rc` never turns non-zero, `TRIAGE-FAILED … nothing was attempted` and `return 3` can never
  fire, and a truncated queue falls through to `tail -n +2` and is journalled as a `PASS`. Its own
  measurement of this branch's exact shape, a command substitution with a stderr redirect exiting 3,
  printed `captured rc=0`. It also named why the suite missed it: both new activation legs run a
  `triage.sh` that exits 0, so nothing in the file plants a failing read. Two of the four spellings
  had been described in a comment this unit posted on that pull request, one of them wrongly. What is
  owed here: which spellings are live on this box, whether the shipped line was ever the reviewed
  shape, and what the suite must refuse so a green run cannot sit over a dead guard a third time.
- Options: take the reviewer's one-line change and stop | take it and add the failing-read leg the
  review asked for, with a control that re-plants the reviewed line and must go red | the same plus a
  tree-wide shape scan that refuses the negated idiom wherever a shipped script writes it | correct
  the prose on the pull request and change no code.
- Chose: the same plus a tree-wide shape scan that refuses the negated idiom wherever a shipped script
  writes it
- Why: the shipped line is now `factory/factory.sh:2396` "$FACTORY_DIR/triage.sh", spelled
  `rows=$(...) || triage_rc=$?`, which is the reviewer's wording and the one the probes say is live; the
  suite gained the failing-read leg, its control, and a shape scan over every shipped script. The four
  probes were run twice, from a file, each inside a subshell so the planted command's
  `exit` could not end the harness — `/tmp/opencode/rc-forms.sh`, bash 5.3.9, output re-read before
  any of this was written:
  `if ! cmd; then rc=$?; fi` → `rc=0` GUARD DEAD; the same block written across three rows → `rc=0`
  GUARD DEAD; `cmd || rc=$?` → `rc=8` fires; `cmd; rc=$?` → `rc=8` fires. And what the negation leaves
  behind: after `! cmd` where `cmd` exited 0, `$?` is `1`; where `cmd` exited 8, `$?` is `0`. The
  negation reports itself, never the command, so a `then` arm that stores `$?` stores the success of
  having failed. That refutes a claim this branch made: the PR comment said the block form "captures
  the real code". It does not, the review's finding is what measured it, and the correction is posted
  on #441 rather than left standing. Nor is the line's own history clean: `origin/main` reads the
  queue as `if ! rows=$(...)` with no `$?` anywhere, so nothing was broken there, only the shape that
  makes `rc=$?` look natural -- and it is this branch that fell into it, which is why the shape is
  refused in shipped scripts now, trunk's instance and all. It is not the first time on this harness
  that a reviewer's *mechanism* measured right about a line while the *remedy* an earlier comment of
  mine proposed for it was the bug.
  `Checkpoint` field below carries a sha and nothing else because that is all it accepts, so the
  disclosure lives here: it was taken *after* the edits this entry decides, because the idiom was
  chosen by the review finding and the allocator could only run once the corrected line existed.
- Why, the second half: a leg that only ever runs a succeeding fixture cannot tell a live guard from a
  dead one, and the file's two stderr legs are exactly that — they assert the loud pass journals and
  the quiet pass does not, with `triage.sh` exiting 0 both times. So the plant is the one state no leg
  in the file had: `printf 'triage: the queue could not be read\n' >&2; exit 1`, then four assertions
  over what the pass did — the journal holds a `TRIAGE-FAILED ` line, the pass exits `3` (the code
  `docs/factory.md:1067` "unreachable is a visible" promises), no `PASS` row was journalled, and the plant is present in the
  fixture copy before any of that is trusted, because a plant that failed to install makes a dead arm
  and a live one report the same green.
- Checkpoint: ea7eb90a3c5f7fc5bfde1b8f16544de001a9657c
- Effect: `factory/factory.sh` keeps the `|| triage_rc=$?` capture and its comment now cites the
  measured reason. `factory/common.sh` carries the corrected counts in the three comment claims this
  branch had already been asked about. `factory/selftest.sh` gains 198 rows and three legs:
  `proc_triage_read_fails`, registered at `factory/selftest.sh:8032` "the queue read failing"
  stops the pass, and its control `proc_triage_read_fails_control` at `factory/selftest.sh:8072` "and the leg is aimed at the guard",
  not the fixture — it puts the reviewed line back in the fixture's own copy of the pass and
  requires the leg to FAIL, because a control that also stopped at 3 would mean the leg reads something
  other than the guard — and
  `negated_status_refused`, called at `89e94126:factory/selftest.sh:8101` "negated_status_refused" and
  labelled "no status read through a negation", which scans every shipped script and carries three
  plants: `negated-rc` (the one-line
  mutant), `negated-rc-block` (the block mutant, which the probes prove is dead too and the scan must
  therefore also catch), and `negated-rc-prose` (the same sentence quoted in a comment, which the scan
  must NOT flag — the precision half, without which the leg is a grep with a pass attached). Suite
  `833 passed, 0 failed`, rc 0, 21 stderr lines all of them deliberate control output.
 - Effect, the citation bill: this branch inserts rows at several heights, so there is no one number to
   add. Measured against `origin/main`, 709 of this log's pointers are shared with trunk, 423 did not
   move and **286 did -- `factory/selftest.sh` alone taking six different shifts (+71, +269, +272, +291,
   +336, +365)**, because a pointer moves by the rows inserted above the row it names, not by the rows
   this branch wrote. The uniform pass this entry first described (198 rows above every pointer, so
   +198 everywhere: 102 anchored ones the gate named, plus **8 the gate cannot see at all**, because
   `POINTER_DEBT` rows owe no anchor and the pass that reports "0 pointing somewhere a reader cannot
   open" only opens the anchored ones -- row `5986` is that proof, its pointer sitting in no hunk this
   branch edited while the row it names now reads `return 1`) was itself wrong, and wrong in the
   direction only the gate catches: the next gate run named **45 pointers over-aimed by the amount that
   pass had just added**, because adding a delta is not idempotent and those rows had been counted
   once already. Every coordinate now comes from `origin/main` by CONTENT IDENTITY -- trunk is the last
   tree the whole log read green against, so the row an entry names there is the row its sentence was
   written about -- with the gate's anchor test as a second check and a window score separating rows
   whose content repeats; a tie is refused, never guessed. After that: gate rc 0, 979 citations, 546
   owing an anchor, 0 pointing somewhere a reader cannot open, the ratchet judged again, and of the 59
   pointers that pass moved, **52 name an anchor occurring at exactly one row of the target and land on
   it**, while the 7 ambiguous ones -- the class #440 measures at 70 of 343 -- were each settled by
    trunk's row content, `factory/selftest.sh:27397` "printf '%s\n' '[]' >" chosen over the
    look-alikes at 3400 and 23400 because trunk's copy of that pointer names the empty delivery
    read, and only one of the three rows carries it. Content identity against the base
   revision also beat the gate's own suggested row in 7 of 102 in the earlier pass: one candidate
   19,719 rows away (`factory/selftest.sh:27199` "re-writing the TICK-START into the" -- the gate
   offered row 3400, the content is where the citation points), four truncated a range's end, two
   landed on a different row -- #440's membership-not-identity test doing what it was measured to do, at
   a cost this branch has now paid twice.
- Effect, filed: the shape guard refused a row of this branch's own with the sentence "`$proc_rc` runs
  as a program, and `$proc_rc` only ever holds 0 or 1 here", pointing its reader at the pass fixture's
  `proc_rc=0` initialiser, over a `printf` continued onto a tab plus the variable. Both halves of that
  sentence are unverifiable by the tool that printed it: `ASSIGN` anchors at column 0, so
  `factory/selftest.sh:4045` "2>&1 || proc_rc=$?" is invisible to the census, and `""` in
  `COMMAND_WORD_BEFORE` is the token a continuation row produces. 17 of the 41 names the census calls a
  flag across this tree hold a real exit code, and this very entry's leg asserts `[ "$proc_rc" = 3 ]`,
  so the guard's appended advice would have traded a correct contract for a silently false one. Filed
  as #447 with both controls; the branch repaired its own row to the accepted test shape and kept the 3.
- What lost, and what is not established. The one-line change alone lost: it makes the arm live and
  leaves the file with no plant that can tell, which is the precise condition the review was written
  about. Prose-only correction lost worse — the idiom stays free to be re-introduced by the next unit
  that reads `if ! cmd; then rc=$?` as the readable spelling. What is not established: the probes are
  bash 5.3.9 on this box, and no POSIX claim is made for other shells; no continuation-row use of any
  of the 17 exists on trunk today, so #447's 41% is about the sentence the guard prints, not about a
  false positive currently firing; and `grep -c 'TRIAGE-FAILED' factory/log/supervisor.log` answers
  **0**, as does `TRIAGE-STDERR`, so this branch cannot say whether the dead arm ever masked a real
  truncated read — the trunk journal holds no event either way, which bounds the harm to the code path
  and not to a lost incident.
- The id is not the one this unit was given. The allocator handed this unit `H-0258` at
  07:07:26Z and handed the same id to `address_review:444` on `issue-365` at 07:13:22Z, six minutes
  later, both journalled as `REFRESH 0s union` (supervisor.log lines 12568 and 12642). That branch
  already carries a different `## H-0258` — the census-label entry — on a pushed head, so the two
  would have collided as duplicate ids at whichever merge landed second. This entry was still
  uncommitted, so the renumber was mine to do and cost one heading line: it ships as `H-0259`, the
  first id absent from both the journal and all 11 remote heads. Nothing here repairs the allocator;
  #442 carries that, and this is one more invoice for it — the 8th id in that census's 31, measured
  live rather than counted after the fact.
- Refs: #441 (the review, and the pull request this delivers), #440 (the gate's anchor test accepting
  any candidate that contains the fragment), #447 (the guard's two blind spots), #442 (allocator
  latency, named by the stray `D-0086` read), #381 (the collision cost the 198-row bill is one invoice
  for), H-0250 (the decision this branch already carries), H-0139 (the citation-is-a-promise rule).

## H-0261 · the allocator answered `H-0260` on a fresh read and an earlier journalled reservation had already given that number to a sibling -- and a union that reads blobs cannot see a reservation, so the id is yielded and the entry ships one above the contested number with both journal lines recorded

- Id: the allocator was asked three times. At the checkpoint it answered `H-0259` (`REFRESH 0s
  union`, journalled) -- which is why `bdd5ae3`'s title says `pre-H-0259`. Re-asked at 08:06 after
  the sibling's branch had pushed its `## H-0259`, it answered `H-0260` on a `REFRESH-BLIND 611s`
  read, journalled (supervisor journal line 12727); the post-fetch re-read `REFRESH 1s` answered
  `H-0260` again and its journal write failed -- `JOURNAL-WRITE-FAILED`, a mis-set `FACTORY_LOG`
  directory, said so on stderr. The supervisor's live journal carries
  the sibling's `2026-11-18T07:59:11Z DECISION-ID H-0260 unit=session:rc-legs branch=fix/escalation-label-question`
  (journal line 12726 of the supervisor's `factory/log` journal directory, which lives outside the
  gated tree and so gets a timestamp, not a path:line), 7m39s older than this unit's own journalled
  line for the same number at 08:06:50Z. The allocator cannot return that
  reservation: the union it reads is working file, HEAD, refs/heads and refs/remotes -- reservations
  are journal output the end-of-tick pass consumes, never union input (`factory/next-decision-id.sh:893` "checking, a selftest leg, any off-dispatch call"),
  which is the shape #345 measured for `D-0058`.
  The sibling's file holds `## H-0259` on a pushed ref and its next entry is `H-0260`.
- Question: the allocator's answer is contested by an older journalled reservation it structurally
  cannot see -- ship the answered number into a guaranteed heading collision at the second merge, or
  yield the number and write an id the allocator was never asked for?
- Options: ship the answered `H-0260` and take the guaranteed heading collision at the second merge |
  yield the answered number to the older journalled reservation, write `H-0261`, and eat the
  `DECISION-ID-UNEARNED` line as the price | wait for the sibling to merge and re-ask the allocator.
- Chose: yield the answered number to the older journalled reservation, write `H-0261`, and eat the
  `DECISION-ID-UNEARNED` line as the price
- Why: first-reservation-wins, and every ordering of the two merges is clean once this branch yields
  -- `256 -> 260 -> 261` if the sibling merges first, and if this branch merges first the sibling's
  re-read takes `H-0262`, the gap at 257-260 being the documented shape of the race -- while shipping
  the answered number is a collision whose resolution nobody's contract owns, and this repository's
  own history (H-0252 adjudicated a worse seam mid-delivery) is the cost estimate. The allocator's
  stderr already grades its own answer as the best available read, which is about the number, not a
  licence to ship a conflict a visible journal line predicts. Waiting buys nothing because the blind
  spot is not staleness -- no fetch puts an unpersisted reservation into a blob. The checkpoint's
  title names `pre-H-0259`, the number the 07:43 reservation held at the time; the sibling's
  re-allocation to `H-0260` at 07:59 made that title stale before this entry existed, and the hash
  stands where the title would otherwise have to be re-explained.
- Checkpoint: bdd5ae3514769be1139f1a67a2d2d9432032f1ad
- Effect: the guard ships as `factory/selftest.sh:14505` "SKIP  %-34s $TMPDIR is inside a work tree\n' 'an unreadable"
  at the `pos_*` claim, the sibling's one condition and one message at `a294c629:factory/selftest.sh:1065` "a directory that is no repo"
  reproduced verbatim, +11 lines at the claim site. Measured
  matrix, every cell a real run: trunk + in-repo `$TMPDIR` + tick env 821/5; guard + in-repo + tick
  822/4 with the `pos_*` row SKIP at its own leg; guard + in-repo + bare 822/2; guard + normal
  `$TMPDIR` + bare 828/0; guard + normal + tick 827/2; trunk + normal + tick 827/2 -- the residual
  rows split into #448's two (in-repo class) and #449's two (tick-env class), each present only under
  its own condition, on both trees.
- Check: `TMPDIR=<a directory inside a checkout> bash factory/selftest.sh 2>&1 | grep -c 'SKIP.*an unreadable tree says UNKNOWN'` prints `1`, and the same grep on a
  bare-`$TMPDIR` run prints `0` because that leg PASSes instead.
- Refs: #371 (the ticket); #448, #449 (the two classes this unit's audit filed, neither in this row's
  scope); #345 (the provenance pass whose UNEARNED line `H-0261` will raise, and the `D-0058`
  double-answer this entry repeats deliberately rather than by blindness); H-0256 (the sibling entry
  whose #445 merge this branch merged over, one seam).
- Follow-up: none owned here -- #448 and #449 carry both residual classes to the queue, and the
  standing-audit decision stays the open one #371 says it is.

## H-0263 · #429 phase 1: the gate reads the monolith and one-file-per-entry as one union, both entry directories are optional because every tree in flight lacks them, and the sequence rule stays inside a file because a directory read in filename order has no order a merge honours

- Id: `FACTORY_TICK_UNIT=session:429-layout FACTORY_LOG=<main checkout>/factory/log bash
  factory/next-decision-id.sh --prefix H factory/DECISIONS.md` answered `H-0262` and journalled it —
  supervisor journal line 12734, `08:23:48Z DECISION-ID H-0262 unit=session:429-layout branch=issue-429
  (REFRESH 26s union)`. Eighty seconds earlier the allocator had handed the same number to a live tick:
  line 12728, `08:22:18Z DECISION-ID H-0262 unit=unclaimed:371 branch=issue-371 (REFRESH 25s union)`.
  Both reads were correct: the union is the working file, HEAD, `refs/heads` and `refs/remotes`, and the
  journal the allocator writes is not in it (#442 biting a second time, not a new defect), and neither is
  work that has not been committed: a head-only equality is exactly why the tick's read could not see this
  branch's claim and mine could not see its reservation, so neither unit did anything wrong and #442's
  union repair is the only fix. Re-running the allocator would have answered `H-0262` a third time for the
  same reason, so the take was made against the two sets that do know — the journal and the refs.
  `docs/factory.md:1915` "**The side that has not merged yields.**" is the rule, and this is the side that can still
  move, so the number goes to the tick and this entry ships one above it. `H-0263` was verified unclaimed
  before the take: zero hits in the supervisor journal and in every per-tick transcript, and no `H-0263`
  heading in either log on any of the 11 heads `git ls-remote --refs origin refs/heads/*` lists.
- Question: can the gate read both layouts at once — the two monoliths, `DECISIONS/*.md` and
  `factory/DECISIONS/*.md` — while the allocator and every writer still append to a monolith, without
  invalidating a single branch already in flight?
- Options: read the union with the entry directories optional, leave the sequence rule inside a file, and
  touch no writer | fold the 318 entries the base carries into per-entry files in this same change, so the
  reader has one layout to hold | land the allocator and writer (phase 2) with it, so a reserved id is a
  filename from the first commit | escalate: a half-migrated log is one of the four reserved classes
- Chose: read the union with the entry directories optional, leave the sequence rule inside a file, and
  touch no writer
- Why: optional is the only setting that is not an error today — measured on 2026-11-18, neither
  `DECISIONS/` nor `factory/DECISIONS/` exists at `origin/main` or on any of the 11 heads the server
  lists, so refusing an absent directory refuses every tree that exists, including the eight conflicted
  siblings this phase exists to help. Folding now lost on its measured price: 85 of the pointers the
  shipped scanner reads aim at a decision log — 67 into `factory/DECISIONS.md`, 18 into `DECISIONS.md` —
  and a move re-aims all 85 on the same branch that has to survive the tail seam #381 measured at 17.1 h
  of conflict ticks; the reader half of the win costs nothing and lands today, and a half-moved entry
  cannot pass unnoticed because rule 2 is the union-wide duplicate. The sequence rule was tested before
  it was left alone: a generated repository whose directory holds `H-0003.md` written first and the
  back-filled `H-0002.md` second reads clean at `4 entries across 4 log(s)`, so a comparison of
  consecutive ids across files is a guard that can never fire in a reader that walks in filename order —
  while the same bytes appended to a monolith would be refused. A rule that cannot fire is not a
  defence, so `check` stays positional and the code says why, which is what #429 asked for in words
  ("must say so in the code, not silently"). Phase 2 with it was refused on scope and on mechanism: the
  allocator's path-to-prefix rule answers only for a file named `DECISIONS.md`, and changing a writer is
  precisely what would invalidate the branches in flight. Escalation was refused because none of the four
  classes is present — nothing added, deleted, published or loosened, both monoliths stay exactly where
  they are, the gate refuses strictly more than before, and `POINTER_DEBT` held at 544. The closing
  tally sentence was left byte-identical to `origin/main`'s print row because 52 entries across the two
  logs quote it with the number filled in, on 71 lines, and rewording it would make each of those
  receipts describe a line no gate ever printed.
- Checkpoint: 8bfd7e3b4d7c39568141268775918324aa7314e7
- Effect: `scripts/check-decisions.py:68` "which now sees directory entries" and
  `scripts/check-decisions.py:70` "The closing line still says" are the two comments the reader now
  carries — the union's rules, and the tally sentence kept byte-identical on purpose — with `ENTRY_DIRS`
  between them naming the two optional directories. `scripts/check-decisions.py:633` "def log_paths(root=None):" is the
  enumeration — the monoliths first, then the filed entries in filename order — wired at
  `2adea1ba:scripts/check-decisions.py:3506` "paths, dirs_problem = log_paths(ROOT)", while
  `2adea1ba:scripts/check-decisions.py:3504` "paths, dirs_problem = [path], None" keeps `--log PATH` reading
  exactly one file, the promise `scripts/check-decisions.py:93` "With no `--log` the run reads the union"
  now states in the usage text instead of contradicting. The filename rule is
  `scripts/check-decisions.py:304` "def layout_problems(label, entries):", called per file at
  `2adea1ba:scripts/check-decisions.py:3536` "problems += layout_problems(label, entries)" and answering nothing
  for a monolith; the walk is `scripts/check-decisions.py:576` "def entry_dir_files(root=None):" and the
  shape it refuses is
  `scripts/check-decisions.py:626` "an entry file cannot live below", because no id names a path segment
  and a file the reader skipped is an entry no rule ever ran over. The duplicate verdict splits by
  layout at `2adea1ba:scripts/check-decisions.py:2112` "filed = [w for w in where if os.path.dirname" — a monolith
  collision still says renumber in place, a filed one is told the only verb that exists, a fresh id from
  `factory/next-decision-id.sh`. Six legs carry it in the suite, registered from
  `factory/selftest.sh:18603` "gen_leg 'the reader opens a filed entry'" through
  `factory/selftest.sh:18618` "gen_leg 'a filed id cannot collide in the dark'", over the generated
  repository at `factory/selftest.sh:17378` "layout_repo() { # <dir> -> 0 and the fixture commit's sha".
  Both guides gained the sentence #429's acceptance list asks for: `AGENTS.md:66` "- The decision log",
  `docs/factory.md:2011` "## The decision log is migrating", and both say do not convert an entry by
  hand, because a hand-filed entry is a file no writer will ever produce. Measured on this tree: `make verify` rc 0 with
  `factory/selftest.sh: 834 passed, 0 failed` and `verify: OK`; `--self-test` answers 73 cases that must
  fail and 37 that must pass; the pair reads `319 entries across 2 log(s)` and 996 `path:line` citations
  with 544 owing an anchor and 0 refused. The drift this branch bought is measured against its own base:
  96 log rows rewritten and 124 citation numbers moved — 81 into `factory/selftest.sh`, 28 into
  `scripts/check-decisions.py`, 14 into `docs/factory.md`, 1 into `AGENTS.md` — every one re-derived from
  `origin/main` by content identity, all digit-only, both logs keeping their row count (13747 and 5223).
- Check: `python3 scripts/check-decisions.py` answers rc 0 with `319 entries across 2 log(s)` and no row
  a reader cannot open, and its tally sentence diffs empty against
  `git show origin/main:scripts/check-decisions.py`'s print row. The legs to look for are `the reader
  opens a filed entry`, `a tree with no entry directory reads clean`, `one id in two layouts is a
  duplicate`, `a filed entry is named by its id`, `nothing filed is skipped in silence`, `a filed id
  cannot collide in the dark`. That they bite is measured by mutant, not by eye: five readers each with
  one rule deleted, replayed against the legs carved out of the shipped file, answer M1 (directory not
  opened) 4 red, M2 (filename rule off) 1, M3 (duplicate rule off) 1, M4 (nested accepted) 1, M5 (absent
  directory made an error) 5, and the unmutated control M0 answers 0 — a red that arrived without a
  deleted rule would make every row above a harness artifact. Two more premises are checkable without a
  mutant: a monolith entry citing `factory/DECISIONS/H-0002.md` with an anchor resolves as "anchored"
  under `--citations`, and the same pointer moved two rows down is refused naming the line it is at now.
  The yield itself is visible only in two places: `grep -n 'DECISION-ID H-0262' factory/log/supervisor.log`
  answers both claims, 80 seconds apart, and `grep -c 'H-0263' factory/log/supervisor.log` answers 0 —
  this entry is the only record that the number was given up rather than never taken.
- Refs: #429 (this phase, and the acceptance list this entry answers line by line); #381 (the layout
  decision, the conflict tax, and the `merge=union` receipt the filename rule replaces with a filename
  collision); #428 (the same pattern in `factory/selftest.sh` and `NEXT.md`); #440 (anchor ambiguity —
  the reason 124 pointers were adjudicated by content identity against the base revision and not by the
  gate's own anchor set); #442 (the allocator's union cannot see a reservation: the contest this entry
  lost and paid for with a renumber); #374 (the unanchored class, which is where two pointers on this
  branch live: `2adea1ba:DECISIONS.md:3421` "Renumber the later entry in its own log" names row 471 of the
  classifier, and `89f8c4e0:factory/DECISIONS.md:4395` "asserts the one-option refusal," names row 566. Trunk's row
  at each is a bare docstring quote and a bare comment hash, so "the row with the same text" matches
  thousands of rows — both were refused by hand rather than moved on a guess, and the gate's `0 refused`
  says nothing about them); `H-0252` (the tail seam and the
  per-branch re-aim this phase inherits); `H-0256` (the cut-anchor classifier this phase reads through).
- Follow-up: three things, each named rather than done. Phase 2 (a writer that emits a file and reserves
  the filename) is the next ticket and is now unblocked, because a filed entry is read and judged today.
  Phase 3 moves the 318 entries the base carries in batches and owes the 85 log-aimed pointers a re-aim each batch, with
  the union duplicate rule as the seatbelt; phase 4 retires the monoliths and is a written
  recommendation with evidence, never a `git rm`. And one measurement for whoever runs a re-aim tool
  again: the re-aim pass reported 3 pointers whose "trunk row content is nowhere in the working file" —
  `H-0231`, `H-0247` and `H-0252`, all citations from a decision log into that same decision log — and
  opening trunk's row 12350 shows it holds the quoted anchor and identical text in both revisions. A
  refusal of that shape is the tool failing on a self-referential citation, not a pointer a reader
  cannot open, and it is settled by opening the row.

## H-0264 · PR #446's base sync split the decision log at a tail seam whose shared line ended one sentence early on one side and moved 155 shipped coordinates off the floor; the union went in by entry id with fifteen rows adjudicated by hand, every re-aim proved by the checker's own anchor test, and both logs read green on the merged bytes

- Question: `issue-370` reads `OPEN` with `mergeable=CONFLICTING` and `mergeStateStatus=DIRTY` on PR #446 while every check is green. `git merge origin/main` conflicts in two files: `factory/DECISIONS.md`, where ours appends `H-0257` and main appends `H-0256` and `H-0259` past a shared tail, main's side of one hunk opening mid-sentence at `keyword, and it is a two-word edit` -- so the line above the seam is not the same sentence on both parents and trusting hunk boundaries would weld two sentences together -- and `factory/factory.sh`, where two lines this branch also edited (`factory/factory.sh:345` "-name 'triage-stderr.*'" retention, and `factory/factory.sh:2396` "$FACTORY_DIR/triage.sh" 2>, the `|| triage_rc=$?` capture whose negated predecessor this branch had written, collide with main's rewrites of the same lines, main's version of the second being the `|| rc=$?` capture `H-0259` on the incoming side refused the negated form to replace. The merge also drags every `path:line` either side cites off its floor.
- Options: rebase onto `origin/main` and force-push | take one side wholesale in either file | scripted ascending union by entry id with every hunk classified digit-folded first (coordinate drift versus intent conflict), fifteen hand-adjudicated rows the classifier could not place, main kept for the two colliding `factory.sh` lines, and each drifted citation re-aimed only where the gate's own pass condition -- the quoted anchor landing on the cited line -- proves the landing, hand-adjudications held to the same test.
- Chose: scripted ascending union by entry id with every hunk classified digit-folded first (coordinate drift versus intent conflict), fifteen hand-adjudicated rows the classifier could not place, main kept for the two colliding `factory.sh` lines, and each drifted citation re-aimed only where the gate's own pass condition -- the quoted anchor landing on the cited line -- proves the landing, hand-adjudications held to the same test.
- Why: the seating came out H-0256, H-0257, H-0259 in that order after H-0252, 155 coordinate spans rewritten, 15 rows adjudicated by reading the citing sentence and both candidate landings, nothing moved that the anchor test could not confirm. Each cheap answer was run against the bytes, not argued. A rebase here rewrites a branch `origin/issue-370` already carries, and force-pushing an in-flight branch is forbidden in this repository (AGENTS.md, "never a rewrite: force-pushing an in-flight branch is forbidden here"); either side taken wholesale deletes entries the other parent paid for -- the exact content-versus-name confusion `AGENTS.md` separates as `branch_without_pr` versus `branch delivered`. The seam was read before it was trusted: the mid-sentence opening meant the pre-seam shared line could weld `H-0252`'s Follow-up tail to a different sentence, so the three copies (checkpoint, ours, main) were grepped at the seam fragment before any edit. The first transform left eight markers of one class alive -- all 87 `=======` lines sitting at nesting depth one or deeper, the signature of a slice that ran one line too far and swallowed a closer -- found only by counting all three marker prefixes and requiring them to agree, which is why the shipped check counts the three. A range re-aim in my own repair script proved a landing from the numbers the row WROTE rather than from the line the checker reported, and rewrote four rows to their own old coordinates while claiming proof -- caught by re-running the checker, which re-flags what a silent pass said was done; the shipped proof starts at the reported line with the written width. Two census flags were chased and both were reads, not losses: `def badlist: ["FAILURE","TIMED_OUT","` exists as the `$JQ_BAD_CONCLUSIONS` injection at `factory/common.sh:1531` "JQ_BAD_CONCLUSIONS=", byte-equal to trunk's literal and already in the base; `H-0228`'s `POINTER_DEBT` row carries the checkpoint's revision-qualified re-quote (`d4559fd:scripts/check-decisions.py:595` "POINTER_DEBT = 546"), which is why it is not digit-fold-identical to the pre-merge line. And the suite's `the timer's scripts are executable` leg refuses this tree while the merge is uncommitted -- `git ls-files -s -- factory/factory.sh` answers stages 1/2/3 with no stage 0 -- which is the state the leg exists to refuse, not a mode reading; the post-commit re-run is quoted in the pull-request body, because an `Effect:` quoting a tally the commit has not yet earned is a prophecy.
- Checkpoint: e0128506731a12b37c1f442d4bfc4248fb4756be
- Effect: `factory/DECISIONS.md` on these bytes holds 252 `##` headings, ids unique and ascending, and `python3 scripts/check-decisions.py` answers "322 entries across 2 log(s)" and "994 `path:line` citations read out of the two logs, 544 of them owing an anchor and 0 refused outright" with rc 0; `0a2c093:scripts/check-decisions.py:770` "POINTER_DEBT = 544" unchanged, main's 546 having measured pre-merge bytes this merge re-measured, the ratchet guarded at the number these bytes re-derive. `bash -n` clean on all three scripts; `scripts/check-decisions.py --self-test` rc 0 (68 must-fail, 33 must-pass cases); `check-decisions` on the merged logs as above. The suite: `factory/selftest.sh` in this session's exported environment (NEXT row 56's disclosed leak) answers "847 passed, 8 failed"; the same run under `env -u FACTORY_LOG -u FACTORY_TICK_UNIT -u FACTORY_TICK_BRANCH` answers "853 passed, 1 failed", and that one failure is the uncommitted-merge index read above. `factory/factory.sh` against `origin/main` shows zero deleted lines against 38 added -- ours' `H-0257` wiring sits on trunk's bytes without displacing them. What lost: the two `factory.sh` lines as this branch wrote them (main's retention glob and its `|| triage_rc=$?` capture stand, the latter because the incoming `H-0259` proves the negated form reports the negation); rebase history, refused above; and taking either parent's log whole, which was the only option that would have deleted a paid-for entry. Rollback: `git revert -m 1` of this merge commit; `e012850` is the checkpoint beneath it. No GitHub write beyond the push to PR #446's branch that carries this entry; no merge of any pull request, no label, no issue write, no governing file edited by this decision.

## H-0265 · The review on PR #446 names rc=5 as documented in three places and shipped in none -- the function's own comment block enumerated rc=1..4, so the arm went in beside a leg the symlink farm arms, and the drop-the-promise answer lost because the only editable copy of the promise sat in an entry this log cannot silently rewrite

- Question: the CHANGES_REQUESTED review at head `929a4e6` names three blockers. The base sync (blocking 2) and the swallowed sentence (blocking 1) are paid on the merge commit beside this entry's checkpoint and measured there. The third is open at these bytes: `docs/factory.md:1656` "| no `gh` | `TRUNK-CI-UNKNOWN rc=5` |" promises an arm `factory_trunk_ci_lines` does not have -- no probe, no 126/127 mapping, its comment block enumerates rc=1..4 only -- so with no gh on PATH `timeout` exits 127 and the rc=2 sentence prints an exit number no contract names. The review's checklist also required the six-plus-one merged coordinates, the debt restatement 546 to 544, and both checkers re-run on merged bytes.
- Options: implement the rc=5 arm -- early `command -v gh` probe, one numbered line, return 0 -- with a leg that proves nothing was asked | drop rc=5 from the docs table, the PR body and H-0257's Why, shipping the smaller function the comment block already enumerates
- Chose: implement the rc=5 arm -- early `command -v gh` probe, one numbered line, return 0 -- with a leg that proves nothing was asked
- Why: dropping it edits the prose of a shipped entry to make it true, and this log's own convention puts corrections in the NEXT entry (H-0259's heading is that convention executed), so the drop would commit a silent rewrite while the implement commits the promise the docs table still prints; both answers satisfy the review, one leaves the documented contract true without touching a record. The arm is the smaller diff and keeps every rule the block states: per-arm polarity (#228), the rc vocabulary (`LOG-AT`'s, #359), and report-only -- a missing gh is a sentence, never a halt, and a probe is cheaper than explaining 127. The leg could not be the obvious one: `gh` lives beside `bash` in `/usr/bin`, so a directory-filtered PATH loses bash with it and `env` resolves the program under the NEW environment -- the hand-run probe answered `env: 'bash': No such file or directory` -- which is why the leg invokes bash by absolute path and arms the arm with a symlink farm over the PATH directories that excludes only gh; the control was measured on these bytes, pulling the arm out re-drew the leg red at `854 passed, 1 failed`, and it was restored before shipping.
- Checkpoint: b2a511821873cb6af198eccf1305beb06a023a2a
- Effect: `factory/common.sh:1648` "if ! command -v gh >/dev/null 2>&1" is the shipped arm -- one `TRUNK-CI-UNKNOWN rc=5` line, return 0, armed before any timeout, and the comment block now enumerates it at `factory/common.sh:1618` "# TRUNK-CI-UNKNOWN rc=5 gh is not" as `H-0257` wrote it should; `factory/selftest.sh:28110` "trunk: no gh is rc=5" is the leg, and it journals nothing to the stub by construction (the empty call record is asserted, not assumed). `factory/selftest.sh:855 passed, 0 failed` under the scrubbed environment, and the arm-removed control answers 854 passed, 1 failed naming this leg. The docs table needed no edit -- the code now obeys the prose instead of the prose being cut down to a smaller code. The review's other two blockers measured paid at the merge: the swallowed sentence stands complete at `factory/DECISIONS.md:687` "keyword, and it is a two-word edit --" with the file ending in a newline, and the six-plus-one merged coordinates plus the debt restatement sit inside that merge's gate reading rc 0 with 0 refused. The trunk legs are 22: H-0257's entry records 21 at its shipping, and this adds one without rewriting that record. What lost: the drop option, the plain-empty-PATH shape of the leg (refused by the same measurement as the farm), and rc=5 stays report-only -- it grants no halt and no new authority. Rollback: `git revert` of the commit carrying this entry. No GitHub write beyond the push to this branch; no merge, no label, no issue write, nothing published.

## H-0266 · The verify job ran check-shell on the runner's stock shellcheck, so the runner image owned the verdict -- inside a 34-minute window it rotated 0.9.0 to 0.11.0, main read green on the old binary and a branch beside it read red on the new, and this repository's own pin-by-digest pattern won because the gate was already designed to be handed a binary by name

- Question: PR #446's `verify` went red at head `879c862` while its own `shellcheck` job stayed green and the same bytes read `855 passed, 0 failed` locally. The failure is eight SC2329 infos over fixture functions `factory/selftest.sh` invokes by name through `claim_leg` -- none introduced by this branch. The measured rotation: main at `1292021` printed `check-shell: 0.9.0 over 33 scripts` at `2026-11-18T09:14:22.5779075Z` and succeeded; this head printed `check-shell: 0.11.0 over 33 scripts` 34 minutes later and failed. Reproduced on one tree: `SHELLCHECK=...0.11.0 ./scripts/check-shell.sh` is rc 1 with the same eight findings (`diff` against the CI list identical), 0.10.0 the same tree is rc 0. The `shellcheck` job already fetches a digest-pinned binary; `verify` runs `make verify` with whatever `shellcheck` the image holds.
- Options: fetch the pinned binary in the verify job too -- the same version and digest the shellcheck job already verifies, exported to `make verify` through `SHELLCHECK` with `SHELLCHECK_REQUIRED=1` | silence SC2329 at the eight fixture sites with disable directives | raise a severity floor in scripts/check-shell.sh so infos never fail a run
- Chose: fetch the pinned binary in the verify job too -- the same version and digest the shellcheck job already verifies, exported to `make verify` through `SHELLCHECK` with `SHELLCHECK_REQUIRED=1`
- Why: the defect is the gate's version belonging to the runner image, and only the pin removes that -- the other two leave an unpinned verdict in place and just re-ratify one binary's opinions, so the next rotation invents a new finding class with no commit behind it, which is exactly the silent-staleness class the file already documents for its own file list (issue #189 is that list's precedent). The pin adds no third-party dependency: it fetches the identical digest the same workflow fetches today, the repo's stated rule being that pinning by tag is not pinning and the digest is what makes the version mean something. The eight SC2329s are true positives under a false premise -- the functions ARE invoked, by name, through `claim_leg` -- so a disable directive would annotate eight of them while the harness mints elevenths every week, and a severity floor changes policy for every code at once to dodge one code. `SHELLCHECK_REQUIRED=1` keeps the wrapper's honest-skip honest in a job where the fetch is a step that would have named itself on failure.
- Checkpoint: 735ec4bd708bee47c1903d25da10736fe04833c2
- Effect: `check-shell: 0.11.0 over 33 scripts` names the binary that red this branch; the same bytes under the pinned 0.10.0 read `check-shell: 0.10.0 over 33 scripts` rc 0, and the diff of finding lines between my local 0.11.0 run and the CI log is empty, so the root cause is the binary, not the tree. The verify job now carries the fetch and hands `make verify` the binary by name -- `5a0f67d2:.github/workflows/ci.yml:160` "          SHELLCHECK: /tmp/shellcheck-${{ env.SHELLCHECK_VERSION }}/shellcheck" names the pinned copy, and the same step's `SHELLCHECK_REQUIRED: "1"` is what makes a missing binary there a failure with a name instead of a skip with a sentence. What lost: the two prose-side options, and the eight SC2329 findings stay unfixed on the shelf -- they are real under 0.11.0, and the day this repo moves its pin up, they become this log's next decision, deliberately not made now. Rollback: `git revert` of the commit carrying this entry restores the unpinned verdict and reproduces the rotation hazard verbatim. No GitHub write beyond the push to this branch; no merge, no label, no issue write, nothing published.

## H-0267 · The same runner-image rotation that red H-0266's shellcheck leg then red the schedule battery from the other half of the image move: 26.04 splits Ubuntu's backward-compatibility zone links into tzdata-legacy and ships only tzdata, so this repository's own partial-database guard did its job and refused the runner's zoneinfo -- six tests red on bytes the previous run had passed, and the repair is to stop letting the image own the third input to the same verdict

- Question: PR #446's `verify` at head `3594696` went red with six `internal/schedule` failures -- `Pacific/Enderbury is missing from the system database at /usr/share/zoneinfo` -- while the shellcheck leg of the same job printed `check-shell: 0.10.0 over 33 scripts` rc 0, so `H-0266`'s pin had landed and held and this was the rotation's second, unrelated half. Measured: trunk run `44269015134` at `1292021` (08:40Z, `success`) ran its verify job on `Image: ubuntu-24.04` and printed `ok .../internal/schedule 140.636s` at 08:46:19Z; this branch's red verify job (job `134713403419`, set up 09:44Z) prints `Image: ubuntu-26.04`, and Ubuntu 26 moved the backward-compat links out of tzdata -- the runner image's own published apt table lists `tzdata 2026e-0ubuntu0.26.04.1` with no `tzdata-legacy` line. Reproduced on this 26.04 box with the runner's own debs, pinned by the archive's published digests: the six tests against an unpacked base-only tzdata 2026e FAIL verbatim, every one refusing at the guard's `2adea1ba:internal/schedule/tzdata_test.go:82` "is missing from the system database at %s", rc 1; against the same tree with `tzdata-legacy` 2026e overlaid they pass in 2.605s (rc 0); the base deb verifiably ships `Pacific/Kanton` and no `Pacific/Enderbury`, and the legacy deb ships exactly the link `Enderbury -> Kanton`. The guard itself is `internal/schedule`'s standing rule that a scan of a partial database must refuse rather than certify bounds it never measured, and Enderbury is a boundary case it exists for -- a zone that deleted a whole calendar date.
- Options: pin the verify job's zoneinfo the way `H-0266` pinned the binary -- fetch both halves of one tzdata 2026e pair by published sha256 and replace `/usr/share/zoneinfo` in a verify-job step | `apt-get install tzdata-legacy` in the job and leave tzdata itself image-owned | pin the job to `ubuntu-24.04` | relax the guard to treat Enderbury as optional when absent
- Chose: pin the verify job's zoneinfo the way `H-0266` pinned the binary -- fetch both halves of one tzdata 2026e pair by published sha256 and replace `/usr/share/zoneinfo` in a verify-job step
- Why: the defect is again the runner image owning an input to the gate's verdict, and the full pair is the only option that states the scan's population -- apt-installing the legacy half leaves tzdata itself image-owned, so the next image tzdata rotation silently changes the bound's population again and re-reds the same battery for the same class of reason, which is the H-0266 defect left half-repaired; pinning `ubuntu-24.04` defers rather than fixes, because noble-updates carries the same split (measured: `tzdata 2026e-0ubuntu0.24.04.1` unpacked also has no `Enderbury`; only `tzdata-legacy` carries it), so the next noble refresh reds the tree the same way; and relaxing the guard fails open the exact proof it exists to hold -- the fast/walk-bound tests then certify against a database missing the zone that motivated the ticket, which `#370`'s three-day walk is about. The pair is one release, verified by sha256 against the Ubuntu archive's own published digests -- the same pin-by-digest-with-published-hash pattern `H-0266` used, and it adds no shipped dependency: the debs are CI-time test inputs fetched inside the job, not a `require` line. It buys determinism the image cannot: the base deb is pinned to the version the 26.04 image itself ships (`2026e-0ubuntu0.26.04.1`), so the scan measures a population this file states even on an image that already carries the legacy half.
- Checkpoint: bf51a58e76d65c7ac88104a1644eda747241e2a8
- Effect: the verify job now installs the pinned pair before `make verify` -- `2adea1ba:.github/workflows/ci.yml:112` "- name: Install the pinned tz database" is the step, its two digest guards are what refuse an unverified fetch, and the trailing proof lines -- the `tzdata.zi` version banner and `test -e` checks for `Pacific/Kanton` and `Pacific/Enderbury` -- make a green step name the database it actually installed rather than green-tick having installed nothing. The local reproduction is the entry's evidence: base-only 2026e rc 1 with the six refusals at the guard, the 2026e pair rc 0. What lost: the deferred-image options, and the deeper shape the pair exposes -- `internal/schedule`'s bounds are certified against a specific release, so the pin must be re-cut when this repository chooses to follow tzdata, and this file is where the next unit learns that. `H-0266`'s pointer at line 79 of that file was re-aimed to line 141 in this commit because this step inserted 62 lines above it, and the anchor's quote was grown to the full line while at it. Rollback: `git revert` of the commit carrying this entry restores the image-owned zoneinfo and reproduces the six red tests verbatim on any 26.04-class runner. No GitHub write beyond the push to this branch; no merge, no label, no issue write, nothing published.

## H-0268 · PR #444's base sync met a decision log whose two sides had each re-quoted the same constant at their own revision, a scanner whose sentence rule and newline guard had never run over one corpus, and a docs table row both sides rewrote; the union went in by entry id with the seam rows adjudicated per side on the merged tree, 27 coordinates re-aimed with the checker's own anchor test as the proof, and the 588-to-586 debt move accounted row by row as two newline-cut anchors #369 separates rather than two promises unmade

- Question: `issue-365` reads `OPEN` with `mergeable=CONFLICTING` and `mergeStateStatus=DIRTY` on PR #444 while every check is green. `git merge origin/main` conflicts in three files -- `factory/DECISIONS.md` at a tail seam and a mid-file constant, `scripts/check-decisions.py` at the `POINTER_DEBT` constant line and the citation scanner, and `docs/factory.md` at the one table row both tickets rewrote. The two sides are not symmetric: this branch carries #365's sentence-boundary rule and its debt move 546->588, trunk carries #369's newline-cut refusals and its own merge re-measure at 544, and each side had re-quoted the constant `POINTER_DEBT` at its own revision because AGENTS.md requires a merge that moves a quoted line to re-quote rather than re-date.
- Options: rebase onto `origin/main` and force-push | take either side wholesale in the three conflicted files | scripted ascending union by entry id with every hunk classified digit-folded first, then three named adjudications: the scanner fused rather than one side chosen, the constant re-measured rather than inherited, and the docs row kept as one row carrying both sentences
- Chose: scripted ascending union by entry id with every hunk classified digit-folded first, then three named adjudications: the scanner fused rather than one side chosen, the constant re-measured rather than inherited, and the docs row kept as one row carrying both sentences
- Why: a rebase rewrites a branch the remote does not yet carry but the ticket history does, and force-pushing an in-flight branch is forbidden here (AGENTS.md, "never a rewrite: force-pushing an in-flight branch is forbidden here"); either side wholesale deletes entries and gates the other paid for -- trunk's copy has no SENTENCE_BREAK rule and this branch's has no `wrapped` bucket, and the two refuse different defects. The seam rows are adjudicated on the merged tree, never from either parent: both sides' rows `H-0228` and `H-0249` quote `f2ca7e1:scripts/check-decisions.py:595` "POINTER_DEBT = 546" with revision pins that disagree -- `f2ca7e1:` here, `d4559fd:` on trunk -- and the merged copy keeps main's, because main's row re-aims `e66dc85d:factory/selftest.sh:21820` "#346 the main checkout's own tree" and `e66dc85d:factory/selftest.sh:22208` "the worktree census" to `factory/selftest.sh:26434` "#346 the main checkout's own tree" and `factory/selftest.sh:26822` "the worktree census", true on the merged bytes, where ours still names the pre-sync lines: the strictly-truer row wins and the discarded re-quote is disclosed here rather than merged into a chimera. The two manual rows were adjudicated by reading the citing sentence, not the nearest number: `H-0180`'s "not among the recorded options" sits on two rows of the checker, and its own sentence names "its own second clause, or the entry was edited afterwards", which only the `problems.append` row at 225 carries, not the `expect_fail` leg at 1356; `H-0248`'s "the block's worst answer is a quiet one" names the precondition paragraph at `docs/factory.md:3014` "printed because the block's worst answer is a quiet one", not the row that quotes the phrase to attribute it. `H-0264`'s row cites `30aa557:scripts/check-decisions.py:595` "POINTER_DEBT = 544", bytes this merge deletes, and it keeps them by gaining the pin its own merge is: `30aa557:scripts/check-decisions.py:595` "POINTER_DEBT = 544", verified by opening that revision.
- Checkpoint: 77f2fc9456a45efeaee0a7ead8bf8028e6a1d448
- Effect: three files conflicted, seven files merged clean, one file (`NEXT.md`) auto-merged to the other branch's hand-off and rewritten by this unit per #346's contract. `factory/DECISIONS.md` ships the ascending union: 329 entries across the two logs and 1053 `path:line` citations read by the gate on these bytes -- `python3 scripts/check-decisions.py` answers 329 / 1053 / 586 / 0 refused with rc 0 on the resolved tree before the commit, and `python3 scripts/check-decisions.py --self-test` answers 68 cases that must fail and 37 that must pass, the union of this branch's 65/35 and #369's newline legs, all green. Coordinates: 24 digit-drift re-aims applied by a script that proved each landing before writing it -- the row had to contain the written token and the named line had to open with the written quote -- then three by hand for the reasons in the `Why:` and one range, `e66dc85d:scripts/check-decisions.py:699-702` "for naming two files, both of them the one file" re-aimed to `2adea1ba:scripts/check-decisions.py:1277` "for naming two files, both of them the one file", applied to both the anchored row 12719 and the open-form row 3113 that carries the same span; 2475->2485 twice (H-0234, H-0248) and 2600->2610 once at `docs/factory.md:3014` "printed because the block's worst answer is a quiet one", each named by the checker and re-opened. Disclosure carried from the fifth round: the merge commit's message says 26 coordinates re-aimed where this entry's count is 27 -- 24 scripted, three by hand, the range among them applied to both rows carrying the span -- and the message, unamendable once pushed, is superseded here rather than left silently disagreeing. Debt, composed not inferred: this branch recorded 588, the merged pair answers 586, and the two that stopped being debt are #369's two live newline-cut rows -- `H-0131`'s quote of the queue-reporting comment, cut because it starts on the NEXT physical line, and `H-0200`'s quote of the census comment, cut because it opens after the closing backtick and the newline ends it unclosed -- which the HEAD logs run through the merged scanner answer as 586 unanchored + 2 wrapped, and which trunk's #369 re-anchored on the way to its refusal: the merged rows read `factory/factory.sh:2531` "A queue that reports a thing once and" and `factory/factory.sh:2357` "The census of every tree", anchored and openable here, and the token pairs #369 replaced -- 1143 for that row, 1411 for the other -- exist on no row of the merged log, so no open promise was closed to move the number; the open-row multiset diff of the same two corpora, re-measured at `12ddbc4` by `H-0270` with this head's own scanner over both pairs of logs, holds 32 pure citing-line renames (14 at +2, 18 at +123) and one addition: open rows move 175 -> 176, the added row is main's own `H-0256` Follow-up citing a bare :12339, and no open row is lost -- and the unanchored-debt diff of the same pair is 74 rows each side over 586 on each, five pure renames all +2 (H-0200's :3187 row 10695->10697 and its two factory.sh rows 10697->10699, H-0210's selftest.sh:263/265 rows 11325->11327) plus 69 rows whose coordinates this merge re-aimed, entry-balanced, 0 lost and 0 gained. Two rows here quoted the constant's own digits at `e66dc85d:scripts/check-decisions.py:596` "POINTER_DEBT = 588" before this merge pinned them there, where those bytes still open, the `H-0228` precedent for a pointer whose line a later merge rewrites. The constant now reads `POINTER_DEBT = 586` and its comment carries this composition. `docs/factory.md` ships one table row naming both rules -- the sentence-boundary inheritance and the newline-cut refusal -- because the row is the contract and a ticket that rewrote it cannot keep two lines that disagree; its census figures all stay labeled to the trees they measured (`adddacc`, `e66dc85d`) and none is claimed at this head. What lost. This branch's two `f2ca7e1:` re-quotes, retired above; the option of keeping main's 544 or ours 588 -- each true of its own tree and each a ratchet lie over the union; and the second-pass shape of #369's guard: fusing it means the sentence scan is the only loop that reads a citation, which is also what makes a wrapped tail inside an open code span read as shell rather than a cut, and the self-test legs hold that boundary from both sides.

## H-0269 · PR #451's base sync is 44 hunks of digits-not-sentences over a reader branch, and the review's proof is a number not a marker: the merged gate owes `0 refused` with `POINTER_DEBT 544` unchanged, which is only reachable by re-deriving every digit by content identity against the MERGED files — and the pass itself then moved rows, so the proof had to be run to a fixed point, twice

- Question: `hermesvicowa`'s review at `89f8c4e` returns REQUEST_CHANGES on two measured points: the head is `mergeable: false / dirty` with 44 conflict hunks all in `factory/DECISIONS.md`, which resolving to either side refuses 147 anchored citations; and the citation pair at line 3342 of `DECISIONS.md` read "check-decisions colon-180, colon-471", where the second coordinate was true at head and already false against the checkpoint docstring it quotes. Acceptance is named as a measurement: the merged `python3 scripts/check-decisions.py` answers `0 refused` with the debt `544` unchanged. Do the hunks get taken from a side, re-derived per line, or derived against the merged tree; and does the colon-471 pair get re-aimed by the same pass that cannot see it?
- Options: take `origin/main`'s side of all 44 | take this branch's side of all 44 | union the seam as the id-ascending row order it already is, then re-derive every `path:line` digit in both logs by content identity against the merged files — each log line's coordinates read from the parent that line was authored against (HEAD for ours-side rows, `origin/main` for theirs, the merge base for coordinates already stale at their own head), unique match rewritten, everything else refused to hand — with the one hand-named pair re-aimed off the base's 3-line block because its target row is a bare `"""`
- Chose: union the seam as the id-ascending row order it already is, then re-derive every `path:line` digit in both logs by content identity against the merged files — each log line's coordinates read from the parent that line was authored against (HEAD for ours-side rows, `origin/main` for theirs, the merge base for coordinates already stale at their own head), unique match rewritten, everything else refused to hand — with the one hand-named pair re-aimed off the base's 3-line block because its target row is a bare `"""`
- Why: the two cheap sides were measured, not asserted — the review's scratch worktree taking this branch's side answers 15 problems / 147 refused, because `fe21023` inserted 336 `selftest.sh` lines and 14 `docs/factory.md` lines under this branch's pre-merge digits, and taking main's side equally refuses this branch's own 6 fresh legs' pointers. Content identity is the only basis both sides share: the gate itself compares normalized rows, so a digit re-aimed by the gate's own equality is a pointer the reader can open, while a digit copied from a parent is a pointer to a tree that no longer exists. The fixed point is not ceremony: after the tree was green, deleting the double blank the review names as cosmetic shifted every `selftest.sh` row under the seam at selftest row 16209 by −2 and put 84 anchored pointers out — the ratchet's `0 refused` is only ever a statement about the tree under it, which is why the acceptance number must be the LAST thing measured, not the first. The engine's refusal list was read, not discarded: every row it called ambiguous is unanchored, so it is invisible to the gate and unchanged in kind from the 544 the ratchet already carries — green with a hidden fallback is exactly the shape #374 names.
- Checkpoint: 3d7c2f7
- Effect: `factory/DECISIONS.md` and `DECISIONS.md` carry 276 re-derived citation numbers (193 mechanical + 83 from the second fixed-point pass) and 5 hand-aimed rows (3 retargeted row-seams, 1 registration pointer, 1 stale-at-true pair -- and that pair's coordinate first aimed wrong, at a comment row no anchor defends, caught only when the review's quoted sentence was re-read against the file: an unanchored hand-aim is unfalsifiable to the gate, the 544's standing lesson now also this entry's own slip); `factory/selftest.sh` loses the double blank above `gen_leg 'the allocator never fetches'`; with this entry in the log the gate reads `327 entries across 2 log(s)`, `1021` citations, `544` owing an anchor, `0 refused`, rc 0 — the review's proof, on the tree the pass last touched. `make verify` green in a clean env; the two first-run selftest failures were this dispatch's own `FACTORY_TICK_UNIT`/`FACTORY_TICK_BRANCH` export inherited by the journalling fixtures, which is issue #449 reproducing exactly as filed, and the suite's own bare-run control caught it.
- What lost: taking either parent's side, which the review already measured at 147 refused and this pass confirms moves no content either way. Content identity loses rows whose quoted text is boilerplate — the base coordinate 471's target is a lone `"""` matching 58 rows, so the engine refused it and it went by hand on the 3-line block, which is byte-identical the base rows 469 through 471 to the merged rows 644 through 646; a same-shaped stale pair whose prose did not name a discriminating sentence would have been missed silently -- measured, not hypothesized: this entry's OWN first aim of that coordinate landed on a comment row and sat green through two gate runs, until the review's quoted sentence was re-read against the file. The review's point-2 probe (read the base row, read the quoted sentence, require them to be about the same function) is the only instrument that finds that class, and it must be run on the hand-aimed rows, not only the mechanical ones. The 20 ambiguous unanchored rows stay stale — same debt class as the 544, no worse, still unread by any gate. `docs/factory.md`'s `DECISIONS/H-0042.md` example question is a design call about whether the #429 sketch's D↔`DECISIONS/` pairing should bind, and prefix-binding the two directories is not this sync's decision to make — raised on the PR for the reviewer.

## H-0270 · The fifth review round of this pull request caught the one sentence of `H-0268`'s debt composition that no leg reads: at `12ddbc4` the open-row multiset diff the sentence names holds 32 renames and one addition, not six renames, and two of the four line pairs it named are debt re-aims, not open renames

- Question: the review at `12ddbc4` re-verified the whole base sync -- branch tree byte-identical to what was approved, gate `330 / 1067 / 586 / 0 refused` rc 0, `--self-test` 68 must-fail and 37 must-pass, ids unique and tail ascending, CI green -- and blocked on a single sentence shipped three times: the `POINTER_DEBT` comment, `H-0268`'s `Effect:` and the pull-request body. It claimed the open-row multiset diff of this branch's logs at `77f2fc9` against the merged logs holds only six rows, all pure citing-line renames, and named four line pairs. Re-measured independently with this head's own scan and classification over exactly those corpora, open rows move 175 -> 176, the diff holds 32 pure renames (14 at +2, 18 at +123) and one addition -- main's own `H-0256` Follow-up row citing a bare `:12339`, arriving with the merge -- and no open row is lost; the unanchored-debt diff of the same pair is 74 rows each side over 586 on each: five pure renames, all +2, plus 69 rows whose coordinates the merge re-aimed, entry-balanced. Two of the four named pairs (10643->10645 and 10656->10658) name no open row in either corpus -- they are `H-0200` debt rows whose coordinates this merge moved to `factory/common.sh` 1468 and 1587 -- and of the other two, 11325->11327 is one of the five debt renames while 10695->10699 straddles a +2/+2 cluster. The six reading measured true of a pre-final-splice tree and shipped into the merge's entry and the gate's own comment without being re-run on the bytes that carry it. Which repair ships: the measured diff, the debt frame in place of the open frame, or the six labeled to the tree where it was true?
- Options: re-measure at `12ddbc4` and ship the measured open-frame diff in all three carriers, with the debt frame added as the second half of the no-new-exposure claim the sentence exists to support, every figure pinned to the shas it was measured between | replace the sentence with the debt frame alone -- 586 each side, a 74-row diff, 5 pure renames all +2, 69 re-aims, 0 lost, 0 gained | keep the six and label it to the pre-splice tree where it measured true | leave the three carriers and answer only on the pull request
- Chose: re-measure at `12ddbc4` and ship the measured open-frame diff in all three carriers, with the debt frame added as the second half of the no-new-exposure claim the sentence exists to support, every figure pinned to the shas it was measured between
- Why: the tie-break is what a reader can re-run, the standard `H-0255` adopted when it pinned every figure to a sha. Option 3 ships a number reproducible from no head a reader arrives at -- the branch no longer holds that tree -- and this pull request has already retired four sentences for the same relative-label disease (`H-0253`, `H-0255`, `H-0258`), the last of them measuring that a label alone can still carry a pair true only under a different scanner. Option 4 leaves the gate's own constant defined by a comment that misstates the diff its number rests on -- the worst seat in the file. Between 1 and 2: the sentence's own subject is the open frame, so 2 drops the claim it was written to make; 1 states that frame as measured and adds the debt frame, because the composition's purpose is the no-new-exposure claim and the debt side is where the merge actually re-aimed coordinates, which the old sentence's four named pairs silently borrowed from. Reversible with one `git revert` of a single commit; the constant, the mechanism and every other figure in the three carriers stay. What lost. Option 3's cheapness -- it would have kept six, a number the round-four gate could open on no tree; option 2's tidiness -- one frame instead of two, at the price of the sentence's own subject; and `H-0268`'s six-rows sentence itself, retired from an entry this round otherwise verified, its heading and all its other figures standing.
- Effect: the three carriers re-measured and rewritten at `12ddbc4` -- the `POINTER_DEBT` comment clause, `H-0268`'s `Effect:` above, and the pull-request body bullet -- each now stating the measured diff: open rows 175 -> 176, 32 renames plus one named addition, 0 lost; debt 586 each side, 74-row diff = 5 renames + 69 re-aims, entry-balanced, 0 lost 0 gained. The review's three non-blocking carries went in with the fix: the merge message's 26 is disclosed in `H-0268`'s `Effect:` as superseded by the entry's 27 (the message is unamendable); the `scan_citations` docstring's `adddacc` pair now reads "157 of 294 under this rule", the qualifier `H-0258` established when it measured `adddacc`'s own scanner answering 294/95/199 over its own logs; and `H-0253`'s Question names the sync-merge tree where it said "this head", which is where its four mis-aims and 199-bare census were measured. Self-census, `H-0253`'s standard, measured on these bytes before the commit: the gate answers 331 entries, 1067 citations, 586 owing, 0 refused, rc 0, and `--self-test` answers 68 and 37 rc 0 -- this entry adds no counted citation and no new debt; its text and the amended `H-0268` sentence land 2 rows in the open shape (the bare `:12339` mentions), taking the open count at the new head to 178, and the debt diff of this entry against `12ddbc4` is therefore empty.
- Checkpoint: 86ec41c01b95e405bcf689bd414cef8e14672c70

## H-0271 · The second base sync of `main` onto this pull request today: `0a2c093` lands #451's phase-1 gate under `H-0268`/`H-0270` as 23 conflict hunks in this log and 2 in the hand-off, and the digits both sides re-quoted get re-derived by content identity against the parent blob that wrote each row

- Question: `#444` read `CONFLICTING`/`DIRTY` against `0a2c093` with checks green and the fifth-round `CHANGES_REQUESTED` standing. Regenerating the conflict from the three blobs in a scratch dir (not trusting the working tree after resolution edits) counted 23 hunks in `factory/DECISIONS.md`: 20 where the two sides differ only in digits -- each side had re-quoted the other's shared entries at its own tree's numbers -- 2 where a single coordinate inside an otherwise byte-identical row diverged (hunk 2: the refusal whose `problems.append` sits at `scripts/check-decisions.py:252` "%s: %s is out of order (%s came before it); the log is a history", where this branch still named 196, and the `POINTER_DEBT` row where this branch pins `30aa557:scripts/check-decisions.py:595` "POINTER_DEBT = 544" and trunk re-aimed it bare), and 1 tail junction seating trunk's `H-0269` against this branch's `H-0268` and `H-0270`; `NEXT.md` conflicted in its unit header and its prune table. Which resolution rule ships: per-hunk adjudication on the merged tree with the whole tail unioned by id, one side's log wholesale, union alone with the digits left as merged, or union plus a re-derivation of every unqualified digit by content identity with refusals handed to a human?
- Options: id-keyed ascending union at the tail, single-coordinate hunks taken from the side whose row the merged tree can be made to honour, then every unqualified `path:line` in both logs re-aimed by content identity against the parent blob whose copy of the carrying row it is -- placement only where the written coordinate was true in that parent's tree and the parent's cited rows land uniquely once in the merged file -- with anything else refused to a hand list and the debt re-measured before the push | take trunk's side for the 22 coordinate hunks, since trunk is the ground the merge is landing on | take this branch's side for them, whose self-consistent log the gate reads rc 0 | union the tail and reseat nothing, shipping the digits as the diff left them
- Chose: id-keyed ascending union at the tail, single-coordinate hunks taken from the side whose row the merged tree can be made to honour, then every unqualified `path:line` in both logs re-aimed by content identity against the parent blob whose copy of the carrying row it is -- placement only where the written coordinate was true in that parent's tree and the parent's cited rows land uniquely once in the merged file -- with anything else refused to a hand list and the debt re-measured before the push
- Why: each side's digits are true on its own tree and stale on the merged one, so neither whole side answers and union alone ships 62 rows naming rows they no longer are -- the shape #451's review refused on trunk, and this entry is that refusal executed on the other side of the same merge. Option 2 was run rather than assumed: the gate refuses trunk's whole-side log at rc 1 naming 20 drifted citations, while this branch's whole-side order reads rc 0 and deletes 599 digit-folded rows of trunk's work plus three entries -- the blindness the hand-off's items 22 and 56 measure is what option 3 walks into, and the added-line census, not the gate, is what sees it. The true-in-parent test is load-bearing and was bought by two falsified landings before it shipped: without it a naive content pass moved a `H-0118` continuation onto a row of the `parse` loop (the coordinate had been stale-at-source in all three blobs, and "blob has rows there" is not truth), and it re-aimed a row whose quoted text sits at `scripts/check-decisions.py:252` "%s: %s is out of order (%s came before it); the log is a history" three rows early; with it, placements come only from a parent where the written coordinate was true, ties between parents are broken by the anchor alone, and a base-blob fallback was deleted outright because a row quoted from a pre-merge tree carries no witness. The `POINTER_DEBT` hunk keeps this branch's revision pin per this log's own `5bd5e594:factory/DECISIONS.md:14259` "and it keeps them by gaining the pin its own merge is:" -- the row's sentence is a claim about what trunk's gate answered at its head (544), and the constant the merged tree ships reads `2adea1ba:scripts/check-decisions.py:1083` "citations that owe an anchor; may", so a bare re-aim would quote a value the named row does not hold and only the checker's digit-folding would let that pass; a reader of the pin needs git, which is what the claim form means. Tie-breaks: 1 silent, no `go.mod` line and stdlib-only tools; 2 (`*bool` ambiguity) does not apply to harness prose; 3 (refuse rather than guess) is what the hand list is; 4 (fewest files) is the same two files both sides collided in; 5 reversible by one `git revert -m 1`; 6 is the blob cut the last six conflicts used. What lost. The live-openable form of the `POINTER_DEBT` citation (the pin trades today's row for sha-verifiability, by precedent); 98 unanchored pointers that no leg can place, unchanged in kind from the debt but now listed with per-entry addresses; 15 hand rows whose cited content no longer matches even its author blob -- stale at source before this merge, carried untouched, not repaired here; and the pretence that the gate can be trusted to notice a wrong side, which rc-0-on-this-side's-whole-log settles against.
- Effect: the 23 log hunks and 2 hand-off hunks resolved as the Question states -- tail union seats `H-0268`, `H-0269`, `H-0270` in id order, 263 unique ascending entries in this log; the content pass re-aimed 62 citations (49 placed from `origin/main`'s blob, 12 from `HEAD`'s, 1 by a unique anchor), kept 7 anchors true where content could not speak, and left 849 unchanged; the second pass re-aims 0 -- fixed point, not faith. Added-line census against the pre-pass union: 50 rows this log and 1 the root log changed, all digit-only (identical with digits stripped), file lengths unchanged. The gate on these bytes answers rc 0 with the debt constant unmoved at 586 and 0 refused outright, and `--self-test` answers 73 must-fail and 41 must-pass rc 0; this entry adds counted citations only in the anchored form quoted above, and the pass's own refusal list reads 85 rows mid-run and 98 against the shipped bytes -- the 13-row difference is rows this pass moved, which no later pass can re-place or improve, and every hand row ships exactly as its author blob wrote it. Damage census against both parents: 0 pointers moved true-to-false -- anchored rows are gate-verified on the merged bytes and every unanchored move landed where the author's cited rows sit uniquely. `NEXT.md` rewritten at the top for this tick with both superseded dispatch heads demoted to Records and both prune tables carried; row 59 owed is the sweep that hands the 98 to a human. No merge, no label, no reviewer ask, no issue write beyond this branch and pull request.
- Checkpoint: 8e4b6d9

## H-0272 · The third sync onto the same branch unioned 43 hunks with 97 digits re-derived by content identity, and the suite's two red legs were separated from regression by one control run in each direction on identical bytes

- Question: PR #450 (`issue-371`) reads `CONFLICTING` / `DIRTY` against `main` with every check green and `APPROVED`, head `3bb1f08`; the supervisor's own `git merge origin/main` conflicted and the dispatch asks for a deliberate resolution that keeps both intents, on a branch whose history is permanent (`allow_squash_merge` and `allow_rebase_merge` are both false here), so the sync has to be resolved forward into one merge commit and proved, never rewritten.
- Options: take one side's file whole | rebase and force-push | classify every hunk with digits and ranges folded first, union the real seams by entry id, keep the digit-only ones at the trunk side, then re-derive every `path:line` token in both logs against the MERGED files by content identity from the parent each line was authored against
- Chose: classify every hunk with digits and ranges folded first, union the real seams by entry id, keep the digit-only ones at the trunk side, then re-derive every `path:line` token in both logs against the MERGED files by content identity from the parent each line was authored against
- Why: the fork the suite's two red legs posed was adjudicated separately, by a control pair rather than by argument: same bytes, `make verify` in a bare environment and in the dispatch environment, the only difference the export. The seam itself: the classification is what makes the union auditable rather than a guess about alignment (`H-0142`'s cut, kept by `H-0145`, `H-0152`, `H-0161`): folded, 39 of the 43 hunks in the two logs were coordinate drift with both sentences intact on both sides, so no reading of intent was needed on them; the four real ones are H-0155's `- Why`, `- Effect` and its two stale-coordinate rows — where the branch's `18331-18338` range, trunk's `18968`, and the shipped `18979` all name the same predicate, `factory/selftest.sh:22057` "index_exec_problems() { # <repo> <name>... -> the names git does not" — and the tail seam, where this branch's single `H-0261` had to sit between trunk's `H-0260`-bearing entry `H-0259` and `H-0263` because `scripts/check-decisions.py:252` "%s: %s is out of order (%s came before it); the log is a history" leaves exactly one seat per id and the merged file reads 258 headings unique and ascending. The re-derivation ran to a fixed point, not to one green: pass one rewrote 97 tokens (every one into `factory/selftest.sh`, the only source file this side grew — 1290 trunk lines is what moved the branch's pointers), pass two rewrote 0, which is `H-0269`'s number-shaped acceptance re-measured here. Two classes of number were deliberately NOT re-aimed: historical pins quoted as measurements-at-a-head (`17163`, and `issue-429`'s own `21731`/`21732`), and — the finding worth the entry — `NEXT.md`'s item-28 coordinates `18010`/`18014` and `18663` were already false on `origin/main` itself: `18663` lands on `mirror_journal() { printf '%s/log/supervisor.log' "$mirror"; }` there, and `H-0243` (#368) had shipped the very repair those lines describe, so the paragraph's pointers rotted silently behind their own fix — `#375`'s ungated-digit class, caught here not by any checker but by opening the lines. The one live claim was re-aimed by its quoted sentence onto `factory/selftest.sh:23009` "the live journal produced a deadline hold of 0s" (unique in the file), the historical rows were kept as history, and the item-28 paragraph gained an update naming the shipped repair rather than a rewrite of its measurements. The two red legs were run as a falsifiable pair rather than argued: the dispatch exports `FACTORY_TICK_UNIT=conflict:450` and `FACTORY_TICK_BRANCH=issue-371` into the tick, `env | grep -c FACTORY_TICK_UNIT` answers 1, and `#449` names `a bare run journals nothing` and `control: one note can suppress the other` as legs that go red under exactly that export; with the export, `factory/selftest.sh: 860 passed, 2 failed`, the two named; with `env -u FACTORY_TICK_UNIT -u FACTORY_TICK_BRANCH`, `861 passed, 0 failed` and `make verify` rc 0 — so the merged content moves no leg and the residual class is the one `NEXT.md` carries, reproduced in both directions on identical bytes.
- Checkpoint: 77498765d3e7e6cafc34c9111826816a774f2d64
- Effect: merge commit `336a89c` onto `main` at `0a2c093`: 43 hunks (39 in `factory/DECISIONS.md`, 4 in `NEXT.md`), both logs unioned with this branch's `H-0261` seated at its id position, 97 citation tokens rewritten and a second pass moving 0, and a zero-loss census over all 11 paths either parent touched — 0 parent-added lines absent from the staged tree with digits and ranges folded — which is also what retires this tick's first false alarm: my own fold missed range-vs-single coordinate changes (`18331-18338` against `18979`), read four phantom content losses, and the refold over one token per range answered 0. `python3 scripts/check-decisions.py` on the tree with this entry reads rc 0 — 329 entries, 1027 citations, `POINTER_DEBT` 544 unchanged, 0 refused, so the three coordinates this entry mints (`18979`, `235`, `19803`) open on the tree that ships them; `bash scripts/check-next-md.sh` rc 0 on the merged tree; the allocator was asked twice, journalled `13:27:03Z DECISION-ID H-0272 unit=conflict:450 branch=issue-371 (REFRESH 52s union)` at the checkpoint and `13:38:27Z` on the merged union (REFRESH 0s), so the checkpoint's number is the union's answer, not a guess made before the merge could raise the ceiling. The `Id:`-less 7-field shape above is `H-0269`'s shipped shape mirrored, not a dropped field.
- What lost: taking either side whole, which the classification prices — for the 39 digit-only hunks a side is a no-op dressed as a verdict, and for the tail it would retire either this branch's `H-0261` or trunk's four entries; the re-aim of `NEXT.md`'s historical pins, refused on purpose — a number quoted as a measurement-at-a-head is evidence, and this entry cites its own journal timestamps rather than trusting a checkpoint title; and the tick-env legs stay red under `#449` — this unit proved the cause is the export, not the tree, and repaired nothing it does not own.

## H-0273 · The park-release paragraph says a park "wrote nothing but the label" while an escalation writes twice, and one net line into that page moves all 56 openable pointers into it -- so the reviewer's clause shipped inside the paragraph's own 11 lines
- Question: PR #354's round-2 review (2026-11-14T11:31:29Z, filed non-blocking, kept as #373) reads the guide's release paragraph against the `parked)` arm and finds them naming different objects: the page says a park wrote nothing but the label, the arm says the ask lives on the issue in the comment AND the label (`factory/factory.sh:2561` "the ask lives on the issue, in"). An escalation does write twice -- comment, label, stop -- and `is_parked()` (`factory/triage.sh:865` "is_parked() { # is_parked <issue>", whose jq tests the label map and nothing else) reads exactly one of the two, so the page never said which write stops the queue and which one a person answers, and "a park wrote nothing but the label" reads as an instruction that answering the comment does something. Why was the clause not typed in the pass the reviewer asked for it, and what is the smallest change that adds it without moving a single logged pointer?
- Options: insert the clause as net lines and repair every citation into the page that shifts -- 27 anchored rows the gate will name, 29 bare ones it cannot see | fit the clause inside the release paragraph's existing 11 lines, re-wrapping and compressing that paragraph so the page's line count does not move and no pointer shifts | answer the reviewer in the `parked)` arm comment only, leaving the guide's sentence standing
- Chose: fit the clause inside the release paragraph's existing 11 lines, re-wrapping and compressing that paragraph so the page's line count does not move and no pointer shifts
- Why: three parts: the finding, the price of the obvious repair, and what neutrality cost. THE FINDING. The queue's whole park behaviour keys off one write: `is_parked()` (`factory/triage.sh:865` "is_parked() { # is_parked <issue>") is a jq test of the label map, and `factory/factory.sh:2561` "the ask lives on the issue, in" names both writes because the arm knows the escalation made two. A reader deciding whether to release needs exactly the half the page omitted: the label is what the machine reads and what releases the row; the comment is durable for the human and is what the next dispatched tick will read as the answer. The clause now sits at `docs/factory.md:138` "reads only one of an escalation's two writes", in the reviewer's own construction, and the sentence it replaces is quoted at `docs/factory.md:137` "Nothing is reopened and no marker is cleared, but the queue". THE PRICE. `python3 scripts/check-decisions.py --citations docs/factory.md` on base `0a2c093` lists 59 rows into the page: 27 anchored -- every one of them citing line 658 or later -- 3 revision-pinned and exempt, and 29 bare. All 56 openable rows aim at line 204 or later -- the paragraph ends at 128 -- so a net line inserted inside it moves every one: the gate reddens 27 times over rows belonging to twenty other units' entries, and the 29 bare ones -- the exact class #318 exists for, "a citation with no anchor moves silently" -- move with no refusal at all. Option one therefore manufactures 29 fresh silent pointers to deliver one clause, and tie-break 4 (fewest files and rows) separates the same way: it edits eight other units' entries, this one edits a single paragraph. What the commit found while measuring THE PRICE: `H-0169`'s docs pointer (`factory/DECISIONS/H-0169.md:3` "the coordinates here are the merged tree's, not") was already dead in the base -- `git show 0a2c093:docs/factory.md` puts its quoted fragment on line 204, not the cited 205 -- a bare pointer drifted one row with the gate blind, exactly the shape this ticket exists to stop. It is re-aimed and anchored at `docs/factory.md:220` "lists only *outstanding* requests, so it cannot distinguish"; that is one of `H-0169`'s bare rows and the hand-off's item 42 says take them first -- the rest of its bare rows point at the scripts, stay bare, and belong to the instrument item 55 owes, not to this ticket. THE RATCHET. An anchored row is not free either: measured 543 against recorded 544 falls, and the ledger refuses a fall that is not recorded -- an unlowered number is "a ratchet with the pawl filed off". So the constant ships at 543, and the fall is what forced this entry's only edit to another unit's bytes: `H-0264`'s Effect quotes the constant line itself (`factory/DECISIONS.md:1120` "unchanged, main's 546 having measured pre-merge bytes this"), and the ledger names the cure for exactly that -- re-pin the row to the revision whose bytes the quote measured. The pin is `0a2c093:scripts/check-decisions.py:770`, verified openable at that revision, where line 770 holds the quoted byte; a pin states which tree it measured, where re-dating the quote would fake a tree that never existed (H-0176 and H-0177 pinned their own log's rows the same way after merges). Census after: exempt 71 -> 72, refused 0, debt 543 held against 543. THE COST. Neutrality was paid in compression, four phrases: "it belongs in the guide" became "it belongs here", "the same choice the `delivered)` arm defends for itself" became the arm's own choice, and "for as long as it sits" and "rather than making anyone guess it" were dropped because the clauses that remain already carry their claims -- the label is the only release and prints `PARKED` on every pass, the row carries the name it read. No claim H-0175's paragraph made was dropped, and the reviewer's clause is the only net addition. `H-0175`'s own Effect prose quotes the retired sentence as what its commit shipped -- true of the tree it shipped, left untouched, because prose without a coordinate is history; the page a reader opens now says the corrected thing. The `esc_one_home` rule binds the new sentence too: the page spells no label name at a write position (`factory/selftest.sh:11155` "the name is spelled once, and that once is common.sh"), the same avoidance H-0175 made when it added this paragraph.
- Checkpoint: a1b1b96742bbd12ab1eaa7a3ee9b51c92e453493
- Effect: three files, none a code path. `docs/factory.md`: the release paragraph rewritten inside its own eleven lines -- 2696 lines before and after, so every logged pointer into the page keeps its row -- and the page still names no label at a write position. `factory/DECISIONS.md`: four in-place edits to other units' rows (the H-0169 docs pointer re-aimed to 204 and anchored; the H-0264 constant quote revision-pinned; the two H-0252 pointers at the NEXT.md fragment re-aimed 262 -> 302 and 366 -> 406 because this hand-off's head moved the file they sit in), this entry, and a log whose line count moves only by this entry's six lines. `scripts/check-decisions.py`: the constant to 543 and its ledger comment extended in place, 2271 lines unchanged. Measured on the exact bytes this commit ships: `python3 scripts/check-decisions.py` answers 328 entries, 1032 citations, 543 owing an anchor, 0 refused, exit 0; the `--citations docs/factory.md` census still lists 59 rows into the page and `H-0169`'s row now reads `anchored`; the full-census exempt list grew 71 -> 72, the pin this entry added; `bash scripts/check-next-md.sh` answers OK, and `make verify` passes -- both quoted, with their raw tails, in the pull-request body per #1180. What the queue does is unchanged in every byte: the triage arm already read only the label map; what changed is what the page tells a person who decides whether to release, and two log rows that now open on the sentences they quote.
## H-0274 · The ratchet's pawl only stops the debt rising and nothing obliged it to fall, and the one class of unanchored pointer that rots by construction is the one that asserts a line in the gated tree: #374's current-state refusal, measured before it was cut

- Question: #374 measured `H-0139`'s correction bullet — the sentence the record offers as *where to look* — false in 2 of its 4 coordinates at the head that shipped the anchor rule, with `make verify` green over all four; the issue's options are (1) a decay term on `POINTER_DEBT`, (2) anchor-and-refuse the current-state claim class, (3) a `--since <sha>` moved-rows report, (4) status quo. This unit holds `H-0274`, re-read against the post-`#451` union at 0s REFRESH.
- Options: (a) `LC_ALL=C grep -q '[^[:space:]]'`: cures the five, opens a sixth in the opposite direction (exotic whitespace becomes content, which is the bug the arm exists to catch), and keeps item 2's folded failure | (b) the whole-value expansion restored: correct verdict, 162 s, refused | (c) the matcher `[[ $clean != *[![:space:]]* ]]`, #372's proposed repair and verified on this box: it IS the replaced matcher, agrees with the expansion on all seven measured shapes, has no failure mode, and costs 0.002 s against the expansion's 15.8-17.3 s on the dense fixture | (d) rewrite the whole function's byte handling: refused, beyond what any requirement asked
- Chose: (c) the matcher `[[ $clean != *[![:space:]]* ]]`, #372's proposed repair and verified on this box: it IS the replaced matcher, agrees with the expansion on all seven measured shapes, has no failure mode, and costs 0.002 s against the expansion's 15.8-17.3 s on the dense fixture
- Why: the issue's own tie-breaks pick 2 over the rest — refuse-rather-than-proceed prefers 1 or 2, fewest-files prefers 2 — and the matcher shipped adjacency-pinned after the row-wide verb regex was measured mis-sorting. (1) turns every unrelated unit into a log editor of rows it did not author, which is a merge collision in the file every branch touches; (3) is what `gate_reads_no_refs` in `factory/selftest.sh` refuses for this gate — a verdict that differs between a head and a merge preview reads as flakiness; (4) is measured, not asserted. The mis-sort cost option 2 warns about was measured before shipping, not after: a verb matched anywhere on the row's line refused 14 true sentences — 12 rows of the revision-qualified "`2adea1ba:manifest.py:507` at `d7a5149`" family, where the preposition attaches the read to a named head and not to the gated tree, and rows carrying the quoted phrase "carrying … now reading a census" — so the shipped matcher reads only the text touching the opening backtick, forward, reversed, or wrapped onto the next physical line, every verb group carries a word boundary after the shipped matcher's first live sentence refused this entry's own “one bare at” — “bare at” contains “are at” and “this at” contains “is at” — and `--self-test` pins four controls must-not-be-refused (the distant-verb carry, the revision-qualified `at`, the are-inside predicate, and the substring boundary) beside the legs that pin the class from the firing side.
- Checkpoint: 0a93b5c
- Effect: `2adea1ba:scripts/check-decisions.py:1531` "def classify(found, read):" now sorts into five buckets with the fifth listed at `2adea1ba:scripts/check-decisions.py:2078` "current-state citations (#374): sentence says the text IS there today (%d):"; the live logs held 15 such citations across 13 rows (29 under the broader first matcher, both censuses on the untouched log) and all 15 read past-tense with their date after this commit — a past coordinate keeps its claim true forever and rejoins the counted debt. One past aim of this pass's own rewording was then measured false — the re-aimed 405 landed on a line carrying other text — and it is deleted rather than re-aimed again without a measurement, which pays the ratchet down for the first time: 544 to 542, `POINTER_DEBT` lowered in this same commit. Fifteen in-place rewordings moved no line, so every pointer into the logs stayed put; 20 drifted *numbers* were re-pointed in this commit (12 into `scripts/check-decisions.py`, 11 of them left stale by the checkpoint's own base and one bare log coordinate on line 3113 of this file, and 8 into `docs/factory.md` that this unit's own paragraph moved), three of them re-measured twice more as the shipped diff itself grew, because a pointer this commit moves is this commit's debt. The class is taught where the gate teaches: `docs/factory.md:2630` "**A sentence that says a line IS there today is itself a pointer, and it rots the same way.**" and the skill's citation paragraph. The four `H-0139` coordinates now read past-tense; one of them was checked true again at this head and anchored while the other three were not, so the bullet's two skill-file numbers stay as historical coordinates rather than get a fresh aim this pass had no measurement for — the escalation instruction itself is `AGENTS.md:51` "only place that name is written), write the entry with", and the `#856` bullet is `.opencode/skills/factory/SKILL.md:613` "A new third-party dependency, ever, without escalating first (#856)"; `make verify` runs green on a clean environment, self-test 78 fail-cases and 43 pass-cases (39 before the four controls).
- What lost: (1)'s guaranteed decay — the debt stays a ceiling that may only fall *on purpose* — the 542 rows pay only when a unit touches their sentence, and this commit's two paid rows are exactly what forced attention buys; (3)'s moved-rows report; and row-wide verb matching, which a reader of the marker list alone would consider more thorough — measured at 14 refused true sentences against the corpus, it is the thoroughness this gate cannot afford because a refusal that lands on true prose is the failure mode that gets a gate retired. The class also stays a prose heuristic: a current-state claim phrased outside the marker set is debt, not refusal, and the marker list is pinned in the shipped regexes rather than inferred at run time.

## H-0275 · #375's three "at this head" census figures stood false a second time while #444 re-pinned their siblings: the page stops copying readings the gate itself prints, having been caught holding two contradictory copies of one figure — 539 and 535 — on a tree where `--citations` answers 586

- Question: `9f7a8d8:docs/factory.md:1906` "hold 565 backticked `path:line` citations" and its three siblings — 1962 "539 of those citations", 1966 "`ratchets on: 535`", 1983 "the 539 unanchored pointers" — state nine corpus figures, and the page's own rule (`9f7a8d8:docs/factory.md:1907` "the closing line of `python3 scripts/check-decisions.py` is the only figure to trust") makes every prose copy of a printed reading a standing re-measure obligation. #444 re-measured and revision-pinned the past-EOF composition and the bare-row census before this branch could, but the three blocks #375 named survived the merge false: the opening sentence reads 565 citations with "at this head it reads 539 owing an anchor, 15 carrying one and 11 naming the revision they were read at" while the pre-entry gate on this tree answered 1091 read / 586 owing / 421 anchored / 84 revision-named, a census this entry's two sha-pinned citations move by two on the read and revision-named counts and not at all on the debt; the ratchet paragraph says "539 of those citations predate this rule" and four lines below it "re-measured at this head: `--citations` answers `debt this gate ratchets on: 535`" while the constant that same sentence names reads 586 in the script it cites; and the past-EOF paragraph opens "the 539 unanchored pointers". The issue prices option 1 (delete every figure not printed by a command) and option 2 (date the figures, drop "at this head") as both admissible once a unit picks. Which ships?
- Options: option 1 — replace each prose copy of a printed reading with the pointer to it, so the page carries no figure the gate prints: the closing line reads how many were read and how many owe, `--citations` names the exempt classes and ends with the debt, and a sentence says the copies are what rotted, quoting #375 | option 2 — re-measure all four figures at this head and pin each to a sha, #444's convention applied forward | option 3 — a leg that extracts `N`-against-`--citations` claims from the page and re-derives them | option 4 — status quo
- Chose: option 1 — replace each prose copy of a printed reading with the pointer to it, so the page carries no figure the gate prints: the closing line reads how many were read and how many owe, `--citations` names the exempt classes and ends with the debt, and a sentence says the copies are what rotted, quoting #375
- Why: tie-breaks 4 and 5 favor 1 and 2 alike (the issue says so); tie-break 6 separates them. The section's own load-bearing sentence is that the closing line is the only figure to trust, and #444 measured what option 2 costs for a figure that is printed: six entries (H-0253, H-0254, H-0255, H-0258, H-0270, H-0271) and two review-blocking rounds spent re-pinning numbers a command prints, because a true copy is still a copy and the next merge moves the corpus under it — the exact drift the section exists to stop, one level up. Option 2 is right for what no command prints, and this branch used it there before this unit began (the 312/137/175 census pinned to `e66dc85d`, the past-EOF composition pinned to the head that ships the sentence rule); applying it to printed figures re-signs the treadmill every merge. Option 3 the issue refuses as a parser for prose numbers that must decide which claims are current — the six-entry saga is its specimen. Option 4 measured itself: one paragraph holding 539 and 535 for a number answering 586, the second copy inside a sentence that orders the reader to trust the command over the page. Reversible by one `git revert`; no constant, mechanism or pinned figure is touched. What lost: the page no longer states any current corpus size — sizing the debt now costs the reader one command, which is the dryness the issue priced and accepted; option 2's completeness; and the ratchet paragraph's disclosure of the old 535-to-539 raise, retired with the number it counted (the class it disclosed — pointers #367's extension rule made countable — keeps its paragraph).
- Effect: `docs/factory.md` 9 lines, +9/−9, 2706 before and after, so every coordinate aimed at the page keeps its ground — the eleven anchored pointers into it all still land, re-run not assumed, and the whole gate reads green on these bytes; the section now states in words that readings are never to be copied into prose and names #375 as the measurement behind it. The hand-off insert moved `H-0252`'s two `NEXT.md` pointers 59 lines down; the same commit re-aims them (330→389, 434→493, each destination opened and matched to the anchor before the edit), which is the repair the moved-coordinate rule prescribes rather than a silent extra. This entry adds no counted citation: the retired sentences are quoted only through their own revision pins, and every `path:line` it writes carries a sha prefix, exempt from the anchor by the same clause the page documents. The one present-tense figure left in the section, "175 rows of these logs are that shape", stays as #444 shipped it — pinned to `e66dc85d`, and #444's own H-0270 already discloses the count at its head as 178; re-pinning it here is the treadmill this entry retires, and the re-derive block under the section prints the command that reads the live numbers.
- Checkpoint: 942396e

## H-0276 · The second sync onto this branch met four hunks — three digit folds and one tail — and re-aimed sixteen moved pointers, fourteen of them by the merged tree's own gate and twelve of those by the uniform +11 this branch's delivered fix imposes

- Question: PR #450 (`issue-371`) reads `CONFLICTING` / `DIRTY` against `main` at `956f8fc` with every check green and `APPROVED`, head `45a76ca`; the supervisor's `git merge origin/main` conflicted and the dispatch asks for a deliberate resolution that keeps both intents on a branch whose history is permanent (both squash and rebase merge are off here), so the sync resolves forward into one merge commit and is proved, never rewritten. `git merge-tree` counted the damage before anything was touched: one file, `factory/DECISIONS.md`, four hunks. Which rule resolves them: one side's file whole, union alone with the digits as the diff left them, per-hunk hand adjudication before any measurement, or fold-first classification with the merged tree's own gate as the adjudicator?
- Options: take either side whole | union the tail only and ship the digits as merged | classify with digits folded first, take the trunk side of the three folds as an alignment (not a verdict) and union the tail by entry id, then re-aim every `path:line` the gate refuses onto the line the gate itself names, digits only, after asserting each anchor sits on that line in the merged files | escalated: fourteen pointers across five entries' rows is a hand list a reviewer should weigh
- Chose: classify with digits folded first, take the trunk side of the three folds as an alignment (not a verdict) and union the tail by entry id, then re-aim every `path:line` the gate refuses onto the line the gate itself names, digits only, after asserting each anchor sits on that line in the merged files
- Why: the fold was asserted by the splice, not argued — each of the three digit hunks is byte-identical to its counterpart with digits stripped, or the script dies — so the only content question in the file is the tail, where this branch's `H-0272` seats above trunk's `H-0270`/`H-0271` because `scripts/check-decisions.py:252` "%s: %s is out of order (%s came before it); the log is a history" leaves exactly one seat per id. The trunk side of the folds is a choice of alignment only because the digits were never going to survive unverified: the merged tree is the ground, and the gate is its surveyor. It named fourteen anchored pointers pointing at text that was not there, and named the line each anchor actually sits on — a repair that follows the gate's own words is the capability `H-0168` refused option 5 for lacking, and the same pointer/claim rule as `H-0175`: these fourteen are pointers, their anchor text travelled, the merge that moved the ground owns the digits. Twelve moved by exactly +11, and the census says why rather than leaving it folklore: `git diff --name-only 0a2c093 origin/main` shows `main` never touched `factory/selftest.sh` since the base, so the merged copy is this branch's, and this branch's delivered fix is eleven lines — every `selftest.sh` row below them, trunk's and this log's alike, sits +11 in the tree this PR delivers. One moved 235→236 because `main`'s scanner grew one line above the refusal this log quotes. One is the case worth the paragraph: a tail entry's `Why:` cites this log's own row by number, the anchor text now sits on two rows — the cited row and the citing row quoting it — and the union moved both; re-seating onto the cited row is what the pointer's sentence asks a reader to open, while the quoting row only happens to contain the words. Escalation (option 4) is refused by tie-break 3 inverted: the gate did not leave a hand list — it named every line, so nothing here is a guess — and a unit that escalated a machine-answered question would be asking a human to do `grep`. Tie-breaks, in order: 1 silent, no `go.mod` line; 2 (`*bool`) does not apply to harness prose; 3 decides option 1 — taking either side whole deletes the other side's entries; 4 (fewest files) is this choice: one file conflicted, one file got the fourteen digits, and `NEXT.md`/`DECISIONS.md`/`docs/factory.md`/`scripts/check-decisions.py` auto-merged; 5 reversible by one `git revert -m 1`; 6 (convention) is the blob cut the last six conflicts used, now with the gate naming the lines so the cut carries no hand-aimed digit.
- Checkpoint: 09d16154709536db856d51399eb1de1ae2ffba52
- Effect: the merge commit carrying this entry, over 4 hunks — 3 digit folds (`H-0168`'s and `H-0177`'s `Why:` rows and `H-0234`'s `Effect:` row, trunk side, digits re-verified) and 1 tail union; sixteen pointers re-aimed digits-only: fourteen named by the gate on the merged log — twelve `selftest.sh` at +11 (18968→18979 in `H-0168`, 15101→15112 in `H-0177`, eight rows of `H-0234`, two of `H-0268`), one `check-decisions.py` 235→236 in `H-0272`'s own row, and the self-citation re-seated onto `783666b7:factory/DECISIONS.md:14259` "and it keeps them by gaining the pin its own merge is:" rather than the row quoting it at 14287 — plus two `NEXT.md` rows the hand-off rewrite itself moved (+19 again, 330→349 and 434→453 in `H-0252`, each anchor asserted to sit once at the named line before the digit was written). Zero-loss census before the push, digits and ranges folded: 0 parent-added lines absent from the merged tree across all six paths either parent touched since the base; both logs unique and ascending (266 `H-`, 71 `D-`); markers 0. `python3 scripts/check-decisions.py` on the tree shipping this entry: rc 0, 337 entries across 2 log(s), 1100 citations read, 586 owing an anchor — unmoved, so the ratchet judged, not suspended — and 0 refused; before this entry the same command read 336/1097 with the fourteen refusals above; this entry mints exactly three anchored citations (the order rule, `factory/selftest.sh:22057` "the names git does not hold at 100755" for the `git add`-before-suite order `H-0155` first measured, and the re-seated self-citation) and no unanchored debt. `bash scripts/check-next-md.sh` rc 0 on the hand-off this commit ships. The allocator was asked before the checkpoint (`H-0276`, `REFRESH 39s union`, no `PENDING`) and journalled both reads; its id appears in `NEXT.md`'s heading and in this heading's log. `make verify`'s verdict and the post-push review read are quoted in the pull-request body (#1180: an `Effect:` written before the gate runs is a prophecy).
- What lost: the digits of either parent ship nowhere whole — twelve of the re-aimed pointers are true on the tree this PR delivers and false on `main` at `956f8fc`, the standing two-tree price `H-0168` and `H-0271` each paid, and the next sync from a moved `main` may re-pay it; the self-citation still names an anchor the grep finds twice, so its uniqueness rests on the row number, which is what makes re-seating it to the cited row the whole repair available; the tail union buys its order from the gate, so a future trunk that re-quotes these ids at its own numbers will meet this same four-shape collision on any open branch — the cure (#381's mechanical union) stays unbuilt and this is the seventh recorded collision tick on it.

## H-0278 · The allocator's union answered `H-0277` at 0s after a full fetch while the supervisor's own journal had issued that id 19 minutes earlier to a sibling and nothing landed -- does the unit honour the union or yield to the journalled claim?

- Question: This conflict tick's first allocation answered `H-0277` at 16:28:53Z and journalled it against `conflict:452`. The re-read required before the entry commit answered the same id, `REFRESH 0s`, after a full-prune fetch -- and a per-ref, per-worktree scan this clone can run found `## H-0277` in no entry anywhere. The supervisor journal, however, carries the 16:09:10Z line issuing `H-0277` to `unit=conflict:450 branch=issue-371` (that branch's tip 8fd5831 is a merge of main landed 16:0x and its log tops out at `H-0276` -- answered, not landed). The allocator's own guard cannot see this: `PENDING` fires only when the file being written raises the ceiling, and the union is entries-on-refs only, so an id journalled and unlanded raises no note on a fresh read. Honour the union and write `H-0277`, yield to the journalled claim and write `H-0278`, or halt on a tool that disagrees with its own journal?
- Options: honour `H-0277` -- the refs are the only machine-checkable authority, `REFRESH 0s` on a full fetch is exactly the freshness the tool asks for, and a journal line whose tick died is a corpse, so yielding to corpses poisons ids forever | yield to `H-0278` -- a journalled id is treated as claimed by the tick answered first; the digit it vacates stays the union's answer for the next asker, so yielding defers a digit rather than burning one | halt -- two allocator surfaces disagreeing with no written precedence is a tool defect, and a unit papering over it with a free digit hides it from the queue
- Chose: yield to `H-0278` -- a journalled id is treated as claimed by the tick answered first; the digit it vacates stays the union's answer for the next asker, so yielding defers a digit rather than burning one
- Why: the yield was chosen together with surfacing, not papering over: the gap goes into the hand-off owed section and the pull-request body, and the yield only buys the merge's safety while it is not yet adjudicated. honouring ships a conditional defect. If the sibling's tick is alive -- its merge commit landed at 16:0x, the journal line was 19 minutes old at the re-read, and its next log write would be an entry commit -- `H-0277` lands twice, and the duplicate-id rule refuses one of the two logs exactly when the later PR's base sync runs: the loss is not a number, it is a delivery blocked mid-queue over a digit nobody valued. If the sibling died, honouring is harmless -- but yielding is harmless in *both* worlds and costs one deferred digit, and that asymmetry is the whole decision. The corpse worry -- every dead tick poisons its id if journal lines outrank refs -- is the reason the journal needs an abandoned line (owed row 3(b)), not a reason to take an id a live claim may hold. The precedent is this log's own `H-0169` (`factory/DECISIONS/H-0169.md:3` "this branch's own history: `7f3edbd`'s subject still reads"), which yields an id it had already been allocated because an entry that has merged cannot move and an unmerged one can; neither entry is merged here, so what moves is the answering order and the rule reads the same way. What yielding cannot do is retire this tick's own two `H-0277` journal rows (16:28:53Z, 16:31Z): the journal has no abandoned line and the end-of-tick comparison reads journalled ids against landed headings, never the reverse, so a journalled-unlanded row can mean a dead tick or a live tick yielding -- and the journal cannot tell them apart. That is the tool defect owed 3(b) names. Halting was refused because the queue needs this base sync, the yield is safe under both worlds, and a unit that stalls delivery to adjudicate a harness gap has made the defect more expensive, not visible: visible it is, in owed 3(b) and the pull-request body. The checkpoint's own subject names `H-0277`, the id the allocator printed when that commit was cut: amending the message would rewrite the parent chain of a merge in flight, which is not done here even to a local commit, and `H-0169` left the same footprint (`7f3edbd`'s subject line, quoted in its own entry) and named it there; this paragraph is why a history reader finds the two numbers are one decision.
- Checkpoint: 4b432f5
- Effect: this entry, the `NEXT.md` head and its owed row 3, and the merge commit carrying this entry -- the base sync of `origin/main` at 956f8fc into `issue-373` (three conflicted files, resolved in the merge commit above per `H-0271`'s method). Measured on these exact bytes: the gate answers 335 entries, 1102 citations, 585 owing an anchor, 0 refused, rc 0, debt constant 585 -- the 586->585 fall is the `H-0169` docs row whose anchor payment this union merged, by the multiset diff recorded on the constant's own line; the bare-row drift census compares all 585 open rows line-for-line against the tree each author shipped -- 0 drifted by this merge, 0 new, and 9 rows past EOF in both authors identically, pre-existing and untouched; four coordinates re-aimed by content identity (two `H-0252` anchors in `NEXT.md`, this log's `H-0273` self-row, and `H-0271`'s constant citation revision-pinned to 956f8fc where the line it quotes is true); `bash scripts/check-next-md.sh` answers OK; `make verify` answers green with 0 FAIL under `env -u FACTORY_TICK_UNIT -u FACTORY_LOG` and 2 FAIL with those two names exported -- owed row 3(a), both tails in the pull-request body. The journal now holds two `H-0277` rows this branch will never land and one `H-0278` row it ships; no merge, no label, no reviewer ask, no issue write.

## H-0279 · This branch's base sync met trunk's two scanner rewrites at the same seam #374's own matcher lived in: the scan body went trunk-whole with the current-state rule grafted back, 27 moved pointers re-aimed by the gate's named line, and the two rows main had re-quoted into the present tense were the first #374 refusals this repository shipped against its own merge

- Question: PR #435 (`issue-374`) carried the #374 current-state refusal; `origin/main` at `c0de3a4` had since merged #444's #365 sentence-boundary rewrite and #369's wrapped-anchor rework *into the same `scan_citations` body* the new matcher was inserted into, plus the H-0276 sync's log union. Three files conflicted: 14 hunks in `factory/DECISIONS.md` (12 where the sides differ only in digits each tree re-quoted, 1 the `POINTER_DEBT` `Effect:` row `H-0271` had already adjudicated once, 1 the tail junction seating this branch's `H-0274`), 1 hunk in `docs/factory.md`'s shape table, and 1 in `scripts/check-decisions.py` -- the scanner itself. Which resolution rule ships: take a side for the scanner, graft the branch rule onto trunk's body, union both table rows, past-tense or anchor the rows trunk had re-quoted into the present, and lower or hold the ratchet constant?
- Options: take trunk's scanner whole and re-home #374's matcher on a later branch, one table row chosen by preference, the two present-tense rows anchored with a fresh aim this pass has no measurement for, the constant held at 586 | take this branch's scanner whole and lose trunk's boundary and wrapped bucket, keeping the branch's table row and the old loop's shape, constant held | graft the matcher onto trunk's body, since trunk's rewrite is the ground both rule families now read; both table rows; the two present-tense rows past-tensed with the date they were read, keeping their measured numbers; the constant lowered to the number the shipped bytes re-derive, beside this entry
- Chose: graft the matcher onto trunk's body, since trunk's rewrite is the ground both rule families now read; both table rows; the two present-tense rows past-tensed with the date they were read, keeping their measured numbers; the constant lowered to the number the shipped bytes re-derive, beside this entry
- Why: trunk's body is the ground -- it re-derives shared behavior the branch's older loop no longer contains, and the graft is one insertion: the adjacency reads re-expressed on trunk's loop variables (`rest`, `line_start`) where the branch had written them on `line`, the `now` key landing beside trunk's `near`/`wrapped` in the result dict, its shape pinned by the must-fail legs the union runs. `--self-test` answers 78 must-fail and 47 must-pass rc 0 on these bytes -- 78/43 was the branch's set, 73/41 trunk's, and the union is the proof both rule families fire on one body. The table rows state two different classes (#365's inheritance boundary, #374's current-state refusal), so the union is not a coin flip; the paragraph that teaches the class at `docs/factory.md:2630` "**A sentence that says a line IS there today is itself a pointer, and it rots the same way.**" was auto-merged and needed no adjudication. The `Effect:`-row hunk keeps trunk's revision-pinned `30aa557:scripts/check-decisions.py:595` form by `H-0271`'s own precedent -- the branch's bare re-aim quoted `POINTER_DEBT = 542` inside a sentence whose claim was what the constant read when measured, so the bare form states a value the named row does not hold. The two present-tense rows -- `H-0139`'s bullet and `H-0146`'s sentence, whose aims the past-tensing left as measured coordinates of 17 Nov -- entered the refused class only because trunk re-aimed them after this branch cut; the gate's own offered repair is the past tense with the date, which keeps both numbers and joins the counted debt -- the first rows #374 refused were two rows of this repository's own oldest entry. And the misdiagnosis is disclosed: the census's two "absent" readings were artifacts -- a fold that strips leading whitespace reported `factory/selftest.sh:14507` "claim_leg 'an unreadable tree says UNKNOWN'" lost when the line stands there tab-indented, and a key pair split across two dict lines read as absent when it was kept with `now` added -- while my own greps for invented names (`NOW_WORDS`, `results.append`) "proved" a loss that never existed. A grep against an assumed name is not a census of a file; the Counter census and the gate are. Tie-breaks: 1 silent, no `go.mod` line; 2 (`*bool`) not applicable -- no config semantic moved.
- Checkpoint: fdc0417
- Effect: the merge commit carrying this entry over the three conflicts as the Chose states. Added-line census (digits and ranges folded, `Counter` multiset diff against the merge base) over all six paths either parent touched: 0 parent-added lines absent from the merged tree except the three disclosed above -- the superseded `Effect:`-row rewrite, and the 11 `NEXT.md` rows this file's own contract prunes to `git show 243ec7b:NEXT.md`. Both logs unique and ascending after the tail union: 268 `## H-` headings, `H-0274` seated between `H-0272` and `H-0276` -- a gap-seat, legal because the allocator journals ids it assigns to siblings this clone cannot see. The gate then refused 29: 27 anchored drifts re-aimed onto the line each refusal named (main's growth moved this branch's rows at +61, +99, +123, +176; `H-0237`'s and `H-0268`'s shared `2adea1ba:scripts/check-decisions.py:1277` "for naming two files, both of them the one file" collapses a 4-line range onto the single line the quote now sits on), and the triple-cited `docs/factory.md:3014` "printed because the block's worst answer is a quiet one" adjudicated by context -- its other candidate, 2709, is `H-0272` quoting that sentence, not the precondition the three carriers aim at. Debt re-derived on the shipped bytes: 584 (582 open before this pass, +2 from the past-tensed rows; the 27 re-aims moved no debt because they were anchored throughout), `POINTER_DEBT` lowered 586 to 584 in this same commit at `2adea1ba:scripts/check-decisions.py:1083` "citations that owe an anchor; may only fall", the audit sentence appended; this entry's own coordinates are every one anchored to live text it measured, so it adds no counted debt. `python3 scripts/check-decisions.py` rc 0 and `--self-test` 78/47 rc 0 on these bytes; the `make verify` and `check-mutations` verdicts ship in the pull-request body from the runs on the commit. `NEXT.md` rewritten at the top for this tick, both superseded dispatch heads demoted to Records, the prune itemised. No merge, no label, no reviewer ask, no issue write beyond this branch and pull request.
- What lost: the branch's bare-pointer rewrite of the `H-0257` `Effect:` row, retired by `H-0271`'s precedent rather than this pass's preference -- a claim about what a named head read must quote that head's bytes; taking either scanner side whole, which the case-matrix prices (each side's legs refuse the other's rule family); present-tense survival for the two rows trunk re-quoted -- they are debt now, and they will rejoin the counted number forever as past coordinates do; and one turn to a misdiagnosis of my own making, disclosed above because a sync that reports its false leads is a sync the next reader can trust more, not less. The ratchet fell 2 rows because two rows were forced to honesty -- #374's title thesis, measured on the merge that tested it.

## H-0280 · PR #452's fourth base sync met the seam-row question with the revision pin on the table: `c0de3a4` lands #450's two entries as three hunks and the merged scanner reads its own constant at 585, so does the union pick a side for `H-0271`'s seam rows, or open the line each side quotes and let the merged tree answer row by row?

- Question: #452 (`issue-373`) reads `OPEN`, `mergeable` `CONFLICTING`, `mergeStateStatus` `DIRTY`, head `ab00909` matching this checkout, all five checks `COMPLETED`/`SUCCESS` — read raw, one field-set per call, and both type reads naming the pull before anything was written, because a bare number read is not a type test. `reviewDecision` was read TWICE and the answers differ: the opening read, taken before the checkpoint, answered the empty string (`{"reviewDecision":""}` at head `ab00909`) and the re-read 8 min 19 s after that checkpoint, at `17:51:36Z`, answers **`APPROVED`** on that same head. The remote head never moved all session, so nothing in this ticket produced the verdict — an approval landed while the merge was in flight. That is the whole reason the hand-off head ends by telling the next reader to re-read: a state line written at the top of a conflict tick is a claim about a clock, and shipping the first read would have recorded "no verdict standing" over a pull request that had one, which is the mistake this repository's memory already documents twice. The later read ships: an approval stands at the head this push replaces, so the re-review ask is owed the moment it lands (the row flips `DISMISSED` on a base-sync push, measured as a class on #269), and the poke owns the ask. `origin/main` is `c0de3a4` — #450, carrying `H-0272` and `H-0276` — agreed by `git ls-remote origin HEAD` and by the fetched ref, after one `git fetch --prune origin` died at SSH-22 with a connect timeout and the identical retry succeeded (#417's shape, so a refused fetch in a conflict tick is a retry candidate and never a verdict). `git merge-tree --write-tree` counted the damage before anything was touched: two files, three hunks — this log's tail junction, one coordinate pair inside `H-0252`'s `Follow-up:` row, and the hand-off's head. The junction carries the fork. Its four seam rows are `H-0271`'s `Why:`, `Effect:` and `Checkpoint:`, and both parents wrote the same rows with different digits; three of the four are digit-fold equal, so a scanner that folds digits calls them the same sentence. The fourth is not a digit. Ours quotes the pointer-scan constant with a revision on the coordinate — `c855b11:scripts/check-decisions.py:771` "POINTER_DEBT = 586" — which the checker classes as revision-qualified, exempts from the anchor rule, and so cannot refuse. Theirs writes the same coordinate with no revision on it, which is exactly the shape the anchor rule judges, and quotes 586 at a line the merged tree reads 585 — this branch's own `H-0277` landed the payment #451 then merged, and the union inherits the smaller number. So one side's seam row is a sentence about a commit and the other's is a false sentence about this tree, and the merge is the event that tells them apart. A second fork sits in the same hunk: two self-citations whose quoted anchor now matches three rows in the merged log — the cited row, this entry's own row, and `H-0276`'s row that quotes the cited row — so "the line moved" does not say where the number goes.
- Options: take one side's file whole | rebase onto `main` and force-push | union by entry id and take the seam rows from the side that owns the checkpoint, as one rule for the whole block | union by entry id, every seam row adjudicated on the merged tree per citation by opening the line each side quotes, and deferring where nothing separates them
- Chose: union by entry id, every seam row adjudicated on the merged tree per citation by opening the line each side quotes, and deferring where nothing separates them
- Why: concretely, concretely, entries in id order (`H-0272`, `H-0273`, `H-0276`, `H-0278`); `H-0271`'s three seam rows from ours, because the merged constant honours the pinned form and the bare form is false on this tree; the `H-0252` coordinate pair deferred rather than adjudicated, because it points into the hand-off and the head that moves that file had not been written yet; the two self-citations re-seated onto the row each one cites.. Then three parts. (1) A citation is judged against the tree being gated — the scanner reads no refs, which `factory/selftest.sh` pins as its own leg — so "whose seam sentence is true" has no answer on either parent and exactly one answer after the merge. That makes the seam a proof rather than a truce, and it is why the side is not chosen once for the block: taking theirs would assert 586 about a line reading 585 and re-break the row #451's review was filed on, while taking ours for the `H-0252` pair would be the same mistake pointed the other way, because those two lines are coordinates into a file neither side's copy of the head still describes. (2) The pin earns its keep here and nowhere else: the revision-qualified form is true by construction on every tree, which is what H-0271's `Why:` claimed when it wrote the rule — "keeps them by gaining the pin its own merge is measured against" — and this is the first sync where following the bare form would have shipped a false anchored row. (3) What neutrality would have cost: a digit-folding scanner calls these seam rows equal and auto-merges them, and both outcomes are content loss — the whole family practice from `H-0168` through `H-0276` is that a base sync takes both sides' entries and re-derives the digits, so the fold is the trap this branch has now landed in four times. For the self-citations the tie-breaker is the sentence's own promise: a pointer names a row for the reader to open, so it goes to the cited row rather than to the first or last occurrence — the rule `H-0276` had already set when one anchor came to match three rows, applied here in the same direction on both rows.
- Checkpoint: c855b11
- Effect: one merge commit over three hunks, the union adding no line that either parent lacks (`git diff --numstat` base to each parent to the merged tree, added lines compared against the merged copy: 0 lines present in a parent absent here; 20 differ by digits alone and every one is a coordinate this entry or the gate re-aimed). `factory/DECISIONS.md` ships 271 `##` headings — ours' 267 plus main's 268 over the 265 they share — ids unique and ascending through `H-0280`, with 9 heading rows sitting on a non-blank line above and 37 double-blank runs, which are main's numbers exactly: this branch had a tenth, its own `H-0278` heading written without a blank above it, and the junction's blank-clean splice repairs that slip from the previous sync. The gate on these bytes refuses 4 anchored pointers and no other class, and all 4 are coordinate drag this merge authored rather than inherited: the two into the hand-off, re-aimed by the landing line the gate named after the head was final (`088826b3:NEXT.md:720` "the row about #425 says", `088826b3:NEXT.md:723` "RED on its own shell." — the pair as this union shipped it was 825/929, moved again by the dispatch heads written below it, and re-derived here by the same rule), and the two self-citations, re-seated onto the rows they cite; the head was rewritten twice more after that and each rewrite moved the file -- one line, then two -- so both hand-off digits were taken from the gate again rather than carried over, which is the only way a pointer into a file this unit is still editing can be trusted — verified true before the merge at `c855b11:factory/DECISIONS.md:14172` "unchanged, main's 546 having measured pre-merge bytes" and `c855b11:factory/DECISIONS.md:14206` "keeps them by gaining the pin its own merge is", each moved by fifty-three lines by this union, so the merge made them false and this commit repaired them. `POINTER_DEBT` stays 585 — every citation this entry adds carries a revision or none at all, so nothing joins the unanchored set — and the full run on the shipped bytes reads 340 entries, 1117 citations, 585 owing an anchor, 0 refused; `bash scripts/check-next-md.sh` and `make verify` are quoted from that run in the pull-request body, never here. The census the gate cannot do, re-run on the shipped bytes: of the 1117 citations the headline counts, 1028 are file-shaped and 89 carry a revision pin, and every one of the 1028 whose target is in the tree was compared line-for-line against the blob of the side that wrote its row — 1017 identical, 9 landing past EOF at both authors identically (pre-existing, left as authored), 2 whole-line mismatches (`H-0231` and `H-0252`, both naming one `Effect:` row in this log) shown to be a *rewrite* and not a move: that row's only difference is a `factory/selftest.sh` coordinate main's own `H-0276` moved by the eleven lines its guard adds, both anchors verified on the merged line, which is where that digit is true. So **0 bare rows drifted**, and that is the class the gate cannot see, because it never opens an unanchored pointer. One ordering slip, disclosed: the `H-0252` pair was resolved as ours-before-theirs on the seam rule *before* the hand-off head was written, which is a coin flip dressed as a decision — the repair is that both digits were re-derived from the gate's own landing lines afterwards, so what ships is measured rather than inherited, and the honest sequence is resolve, author, re-derive. No merge, no label, no reviewer ask, no issue write; the queue belongs to the supervisor.
- Follow-up: two, named and not opened. (1) The allocator's union still grades a journalled `DECISION-ID` line only if an entry on a ref lands it, and this tick met the inverse of `H-0277` and needed both cases to tell them apart: the union answered `H-0280`, the taken-set was re-read the way #451's review taught — every ref and tree this clone can name, plus the supervisor journal — and the only journal row for 280 belongs to this unit while `H-0279` is landed on `refs/remotes/origin/issue-374`, so the union's answer was this unit's to keep; `H-0277`'s two rows still sit in the same journal, landed by nobody, indistinguishable to a reader from a claim a union was right to skip. The cure is the journal's abandoned line, not a bigger union. (2) A base-sync union that automates the drift census must adjudicate on a citation's anchor, not on the cited line's bytes: two of the six mismatches counted above were rows the other side had rewritten one coordinate inside, already true at the numbers they name, and a line-comparing sweep would have "repaired" them onto a different row — re-aiming a pointer into a sentence it never described. Both are recorded in the hand-off's owed section.

## H-0281 · The sync onto `issue-375` met two regions — one `Follow-up` row whose ONLY difference was two digits each parent had re-aimed at its own hand-off, one tail junction of one entry against two — and the merged coordinate was adjudicated by opening the merged hand-off, three dispatch-head lines traded for Record demotions and named as the census's whole loss

- Question: PR #454 (`issue-375`) read `CONFLICTING` / `DIRTY` against `main` at `c0de3a4` with checks green and `reviewDecision` empty; the supervisor's `git merge origin/main` conflicted and the dispatch asks for a deliberate resolution that keeps both intents on a branch whose history is permanent (both squash and rebase merge are off here), so the sync resolves forward into one merge commit and is proved, never rewritten. `git merge` counted two regions, both in `factory/DECISIONS.md`: a `Follow-up` row inside `H-0252` whose two sides differ only in the hand-off coordinates 389/493 (this branch) against 349/453 (trunk) — each parent had re-aimed the same two pointers at the hand-off IT rewrote — and a tail junction where this branch's `H-0275` met trunk's `H-0272` + `H-0276`; `NEXT.md` conflicted at the unit head because both sides rewrote it. Which rule ships?
- Options: take either side's file whole | union the tail by entry id, take the digit-folded row as an alignment (not a verdict) and re-aim it at the line measured on the merged hand-off, each destination opened and byte-compared to both parents before its digit is written, then rewrite `NEXT.md` at the top with both superseded dispatch heads demoted to Records and every instruction section carried | hand-adjudicate every row including the two hazard rows the `Follow-up` points at, editing them before the gate has spoken | escalated: two coordinates and a tail is a hand list a reviewer should weigh
- Chose: union the tail by entry id, take the digit-folded row as an alignment (not a verdict) and re-aim it at the line measured on the merged hand-off, each destination opened and byte-compared to both parents before its digit is written, then rewrite `NEXT.md` at the top with both superseded dispatch heads demoted to Records and every instruction section carried
- Why: each parent's digits are true only on its own tree, so neither whole side answers and union-alone would ship pointers naming lines that no longer exist — the same verdict `H-0252` delivered at its own seam and `H-0276` executed on the other side of it. The merged tree is the ground and its gate the surveyor: `python3 scripts/check-decisions.py` read rc 0 over the unioned log BEFORE this entry was appended, so the two re-aimed `NEXT.md:` anchors passed the gate's own anchor test rather than an alignment guess. The two hazard rows were NOT edited, though the `Follow-up` bequeaths their two-word fix to "whoever edits this page next": the row cites them by quoted sentence and asserts each parent's copy refuses `python3 scripts/check-close-verb.py` rc 1 at them, so editing them here would retire an openable claim this merge did not pay for and leave the pointer quoting text that no longer sits where named — refuse rather than proceed (tie-break 3) on an input whose whole value is its byte-identity across three trees (census `True` at 444/389/349 and 548/493/453). The fix stays owed, now with merged coordinates. `NEXT.md` follows the shipped convention (`H-0276`'s shape): rewrite at top, demote both dispatch heads, carry every instruction section unedited; trunk's compact record of the issue-365 #444-sync — the same fact carrying its `git show a8bcb5a:NEXT.md` recovery pointer — replaces this branch's full copy of that record. Tie-breaks: 1 silent, no `go.mod` line; 2 (`*bool`) does not apply to harness prose; 4 (fewest files) is this choice, the two files that collided are the two touched; 5 reversible by one `git revert -m 1`; 6 (convention) is the blob cut the last six conflicts used. Escalation was refused by tie-break 3 inverted: the merged tree answers both coordinates by open-and-compare, so nothing here is a guess a human must weigh. What lost: the full-copy `issue-365` record, recoverable at `git show 70b3604:NEXT.md`; the hazard rows' two-word fix, still owed with merged coordinates; the digits of neither parent ship whole — 444/548 are true on the tree this PR delivers and false on both parents, the standing two-tree price `H-0168` and `H-0271` each paid.
- Checkpoint: c7cca17
- Effect: the merge commit carrying this entry, measured on these bytes before the commit. Two regions resolved: the `Follow-up` row takes the merged coordinates `088826b3:NEXT.md:720` "the row about #425 says" and `088826b3:NEXT.md:723` "RED on its own shell." — each destination opened before its digit was written and byte-identical to this branch's 389/493 and trunk's 349/453, and the digits this row carries now are the `H-0283` sync's re-derivation of the same two rows — and the tail union seats `H-0275` between trunk's `H-0272` and `H-0276`, this entry above them (`scripts/check-decisions.py:252` "%s: %s is out of order (%s came before it); the log is a history" leaves exactly one seat per id); ids unique and ascending, the `H-0277`–`H-0280` range journalled to sibling ticks whose entries live on their own branches, holes the page's renumber rule exists to keep inexplicable-never. `NEXT.md` is 1146 lines: this tick's head and sections, then both dispatch records, then trunk's carried body byte-kept. Zero-loss census over the four paths either parent touched since `956f8fc`, digits folded: this branch 51 rows added / 2 absent, trunk 67 / 1 absent in `NEXT.md`; the two logs, `factory/selftest.sh` and `docs/factory.md` are 0 absent in both directions — and the three absences are exactly the three dispatch-head lines the Record demotions replace (`git show 70b3604:NEXT.md` line 1, `git show 70b3604:NEXT.md` line 59, `git show origin/main:NEXT.md` line 1), which is the convention spending heads, not content. Markers 0 for all three shapes in both files; `bash scripts/check-next-md.sh` rc 0; `python3 scripts/check-close-verb.py NEXT.md` still rc 1 on the two carried hazard rows — disclosed, unchanged, owed. The allocator was asked before the checkpoint (`H-0281`, journal `18:14:29Z`, `REFRESH 0s union`) and re-read with this entry in the working file immediately before the commit. `make verify`'s verdict and the post-push review read are quoted in the pull-request body (#1180: an `Effect:` written before the gate runs is a prophecy).

## H-0282 · The second base sync met a corpus whose newest three entries each quoted their own merge's number, and a sibling tick had been answered the same decision id an hour earlier: does the seam row pick a side, does the constant pick a side, and who owns the id?

- Question: `origin/main` moved to `feb3b16` roughly two hours after the sync that shipped `H-0279` — PR #452 landed carrying `H-0273`, `H-0278` and `H-0280` — and the same three paths conflicted again; does this merge replay the previous resolutions line-for-line, or re-adjudicate every seam on this merge's tree?
- Options: replay `H-0279`'s resolutions verbatim, keeping this branch's 584 and seam prose and taking the id because this tree read it first | take trunk's side wherever it moved numbers, since main is now the larger corpus and `H-0280` already paid its log to 585 there | re-adjudicate every seam on the merged tree by opening the line each side quotes, re-measure the constant on the merged corpus with the shipped scanner as `H-0273` rules, and treat the allocator's fresh read as the only owner of the id.
- Chose: re-adjudicate every seam on the merged tree by opening the line each side quotes, re-measure the constant on the merged corpus with the shipped scanner as `H-0273` rules, and treat the allocator's fresh read as the only owner of the id.
- Why: replay is what `H-0279` forbids by construction — each resolution was a read of its own merged tree, and this merged tree carries both `H-0279`'s 584 narrative and `H-0280`'s 585 narrative, so each side's digits are true in its own entry and stale as a sentence about this file. For the seam row the merged line was opened rather than a side taken: `2adea1ba:scripts/check-decisions.py:1083` "citations that owe an anchor; may only fall" now ships both numbers inside prose, so `H-0271`'s seam row ships this branch's prose-anchor form, which survives any digit the constant ships next, and trunk's `956f8fc` parenthetical survives beside it as a dated sentence about that merge's tree. For the constant, `H-0273`'s rule binds — a merge's number is a measured fact on the merged pair — and the merged corpus answers 583 with the fall from 584 row-composed, not inferred: the `--citations` histograms of the `a880e51` pair and the merged pair differ by exactly one open row, `H-0169`'s `docs/factory.md` row, which `a880e51:docs/factory.md:205` answered UNANCHORED while `feb3b16:docs/factory.md:204` answers anchored, so 584 − 1 = 583 and no other row moved across the boundary; the revision-qualified bucket grew 85 → 89 by four revision-naming rows the union added, none of which was ever open. For the id: `supervisor.log` shows `H-0282` journalled at 18:38:13Z to `unit=conflict:454 branch=issue-375` and at 19:33:26Z to this unit, the fetched REFRESH-1s union answers `H-0282`, and `git ls-remote origin refs/heads/issue-375` answered `5d1e09f` carrying no such heading at read time — the sibling's allocation is a journalled claim with no landed entry, the inert class `D-0086` demonstrates live with seven-plus journalled lines since 16 Nov that never landed a heading and reissue freely. First to land owns the number; if #454's tick lands an `H-0282` too the union will refuse the duplicate naming both places, and this entry is that seam's disclosure for whichever unit reads it second.
- Checkpoint: cb1d0ff
- Effect: one merge commit (its sha is in the ref this push carries, never in this line, which is written before the commit exists) carrying `Decision: H-0282` over four hunks in `factory/DECISIONS.md` — two junctions unioned by ascending id (`H-0273` seated between the shared `H-0272` and `H-0276`; the tail junction seating `H-0278`, `H-0279`, `H-0280` with a blank line restored before `H-0280`'s heading), `H-0271`'s seam `Why:` row adjudicated against the merged constant, and `H-0252`'s `Follow-up` coordinate pair re-aimed; one line in `scripts/check-decisions.py`, this side's 584 taken first as the lower side of the ratchet and shipped at 583 with this entry's composition beside it; and this file resolved as one live header atop both superseded dispatch heads demoted verbatim to Records. The shipped gate refused four anchor rows on these bytes — `H-0252`'s and `H-0280`'s `Follow-up` pairs, both pointing at these two rows (650/754 on trunk's bytes; the pair now reads `088826b3:NEXT.md:720` "the row about #425 says" and `088826b3:NEXT.md:723` "RED on its own shell.") — each paid by re-aiming onto the line its refusal named, and the pair answers rc 0 with 583 debt and 0 refused outright at commit time. The added-line census (digits folded, multiset diff against the merge base over every path either parent touched) holds five line-classes replaced by design — the two dispatch h1s renamed to Record headings, the one seam `Why:` row, the two superseded `POINTER_DEBT` comment lines folded into one — and zero lines lost that were not replaced on purpose.
- Follow-up: three, named and not opened. (1) The two prose findings on #453's `APPROVED` row are paid in a separate commit this entry does not carry: the example row `docs/factory.md:2617` "asserts where the lines are", whose second cell taught through backslash-escaped backticks inside a single-backtick span that CommonMark does not escape, takes the double-backtick form its own neighbouring example ships, and one false class number inside this file's demoted `H-0279` Record is corrected with the review as witness. (2) A bare `factory/next-decision-id.sh` invocation inside a factory tree defaults to the D-prefixed monolith and journals what it hands out: this tick journalled a stray `D-0086` that way — the inert class, demonstrated on itself — and the repair is an explicit log path at every call site, or a refusal of bare calls when `factory/DECISIONS.md` sits in the tree; carried for a harness unit, not paid here. (3) `H-0169`'s remaining bare rows, `H-0277`'s two claims, and the instrument the issue-429 hand-off owes are carried unchanged from the previous head.

## H-0283 · The second sync onto `issue-375` met a seam whose two sides differed only by digits, a shared record with two wordings of one heading, and an allocator whose answer moved between this unit's own reads because a sibling committed the id in between: does either side win the seam, and which id does the entry carry?

- Question: #454 (`issue-375`) reads `OPEN`, `reviewDecision` **APPROVED**, `mergeable`
  **CONFLICTING**, `mergeStateStatus` **DIRTY** at head `5d1e09f` with every check row green, and
  `origin/main` moved from `c0de3a4` to `feb3b16` — the merge of #452 — while the branch was open, so
  `git merge-tree` seats three conflicted paths again. They are three different problems. (a) One
  seam, `H-0252`'s `Follow-up` row
  at `95ddb50f:factory/DECISIONS.md:13781` "- Follow-up: one, named and not opened" differs between the two
  parents
  by digits alone: both sides describe the same two rows of the shared issue-371 hand-off, at
  coordinates their own merges had each moved. (b) The two dispatch heads below it are the same two
  records with different words, and they agree on everything below one shared record's heading — a
  1038-line body whose `diff` is empty — so only the heading's parenthetical is in dispute. (c) The
  allocator answered `H-0282` on this unit's first two reads (`19:42:56Z`, `19:46:38Z`, both
  journalled to `unit=conflict:454`), and `H-0283` on the third (`19:48:40Z`), with nothing but a
  fetch between them.
- Options: fold the digits, take the seam as an alignment and re-aim every coordinate onto the merged row, carry ours' wording of the shared record's heading with trunk's itemised in the prune table, and carry the allocator's post-fetch answer `H-0283` | take one side of the digit seam whole, ship both heading wordings one under the other, and carry `H-0282` because the checkpoint subject and two journal rows are already named for it | stop and ask: the id collision with `refs/heads/issue-374` is a queue question, so comment on #454, label it, and leave the merge unresolved for a human
- Chose: fold the digits, take the seam as an alignment and re-aim every coordinate onto the merged row, carry ours' wording of the shared record's heading with trunk's itemised in the prune table, and carry the allocator's post-fetch answer `H-0283`
- Why: a digit-only seam is not a disagreement, it is two units each honestly re-aiming one pointer
  at the row their own merge moved, so adjudicating it as prose picks a winner where there is no
  claim to win and re-aiming it keeps both readings; the same rule that seats an entry by id seats a
  coordinate, and `scripts/check-decisions.py:252` "%s: %s is out of order (%s came before it); the log is a history" already says a
  coordinate is the gate's business, not the author's. One heading cannot ship twice, so the heading
  is a real either/or and is priced: ours names the merge (`c0de3a4`) and the pass (`H-0276`) where
  trunk's adds the base it synced against (`956f8fc`), and the loser is itemised with the blob that
  still holds it rather than dropped quietly, which is what the added-line census can then prove.
  The id is the one the *post-fetch* read gave, because the page's own rule is that the read an entry
  rests on is the post-fetch one and a unit that trusts a blind read collides with a sibling: the
  sibling here is not a journal row nobody landed but a committed `## H-0282` on
  `refs/heads/issue-374` at `c8c07f6`, `19:47:52Z`, unpushed, which is exactly what the second read
  saw and the first two could not.
- Checkpoint: 9161f64
- Effect: the merge commit carrying this entry, measured on these bytes before the commit. The
  `Follow-up` row takes the merged coordinates `088826b3:NEXT.md:720` "the row about #425 says" and
  `088826b3:NEXT.md:723` "RED on its own shell." — each destination opened before its digit was written, and
  each unique in the merged file — and the same two rows absorb four more pointers: `H-0252`'s pair
  came from `574`/`678`, `H-0280`'s Effect prose from the same `574`/`678`, `H-0281`'s Effect prose
  from `456`/`560`. Six pointers, two destinations, and the gate refused exactly those six before the
  re-aim and refuses 0 after it. Re-aiming a coordinate inside another unit's `Effect:` prose edits
  its digits and not its claim: what those sentences assert is about the clock their own tick stood
  on, and this entry is where the further move is recorded. Zero-loss census with digits and
  whitespace folded, against the merge base `c0de3a4`: `factory/DECISIONS.md` 0 parent-added rows
  absent in either direction; `NEXT.md` ours 1 absent, trunk 2, and the three are exactly the lines
  the prune table itemises — the two superseded dispatch heads and trunk's wording of the shared
  record's heading — so the census and the table agree line for line. `factory/DECISIONS.md` ships
  273 `##` headings, ids unique and ascending to `H-0283`, the single hole at `H-0282` belonging to
  `refs/heads/issue-374` where `c8c07f6` carries it; `NEXT.md` is 1515 lines and
  `bash scripts/check-next-md.sh` answers ok on all three legs. One new harness fact, measured rather
  than argued, and it narrows a claim the carried owed rows make: the allocator's union does read a
  sibling's **local unpushed** ref — the answer moved from `H-0282` to `H-0283` across
  `c8c07f6`'s commit with no push anywhere — so the invisibility the `H-0278`/`H-0280` records
  describe is specific to a `DECISION-ID` line journalled with nothing committed, not to anything
  short of a merge into `main`. One price paid visibly: the id moved *after* the checkpoint was made,
  so `9161f64`'s subject says `pre-H-0282` while this entry is `H-0283`; `git commit --amend` cannot
  reach it from inside the merge — measured in a scratch repository:
  `fatal: You are in the middle of a merge -- cannot amend.` — and rewriting a commit is not this
  unit's verb, so the mismatch is recorded here and in the head rather than edited away. One red leg
  of `make verify` under `env -i` is a finding about the harness and not about these bytes, and it
  falsifies the shape this page first claimed: `the streaming test is what answers` asks a superseded
  whole-value substitution to still be running when `timeout 1` fires, and `env -i` drops the locale
  that makes it slow — `LC_ALL=C` answers rc 0 inside the bound, `LC_ALL=C.UTF-8` and
  `LC_ALL=en_US.UTF-8` both answer rc 124 — and `git diff --name-only origin/main -- factory/` names
  `factory/DECISIONS.md` alone, `factory/common.sh` at `e1f255ae` and `factory/selftest.sh` at
  `094df1e9` both carrying trunk's own blob hash, so no byte this merge carries is an input to a leg
  that reads only `factory/common.sh` and a fixture it writes itself. It is carried as the new owed
  row of `NEXT.md` with both readings. The two #425 legs behave as the record above says: green
  scrubbed, red in the exported tick environment. No merge, no label, no reviewer ask, no issue
  write; the queue belongs to the supervisor.

## H-0284 · The third sync onto `issue-375` met three conflicted paths and two files git resolved by itself, one of them carrying the number with the ratchet on it: does an auto-merge need a verdict, and what does a zero-loss census owe a side that moved prose instead of digits?

- Question: #454 (`issue-375`) read `OPEN`, `reviewDecision` **APPROVED**, `mergeable`
  **CONFLICTING**, `mergeStateStatus` **DIRTY** at head `bcb16c3` with all five check rows green
  (`mutation sets`, `packages (amd64)`, `packages (arm64)`, `shellcheck`, `verify`), and
  `origin/main` moved from `feb3b16` to `b433f01` — the merge of #453 — about two hours after the head
  below was written, so this branch is on its third base sync. `git merge-tree --write-tree` named
  three conflicted paths (`NEXT.md`, `docs/factory.md`, `factory/DECISIONS.md`) and two files it
  resolved with no conflict at all (`scripts/check-decisions.py`,
  `.opencode/skills/factory/SKILL.md`). The two kinds are not the same work: the conflicts were prose
  against prose, and the auto-merge carried `POINTER_DEBT`, the one number in this repository whose
  contract is that it may only fall. The allocator answered **`H-0284`** (`20:54:42Z`,
  `REFRESH 26s union`, no `PENDING`, no `REFRESH-BLIND`), after three bare calls of mine — two plain,
  one with `--self-test` — had answered the *other* log (`D-0086`, and `D-0099 selftest-ok`) because
  the flag text says the default is `DECISIONS.md when given no argument` and I had not read it.
- Options: take trunk wholesale at every collision, since git had already taken its scanner and its
  lower constant and trunk's #374 prose is the newest teaching in the tree | take this branch at every
  collision, as the two previous syncs did at their seams | read each seam as its own kind of thing:
  fold the one digit seam and re-aim it at the merged hand-off, keep trunk's scanner and its constant
  but re-measure the constant on the merged corpus instead of trusting the side that won the hunk, ship
  trunk's #374 paragraph beside this branch's de-numbered rewrite because they are different paragraphs
  teaching one lesson, union the tail by entry id, and carry both parents' records with trunk's
  differing prune ledger grafted under its own provenance heading rather than adjudicated away
- Chose: read each seam as its own kind of thing: fold the one digit seam and re-aim it at the merged
  hand-off, keep trunk's scanner and its constant but re-measure the constant on the merged corpus
  instead of trusting the side that won the hunk, ship trunk's #374 paragraph beside this branch's
  de-numbered rewrite because they are different paragraphs teaching one lesson, union the tail by entry
  id, and carry both parents' records with trunk's differing prune ledger grafted under its own
  provenance heading rather than adjudicated away
- Why: an auto-merge is a verdict rendered by something that cannot read, and here it rendered the
  only one of these five files that is a claim about a count: the constant's own line,
  `2adea1ba:scripts/check-decisions.py:1083` "citations that owe an anchor; may only fall", carries the
  composition of every sync since, and trunk's 583 was derived from trunk's corpus while this tree
  also carries this branch's `H-0281` and `H-0283`. A number that survives a merge unexamined is the
  failure mode #375 was filed on, one level up: the page now says the count's only reading is the
  gate's last line, and `docs/factory.md:2649` "the only reading of it is the last line of" is this
  branch's sentence — one that had to beat nine of trunk's number-bearing lines in the same region or
  the branch would have merged the opposite of its own ticket. Those nine are trunk's wordings of the
  passage `docs/factory.md:2571` "and the closing line" belongs to: `hold 565 backticked`,
  `at this head it reads 539 owing an`, `539 of those citations predate`, `the four above 535`,
  `debt this gate ratchets on: 535` — figures in prose, each true on the day it was written and
  unreadable by any gate afterwards. Trunk's insert in the same region is a different paragraph and
  ships above them both — `docs/factory.md:2630` "A sentence that says a line IS there today" — so the
  merged page is the first tree where the lesson and its correction sit beside each other. Seventeen
  rows further up the same log auto-merged to trunk's past tense — `is at` becoming
  `was at`, `now reads` becoming `read on 13 Nov` — and that side was chosen by the gate, not by
  taste: the merged scanner, run over `bba2e6b`'s own two logs, refuses 12 rows in
  `factory/DECISIONS.md` and 0 in `DECISIONS.md` as CURRENT-STATE citations, and the merged tree is the
  tree where those rows read in the past, which is why the pair answers 0 refused outright. A heading
  cannot ship twice, so the five heading collisions are a real either/or and are priced the way
  `H-0283` priced one: ours names the pass and the merge where trunk's names a blob the reader can
  open anyway, and every loser is itemised with the blob that still holds it.
- Checkpoint: bba2e6b
- Effect: the merge commit carrying this entry, measured on these bytes before the commit. The ratchet
  did not move and that is a measurement and not luck: the merged pair reads 1141 citations, 583 owing
  an anchor, 0 refused outright with this entry out of the file, and the same 583 and 0 with it in —
  every citation this entry writes carries its quote on its own line or names the revision it was read
  at, and the composition is on the constant's line. `NEXT.md`'s pointers converge again: ten of them
  (`H-0252`'s, `H-0280`'s, `H-0281`'s, `H-0282`'s and `H-0283`'s pairs) now name the same two rows:
  `088826b3:NEXT.md:720` "the row about #425 says" and `088826b3:NEXT.md:723` "RED on its own shell." — each
  destination opened before its digit was written and each unique in the merged file, moved from this
  branch's `825`/`929` and trunk's `650`/`754`; where a row's digits were also a historical claim —
  `H-0280`'s Effect prose and `H-0282`'s — the pair that union shipped is kept in the sentence beside
  the new pointer instead of being overwritten, because re-aiming a coordinate edits a digit and
  rewriting history edits a claim.
  The census, digits and whitespace folded against the merge base `feb3b16`, asked two questions
  because one of them is blind. Added-only, per parent: `NEXT.md` 179 rows added by this branch with 1
  absent, 143 by trunk with 5 absent; `factory/DECISIONS.md` 81 with 1, 43 with 1; `docs/factory.md` 9
  with 0, 16 with 0; the scanner and the skill 0 added on this branch's side. Raw — every line of
  either parent missing from the merged tree, added or inherited: `NEXT.md` 1 and 6, `docs/factory.md`
  0 and 9, `factory/DECISIONS.md` 21 and 2, the scanner file 16 and 0, the skill 1 and 0. Every one of
  those classes is a decision and not an accident: the 1 and 6 are the two dispatch heads demoted to
  Records and five Record headings whose two wordings cannot both ship; the 9 are the number-bearing
  lines named above; the 21 are 17 rows auto-merged to trunk's past tense, 2 coordinates trunk re-aimed
  from a range to one row, and the 2 this entry re-aimed; the 2 on trunk's side are both this entry's;
  the 16 and 1 are trunk's own refactors of lines the base and this branch share, which is a deletion
  trunk made and this branch had no part in. The added-only number — the one every previous sync on
  this pull could quote — misses exactly one of the seven `NEXT.md` drops, the shared issue-371
  heading that predates the base and had only its wording changed, and that is the class a union has to
  answer for because no `+` line announces it. `factory/DECISIONS.md` ships 278 `##` headings, 277 of
  them ids — unique, ascending to `H-0284`, the one non-id heading being `## Bootstrap entries` — with
  holes at 0031, 0032, 0057, 0122, 0260, 0262 and 0277. The last is this branch's own hole: three
  journalled `DECISION-ID` rows name `H-0277` — `conflict:450` at `16:09:10Z`, `conflict:452` at
  `16:28:53Z` and `16:40:36Z`, two units and one id — and no entry does, the standing shape owed row
  5(b) describes, and nothing retires it but a landed entry. `bash scripts/check-next-md.sh` answers ok
  on all three legs over 1857 lines with one
  heading naming the unit and 60 sections; `python3 scripts/check-close-verb.py NEXT.md` still answers
  rc 1 on the carried `#425` negation row it quotes from line 1167, unchanged by this merge and owed in
  the page. `make verify`'s verdict and the post-push review read are quoted in the pull-request body
  (#1180: an `Effect:` written before the gate runs is a prophecy). No merge, no label, no reviewer
  ask, no issue write; the queue belongs to the supervisor.
- Follow-up: three, named and not opened. (1) The census gap this entry tripped over is a harness gap:
  `check-next-md` and every sync's prose ask "what did each side add", and the question a union owes is
  "what does either parent have that the merged tree lacks". A leg that prints both numbers is a change
  to `scripts/check-next-md.sh`, which a conflict tick does not edit, so the shape travels in this
  entry and in owed row 6 of the page. (2) The two allocator-journaling selftest legs still inherit
  `FACTORY_TICK_UNIT` and `FACTORY_LOG` from a dispatching shell and redden
  `a bare run journals nothing` in the exported tick environment — owed row 5(a) — and this tick
  confirmed the exported environment is still the one a real dispatch carries rather than meeting it
  for the first time. (3) `H-0284` is journalled to `unit=conflict:454` twice (`19:55:21Z`,
  `20:54:42Z`); if this entry never reaches a ref, the journal holds an id no union can retire, the
  standing class of owed row 5(b) and of the `H-0277` hole above.

## H-0285 · Both standing questions were answered in chat rather than on their tickets, and the #334 ask had been buried under eleven unit comments: does the shape of an escalation comment become a rule, and what makes a ruling given outside GitHub good enough to delete against?

- Question: the operator answered #334's retention question and #311's marker-name question in an interactive session, and neither answer existed on either ticket; #334 at read time carried 11 comments, the newest four of them unit essays of 1669, 5885, 1989 and 1659 bytes, and the question itself was recoverable only by grepping `H-0188`'s `Awaiting:` field out of the decision log. What must an escalation comment look like so a maintainer can answer it without archaeology, and what makes a ruling delivered in chat attributable enough to rest an irreversible act on?
- Options: leave the prose alone and keep `Awaiting:` as the place a question is recovered from, since the log is already the durable record | make the ask one standalone comment -- `Question:` as its first line, `Options:` numbered in that same comment with what each costs and a recommendation named, evidence and receipts in a separate comment above it -- and require the operator's words quoted verbatim in a comment of their own before any irreversible act rests on them | move asks out of the issue's comment stream into a separate index the queue reads, so a question is never in the same list as its own evidence.
- Chose: make the ask one standalone comment -- `Question:` as its first line, `Options:` numbered in that same comment with what each costs and a recommendation named, evidence and receipts in a separate comment above it -- and require the operator's words quoted verbatim in a comment of their own before any irreversible act rests on them
- Why: an ask that cannot be read at a glance does not get answered at all, and the queue has no verb that notices -- #334 sat with its question answered nowhere for days while every check on it read green. The harness asks units to escalate and never said what the artifact looks like: `factory/selftest.sh` pins the *label* and the *record*, nothing pins the comment, so each unit invented a shape and the essays won. Verbatim quotation is not ceremony either -- the retention contract's own clause 5 refuses an answer that names no clock or zone, which means the answer must be readable as it was given; a unit's paraphrase in its own voice is unfalsifiable, the failure class `#1180` keeps measuring. What lost: the single self-contained comment that carries question and receipts together, quotable as one link with nothing to scroll -- splitting them means the ask stands on its own with no evidence beneath it, and an operator who wants the census has to scroll one comment up. The third finding is measured and not fixable here: `H-0179` anchors a citation in this log onto `.opencode/skills/factory/SKILL.md:287` "has not yet said what the name", so any correction of that 12 Nov sentence is refused by the gate as a falsified receipt -- the stale wording stays as dated narrative, and the correction went instead to the two rows that state current state, `.opencode/skills/factory/SKILL.md:302` "name at all. `D-0047` measured the split" and `.opencode/skills/factory/SKILL.md:616` "#311 settled the name on 18 Nov as". For the id: the allocator answered `H-0284` and journalled it to this unit at 21:09:59Z while the journal already held that same id reserved to `conflict:454` at 19:55:21Z and 20:54:42Z, and `origin/issue-375` carries `## H-0283` landed -- first reservation wins and this entry yields, taking `H-0285` after `git grep` over every fetched ref and a journal scan both answered zero.
- Checkpoint: 5cb75b0
- Effect: seven lines replaced in place in `.opencode/skills/factory/SKILL.md`, line-count-neutral at 625 lines so none of the 47 pointers aimed at that file moved: the escalation block's step-1 comment `.opencode/skills/factory/SKILL.md:264` "The comment IS the ask" and its `gh issue comment` template `.opencode/skills/factory/SKILL.md:266` "Question: <the one line only a maintainer can answer>" now print the one-comment shape; `.opencode/skills/factory/SKILL.md:616` "#311 settled the name on 18 Nov as" replaces the row that told a unit the name was still an open question; the shipped gate read 343 entries, 1132 citations, 583 owing an anchor and 0 refused, rc 0, on these bytes before this entry existed, so its own two tallies are one entry and this row's citations older than itself by construction. The ruling itself is on GitHub as issued words: #334 carries the operator's retention sentence fenced verbatim in its own comment with the label read-back beside it (`blocked` off, `question` on), and #311 carries the name `question` confirmed against `factory/escalation-label.sh`'s stdout.
- Follow-up: three, named and not opened. (1) #334's next sub-question -- journal bytes and generations, which the operator's answer did not reach -- was posted in this shape at 21:06Z as a standalone `Question:` comment, and the clock/zone question that answer does address is paid as prose, not code. (2) #311 stays open for a human word: the rename shipped in #441, what this entry pays is the prose that still contradicted it, and closing a ticket whose operator answer arrived in chat is not a unit's call. (3) The rule is advisory until something refuses its absence -- a leg that reads an escalated unit's comment and fails when its first line is not `Question:` would make it enforceable, and the shape of such a leg is the same `proc_leg`-with-a-planted-fixture form the escalation label legs already ship.

## H-0286 · The first sync onto `issue-311-ask-shape` met one tail junction — this branch's `H-0285` against trunk's `H-0283` + `H-0284` below the shared `H-0282` — and the union read zero drift until the hand-off convention demanded a new head on a file whose every line a pointer had just certified true: does the conflict tick re-head `NEXT.md` or ship trunk's?

- Question: PR #455 (`issue-311-ask-shape`) reads `OPEN`, `reviewDecision` empty, `mergeable` **CONFLICTING**, `mergeStateStatus` **DIRTY** at head `68a3862`; the supervisor's `git merge origin/main` conflicted and the dispatch asks for a deliberate resolution that keeps both intents on a branch whose history is permanent (both squash and rebase merge are off here), so the sync resolves forward into one merge commit and is proved, never rewritten. `git merge` counted ONE conflicted path, `factory/DECISIONS.md`, one junction: this branch's `H-0285` met trunk's `H-0283` + `H-0284` directly below the shared `H-0282`; `NEXT.md`, `docs/factory.md` and `scripts/check-decisions.py` auto-merged because this branch touched none of them, and the `POINTER_DEBT` constant arrives at trunk's 583. The id union read clean before the hand-off was touched — the shipped gate answered rc 0 over the unioned log with this entry still unwritten: 348 entries, 1153 citations, 583 owing an anchor, 0 refused, and heading holes identical to trunk's set. The live question was then `NEXT.md`: the skill's hand-off step requires the file to name the unit that wrote it, and the shipped convention rewrites at the top with superseded dispatch heads demoted to Records — but the live head is trunk's `H-0284` head, and the two hazard rows its own owed section protects are named by twelve pointers the union had just certified. Ship trunk's head untouched, re-head and re-aim, or hold the sync for a human?
- Options: ship trunk's `H-0284` head unchanged and let the shape gate stand in for the naming convention | prepend this unit's head, demote trunk's dispatch head verbatim to a Record, carry every instruction section unedited, then re-aim every `NEXT.md` coordinate the insert moved by the shipped gate's own named landing line and record the move in this entry | escalated: twelve pointers across six carried entries is a hand list a reviewer should weigh
- Chose: prepend this unit's head, demote trunk's dispatch head verbatim to a Record, carry every instruction section unedited, then re-aim every `NEXT.md` coordinate the insert moved by the shipped gate's own named landing line and record the move in this entry
- Why: a hand-off that does not say who is speaking is this file's recorded failure mode — the gate reads structure and never authorship, so the shape check passes the #337 silence exactly — and dropping this unit's owed rows because trunk's head was newer is that same failure with a green check beside it. The re-aim cost was bounded by measurement before anything was written: the insert is 94 lines, the two hazard rows moved 1167→1261 and 1271→1365, and the gate then refused exactly the 12 pointers naming those two rows — `H-0252`'s `Follow-up` pair plus the `Effect:` prose pairs of `H-0280`, `H-0281`, `H-0282`, `H-0283` and `H-0284` — and nothing else, so every destination is the refusal's, not a guess; each was verified by opening the landed line. Re-aiming coordinates inside other units' `Effect:` prose edits their digits and not their claims — those sentences assert about the clock their own tick stood on, and this entry is where the further move is recorded, the rule `H-0283` stated when it re-aimed six pointers onto the same two destinations. The hazard rows were NOT edited, for the reason `H-0281` and `H-0283` each gave: `H-0252`'s `Follow-up` row asserts each parent's copy refuses `python3 scripts/check-close-verb.py NEXT.md` with rc 1 at those exact bytes, and editing them retires an openable claim this merge did not pay for — the fix stays owed at the merged coordinates. Escalation is refused by tie-break 3 inverted: the merged tree answers every coordinate by open-and-compare, so nothing here is a guess a human must weigh. Tie-breaks: 1 silent, no `go.mod` line; 2 (`*bool`) does not apply to harness prose; 4 (fewest files) is this choice — one conflicted path adjudicated, one convention file rewritten; 5 reversible by one `git revert -m 1`; 6 (convention) is the cut the last six conflicts used. What lost: no parent's digits ship whole — 1167/1271 are true on the tree this PR delivers and false on both parents, the standing two-tree price `H-0168` and `H-0271` each paid; and trunk's live head loses its live seat, carried verbatim below this head and recoverable at `292b4d9:NEXT.md:1`.
- Checkpoint: c67c41a
- Effect: the merge commit carrying this entry, measured on these bytes before the commit. One junction resolved by ascending id — trunk's `H-0283` and `H-0284` seated first, this entry last; the log ships 279 `## H-` headings, ids unique and ascending to `H-0286`, the hole set `H-0031/0032/0057/0122/0260/0262/0277` identical to trunk's: this merge retires no hole and authors none. The twelve re-aimed pointers were each opened at their destination before the commit and the shipped gate reads rc 0 on these bytes with this entry in the log — 349 entries, 1156 citations, 583 owing an anchor, 0 refused, the ratchet constant 583 unmoved because every citation this entry adds is anchored on its own physical line or revision-pinned (1153 read with this entry out, 1156 with it in). `NEXT.md` is 1951 lines: this head, the demoted `H-0284` record with all four of its sections carried whole, and every instruction section below unedited; the zero-loss census against merge base `b433f01`, digits folded, multiset diff over every path either parent touched, holds exactly one missing line in either direction — the demoted level-1 heading itself, itemised in the new head's prune table — and zero elsewhere. `python3 scripts/check-close-verb.py NEXT.md` still rc 1 on the two carried hazard rows, disclosed, unchanged, owed at `088826b3:NEXT.md:720` "the row about #425 says" and `088826b3:NEXT.md:723` "RED on its own shell.". The allocator was asked after `git fetch --prune origin` and before the checkpoint (`H-0286`, journalled `REFRESH 8s union`, no `PENDING`, no `REFRESH-BLIND`) and `## H-0286` sat on no ref or tree this clone could name at read time; re-read before honoring this id on any successor's authority. `make verify`'s verdict, the `check-next-md` verdict and the post-push review read are quoted in the pull-request body (#1180: an `Effect:` written before the gate runs is a prophecy).
- Follow-up: one, named and not opened: the twelve pointers re-aimed here will drift again at the next re-head, six carried entries paying it each time; the cure the carried owed rows already name belongs to a harness unit — pointers into the hand-off belong on the two hazard rows' quoted text alone, with the digit as garnish the gate checks rather than as the address.

## H-0287 · Nothing printed the unit's `Environment=` set, so an install predating a generator line stayed invisible beside a healthy `UNIT-AT`: the drift verdict is one line per missing name, silence is reserved for a comparison that ran, and re-running the generator is the operator's act, not the pass's

- Question: #377 measured an installed unit of 2026-11-10 carrying three `Environment=` lines where
  the generator emitted five -- the absent pair `FACTORY_REVIEWER_TEAM` and `FACTORY_SERVICE_UNIT`,
  #241's and #260's own lines -- with both components still behaving correctly by falling back to the
  script's defaults, and the #260 unit read compares only the `ExecStart` tree, so five activations
  a day printed a clean verdict over a drifted install. What shape is the verdict (one line per name
  or one line per unit), what does a match print, what does a generator that cannot be read print,
  which arms may compare at all, and who is allowed to re-run the generator?
- Options: one `UNIT-ENV-STALE` line per missing name, silence for a match that compared clean,
  `UNIT-ENV-UNKNOWN` when either side cannot be read, the comparison only in the readable arm, and
  the pass reporting while the operator's re-run of `install-timer.sh` is the fix | one line per unit
  joining the missing names, plus a per-pass positive line naming the whole set so the environment
  is quoted as often as `UNIT-AT` quotes the tree | compare on every arm and let uninstalled, foreign
  and unreadable units collect missing-name sentences too | the pass repairs: a drifted install is
  reinstalled by the activation that printed the drift | `--status` carries the sentence and the
  journal stays out
- Chose: one `UNIT-ENV-STALE` line per missing name, silence for a match that compared clean,
  `UNIT-ENV-UNKNOWN` when either side cannot be read, the comparison only in the readable arm, and
  the pass reporting while the operator's re-run of `install-timer.sh` is the fix
- Why: per-name lines follow the surrounding read -- the header of `factory_unit_lines` states
  "one per fact, so a journal grep is the whole query", and a per-unit joined line makes `grep -c`
  count activations where the reader wants names. The positive per-pass line loses rather than the
  polarity it invokes: #260 prints `UNIT-AT` every pass because a missing tree read was the 10 Nov
  silence, but this read's failure modes are not silence -- both unreadable sides print -- so silence
  means exactly one thing, a comparison that ran and found nothing, and the match leg's discriminating
  rewrite (one name added to the generator, unit untouched, one sentence required back) is what makes
  that silence witnessed rather than assumed; #377's own requirement says "A warning, not a halt:
  the pass works" and a healthy box needs no sentence every ten minutes. Comparing every arm loses to
  #228 from the other side: a file that is absent, hand-written or unreadable cannot be shown to lack
  a name, so its drift sentence would be manufactured out of the failed read, and the gate control
  hoists the call above the `case` precisely to show those arms start speaking when gated wrongly.
  The pass-repairs arm is refused twice over: `systemctl` is in the tick's denial list, and the
  re-run re-derives `PATH` from the caller's environment -- a pass's `PATH` is the unit's own, so the
  repair would bake the loop's environment into the install and make the drift permanent -- which is
  the stance the sibling read already carries: `factory_unit_lines`'s header says "#249 left
  that a human act; #260 changes only what gets said about it" (tie-break 6), and #377's two-part
  split says the same in its own half 1. `--status` loses on tie-break 4: the journal line reaches
  every activation from the tree that has the newest expectation, while a second copy doubles the
  surface -- `unit_call_sites` requires each `--status` arm's sentence to carry its own pinned
  phrase and deletion control -- and nothing forecloses adding it later. Deriving the expected set
  by rendering a dry-run loses to tie-break 3: the render runs the installer's refusal logic (a tree
  behind trunk refuses), so the read could die inside the repair, while grepping the template's
  `Environment=` lines is a pure read of what the generator writes; names are compared, never
  values, which is what keeps #241's documented empty-value override ("an empty one ... means ask
  the individual") from being nagged -- and the leg plants exactly that empty line to pin it.
- Checkpoint: 6e3e0e0
- Effect: this commit carries `factory/common.sh` (one new name-set read, one new verdict function,
  `factory_unit_lines` gated to the readable arm), `factory/selftest.sh` (four legs, each with its
  arm-deletion or discriminating control in the H-0184 shape, controls premise-checked line by line
  before believed) and the `docs/factory.md` paragraph beside the #260 unit reads. The fixture that
  reproduces #377's exact shape -- a three-line unit against the real generator -- answered exactly
  the two `UNIT-ENV-STALE` names the ticket measured missing, and the empty-value fixture answered no
  sentence for the empty line; both are legs now, so the reproduction outlives this session.
  `make verify`'s verdict and the post-push review read are quoted in the pull-request body (#1180:
  an `Effect:` written before the gate runs is a prophecy). Three legs went red across five gate
  runs; four distinct self-referential asserts were the cause, every one a leg bug named here,
  because a leg that passes for a false reason is the defect class this log collects: the UNKNOWN
  leg's "never a match" assertion grepped the substring `UNIT-ENV-` and so matched its own expected
  `UNIT-ENV-UNKNOWN` line; the hoist control's awk printed the injected call *after* the matched
  `case "$rc" in` line, and between `in` and the first pattern is nowhere legal, so the control's
  copy could not be sourced and its premise-check correctly refused to believe its own nothing; the
  arm-deletion control grepped the bare `UNIT-ENV-` prefix and so matched its own rewritten
  sentinel sentence, and now fails only on `^(UNIT-ENV-STALE|UNIT-ENV-UNKNOWN) ` while the sentinel
  stays as evidence the control's copy really ran; and the shipped `UNIT-ENV-UNKNOWN` sentence
  itself quotes the words `UNIT-ENV-STALE` -- "the absence of a UNIT-ENV-STALE line is not a match
  here" -- so any substring grep for the drift marker matches the explanation of the other verdict,
  and all three STALE greps in the section now anchor `^UNIT-ENV-STALE `, the shipped sentence's own
  form. One intermediate fix was itself a recorded false lead: the probe's expected copy printed
  nothing and the empty output was mis-read as the expected silence -- the same shape as the first
  bug, an assertion never required to see a non-empty answer. Every correction was proven standalone
  on these bytes before the shipping run: unreadable-generator output raises no STALE under the
  anchored grep, a readable generator with two missing names still raises two drift sentences, the
  arm-deletion control answers only sentinel and UNIT-AT, and the hoist control takes the shipped
  call-count from 1 to 2 with the hoisted copy speaking an ENV sentence beside `UNIT-UNINSTALLED`
  while the shipped file stays silent on ENV there. The earlier gate runs consumed these files while
  they were being corrected -- mtime evidence in the run logs -- so the shipping verdict is the run
  started with the tree quiescent after the last edit, whose bytes were not touched again: 865 legs
  passed, 0 failed, `make verify` rc 0 (`/tmp/opencode/verify-377e.log`). No live unit was read,
  rewritten or reloaded by this unit: the install half is the operator's and is named in `NEXT.md`.

## H-0288 · Six activations were refused the lock since 1 Nov and the retained journal holds zero rows for any of them: must the refusal arm journal like every other arm, and must its line name the holder?

- Question: `docs/factory.md:2450` "two timers are pointing at the same repository" is what exit `7` means, and when it happened the harness testified nothing: measured 18 Nov, journald held six refusals since 1 Nov (six `status=7` rows and six sentences of `another supervisor holds`, counted in separate readbacks), while the retained `factory/log/supervisor.log` -- starting `2026-11-10T13:48:22Z`, so it covers the last refusal, `2026-11-14T14:39:41Z` -- answered `grep -cE 'another supervisor|LOCK-SKIPPED'` with 0. The issue dated the six at 18 Nov on a 15-minute cadence; re-measured against the live journal they moved to 4-14 Nov and only the zero held, and the zero is the defect. Since #331 the self-report preamble runs ahead of the pass's `flock` (`H-0191`), so a refused activation leaves `LOG-AT` and `SUPERVISOR-AT` and then nothing about its own decision -- indistinguishable from a pass that died mid-preamble -- while the 14 Nov tree ran pre-hoist code (72 behind that morning, `SUPERVISOR-STALE` at journal 13:41:45Z) that wrote no rows at all, which is what the issue's "no journal line" measured. Three positions: leave journald's rows as the record, since exit 7, the journald status and the stderr sentence are already three readouts; journal the bare refusal at the moment it decides; or journal the refusal with the holder's identity, the probe degrading to `unknown` rather than to silence where it cannot see.
- Options: leave journald's rows as the record -- exit 7 and the stderr sentence are already two readouts | journal `LOCK-SKIPPED holder=<pid>:<comm> lock=<path>` at the moment of refusal, keep exit 7, and keep `7` outside `SuccessExitStatus=` | journal the line and also add `7` to `SuccessExitStatus=` so no deliberate stop reads as `Failed with result 'exit-code'`
- Chose: journal `LOCK-SKIPPED holder=<pid>:<comm> lock=<path>` at the moment of refusal, keep exit 7, and keep `7` outside `SuccessExitStatus=`
- Why: the #228 rule -- a pass that does no work says so in the one file anyone reads, at the moment it decides not to -- was kept by every arm but this one, and its absence is why the page's own diagnostic cannot be acted on: the fact that distinguishes "my timer fired onto a live hand-run" from "a second timer exists" is WHO holds, and no line ever carried it; journald's sentence names neither holder nor pid. The holder is named where nameable and says `unknown` where not, because an arm that dies inside its own probe would recreate the silence this line ends. Both probe facts were measured before written: `/proc/locks` row-names the transient `flock(2)` caller, not the holder -- a live holder at pid 4104085 read there as 4104087, which named no process, because `flock -n 9` makes the call in a child that execs and dies -- so the answer comes from `fuser`, the opener list; and a refused shell is itself an opener until it closes the descriptor, so the arm (`factory/factory.sh:2772` "`fuser` counts it too, and a probe that reports") and the probe (`factory/common.sh:561` "exec 9>&- 2>/dev/null || true") both close before asking, and the selftest control that drops both closes re-measures that inverted: a one-opener plant reads `+N`. `+N` counts descendants sharing the descriptor and the oldest pid answers, because a holder's surplus openers are its own children -- evidence, not noise. `7` stays outside `SuccessExitStatus=` because it is not a decided stop the way `8` and `9` are -- the pass did NOTHING -- and a two-timer collision is one of the few conditions here for which a unit that reports failure is the correct instrument: a green collision is a second timer nobody deletes. The silence was the defect and it is repaired in the journal, not by making the collision read as success. What lost: every collision still journals `Failed with result 'exit-code'`, so a reader who watches only unit state gets a red light for a pass that behaved correctly -- paid knowingly against #246's lesson rather than hiding behind it; `holder=` is a process name, not a timer identity -- mapping the pid to a unit or an `ExecStart` is left to `ps`, so the line stops where the harness knows for sure; and a holder that exits between refusal and read is named `unknown`, never asserted.
- Checkpoint: d0ab225e
- Effect: the arm at `factory/factory.sh:2775` "LOCK-SKIPPED holder=$(factory_lock_holder)", the probe at `factory/common.sh:559` "factory_lock_holder() {", the `#380` family of `factory/selftest.sh` (five polarities over a real held lock -- journalled refusal, named holder, no self-counting, the promised nothing, counted descendant -- and three one-thing-removed controls: no-`log_event` with a non-empty-journal guard, no-probe reading `unknown`, no-closes reading the pass as its own surplus), and the exit-code section of `docs/factory.md`. Gate verdicts (`make verify`, the selftest tally, this file's own shape check) and the post-push read are quoted in the pull request, not here -- an `Effect:` written before a gate runs is a prophecy (#1180).


## H-0289 · PR #459 met `origin/main` with 27 hunks in ONE file and 26 of them were the same sentence carrying different digits: does a conflict tick adjudicate a decision-log union by reading every hunk, by taking one parent whole, or by taking one parent's prose and then re-aiming every pointer the shipped gate refuses?

- Question: PR #459 (`issue-380`) reads `OPEN`, `reviewDecision=APPROVED`, `mergeable` **CONFLICTING**, `mergeStateStatus` **DIRTY** at head `2aa6dac7710564318a0b17b7096006576c4b2bfc` with five checks `COMPLETED/SUCCESS`, and its single review row is `hermesvicowa APPROVED` submitted `2026-11-19T00:44:37Z` against that same head — all read back as raw JSON before this entry was conceived (#1180), because `reviewDecision` is exactly the field a conflict push spends silently. The supervisor's `git merge origin/main` conflicted and the dispatch asks for a deliberate resolution keeping **both** intents on a branch whose history is permanent (both squash and rebase merge are off here, so a merge commit cannot be taken back). `git merge` counted ONE conflicted path, `factory/DECISIONS.md`, with **27 hunks**, and only ONE of the 27 is a disagreement: the tail junction at EOF where this branch's `H-0288` met trunk's `H-0287`. The other **26 are one defect seen twenty-six times** — a row both parents carry byte-identically *except* in the digits of its `path:line` citations, each parent having re-aimed those pointers against its own tree, so after the union neither parent's number is true of the merged tree. `NEXT.md`, `docs/factory.md`, `factory/common.sh` and `factory/selftest.sh` arrived from `ort`; `factory/factory.sh` needed no merge because trunk never touched it. The merged tree then refused **72 anchored pointers** at rc 1, `2adea1ba:scripts/check-decisions.py:2074` "anchored citations whose text has moved or gone (%d):" naming 61 with a single landing line and **11 with a SET of landing lines**, which is a different question: the gate could tell the reader the anchor had moved but not where it went.
- Options: take this branch's side wholesale (`git checkout --ours`) | take trunk's side wholesale (`--theirs`) | re-play this branch onto trunk and force-push | hunk-by-hunk: union the one real junction by ascending id so both entries ship whole, seat trunk's prose for the 26 digit-only rows on the precedent this log calls the ground, then re-aim every pointer the shipped gate refuses at the line that gate itself names, adjudicating the 11 set-valued ones by opening every candidate and the citing sentence | escalated: 72 pointers living in six other units' entries is a hand list a reviewer should weigh
- Chose: hunk-by-hunk: union the one real junction by ascending id so both entries ship whole, seat trunk's prose for the 26 digit-only rows on the precedent this log calls the ground, then re-aim every pointer the shipped gate refuses at the line that gate itself names, adjudicating the 11 set-valued ones by opening every candidate and the citing sentence
- Why: the two wholesale orders are not cheap versions of this one, they are deletions wearing a merge — `--ours` retires trunk's `H-0287` with its four-option record and its disclosed false lead, `--theirs` retires this branch's `H-0288` with the journalling fix the ticket was filed for, and both squash a paid-for gate (trunk's four selftest legs, this branch's five polarities over a real held lock) into whichever entry survives. Re-play-and-force-push is refused outright here, by the rule AGENTS.md states as "never a rewrite: force-pushing an in-flight branch is forbidden here", and rollback for a merge resolution is `git revert -m 1` for that same reason. Escalation is refused with tie-break 3 inverted rather than satisfied by it: the merged tree **answers** every one of the 72 by open-and-compare, so nothing here is a guess a human must weigh — and the 11 the gate handed back as sets were each settled by reading both candidates against the citing sentence (a call site over a comment that merely names it, `factory_journal_age`'s own `tail -n 1` over an unrelated one, the busy-guard `awk` over the census's `git` calls, the precondition paragraph over the later row that quotes it, the enumerating comment block over the shipped `printf`), after which **every one** independently agreed with its parent's offset cluster (+1 in `factory/factory.sh`, +18 and +28 in `docs/factory.md`, +56 in `factory/common.sh`) — that agreement between a semantic read and an arithmetic one is the reason this is a result rather than a coin flip. Tie-breaks: 1 silent, no `go.mod` line; 2 (`*bool`) does not apply to harness prose; 4 (fewest files) is this choice — one conflicted path adjudicated plus the one convention file this branch never wrote; 5 reversible by one `git revert -m 1`; 6 (convention) is the cut the carried base syncs used, and its precedent is opened rather than paraphrased: `factory/DECISIONS.md:1246` "trunk's body is the ground". What lost, stated whole: **no parent's digits ship** — the 72 numbers on this tree are true of the tree this pull request delivers and false of both parents, the standing two-tree price `H-0168` and `H-0271` each paid and this is the seventh time that sentence has had to be written; this branch's own spelling of the 26 shared rows is gone in favour of trunk's, which is a claim about which tick measured what and is recorded here rather than silently dropped; 14 pointers into the hand-off had to be re-aimed by exactly +100 because this tick wrote the head the branch never had, which is precisely the bill `factory/DECISIONS.md:1470` "the twelve pointers re-aimed here will drift again at the next re-head" forecast — and it is why this entry adds **no new pointer into `NEXT.md` at all**, naming the two hazard rows by their quoted text alone as that row's cure asks; and the push spends the approval, which no verb of mine can re-earn.
- Checkpoint: 24c4dd3
- Effect: the merge commit carrying this entry, measured on these bytes before the commit. One junction resolved by ascending id — trunk's `H-0287` seated first, this entry's `H-0288` after it, neither entry's body edited — and with this entry in the log ships 282 `## H-` headings, unique and strictly ascending to `H-0289`; the union this tick resolved, counted before this entry existed, ships 281 ascending to `H-0288`, and neither count has a duplicate heading or a conflict marker anywhere in the file. The 72 re-aims moved **digits and nothing else**: 48 rows touched out of 14666, and 14666 rows both before and after **that step** so the re-aim added and removed no row, and folding every digit run to `N` shows zero rows differing by more than digits; the offsets land at +1 ×18, +18 ×19, +28 ×1, +56 ×34, which is the shape of four blocks having grown above their readers rather than 72 separate accidents. Independently of the gate that produced them, a second sweep written against none of that file's code re-read 483 anchored citations across both logs and opened each target: 480 land, and the 3 it names are artifacts of its own cruder matcher (a possessive `'s` following the coordinate, and two bare basenames), one of which was then opened by hand and reads true. The shipped gate rc 0 on these bytes with this entry in the log: 351 entries, 1161 citations, **583 owing an anchor and 0 refused in every must-be-zero bucket**, so `POINTER_DEBT` is unchanged at 583 and **judged again** — the run that refused this merge had suspended the ratchet because of those 72, not because of the `__pycache__` the previous tick's `make verify` left behind (read, not assumed: that comment in the refusal names the mechanism as an untracked directory able to ambiguous-ify a *bare* name, and every pointer here carries a full path). This entry adds three citations, every one anchored on its own physical line, which is why the number repeats rather than moves. Writing the hand-off cost its own 14: the merged `NEXT.md` held **only** trunk's head because `git log --oneline origin/main..HEAD -- NEXT.md` on `2aa6dac` is empty — this branch opened a pull request, an entry and a green gate with no hand-off of its own, which is #337's shape recurring with a green check beside it and is owed at the gate's own leg, named in `NEXT.md` and not opened here — so this tick prepended its head, demoted trunk's verbatim to a Record with all four sections carried whole, and the one-direction line-multiset census of `git show 5188844:NEXT.md` against the new file holds **exactly one** missing line: the demoted level-1 heading itself. That insert moved both hazard rows by +100 and the 14 carried pointers were re-aimed onto them by the gate's named lines, the two rows themselves left **byte-identical** (verified by comparing the relocated lines against the parent blob), for the reason `H-0281`, `H-0283` and `H-0286` each gave: `H-0252`'s `Follow-up:` asserts each parent's copy refuses at those exact bytes, so editing them retires an openable claim this merge did not pay for. `bash scripts/check-next-md.sh` rc 0 (one heading naming the unit, 75 sections, owed section present); `python3 scripts/check-close-verb.py NEXT.md` rc 1 **unchanged** — its verdict read before the head and after differs only in the filename it prints, so this unit added no third violation to the two carried rows, and it edited no line another unit's claim rests on. `make verify`'s verdict, the `check-next-md` verdict and the post-push review read are quoted in the pull-request body (#1180: an `Effect:` written before the gate runs is a prophecy). And one thing this merge could only learn from the journal, because no read of the repository shows it: this same id was handed to a second unit 24 minutes before this tick started — `2026-11-19T00:50:21Z DECISION-ID H-0289 unit=unclaimed:381 branch=issue-381`, a unit that then landed nothing, its branch carrying no remote ref and a local tip that is trunk's own `51c87d3` — so the allocator re-issued `H-0289` for want of anything readable that had taken it. That is the journalled-id-no-union-can-retire class the carried owed rows have named since `H-0286`, here with two timestamps on it, and `git grep '^## H-0289'` over every `refs/heads` and `refs/remotes` answering nothing is the only reason it is not yet a heading collision; `NEXT.md` carries what a successor must do about it, which is the point of the file.

## H-0290 · The ticket that priced the conflict tick at 30% of every budget also named the merge those ticks keep failing to avoid: entries are keyed by id, a kept-both union is arithmetic, so the conflict arm now unions the decision logs as code with the shipped gate as arbiter, refuses every seam that needs a reader, and calls a success only after reading the push back

- Question: #381 measured what a conflicted decision log costs -- 35 conflict ticks, 14.16 hours,
  about 30% of every tick budget the factory has spent -- for a merge whose rules are mechanical:
  entries keyed by id, a union in id order, drifted pointers re-aimed by their anchors, both sides'
  entries surviving verbatim. What is the code's remit: what may it merge, who arbitrates the
  merged whole, what must it refuse, what does a success have to prove, and when must the tick
  remain the route?
- Options: union both logs in code, the shipped gate as arbiter, every judgement-shaped seam a
  refusal token back into the old tick road, and a success that commits, pushes and reads
  `mergeable` and `mergeStateStatus` back | a `.gitattributes` union merge driver on the two paths:
  git keeps both sides mechanically, but it never reads the merged whole, a shared digit becomes
  two entries with one id silently, and pointers keep pointing at lines the driver never saw |
  status quo: a model tick merges the logs by hand -- that option is what the 30% is the price of |
  auto-merge without certification and let the tick's `make verify` catch it: the last-resort gate
  then runs after the tree, and possibly the push, already carry a log it would refuse | allocator
  prevention, refused before this ticket by `H-0193` and by the section of `docs/factory.md` that
  answers why a reservation cannot close the window
- Chose: union both logs in code, the shipped gate as arbiter, every judgement-shaped seam a
  refusal token back into the old tick road, and a success that commits, pushes and reads
  `mergeable` and `mergeStateStatus` back
- Why: the merge is decidable exactly because the entry is keyed by id -- an id present on one
  side only means both entries survive unchanged, and the only re-aiming is of citations whose
  quoted anchor drifted on one side, which the anchor uniquely re-fixes; where the same digit
  carries two decisions, or an anchor is ambiguous, or a non-log conflicts in the same merge, the
  arbiter refuses (`id-collision`, `anchor-debt`, `other-conflict`) and aborts with the conflict
  exactly as the pre-#381 arm left it, so the collision case keeps the four-step human procedure
  of "the side that has not merged yields" and the tick it always cost. The gate is not a new
  arbiter: the manual resolution in `docs/factory.md` already ends by running
  `python3 scripts/check-decisions.py` over both logs before committing -- the arm now runs that
  step itself, refusing the plan before writing and the merged tree before committing, so the
  code automates only what the human resolution was already required to prove. A push is an act,
  not a verdict (#1180, `H-0237`): after the push the arm reads `mergeable` and `mergeStateStatus`
  back and journals `CONFLICT-READBACK`, deciding nothing itself because GitHub recomputes
  asynchronously, and existing precisely because that gap is where a hand-merge once hid. What
  lost: one function is now two roads and both need fixture boxes, two more proc legs standing
  guard; the union never renumbers, so a shared-digit collision over two different decisions
  costs what it cost before -- the 30%
  falls by the routine shape, not the whole; and running the arbiter inside the tree costs a
  byte, measured: the first union box journalled `TREE-QUARANTINED ... untracked:
  scripts/__pycache__/check-decisions.cpython-314.pyc` -- importing the gate wrote bytecode
  beside it, so the union dirtied the very tree it was called to heal, visible only in a fixture
  because real trees ignore `__pycache__`; the import now sets `sys.dont_write_bytecode` and the
  gate subprocess gets `PYTHONDONTWRITEBYTECODE=1`. Proven on the shipped suite: the two proc
  legs pin both roads end to end -- a logs-only conflict merges, pushes, lands on `origin` with
  both entries and no `TICK-START conflict` row at all, while a merge holding a non-log conflict
  journals `UNION-REFUSED`, aborts, and dispatches the conflict tick anyway; selftest 867 passed
  0 failed, `python3 scripts/merge-decisions.py --self-test` 36 ok 0 failed, `make verify` rc 0.
  The drift this branch itself caused is the mechanism's own demo: two insertions moved every
  anchored pointer below them and 159 citations in this log went stale between two runs of the
  gate; anchor-uniqueness re-aimed every one, the identical machinery this entry's future merge
  will run on its behalf. No `path:line` citation is written here on purpose: every coordinate
  this unit moved is quoted by its sentence instead, so the ratchet leaves this entry alone.
- Checkpoint: 4befddf

## H-0291 · A tick that ignored SIGTERM had never been run, so the ceiling had one sentence for two deaths: `TICK-FAILED` now prints one parenthetical per code the code can produce — 124 is TERM landed at the ceiling, 137 is SIGKILL after TERM was ignored, anything else says so and explains both — and the grace `--kill-after` grants is a named constant because the sentence has to print it

- Question: #383 read the #246 row-2 journal — a tick killed at the ceiling after it pushed, journalled
  "as a failure with no delivery, a green check as its cause, and pushed commits as at-risk", with the
  cause line being `TICK-FAILED … exit=$status (124 means the ${FACTORY_TICK_TIMEOUT}s ceiling)`. The
  parenthetical annotates one of the two exit codes `timeout` can hand back. Which deaths must the line
  name, what must each sentence carry, and where does the kill-after grace live once the sentence has
  to print it?
- Options: leave the annotation alone — 124 is the common code and 137 is rare | per-code sentences — 124 names the ceiling TERM arrived at, 137 names the ceiling, the grace, the SIGKILL and the reason that matters (the tick would not stop), `*)` names the absence and explains both codes — with `FACTORY_TICK_KILL_AFTER` as a `common.sh` constant feeding both the `timeout` argument and the sentence | one sentence carrying both codes on every death regardless of exit | put the ceiling-vs-escalation analysis in the per-tick log the line points at and keep the journal terse | keep `--kill-after=60` a literal in the `timeout` line and write the grace into the sentence as prose
- Chose: per-code sentences — 124 names the ceiling TERM arrived at, 137 names the ceiling, the grace,
  the SIGKILL and the reason that matters (the tick would not stop), `*)` names the absence and
  explains both codes — with `FACTORY_TICK_KILL_AFTER` as a `common.sh` constant feeding both the
  `timeout` argument and the sentence
- Why: the ticket's defect is a cause line that goes quietly wrong exactly when it matters most, and
  137 is the code that matters most: it is the only ceiling death that says the tick trapped TERM,
  which is the same posture the whole repository takes (#1748: a signal the controlled side handles
  its own way must never decide when enforcement stops — and enforcement here is the pass reaping
  the session). Silence about 137 is what let #383's row read as a 124 with an unexplained number.
  One sentence for both codes loses because it would be wrong on both: "TERM landed" is false of the
  escalated death and "would not stop" is false of the boring one. Logging the difference only in
  the per-tick log loses on tie-break 4 — `#1180`'s whole lesson is that the line the operator reads
  must be re-runnable from the journal, and `see tick-unclaimed-900.log` pointing at a 47-byte
  banner is the measurement the comment above the line already carries. The prose grace loses before
  it is written: a sentence quoting 60 while the `timeout` line reads `$FACTORY_TICK_KILL_AFTER`… or
  worse, a `timeout` line re-spelling 60 on its own, is one edit away from a journal that lies about
  the wait it imposed; with the constant, a leg can shorten ceiling and grace together (5 s, 2 s)
  and pin the printed numbers as the run's own. What lost: a leg per sentence costs ~35 s of fixture
  runtime (two stall boxes at ceiling+grace, one no-escalation control bounded by the outer
  `timeout` at 20 s), bought knowingly because `trap '' TERM` occurring zero times IS the ticket.
- Checkpoint: a5d0f7f65653bb1f02ebdef63798590c4294a5a5
- Effect: this commit carries `factory/common.sh` (the `FACTORY_TICK_KILL_AFTER` constant),
  `factory/factory.sh` (the `case` on `$status` in the failed-tick arm; the `timeout` line's
  `--kill-after` now names the constant), `docs/factory.md` (the constants table gains the grace
  row, because the number a journal sentence prints cannot live only inside the `timeout`
  argument) and `factory/selftest.sh` (the stub's two new arms —
  stall: `trap '' TERM`, the 137 producer; hang: default TERM, the 124 producer — `proc_run`'s
  ceiling/grace/pass-bound knobs, three legs and two controls). The exit codes the sentences assert
  are measured on this box before the code was written, nested exactly as `factory_tick` nests it
  (`timeout --signal=TERM --kill-after=2 5`, default TERM → 124 at 5 s; trapped → 137 at 7 s), and
  the no-`--kill-after` control hung its pass until the outer bound at 20 s — that is the #383
  outage in miniature, and the control asserts it by requiring 124|137 from the outer, plus a
  journal that never reaches TICK-FAILED. The third parenthetical is witnessed by the fail family's
  own shipped run (zero extra runtime): its `exit=1` line must say not-a-ceiling-death and name
  both codes. `make verify`'s verdict and the post-push review read are quoted in the pull-request
  body (#1180: an `Effect:` written before the gate runs is a prophecy).
## H-0292 · A refused merge left the CLEAN log fixed up after it: `checkout -m` restores no stage-less path, the leak measured as staged, so the rollback now snapshots the stage-0 entry the merge staged and a planned clean path with no restore point is refused before anything is written

- Question: the #460 review measured that a run which plans a clean-file fixup and is then
  refused by the arbiter leaves the re-aimed clean log written AND staged -- `git checkout -m`
  regenerates a conflict only where the index still holds stages, so on a clean path it is a
  silent no-op -- and the shipped supervisor masks it because its very next command is
  `git merge --abort`; the docstring, though, invites a person to call the script and finish
  by hand, and at that promise "exit 1 refused, nothing written" was false for the other log.
  What must a refusal put a clean fixed-up log back from?
- Options: snapshot every planned clean path's stage-0 index entry before the first write,
  restore it on refusal with `update-index --cacheinfo` and then `checkout --`, and refuse
  before writing any planned path that is neither conflicted nor a single stage-0 row
  (`index-drift`) | the reviewer's two-line shape, `git checkout -- <path>` for clean paths,
  which reads the worktree back from the INDEX -- the very thing this run's own `git add`
  overwrote | capture the worktree bytes before writing and re-write plus re-`git add` them
  on refusal
- Chose: snapshot every planned clean path's stage-0 index entry before the first write,
  restore it on refusal with `update-index --cacheinfo` and then `checkout --`, and refuse
  before writing any planned path that is neither conflicted nor a single stage-0 row
  (`index-drift`)
- Why: the restore point of a clean path IS the stage-0 entry the merge itself staged, and
  only the first option names the object: the probe that reproduced the leak found the
  re-aimed bytes in the staged blob as well as the file (post-refusal `git status` printed
  `M ` for the harness log and its staged blob carried the drifted coordinate), so the
  reviewer's `checkout --` reads back exactly what the refused run staged -- its own two-line
  sketch assumed an index this script had not yet touched -- and re-writing captured bytes
  makes the worktree the source of truth for the rollback, which a component whose whole
  design says the arbiter is the one home for validity may not do. `index-drift` joins the
  vocabulary for the residue shape: a planned path that is neither conflicted nor stage-0
  has no bytes a rollback could honestly restore, and the honest alternative -- letting
  `checkout -m` no-op there -- is this entry's own leak wearing a new costume, so refuse
  before writing rather than proceed. The G8 leg carries its own precondition line (the
  fixture really clean-merged a drifted-row log at stage 0 with the anchor moved) because a
  rollback leg whose fixture never re-aimed anything passes forever, and the mutation control
  is measured: nulling the snapshot in a copy of the script reddens the two restore legs and
  nothing else. What lost: one more token before any tree has ever emitted it, so H-0290's
  record needed its reason list corrected in the same pass; `update-index --cacheinfo` zeroes
  the stat cache and git re-hashes silently -- content is what the arbiter checks; and the
  restore loop stays best-effort per path, each git call swallowing failure, for the same
  reason the original did: a rollback that stops halfway mid-merge strands worse than one
  that finishes and reports.
- Checkpoint: d60bbf9

## H-0293 · The digits-only accept was judging prose: the reviewer's fixture showed a budget number decided by magnitude, this branch's own merge of `b6b8a55` showed two legitimate re-aims of one seam refused as a collision, so drift is now defined over coordinate fields only and same-direction pairs union per row

- Question: #460 finding 2 measured `union_log` accepting a base sync where the whole
  difference was the sentence "the ceiling is 2700 s" vs "...2701..." vs "...4200..." --
  a one-sided prose edit wins, a both-sided prose collision resolves by magnitude, `drift=1`,
  no anchor consulted -- while the very merge this branch was doing when the review landed
  refused at `id-collision` on a published entry whose coordinate both sides had re-aimed
  the SAME direction from base (2366 went to 2376 on the branch, to 2384 on trunk: one seam
  moved twice). Where is the line between arithmetic and adjudication?
- Options: classify every digit run by whether it sits inside a `path:line` coordinate
  field -- spans replayed from the gate's own `CITATION` regex, the same skip rule
  `citation_spans` carries -- refuse any pair whose digits outside coordinates differ, keep
  the direction rule over coordinate runs only, and accept same-direction-from-base pairs
  at the LARGER reading per row | thread the tree index into `union_log` and reuse the full
  `scan_citations` rows for the classification | keep the whole-entry digit rule and document
  that prose numbers are drift-eligible
- Chose: classify every digit run by whether it sits inside a `path:line` coordinate
  field -- spans replayed from the gate's own `CITATION` regex, the same skip rule
  `citation_spans` carries -- refuse any pair whose digits outside coordinates differ, keep
  the direction rule over coordinate runs only, and accept same-direction-from-base pairs
  at the LARGER reading per row
- Why: the entry's own justification is that coordinates are what drifts -- the accept's
  docstring said "the drifted line coordinate" from the first commit -- so the option that
  reads claims is a bug, not a rule, and the option that keeps it just records the bug;
  between the two mechanics, `union_log` is a pure text function that every unit leg drives
  directly, and threading the tree index through it to reuse the full scanner would make the
  adjudication rules need a working tree, which is the dependency H-0290's entry-model
  section exists to avoid; a digit that is NOT provably inside a coordinate now refuses, and
  refusing costs a model tick where accepting can cost a claim, the ticket's own tie-break
  order. The live specimen decided the second half: the pre-fix rule refused the merge of
  `b6b8a55` outright, and a sort between two branch-side readings of one grew file was
  refusing arithmetic -- per-row max keeps each side's legitimate re-aim, and the survivor
  is never trusted: repoint anchor-verifies every anchored row against the merged tree
  before the union stages, and the replay over the real stage-1/2/3 blobs of that merge
  shows all four re-aimed coordinates surviving with no stale row. What lost: the union now
  REFUSES shapes it used to accept -- a published entry whose prose number both branches
  edited, and coordinate pairs with no base to prove one file grew -- each one a model tick,
  which is what refusals are for; `id-collision` gained three distinct sentences under one
  token, accepted for the journal's counts staying token-stable (H-0290's reason-vocabulary
  argument) at the cost of one grep not naming which seam; and per-row max can over-shoot
  (the merged file may sit below both readings), which is safe only because every anchored
  row is re-verified afterwards -- rows the ratchet grandfathered were never re-aimable
  here either way, and are not made worse.
- Checkpoint: 35aeed8

## H-0294 · The suite H-0293 grew ran on nobody's gate: the reviewer counted every sibling's self-test inside `make verify` and this file's 45 legs in none of them, so the union suite got its line -- and the census that would pin every such line stays on the record as owed

- Question: #460 finding 3 measured that `make verify` runs `check-decisions`,
  `check-scripts`, `mutate`, `check-mutations`, `check-close-verb`, `check-next-md`,
  `retention-census`, `check-denies`, three attack suites and two capture contracts, and
  that nothing anywhere referenced `merge-decisions.py --self-test` -- a suite of 45 legs
  that build real git merges is exactly, in the reviewer's words, "the kind of suite that
  rots quietly". One line is the fix; the question is what shape of fix, because #391 is
  still open with the counter-example: `check-decisions`' Makefile pin is satisfied by its
  own `--self-test` line, so a guard's guard is the chicken-and-egg every option here hits.
- Options: one `verify` recipe line running the suite, its own echo label, 0.80 s measured
  at this commit | the line plus a census step inside `factory/selftest.sh` that enumerates
  every `--self-test` in the tree and refuses one the `verify` recipe does not run | the
  line plus teaching `check-decisions.py`'s existing Makefile rule to also require this
  file's invocation
- Chose: one `verify` recipe line running the suite, its own echo label, 0.80 s measured
  at this commit
- Why: the reviewer prescribed exactly this and the tie-break order agrees -- fewest files,
  and `git revert` of one Makefile line is the whole rollback. The census is the right
  endgame and it loses here on its own body: #391's lesson is that the census line is
  itself deletable and needs a witness, so shipping half a witness is the #391 shape
  re-run with new nouns, and its home in `factory/selftest.sh` is the append-tail #428
  measured re-conflicting 3 of 8 open branches -- paying a merge seam on every branch to
  land a check no ticket has designed yet; the honest place for it is the open #391, and
  NEXT.md carries it. Teaching `check-decisions` to pin a sibling's invocation splits its
  one home for the gate's own existence rule, and would then itself need pinning. What
  lost: the line can be deleted and `make verify` stays green until the next conflict
  merge ships without these 45 legs -- the disclosed debt of this option, with #391 as its
  named owner -- and the suite now gates every PR, so a fixture that rots on a sibling
  branch reddens this one's `verify` at merge time: cheaper than 30% of every tick budget
  spent re-deriving what the union promised. One placement constraint the first attempt
  measured the hard way: the line went in beside `check-decisions` and the gate then refused
  10 published citations whose anchored Makefile lines had shifted under it -- this suite's
  own step is a drift source for every `2adea1ba:Makefile:line` row above its seam -- so the step
  sits at the recipe's tail, below every line any log anchors to.
- Checkpoint: f6a1766

## H-0295 · H-0290's record named two reason tokens the code never emitted, and a future audit greps for exactly what the record names: the unmerged entry was corrected in place, and the correction itself is the entry you are reading

- Question: #460 finding 1 measured that H-0290's `Why:` says the arbiter refuses with
  `reason=same-digit` and `non-log` while the emitted tokens are `id-collision` and
  `other-conflict` -- neither invented token appears in the script -- and H-0290's own
  argument for a fixed vocabulary is "the journal counts by cause", so the day someone
  audits why unions refuse, they grep the journal for the names the record hands them and
  read a refusal rate of zero for causes the code names differently. Correct a published
  record by annotation or in place, and does the answer change because this entry has not
  merged?
- Options: edit H-0290's two sentences in place, since the entry is this pull request's own
  unmerged work, and answer the review on the pull request | append a dated annotation to
  H-0290 quoting the wrong tokens and naming the right ones, the way the renumbering
  precedents annotate | leave the entry and correct only the PR body, where a reader is
  standing today
- Chose: edit H-0290's two sentences in place, since the entry is this pull request's own
  unmerged work, and answer the review on the pull request
- Why: an annotation is for a claim that was TRUE when published and the tree moved -- the
  renumbering precedents annotate exactly that -- and these two sentences were never true:
  no commit ever emitted `same-digit`, so an annotation would immortalize a fiction the
  entry told about its own code, and the log's contract is that a reader can go and look.
  H-0290 is not in `main`; nothing outside this branch has read it, and a review comment is
  the designed moment to fix a PR's own record -- #433's read-back discipline exists because
  merged claims are immutable, not as a rule that an unreleased entry may not be corrected
  before release. The second sentence needed the same pass for a reason the review did not
  name: after the coordinate-only rule, "same-digit collisions" would have described
  accepted drift as refused, so it names the collision that remains (`a shared-digit
  collision over two different decisions`). What lost: in-place correction leaves no trace
  of the wrong tokens in the log itself -- the audit trail is this entry plus the review
  thread on #460, and anyone who read the pre-correction branch text will find the record
  quietly different; and `main` advanced while this PR sat, so if another branch's copy of
  H-0290's sentences merged first, the union's own `id-collision` refusal on the differing
  entry is the loud failure that surfaces the clash, which is the designed path, not a
  silent one.
- Checkpoint: fa8e253

## H-0296 · `make verify` inside a dispatched tick reddened the allocator-journal legs on every branch and the same inheritance had been journalling 28 fixture rows into the operator's live supervisor journal since 16 Nov: pin each fixture arm, clear the door once, or narrow the allocator's guard?

- Question: the tick dispatch exports `FACTORY_LOG`, `FACTORY_TICK_UNIT` and `FACTORY_TICK_BRANCH` so journalled allocations carry attribution (`factory/factory.sh`, `factory/common.sh`), and this suite runs inside that environment whenever the timer ships a unit. The journalling guard at `factory/next-decision-id.sh:897` "${FACTORY_TICK_UNIT:-}" -- then fires for fixtures whose entire question is the bare run: `a bare run journals nothing` reads its own fixture log holding a `DECISION-ID` line, and `control: one note can suppress the other` reads its planted script as blind-keeping because the journal ack sentence `next-decision-id: journalled DECISION-ID D-0003 (REFRESH-BLIND 0s union)` contains the very `REFRESH-BLIND` string the leg greps in stderr. Both legs are green in CI and red for exactly the actor that has to ship against them -- measured at `b6b8a55` in a dispatch shell, 866 passed / 2 failed, and red identically in a serial rerun on an otherwise idle machine, which retired the contention theory I first tried. The second cost is visible in the operator's live journal: 28 rows for id `D-0086` sit in `factory/log/supervisor.log` from the ticks of 16-18 Nov beside the lines the end-of-tick `DECISION-ID-UNEARNED` comparison reads, while trunk's real ceiling is `D-0085` and no `## D-0086` entry was ever committed -- rows journalled as if a unit had filed them, for allocation answers no unit ever filed, written by unit-attributed bare runs under the same exported environment. The suite's own fixture writes mostly stay in the fixture box, because line 362 re-points the inherited `FACTORY_LOG` at `$work/halt` before the allocator legs run: inside the suite the inheritance corrupts verdicts, outside it the same fooled guard corrupts the record.
- Options: pin both arms of `dpn_alloc_run` with `env -u FACTORY_TICK_UNIT -u FACTORY_TICK_BRANCH` before setting each arm's own values (the shape the ticket prescribed) | clear the attribution variables once in the suite preamble, at the door every fixture passes through | the two together: the ticket's pins in the fixture AND the door scrub for every other call site | teach `next-decision-id.sh` to distrust ambient attribution (refused before choice: the guard IS H-0195's attribution mechanism, and an allocator that second-guesses its caller would undo the exact mechanism #345 needed)
- Chose: the two together: the ticket's pins in the fixture AND the door scrub for every other call site
- Why: the two guards are independent and the suite now proves each one bites, by mutant. Deleting only the door unset leaves every dpn leg green -- the arms' `-u` pins break the guard's conjunction on their own -- while `control: one note can suppress the other` goes red again, because its runner `alloc_run_one` is one of those unpinned call sites and the ack sentence re-enters its grep; deleting the door unset AND the bare arm's pins brings `a bare run journals nothing` down as well, reproducing the ticket's exact two FAIL rows. That pairing is also the answer to why one guard is not enough: the door covers call sites the suite grows, the pins cover the fixture whose arms must not depend on where they were called from. Three false leads to own: the first cut of the door guard sat ABOVE `. common.sh`, which re-defaults `FACTORY_LOG=${FACTORY_LOG:-$FACTORY_DIR/log}` at load, and the suite's own new probe caught that half-closed door on its first dirty run -- a guard placed by reflex, caught by the leg written for it; the `dpn_mut` engine takes anchor-plus-whole-line, not a substring replace, and the first count-leg mutant was written in sed syntax it cannot accept; and the missing leg I added on the way (`a unit answer journals exactly one line`, with a duplicated-write mutant control `the count leg can bite` requiring the count to move to 2) exists because #425's own repair lesson says a leg satisfied by shape rather than number certifies the environment -- `a unit answer journals itself` greps for existence and would have passed happily on a double write. The witness runners needed two isolations, and the suite itself authored the second one: the first runner exported `FACTORY_DIR` at the primary checkout and both mutants came back with 19 label/halt failures no plant wrote; removing that export left 3, and the FAIL bodies named the cause -- the halt/negation/porcelain scanner legs grep the repository for `*.sh`, which matches the mutant copy sitting in `factory/` (dot does not spare a grep `--include` glob), and their `grep -v 'factory/selftest\.sh:'` exclusion does not spare a copy under another name, so the suite correctly refused the unguarded mutant as a second shipped script. The plants were re-cut with the mutant named `*.txt` and run under scratch journals, and the deltas are the claim: the door mutant fails exactly `probe: the tick attribution is scrubbed at the door` and `control: one note can suppress the other` (876 passed / 2 failed, rc 1); the both-arms mutant adds exactly `a bare run journals nothing` (875 / 3, rc 1). One witness on that run was invalid and re-run: my runner's mutB `sed` lacked `-i`, so it printed the mutated source to stdout instead of writing it, the suite ran unmutated, and the log read 876/0 -- a green mutant. The re-cut run prints its own preflight before executing (`door-lines-left=0 env-arms-left=0 diff-lines=5`), so an unmutated witness now fails at the plant step instead of passing as a verdict. What lost: narrowing the allocator guard (the refused option), pinning only the two dpn arms (leaves the journal-writable call sites open, which is where the 28 rows came from), and trusting placement -- the first guard placement was wrong and only the probe's red said so.
- Checkpoint: bc2ada7
## H-0297 · the shipped arbiter met its first live seam and refused it for a class no fixture had: nine citations whose anchors the merge made ambiguous -- does a conflict tick guess a home, take one parent whole, or widen each anchor until the merged tree holds it uniquely?

- Question: `origin/main@b6b8a55` landed on this branch as five commits over six files. The union arm took the seam cleanly -- H-0293's coordinate-only accept retired the same-direction refusal that dogfooding had hit -- and then the re-point pass filed nine hard rows and the arbiter refused with `reason=anchor-debt`: four anchor tokens had gained second and thirteenth homes in the merged files (H-0216/0219/0223's `factory_decision_provenance` on 2 lines, H-0240's `--json state,closedAt` on 2 and `factory_ledger_now` on 13, H-0248/0268/0279's *the block's worst answer is a quiet one* on 2). The machine's rule is that a re-aim lands only on a unique line; the refusal is correct and the tick still has to deliver a merge.
- Options: pick one of the sitting lines per refusal by proximity (a guess wearing a merge) | take one parent's log whole (retires entries the other side paid for, the class every sync entry in this log refuses) | adjudicate each refusal by reading its citing sentence against the merged bytes, widen the anchor until the tree holds it uniquely, re-run the shipped repoint and the shipped gate over the result
- Chose: adjudicate each refusal by reading its citing sentence against the merged bytes, widen the anchor until the tree holds it uniquely, re-run the shipped repoint and the shipped gate over the result
- Why: the four widenings, each measured on the merged bytes. The provenance name sits on main's new documenting comment and on the call-site comment; the three carriers' sentences name the call's check, so each pointer moved to `factory/factory.sh:1868` "id whose provenance nobody saw" -- the comment line the call stands under. `factory_ledger_now` sits on 13 lines, so H-0240's TICK-DONE pointer moved one line up to `factory/factory.sh:2037` "TICK-DONE $unit see", the unique journal line its sentence names. H-0240's gh-read pointer gained the continuation backslash -- `factory/factory.sh:1992` "--json state,closedAt \" -- which exists only on the code row, not on the comment the name's other candidate is. The triple-cited precondition widened to `docs/factory.md:3014` "printed because the block's worst answer is a quiet one", which excludes the other home at 2765: a later sentence quoting the phrase to attribute it -- the same adjudication H-0248's row records for the same pair of candidates. One false lead died inside the resolver: the first replay wrote the backslash doubled and the shipped repoint refused it as sitting on 0 lines -- the refusal naming the true count is what caught the escape error, a refusal leg earning its keep on the human's own edit. The whole hand-off was scripted (union, the four replacements at exact counts, repoint to a fixed point) and run in a throwaway rehearsal tree before this merge was started; `cmp` of the rehearsal's committed merged log against the live tree's after the real refusal is empty, so the hand-off is deterministic machinery that a later sync can replay, not a feel.
- Checkpoint: 2951940
- Effect: the merge commit carrying this entry. Live refusal first: rc 1 and H-0292's restored contract on real bytes -- `git status --porcelain` kept the five clean-merged files exactly as the merge had staged them and the conflicted log conflicted at 43 `^<<<<<<<` rows, nothing written by the refused plan. After the hand-off: 0 unmerged index rows; the union seated 29 seam rows from ours and 12 from theirs and re-took 40 digit-drift coordinates from the merged tree; the repoint pass re-aimed 53 pointers to a fixed point (a second round changed nothing); `python3 scripts/check-decisions.py` rc 0 -- 357 entries, 1164 citations, 583 owing an anchor, the recorded debt unmoved, 0 refused -- measured before this entry was appended; the nine adjudicated rows and the four widenings are the only human content in the merged log. What lost: the proximity guess, both wholesale logs, and merging without the rehearsal -- retired by the doubled-backslash refusal rather than by taste. Disclosure: the allocator answered H-0296 to this branch too, because an allocated-but-uncommitted id lives only in the journal while the union reads logs and refs; H-0296 was already checkpointed for `issue-425`'s fixture repair, so this entry takes H-0297 and names why the numbers between the logs are not the whole allocation state. No merge, no label, no reviewer ask, no issue write beyond this branch and pull request.
## H-0298 · The union arm met its first live `id-collision`: both parents had edited one entry rather than two competing
  ones -- does the conflict tick take one parent's row whole, take the parent whose anchors the merged tree still opens,
  and who audits the re-aim the fixed point performs?

- Question: `origin/main@912de5e` landed on this branch as twelve commits over six files and `factory/DECISIONS.md`
  conflicted again at 43 rows. The plan-only verb raised exactly one `id-collision` -- H-0216 -- and six neighbours
  (H-0219/0223/0240/0248/0268/0279) carried edits from both parents. Reading both blobs showed the seven rows are one
  entry per id on each side, not two competing decisions: ours held this branch's re-aim of the coordinates against the
  pre-#460 tree, theirs held H-0297's adjudicated widenings against the merged tree. The shipped fixed point then re-aims
  every coordinate onto the merged bytes anyway, which raised a second question H-0297 had not met: when an anchor owns
  several homes, which home does a re-aim owe?
- Options: take ours for the seven (retires the adjudicated widenings, and the fixed point re-derives the coordinates
  either way) | take theirs for the seven (retires the coordinate spellings of the pre-#460 tree, which the fixed point
  recomputes from the merged bytes) and arithmetic union for everything else, audit every re-aim the fixed point made by
  occurrence ordinal, and redo the merge under checkpoint discipline rather than disclose around it | take theirs and
  trust the fixed point's first-home landings as they come, shipping with a disclosed pointer list nobody re-opened |
  disclose the merge that started without its checkpoint instead of redoing it
- Chose: take theirs for the seven (retires the coordinate spellings of the pre-#460 tree, which the fixed point
  recomputes from the merged bytes) and arithmetic union for everything else, audit every re-aim the fixed point made by
  occurrence ordinal, and redo the merge under checkpoint discipline rather than disclose around it
- Why: the union seated 289 entries -- 208 identical, 10 ours-only, 7 theirs-only, 57 coord-larger (digit drift over
  fold-equal text), 7 author-theirs, zero fallbacks, so no row needed a judgement the measurements could not state. The
  fixed point re-aimed 185 drifted anchored citations in two passes; the audit flagged sixteen, three were false alarms
  (the triple-cited precondition anchor really does end in the target row's own continuation backslash, which is what the
  gate opens and my probe truncated) and four were real. H-0261's SKIP guard: coord-larger passed ours' number through
  and the loop landed the pointer on the first of its two homes `95bab659:factory/selftest.sh:1065` "TMPDIR is inside a work tree"
  -- a sibling guard, while the entry's leg stood at the other. H-0259's two anchors each own two homes and both parents cited
  the second occurrence, so coord-max plus first-home silently changed the ordinal: the pointers moved to
  `factory/selftest.sh:8072` "aimed at the guard, not" and `89e94126:factory/selftest.sh:8101` "negated_status_refused". The fourth
  belongs to #460: H-0297's own repoint wrote `factory/factory.sh:2037` "TICK-DONE $unit see" for both of H-0240's tail
  pointers and silently retired the ledger one, and the merged tree restored it at `783666b7:factory/factory.sh:1746` "factory_ledger_now".
  What lost: coord-max plus first-home as a trusted rule -- it is not ordinal-preserving over
  repeated anchors, and only the per-citation audit could see that; the audit now stands as procedure in this log, not
  only as an Effect.
- Checkpoint: 5734594
- Effect: the merge commit carrying this entry. The live order went wrong first: the merge started before its checkpoint
  existed -- the thing this log's own rule forbids -- so it was aborted and replayed scripted from saved blobs (union,
  the one pre-repair, the gate fixed point, the three post-repairs), and `cmp` proved the replayed log byte-identical to
  the audited first resolution and the five clean-merged files byte-identical to what the first merge had staged; the
  replay was only safe because the hand-off was scripted, which is what #460's rehearsal discipline is for. After the
  replay: 0 unmerged index rows; `python3 scripts/check-decisions.py` rc 0 -- 359 entries, 1168 citations, 583 owing an
  anchor with the debt unmoved and the NOT judged clause cleared (the 185 drifted rows had sat in the unjudged bucket),
  0 refused -- measured before this entry was appended. Allocator: `./factory/next-decision-id.sh --prefix H` answered
  H-0298 after `git fetch --prune origin`, journalled `REFRESH union`, no `PENDING`, no `REFRESH-BLIND`; H-0296 stays
  closed because `refs/remotes/origin/issue-425` carries its heading, read with git grep over the refs. No merge, no
  label, no reviewer ask, no issue write beyond this branch and pull request.

## H-0299 · The union arm met its second live seam on this branch: 67 hunks, eight same-id rows both parents had
  re-quoted, and eight refusals whose anchors the merge made ambiguous -- does the tick pre-patch the stages so the
  tool's own three-way can run, and who names the home when the merged tree holds the anchor twice?

- Question: `origin/main@00012e7` landed on `issue-425` as a 67-hunk conflict in `factory/DECISIONS.md` alone -- 8 paths
  changed, 2494 insertions. The plan-only verb raised `id-collision` rows one refusal at a time (H-0216, then H-0219), so
  all remaining collisions were enumerated over the three index stages directly: 52 entries carried a same-id claim from
  both parents, 8 of them differing by more than coordinate digits. After each was adjudicated, the union then refused
  with `reason=anchor-debt`: 8 citations whose anchor sits on 2 lines of the merged tree -- the H-0297 class, arriving
  before any fixture for it ran here.
- Options: take one parent's log whole (retires entries and gates the other paid for -- the class every sync entry here
  refuses) | abort and hand the seam to a person with the conflict in place (the tool's own tie-break) | adjudicate every
  seam row and every refusal against the merged bytes, pre-patch them into both stages, and let the shipped tool,
  unchanged, decide the union it can still decide
- Chose: adjudicate every seam row and every refusal against the merged bytes, pre-patch them into both stages, and let
  the shipped tool, unchanged, decide the union it can still decide
- Why: the eight seam rows split 5 ours / 3 theirs, and the split is the anchors' verdict, not a preference: a row wins
  on the side whose quoted anchor the merged tree holds uniquely, because the other side's row would ship a pointer the
  reader cannot open. Ours won H-0216 -- main's quoted `PMUT_ANCHOR=$anchor awk` appears twice in the merged
  `factory/selftest.sh` while ours' line opens uniquely at `factory/selftest.sh:4053` "Anchor and line arrive through ENVIRON"
  -- and likewise H-0229 (ours' `LOG-AT` journal fragment appears once, main's padded `.000000+00:00` variant twice),
  H-0243, H-0259's leg row, and H-0261 (theirs quoted the printf prefix shared by both SKIP guards, ours the
  `'an unreadable` tail). Theirs won H-0219 and H-0223, where main's row quotes `factory/factory.sh:1868` "id whose provenance nobody saw"
  -- 1 occurrence across the file -- while ours anchored the same pointer on the function name `factory_decision_provenance`,
  which matches 2 lines, and H-0268, whose row
  carries main's docs re-quote AND main's `#346` re-aims: taking ours there would have silently retired both. The eight
  refusals were sent home by reading their own sentences. Three carriers of the escalation-label fixture row cite it as
  the fixture and H-0206 says in words its pointer names the first of the two byte-identical homes, so all three were
  seated at `783666b7:factory/selftest.sh:10466` "FACTORY_ESCALATION_LABEL=plock-awaiting-a-person". H-0230's bare citation is the leg,
  `783666b7:factory/selftest.sh:23586` "busy_guard_refuses_a_live_tree" "busy_guard_refuses_a_live_tree", while its second citation quotes the definition line, which the
  shipped repoint seats uniquely at `factory/selftest.sh:24526` "busy_guard_refuses_a_live_tree() {". H-0298 had already
  adjudicated its own three in its Effect text -- "both parents cited the second occurrence" seats
  `89e94126:factory/selftest.sh:8101` "negated_status_refused" and `factory/selftest.sh:8072` "and the leg is aimed at the guard", and its
  TMPDIR citation names the first home on purpose, so `95bab659:factory/selftest.sh:1065` "TMPDIR is inside a work tree" moves as a
  number with its anchor untouched. That move is legal only because the shipped gate accepts an anchor that is on the
  cited line even when it sits elsewhere too -- #440's accepted-indeterminate class, 70 of 343 at filing -- and because
  repoint demands uniqueness only of rows it must move, not of rows already true; a tick inventing a coordinate for a
  refusal the gate would accept is the same guess wearing a stricter tool.
- Checkpoint: 910c160047b17d768232af78208733007189304f
- Effect: measured on the staged union. `python3 scripts/merge-decisions.py` exits with `UNION entries=290 ours=1
  theirs=29 drift=0 repointed=129 files=1` -- `DECISIONS.md` carried no conflict and no re-aim. 0 conflict markers;
  `python3 scripts/check-decisions.py` reads rc 0 and `POINTER_DEBT` holds at 583, the value both parents ship, so no
  anchor was lost to buy the green. Every seated pointer was opened on the merged tree: 9986, 22238, 22084, 7810,
  7699 and 1065 each hold their quoted anchor. The union is a fixed point: re-running the shipped `repoint` over the
  staged blob moves 0 rows and raises 0 refusals. Two blank-line-at-EOF rows arrived from main's auto-merge
  (one at `NEXT.md`'s EOF, one at the log's); the log's disappears under this entry and `NEXT.md`'s is removed, whitespace only. One
  false lead died in the verification: my first probe reported H-0268's `#346` re-aims as lost because it read the
  truncated head of a separator rule -- the anchors stand at the end of the rows the tool re-aimed main's numbers onto
  (23379, 23767); a probe that reads a line's first 80 columns is not a probe of that line.
- What lost: ours' five seam rows lose their anchor wording where main widened it (the `PMUT_ANCHOR` pair, the padded
  journal variant, the printf prefix, and the `:1290` quotation -- quotable on these bytes, none uniquely openable),
  and theirs' three lose theirs; no entry, gate or product line is retired by either direction, since each seam row
  chose a wording, not a decision. What also lost: the refusal-by-refusal loop -- with same-id residue a `--plan-only`
  round costs minutes, so the enumeration over all three stages came first here; the truncation bug in its first draft
  (3-char id slices) was caught by re-reading the ids before any conclusion rested on them.
## H-0300 · a tick killed at the ceiling after it pushed journaled exactly like one that never started: does the failure arm ask the delivery question, and what may that read not be allowed to change?

- Question: 14 Nov, `conflict:382` was dispatched 15:47:06Z and stopped 16:32:07Z at the 2700s
  ceiling. The journal's whole account of it is `TICK-FAILED unclaimed:382 exit=124` plus a reason
  extracted from the first error line; what was true at that instant, re-read from the API later, was
  PR #382 OPEN at head `5e24bb0` with green checks -- four commits all pushed, `make verify rc=0`
  twice in its own log, death arriving during the tick's post-push verification. #247 had put the
  `gh pr list --head` read-back on the `exit=0` arm only, because a clean stop can deliver nothing;
  the mirror shape was unmaintained. Does the failure arm ask the same question, and does a `pr=<n>`
  on a failure line mean anything a reader may act on?
- Options: leave the arm mute and tell readers to open the 245 KB tick log | ask the question but
  promote the tick to success (`exit 0`, or a `TICK-DONE`-shaped verb) when a pull request is found |
  ask it as a sibling `TICK-DELIVERY` line that changes nothing else, with the read's postures ported
  from the exit=0 arm: the same class whitelist, the same `--head ""` refusal, the same
  TICK-UNCHECKED polarity for a read that fails
- Chose: ask it as a sibling `TICK-DELIVERY` line that changes nothing else, with the read's postures
  ported from the exit=0 arm: the same class whitelist, the same `--head ""` refusal, the same
  TICK-UNCHECKED polarity for a read that fails
- Why: the question the queue actually asks after a dead tick is "is there work to redo?", and only
  the API knows -- `pr=382 head=5e24bb0 mergeable=MERGEABLE` answers it in one line, while muteness
  makes delivered work indistinguishable from never-started work, which #247 already measured as
  re-ticking cost. What must NOT move: exit stays 4, `TICK-FAILED` stays the verb, and a pull request
  opened by a dying tick may be half-verified, so the line sends the reader to the pull request
  instead of declaring success. The port measures its capture form rather than inheriting it:
  `factory/factory.sh:1988` "`cmd || rc=$?`, never `if ! cmd; then rc=$?`" -- the first port used the
  negated form and answered a FAILED read with `pr=none`, re-measured here (`gh(){ return 8; }` under
  `set -euo pipefail`: negated capture `rc=0`, `||` capture `rc=8`), and a standalone probe caught it
  as a `pr=none` line on a payload whose gh stub exited 8.
- What lost: the failure arm's one-line simplicity (a failed tick now prints two journal lines in the
  gated classes), and one `gh pr list` per failed pull-request-classed tick -- minutes apart at
  worst, bought against a 245 KB log per mis-read unit.
- Checkpoint: 94efeda
- Effect: `factory_delivery_after_failure` at `factory/common.sh:5971` "factory_delivery_after_failure() {"
  and its one call line at `783666b7:factory/factory.sh:1860` "factory_delivery_after_failure "; standalone polarities (open PR / empty / gh-exit-8 / checks_failing /
  empty branch / 137) all correct under `set -euo pipefail`. The legs that run it as a process, and
  the full-suite numbers, are recorded by the test commits on this branch.

## H-0301 · `PRESERVED` called four already-pushed commits "at risk" and recited a recovery recipe for a ref the remote already held: may the bundle stay while the claim moves to a `pushed=` field?

- Question: 14 Nov, `conflict:382` journaled `PRESERVED …/branch-conflict:382-5e24bb0.bundle (4
  commit(s) on issue-311 at 5e24bb0 ahead of origin/main) -- recover with …` while all four commits
  sat on `origin/issue-311` at the same oid (measured at the time: local `5e24bb0` ==
  `origin/issue-311 5e24bb0`). `factory_preserve_unpushed` measured the branch against
  `origin/$FACTORY_BASE` only and never consulted `origin/$branch`, so pushed work and the-only-copy
  work produced byte-identical sentences. The function's name is a promise the code did not check.
  Does the bundle stay -- it has earned its keep -- and what exactly does the new field owe?
- Options: stop bundling when `origin/$branch` holds the tip (a force-push the next morning finds
  nothing, and the harness has burned this project before) | keep bundling and add a boolean pushed
  true or false, answering "does the remote hold this very tip", with `pushed=unknown` when the
  push-state read itself fails | keep bundling and add a per-commit field pushed=N at the remote
  oid (a count and an oid) | keep bundling and re-word `at risk` only when the remote agrees (prose
  without a field, invisible to a grep)
- Chose: keep bundling and add a boolean pushed true or false, answering "does the remote hold this
  very tip", with `pushed=unknown` when the push-state read itself fails
- Why: bundling both cases is what the belt-and-braces history pays for -- a 13 956-byte bundle of
  pushed work is the cheapest force-push insurance the harness owns -- so the defect is the CLAIM,
  not the artifact. The field must be boolean because the next reader's question is "is this the
  only copy?", which is yes/no and greppable; a count would still need the tip comparison to answer
  it. `unknown` rather than `false` on a failed read is #228's polarity, and here the stakes are the
  reversed sign: `false` is the at-risk claim, and an unreadable ref must not manufacture one. The
  comparison is `rev-parse branch` vs `rev-parse refs/remotes/origin/branch` -- equality of tips, not
  ancestry -- because "the remote holds this work" means THIS tip; a remote stopped three commits
  back is `pushed=false (origin/… is at <oid7>, not this tip)` and says so.
- What lost: the old sentence's self-sufficiency (the bundle line grew one field and one clause);
  two `rev-parse` calls per preserve, against a `git bundle create` the same call already pays for;
  and the comfort that `PRESERVED` once meant one single thing.
- Checkpoint: 630102d
- Effect: the push-state read at `factory/common.sh:5374` "local local_tip=''" whose logged sentence at
  `factory/common.sh:5424` "ahead of origin/$FACTORY_BASE; $pushed_desc) -- recover with". The push-state polarities
  measured against bare-origin fixtures -- equal tip after fetch `pushed=true`, stale remote
  `pushed=false (origin/issue-902 is at 3435c4b, not this tip)`, no remote-tracking
  `pushed=false (no remote-tracking origin/issue-902 in this tree)`. The process legs are recorded
  by the test commit on this branch.

## H-0302 · The cause extractor quoted a passing guard as the reason of death -- `:: fatal close pattern, must be 0: 0`: may it drop a token line only when the line states its own expectation AND its observed number satisfies it?

- Question: the failure-cause pipeline takes the LAST line of the tick log matching
  `error|fatal|panic|denied|failed|refused|cannot|no such file|not found|traceback` and publishes it
  after `::`. 14 Nov, `conflict:382` journaled `TICK-FAILED … :: fatal close pattern, must be 0: 0`
  -- the closing-verb guard's own PASSING echo, where "fatal" is the unit's adjective for the guard
  that must never fire and `0` is the count proving it never did. Measured against the log on disk:
  175 lines match the token set, the pick sits at line 3002 of 3004, and the shipped pipeline still
  reproduces the pick exactly (`fatal close pattern, must be 0: 0`). The last token match in a
  well-behaved tick's log is precisely where its verification echoes live. How much may the
  extractor distrust a match without throwing away real causes?
- Options: drop any line containing a satisfied-expectation pair (`must be N: N`, `expected N, N`,
  `want N = N`) and take the last survivor | drop those pairs AND prefer the last line whose token
  is in predicate position (a Go/Python error form, `exit status N`, a traceback header) over any
  line that merely contains the word | whitelist exact error prefixes only, dropping everything else
  | leave the extractor and fix the unit's echo wording (every unit in the fleet would have to
  agree on wording the harness does not enforce)
- Chose: drop those pairs AND prefer the last line whose token is in predicate position (a Go/Python
  error form, `exit status N`, a traceback header) over any line that merely contains the word
- Why: the first option died on its own probe. Against the real log the pair-filter alone answered
  with a SECOND guard echo, `the sentence that should be there, "679 passed, 0 failed": 3` -- `failed`
  is itself a token and echo numbers are not always an expectation pair -- while the real
  `Error: Permission denied: shell` sat above it. Two tiers fell out of the ticket's own wording:
  predicate-position lines (tier 1) outrank bare token presence (tier 2); the answer is the last
  tier-1 line, or the last tier-2 line when nothing reaches tier 1, which keeps the pre-change
  behaviour for logs whose only failure line is prose like `the build script refused to continue`.
  The sentinel `no failure line found (every failure-token line was a satisfied expectation)` fires
  only when every token line was dropped -- quoting nothing beats dressing a green check as a
  reason. A satisfied pair means DROPPED even when the line also holds a real error word:
  the pair is evidence the line is an echo, and the next candidate above is exactly what the
  banner lesson trained us to reach for.
- What lost: one real cause for a pathological unit that prints its ONLY failure and its satisfaction
  on the same line (the pair drop takes it; the journal then says the sentinel rather than a cause);
  a tier-1 regex tuned on measured shapes (`gap is:` once matched a dropped `denied[: ]`-style form
  and was deleted, false-positive discipline over coverage); and the extractor's beautiful one-line
  grep.
- Checkpoint: df154fc
- Effect: the token capture at `factory/factory.sh:2075` "grep -aiE '(^|[^[:alnum:]])(error|fatal|panic"
  and the tier-1 predicate at `factory/factory.sh:2101` "if (tolower($0) ~ /error:|exception|panic:".
  Polarity matrix measured on planted logs and the real one: passing echoes after a real
  FileNotFoundError quote the FileNotFoundError; all-satisfied echoes produce the sentinel; a bare
  prose token line still quotes at tier 2; the real `conflict:382` log now answers
  `Error: Permission denied: shell`. The process legs are recorded by the test commit on this branch.

## H-0303 · the shipped union met its seams live for the third sync in a row: seven same-id rows whose anchors the merge had single-homed on one side, and ten anchor-debt rows whose homes only the citing sentences could name -- does the tick pre-patch adjudicated rows into both stages, and what does each seat owe?

- Question: 19 Nov, PR #463 read `CONFLICTING/DIRTY` because `origin/main@00012e7` (the #462
  merge, carrying H-0296..H-0299 and its repoint) landed on this branch's H-0300..H-0302 work --
  five commits, and `factory/DECISIONS.md` was the only conflicted path. The first live run of
  `python3 scripts/merge-decisions.py` refused `reason=id-collision ... H-0216`; the loop H-0299
  measured (one refusal per `--plan-only` round costs minutes) was skipped, and all residue was
  enumerated over the three index stages directly: seven same-id collisions (H-0216, H-0229,
  H-0240, H-0243, H-0259, H-0261, H-0298), clean same-side edits elsewhere, and after those were
  adjudicated a second class: ten `anchor-debt` rows whose anchors sit on 2 lines of the merged
  `factory/selftest.sh`. Does the tick pre-patch its adjudications into both stages so the
  shipped tool still decides everything it can decide, and what makes a seat a reading rather
  than a guess?
- Options: take one parent's log whole (retires entries and gates the other paid for -- the
  class every sync entry here refuses) | `--theirs` the file or trust git's hunk alignment (the
  same refusal by another route) | hand-write the merged log (a chimera risk and 135 re-aims by
  hand) | adjudicate every seam row against anchor uniqueness on the merged bytes and every
  refusal against the citing sentence, pre-patch both index stages, and let the shipped tool,
  unchanged, union what it can still union
- Chose: adjudicate every seam row against anchor uniqueness on the merged bytes and every
  refusal against the citing sentence, pre-patch both index stages, and let the shipped tool,
  unchanged, union what it can still union
- Why: a seam row wins on the side whose quoted anchor the merged tree holds uniquely, because
  the other side's row would ship a pointer the reader cannot open -- the split is the anchors'
  verdict, not a preference. All seven landed theirs-side: H-0216 (ours quoted
  `PMUT_ANCHOR=$anchor awk`, 2 occurrences merged; theirs' ENVIRON comment is the unique line at
  `factory/selftest.sh:4053` "Anchor and line arrive through ENVIRON"); H-0229 (ours quoted the
  padded journal fixture, 2 occurrences; theirs' anchor
  `factory/selftest.sh:23352` "h factory.sh[1]: 2026-11-12T10:00:01Z LOG-AT" is the unique line);
  H-0259 (ours' short
  `aimed at the guard` matched both SKIP-guard lines; theirs' longer anchor
  `factory/selftest.sh:8072` "and the leg is aimed at the guard" is the unique line); H-0261 (theirs' `'an unreadable` tail is the unique printf line
  at `factory/selftest.sh:14505` "SKIP %-34s $TMPDIR is inside a work tree\n' 'an unreadable" while ours' forms
  matched both SKIP guards, and the sibling `a directory that is no repo` row already held its
  cited line). H-0240 and H-0243 were NOT anchor-unique on either side of every row -- they were
  adjudicated as digit twins first: word skeletons identical, every differing row carrying an
  anchored citation (9 of 9 and 8 of 8), so repoint re-verifies the survivor on the merged tree
  whichever way it goes, and theirs won the rows that were decidable (H-0240's unique comment
  already true at its cited line; H-0243's `ix_shape` anchor unique where ours' triage-stage
  anchor matched 3). H-0298 was whitespace: both parents hold one trailing blank, ours' stage
  carried two, and the fold kept theirs. The ten `anchor-debt` seats were read, not numbered:
  the escalation-fixture line was duplicated by main's claim fixture -- two byte-identical
  `FACTORY_ESCALATION_LABEL=plock-awaiting-a-person claim_rows` lines -- and the citing
  sentences name the earlier home (H-0299's own Effect says all three carriers cite it as the
  fixture and "names the first of the two byte-identical homes"), so H-0179, H-0206, H-0210 and
  H-0299 were seated at `783666b7:factory/selftest.sh:10466` "FACTORY_ESCALATION_LABEL=plock-awaiting-a-person";
  H-0230's sentence distinguishes its two rows ("guard leg ... calling the definition at"), so
  the bare anchor sits on the leg `783666b7:factory/selftest.sh:23586` "busy_guard_refuses_a_live_tree" "busy_guard_refuses_a_live_tree"
  and the `() {` anchor needed no seat -- unique, and repoint took it to
  `factory/selftest.sh:24526` "busy_guard_refuses_a_live_tree() {" by itself; H-0298 says in
  words "both parents cited the second occurrence", so the negated-status leg is seated at
  `89e94126:factory/selftest.sh:8101` "negated_status_refused" (and H-0259 and H-0299's rows with it,
  same pointer, same sentence). Every seat is legal only because the shipped gate accepts an
  anchor that sits on the cited line even when it sits elsewhere too (#440's
  accepted-indeterminate class), and repoint demands uniqueness only of rows it must move --
  a tick inventing a coordinate for a refusal the gate would accept is the same guess wearing a
  stricter tool. `scripts/merge-decisions.py:474` "def repoint(label, text, read, index, stats):"
  remained the only re-aim authority; nothing here wrote a coordinate the gate did not verify.
- What lost: ours' six seam wordings (the `PMUT_ANCHOR` quotation, the padded journal variant,
  `$proc_fix/pr-head.json`, the triage-stage fragment, the short `aimed at the guard`, and the
  short printf row -- all quotable on the merged bytes, none uniquely openable); no entry, gate
  or product line was retired in either direction, since each seam row chose a wording, not a
  decision. Also lost: H-0299's and H-0298's bare prose numbers (`9986`, `22238`, `22084`,
  `7810`, `7699`) now read as what they are -- measurements at that merge -- while their
  `path:line` citations carry this merge's seats; the published entries were NOT edited (the
  H-0237 class, disclosed rather than silently corrected), and this entry's own pointers are the
  merged tree's.
- Checkpoint: cb5abcf
- Effect: measured on the staged union before this entry was appended. Live refusals first:
  `UNION-REFUSED reason=id-collision ... H-0216` on the untouched merge, then the residue
  census (7 collisions; 16 ours-only-edit, 3 theirs-only-edit, 45 drift accepted by the tool;
  fresh ids clean both sides: ours H-0300..H-0302, theirs H-0296 and H-0299), then ten
  `anchor-debt` rows after the collisions were seated into both stages (`git hash-object -w` +
  `git update-index --index-info`, stage 2 and stage 3). Final run:
  `UNION entries=294 ours=16 theirs=3 drift=44 repointed=135 files=1`, exit 0. Marker census
  `grep -c '^<<<<<<< HEAD$'` answers 0 and the 13 surviving `<<<<<<<` rows are all quoted prose
  inside earlier entries. Zero-loss census on digit-folded non-blank rows added since base
  `00012e7` against the merged tree: `NEXT.md` +71 ours/0 absent, +0 theirs; `factory/selftest.sh`
  +258 ours/0 absent, +131 theirs/0 absent; `factory/DECISIONS.md` +176 theirs/0 absent,
  +254 ours/6 absent -- and all six are the adjudicated seam wordings, so the only content this
  merge retired is the six quotations above. `bash -n factory/selftest.sh` rc 0.
  `python3 scripts/check-decisions.py` on the resolved tree rc 0 -- 365 entries across 2 logs,
  1189 `path:line` citations, `eacdaa9:scripts/check-decisions.py:771` "POINTER_DEBT = 583" unmoved
  where both parents ship 583, 0 refused -- no anchor was traded to buy the green. The
  allocator was asked before the checkpoint (`H-0303`, `REFRESH 145s union`, no `PENDING`) and
  journalled both reads; its id appears in `NEXT.md`'s heading and in this heading's log. This
  entry adds one heading, 295 before arbiter. `make verify`'s verdict and the post-push review
  read are quoted in the pull-request body (#1180: an `Effect:` written before the gate runs is
  a prophecy).
## H-0304 · Six documented filing recipes name three labels this repository does not carry, and none
  of the three has a live synonym: substitute the nearest live name and record the mapping, drop the
  flag, or leave every recipe red?

- Question: #386 measured that all six `gh issue create` commands in `docs/issues-from-d-0058.md` and
  `docs/issues-from-d-0065.md` die at the label step: `gh` resolves every name against the
  repository's live set, so a recipe naming an absent one prints one stderr line, exits 1 and creates
  nothing -- and the ticket's own filing attempt paid for that twice, because a failed create carries
  no id and a retry that does not search by title first can double-file. What the ticket does not say
  is that no live name means any of the three: measured 19 Nov, `gh label list --limit 200 --json
  name` answers 18 names, four of them `area:*` and one `kind:chore`, and none of them `guard`,
  `testing` or `ux`. So every substitution is a claim about the taxonomy rather than a rename, and a
  silent one in a docs commit is how a recipe drifts a second time.
- Options: substitute the nearest live name per absent one and write the mapping in the commit and on
  the page | drop `--label` from all six commands and tell a filing human which names to add
  afterwards | leave the three names alone, as today, and let the gate this ticket also demands have
  nothing to witness outside its fixtures
- Chose: substitute the nearest live name per absent one and write the mapping in the commit and on
  the page
- Why: the third option goes first to tie-break 3 -- a recipe that cannot run is a promise the
  repository cannot keep, and it is the exact input this ticket was written about. The second was the
  tempting one and loses on its own success: with no `--label` left in `docs/`, the gate is a verdict
  computed over an empty census, so its green says nothing and its live-name leg survives only as a
  fixture. Tie-break 6 decided the mapping rather than taste: a label census over the tracker,
  measured 19 Nov, counts `bug` 62, `area:ops` 48, `area:core` 11, `area:ui` 10 and `kind:chore` 6,
  and the sites that settle each name are the issues about the same surface -- #294, #301 and #302 are
  the `testing/capture/` screenshot-and-manifest issues and carry `area:ui`, while #389 and #242 are
  harness-meta work and carry `kind:chore`. The mapping is therefore `guard` to `kind:chore` (a hole
  in a guard is maintenance of a checking tool), `testing` to `area:ui`, and `ux` to `area:ui` (both
  were words for the capture surface, and `ux` was never a claim about the product's user). `bug` was
  weighed for every row and refused here on purpose: the ticket asks that the commands run, and
  appending a class its author did not assert is an editorial claim about six issues that are not this
  tick's to make -- so both pages say in prose that a filing human adds `bug` to a row read as a
  defect, which leaves that call with the person who files.
- Checkpoint: be1a40ff95a6d231018c39699abaef8b118c9617
- Effect: `docs/labels.txt` (new) holds the 19 Nov live read, 18 names, C-sorted, and the set
  difference in both directions against a second fresh read answers empty on each side -- so the file
  is the set rather than somebody's recollection of it. `docs/issues-from-d-0058.md`: four commands
  take `kind:chore,area:ui`, one takes `area:ui`, plus the paragraph naming the file and the mapping.
  `docs/issues-from-d-0065.md`: one command takes `area:ui`, plus its paragraph. Re-derived after the
  edits by parsing every `--label` token in both pages against that fresh live read: ten names, ten
  `EXISTS`, `absent names remaining: 0`. No `gh issue create` was run to prove it, so the claim is
  name resolution -- the half #386 measured as fatal -- and not a live filing: opening an issue on
  this tracker to test a recipe is not a tick's move, and #1180 is the record of what a create that
  announces success is worth. Neither page is named by a citation in either log -- `python3
  scripts/check-decisions.py --citations` answers 0 for `docs/issues-from-d-0058.md` and 0 for
  `docs/issues-from-d-0065.md` -- so the twelve lines these paragraphs add move no pointer, and
  `Makefile` is untouched by this commit for the same reason: its anchored pointers are the gate
  commit's problem, not the mapping's. Anti-scope held: no label created or renamed, nothing in
  `.opencode/skills/factory/SKILL.md`, `factory/common.sh` or `factory/selftest.sh` touched, so #311's
  escalation name and #340's literal interpolation stand where those tickets left them.
- What lost: `testing` and `ux` collapse onto one name, so a reader can no longer separate "a check
  that does not check" from "what the operator sees" -- the distinction the two absent words carried
  and no live name carries; `guard`'s class survives only as the prose this entry and the two pages
  print. A queue that filters on any of the three names still finds nothing, which is #437's subject
  (a queue reading one label name absent from this repository) and is not repaired by relabelling six
  recipes. The substitution is also a claim rather than a fact: a person who thinks `guard` deserves
  its own label owes `docs/labels.txt` a refresh and owes these six lines an edit, because the gate
  takes its ground from that file.

## H-0305 · The six recipes name live labels as of `d1c472b`; what keeps them naming live labels through the next merge? Ground the gate in the API at verify time, in a checked-in list of the set, or in no ground at all

- Question: the repair is the easy half and it is already shipped; this decides whether it survives. A
  label gate is a function from a documented name to a SET, and the three candidate sets are not
  equally available where `make verify` runs. The live set needs a token and a network:
  `.github/workflows/ci.yml` carries no `gh auth` step and no `GH_TOKEN` — `grep -in
  'gh auth\|GH_TOKEN\|secrets\.' .github/workflows/ci.yml` answers nothing on this branch — so a
  verify-time API call is a skip on every CI run, which is the class #391 names "a gate that prints".
  The repository's own prose is what #386 measured false, so a gate seeded from a page's claim about
  its own labels is a mirror. And "no ground" refuses only the syntactically impossible, which none of
  the six was: each typed name is a well-formed label that simply is not there. The second seam is
  inside the gate. A census of every text file in the tree reads the gate's own source, whose docstring
  and fixtures quote the flag with `guard,testing` as its value — the exact needle — so
  self-exclusion is unavoidable, and
  an exemption keyed on a path string is one `cp` away from laundering anything.
- Options: call the API inside `verify` and keep no list, so the set is never stale and every CI run
  skips | keep `docs/labels.txt` as the ground `verify` reads offline, and ship the API read as an
  opt-in `--live` that refuses drift in either direction | ship no ground: refuse the shapes that can
  never be labels (an empty value, a name with a newline, a quoted list passed to a comma-list flag)
  and let names go unjudged | seed the ground from the pages themselves — the union of names the
  recipes already use
- Chose: keep `docs/labels.txt` as the ground `verify` reads offline, and ship the API read as an opt-in
  `--live` that refuses drift in either direction
- Why: the fourth option goes first, because it is the defect wearing the gate's clothes: seeded from
  the recipes, it returns clean on the six commands exactly as they were when #386 filed them, and a
  check that passes the broken state it was written for is not a check — the leg that witnesses this is
  the empty-ground leg, which refuses a ground file that holds no names rather than calling every
  documented name absent by construction. Option three is refused the same way: it cannot witness this
  ticket. The choice between one and two is a tie-break-3 trade between two measured failure modes.
  Verify-time truth buys a set that cannot be stale and pays for it in skips nobody reads: #443's fix is
  that a live arm's skip must be witnessed or a red check reads green, and this repository's CI has no
  credential to authenticate, so the only verdict CI would ever print is the skip. The checked-in list
  buys an offline, diffable ground and pays in staleness — which is why `--live` exists rather than
  being deferred: `--live` re-reads the API and refuses BOTH directions of drift (a name in the file the
  API has dropped, and a name the API carries that the file lacks, with the refresh command in the
  message), and where the API cannot be reached it prints
  `2adea1ba:scripts/check-doc-labels.py:273` "check-doc-labels: SKIPPED --" and exits 2 saying in words that
  nothing was verified — the ask is
  attempted through `CHECK_DOC_LABELS_BIN`, and the fixture legs run it against a stand-in binary for
  the three outcomes (agreeing, drifting, unreachable), so the live path is executed by the self-test
  instead of skipped by it, as #391 requires. The skip is also why `command -v gh` is not the gate's
  question: presence of a binary says nothing about a token, so the code asks the API and reports what
  came back. Then the two seams that decide whether the gate can be trusted at all. The ground is read
  by `2adea1ba:scripts/check-doc-labels.py:162` "holds no names at all, so every documented name is absent by",
  and it refuses a file that contradicts itself — a name listed twice, a name out of C order, a
  whitespace-padded name no documented token can ever equal — because the ground is the one file whose
  silence reads as a verdict. And the self-exclusion is by identity, not by name:
  `2adea1ba:scripts/check-doc-labels.py:300` "if os.path.samefile(path, here):" is measured against this file's
  own inode, and the leg that keeps it honest copies the gate to a second path inside the fixture and
  requires the COPY to be refused, so `cp scripts/check-doc-labels.py laundered.py` buys nothing.
  Finally the wiring, because a green gate whose step has been deleted is indistinguishable from a
  passing one: the gate reads its own `verify` steps as command chunks and refuses a commented-out
  step, a deleted step, and the `A --self-test && B` shape #237's round seven measured — errexit
  ignores every command of an AND-OR list but the last, so a red self-test there ends the recipe 0.
  Those four Makefile shapes are asserted against this repository's real `Makefile` in the self-test,
  not against a copy of somebody's idea of it.
- Checkpoint: df77270b4ea99540ba5511435350067c526569a6
- Effect: one new tool and one Makefile step pair. `docs/labels.txt` is data to the census and is
  skipped as a recipe; `2adea1ba:docs/labels.txt:1` "# The label set this repository carries, as one file."
  states what the file is and names the read date. The gate censuses every text file in the tree for
  `--label`, skips binary and vendored directories, and reports rather than judges the family that acts
  on an issue that already exists (`--add-label`, `--remove-label`, `labels=`) — 25 such occurrences
  today, printed every run so the number cannot become a silent exemption. Measured on this tree:
  The two steps are `2adea1ba:Makefile:125` "python3 scripts/check-doc-labels.py --self-test" and
  `2adea1ba:Makefile:126` "python3 scripts/check-doc-labels.py;", inserted after the hand-off step, and the
  step that used to sit there is `2adea1ba:Makefile:127` "bash factory/retention-census.sh --self-test". Default
  run: `commands=6 names=10 absent=0 inert=25 files=369 ground=18 verdict=clean`; `--live` against the
  real API the same day: `names=10 absent=0` with the verdict line naming the ground as "the live API,
  re-read this run and identical to docs/labels.txt (18 names each side)", exit 0; self-test exit 0 over
  12 legs. The insertion moved every `verify` line from 125 down by two, and seven anchored pointers
  named a line below the insertion — one at 125, two at 134, four at 153 — so all seven were re-typed
  to 127, 136 and 155 and each was opened on these bytes before it was kept.
  The first of those three coordinates is quoted a clause above; the other two were opened by eye
  and are not quoted, so they carry no anchor of their own. The census over the pair reports 18
  anchored pointers into `Makefile` — 15 before this entry, 18 with the three this entry adds —
  with 9 more sitting unanchored in the grandfathered debt and 0 refused outright. The first tally
  of that pair was measured here as 15 and 0 with a case-sensitive grep over `--citations`, and the
  rows print UNANCHORED in upper case, so the zero was an artifact of the grep rather than a fact
  about the log; both figures above were re-counted case-insensitively before this clause was kept.
  `python3 scripts/check-decisions.py` reads rc 0 with the anchor debt unmoved at 583 — no anchor
  was lost to buy a green and none added to buy this entry — and `python3 scripts/check-scripts.py`
  counts the new tool among 12 with 0 problems.
  `make verify` and `bash scripts/check-next-md.sh` are quoted with their exit statuses in the
  pull-request comment on #386 from the runs that ship these bytes, never here (#1180).
- What lost: the ground is a snapshot, so a label GitHub creates tomorrow is refused by `make verify`
  until a human re-reads the tracker, and the only thing that knows the truth is the verb CI can never
  run; the file's header records the read date and nothing in the gate enforces its age — a
  staleness-with-age warning was considered and refused because a warning that fires on a merge queue
  is a warning people delete, and `--live` is the honest verb. The `--label` flag is the only surface
  judged: a label named in prose, in a `gh --jq` filter, or in a `--template` file is outside the
  census, and the repeatable form — the flag given twice, one name each time — is reported rather
  than refused because gh's merge-or-replace semantics for it were never measured here and a gate must
  not ship a claim it has not tested. Anti-scope held: no label was created, renamed or deleted, nothing under
  `.opencode/skills/factory/` or `factory/` was touched, and no `gh issue create` was run to prove a
  recipe works — opening an issue on this tracker to test a docs page is not a tick's move.

## H-0306 · the second sync this branch met was the first with TWO conflicted paths: does the hand-off get a machine or a person, and what does one `id-collision` on a whitespace delta owe when the union otherwise accepts every seam the merge wrote?

- Question: 19 Nov, PR #465 read `CONFLICTING/DIRTY` with all five checks green and
  `reviewDecision=APPROVED` -- `origin/main@37e8370` (the #466 merge, carrying #463's
  H-0300..H-0303 and #466's capture pass D-0086) landed on this branch's H-0304/H-0305 work.
  `git merge --no-commit --no-ff origin/main` conflicted on exactly two paths,
  `factory/DECISIONS.md` and `NEXT.md`, while `DECISIONS.md` auto-merged -- the first
  conflict tick this queue dispatched with a hand-off seam beside the log seam. Does
  `NEXT.md` get a machine or a person, and does the union's single refusal --
  `id-collision` on H-0299 -- get adjudicated on evidence or by side preference?
- Options: one parent's file whole for both paths (the class every sync entry here refuses) |
  extend the union tool to machine-merge the hand-off (a second arbiter for a file whose rows
  fourteen pointers from the log aim at, built mid-conflict, while the hand-off's value is
  judgement prose no sort can preserve) | hand-stack `NEXT.md` -- new head carrying both
  intents, each live head demoted whole to a Record, the shared issue-383 body seated once at
  trunk's widened wording -- enumerate every seam over the three index stages directly,
  adjudicate the one refusal against what the merged tree proves, pre-patch the stage, and let
  the shipped tool, unchanged, union the log and re-aim its pointers
- Chose: hand-stack `NEXT.md` -- new head carrying both intents, each live head demoted whole
  to a Record, the shared issue-383 body seated once at trunk's widened wording -- enumerate
  every seam over the three index stages directly, adjudicate the one refusal against what the
  merged tree proves, pre-patch the stage, and let the shipped tool, unchanged, union the log
  and re-aim its pointers
- Why: nothing keys a hand-off's sections -- only a person can say which head is live and
  which is history, and the person's instrument is the zero-loss census: nonblank line-multiset
  diffs of both parent blobs against the stacked file came back missing exactly three lines,
  our two superseded headings and trunk's one superseded head heading, every one carried on
  inside a Record heading -- trunk's widened issue-383 line seated verbatim, our two heads with
  their whole parenthetical tails intact. The one `id-collision` was not a seam of competing claims: ours' only delta from
  base was a stray blank at the entry tail while base and trunk byte-agree, and trunk's was
  the re-aim H-0303's own Effect disclosed (`3915` to `3956`), so `H-0299 -> theirs` restates
  both parents rather than choosing between claims; the stage was pre-patched with that
  reading alone and the shipped tool then unioned everything itself -- refusing on any
  residue the enumeration missed. The hand-off then had to reach its final line count before
  the log union because the repointer aims every `NEXT.md` pointer at the bytes this file
  ships: a measured slip proves it while the rule was still being written -- the hand-off's
  first fill-in dropped four lines and the gate refused 14 pointers as off-by-four, the repair
  restored 2664 and the gate went green. That arbiter is the safety net for the hand-stack:
  `2adea1ba:scripts/check-decisions.py:1036` "That number may only fall." and its tie-break
  `scripts/merge-decisions.py:482` "wrong pointer may be a wrong CLAIM" are why the fill-ins
  were rewritten line-span-neutral instead of re-run through the repointer, which would have
  re-aimed fourteen honest pointers to chase four lines of prose. Allocator discipline per
  H-0233: the supervisor's log carries this tick's three `DECISION-ID H-0306` rows --
  `REFRESH 34s union` at dispatch, `REFRESH-BLIND 358s union` on a re-read the clock arm
  refused, then the fetch and the clean `REFRESH 0s union` taken immediately before this
  entry; no `PENDING` row, no un-refreshed read standing as the last word.
- What lost: ours' H-0299 wording (the stray blank only -- the word skeleton was trunk's
  throughout), and both live heads' `# NEXT` headings as first lines: the three lines either
  parent loses, each carried on by its Record heading -- trunk's widened issue-383 heading
  verbatim, the two unit heads with their whole parenthetical tails intact and only the
  leading clause rewritten to name them history. The first draft of this head
  claimed zero adjudication rows; the enumeration refuted it before staging, and the head
  ships saying one seam, because a hand-off written after the measurement is the only kind
  worth reading.
- Checkpoint: f927a7d
- Effect: measured on the staged tree before this entry commits.
  `python3 scripts/merge-decisions.py` rc 0 -- `UNION entries=297 ours=4 theirs=61 drift=8
  repointed=14 files=1` -- after the enumeration over the three index stages, which found new
  ids H-0300..H-0303 (theirs) and H-0304/H-0305 (ours), no dropped entries, and exactly one
  same-id collision. The `NEXT.md` census is the three lines above.
  `python3 scripts/check-decisions.py` rc 0 -- 369 entries, 1206 citations, `POINTER_DEBT`
  unmoved at 583, 0 refused -- with both parent pairs measured by the same gate in detached
  scratch worktrees first: the checkpoint blob 364 entries, 1189 citations, 583 owing, 0
  refused, and `origin/main` 367 entries, 1199 citations, 583 owing, 0 refused, so the union
  neither grew nor laundered the debt. `bash scripts/check-next-md.sh` ok at
  2664 lines. This entry carries its Effect as measured before the entry itself joins the
  corpus; the post-push read-back of #465 is quoted in the pull-request body, not here, per
  #1180.

## H-0307 · `H-0093`'s two `Effect:` tallies were false on the commit that carries them and no later entry says so: is the repair an edit inside that row, a dated annotation beside it, a gate that re-runs each receipt's own diff at verify time, a gate that halts the queue on a mismatch, or a count that says what the file can know and not one word more?

- Question: `factory/DECISIONS/H-0093.md:44` "deletes 0 content lines and adds 54 (one heading)" (`H-0093`) and
  `factory/DECISIONS/H-0093.md:45` "deletes 0 content lines and adds 429 (nine headings)" are read from that merge's own
  two sides, in any checkout holding them: `git diff --numstat 5a1a559 6442e8f -- factory/DECISIONS.md`
  answers `112 0`, `git diff --numstat c149fe9 6442e8f -- factory/DECISIONS.md` answers `504 0`, and
  `git diff -U0 <base> 6442e8f -- factory/DECISIONS.md | grep '^+## '` counts 2 and 10 added headings.
  #389 files this row as the one in its batch that no later entry annotates, and `nine headings` did survive
  on one line in either log at `ab9ad8d` (five at `83a428e`, six at `dcbb0f4`, seven at `172d62d`, this row among them at each). What is the repair?
- Options: edit the two figures inside `H-0093` | this entry annotates and the row keeps its bytes |
  `scripts/check-decisions.py` re-runs every tally it recognises against the two revisions the row names
  and refuses a mismatch | it reports a mismatch and keeps walking | it counts the receipts the logs
  hold, and the fresh-or-stale comparison lives only in `--self-test` behind a measure a leg injects
- Chose: it counts the receipts the logs hold, and the fresh-or-stale comparison lives only in
  `--self-test` behind a measure a leg injects
- Why: this entry is `#1180`'s dated correction beside the record, and the shipped half is `DIFF_TALLY`,
  `tally_claims`, `measure_no_history`, `tally_verdict` and `tally_line` in `scripts/check-decisions.py`
  with nine legs and eleven assertions in `--self-test`, and a clean run that prints how many receipts the
  two logs hold and not one word about whether any of them still lands. The row's own bytes are the
  evidence that its merge kept both intents, so option one destroys the
  thing it corrects. Those two tallies ARE the read that sentence claims: editing `54` to `112` makes the
  row delete a line, and a row that deletes a line no longer proves nobody lost one. `H-0096` and
  `H-0101` reached that conclusion on the same evidence two collisions earlier -- `H-0101`'s "Two
  sentences in the log are now stale and neither was edited … editing either one turns the `184 0` /
  `9 0` above into a deletion -- destroying the only evidence this resolution has that neither side lost
  a line" is this row's situation in other words, and `#1180`'s remedy for a stale record is a dated
  correction beside it, not a silent rewrite. So the row is untouched and this entry names the drift.
  What the drift actually IS was measured before it was described, and it is not the shape the ticket's
  title implies. Each figure is short by exactly ONE heading, and in both pairs the missing heading is
  `## H-0093` itself: over `main` the merge adds exactly two headings, `H-0091` and `H-0093`, so
  `one heading` can only have been `H-0091`; over the branch side it adds exactly ten, `H-0080`-`H-0090`
  from `main` plus `H-0093`, so `nine headings` was `main`'s nine without its own. The line counts close
  the same way, because every one of these comparisons deletes nothing and an added-line count is
  therefore `|target| - |base|`: the file is 2829 lines in the merge, 2717 in `5a1a559` and 2325 in
  `c149fe9`, which is exactly 112 and 504, so the row's 54 and 429 describe working trees of 2771 and
  2754 lines. Two trees seventeen lines apart, and neither one was ever committed. The receipts were read
  while the resolution was still being written, before the entry that carries them was in the file at
  all -- which is why the whole batch drifted and why the person who wrote it could not see it: the file
  grows under the command that reads it. `H-0306`, eleven entries ago on this branch, already noticed it
  in the first person: "This entry carries its Effect as measured before the entry itself joins the
  corpus." That reading ends option three on its own terms, before any question of permission. For this
  class the comparison has no second operand: the left sides are two shas the row names and both are on
  the machine, the right side is a working tree that never became a commit, and where a row writes
  `origin/main` instead of a sha the value that ref held that day is not recorded either. Option three
  also asks this file to run `git diff`, and `factory/selftest.sh:17244` "gate_reads_no_refs() { # [path]" greps
  this file's code for a `"git", "<subcommand>"` pair with `cat-file` the only exception -- a leg in
  another unit's suite that `make verify` runs -- so a shipped re-measure would be refused by a check,
  and `H-0051`/`H-0052` settled what a refused check does to this queue: it stops it. Option four is the
  same halt wearing a report: `make verify` runs this gate, the supervisor will not merge what the gate
  refuses, and every merge that appends an entry re-drifts every earlier receipt, so the next merge would
  be refused over a sentence about a merge from 10 Nov -- #318's lesson read from the other side, that a
  figure nobody can re-take must not decide anything. Option five prints the one thing this file can
  establish from the text it already reads, and prints with it the two issue numbers that say why there
  is no verdict next to it.
  The comparison the ticket asked for is in the tree, as a leg: `tally_verdict` takes its measure as an
  argument, `measure_no_history` is the shipped one, and a leg hands the same claims a fixture diff.
  `tally-stale-reported` compares `adds 54 (one heading)` against the diff answering 112 lines and 2
  headings -- #389's own pair -- and requires the report to carry 54, 112, 2 headings and the entry id;
  `tally-exact-not-reported` runs the same claims against 54 and 1 and requires nothing to be reported,
  because a report that fires on a true receipt is a report readers learn to ignore;
  `tally-headings-compared` and `tally-unknown-word` hold the two halves of the claim apart, so a
  comparison cannot read `112` and call `(one heading)` satisfied, and cannot invent a number for the
  prose word `seventeen`; `tally-shipped-counts-only` is the leg that keeps the shipped arm a count --
  a later edit that reaches for a real diff fails HERE, before it ever blocks a merge; `tally-line-empty`
  and `tally-line-text` pin the sentence a green run prints, its count, the words `none re-measured` and
  both issue numbers, because a count and a verdict are not distinguishable by shape; and
  `tally-not-a-problem` pins that a drifted receipt is not a malformed decision, which is #389's own
  "the arm reports, and it stops no tick, writes no ledger row and closes nothing".
  Five mutations of the new code, each run against `--self-test` with the rest of the file untouched:
  `M1-pattern-no-singular` (`(one heading)` stops matching) RED `tally-claim-read`;
  `M2-report-drops-measured` (the report names the claim but not the measured pair) RED
  `M3-measure-reads-diff` (the stub answers with the claim's own figures) SURVIVES;
  `M3b-measure-empty-stub` (the stub returns real figures, so drift is invisible) RED
  `tally-shipped-counts-only`; `M4-headings-uncounted` (the prose word is ignored) RED
  `tally-headings-compared`. Three red of five, and the survivor is a fact about the legs rather than the
  mutant: a measure that agrees with every claim reports no drift, and "no drift" is the state every
  other leg expects from a clean run, so no leg built from a clean fixture can tell an always-agrees stub
  from a real one. The realistic bug it stands in for -- someone replacing the stub's `return None` with
  a diff -- is `M3b`, and that one is pinned. Naming the difference rather than ticking it, per #362:
  #389 asked for "a leg that re-measures a merge's `Effect:` tally against its own two sides". The gate
  ships a count; the re-measurement exists only against a fixture. The ticket's letter is honoured in
  `tally-stale-reported` and denied at the shipped arm by #253's rule as enforced by `gate_reads_no_refs`
  and by the finding that this batch's right-hand operand was never a commit at all.
  What lost, as measured: the machine still cannot tell a true receipt from a drifted one, and the
  printed number counts occurrences of a pattern, not defects. A quotation of a figure is a second
  occurrence, so this entry moves the count from 2 to 7 on the tree it commits: five quotations of the
  two figures, two in its `Question:`, one in its `Why:`, two in its `Effect:`, and the `54` receipt is
  quoted three times while the `429` receipt is quoted twice. The shipped line therefore reads 7 with two
  receipts behind it, which is the misreading demonstrated on the number's own face rather than warned
  about in prose. The report path is
  unreachable in the shipped run, so its correctness rests on fixtures and not on the logs it would
  read. Thirty-seven coordinates in this log moved under this feature: 19 of them point at
  `scripts/check-decisions.py`, across 12 entries, at offsets of +21, +108, +214 and +215 depending on
  which insertion they sit below, and 18 point at `docs/factory.md`, all at +2 -- the gate names each one
  by the anchored quote it can no longer find and prints both line numbers, so the repair is mechanical
  and the ordering rule is free: repair after the LAST edit to the cited file, which this unit learned
  twice in one pass. A row that no later entry names will still sit unannotated with only a count above
  it, because nothing here knows which occurrences are already explained.
- Checkpoint: 9fbe280
- Effect: `DIFF_TALLY` and `tally_claims` read `adds N (M headings)` out of the `Effect:` field alone and
  record the entry, the line and the claim as written; `measure_no_history` is the shipped measure and
  answers None; `tally_verdict` takes the measure as an argument so a leg can inject one; `tally_line`
  builds the sentence a green run prints so a leg can assert what a reader reads -- each pinned by the
  legs named above (`tally-claim-read`, `tally-stale-reported`, `tally-report-names-both`,
  `tally-exact-not-reported`, `tally-headings-compared`, `tally-shipped-counts-only`,
  `tally-unknown-word`, `tally-unknown-word-compared`, `tally-not-a-problem`, `tally-line-empty`,
  `tally-line-text`). `--self-test` goes from 78 must-fail and 47 must-pass to 80 and 54, read off the
  caption this commit ships, and that caption now names the tally section. A clean `make verify` run of
  `python3 scripts/check-decisions.py` prints a third line, which is what #389's second deliverable is
  on this tree: `check-decisions: 7 `+"`Effect:`"+` diff tallies counted in the two logs, none
  re-measured -- this gate reads no history (#253), so a tally a later merge outgrew is named by that
  entry and never edited (#389)`. `H-0093`'s two figures are not edited: the two citations in this
  entry's `Question:` are anchored on `adds 54 (one heading)` and `adds 429 (nine headings)`, so the
  gate refuses the day either one is quietly corrected. `docs/factory.md` said "the closing line of
  `python3 scripts/check-decisions.py` is the only figure to trust", which stopped being true the moment
  a clean run prints three lines -- and the middle line carries a comma, so `tail -1` was never a parse
  either; corrected in place on its own line, where nothing below it could move. Thirty-seven coordinates
  in this log were re-aimed: 19 citing `scripts/check-decisions.py`, across the twelve entries that cite it
  (`H-0171`, `H-0172`, `H-0231`, `H-0237`, `H-0253`, `H-0256`, `H-0258`, `H-0263`, `H-0268`, `H-0274`, `H-0279`,
  `H-0289`), at offsets of +21, +108, +214 and +215 by which insertion each sits below, and 18 citing
  `docs/factory.md`, all at +2 -- all 37 rows of this log, since `docs/factory.md` lost no pointer, only its
  prose, and the gate finishes this commit reading 0 broken. 0 unanchored pointers above the insertion, so
  nothing moved silently; each repair named by the gate's own refusal, inside this effect commit, because
  the docs edit and the code edit were one commit and the refusal arrived after both. The anchor debt rises with this entry and the constant rises
  beside it: 583 read off this tree before the entry was appended, 587 after, the four being this entry's
  own coordinates, each anchored on the text it quotes, and `--citations` re-derives the number the rule
  says may only fall. Raising that constant moved a quote that names a value, and
  the gate caught it: `dcbb0f49:factory/DECISIONS.md:15255` "POINTER_DEBT = 583" (`H-0303`) still quotes it, read off
  the tree its merge resolved, and line 771 of this file reading 586 made that pointer unopenable. The
  row keeps its bytes and its coordinate now names the commit the reading was taken at --
  `eacdaa9:scripts/check-decisions.py:771`, which `git show eacdaa9:scripts/check-decisions.py | sed -n
  771p` answers `POINTER_DEBT = 583` -- #1180's dated correction applied to a pointer rather than a
  sentence. Asked after the fact, not before: AGENTS.md tells a person to run
  `python3 scripts/check-decisions.py --citations <path>` before editing a file the logs quote, and this
  unit learned of the collision from the refusal instead, which is the rule's own argument.

## H-0308 · the review of #471 ran `--citations` at `83a428e` and put the four coordinates `H-0307` calls anchored in the gate's UNANCHORED bucket: is the repair to give those four a real anchor, to rewrite the three sentences that promise an enforcement the gate disclaims, or to widen the anchor rule until it reaches a quotation already on the line?

- Question: `H-0307` says its two `Question:` citations "are anchored on" the tallies "so the gate
  refuses the day either one is quietly corrected", and its own ratchet comment called all four of them
  anchored on the text they quote, at the row named in the `Effect:` below. The shipped classifier
  disagreed about all four at the head that shipped them: `--citations` answered UNANCHORED for each, and
  the four are the whole of the 583 to 587
  rise, in the one bucket the ratchet counts. The cause is the gap rule at
  `2adea1ba:scripts/check-decisions.py:1144` "ANCHOR_AFTER = re.compile" -- a double-quoted fragment must sit
  within three spaces of the coordinate's closing backtick, and `(`H-0093`) says` was standing in the
  gap. So the sentence promised a refusal that did not fire: editing the tally at 2907 from 54 to 55 on
  those bytes left the gate silent at rc 0, exactly as the reviewer measured and as this unit re-measured
  below. What is the repair?
- Options: the four coordinates take a flush fragment of their own, the sentences keep their promise,
  and the constant re-measures down | the four stay debt and the three sentences are rewritten to say the
  gate cannot tell | `ANCHOR_AFTER` widens past a bracketed entry reference so a quotation later on the
  line counts as the anchor
- Chose: the four coordinates take a flush fragment of their own, the sentences keep their promise, and
  the constant re-measures down
- Why: the exemption is available and paid for, so the promise can be made true rather than walked back.
  Measured on the repaired tree, in that order: all four rows classify as anchored; the debt is 583, the
  number that `2adea1ba:scripts/check-decisions.py:1083` "citations that owe an anchor; may only fall" carries on
  this tree; the gate answers rc 0 on the tree that ships this entry, 376 entries and 1220 citations
  with 0 refused outright and the 7 tallies unmoved; and the `--citations` histogram moves
  by exactly those four rows -- `factory/selftest.sh` 50 to 49 and `factory/DECISIONS.md` 22 to 19, which
  is 587 to 583 with no other row crossing the boundary. That last composition is what tells a repair
  from a coincidence: the 583 is not assumed, it is the four named rows leaving. The direction the entry
  promises was then tested both ways on two `git archive` copies of `dcbb0f4`, the commit first carrying
  this repair, each with its `.git` linked so every `Checkpoint:` resolves, and the untouched copy answers
  rc 0 at 583 owing an anchor -- not on a scratch tree, where an unlinked copy of `83a428e` answers 372
  problems and an unlinked copy of the tree shipping this sentence answers 373, every one of them a
  `Checkpoint:` git cannot see, one per entry: the count is a property of the copy, not of the repair, so
  neither figure is quotable without naming the copy it was read on. With the flush anchor, changing the
  tally at 2907 to 55 answers rc 1 and
  names `dcbb0f49:factory/DECISIONS.md:15489` "deletes 0 content lines and adds 54" as anchored on text that is
  not there; with that fragment back in the gap shape, words kept so this entry's own anchor on 15489
  still lands, the same change names neither row. The anchor does the work, not the sentence describing
  it, which is also the argument against the second option: the promise was cheap to honour, not merely
  cheap to delete. The third option was measured rather than declined on taste, on the tree that ships
  this entry, by importing this gate and replacing that one regex over the real corpus: a gap of 8
  characters moves 8 rows out of the debt bucket, 583 to 575, and 7 of them come straight back as
  anchored citations whose text has moved or gone, refusing that their new anchor "points at text that is
  not there", with 1 more in the newline-cut bucket; at 16 characters, 23 rows leave, 583 to 560, and 12
  come back drifted with 10 newline-cut; at 24, 34 leave, 583 to 549, and 45 come back drifted with 15
  newline-cut; at 40, 43 leave and 115 come back drifted. Run in the enforcing mode the same widening
  exits 1 with 11 problems at a gap of 8, 25 at 16 and 29 at 24, where the shipped rule answers 0. A gap
  that stops at a backtick is the milder shape of the same failure -- 15 rows leave at 16 with 10 drifted
  and 5 newline-cut, 17 leave at 24 with 38 drifted and 6 newline-cut -- and a gap of 8 is identical to
  the any-character rule at 8, so the shape is not a backtick accident. Note that at a gap of 24 more
  rows refuse than leave the bucket: widening does not merely fail to exempt honest rows, it re-reads the
  anchors that already verified and takes the wrong quotation for them, because a quotation reached across
  a gap belongs to whichever coordinate it was written for. H-0170 refused this option on three pointers
  it would have recruited, at `2adea1ba:scripts/check-decisions.py:1150` "was measured and refused"; on this corpus
  the cheapest version of it recruits 8 and refuses 7.
- Checkpoint: c240a35
- Effect: `factory/DECISIONS.md` rows 15489, 15490, 15531 and 15614 carry flush fragments on their own
  physical lines -- 15489 "deletes 0 content lines and adds 54" plus its heading parenthetical, 15490 the
  429 and nine headings, 15614 "POINTER_DEBT = 583" -- and the fourth row, 15531, is the one aimed at
  `factory/selftest.sh:17244` "0 when that gate asks git for nothing but object lookups", whose own flush
  fragment is the first half of that same line, "gate_reads_no_refs() { # [path]". The heading figure is
  named there and not quoted, because an `Effect:` field that writes the tally shape out makes it a claim
  of this entry: with the parenthetical in this field the closing line counts 8 tallies where it counts 7
  without it, so a quotation of somebody else's receipt is read as this entry's own measurement -- #389's
  defect arriving from the side nobody filed it for. The log keeps its 15622 physical lines above this
  entry, so nothing aimed at a line number moved anywhere in either log, and that is read rather than
  assumed: every anchored row in both logs is re-opened against the line it names and the answer is 0
  refused outright after the append, with the 9 rows aiming at `NEXT.md` 2257 and 2361 each still anchored.
  `2adea1ba:scripts/check-decisions.py:1083` "citations that owe an anchor; may only fall" moves 587 to 583, and the
  two errors inside that comment are corrected in the same breath: it claimed 21 for the
  `factory/DECISIONS.md` column of the by-target histogram where the tree at `83a428e` printed 22, and it
  claimed 0 rows had arrived in the unanchored or wrapped shape where four had. Two further sentences in
  `H-0307` were measured before they were repaired, both by a census of this log's own rows taken on the
  tree the review read: at `83a428e` the 54 receipt is on three rows -- 15489, 15543, 15599 -- and the 429
  on two, 15490 and 15599, so "each of the two receipts is quoted three times over" became three and two
  there. That census moved under its own making: the two rows this entry adds below 15599 quote the 54
  receipt again, so on the bytes shipping this sentence it stands on five rows besides the receipt at 2907,
  while the 429 is still on two -- #389's own defect, found by re-running the grep. An attempt to
  disambiguate that count by quoting the words being counted made the counting row a sixth occurrence, and
  it is gone: a census row that re-quotes its target moves the number it states. `nine headings` survived
  on one line of this log at `ab9ad8d` and on no line of `DECISIONS.md`, and on five of `factory/DECISIONS.md` at `83a428e` -- three
  of them the tally quotation the review counted, two rows of `H-0307` discussing the phrase -- so that
  sentence names its tree and its form rather than a head-local total, this entry having quoted the phrase
  twice itself. Nothing here re-measures a receipt and `H-0093` keeps every byte: the closing line still
  counts 7 tallies, and the shipped arm still counts and never opens a diff.

## H-0309 · Two rows of this log state a census of the log's own rows as a head-local total, which is the one shape `H-0308` already explains cannot hold: is the repair to re-take the figure on every head, to pin each figure to the commit it was read at, to drop the figures, or to give the logs a gate that re-runs the census?

- Question: `factory/DECISIONS.md:2390` "on one line in either log at" carried, until this commit,
  the parenthetical `(five at this head, this entry's rows among them)`, and the review of #471 filed
  at `2026-11-19T16:00:07Z` counted the census phrase on seven rows at `172d62d` and seven again on
  the head that shipped the sentence, `833cfcd` -- so no commit holding that sentence ever held the
  figure it states. Five is what `83a428e` and its checkpoint `c240a35` answer, six what `dcbb0f4`
  answers, seven what `172d62d`, `833cfcd` and this commit answer: the figure was already false on
  the commit that wrote it, which answers six. The sibling figure in `H-0308`'s `Effect:` was pinned
  to `83a428e` by `833cfcd`, but its replacement set "on five at `83a428e`" immediately after
  "on no line of `DECISIONS.md`", where the phrase is on no line at any ref, so the number stood with
  no log named -- the referent that same review asked to be spelled out. What is the repair?
- Options: re-take both figures on every head, as the repair commits have done | pin each figure to
  the immutable commit it was read at and write no head-local total | drop both parenthetical figures
  and keep only the `ab9ad8d` reading the ticket turns on | give the logs a verify-time gate that
  re-runs this census so no sentence has to hold a number
- Chose: pin each figure to the immutable commit it was read at and write no head-local total
- Why: re-taking is the defect and not its repair, and the review caught both halves of it: `dcbb0f4`
  wrote five on a tree that answers six, and `172d62d`, whose own subject is four counts read again,
  made the seven by adding a row that re-quotes the phrase while it re-read the others. A figure
  pinned to a sha cannot move: `git show <sha>:<path>` answers the same in every checkout and no
  later row can edit a commit. That is `H-0303`'s pointer cure turned from a coordinate onto a
  number, and it is what `H-0308`'s `Effect:` already argues for -- "a census row that re-quotes its
  target moves the number it states" -- while leaving the two rows themselves head-local. Dropping
  the figures loses what the review asked to keep, that this entry's own rows are among the counted
  ones, and the prescription was a scope, not a deletion. A verify-time census gate is `H-0307`'s
  refused option three aimed at a different number: the shipped arm reads no history and prints that
  on its own closing line (#253), so it would be a new arm re-run by every unit to hold one phrase,
  and it fails on the first count the gate cannot spell. Tie-break order agrees: no dependency and no
  code, the ambiguity resolves toward the stricter reading (a figure either names its tree or goes),
  two rows in one file, reversible by `git revert` alone, and the shape this log already uses
  elsewhere.
- Checkpoint: b50bba4
- Effect: each figure re-written on its own physical line, one line in and one line out, so no row
  below either one moves and no coordinate aimed into this log needs re-aiming -- rows 15489, 15490,
  15531 and 15614 still carry the four flush fragments `H-0308` pinned them at, re-read after the
  edit. The census phrase stands on seven rows of this log before and after this commit, 2908, 15490,
  15494, 15518, 15599, 15680 and 15701, because this entry does not quote it: the row that reports a
  census adds nothing to what it counts, which is the only reason seven is still the honest answer on
  a tree holding this row. Plain gate on these bytes: rc 0, 377 entries, 1222 `path:line` citations,
  583 owing an anchor, 0 refused outright, and 7 `Effect:` diff tallies; `--self-test` unchanged at 80
  must fail and 54 must pass. The debt did not move because both coordinates this entry adds are
  anchored on the text they quote, one of them `c2b4723:scripts/check-decisions.py:884` "POINTER_DEBT = 583".
  The pull-request body carried the same defect in the other direction and is corrected there beside
  its sha rather than restated here: its census sentence counted four added diff lines carrying the
  phrase, all inside `H-0307`, where the same diff through `grep -n` on the phrase answers six at
  `833cfcd` and six on these bytes -- four rows inside `H-0307`, two inside `H-0308`, and no `-` line
  either side.
- Follow-up: nothing in the tree re-measures a census figure written in prose, and #433 makes the
  same complaint about a row's PR number; a gate that could read either is a ticket of its own, not a
  scope, and this one deliberately left it there.

## H-0310 · Each `verify` clause is asked its own question, and each mutant owes a named sentence

- Question: #391 reports that the decision gate's Makefile pin is satisfied by the gate's own `--self-test` line, so deleting the bare gate step from `verify` leaves `make verify` running to completion with no decision-log check at all. What has to change for that deletion to be refused, and for the refusal to survive the next edit that narrows the match again?
- Options: ask each question of its own arm, and make each mutant name the sentence it owes | delete the `--self-test` clause from `verify` so the two invocations cannot answer for each other | assert only the live Makefile at run time and drop the synthetic mutants
- Chose: ask each question of its own arm, and make each mutant name the sentence it owes
- Why: both `verify` clauses run the same command on the same file and differ only in the argument that
  follows it, and the shipped match stopped at the filename and kept only the text after it (`(.*)$`),
  so both chunks landed in ONE `tails` list and the two tests were asked of that one list: `if not
  tails` asks "does some invocation exist" and `if not any("--self-test" in tail ...)` asks "does some
  invocation carry `--self-test`". Neither question is the gate's question, so the surviving self-test
  line answered for the deleted gate step. Measured on the checkpoint bytes against the live `verify`
  recipe rather than a fixture, and re-measured on these bytes after the change: control rc 0 both
  times; the gate clause deleted answered rc 0 on the checkpoint with NO problem reported at all, which
  is #391's claim reproduced, and rc 1 here naming the gate sentence; the self-test clause deleted
  answered rc 1 there with only the self-test sentence and rc 1 here with the same sentence; both
  clauses deleted answers rc 1 naming both. So one direction was guarded at the checkpoint and the
  direction that removes the gate was not guarded at all. The four pre-existing
  mutants could never see this, because all four delete the command outright: they ask for one
  sentence, and a guard that asks one question passes a table of four identical questions. The two new
  cases are the first pair that keeps the command and deletes exactly ONE clause, and each asserts the
  SET of sentences it owes rather than that something was refused. That is also why the two refusals
  are now constants -- `scripts/check-decisions.py:362` "no recipe command runs" is the gate's and
  `scripts/check-decisions.py:365` "nothing runs `python3 scripts/check-decisions.py --self-test`" is
  the self-test's -- since a test that greps for a fragment of a message tests whichever message the
  author happened to print. Classification is two arms on two patterns, `scripts/check-decisions.py:510` "if SELFTEST_INVOCATION.match(chunk):" and then `scripts/check-decisions.py:512` "elif INVOCATION.match(chunk):", so a chunk that runs this script for real and is not the self-test IS the gate, and the two refusals are independent. `INVOCATION` still matches the self-test chunk on purpose: a word boundary bars a longer FILENAME, not a longer argument, which is what makes the caller's ordering part of the contract and what the named pair of cases pins.
  The run-time-only option loses what the mutants exist for -- `invocation_problems` against the
  live Makefile proves today and says nothing about whether this function would notice it stop being
  true tomorrow -- and `factory/selftest.sh`'s `layout_repo` copies the real Makefile into every
  fixture, so such an assert is satisfied by the fixture's copy of a file that no longer gates
  anything. The second option is the bug wearing a fix: it deletes the assertion that is already the
  only guarded direction, and `verify` would then run no self-test at all. What the chosen option
  lost: the single `tails` list, and with it the shape where one regex answers both questions -- a
  third clause wired into `verify` is a third arm and a third mutant, not a free ride on `INVOCATION`
  -- and the four legacy cases now assert more than they did, so a guard that answers every question
  with both sentences is refused where it used to pass. One of the new cases is asserted against its
  own precondition as well: both are `str.replace` over a constant, so the day `verify`'s recipe
  changes shape they silently become `RECIPE_GOOD` again and each would report a green pass on a file
  that runs both steps; the loop now refuses a mutant whose edit changed nothing, `2adea1ba:scripts/check-decisions.py:2260` "the case's own edit changed nothing, so it asserts nothing", the same reason `scripts/mutate.py` refuses a mutant that cannot be told from its base.
- Checkpoint: 0859372
- Effect: three files -- `scripts/check-decisions.py`, this log, and `NEXT.md`. The script grows the
  sentence constants, the two-arm
  classifier, the mutant pair and the precondition guard; this log carries the re-aim this edit
  owes, which the report this file prints asks for in the same commit -- measured against the
  checkpoint as a multiset diff of every coordinate in both logs, keyed by each row's own
  coordinate-free skeleton so a row counted as moved only when its prose is identical: 52 coordinates
  over 41 rows in this log, 38 of them aimed at `scripts/check-decisions.py` at +49 (1), +52 (33) and
  +68 (4) and 14 aimed at `NEXT.md` at +80, the price of stacking this round's head above the Record
  it carries, and no coordinate aimed at any other file moved. The other log is not in
  this diff at all: its one path-named coordinate, and the file-less coordinate beside it that
  inherits that path, belong to the pair named below that no check can see, and both stay at the
  checkpoint's digits; that log's line count is 5537 before and after. `factory/DECISIONS.md` went
  15758 to 15852 and `NEXT.md` 3026 to 3106 -- the entry appended at this log's end moves no existing
  row, and the 80 lines this file gained above its carried Record are exactly what the 14 `NEXT.md`
  pointers were re-aimed for. Of the ten rows that named this file's
  `POINTER_DEBT` line at `0859372:scripts/check-decisions.py:771` — the constant with its checkpoint
  revision, which is the tree that number was true of — seven now carry
  `2adea1ba:scripts/check-decisions.py:1083` "citations that owe an anchor; may only fall" and three keep 771
  because each carries a revision -- `c855b11:` and two `eacdaa9:` -- which the
  checker classes as exempt and a re-aim would have falsified. `python3 scripts/check-decisions.py` on these bytes
  answers rc 0 with 378 entries, 1229 `path:line` citations and 583 owing an anchor -- the debt did
  not rise because every coordinate this entry writes carries its flush fragment on its own physical
  line -- 0 refused outright and 7 `Effect:` diff tallies. `--self-test` on these bytes answers 82
  cases that must fail and 54 that must pass, the two new ones being `recipe-gate-deleted` and
  `recipe-self-test-deleted`. The probe battery was re-run on these bytes before this commit: the
  live `verify` recipe answers clean; the same text with the gate clause deleted, the self-test
  clause deleted, and both deleted answers rc 1 with the gate sentence, the self-test sentence, and
  both; and the same four against the checkpoint's classifier answer clean, CLEAN, self-test, gate --
  the second cell is #391, a recipe with no decision gate in it that the guard reported as having
  one. Two controls, each a mutated copy run outside the gated tree against a shipped `--self-test`
  that was green first: restoring the pre-#391 tails classifier answers rc 1 with
  `recipe-gate-deleted: a Makefile that runs no decision gate passed the guard; a substring is not an
  invocation` and the four legacy cases as `owes gate and self-test, says gate`, while
  `recipe-self-test-deleted` stays green under that classifier because the surviving gate clause
  still fills the one list -- which is the whole asymmetry, stated as a result; and making the new
  gate mutant replace `RECIPE_GOOD` with `RECIPE_GOOD` answers rc 1 naming the vacuous case,
  `the case's own edit changed nothing, so it asserts nothing`. Disclosure, the kind that is a
  defect in the work rather than a note about it: an earlier re-aim pass on this branch keyed on a
  path-qualified token and shifted two coordinates that no check can see --
  `8f7cd14d:factory/DECISIONS.md:4395` "asserts the one-option refusal," and
  `2adea1ba:DECISIONS.md:3421` "Renumber the later entry in its own log", the pair row 14202 already names as
  living in the unanchored class -- by the same blanket
  offset as their neighbours, which is a guess about text nobody read, and it silently falsified row
  14202's own sentence that the first of them "names row 566". Both were taken back to the
  checkpoint's digits here, so this commit moves no pointer the verdict cannot check; the measured
  targets are recorded in `NEXT.md` for whoever pays #374's debt, because the true lines are known
  (1799 and 1802 for the two refusals, 2510 for the renumber advice) and aiming an unchecked pointer
  on a borrowed offset is not the same act as aiming one on a read. A false lead on the way, named
  because it was the interesting kind: this entry first wrote that the checkpoint's gate-deleted
  probe "answered with the self-test sentence", a sentence carried over from reading the code
  instead of running it; the probe on the checkpoint bytes answers rc 0 with nothing reported, which
  is both a different claim and a worse one, and the prose was corrected to the reading before this
  commit.
- Follow-up: `make verify` reads the same recipe three more times, and `2adea1ba:scripts/check-denies.py:337` "Makefile: no recipe command runs `python3 scripts/check-denies.py`, so the " and `2adea1ba:scripts/check-doc-labels.py:380` "Makefile: no recipe command runs `python3 scripts/check-doc-labels.py`, so " each
  keep a guard of their own. The reason #472's review corrected: it is NOT that neither script's gate
  invocation is a prefix of its own self-test invocation -- `2adea1ba:Makefile:130` "python3 scripts/check-denies.py --self-test; python3"
  shows before the semicolon IS that prefix, and each
  script's own classifier says so on these bytes; what refuses #391's shape there today is the
  classifier routing that chunk to its own sentence plus the status arm each already ships. One guard
  for all four is the fix that outlives the day anyone gives one of them an argument the other does
  not; it is a ticket of its own and not this scope. The measured correction is recorded in `H-0311`.

## H-0311 · A chunk that is counted as a step must also be able to fail the recipe -- the status arm the siblings ship is ported, the piped gate earns its own sentence, and the prefix rationale the last three rows carried is corrected (#391, #472's review)

- Question: #472's review measured that giving the gate's own clause `2adea1ba:Makefile:122` "; python3 scripts/check-decisions.py; \" a trailing `| cat` left `invocation_problems()` clean, while `make` ends 0 on a recipe whose gate failed -- re-measured on the checkpoint's bytes with a throwaway Makefile whose `false | cat; \` under `set -e` reached its closing echo at rc 0. What refuses a step whose failure cannot redden anything, and does the same review's second finding rewrite prose?
- Options: count the piped chunk toward the step it matches, beside a warning | port the siblings' status arm, refuse the shape by a third named sentence, and count it toward neither step | change no code and correct the false rationale only
- Chose: port the siblings' status arm, refuse the shape by a third named sentence, and count it toward neither step
- Why: the guard's claim was never "the text runs" but "`verify` fails when this fails", and a chunk
  inside a pipeline is the suggestion the gate sentence already describes, arrived by a road the
  classifier cannot see: the patterns match it, so the hole is in the counting, not the matching.
  `scripts/check-decisions.py:519` "if not _status_reaches_shell(chunk, match.end()):"
  is the line between a match and a step now -- the arm `2adea1ba:scripts/check-denies.py:283` "def _status_reaches_shell(chunk, end):"
  is what the siblings have always carried, ported rather than reinvented because a refusal the three
  guards print in one shape beats a third invention per script. The first option is the bug wearing a
  fix: counting a chunk that cannot fail is what let the piped gate read clean, so `--self-test` would
  keep its green table over a recipe that swallows the gate; the third leaves `make verify` running a
  gate that can only advise. Refusing by a named sentence --
  `scripts/check-decisions.py:439` "runs where its exit status cannot reach the shell --" -- rather than
  folding the shape into the gate sentence is what pins the arm: the seventh mutant
  (line 404 of `scripts/check-decisions.py`) owes `status` beside `gate`, and a copy of
  the shipped script with only the arm call deleted answers `--self-test` red naming `recipe-gate-piped`
  with "a Makefile that runs no decision gate passed the guard" -- the sound a silent gate makes.
- Why (the corrected record): the claim that neither sibling has #391's hole "because neither script's
  gate invocation is a prefix of its own self-test invocation" -- in H-0310's follow-up row, in this
  file's owed item and in the pull-request body -- is false on these bytes: the deny-list self-test
  chunk `2adea1ba:Makefile:130` "python3 scripts/check-denies.py --self-test; python3" IS that prefix, the bare
  `INVOCATION` matches it, and what protects both siblings is each script's classifier routing that
  chunk to its own sentence plus the status arm this entry ports. The correction is the port's
  evidence: the arm is house-standard and this file lacked it.
- What it lost: the piped-but-counted step, which buys nothing since a step that cannot fail was never
  owed; and the implicit two-name owed set -- every future case must now decide whether it owes
  `status`, so the vocabulary is explicit where it used to be the shape of a two-term tuple. The
  The `--self-test` summary's count word is prose with a number in it --
  `2adea1ba:scripts/check-decisions.py:3447` "seven Makefiles each owing a named sentence, the cross-log id rule, " is true on these bytes
  bytes and is the maintenance line an eighth case will expose. The loop variable #472's review called
  shadowed is renamed `says` rather than argued about.
- Checkpoint: 62b23c3
- Effect: three files again. `scripts/check-decisions.py` +82 -13 against the checkpoint: the arm, the
  third sentence, the seventh case, the rename, the corrected comment. `factory/DECISIONS.md` 15852 to
  15912 lines: H-0310's follow-up row rewritten in place and this entry appended, no other row
  edited. Ninety-two coordinates over seventy-four rows were re-aimed by the shipped `scan_citations`
  -- fifty-two charged by the H-0310 append, forty by this round's two script-line moves at +2, the
  head's two comment rewords, and the debt repairs, fourteen by the NEXT head restack at +8 -- every
  re-aim driven off the gate's own named line, never a guess. `NEXT.md` 3106 to 3114: its head
  re-laid above the carried Record with that Record's rows unrenumbered.
  `python3 scripts/check-decisions.py` on these bytes answers rc 0 with 379 entries,
  1240 `path:line` citations, 583 owing an anchor -- unchanged, because every coordinate
  this entry writes carries its flush fragment on its own physical line -- 0 refused outright, and
  the seven `Effect:` receipts the counter recognises are the earlier entries' -- this Effect is
  prose beside no diff, so it names no tally of its own (#389). `--self-test` answers 83 cases that must fail and 54 that must pass,
  up from the 82 and 54 `H-0310`'s row recorded there; that row keeps those digits as what it measured
  at its commit, which is #389's rule and why nothing above edits it.
- Follow-up: one guard for all four readers of `verify`'s recipe stays its own ticket; with this port
  all three Python guards hold the same arm, so consolidating them now folds one sentence instead of
  reconciling three. The single reused refusal sentence `check-denies.py` and `check-doc-labels.py`
  still print is merge-commit prose, unchanged at #472's review's own instruction.

## H-0312 · Every activation starts the user's MCP servers inside the unit's own cgroup and ends by SIGKILLing a Wine grandchild 24 times a day: does the fence ride on the dispatch's environment, in the harness's project configuration, in a pinned `HOME`, in a deny naming today's three servers, or in how systemd is told to tear the cgroup down?

- Question: read from inside a live activation on 19 Nov by a session that asked the kernel rather
  than a tool -- `/proc/self/cgroup` naming
  `/user.slice/user-1000.slice/user@1000.service/app.slice/parental-lockout-factory.service`, and
  that cgroup's `cgroup.procs` holding twenty processes, three of them the three `mcp` entries of
  `~/.config/opencode/opencode.json`, one of which is `StudioMCP.exe`, a Windows binary under
  Vinegar's Wine. systemd keeps the bill for what a `Type=oneshot` unit tears down, and
  `journalctl --user -u parental-lockout-factory.service` read per day answers: 17 Nov 24 lines of
  `State 'stop-sigterm' timed out. Killing.` and 24 kills, every one `winedevice.exe`; 18 Nov 6 and
  6, again every one `winedevice.exe`; 19 Nov 0 up to the read at 20:18Z, with one activation that
  day still holding the stop 44 s with nothing in the journal to explain it (`REAP-HELD hold=44s
  how=unexplained`, 17:11:09Z). The ticket answers 18 of 18 activations today, which is the shape
  this read confirms and the bucket it cannot: its excerpts render at `+05:30` and this box renders
  the same journal at `-05:00`, so the two readings share no day boundary and only the total is
  comparable -- 30 timeouts, all of them killing `winedevice.exe`, in the two days before this read.
  Nothing in the harness asked for any of these processes. Where does the fence go?
- Options: one `mcp.use` deny handed to the session on `OPENCODE_CONFIG_CONTENT` at the dispatch |
  the same deny in the harness's own project `.opencode/opencode.jsonc` | a pinned `HOME` and
  `XDG_CONFIG_HOME` for the tick | a deny naming the three configured servers | no fence, and
  `KillMode=process` in the unit so the teardown stops killing
- Chose: one `mcp.use` deny handed to the session on `OPENCODE_CONFIG_CONTENT` at the dispatch
- Why: an environment layer is the only one of the five whose scope is exactly the tick. The project
  file is read by every session opened in the harness directory, a person's included, so fencing
  there takes the user's own servers away from interactive use of the same tree in order to fix a
  queue's teardown -- and the deny list already in that file is the boundary of a headless run,
  documented at its own head as not a sandbox, which makes it the wrong file to grow for a cause that
  has nothing to do with irreversibility. A deny naming three servers fences today's names and lets
  tomorrow's back; 18 of 18 is a property of the class, not of the list. The pinned `HOME` was tried
  and refused on measurement rather than on taste: with `HOME` pinned to a fixture declaring three
  servers, `opencode --standalone mcp list` answered `No MCP servers configured`, so the instrument
  could not tell a fence from an empty environment, and what else the pin hides -- auth, saved
  sessions, the user's agents and skills -- is a new runtime for the tick bought with three children.
  `KillMode=process` answers the wrong half of the ticket: it stops systemd killing the grandchild
  and leaves it running, turning 24 kills a day into a leak, and the supervisor's teardown semantics
  are not this unit's to relax. The chosen layer costs one assignment in the one function that
  dispatches. Its mechanism is documented -- a denied MCP server is removed however it was configured
  -- and it was measured on the installed client rather than taken from the page: v2.3.0, `HOME` and
  `XDG_CONFIG_HOME` pinned to a fixture declaring a server named `fence-probe`, `opencode
  --standalone debug config` prints `mcp.use` and `deny` beside that server with the layer handed
  over and prints the server with no policy line without it. `--standalone` is load-bearing on the
  probe: without it the client asks the shared background service, booted with somebody else's
  environment (`Managed service port 49374 ... already in use` here).
- Refused as above its own class: confining what may stand in the cgroup at all -- #390's sandbox and
  namespace options -- is tamper-resistance semantics, which is a maintainer's call and not an
  agent's. This entry closes nothing of that half and says so on the ticket.
- Checkpoint: 3102bf5
- Effect: one export in `factory_tick`'s `env`, one constant, a section at the end of
  `docs/factory.md`, and legs in `factory/selftest.sh` that pin the value, the hand-over and the
  layer. The legs are the ordinary fixture pass's own machinery -- `proc_new`, `proc_plant`,
  `proc_run` and `proc_mutate_factory` -- because the probe that answers "what did the session get"
  has to be a session, and the control is the shipped env line replaced by an inert one, one hit or
  refuse.
- Follow-up: the instrument for what this entry actually claims is the unit's cgroup, and only an
  activation stands in one, and `docs/factory.md` spells that read out for whoever runs the first tick
  after the merge: the cgroup should hold no MCP server. Second, the fence removes the most likely
  subject of `H-0123`'s `how=unexplained` rows without closing that standing question: a 44 s stop
  with nothing in the journal is still a 44 s the timer cannot re-arm through.


## H-0313 · The base sync's recipe is right on the two regions it measured and silent on the third, where fourteen pointers into the hand-off file are true of neither parent

- Question: `origin/main` merges into `issue-390` with `factory/DECISIONS.md` the only conflicted path, and the 20:41Z review hands a resolution it built and ran numbers over. Does this round treat that recipe as the answer, or as the two regions it names — and what does it do about the coordinates the recipe does not name, because the file holding them did not conflict?
- Options: one side of region 1 taken whole, `--theirs` or `--ours` | the review's two named regions resolved exactly as written and nothing else | the recipe followed where it is measured and the merged bytes re-derived where it is not, counting the fourteen hand-off pointers as a third seam | abort the sync and leave the branch to a later unit with the conflict recorded
- Chose: the recipe followed where it is measured and the merged bytes re-derived where it is not, counting the fourteen hand-off pointers as a third seam
- Why: all four were available and three are refuted on these bytes. Taking one side whole answers rc 1
  twice over. `--theirs` refuses the gate coordinate trunk moved, because that side's copy of the file
  has no line to open, and `--ours` refuses this branch's two shell coordinates for the same reason in
  the other direction: the fused row keeps each parent's quoted anchor with the other parent's number.
  That is the review's own caveat — "each side's numbers are true only of its own tree" — arrived at by a
  different road. Resolving only the two named regions is what this round nearly shipped, and the run
  refuted it rather than argument: `python3 scripts/check-decisions.py` answered rc 1 naming seven rows
  whose `NEXT.md` pointer sits on a row that does not hold the sentence it quotes, and gave for each the
  line it should have been. The reason the recipe cannot see that seam is the shape of a hand-off. The
  base and this branch carry those fourteen pointers at `e29118d:NEXT.md:2322` and `e29118d:NEXT.md:2426`;
  trunk re-aimed the same two rows for its own head to `b9aef1d:NEXT.md:2411` and `b9aef1d:NEXT.md:2515`;
  and the merged file — trunk's head under this round's — puts them at `088826b3:NEXT.md:720` "quoted from it must name its clock" and `088826b3:NEXT.md:723` "RED on its own shell".
  Three files, three numbers, each true where it was written, and only the last of the three is a promise
  a reader can open today. So the re-aim is done by content identity — one candidate per merged row
  against trunk's rows with the digits normalised out, an ambiguity refusal rather than a guess — and not
  by arithmetic: a pass that trusted the arithmetic wrote one number into all fourteen and the gate
  refused seven of them, the second time in this round that the instrument caught the repair rather than
  the damage. Aborting was the honest option to weigh, because the seam is not in the ticket; it loses
  because the conflict is already paid for and a branch with commits and no pull request is invisible to
  every queue that reads issues. The chosen reading keeps the tail as trunk then this branch, ascending
  with ids disjoint (`main` tops out at `H-0311`), and retires the pull request's `Closes #390` in this
  commit rather than a later one: #390's "What closes it" is four criteria, this branch meets one and a
  half, and a closer on a partial delivery takes the row out of the queue with nothing to re-file it.
- What it lost: the two-region splice's speed — the unnamed seam cost more than the two named ones. A
  re-aim that is one delta (`H=+N`, digits only) is lost too, because arithmetic was exactly what failed;
  the per-row match is slower and it refuses. The pull request's auto-close is lost on purpose. And the
  line the review cited for the fence constant, `e29118d:factory/common.sh:5339` `FACTORY_MCP_FENCE=`, is
  stale by six: the `SC2034` directive that finding needs cannot ride after the assignment, because
  shellcheck refuses a directive placed there with `SC1126`, so it goes above and every line below it
  moves. Neither log cited the constant by line, so the move costs a review's coordinate and no reader's
  promise.
- Checkpoint: 121122b
- Effect: one merge commit of `origin/main` (`b9aef1d`, five commits) into `issue-390`, carrying `H-0313` in the merge commit itself as the ticket's Step 5 rule requires, over four files. Seam 1 is a fusion, not a side, and it is the row both single-sided readings broke: it keeps trunk's `2adea1ba:scripts/check-decisions.py:1277` "for naming two files, both of them the one file" beside this branch's `factory/factory.sh:2531` "A queue that reports a thing once and" and `factory/factory.sh:2357` "The census of every tree" — the first from the parent that grew the gate, the last two from the parent that grew the shell by eight lines. Seam 2 is the tail union: `H-0310` and `H-0311` from trunk, then `H-0312`, then this entry. Seam 3 is the fourteen pointers, seven to `088826b3:NEXT.md:720` "quoted from it must name its clock" and seven to `088826b3:NEXT.md:723` "RED on its own shell", each landing proved by the gate's own anchor comparison. `NEXT.md` carries this round's head with trunk's head beneath it as a `## Record —` line: one level-1 heading, 3231 lines, `check-next-md` OK. `factory/selftest.sh` has the fossil sentence corrected to name `docs/factory.md`, the file that does spell the cgroup read out, and its control leg's plant line re-quoted in double quotes — `od`-proved byte-identical first, because that leg's whole contract is that the planted bytes are the shipped bytes. `factory/common.sh` carries the `SC2034` directive above the constant. Gate on these bytes: `check-decisions` rc 0 at 380 entries, 1240 citations, 583 owing an anchor, 0 refused — the same four numbers the review predicted for its splice, over a tree it never saw; `check-shell` clean, 0.10.0 over 33 scripts; `factory/selftest.sh` 896 passed 0 failed; the whole `make verify` is quoted in the pull-request body beside the `GATE:` line.
- Follow-up: four, named and none opened silently. One, the live cgroup read after the merge, which is
  #390's second criterion and this round's only substantive gap — `docs/factory.md` spells the read out.
  Two, the two fossil coordinates that review's non-blocking list is about, which this round left alone
  because moving one number would split a log row from its own quotation. Both were true where they were
  written and neither opens here: `de01cf0:factory/factory.sh:1517` "a 47-byte log, while the supervisor's own entry said"
  and `de01cf0:scripts/check-decisions.py:646` "nobody can prove still fires".
  The first is the `H-0169` row's, and that row is reproduced verbatim inside a `docs/factory.md` code
  fence, so its repair moves the log row, the fence copy and the anchor quote together or not at all. The
  second is the `D-0061` row's, and trunk's `+179` in that file displaced the sentence it quotes. Neither
  destination is written here as a coordinate on purpose: a row that says where text IS in the tree being
  gated is the shape #374 refuses, and it is the shape the next merge falsifies. Three, the re-review
  this head now wants, which is the supervisor's poke and not this unit's ask. Four, #390's Option B,
  unchanged from `H-0312`: tamper-resistance semantics a maintainer owns.


## H-0314 · The fence's own probe was the fatal statement, so the runner with no CLI died owing nobody a verdict

- Question: `verify` on #473 has been red since the fence legs landed and the check says nothing a reader can act on. `gh run view --job 135888558886 --log-failed` at `55c74aa` ends `factory/selftest.sh: RUN INCOMPLETE -- died with exit 127 after 669 ok and 0 FAIL, before any verdict`, printed 21:19:56Z, with no FAIL line and no leg named anywhere in the log -- while the same head passes on a box that has the CLI. Where does the repair go, and what has to pin it?
- Options: guard the two capture statements and put the legs beside them, where a reader of the fence section looks | a named helper above the captures, so the fatal shape stops existing as a shape | guard both captures with a per-statement status suffix, default the open one for the SKIP arm under `set -u`, and put the two legs at the file's tail -- the placement measured to move zero pointers | a `command -v` probe ahead of the section that SKIPs the whole fence when the CLI is absent | `set +e` around the region | put `opencode` on the runner so the case stops arising | the guard alone, no legs
- Chose: guard both captures with a per-statement status suffix, default the open one for the SKIP arm under `set -u`, and put the two legs at the file's tail -- the placement measured to move zero pointers
- Why: the mechanism is this file's own contract turned against it. `set -euo pipefail` runs at its top and `mcp_cli_open=$(mcp_cli_dump '{}')` is a top-level statement, so a non-zero status there ends the file where it stands and the arm four lines below it -- the one written to print the SKIP for a box with no CLI -- is never reached. `FACTORY_OPENCODE` is a default *string*, not a resolved path (`factory/common.sh` defines it and `factory_preflight` is what refuses a tick over a missing CLI; `make verify` is not a tick), `timeout` answers 127 for a binary that is not there, and 127 under `set -e` is the end of the pass. So the SKIP arm was written for the runner and the runner could not arrive at it. Reproduced at `55c74aa` by taking the CLI off PATH rather than pretending it was missing -- `env -u FACTORY_OPENCODE PATH=<a PATH carrying no opencode> bash factory/selftest.sh` -- and the local death is the runner's line byte for byte: `669 ok and 0 FAIL`, exit 127. Same PATH, this repair: `896 passed, 0 failed` and the SKIP arm prints `opencode could not answer a private instance (rc=127)`. A leg and not a comment, because `no scan can kill the step` is this file's own rule that a warning which cannot fail is not a guard, and the shape had already been warned about twice in its comments and come back: the legs read the shipped statements out of the file through an anchored scan that refuses unless it finds exactly two, aim them at `mcp-cap-no-such-cli`, and require `alive|127`, while the control deletes the guard from the extracted copy and requires `died|127` -- and a mutation that changes no bytes is a refusal, so the control cannot pass by doing nothing. Four negative controls measured before the legs were trusted: delete the guard from the shipped file and leg one goes red while the control stays green; rename the fenced capture and the scan refuses `found 1, want 2`; rename `mcp_cli_dump` and the copy step refuses; add a third call site and the scan refuses `found 3`. A helper above the captures loses on the same arithmetic as the placement, below: anything inserted above a cited coordinate is bought with refusals. A `command -v` probe loses because it answers only "absent" -- the same dump fails with 124 from `timeout`, 126 from a file that is not executable, or a parse refusal, and the arm that reports all of those reads the status; checking the shape before the thing is opened is the pre-open answer this harness already refuses. `set +e` silences every other failure in the region to fix one. Installing the CLI on the runner makes the verdict depend on the box and leaves the SKIP arm exercised nowhere, and the SKIP arm is the branch this defect died on. The guard alone, no legs, is what a cheaper round would ship; it is the line a later edit deletes, as measured by the first control, and the previous tick's two legs already existed to say so.
- What it lost: the legs sit about seven thousand lines from the captures they pin, and nothing in the file closes that gap -- a cross-reference sentence at the capture site is itself an inserted line, which is the arithmetic below. The block also runs after every leg that precedes it, so a reader of the fence section meets the SKIP without meeting its proof. What that bought, as the diff shows: `git diff -U0` answers `@@ -18510,2 +18510,2 @@`, `@@ -18532 +18532 @@`, `@@ -18549 +18549 @@`, `@@ -25598,0 +25599,130 @@`, so every coordinate at or below 25598 keeps its line and nothing above it existed to move -- `python3 scripts/check-decisions.py --citations factory/selftest.sh`, run at `9f04a92` before the edit, counts 220 pointers into this file, 163 of them carrying the quotation the gate compares and 57 without, and the highest coordinate any of them names is 25590. Inserted beside the captures instead, those 163 go red for the next unit to find and the 57 move in silence, because the gate compares only what it can open. This entry inherits the previous tick's repair and overrules its placement: its guard lines are the ones kept, its two legs are the ones moved, and its worktree survives at `~/prj/at-risk/issue-390-quarantine-20261119T220130Z-aa4200c19.patch` for anyone who wants the other reading. That tick took the checkpoint this entry names at 21:43Z and died at 22:01Z on this same statement.
- Checkpoint: 9f04a92
- Effect: `factory/selftest.sh` only -- the captures at `factory/selftest.sh:20171` "mcp_cli_open=$(mcp_cli_dump '{}') || mcp_cli_open_rc=$?" and the fenced one beside it, plus the `fenced dump is not JSON` refusal, which now prints the status it used to discard, and the 130 added lines at the tail: 4 changed, 130 added, the hunk headers as quoted above. Measured at this commit: CI-shape PATH at `55c74aa` `died with exit 127 after 669 ok and 0 FAIL` rc 127; CI-shape PATH here `896 passed, 0 failed` rc 0 with exactly one `SKIP` printed and both new legs ok; this box's PATH, where the CLI answers and those two dump legs run rather than skipping, `898 passed, 0 failed` rc 0, the same number `make verify` counted at this tree before the commit. `make check-shell` 33 scripts 0 findings, `scripts/check-scripts.py` 0 problems, `check-decisions.py` rc 0 with the ratchet unchanged at 583, this entry's citations each carrying a flush fragment on its own physical line. No shipped script outside `factory/` touched, and no GitHub state changed by this entry.
- Follow-up: two, named and none opened silently. One: the runner still never exercises the two dump legs, so the claim that the fence reaches the CLI's configuration layer is pinned only on boxes that have `opencode`; giving the job a CLI is a workflow-file change, which is publishing and not this unit's to make. Two: `~/prj/at-risk` holds four quarantine patches for this branch today (`16:48Z`, `17:11Z`, `19:17Z`, `22:01Z`); the last is this defect, and the other three belong to earlier heads on this branch and were not examined this round.

## H-0315 · The streamed `grep` #352 bought back the expansion's cost with a verdict the expansion never gave: five byte shapes whose only non-whitespace bytes are undecodable answered "holds nothing" where the replaced predicate answered content (#372 item 1, reproduced independently on `9f7a8d8` and re-measured here); the repair is the matcher the replaced predicate was made of, and every pin this round adds lands below the last anchored line of the two files it cites

- Question: #372 names four items and two provenance nits on merged bytes: restore the verdict without
  buying back the 162 s expansion (#352's whole point), close the folded-failure arm, close `dash_ctl`'s
  inequality, correct the fixture's prose, and repair two records -- `H-0173`'s `172 0` read and #352's
  census sentence -- where the records are in a merged PR body and a shared log whose own line numbers
  are cited 36 more times below the repair point.
- Options: (a) `LC_ALL=C grep -q '[^[:space:]]'`: cures the five, opens a sixth in the opposite direction (exotic whitespace becomes content, which is the bug the arm exists to catch), and keeps item 2's folded failure | (b) the whole-value expansion restored: correct verdict, 162 s, refused | (c) the matcher `[[ $clean != *[![:space:]]* ]]`, #372's proposed repair and verified on this box: it IS the replaced matcher, agrees with the expansion on all seven measured shapes, has no failure mode, and costs 0.002 s against the expansion's 15.8-17.3 s on the dense fixture | (d) rewrite the whole function's byte handling: refused, beyond what any requirement asked
- Chose: (c) the matcher `[[ $clean != *[![:space:]]* ]]`, #372's proposed repair and verified on this box: it IS the replaced matcher, agrees with the expansion on all seven measured shapes, has no failure mode, and costs 0.002 s against the expansion's 15.8-17.3 s on the dense fixture
- Why: chosen with item 3 rewritten as `[ "$rc_ok" = 1 ]` on the same arm and the record repairs
  written into the rows they correct rather than annotated beside them: `H-0160`'s `Effect:` now
  carries a `CORRECTED by H-0315` clause naming what the byte-for-byte claim missed; `H-0173`'s
  sentence says the pair reads `1226 35` at head; the #352 body carries both corrections (`gh issue
  edit 352`, read back byte-identical at md5 `2545ed0405697f0d96b6bcd5e5418f03`, both type reads
  naming the pull first). The predicate asks "does this log hold a non-blank byte", and an undecodable byte is one -- the
  matcher and the expansion diverge from a grep exactly because the matcher does not decode; that is
  also why `LC_ALL=C` is not the repair, since a pinned locale buys the five shapes by losing the
  whitespace ones, and #372's sixth row measures the loss. Item 2 dissolves rather than being
  defended: a matcher has no unreachable and no error exit; the shipped comment above the call now says
  what the matcher agrees with and on which seven shapes, which is the sentence #372 said owed the
  truth ("stop saying the verdict is unchanged byte for byte"), and the same sentence was false in
  `H-0160`'s `Effect:` and in the PR body -- all three were repaired, not just the code.
- Checkpoint: f330ff1
- Allocator note: taken before the judgement call; the allocator read `H-0315` twice, the second
  time after a fresh fetch with `origin/main` unmoved at `b9aef1d` (the first read refused itself
  refresh-blind at 343 s, and the refusal is why the fetch precedes the entry).
- Effect: `factory/common.sh` -- `factory/common.sh:5247` "if [[ $clean != *[![:space:]]* ]]; then"
  inside `factory_stop_reason`, with the 12-line comment above it rewritten to state the agreement and
  the five shapes rather than the equivalence that #372 falsified; 12 lines in, 12 out, so every
  coordinate under 4547 in the two logs still opens. `factory/selftest.sh` -- the cost comment above
  `stop_leg 'a dense log is read, not mulled over'` rewritten in its own twenty lines with the fixture's
  measured size (137,835 bytes, 1,301 lines, 5,200 EM DASHes, a 105-byte line at 97 characters; the
  old prose's 127,200/4,800/94 were the 1,200-line draft's arithmetic, #372 item 4) and this box's
  timings (expansion 15.8-17.3 s, matcher 0.002 s); `dash_ctl`'s cost arm at line 19197 of
  `factory/selftest.sh` (moved from 18928 by the `H-0313` sync's fence legs; the re-aim lands in the
  `H-0320` sync) -- now `[ "$rc_ok" = 1 ] && [ "$rc_ctl" = 124 ]` -- closes the stub arm (#352
  item 3: `!= 124` passed a function stubbed to `return 0`; the line is quoted in full because
  `ANCHOR_AFTER` takes no fragment carrying double quotes); and eight legs appended at the file's
  tail, all below `factory/selftest.sh:28110` "claim_leg 'trunk: no gh is rc=5' tci_nogh", the
  last line any log row cites -- six `stop_leg` pins on the shipped function over the five regressing
  shapes plus a prose control. The whitespace side is
  `factory/selftest.sh:28720` "printf '\343\200\200\n' >"$undec_dir/ideospace.log"" ; and the parity leg
  `factory/selftest.sh:28735` "undec_parity() { # -> 0 when matcher and replaced expansion answer the seven shapes identically"
  asks both engines
  the seven shapes under a pinned UTF-8 locale, with the ideographic-space pin and the parity leg both
  SKIPping with the reason named where `locale -a` lists no UTF-8 locale -- a scrubbed `env -i` run
  lives in `C`, where ideographic space is not whitespace by definition (the axis row 7 of the
  `H-0283` Record measures; that row's debt is untouched and stays owed in `NEXT.md`, since pinning a
  locale in `dash_ctl` is not this issue's requirement). The census sentence #372 nit 2 names counts
  three at ship (two comments plus `dash_ctl`'s `rc_ctl` execution) and six on this tree (those, plus
  this parity leg's execution of the old shape, plus two live whole-value expansions in other functions
  that are not blank tests); the #352 body now says so. Measured on these bytes: the five shapes answer
  CONTENT through the shipped function and IDEOGRAPHIC SPACE answers rc 2 `no output at all` under
  `LC_ALL=en_US.UTF-8`; `make check-shell` -> `check-shell: 0.10.0 over 33 scripts`, exit 0; the suite
  and `make verify` tallies are quoted in the pull-request body from the runs whose logs are named
  there, never here (#1180).

## H-0316 · The one trunk row citing a stranded id named an entry no lineage of `main` holds, and the claim it was made for belongs to the row that created the class

- Question: what is owed to a reader who follows an id out of `H-0151`'s `Why:` and lands in a hole?
  `factory/DECISIONS/H-0151.md:27` "keys on the class alone, so a branch row needs no new arm" closes a
  sentence resting on one claim -- that `delivered` is already the class whose whole job is to start
  nothing -- and attributes it to an entry no history of `main` contains. Measured 19 Nov at `25d2904`,
  taking the census #393 asked for with a regex wider than the gate's own: 383 heading-shaped lines in
  the two logs against 382 entries the gate parses, and 174 id tokens in the log text naming none of
  them, across 23 distinct ids. Four records are stranded on branches with no open pull request; this
  is the only one a row on trunk cites. The id is in no tree in this repository's refs except one
  never-pushed local ref, `backup-tip` (tip `8baeea9e9`, whose own checkpoint object is on no
  remote-tracking ref: `git branch -r --contains` answers empty for it), and whose pull request #285
  closed with the branch unmerged.
- Options: (a) restore the stranded entry verbatim so the id resolves | (b) re-aim the citation at the
  entry that created the class and states the claim in its `Chose:` | (c) keep the id and qualify it
  with the ref that holds it | (d) drop the clause and claim nothing about the class | (e) escalated to
  a maintainer
- Chose: (b) re-aim the citation at the entry that created the class and states the claim in its
  `Chose:`
- Why: (a) buys an id and not the claim. The stranded record is about a refusal list that reads
  `backup/*` while the ref is `backup-tip`; measured in its own bytes it says "delivered" twice as
  prose and never as the class this sentence is about, and it carries no `Effect:` field naming the
  class or its arm. It is also not free: appended to the harness log with its id renumbered -- which
  the duplicate-id rule forces -- it took the anchor debt from 583 to 584 and the gate refused the run,
  because the pointer inside it to `factory/factory.sh` carries no anchor. The ratchet was right to
  refuse: a restored record is new debt, spent to make a grep hit. (b) is free and true. `H-0053` is
  the entry that cut the class, and its chosen option is the sentence the citation is making:
  `a5d6ab29:factory/DECISIONS.md:1095` "the verdict built out of five facts GitHub already holds". One id token
  changes and the row points at a decision that says what the row says it says. (c) is a pointer to
  bytes nobody else has: the ref is local, so the coordinate cannot be opened from a clone. (d) deletes
  the reason the third option was refused, which is the content of the `Why:` it sits in. (e) was
  considered and not taken: nothing here adds a dependency, changes tamper-resistance semantics,
  publishes a ref, or deletes data -- it edits one token and appends this record. The half that DOES
  need an authority is left where it belongs: the other three stranded ids are on someone else's
  branches, and putting them on trunk means publishing another branch's record, so #393 keeps that
  judgement and this entry does not preempt it.
- What it lost: the id itself. A reader who greps the logs for it now finds only this row, which names
  it once as the thing that was removed. That is worth writing down because the same gate #393 asks for
  -- refuse a citation whose id has no heading -- will judge this row too unless it judges new
  citations rather than every token: 174 tokens already fail that test, so a gate that reads all of
  them cannot be turned on at rc 0, and this row is the smallest case of the difference.
- Confidence: high on the defect and on the re-aim; medium on the census being the whole stranded set,
  because the wider regex is one reader's reading of what a heading looks like, and the gate's own
  parser disagrees with it in exactly one place, which is the row H-0317 turns into a refusal.
- Revisit: if `backup-tip` is ever pushed or its pull request reopened, re-read whether the record
  should exist on trunk for its own sake; the citation this row re-aims does not need it either way.
- Checkpoint: 7ad14c4
- Effect: one id token on the row cited above, and this record. The census this entry reports is
  re-runnable from the two logs and `git for-each-ref`; the append sits at the end of the file, so no
  line above it moved and no pointer into it changed -- `--citations` on this file returns the same
  rows it did at the checkpoint, which is the check that made appending here the legal place for a
  new entry.

## H-0317 · One heading in ten thousand was invisible to every rule in the gate, and the fix is a refusal that can only fire on the shape

- Question: what does this gate owe a record whose heading it cannot read? `parse` finds entries with
  `ENTRY` and every other rule walks the list it returns -- required fields, the `Options` count, the
  `Chose:`-against-`Options` agreement, checkpoint existence, id reuse and ordering, the filed-name
  layout rule, the cross-log duplicate -- so a line that puts an id where a heading belongs, behind a
  separator `ENTRY` does not accept, is not malformed to this gate. It is absent. Measured 19 Nov at
  `25d2904`: the two logs parsed 382 entries while 383 lines in them begin with a heading and an id,
  and the extra row had been sitting under a green `make verify` for two days.
- Options: (a) widen `ENTRY` to accept the separator the row used | (b) keep `ENTRY` and refuse any
  heading-shaped line it cannot read | (c) repair the row and add no rule | (d) escalated to a
  maintainer
- Chose: (b) keep `ENTRY` and refuse any heading-shaped line it cannot read
- Why: (c) is the state that produced the defect: the row is repaired by hand and the next one arrives
  the same way, and #393 was filed precisely because a reader found a hole where a decision should be.
  (a) splits the definition of a heading across three readers that already disagree. The allocator
  counts one without testing any separator at all -- `factory/next-decision-id.sh:570` "id = substr(line, 4, 6)", taken off a line whose whole test, one line above, is that it begins with `## ` -- which
  is why `H-0243` exists although the gate never saw `H-0242`: the allocator allocated past it while
  the gate refused to read it. Adding a second legal separator to `ENTRY` would leave the allocator
  right and the gate's example rule, whose self-test refuses an example heading `ENTRY` cannot parse,
  holding a shape the allocator does not test. (b) is one regex, wider than `ENTRY` on purpose, and it
  makes the gate see what the allocator already saw without letting any new spelling through. (d) was
  considered: a new refusal changes what a unit can commit, which is the kind of thing this log keeps
  asking a maintainer about -- and declined, because it refuses only a shape no entry in either log has
  ever used to pass, so it cannot turn a green branch red, and the four classes reserved are dependency,
  tamper-resistance, publishing, deletion.
- What it lost: the entry the row was, and two refusals that had never been allowed to reach it. Making
  it visible made it parse, and it then refused on its own bytes: first as missing Question, Options,
  Chose, Why and Checkpoint, because its fields are written as unbulleted paragraphs in the style the
  monoliths stopped using, and then because its `Chose:` ends in a period where the option it chose,
  recorded in the same entry, does not -- so `Chose not in options`. Both were repaired in place, and
  the repair is byte-neutral on every row it touches because the anchor gate refuses an entry that
  moves a cited line: 583 is the debt and it may only fall, so a new entry here sits at the end of the
  file and the separator fix keeps its width by trading the three-byte em-dash for a two-byte middle dot
  and a space. `Confidence` and `Revisit` were already in the row; `Scope` and `Status` were, too, and
  are still not fields the parser reads.
- Confidence: high on the rule and on both repairs -- the self-test fixture proves the readable
  separator passes and the unreadable one is refused, and re-running the control against the gate as it
  was at this checkpoint makes the leg fail, so the leg has teeth rather than a verdict. Medium on the
  census being the whole set: the wider regex is one reading of what a heading looks like, and it is
  deliberately the widest reading, which is how it would find a row at three or four `#` as readily as
  the one it found.
- Revisit: when #429 phase 1 makes `DECISIONS/<id>.md` valid, a filed entry whose FILENAME is right and
  whose HEADING is malformed still refuses here -- `layout_problems` checks the id in the name against
  the id in the heading, and that comparison needs a parsed entry, so this rule is the one that keeps
  the filed layout honest at its own seam.
- Checkpoint: 54f9a84
- Effect: `HEADING_LIKE` and `invisible_heading_problems` in `scripts/check-decisions.py`, called from
  the per-file loop after `checkpoint_problems` -- that seam is the only place a per-file rule can be
  added without moving a quoted line, and the definition sits below every citation aimed into that file
  for the same reason. One leg, `gate: an unreadable heading`, planted in `factory/selftest.sh` above
  the tally block so the count below it does not move. Repairs to the row named above, byte-neutral at
  86 rows changed and none added or removed, and this record.

## H-0318 · An id citation that names no entry is reported with its count and its names, because the count is 152 and a refusal on the first day indicts every branch

- Question: the gate opens `path:line` citations and nothing else, so `` `H-NNNN` `` in prose can name a
  record that does not exist with `make verify` green. What does it do about that class now?
- Options: (a) refuse -- every such citation fails `make verify` | (b) report it on the clean run, with
  the count and the ids named | (c) say nothing until the rows are repaired, then refuse | (d) escalated
  to a maintainer
- Chose: (b) report it on the clean run, with the count and the ids named
- Why: #393 reserved this exact call -- "The ratchet question for that new class is the user's, not a
  unit's ... so a unit that lands the check should land it as a report-only list first and say how many
  rows it finds" -- so the shape is asked for, not inferred. The count is why the refusal is not:
  measured at `origin/main` `25d290478`, 152 citations name 22 ids with no heading in either log, and 21
  of the 22 have no heading on ANY ref this clone holds (`refs/heads` and `refs/remotes` both swept),
  `H-0122` on `backup-tip` being the exception. Read as classes rather than as a number: 79 citations of
  11 ids are fixture names quoted as evidence of a measurement (`D-0001`-`D-0010`, `D-0020`, `D-9999`),
  never meant to be entries; 35 of 4 are the documented holes and the documented renumber (`H-0031`,
  `H-0032`, `H-0057`, `D-0027`), each explained in prose on trunk; 31 of 3 are the allocator-race ids
  named inside the very entries that explain the gap (`H-0260`, `H-0262`, `H-0277`); 4 of 3 are prose
  about a collision resolved by renumbering (`D-0091`, `D-0094`, `D-0099`); and 3 of 1 is `H-0122`, the
  stranded record that opened the issue. (a) turns every branch red the day it ships, including the one
  landing it, and sets a constant over a corpus whose largest class is fixture prose. (c) is the silence
  the issue names -- count unchanged, exit 0, the pointer false forever. (d) is what the class ends at,
  but not here: a report refuses nothing and publishes nothing, so nothing irreversible happens while it
  waits, and the number it prints is what the maintainer needs in order to decide.
- What it lost: the count does not fall when a pointer is re-aimed, because a record that explains a
  stranded id necessarily names it: `H-0316` took three citations of `H-0122` out of the log and the prose
  that explains the re-aim cites it again, so the census books the repair as a dangling mention. Read this
  report against `origin/main` `25d290478`, where it is 152 and 22, and not against the branch repairing
  it, where the entries that repair it keep it alive -- its floor is the number of records that explain the
  gaps, not zero, and the sentence says `Reported, not refused` so the number cannot be read as a verdict.
  A `#`-qualified mention (`backup-tip:factory/DECISIONS.md#H-0122`) is exempt by design, which makes
  naming the ref the cheap repair for a stranded id and means the class can be satisfied without restoring
  anything. And the line is capped at 30 names with the remainder counted, so a corpus that grows past the
  cap loses the list and keeps the number.
- Confidence: high on the mechanism -- one leg plants the mention and requires a green run that names the
  id, and requires the same fixture without the mention to say nothing at all; re-running the leg against
  the gate as it stood at the previous checkpoint makes it fail on the planted id, so the leg measures the
  sentence rather than the fixture. Medium on the classification above: the 22 ids and their counts are
  machine-read, which class each one belongs to is my reading of the prose around it, and the line prints
  all 22 so a reader can disagree without re-deriving anything.
- Revisit: the number this prints is the number a `POINTER_DEBT`-shaped constant would take, and that is
  the user's call (#374 argues the ratchet forbids debt rising without obliging it to fall). When it is
  set, the fixture-id class and the `#` exemption have to be decided in the same breath or the constant
  counts `D-9999`.
- Checkpoint: 7d75b65a2
- Effect: `scan_id_mentions`, `dangling_line` and `DANGLING_SHOWN` at the bottom of
  `scripts/check-decisions.py`, called from the clean-run block beside the tally line. That seam -- below
  every row the two logs quote out of this file -- is what keeps the move invisible to the anchor gate:
  the citation run before this entry and the run after both print 1258 citations and the same debt of 583,
  and the entry count moves 385 -> 386 by this entry alone. One leg, `gate: an id citation with no entry`,
  appended below the leg H-0317 added so nothing above it moves.

## H-0319 · Three decision records live on refs no pull request has ever had, and the one repair that fits `D-0053` is publishing someone else's dropped branch

- Question: `D-0053` and the navigation `D-0015` live only on `wip/issue-204-dropped-6bfd528`, and
  `D-0019` only on `wip/issue-211-dropped-1df729a`; neither ref has a pull request in any state. `D-0053`'s
  own `Chose:` is "deliver the branch unchanged as an open pull request that records the drop", and there is
  no such pull request. What does a unit do?
- Options: (a) open both pull requests itself as drafts -- the act records the drop and merges nothing |
  (b) re-open #204 so the queue sees the gap | (c) comment on the issue and take no write action |
  (d) escalated to a maintainer
- Chose: escalated to a maintainer
- Why: `AGENTS.md:52` "naming what is owed, and stop. Adding" -- and the instruction above it names the class: the
  four decisions not an agent's to make are a third-party dependency, security or tamper-resistance
  semantics, publishing, and deleting data. Opening a pull request whose commits are another unit's dropped
  work is publishing, and this repository's policy makes the consequence concrete rather than
  hypothetical: the factory never merges without an approving review, so the only durable thing an agent
  can create here is a standing request a named human must dispose of, under an agent's name, on a branch
  its own author marked `do not merge` in the one case where that was written down (`#285`, the
  `backup-tip` copy). (a) is exactly what `D-0053` chose for itself and never executed five weeks ago,
  which argues the maintainer should execute it, not that an agent should do it unasked. (b) re-opens #204,
  measured `CLOSED` at `2026-11-09T17:11:02Z`, and a re-open is a queue-visible state change on an issue
  whose UI asks are being worked by #387 -- a unit inventing work for another unit is not a repair. (c) is
  the fallback this entry in fact does, but not as the whole answer: a comment leaves nothing in the
  repository that says these refs are load-bearing, which is the actual hazard.
- What it lost: the reversibility record for a dropped design stays on two loose remote refs that
  `AGENTS.md`'s Worktrees section tells every reader to remove, and #387 -- open, in the same UI area,
  asking why two of #204's asks never reached `main` -- still has no way to find out. Nothing in the tree
  marks either ref as holding the only copy of a decision, so the protection is this entry and a comment.
- Confidence: high on the state, each row re-read for this entry: `git show
  origin/wip/issue-204-dropped-6bfd528:DECISIONS.md` holds both headings and the `Chose:` line quoted
  above, and `gh pr list --state all --head <ref>` answers `[]` for both refs -- a first read of the whole
  queue was the default 30-row `gh pr list` page and said "no pull request" for `backup-tip` too, which is
  false (#285 exists), so the per-ref server-side filter is the read that stands. Medium on the shape of
  the repair itself: whether two draft pull requests are better than one prose disposition on trunk that
  retires the records is a judgement about the log's future readers, and it is the maintainer's.
- Revisit: when a maintainer answers -- either the two pull requests exist, or a prose disposition lands
  and the records are no longer stranded, at which point the refs are ordinary stale refs and their removal
  is its own escalation.
- Awaiting: a maintainer decision on whether the drop records on `wip/issue-204-dropped-6bfd528` and
  `wip/issue-211-dropped-1df729a` are opened as pull requests or disposed of in prose on trunk. No ref is
  deleted, no pull request opened, and #204 stays closed until that answer.
- Checkpoint: 3092cbaae
- Effect: this entry and a `question`-labelled comment on #393 naming both refs, the headings each holds,
  and the reads above. No branch, pull request, or ref changed.

## H-0320 · The sync into `issue-372` meets a seam whose two rows both name a line 4547 that only this merge can make true, a junction that owes an ordering rule, and a hand-off whose own head moved both parents' digits out from under eighteen pointers: side, union, or open the file and see?

- Question: `gh pr view 474` read `OPEN`, `APPROVED`, `CONFLICTING`, `DIRTY` at `2026-11-20T00:33Z`
  with head `9db68fc7f707b3c3c0f1a75d5f1f950c83b76fe4` matching this checkout and checks green, and
  both type reads named the pull before any write (a PR number is not a type); `git merge
  origin/main` (`25d2904`, #473's merge, whose incoming entries are `H-0312`–`H-0314`) conflicted in
  nine hunks in `factory/DECISIONS.md` and one in `NEXT.md`. Two of the nine are adjudications. The
  seam inside the `H-0313` sync entry: each parent re-aimed the same two seam rows, ours onto the
  matcher this branch shipped and trunk's onto the streamed blank test trunk still held, and the
  merged bytes keep this branch's fix — `factory/common.sh:5247` "if [[ $clean != *[![:space:]]* ]]"
  is the matcher, so trunk's row of that pair is false here; and trunk's second row names
  `factory/factory.sh:2025` "factory_stop_marker TICK-UNDELIVERED" where trunk's prose claims the
  `factory_stop_reason` caller, because only trunk moved `factory.sh` and this branch moved it not
  at all — false as written, true as this fusion ships it. The other seven hunks are digit seams
  pointing at this file's own two hazard rows in `NEXT.md`, where each parent grew the head by its
  own line count, so both parents' digits are false on these bytes and neither side's file can ship
  whole. The tail junction seats trunk's `H-0312`–`H-0314` against this branch's `H-0315` under the
  shared `H-0311`. And the hand-off: two heads, two wordings of the issue-391 Record heading (trunk
  one heading, this branch a duplicated pair), and `H-0315`'s four `factory/selftest.sh` coordinates
  that trunk's fence legs moved out from under — each one false on the merged bytes, none of them a
  refused row until some later reader opens the file.
- Options: (1) `--ours` or `--theirs` for either conflicted file | (2) rebase the branch onto
  `origin/main` and force-push a clean stack | (3) merge, and adjudicate on the merged bytes: open
  every line every seam row names, fuse the seam per citation where each parent moved a different
  file, seat the junction by ascending id, re-head the hand-off under `H-0286`'s rule and re-aim
  every hand-off pointer onto the row the shipped gate opens, and write this box for the union |
  (4) leave the branch `CONFLICTING` and report
- Chose: (3) merge, and adjudicate on the merged bytes: open every line every seam row names, fuse
  the seam per citation where each parent moved a different file, seat the junction by ascending id,
  re-head the hand-off under `H-0286`'s rule and re-aim every hand-off pointer onto the row the
  shipped gate opens, and write this box for the union
- Why: the seam rows are not one claim that lost an argument; each parent's digits were true on the
  tree it last held, and this is the only shape where they are true again — so tie-break 3 is not a
  judgement call at all but a file open: the merged bytes answer every coordinate in this box by
  name, and nothing waits on a maintainer, which is the `H-0309` `PENDING` class the gate reads and
  the `H-0313` sync entered by refusing it on the same evidence. Tie-break 1: no option touches
  fewer paths than the one whose paths are exactly the merge's own. Tie-break 2: practice —
  `H-0271` fuses seam rows by truth at the merged tree, `H-0283` fused this same seam's predecessor
  when one parent moved one file, `H-0286` re-heads hand-offs and retires stale Records with a
  recovery pointer rather than deleting them. Tie-breaks 4, 5: mechanical and consistent with
  `AGENTS.md` — merge-only history, never a rewrite of a branch under review, so (2) is out before
  it is weighed. Tie-break 6: one merge commit, reversible by `git revert`. What (1) loses by
  name: either side whole refuses anchored citations the other side's rows made true — `H-0313`
  measured that exact trap on its own seam — and `--ours` would additionally resurrect the
  duplicated Record pair trunk already retired.
- Checkpoint: 1abb7b5
- Effect: this merge commit alone, `git merge origin/main` into `issue-372` over `1abb7b5`. The
  `H-0313` seam ships fused per citation: row one is this branch's, its pointer
  `factory/common.sh:5247` "if [[ $clean != *[![:space:]]* ]]" opening flush on the matcher's line,
  and row two is trunk's, its pointer `factory/factory.sh:2025` "factory_stop_marker TICK-UNDELIVERED"
  opening flush on the marker call; the fused rows keep each parent's own following prose.
  The tail junction ships `H-0311` shared, then
  `H-0312`–`H-0314`, then `H-0315`, ascending, no id renamed; `grep -c '^## H-'` counts 309 at this
  head (this box included) and the ids read unique and ordered. The hole set is trunk's seven —
  `H-0031`, `H-0032`, `H-0057`, `H-0122`, `H-0260`, `H-0262`, `H-0277` — and `H-0316`–`H-0319` are
  journalled to sibling ticks and ship on `origin/issue-393`, which is the ceiling the allocator
  read; the allocator answered `H-0320` on a `REFRESH 55s union` read with no `PENDING` and no
  `REFRESH-BLIND`, and `## H-0320` sat on no ref this clone could name. `H-0315`'s four moved
  coordinates were re-aimed by opening each destination first: 18928 to 19197 (the line is all
  double quotes, which `ANCHOR_AFTER` cannot take, so the move is this box's own dated sentence and
  a bare line count, not a path:line pointer), 25321 to 25590, 25801 to 26200, 25816 to 26215.
  `NEXT.md` re-heads at 3359 lines under `H-0286`'s rule: one `#` box naming this sync, both
  parents' heads demoted to `##` Records above their own bodies, this branch's duplicated pair of
  issue-391 headings retired in favour of trunk's newer single wording and recoverable at
  `git show 1abb7b5:NEXT.md`, and the two inherited hazard rows kept verbatim — this round fixes no
  issue's substance and the row that refuses `check-close-verb` still refuses it at its new lines.
  Eighteen hand-off pointers re-aimed, each destination opened before its number written: nine
  `088826b3:NEXT.md:720` "the row about #425 says" and nine `088826b3:NEXT.md:723` "RED on its own shell." —
  `2527` on trunk's bytes and `2467` on ours, both numbers false here. The zero-loss
  census, digits folded per path against the merge base `b9aef1d`: this side's additions absent from
  the merged tree are three lines of `NEXT.md` (its head, demoted, and the retired duplicate pair)
  and one line of `factory/DECISIONS.md` (the `H-0315` `Effect:` row re-aimed by hand); trunk's
  additions absent are one (its head, demoted); trunk's nine `factory/DECISIONS.md` and twelve
  `factory/common.sh` whole lines absent raw are this branch's deliberate replacements — the
  streamed blank test #372 exists to delete, and the `H-0259`/`H-0311` prose #472 corrected — the
  merge keeping this branch's copy of every line this branch was opened to change. Measured:
  `python3 scripts/check-decisions.py` before this box answered `383 entries` and `0 refused
  outright` with `583` owing an anchor, and with this box in the tree the same command answers
  `384 entries`, `0 refused`, and the same `583` — every citation this box adds is anchored flush or
  written as a bare line count precisely so that number cannot move; `bash scripts/check-next-md.sh`
  answers `check-next-md: OK` (3359 lines, one heading naming the unit, owed section present); the
  suite and `make verify` tallies are quoted in the pull-request body from the runs whose logs are
  named there, never here (#1180).
- Follow-up: the standing rows carried into the hand-off unchanged — the re-ask this push spends is
  the supervisor's poke (`H-0010`). `AGENTS.md:10` "Do not merge a pull request by hand" still
  reads so at this head; merging is nobody's here.

## H-0321 · The same branch meets a second append tail inside a day, and this time the tail IS the whole conflict: trunk added four rows where this branch added legs, so nothing is mutually exclusive and the only judgement left is which side's bytes arrive first — take a side, union with the order free, or union with the order bought by where the two logs' anchored citations already point?

- Question: `gh pr view 474` read `OPEN`, `APPROVED`, `CONFLICTING`, `DIRTY` at `2026-11-20T02:05Z`
  with head `b01294c8d28e14f875a5d0c02335d18ae006875d` matching this checkout — the very head the
  01:45Z review approved — and both type reads naming the pull before any write; `git fetch --prune
  origin` left `origin/main` at `64b2813` (the #478 merge, incoming product `D-0091` and harness
  `H-0316`–`H-0319`), this branch 5 ahead and 12 behind, and `git merge-tree --write-tree` named two
  conflicted paths and no third: `factory/DECISIONS.md`, where ours is `H-0315` above `H-0320` and
  theirs is `H-0316`–`H-0319`, and `factory/selftest.sh`, where ours is the 61-line `#372` leg block
  and theirs the 187-line pair `H-0317` and `H-0318` ship. Both are append tails at EOF, so the
  content question is already settled — the union keeps every intent — and what is left to decide is
  the order, which decides which side's anchored coordinates survive the merge.
- Options: (a) `--ours` or `--theirs`, one side whole | (b) union both files with the order free,
  trunk's legs first because trunk outranks a branch | (c) union both files, the log junction by
  ascending id and the leg-block order chosen by where the two logs' anchored citations already
  point, re-derived from the merged bytes | (d) rewrite this branch instead of merging it | (e)
  escalate: which side of an append tail wins is a maintainer's call
- Chose: (c) union both files, the log junction by ascending id and the leg-block order chosen by
  where the two logs' anchored citations already point, re-derived from the merged bytes
- Why: the order is a citation-cost question and it was answered by counting, not by rank. Trunk's
  log names no coordinate at or above 26000 anywhere in `factory/selftest.sh` — the highest it prints
  is 25590 — while ours names two inside its own block, `factory/selftest.sh:28720` "printf '\343\200\200\n' >"$undec_dir/ideospace.log""
  and `factory/selftest.sh:28735` "undec_parity() { # -> 0 when matcher and replaced expansion answer the seven shapes identically".
  Seating ours first leaves that block starting on the line it started on at `b01294c8`, so the merge
  moves zero anchored citations in that file: both numbers were re-read in the merged bytes and
  compared to the `HEAD:` blob, and trunk's block is byte-identical to its own parent at `+61`. The
  mirror order was measured, not asserted: a script outside the gated tree rebuilt both orders from
  this head's blob and located the two fragments those rows quote — ours first keeps them on the two
  lines `H-0315` names, trunk first displaces both by 188 lines (26388 and 26403). So the alternative
  falsifies two anchored rows and buys nothing, because there is nothing of trunk's to pay for —
  its rows carry no pointer into that tail. `--ours` loses because it deletes trunk's four records and
  both new gate legs; `--theirs` loses because it deletes `H-0315`, which is the entire content of
  #474, and `H-0320`. (d) is not available here: force-push is denied to a tick and rebase merge is
  off on this repository, so a merge commit is the only shape a conflicting branch can take. (e) loses
  on the list, not on cost — no dependency, no weakened tamper property, no publish, no deletion — and
  an append tail whose both halves are additive is the one conflict with no trade to escalate. The
  ascending-id rule for the junction is not invented here: it is what `H-0320` seated one day ago, and
  the gate's own positional check agrees, printing 390 entries and 0 refused on the merged log.
- What it lost: the merged `factory/selftest.sh` tail now has a load-bearing ORDER that nothing
  checks. A future merge seating trunk's block first moves 26200 and 26215 and falsifies two anchored
  rows in `H-0315` at the moment it merges, and the gate reads coordinates, not order — it stays green
  while the pointers part, which is the same class as #318 measured for a pointer wrong by three
  lines. Second loss, stated because this is the second time in one day: the junction grew to six ids
  across two parents in twenty-four hours, so the tail-union arithmetic is now proportional to the
  append rate and this conflict is scheduled to recur at the next trunk merge; #428 already names that
  class (one shared append tail per artifact) and this entry adds a datum to it, not a repair.
- Checkpoint: c59ab05
- Effect: one merge commit of `origin/main` (`64b2813`, twelve commits) into `issue-372`, carrying
  `Decision: H-0321` in the merge commit itself, over two resolved paths plus this entry and the
  hand-off. Every number below is read off the branch head that carries this entry — a forward
  correction commit follows the merge commit `ccad58d`, so the counts are the shipped ones rather
  than a measurement taken before an append: `factory/DECISIONS.md` ships 16468 lines with the
  junction `H-0315 → H-0316 → H-0317 → H-0318 →
  H-0319 → H-0320`, each of the six entries byte-identical to the region in the `HEAD:` or
  `origin/main:` blob it came from; `factory/selftest.sh` ships 26447 lines with ours first and
  trunk's two gate legs opening at `factory/selftest.sh:28762` "# A heading the entry parser cannot read is not refused by this gate", body byte-equal to trunk at `+61`. `python3
  scripts/check-decisions.py` on the merged tree answers 391 entries, 1275 citations, 583 owing an
  anchor — the debt unmoved by this merge — and 0 refused at rc 0, with trunk's new dangling-id
  census firing as a report (176 citations naming 23 ids) exactly as `H-0318` ships it. `NEXT.md`
  re-headed for this round, 3359 → 3457 lines, round 1's heading demoted to a Record in place, and
  the twenty live pointers into it re-aimed for the `+98`, each destination opened before its digit
  was written and all twenty reported `anchored` by that same gate run:
  `088826b3:NEXT.md:720` "quoted from it must name its clock"; `088826b3:NEXT.md:723` "RED on its own shell.".
  One slip, disclosed because the tree repaired it and not my judgement: the first resolution script
  split the log with `splitlines()` and no `keepends`, so `factory/DECISIONS.md` came out as six
  newline-less lines; `git checkout -m -- factory/DECISIONS.md` regenerated the identical conflict —
  markers read back at 16040, 16185, 16388, the same three the merge wrote — and the union was re-run
  from there, which is why every claim above names a re-read rather than a diff I was glad of. Two
  further slips, disclosed because re-measuring caught them and no gate did: the first draft called
  the two tail blocks 62 and 188 lines where the measured lengths are 61 and 187, and it quoted this
  log's length, entry count and citation census from a read taken a moment before this entry was
  appended to it rather than as the merge shipped them. Both are the class this file keeps recording — a figure carried over from an
  earlier read, true when written and false at the head — and the mirror-order control described
  under `Why:` is what re-measured the first pair.
- Follow-up: three, named, none opened silently. One: this entry is written before the gate runs on
  the merged tree, so it claims no `make verify` or selftest tally; the quoted gate line lives in
  this pull's body, where the run can be seen. Two: the standing approval is spent by the push this
  commit carries — the #269/`H-0010` class for the second time on this branch — so the post-push
  review read belongs in the body and the re-ask is the supervisor's poke, not a word from here.
  Three: nothing reads the leg-block order this entry depends on (above); the honest repair is a leg
  that reads both block headers and refuses a swap, which is a harness change this unit did not make
  and #428's class to house.
## H-0322 · A unit's own probe fixtures halted the whole queue from inside its own worktree: does the scratch location live in the tree behind an ignore rule, in prose that says `/tmp`, in a wider content verdict, or in a directory the dispatch mints outside the tree and tears down at session end?

- Question: where may a unit write throwaway fixtures -- probe repositories, fake trees, anything
  written to answer a question and thrown away -- so they cannot hold the queue hostage? Measured for
  this entry in the supervisor's own journal: 39 `HALTED`-family lines name `wt/issue-328`, from
  `2026-11-15T18:51:41Z` (`CONFLICT-HALTED pr:398`) to `2026-11-16T02:31:09Z`, whose own words record
  the cause already `7h39m` old; the dirt was eight untracked `.probe/*` directories, several of them
  nested `git init` repositories, written by the unit whose deliverable was already approved when the
  halt fired.
- Options: (a) a `.scratch/` convention inside each tree with an ignore rule -- `.git/info/exclude`,
  committed `.gitignore`, or `core.excludesFile` -- offered as pre-clean advice | (b) prose only: the
  skill says `/tmp` and nothing else changes | (c) widen the content verdict to treat dot-prefixed
  or named scratch shapes as non-load-bearing | (d) the dispatch mints one per-tick directory outside
  every worktree, exports `$FACTORY_SCRATCH`, names it in the tick's own prompt, and deletes it when
  the session ends, with the skill bullet and the halt sentence carrying the rule and the resume trap
- Chose: (d) the dispatch mints one per-tick directory outside
  every worktree, exports `$FACTORY_SCRATCH`, names it in the tick's own prompt, and deletes it when
  the session ends, with the skill bullet and the halt sentence carrying the rule and the resume trap
- Why: (a) fails on the ground the halt itself rests on: an in-tree directory stays invisible only
  while an ignore rule says so, and the content verdict refuses to guess about untracked bytes
  because guessing in the wrong direction destroys work nobody else holds (the #228 verdict;
  `AGENTS.md` repeats it for `git worktree --force`, "refuses a dirty tree and `--force` answers
  'you are sure', never 'someone is home'"). An ignore is also untracked state -- a stale or missing
  rule reinstates the halt, and #328 and #414 are the second and third times this repository met the
  same trap. (b) has no janitor: a tick killed mid-run leaves its `/tmp` fixtures forever, and
  nothing in the harness ever learns where they are. (c) guesses about work that is nowhere else --
  exactly what the verdict exists to refuse. (d) removes the failure mode instead of adjudicating
  it: bytes outside every tree are invisible to no census because no census looks there, nothing has
  to be ignored, and the teardown makes the fixtures die with the tick that made them, including the
  killed one. It is still advisory by construction -- the halt stays the backstop for a unit that
  litters its tree anyway -- which is why the same commit teaches the rule in
  `.opencode/skills/factory/SKILL.md` and the prompt itself, and why the halt sentence now names the
  resume trap this ticket exposed: `git clean -fd` refuses to touch a directory containing a
  `.git`, so over exactly the fixture shape that halted the queue the documented dry run prints one
  line -- `Would skip repository .probe/a`, exit 0, no `Would remove` line for `.probe/` itself,
  nothing removed -- and an operator who counts `Would remove` paths and trusts the exit removes the
  marker and re-halts on the same bytes. Measured on this box's git 2.53.0: the plain run over the
  plant said only the skip line and `git status` still held `?? .probe/` after it;
  `clean -ffd -n` said `Would remove .probe/`. A first draft of this entry claimed the plain run
  printed 0 paths, then that it echoed the honest line beside the skip -- both refuted by re-running
  the probe and reading its bytes; the leg's premise checks the absence of a `Would remove` line,
  which is what the plant actually shows. The leg
  appended in `factory/selftest.sh` below every cited line re-measures that premise from the plant
  on every suite run and fails the suite, naming the plant's own output, if the git on the box ever
  stops honouring it.
- What it lost: (a) would have kept scratch next to the work, visible to the unit's own `git status`
  and reviewable in the tree where it was written, at the price of an ignore rule that must never be
  stale; (c) would have absorbed a whole class of halt without any prose change at all, and with it
  went the safety of never guessing -- a real half-finished deliverable in a dot-directory is
  indistinguishable from scratch by name, and a verdict that guessed "scratch" and ticked on is the
  work lost silently instead of loudly. (d)'s own cost: scratch is now one `cd` away from the tree
  rather than inside it, the unit sees only a sentence telling it so, and with `mktemp` refused the
  pass can only journal `SCRATCH-FAILED` and dispatch without the sentence.
- Confidence: high on the state, each row re-read for this entry -- the 39 journal lines and their
  two endpoints are `grep -h 'HALTED' factory/log/supervisor.log* | grep -c 'issue-328'` and its
  first and last rows, and the 7h39m figure is the halt sentence's own words in the last of them,
  matching the ticket title; a first unverified figure (173 lines) written before measuring was
  caught by exactly that grep and corrected here. Medium on coverage: (d) fences the scratch a
  dispatched tick is told about; a human working in a unit's tree, or a unit that ignores the
  sentence, still reaches the halt -- by design, because that dirt really is nowhere else.
- Revisit: if a dispatched unit is next halted for fixtures inside its tree, the sentence and the
  bullet were not enough and the next options are (a) plus (c) together -- pre-clean with a
  provisioned rule AND a verdict arm that at least names the shape in the halt -- or the mint gains
  teeth: refuse to dispatch a tick at all when no scratch could be minted. Also revisit the empty
  `FACTORY_SCRATCH` fallback (`/tmp`, per the skill bullet) if reboot-eager `/tmp` ever eats a unit's
  work-in-progress rather than its throwaways.
- Checkpoint: 3aa6cfe
- Effect: measured with `git diff --numstat` against the checkpoint after all edits landed:
  44 added and 1 deleted in `factory/factory.sh` (the mint with its `SCRATCH-FAILED` else-arm, the
  `FACTORY_SCRATCH=` export line, the prompt's `$scratch_note` interpolation, and the guarded
  teardown `case`), 4/4 in `factory/common.sh` (the `dirty` halt sentence now names
  `clean -ffd -n`), 179 added and 7 deleted in `factory/selftest.sh` (the session-stub probe, three
  `proc_leg`s -- shipped dispatch, export-nulling control, mint-nulling control -- and the
  halt-sentence leg, all appended below the last cited line), 17 added in `docs/factory.md`, 8 in
  the skill. 81 `path:line` citations into the three shifted files were renumbered in place before
  the entry was appended -- 55 into `factory/factory.sh`, 25 into `docs/factory.md`, 1 into the
  skill -- and `python3 scripts/check-decisions.py` refuses none.

## H-0323 · The #364 guard counted `mktemp` on code lines at zero and this branch's own scratch mint is one: do we un-mint the scratch, re-tune the guard to count invocations, or widen the guard away?

- Question: when a later pass legitimately introduces into `factory/factory.sh` a call shape an
  earlier pass's selftest leg had pinned to zero, which of the two is wrong, and what does the leg
  say now? Measured on this branch's head `ac0b849`: the CI `shellcheck` job died at three findings
  (two SC1003, with SC1117 following, on the `scr415_env_channel` mutant strings, and SC2034 on a
  `FACTORY_LEDGER` assignment in the H-0322 halt-box fixture) and stopped every job under it, and
  the selftest underneath it answered `909 passed, 1 failed` — `FAIL both arms name one stream`.
  That leg counts mktemp occurrences on code lines — every line that does not open with `#` — and
  requires 0, and the shipped `factory/factory.sh:1772` "scratch=$(mktemp -d" mints the per-tick
  scratch under `${TMPDIR:-/tmp}` — deliberately shipped by this branch's own H-0322. The leg
  was not broken: it guards the shape #364 was about, and the pre-#364 stream arms spelled their
  paths `$(mktemp …)`, so "no code line says mktemp" had been a free proxy for "no arm names its
  own stream" only while no other legitimate `mktemp` existed in the file.
- Options: (a) un-mint: name the scratch deterministically under `$FACTORY_RUN` and keep the leg's
  zero | (b) keep the mint and re-tune the leg to count the invocation shape `$(mktemp` on code
  lines, exactly one, and pin that one by the mint's own fixed string `scratch=$(mktemp -d` — the
  exception as a ledger, not a hole | (c) drop the mktemp count from the leg and rest on the two
  `factory_worktree_stream` counts | (d) a location-scoped exemption: the leg ignores mktemp lines
  inside the scratch block
- Chose: (b) keep the mint and re-tune the leg to count the invocation shape `$(mktemp` on code
  lines, exactly one, and pin that one by the mint's own fixed string `scratch=$(mktemp -d` — the
  exception as a ledger, not a hole
- Why: the two shellcheck findings were fixed in the commit ahead of the checkpoint because that
  job gates every check under it; (a) buys the blunt zero by re-implementing `mktemp -d`: a deterministic name needs its own
  exists-check, and the race handling that check needs is the logic `mktemp` ships and this
  repository chose not to own; and the scratch is no stream, so the sweep-match the rename would
  have to dodge is protection for nothing the guard asked about. (c) removes exactly the protection
  #364 bought — the leg's own words: a stream written outside the swept directory is "the whole of
  #364" — and every stream leg above stays green under a renamed `$(mktemp …)` stream arm, because
  their markers come from the arms' own writing and follow a rename. (d) has no single-occurrence
  property: one exemption inside a block silently permits a second inside the same block. (b) keeps
  the two countable facts: neither stream arm names its own file (both
  `factory_worktree_stream` counts stay 1) and the file holds exactly one mktemp invocation and it
  is H-0322's mint line — pinned by fixed string, so renaming or removing the mint reddens the leg
  instead of silently enlarging the hole. Counting the invocation and not the word preserves the
  property the leg's first comment already had ("a leg that reddens on the word would be a leg
  someone deletes the sentence for") and now earns it: the journal sentence at
  `factory/factory.sh:1785` "SCRATCH-FAILED $unit mktemp -d under" is a code line naming the word
  while journaling the mint's refusal,
  and a word count would have had to exempt that too.
- What it lost: (a) kept the invariant to a blunt zero — one grep, no exception to pin, the easiest
  guard to keep honest — and with it went mktemp's collision-safe atomic mint. (c) ships green for
  nothing today, which is the indictment: it buys this branch's green by leaving #364's class
  re-introducible. (d)'s block-scoped exemption trades the counted cardinal for a region. (b)'s own
  cost: the leg is now two numbers instead of one zero — every future legitimate `mktemp` must
  re-aim this leg in its own commit — and `minted` pins a text as brittle as the mint line itself,
  deliberately, so a refactor of that line must bring the leg with it.
- Confidence: high on the state, each read re-taken before this line was written — the four grep
  counts answer 1/1/1/1 on this head's bytes (`tick`, `conflict`, `maker`, `minted`); the leg block
  is net-zero (`git diff --numstat` reads 7/7 for `factory/selftest.sh`) and the anchored function
  line `factory/selftest.sh:7641` "proc_both_arms_name_one_stream() {" that H-0322 cites is
  untouched as the block's first row; a clean
  `factory/selftest.sh` run on this branch's tree answers `912 passed, 0 failed` — the run before
  it failed only `and nothing else does`, because this box's own harness exports the leg's fixture
  value of `OPENCODE_CONFIG_CONTENT` into every shell, and the single-knob control run then passed;
  CI runners carry no such export. Medium on coverage: the leg reads `factory/factory.sh` as text,
  so a stream named through indirection (`werr=$helper` then a second hop) is invisible to every
  count — as before this entry — and the two `factory_worktree_stream` counts still fence the two
  arms by name.
- Revisit: if a second legitimate `mktemp` lands in `factory/factory.sh`, this leg is the exception
  ledger and both counts move in the commit that adds the call; if a stream is ever named through
  an indirection the counts cannot see (`werr=$helper` into a second hop), the answer is a leg that
  runs the arms against a probe `$FACTORY_RUN` and reads the resulting path back, not a third
  count.
- Checkpoint: 1de4ac8
- Effect: measured with `git diff --numstat 1de4ac8` over the working tree before the commit that
  carries this entry: `factory/selftest.sh` +8/-8 — the leg re-tune, net-zero, every log
  coordinate in the file reads the same after as before; `factory/DECISIONS.md` +89/13 (this entry,
  plus the twenty-two `NEXT.md` pointers re-aimed onto
  `088826b3:NEXT.md:720` "quoted from it must name its clock" and `088826b3:NEXT.md:723` "RED on its own shell",
  every anchor green); `NEXT.md` +62/-3 — this round's head, the
  previous head demoted to a `## Record —` line in place, two prose rows naming the hazard rows
  re-aimed. `python3 scripts/check-decisions.py` refuses none with the debt unmoved at 583,
  `bash scripts/check-next-md.sh` answers OK, and the suite reads `912 passed, 0 failed`.

## H-0324 · The third shape of this class in a day: the conflicted file IS the hand-off, and both parents left anchored citations pointing at their own copy of it — take a side, union keeping both live heads, or union and re-aim every pointer at the rows the merged file makes true?

- Question: `gh pr view 479` answered `OPEN`, `reviewDecision APPROVED`, `CONFLICTING`, `DIRTY`,
  head `f5999dc78e69b94ada924dd555fc6708289e9b50` matching this checkout at `2026-11-20T~04:41Z`
  (box clock re-checked `2026-11-20T04:47:34Z`), both type reads naming the pull before any write;
  `git fetch --prune origin` took `main` `64b2813` → `7b47fad` (the #474 merge, `H-0316`–`H-0321`),
  and the merge conflicted in exactly `NEXT.md` and `factory/DECISIONS.md` — nine hunks in the log,
  every one the same class: the carried sentence identical on both sides with each parent's digits
  into the hand-off, `2611`/`2715` on this branch against trunk's `2753`/`2857` for the same two
  hazard rows. The hand-off conflicted as one tail: both sides wrote a new head over the same shared
  body. What is left to decide is the stack order of the two heads and where every pointer aims.
- Options: (a) `--ours` or `--theirs`, one side of each file whole | (b) union, this round's head on
  top with both parents' heads demoted to `## Record —` in place, and one parent's digits inherited
  for the hazard rows | (c) union, this round's head on top, both heads demoted in place, the
  duplicate `issue-390` Record heading folded to trunk's copy, and every pointer into `NEXT.md`
  re-aimed at the row the merged file makes true, each destination opened before its digit was
  written | (d) rewrite this branch instead of merging it | (e) escalate the order as a maintainer's
  call
- Chose: (c) union, this round's head on top, both heads demoted in place, the duplicate `issue-390`
  Record heading folded to trunk's copy, and every pointer into `NEXT.md` re-aimed at the row the
  merged file makes true, each destination opened before its digit was written
- Why: (a) deletes a side — in the log it deletes shipped entries, in the hand-off it deletes a
  whole round's head — and this file's standing proof requirement is zero deleted lines from either
  parent, which neither side can satisfy. (d) is not a move a unit has: squash and rebase merge are
  off here and force-push is denied to a tick. (e) is refused by the shipped line of this class —
  `H-0320` and `H-0321` resolved the same collision shape on the same branch twelve hours apart,
  and nothing here is a fourth-class decision. (b) was refused on measurement before it was refused
  by rule: the two parents' digits for the same two rows differ (2611 against 2753), so no inherited
  number is true on the merged bytes, and a pointer that is wrong by one line still lands on the
  wrong sentence — the sentence this gate prints. (c) buys zero lost rows at the price of a re-aim:
  nine hunks re-took their digits from the merged tree, the two auto-merged drift rows at 16367 and
  16449 were re-aimed the same way, and each landing was located by its quoted fragment — the two
  hazard rows are the only lines carrying `the row about #425 says` and `RED on its own shell` —
  never by offset, because the parents' two numbers for the same row differ by 142 and the merged
  row sits 295 below this branch's digit and 153 below trunk's — no single arithmetic exists. The shared body below the fold was kept byte-identical by construction: the splice spliced
  heads, not body. Revision-pinned citations (`e29118d:NEXT.md:2322`-class) were left alone on
  purpose — they are true of the revision they name and no merge moves a blob. The occurrence
  census: this branch carried 18 hazard-digit citations over 11 log rows, trunk 22 over 13; the
  merged file ships 22 over 13 — nine conflict-hunk rows at two each plus the two auto-merged
  census rows (H-0320's and H-0321's) at two each — and the shipped `--citations NEXT.md` run
  reports all 22 anchored. The trunk excess over the hunk rows, four, is exactly those two census
  rows; the ours shortfall to 22, four, is the same two rows trunk wrote where this branch's copy
  held no digits. One inherited prose count was left untouched as a record although my re-measure
  differs from it: H-0321's `twenty live pointers` against the eighteen its own sibling row and my
  merged census both answer — a record is read at its head, and the gate's number is the live one.
- Checkpoint: d30e135
- Effect: one merge commit of `origin/main` (`7b47fad`, nine commits over the merge base `64b2813`,
  three commits of this branch ahead of it) into `issue-399`. `NEXT.md` — trunk's 3457 lines and
  this branch's 3315 — merged to 3610 with one `# ` head; the two prior heads demoted `## Record —`
  in place and the byte-identical-but-for-one-space duplicate Record heading folded to trunk's copy.
  The
  zero-deletion census against both parent blobs, and the gate verdicts on the bytes this commit
  ships — `check-decisions.py`, `check-next-md.sh`, the `--citations NEXT.md` census and `make
  verify` — are quoted in the pull-request body, never here (#1180: an `Effect:` written before the
  gate runs is a prophecy). What lost: both parents' digits into the hand-off, retired by this
  re-aim, and the `APPROVED` read at `f5999dc`, spent by the push — the #269 class, re-ask owed to
  the supervisor's poke. No merge, no label, no reviewer ask, no issue write beyond this branch.
- Follow-up: two, named, none opened silently. One: this entry is written before the final gate run
  on the bytes it ships; the verdicts the body quotes are that run's, and this row claims none of
  their numbers. Two: the allocator re-read before this commit answered `H-0324` again on a
  `REFRESH 246s union` read — the id was journalled, not yet on a ref — and no `PENDING` named a
  competing claimant at that minute.

## H-0325 · The restore arm's only permanent subject is a file an out-of-git tool owns on purpose: untrack the marker, narrow the arm, exclude it per clone, or ask the tool to stop?

- Question: the main-checkout read added after #346 restores committed-and-missing tracked files
  every activation, and the one tracked file in the main checkout the agent tooling writes and
  deletes outside git is `.cortexkit/.gitignore`, a managed block the tool rewrites on its own
  schedule. The arm's own precondition names that subject exactly: `factory/common.sh:5623` "the dirt is exactly the shape `git checkout` cannot damage".
  Read live before this unit wrote a byte (2026-11-20T05:31–05:35Z): the main checkout read
  CLEAN at `ae61064`, the two untracked strays #416 named were already gone, the supervisor's
  journal held zero `MAIN-CHECKOUT-RESTORED` rows to date, its newest `MAIN-CHECKOUT-CLEAN`
  read 2026-11-20T05:31:10Z, and the fourteen `MAIN-CHECKOUT-REFUSED` rows naming the marker
  ended at 2026-11-18T08:34:03Z (`modified: .cortexkit/.gitignore` riding with two strays). So
  the premise moved toward the defect while the ticket queued, not away: with the strays gone,
  one tool deletion leaves the dirt as exactly one committed missing file and nothing else —
  the restore shape, every activation, forever — and because `factory_main_tree_check` exits 0
  always (H-0197 refuses a halt), the symptom would be a journal that grows, never an outage.
- Options: (a) untrack the marker — `git rm --cached .cortexkit/.gitignore` — and move the
  record it carried into prose | (b) add the path to `.git/info/exclude` | (c) teach the restore
  arm to skip deleted paths an ignore rule covers, consulting `git check-ignore` per path |
  (d) make the tooling stop deleting the file | (e) escalate
- Chose: (a) untrack the marker — `git rm --cached .cortexkit/.gitignore` — and move the record
  it carried into prose
- Why: the tie-breaks separate (b) first, on fact and not cost: an exclude rule does not untrack
  a file — the measured `/plock` trap this repository already records — so the deletion read
  would still read as dirt and the arm would keep its subject, and `.git/info/` is per-clone
  state no merge delivers, so it repairs zero other clones. (c) buys the loop's stop by
  widening a classifier that authorizes a WRITE: its one guarantee is that a restore destroys
  nothing because the bytes are committed and the shape proves nobody touched the path, and a
  check-ignore exception would make that guarantee depend on every ignore pattern the repository
  ever holds — one glob away from a pattern that covers a genuinely lost source file and lets it
  go unrestored in silence. (d) is a third-party tool's own configuration, outside this
  repository's authority, and even obeyed it stops the deletion only, not the modified shape —
  fourteen refusals say the marker owns dirt in both. (e) is not on the list a tick stops for:
  no dependency, no publish, no deletion of data, nothing the product reads (a `cortexkit` grep
  over `*.go` printed nothing at `ae61064`), and no tamper property weakened — the bytes stay on
  disk and in history, only their tracked state changes, and one `git revert` of this commit
  undoes the change whole. (a) touches one tracked path and three records, the fewest files of
  any option that reaches every clone, and it is reversible by `git revert` alone.
- What it lost: first, the committed marker was the only *tracked* record that `magic-context/`
  is deliberately ignored rather than accidentally absent, and `docs/` named neither path before
  this commit — the record now sits in the closing section of `docs/factory.md` and in this
  entry, weaker precisely because no gate reads a paragraph. Second, the untracking travels with
  the merge: a clone that syncs with a clean copy has its working-tree file deleted by the sync,
  and a clone whose copy is modified meets one modify/delete refusal (the quarantine arm absorbs
  it, once per clone). Third, `scripts/mutate.py`'s `_snap04` still pins the
  tracked-and-never-copied shape but synthetically now; its two comments that claimed the real
  tree carried that file are re-tensed in this commit, and the root exemption is kept — inert for
  an ignored directory, yes, but deleting it would trade a both-ways assertion for a narrower
  one.
- Checkpoint: 1a8bf37
- Effect: `git rm --cached .cortexkit/.gitignore`, verified on the marker itself — after the
  untracking, `git check-ignore -v` printed a root rule covering `.cortexkit/.gitignore`, and
  the file was left on this checkout's disk. The `docs/factory.md` closing section and the two
  `scripts/mutate.py` comment re-tenses were added; `factory/common.sh` is untouched, so the arm
  keeps its full semantics and merely loses its only permanent subject in this checkout. The
  fourteen `factory/DECISIONS.md` rows that anchored into the previous `NEXT.md` pair were
  re-aimed onto this unit's rewritten pair, `088826b3:NEXT.md:720` "quoted from it must name its clock"
  and `088826b3:NEXT.md:723` "RED on its own shell", with every quoted fragment still on its cited line
  and 24 of 24 re-anchored on the gate read named below. This entry adds three anchored citations
  and no unanchored ones; the census for this commit is the line the pull body quotes, not a
  figure copied here before the run.
- Follow-up: three, named, none opened silently. One: this entry quotes no gate line —
  `make verify` and `bash scripts/check-next-md.sh` verdicts live in the pull body where their
  runs can be seen. Two: until this pull merges, a `MAIN-CHECKOUT-RESTORED` naming this marker
  is #416's churn and not a clean verdict — the carried `issue-346` warning retires at the
  merge, not before. Three: the re-aim is a coordinate substitution, so the next rewrite of
  `NEXT.md` inherits the same fourteen-row duty — anchoring prose into a file every tick
  overwrites carries a standing cost per rewrite, and #428 is the ticket that class houses.

## H-0326 · The same two append tails came back thirty-four minutes after the sync that adjudicated them, and this time the drift split two ways: trunk's digits are false for the hand-off and TRUE for two files this branch never edited — inherit the newer side, or adjudicate every pointer against the tree the merge actually built?

- Question: `gh pr view 479` answered `OPEN`, `reviewDecision APPROVED`, `CONFLICTING`, `DIRTY`,
  head `29d214929dc7f7898f7e8de894f10290cfc4f33c` matching this checkout, base `main`, both type reads
  naming the pull before any write; `git fetch --prune origin` had `main` at `ae61064` — the #480
  merge, `H-0322` and `H-0323` — which is six commits and thirty-four minutes past the `7b47fad` that
  the `H-0324` sync was measured against, so the branch this unit is delivering was conflicted again
  by the trunk its own repair was written for. `git merge-tree --write-tree` counted the damage before
  anything was touched: exactly two files, `NEXT.md` as one head-to-head tail and
  `factory/DECISIONS.md` as twelve hunks. Eleven of the twelve are one carried sentence holding two
  digits, and those eleven are NOT one problem. Nine of them aim at `NEXT.md`, where both parents are
  false because the merged hand-off is a third file neither parent has; three pointers (two rows in
  `H-0313`'s `Effect:`, one in `H-0282`'s `Follow-up:`) aim at `factory/factory.sh` and
  `docs/factory.md`, where trunk's digits are the true ones for a reason that is a property of the
  merge and not a preference — this branch never edited either file, so the merged bytes ARE trunk's.
  The twelfth hunk is the tail junction: this branch's `H-0324` against trunk's `H-0322` and `H-0323`.
- Options: (a) `--ours` or `--theirs`, one side of each file whole | (b) union the tail, then inherit
  trunk's digits everywhere as "the newer side" | (c) union the tail by ascending id and adjudicate
  every pointer on the merged tree — the shipped gate's named landing line for the hand-off pointers,
  and for the two trunk-owned files the digit taken only after opening the cited line to check trunk's
  is the one the text answers | (d) rewrite the branch onto trunk instead of merging | (e) escalate
  the stack order and the digit rule as a maintainer's call
- Chose: (c) union the tail by ascending id and adjudicate every pointer on the merged tree — the
  shipped gate's named landing line for the hand-off pointers, and for the two trunk-owned files the
  digit taken only after opening the cited line to check trunk's is the one the text answers
- Why: (a) deletes shipped content — in the log a whole entry or a whole round's head, in the hand-off
  one round's head — and this file's standing proof requirement is zero deleted rows from either
  parent. (d) is not a move a tick has: squash and rebase merge are off on this repository and
  force-push is denied here, so the sync resolves forward and is proved, never rewritten. (e) is
  refused by the class: `H-0320`, `H-0321`, `H-0324` and this entry resolved the same shape on this
  branch and its siblings inside one day each, and a fourth-class decision needs a question the merged
  tree cannot answer — this one answers by opening lines. (b) is the real temptation this round,
  because trunk genuinely owns the two code-doc pointers; it was refused on measurement, not by rule.
  Taking trunk's digits for the hand-off pointers ships 24 rows naming lines 2812 and 2916 of
  `NEXT.md`, and the shipped gate refuses all 24 by name on the merged bytes: the sentence both
  parents called 2812 sits at `088826b3:NEXT.md:720` "quoted from it must name its clock. And the row about"
  and the one they called 2916 sits at `088826b3:NEXT.md:723` "RED on its own shell. Do not close #425 on" —
  this head spent 63 lines above them and bought 212, so neither parent's arithmetic reaches. Taking
  this branch's digits would be the same mistake pointed the other way (its pair was 2906/3010, also
  118 lines off). The three trunk-owned pointers were NOT taken on the "newer side" theory either —
  each was opened: `factory/factory.sh:2531` "A queue that reports a thing once and" and
  `factory/factory.sh:2357` "The census of every tree this repository can see" are trunk's lines on
  the merged bytes, and `docs/factory.md:2617` "asserts where the lines are" is trunk's row. So the
  rule that ships is neither side: the merged tree is the ground and the gate is the surveyor.
  Tie-breaks: 1 silent, no `go.mod` line; 2 (`*bool`) does not bind harness prose; 3 is inverted here
  — the merged tree answers every pointer by opening, so nothing is a guess a human must weigh; 4
  (fewest files) is this choice, the two files that collided are the two touched; 5 reversible by one
  `git revert -m 1`; 6 (convention) is the union-and-re-aim the last five syncs on this branch and its
  siblings cut. What lost: the digits of NEITHER parent ship whole into the hand-off pointers;
  this branch's wording of the shared `issue-372` round-2 Record heading (it lacked trunk's leading
  "the ") is folded to trunk's copy, one line of ours spent; and two in-file prose rows naming the
  hazard digits came over from trunk rather than from ours, which is permitted because Record-body
  digits are stamped and read by no gate (#375) while the log's anchored ones are live and re-measured
  on every run.
- Checkpoint: 4a59e75
- Effect: written before the final gate run on these bytes, so it claims no verdict of its own — the
  `check-decisions`, `check-next-md` and `make verify` lines live in this pull's body, where the runs
  can be seen (#1180: an `Effect:` written before the gate runs is a prophecy). What is measured here
  is the shape. One merge commit of `origin/main` (`ae61064`, six commits over `7b47fad..ae61064`)
  into `issue-399`, carrying this entry. `factory/DECISIONS.md` ships 317 `## H-` headings, unique and
  ascending, from 314 at the merge base: the junction seats trunk's `H-0322` and `H-0323` first and
  this branch's `H-0324` last, blank line restored above the heading trunk's own append had omitted.
  `H-0325` is a hole this unit did not author and does not fill — the allocator answered `H-0326` on a
  `REFRESH 65s union` read before the checkpoint and repeated it on a `REFRESH 202s` re-read with no
  `PENDING` claimant, because `H-0325` lands on `refs/remotes/origin/issue-416`, off trunk. Zero-loss
  census by digit-folded line multiset, every total read with `wc -l` on `git show` so a reader
  reproduces it: ours 16531 lines, 81 absent from the merged log; trunk 16621,
  14 absent; every one of the 95 is the same sentence at a different digit and **0 rows are
  structurally absent from either parent**. 24 anchored pointers over 12 rows re-aimed (the nine
  conflict rows in `H-0252`, `H-0280`–`H-0284`, `H-0286` and `H-0313` twice, plus the three the
  auto-merge carried silently in `H-0320`, `H-0321` and trunk's own `H-0323`), each landing taken from
  the gate's own refusal and never from an offset — the two auto-merged rows are again the class no
  human pass would have caught, since they merged clean while being false. `NEXT.md` is 3728 lines:
  this round's head, `H-0324`'s head and trunk's `issue-415` head demoted to `## Record —` in place,
  the shared `issue-372` round-2 heading kept once in trunk's wording; the same census there finds 4
  of our 3610 lines absent (the demoted head, our wording of the folded shared heading, and the two
  stamped hazard-digit prose rows trunk carries) and 1 of trunk's 3516 (its demoted head), so the
  union spends two heads and one duplicate heading and no body. `python3 scripts/check-decisions.py
  --citations NEXT.md` reports 0 drifted rows on the shipped bytes. No merge, no label, no reviewer
  ask, no issue write; the queue belongs to the supervisor.
- Follow-up: four, named, none opened silently. One: the two hazard rows are owed their two-word fix
  for the fourth head running and this sync moved them again; the rows were left exactly as authored
  because the pointers that quote them are the claim, and a repair here would retire an openable
  sentence this merge did not pay for. Two: the `APPROVED` read at `29d21492` is spent by the push
  this commit carries — the #269/`H-0010` class for the second time on this branch — so the post-push
  review read belongs in the body and the re-ask is the supervisor's poke, not a word from here.
  Three: `H-0325` sits on one sibling ref and nowhere on trunk; if that branch never lands, this row is
  the only explanation of the hole, which is why it is written here rather than left to the journal.
  Four: this entry cites no `path:line` into this log itself, on purpose — a self-coordinate here is
  false the moment the next sync appends below it, and the gate would only learn that after the merge.


## H-0327 · A conflict fetch that fails defers with a pointer to a line that says nothing — is the cause written into the deferral's own sentence, into the FAILED line it points at, as a classification of the exit code, or by fixing the transport?

- Question: `CONFLICT-DEFERRED pr:405 … the reason is the line above` pointed at
  `FAILED (128) git -C <tree> fetch origin main`, and git answers 128 for a revoked key, a deleted
  repository, a full disk and a TCP timeout alike — remedies unrelated to each other, and the queue
  cannot tell which it waited on. Measured 16 Nov: five of eight conflict units deferred on one
  SSH-22 burst, 135 s a pop — 11m15s of a 5400 s budget — while `gh` merged over HTTPS seconds
  later on the same content (#417). The cause existed in the tick log, not the journal; and git's
  LAST line in that burst was `Please make sure you have the correct access rights`, the sentence
  that sends an operator hunting a rotated deploy key while the first line — `ssh: connect to host
  github.com port 22: Connection timed out` — named the real thing. Where does the cause go, and
  what bounds the wait?
- Options: (a) fix the line the pointer names — teach `run_action` to carry the failed command's
  first stderr line into every `FAILED` row, so every action's failure self-explains |
  (b) quote git's first stderr line verbatim into the deferral's own sentence under the harness's
  `git said:` marker, and run the fetch behind `FACTORY_FETCH_TIMEOUT` like the refresh arm's
  activation fetch |
  (c) classify the failure into cause tokens (transport / credentials / missing) and journal the
  classification instead of git's words |
  (d) change the transport — port 443 of `ssh.github.com` in the machine's `~/.ssh/config`
- Chose: (b) quote git's first stderr line verbatim into the deferral's own sentence under the
  harness's `git said:` marker, and run the fetch behind `FACTORY_FETCH_TIMEOUT` like the refresh
  arm's activation fetch
- Why: (a) rewrites every `FAILED` row in the journal for one arm's need, and it cannot be written
  honestly where it sits: `run_action` journals the command's true rc but answers a normalized
  `return 1` — measured while building this fix, when my first clause quoted `(1)` for a real 128
  because it read the return value instead of the journalled rc; the selftest control caught it.
  (c) contradicts the harness's own doctrine — `factory_git_said` and the `git said:` marker exist
  precisely to carry git's wording without paraphrasing it (`factory_git_incomplete`'s comment:
  "what this does NOT do is look at what git said"), and a classification is a paraphrase that
  goes stale silently on the first re-wrapped git message. (d) is a machine-level edit the issue
  itself says is not a unit's write from a tick. Within (b), the FIRST line is the cause and the
  LAST is the decoy — the fixture scripts both lines and the leg asserts the decoy's absence — and
  a 128 with no parseable cause still carries git's sentence, which beats a pointer. The bound:
  the ticket asked for `ssh -o ConnectTimeout=15`, and `FACTORY_FETCH_TIMEOUT` is the constant
  H-0075 already ruled every network read in a lock-holding pass rides behind — the refresh arm
  three screens above states its can-it-hurt (a killed fetch is 124, leaves no `.lock`, costs
  seconds), and it bounds the whole call rather than only the TCP handshake; this fetch was the
  one network read on the conflict path that had been missed. A parked connection writes nothing
  before it dies — measured at /tmp/opencode/pk417: `timeout … 10 git fetch` over a stub that
  parks 5 s answers rc 124 at 10.0 s with EMPTY stderr, and the ssh record shows TWO invocations,
  git retries a failed ssh once, so one burst costs 2x the park — so 124/137 with an empty stream
  is itself a cause sentence: `killed at the …s fetch bound with nothing written`. Removing
  `run_action` from this call is part of the choice, not collateral: it answers 1 for every failed
  command, and this arm must tell the parked connection (124) from git's own 128 to pick which
  sentence to write; the `ACTION`/`FAILED` pair is journalled here in the shape the refresh arm
  already gives its fetch.
- What it lost: (a) would make every failed action self-explaining in one line and needed no
  bespoke fetch in this arm; (c) would be machine-parsable at queue scale — if causes must ever be
  counted per activation, that is the open path; (d) actually stops the bursts, and it is still
  owed. (b)'s own costs, priced: the journal line now carries server-controlled text, the same
  bargain `factory_git_incomplete` and `factory_tree_dirt` already made (first line, capped,
  verbatim); this call site left `run_action`, so the dry-run print and the stream `rm` are
  duplicated here in the refresh arm's shape; and building the legs found a lie in the harness —
  a `proc_extra_env` entry lands BEFORE `proc_run`'s shipped env, so any name the shipped list
  re-spells silently keeps the shipped value, which is how the first pass of the bound legs ran
  under the 10 s default while the legs asserted the 1 s bound. A leg that needs to move a
  shipped name uses the `proc_*` knob pattern (now `proc_fetch_timeout`), not the array.
- Confidence: high on the journaling half — the shipped legs pass, and both are paired with
  blinded controls that keep the deferral and lose the sentence, so the clause cannot be
  accidentally satisfied by adjacent machinery; the bound leg is paired with a control that
  removes only the `timeout` prefix, keeps `FAKE_SSH_HOLD=4` as its floor, and must still see
  the late ssh line quoted where the shipped arm must never see it. Re-measure:
  `env -u OPENCODE_CONFIG_CONTENT bash factory/selftest.sh` (this round's suite green, counts in
  the `Effect:` below). Medium on coverage: this fixes the fetch arm's sentence, not the other
  `return 2` arms' wording, and #417's transport half stays open.
- Revisit: when the SSH burst recurs, the journal now says which silence it was — a `git said:`
  clause means git answered and quotes it; `killed at the …s fetch bound` means the connection
  parked — and #417's third proposal (port 443 of `ssh.github.com`) is the fix for whoever owns
  `~/.ssh/config`, not for a tick. If causes ever need counting per activation, (c) is the path,
  and it should grow from the clause this entry wrote, not replace it.
- Checkpoint: a92a8bc
- Effect: measured against the working tree with `git diff --numstat a92a8bc` before this entry
  was committed: `factory/common.sh` +10/-0 (the stream helper at `factory/common.sh:5909` "factory_fetch_stream()" beside its two siblings in the swept-directory rule),
  `factory/factory.sh` +48/-4 (the bounded fetch at `783666b7:factory/factory.sh:1065` "--signal=TERM --kill-after=5", the cause sentence at `factory/factory.sh:1358` "the fetch of origin/$base failed${fetch_why:+; $fetch_why}",
  the bound sentence at `factory/factory.sh:1356` "killed at the ${FACTORY_FETCH_TIMEOUT}s fetch bound",
  the sweep term, and the dispatcher's return-2 comment), `factory/selftest.sh`
  +310/-5 (the transport family at the file's tail, the fetch-sweep term leg and its control,
  the `proc_extra_env`/`proc_fetch_timeout` harness knobs, the knob line at
  `factory/selftest.sh:4008` "${proc_fetch_timeout:-}"), and
  re-aimed the 219 `path:line` pointers this round's inserts slid out of place in
  `factory/DECISIONS.md`, re-measured with `python3 scripts/check-decisions.py --citations` to
  the debt this entry's own citations leave behind.

## H-0328 · The third sync of the same append tails met a trunk hand-off that had changed shape — compressed to a 49-line overwrite carrying its own copy of the hazard rows, stacked over this branch's 3728-line append stack carrying an older copy: union the digits from either parent, or re-aim every live pointer at the third file the merge builds and demote both parents' heads in place?

- Question: `gh pr view 479` read back `OPEN`, `reviewDecision APPROVED` at head `a11a6a3`,
  `CONFLICTING`, `DIRTY`, `headRefOid` matching this checkout, and both type reads named the pull
  before any write; `git fetch --prune origin` had `main` at `0f343db` — the #481 merge, carrying
  `H-0325` — nine commits and twenty-three hours past the `ae61064` the round-2 sync adjudicated.
  `git merge origin/main` conflicted in exactly two files: `factory/DECISIONS.md` as thirteen hunks,
  twelve of them one carried sentence holding each parent's digits into its own copy of `NEXT.md`
  and the thirteenth the tail junction seating trunk's `H-0325` between this branch's `H-0324` and
  `H-0326`; and `NEXT.md`, which conflicted in a shape this branch had never met — trunk's round
  shipped the file as a 49-line overwrite, so the merge faced a 49-line trunk head against a 3728-line
  branch stack, and the two hazard rows the log's citations aim at existed on BOTH sides: trunk's
  `Carried forward` copy at 46/49, this branch's older carried copy at 3024/3128.
- Options: (a) `--ours` or `--theirs`, one side of each file whole | (b) union the tails and inherit
  each side's digits as written | (c) union every hunk, re-head the hand-off by the standing
  convention — this round on top, both parents' heads demoted to `## Record —` in place — and
  re-aim every un-pinned hazard citation onto the merged file's own rows inside trunk's demoted
  `issue-416` Record, destination opened before the digit is written | (d) stop and escalate the
  shape change itself
- Chose: (c) union every hunk, re-head the hand-off by the standing convention — this round on top,
  both parents' heads demoted to `## Record —` in place — and re-aim every un-pinned hazard citation
  onto the merged file's own rows inside trunk's demoted `issue-416` Record, destination opened
  before the digit is written
- Why: (a) deletes shipped content in both directions — trunk's whole new Record or this branch's
  whole stack. (b) is what the parents' own gate runs prove false: with each parent's
  `factory/DECISIONS.md` against the merged `NEXT.md`, `check-decisions.py` refused rc 1 on twelve
  hazard rows each side (20 Nov, `$FACTORY_SCRATCH/gate_head.txt`, `gate_trunk.txt`) — neither
  parent's digits survive the stack, because the merged hand-off is a third file neither parent has,
  and this round that is true of TRUNK's rows too for the first time: trunk re-aimed its fourteen
  onto its own 46/49, and its overwrite stacking under a new head moved them by +61. Inheriting
  would have shipped a red `make verify` — #161, #318, and the round-1/round-2 entries all measured
  the same trap. (d) is not a unit's call: nothing about the compression changes what the merge owes,
  and the owed repair (retire the rows themselves, #428/#440) is already on the owed list both
  parents carry. The junction is ascending id, never git's hunk alignment (#161). One sub-decision
  inside (c) was itself measured, not assumed: my first resolver folded the file's triple-blank runs
  at the seams, and HEAD legitimately carries two of them — the fold moved every self-coordinate
  above the fold site by −2 and the merged gate answered 20 drifted pointers, all uniformly −2,
  which is the signature of a blank-line edit and not of any content loss; the resolution was
  rebuilt from the conflicted index (`git checkout -m`) with the fold deleted and the two runs kept,
  and the same two runs stand in the shipped file. The re-aim rewrote exactly the un-pinned
  hand-off pointer citations of the shape path-COLON-digits followed by a hazard quote, and nothing
  else: revision-pinned rows are
  true of the revision they name and were left alone.
- Effect: one merge commit over two files, `Decision: H-0328` carried in the merge commit itself,
  checkpoint `a77ad82`; the allocator answered `H-0328` on a `REFRESH 23s union` read before the
  checkpoint, and `H-0327` is not a hole this unit authored — it lives on `refs/remotes/origin/issue-417`
  (read there on 20 Nov: `git show origin/issue-417:factory/DECISIONS.md` carries its heading at row
  16691), the same class `H-0306` recorded. Additivity, clamped
  multiset census over non-blank lines against BOTH parent blobs of BOTH files: `NEXT.md` loses ONE
  line per parent — its `# NEXT —` head row, the line the in-place demotion rewrites, and only that
  line; `factory/DECISIONS.md` loses SIXTEEN per parent, and the sixteen are exactly the citation
  rows the re-aim rewrote (full line report in the pull-request body). No third shape: every other
  parent row survives whole, which is the zero-deletion rule #331 proves per-side. Trunk's own
  `H-0325` `Effect:` row was among the re-aimed fourteen-plus-fourteen: its overwrite-local digits
  went false the moment its overwrite stacked under this head, so the shipped tree aims it at the
  two carried rows
  like every other live row — an entry edited afterwards is normally a gate offence, and the
  alternative, a log citing rows that no longer exist there, is the offence the census above exists
  to prevent; the entry's prose still narrates the digits IT read, which is what `H-0168`'s
  supersession pattern established. The 28 rewritten rows are 14 aimed at
  `088826b3:NEXT.md:720` "quoted from it must name its clock. And the row about", and 14 aimed at
  `088826b3:NEXT.md:723` "RED on its own shell. Do not close #425 on", each destination opened before its
  digit was written, and the shipped gate's own
  verdict is in the pull-request body, not here — a verdict written before the gate runs is a
  prophecy (#1180). `check-close-verb.py NEXT.md` stays rc 1 on the carried rows, baseline both
  sides; this entry and this head mint no new occurrence of either fragment, so the count this merge
  adds to the #440 ambiguity class is zero new fragments — it moves the two copies it was handed and
  nothing more.
- Checkpoint: a77ad82
- Follow-up: the hazard rows now stand TWICE in `NEXT.md` — trunk's carried pair inside the demoted
  `issue-416` Record, which the re-aim made the live anchor set, and the branch stack's older carried
  pair 3135/3239 below it, where the round-2 head's own demoted prose still narrates the old digits
  as history. A future union that stacks a fresh trunk overwrite onto a fresh branch append doubles
  them again; the two-word repair of the rows themselves (#428, #440, already owed in both parents'
  owed-lists) is what retires the class, and this file's head says a re-aim must aim at the newest
  Record copy, not at whichever row a search meets first. This entry cites no `path:line` into this
  log itself, on purpose: a self-coordinate here is false the moment the next sync appends below it.

## H-0329 · 2026-11-20 · a RuntimeMaxSec kill measures against the kill: does the reap read take systemd's `Main process exited` as the start point on a killed activation, and may a killed pass print hold=0 · issue #418

- Question: `factory_reap_read` (`factory/common.sh`) took `work` from the stream's last `Main process exited` line whenever one existed -- the arm H-0124 built for the NON-zero clean exit, where that line is the moment the process stopped. Does the same line carry that meaning when the activation was killed? The 16 Nov 04:43 activation, frozen 88 minutes on a hung `git fetch`, was RuntimeMaxSec-killed at 06:14:09: its `Main process exited, code=killed, status=15/TERM` stamp at 06:14:09.250275 sits 23 microseconds before the `Failed with result` row and 194 before the terminal `Failed to start` at 06:14:09.250469, so the subtraction measured the hold against the moment it ENDS -- the supervisor journaled `REAP-HELD hold=0s how=deadline ended=660s open=1` at 06:25:09, an 88-minute freeze of the whole queue read as a zero-second hold, the `HELD` word firing so nobody noticed the number was the H-0124 shape re-entering through the arm that HAS an exit line. Which start point does a killed activation owe, and what answers when that start point is not in the stream?
- Options: (a) subtract one second from the measured hold whenever the verdict is a kill -- a fudge
  that preserves the lie's shape: 194 microseconds rounds to zero at the field's resolution and no
  subtraction invents a start point the journal does not carry | (b) keep `Main process exited` as the
  kill's start point but floor the printed hold at 1 s -- refuses the same arithmetic H-0124 refused
  at the same resolution, a booked constant standing in for a measurement, and it still calls a
  91-minute freeze 1 s | (c) measure a killed activation from the pass's own last line,
  `factory_reap_lastword` -- the source H-0124 chose for the other arm, for the same reason -- and
  where no line from the pass beats the terminal stamp by a whole rounded second, return rc 2, arm 2
  of the contract: the journal holds the kill and nothing holds the moment work stopped
- Chose: (c) measure a killed activation from the pass's own last line, `factory_reap_lastword` --
  the source H-0124 chose for the other arm, for the same reason -- and where no line from the pass
  beats the terminal stamp by a whole rounded second, return rc 2, arm 2 of the contract: the journal
  holds the kill and nothing holds the moment work stopped
- Why: the kill arm is decided BEFORE the fallback, so the kill's own exit line is never consulted
  for `work` under `deadline`/`client`; after the hold is computed the arm gates on `hold > 0`,
  because the rounded second is the only resolution the field has and a zero that merely happens to
  carry a killed verdict is the one sentence H-0124 retired -- the gate reads the sentence, not the
  route that produced it. rc 2 rather than 1 s: the honest answer to "how long did it hold" when the
  last visible line sits inside the kill's own second is *this read does not know*, and the
  two-sentence contract already carries that answer (`REAP-UNKNOWN rc=2 a pass finished and nothing
  in the journal says when its work stopped` at `docs/factory.md:1041` "nothing in the journal says when its work stopped,").
  The ticket's own prohibition is the test -- `HELD 0s to the stop deadline` is a contradiction and
  must never be printed, and `unknown` always beats a wrong `0`. Options (a) and (b) both print a
  number this read did not measure. The margin's other side is pinned too: the live 16 Nov window
  DOES carry a pass line -- its last word at 04:45:58.377205, 5291 s before the kill -- and that
  reading is the only surviving account of the freeze, so an unconditional rc 2 for killed
  activations would erase it; the gate is the number's resolution, not a magic distance. `client`
  (a SIGKILL asked for by hand) takes the same arm because that exit line names the kill, not the
  stop; the `unexplained` and clean arms keep H-0124's shape verbatim. The live leg's premise -- "if
  this box's journal can produce a deadline it cannot produce a zero one" -- was falsified by this
  very journal at 06:25:09 on 17 Nov, when it produced exactly that zero; the invariant now lives in
  the read, and the leg keeps its live witness over both killed verdicts.
- Effect: measured before anything shipped, both code paths over the REAL 16 Nov 04:40-06:26 window (95 lines of `journalctl --user`), each probe a stub whose resolution was verified first (`command -v journalctl` answering the stub path — the supervisor's scratch dir carries a `:` in its name, which silently splits a PATH prepend and lets the real binary answer for the stub): trunk at `49f7fa1` answers rc 0 with hold 0 verdict deadline, the working tree answers rc 0 with hold 5291 verdict deadline — the 88-minute hold appears where the bug printed zero. The three new fixtures run through the trunk read beside the fixed one: the silent kill answers `0 deadline` rc 0 there (the bug's own witness) and rc 2 under the fix; on the armed kills the trunk read prints the forbidden zero too — the 400 µs margin reads `0 deadline` rc 0 and the 1.001 s margin reads `0 deadline` rc 0, and under the fix the first collapses to rc 2 (below the printed second) and the second reads `1 deadline`; the pre-existing armed fixtures (escalation, control, rounding) answer identically old and new, so no leg is a tautology of the fix. Committed figures, `git diff --numstat origin/main` at this commit: factory/common.sh +48 (rc-2 contract arm +6; kill arm, loop comment and resolution gate +42), factory/selftest.sh +103 (fixtures +37; both legs and the live-leg premise +57; live pairing and the quoted retired sentence +9), docs/factory.md +10 (START bullet +7, two-sentence bullet +3), factory/DECISIONS.md +161 (this entry +39; 122 re-aimed rows whose coordinates this commit's insertions slid, no fragment rewritten).
- Follow-up: the drifted anchor rows this commit re-aims -- log rows 15478, 15479, 15520 and 15521, whose quoted fragments left docs/factory.md when #481 rewrote the START bullets under H-0327 (the drift those rows carry predates this branch; #481 merged with them moved), plus every row this commit's inserted lines slide in factory/common.sh, factory/selftest.sh, docs/factory.md and this log -- are re-aimed to the lines their fragments actually sit on in the shipped tree, with no fragment rewritten.
- Checkpoint: 37f09b2

## H-0330 · The fourth sync met a second compressed overwrite of the hand-off, and this time git's own alignment retired an appended Record body with no conflict marker anywhere on it: take trunk's file, take ours, resolve only the marked hunks, or restore the stolen body and re-aim every pointer on the merged tree?

- Question: `gh pr view 479` read back `OPEN`, `APPROVED`, `CONFLICTING`, `DIRTY`, head
  `62653fc7a71573fb096dd6b3e52074c26c8a9247` matching this checkout, base `main`; both type reads
  named the pull before any write (`gh issue view 479 --json url` answers `…/pull/479`, `gh pr view
  479 --json headRefName` answers `issue-399`). After one `git fetch --prune origin` — `main` from
  `0f343db` to `49f7fa1`, the #483 merge carrying `H-0327` — `git merge` conflicted in exactly two
  files: `NEXT.md` head-to-head, `factory/DECISIONS.md` over fourteen hunks. Thirteen are the
  digit drift three rounds of re-aims have been carrying (this branch's `NEXT.md` coordinates
  against trunk's), one of them additionally holding two `factory/factory.sh` coordinates inside
  `H-0313`'s `Effect:` row. The damage no hunk named: trunk's adoption pass shipped `NEXT.md`
  again as a compressed overwrite (49 lines to 53) whose `Carried forward` tail is byte-identical
  to the one inside our demoted `issue-416` Record, so git aligned on that block and the
  auto-merged middle wrote trunk's new body over the Record's — thirty-six lines, `git show
  f4f9d6d:NEXT.md` 64-99, absent from the working file while every hunk on screen was a digit.
- Options: (a) `--ours` or `--theirs`, one side of each file whole | (b) resolve the marked hunks
  and trust the auto-merged middle, checked by the shipped gates as earlier rounds checked their
  auto-merges | (c) restore the `issue-416` Record byte-for-byte from this branch's parent, carry
  trunk's head and body as the demoted `issue-417` Record, union the tail junction by ascending id
  and re-aim every live pointer per citation on the merged tree | (d) rewrite the branch onto
  trunk instead of merging | (e) escalate.
- Chose: (c) restore the `issue-416` Record byte-for-byte from this branch's parent, carry trunk's
  head and body as the demoted `issue-417` Record, union the tail junction by ascending id and
  re-aim every live pointer per citation on the merged tree
- Why: (b) is what this merge measured the cost of: the stolen body sits inside the region git
  calls clean, so resolving marked hunks only ships a 36-line loss at rc 0 — and earlier rounds'
  "checked by the shipped gates" would not have caught this one either, because no gate reads
  whether `NEXT.md` still contains its own Records; what catches it is the both-parents multiset
  census (digits folded) of the merged file, and this entry is the record that an auto-merged
  region carried content loss here for the first time. (a) is content loss in either direction —
  trunk's shipped `H-0327` hand-off, or a 3788-line appended stack. (d) is not available:
  force-push is denied to a tick and a base-sync push is the only way a conflicting branch moves
  here. (e) is refused by tie-break 3 inverted: the merged tree answers every coordinate by
  open-and-compare and both parents' content stands restorable from its own blob, so nothing here
  is a guess a human must weigh. (c) is the cut the carried sync entries `H-0276` through `H-0328`
  recorded (tie-break 6), touches exactly the two files that collided (tie-break 4) and is
  reversible by one `git revert -m 1` (tie-break 5); tie-break 1 silent, no `go.mod` line;
  tie-break 2 (`*bool`) does not apply to harness prose. Re-aims land on the Carried-forward pair
  inside the newest Record copy — the `issue-417` Record, the section that names itself as the
  anchor for the next rewriter; the fragments answer on three rows of the hand-off and the gate
  accepts an anchor that sits on several rows (#440), so the convention, not a search, picks the
  copy. What lost: no parent's digits ship whole — the merged pair is true on this tree and false
  on both parents, the standing two-tree price `H-0168` and `H-0271` each paid; trunk's live head
  loses its live seat, recoverable at `git show 49f7fa1:NEXT.md`; the hazard pair stands three
  times in the hand-off and every future overwrite doubles it again — the two-word repair stays
  owed.
- Checkpoint: f4f9d6d
- Effect: one merge commit carrying this entry over fourteen resolved hunks: thirteen digit
  hunks taken to the merged coordinates — the carried hazard pair now reads
  `088826b3:NEXT.md:720` "quoted from it must name its clock" and `088826b3:NEXT.md:723` "RED on its own shell."
  at every live pointer, each destination opened before its digit was written — and the junction
  unioned by ascending id
  (`H-0326`, `H-0327`, `H-0328`; `H-0329` is journalled and landed on `refs/remotes/origin/issue-418`,
  a hole this merge neither authors nor retires). Two drifted rows this merge authored rather than
  inherited: the `H-0326` `Effect:` body carried round 2's two `factory/factory.sh` digits,
  re-aimed on these bytes to `factory/factory.sh:2531` "A queue that reports a thing once and" and
  `factory/factory.sh:2357` "The census of every tree this repository can see" — the merged file
  is trunk's for that path (`git diff origin/main -- factory/factory.sh` reads empty). `NEXT.md`
  ships 3971 lines: this round's head, the demoted `issue-417` Record carrying trunk's bytes whole,
  the demoted round-3 Record, the restored `issue-416` Record, the carried stack beneath. The
  zero-deletion census ran on BOTH parent blobs (digits folded, multiset): the hand-off loses one
  row to each parent and both rows are the level-1 head the Record demotion spends; the log
  loses no row to trunk and four rows to this branch's parent — two are rows trunk's own `H-0327`
  re-aim rewrote, arriving by clean auto-merge, two are rows this round re-aimed (`H-0313`'s seam
  row, `H-0326`'s carry row) — and with those four coordinates canonicalised the residual is zero
  both sides. The restore proof is that the merged `issue-416` Record body is byte-identical to
  `f4f9d6d:NEXT.md:64-99`, the thirty-six lines the alignment had retired. Gate numbers as this
  commit ships them: 400 entries across the two logs, 1301 `path:line` citations, 583 owing an
  anchor, 0 refused outright — the ratchet's number held, a re-aim onto the same anchor moves no
  debt; the `--citations NEXT.md` census the head-edit duty demands reads 32 pointers into the
  hand-off, all 32 anchored; `bash scripts/check-next-md.sh` ok at 3971 lines with one heading
  naming the unit; `python3 scripts/check-close-verb.py NEXT.md` ok; 322 `## H-` headings in this
  file. `make verify`'s verdict and the post-push review state are quoted in the pull-request
  body (#1180: an `Effect:` written before the gates run is prophecy). The allocator was asked
  after `git fetch --prune origin` and before the checkpoint (`H-0330`, journalled `REFRESH 61s
  union`, no `PENDING`, no `REFRESH-BLIND`), and re-read once both resolutions were staged:
  `REFRESH 0s union`, next free `H-0331`, and the `PENDING` line attributes `H-0330` to the log
  being written rather than to a sibling — `## H-0329` sits on a sibling's refs
  (`refs/heads/issue-418`, `refs/remotes/origin/issue-418`), `## H-0330` on none.
- Follow-up: one, named and not opened: the census that caught this swallow is hand-run — a
  merge-census leg (both parents' blobs, digits folded, multiset containment in the merged file,
  owed whenever the trunk side rewrote an append-tailed file) would make the next round's unmarked
  loss a leg rather than a discovery; #428's class houses the append-tail family, and the hazard
  pair's doubling is already carried in two owed lists.

## H-0331 · 2026-11-20 · the rc-2 reaping reason enumerates two absences the killed tails refute: split the code, carry a structured reason, or reword the enumeration to the fact every rc-2 state shares · issue #418

- Question: the #484 review measured that `factory_reap_line` renders rc 2 with one sentence —
  `no `Main process exited` from systemd and no line from the pass at or before that moment` —
  and H-0329's kill arm routed two NEW states through that sentence whose tails refute both of
  its halves: the silent kill carries systemd's `Main process exited, code=killed` (the line it
  denies), and the 400-microsecond margin carries that line AND a pass line at 06:14:09.250069
  inside the terminal 06:14:09.250469 — at or before, which is exactly why the margin gate
  refused it. Four states emit rc 2 (H-0124's no-`Main process exited` arm, the two kill states,
  an unparseable stamp) and the emitted reason is now false in two of them. Does the code, the
  reason, or the sentence move?
- Options: (a) split rc 2 into two exit codes, one per missing fact | (b) give rc 2 a
  structured reason the composer selects per state | (c) reword the enumeration to the one fact
  true of every rc-2 state — no pass line beats the terminal stamp by a whole rounded second, and
  a kill tail's exit line stamps the ending, not the stop
- Chose: (c) reword the enumeration to the one fact true of every rc-2 state — no pass line beats
  the terminal stamp by a whole rounded second, and a kill tail's exit line stamps the ending,
  not the stop
- Why: counted by contracts moved, (a) and (b) both rewrite the read's exit-code contract — the
  journal line's `REAP-UNKNOWN rc=` census, the two-sentence block in docs/factory.md, every
  process leg that pins rc, and every downstream reader of "outside its own contract of 0, 1 and
  2" — to hand callers a distinction none of them acts on: all four states send the reader to the
  same place, the unit's own stdout window, because in each one the hold is unread for the same
  practical purpose. (c) is one printf, its legs and the bullet that rests on the old wording; it
  reverses with `git revert` alone (tie-breaks 4 and 5). The old enumeration was never the fact —
  it was one state's accident wearing the reason's clothes, true only of the pre-#418 arm. The
  reworded sentence asserts no absence at all, so it stays true read over a tail that carries the
  lines it used to deny; the kill clause is conditional on a kill existing, so H-0124's state is
  not mis-described in the other direction either. That last risk is why `no-worker` renders
  through the same pin as the kills: the fix cannot trade one state's truth for another's.
- Effect: measured before the change, on head `8ff18fe` with the harness's own stubs (the scratch
  dir's `:` in its name shadowed by shell functions, not a PATH prepend, so no real `journalctl`
  could answer for a stub), the three rc-2 fixtures rendered byte-identical sentences each
  containing the false enumeration (grep -F count 1 per state); after, the old clause is absent
  from all three (grep -F count 0) and the reason at `factory/common.sh:1068` "stamp of the ending"
  renders verbatim on every state, each clause
  measured against its own tail: the silent kill has no pass line at all, the noise kill's single
  pass line misses the whole rounded second by 999.6 ms, `no-worker` has no pass line and no
  kill. The suite closes the width the review saw through: `rp_pin_unknown` at
  `factory/selftest.sh:22743` "rp_pin_unknown <fixture>" renders and pins the reason for all
  three emitting states, forbidding the retired enumeration by its exact text, and the noise
  fixture now renders a sentence at all: the leg pin at `factory/selftest.sh:22958` "the noise fixture never rendered a sentence" — the
  gap that let the false sentence ship was checking rc and never the words. The docs bullet ends
  at `docs/factory.md:1025` "the ending itself, not of the work stopping", now saying what the
  sentence says, replacing "which is exactly what the sentence says" over a claim two fixtures
  refuted. H-0329's Why is corrected in the same push
  per the review's non-blocking note: `client` is a hand-asked SIGKILL — its one arm in the read
  is the journal clause at `factory/common.sh:976` "with SIGKILL on client request." — not a
  SIGABRT/SIGSEGV self-fault; the same-arm reasoning is untouched. Committed figures,
  `git diff --numstat HEAD~1 HEAD` at this commit: factory/common.sh +1/-1 (the sentence),
  docs/factory.md +4/-3, factory/selftest.sh +57/-23 (the pin helper, and the three legs),
  factory/DECISIONS.md +171/-112 (this entry and the re-aimed rows together), NEXT.md +20/-1.
- Follow-up: none open. The 111 log rows this commit's inserted lines slide are re-aimed to the
  lines their quoted fragments actually sit on, no fragment rewritten; two of them
  (`783666b7:factory/selftest.sh:23586` "busy_guard_refuses_a_live_tree" and `docs/factory.md:1599` "what #351 called") carried ambiguity
  the first pass resolved to the wrong twin — a definition against its call-site, and #351's
  quoted phrase against a near-homonym bullet — and were re-aimed by reading both twins.
- Checkpoint: e909afb

## H-0332 · #483's census bounded the scan's reads and declared "every harness-owned git call", yet the conflict arm's mirror push — the one network WRITE a pass makes — still had no deadline and fails in exactly the shape #419 measured: share the fetch's constant, give the write its own bound and cause-naming arm, tune ssh instead of the wrapper, or move the push outside the pass?

- Question: #419's measured incident is a fetch parked for 98 minutes, but the same conflict arm
  ends with `git push origin HEAD:refs/heads/$branch` behind no wrapper at all — measured here
  before any edit: at trunk `49f7fa1`+ the arm read `run_action git -C "$tree" push origin
  "HEAD:refs/heads/$branch"`, and #483's own decision text claims the census covered every
  harness-owned git network call. A parked receive-pack costs the queue the same 135 s-a-pop the
  fetch cost, inside the same lock and the same budget, and the incident pass ran both the read
  and the write of that arm inside the one window that ate 5400 s. `run_action` also answers 1 for
  every failed command, so the arm could not tell a killed push (124) from git's own refusal (128)
  even if a bound existed. What is owed the write, and what may NOT change about it?
- Options: (a) reuse `FACTORY_FETCH_TIMEOUT` for the push — one constant, one knob |
  (b) give the write its own `FACTORY_PUSH_TIMEOUT` beside the fetch constant in
  `factory/common.sh`, wrap the push in `timeout --signal=TERM --kill-after=5` exactly like the
  fetch arm's, and leave `run_action` for a cause-naming arm that keeps the stderr in a swept
  stream (`factory_push_stream`) and writes the `git said:` / bound sentences the fetch arm writes
  |
  (c) tune ssh instead of the wrapper — `-c core.sshCommand='ssh -o ConnectTimeout=15
  -o ServerAliveInterval=15 -o ServerAliveCountMax=2'` (the ticket's own repair 1) |
  (d) move the push outside the serialized pass so no parked write holds the lock
- Chose: (b) give the write its own `FACTORY_PUSH_TIMEOUT` beside the fetch constant in
  `factory/common.sh`, wrap the push in `timeout --signal=TERM --kill-after=5` exactly like the
  fetch arm's, and leave `run_action` for a cause-naming arm that keeps the stderr in a swept
  stream (`factory_push_stream`) and writes the `git said:` / bound sentences the fetch arm writes
- Why: (a) merges two knobs whose worst cases can part — a slow-but-live link may deserve a
  different allowance for a write than for a read, and a rename that re-points a bound later must
  not silently move the other one; they share the DEFAULT (120) because a parked write costs the
  queue what a parked read costs, which is a measurement, not a merged name.
  (c) does not cover the whole park: `ConnectTimeout` bounds connection establishment only, and
  #417 measured parks whose first ssh attempt never wrote a line at all — `timeout` is the only
  wrapper that answers with an rc (`124`) no command of ours produced and names itself in the
  journal; and H-0327 already retired a transport-retuning option for the same reason — the fix
  must live where the harness can journal it.
  (d) is a correctness loss dressed as a latency win: the merge and its mirror push are one
  serialized act; pushing from outside the pass lets a second activation re-merge the same branch
  against a different `origin/main` while the first push is still parked, which is a split-brain
  mirror, and #419 asked for a bound, not a new writer.
  The verdicts the arm already made stay: a failed push is `CONFLICT-UNPUSHED`, return 2, retried
  next activation — the legs pin that naming the cause changed nothing about the deferral.
  What loses: a live-but-slow link whose push needs more than 120 s now fails and defers (the
  same thing the fetch has said since #483); a pass's worst case per conflicted branch grows from
  one bound to two (fetch + push, 240 s shipped), which is why both are journalled as `ACTION`
  before they start — a death between the two lines names which one was in flight; and the bound
  cannot distinguish a parked connection from a receive-pack legitimately busy with a huge push,
  which the sentence admits instead of claiming a cause it did not see.
- Checkpoint: 27f0eb7e92b9a08cb4f39b47ff3f3743ed7f3fcb

## H-0333 · #419's killed pass left 1h39m of silence with no `END rc=` at all, and a reader could not tell a death from a pass that never started: journal the death from inside the pass, infer it from activation boundaries outside, journal only the budget overrun, or accept the silence?

- Question: the incident row reads `1h39m with zero journal lines, no END rc, 0 units worked`.
  Every verdict in the journal is written by the planned path at the end of `factory_body`, so a
  pass stopped by systemd's start deadline — or by anything else that signals — dies between its
  last `NEXT` row and the END, leaving the two states (killed, never-started) with identical
  evidence. A repair exists for the slow half (#419 repair 1, `H-0332`) but a bounded pass can
  still outlive its budget, and the queue still gets no sentence explaining the gap. Measured on
  this bash (5.3.9) before choosing: a trapped TERM handler runs and execution CONTINUES (the
  handler must exit by hand), and a lone EXIT trap registered with no TERM trap STILL FIRES on a
  default-TERM death with `$?` zero — so a half-armed trap writes `END rc=0` over a pass that
  died 143, a verdict-shaped lie in the worst direction, and the control leg exists to pin that.
  What must a dying pass write, and what may it never claim?
- Options: (a) journal only the self-inflicted case — check the budget before dispatch and write
  an overrun line — which says nothing when the deadline arrives mid-command from outside |
  (b) a death sentence from inside: register EXIT/TERM/INT/HUP traps in `factory_body` after the
  lock, write one final `END rc=<128+n> ticks_started=N died=<cause> inside=<unit> after=<n>s`
  through `log_event`, carry `died=` always so a death cannot read as a verdict, and disarm at
  both deliberate stops before their lines | (c) an outside sentinel — a later activation scans
  for a missing END and journals the inference — which survives even SIGKILL but quotes the dead
  pass through a clock it does not share and can never name the unit it was in |
  (d) teach `--status` readers to infer death from activation boundaries and write nothing.
- Chose: (b) a death sentence from inside: register EXIT/TERM/INT/HUP traps in `factory_body`
  after the lock, write one final `END rc=<128+n> ticks_started=N died=<cause> inside=<unit>
  after=<n>s` through `log_event`, carry `died=` always so a death cannot read as a verdict, and
  disarm at both deliberate stops before their lines
- Why: the pass is the only writer that knows, at the instant of dying, which unit it was in
  and how long it had been alive — `inside=` is unrecoverable by any later reader, and (c)'s
  inference would be the journal's only sentence built from another process's clock. `died=` is
  the contract: the `END rc=` token keeps its readers (the reap pair keys on activation
  boundaries, measured before this entry, not on the END text) while no death can ever wear the
  shape of a verdict, and the 128+n rc is the number `systemctl` and coreutils already print for
  the same death, so one incident shows the same figure in all three places. Registration sits
  after `flock` on purpose: the refused activation exits 7 having done nothing, and nothing must
  read as a death. Both measured bash semantics are load-bearing and pinned by legs, not prose:
  the TERM arm exits by hand because execution would otherwise continue after the handler
  (`factory/selftest.sh:29701` "a pass TERMed at its own push writes its own death sentence"),
  and the disarm precedes the planned END because removing both guards forges a `died=EXIT` line
  over a clean pass -- pinned since `H-0335` by two legs:
  `factory/selftest.sh:29875` "a clean pass writes one verdict-shaped END and no death" fails
  when that forgery appears, and
  `factory/selftest.sh:29918` "the disarm pair is the guard" journalled the forgery itself.
  The ctl-noreg control `factory/selftest.sh:29764` "the death line is the traps" measures the
  half-armed registration, not this ordering. Two silences no trap outruns are stated in the
  function instead
  of hidden: SIGKILL, and a stop inside a child that ignores TERM until the cgroup escalates —
  which is why the bounds of `H-0330` and `H-0332` are the precondition that makes the handler
  reachable at all.
- Follow-up: a SIGKILL survivor still writes no line, and no in-pass code can change that; if
  the queue ever shows a death with no `died=` row, that is the cgroup escalation outrunning the
  traps, and the next shape to reach for is (c)'s sentinel beside this one, not instead of it.
- Checkpoint: ca9444d3609f0cac28c72e6cc1df59118db6ebf1

## H-0334 · The fifth sync of this family, and the first base sync of `issue-418`: the hand-off collided head-against-head — this branch's 72-line compressed overwrite carrying its own hazard pair at 69/72 against trunk's 3971-line Record stack carrying its pair at 127/130 — over fourteen log hunks, thirteen of them the same carried sentence holding each parent's digits into its own copy of the file: inherit either side's digits, re-aim every live pointer at the third file the merge builds, or stop?

- Question: `gh pr view 484` read back `OPEN`, `reviewDecision APPROVED` at head `3dff1a7`,
  `CONFLICTING`, `DIRTY`, `headRefOid` matching this checkout, both type reads naming the pull
  before any write; `git fetch --prune origin` had `main` at `5d0e6e2` — the #479 merge carrying
  `H-0330` — past the `49f7fa1` this branch forked at. `git merge origin/main` conflicted in
  exactly two files: `factory/DECISIONS.md` over fourteen hunks, and `NEXT.md` whole-file, git
  aligning the two level-1 heads against each other. Every parent's hazard digits are false on
  the merged tree — ours aimed a 72-line file, trunk's aimed a stack this merge re-heads — and
  this round had no measured history of its own to inherit. Which side's digits, or a third
  file's?
- Options: (a) `--ours` or `--theirs`, one side of each file whole | (b) resolve the marked hunks
  and trust the auto-merged middle, as `H-0330` measured that trust costing thirty-six lines |
  (c) union the junction by ascending id, re-head by the standing convention — this round on top,
  both parents' heads demoted to `## Record —` in place, trunk's full stack byte-kept above this
  branch's demoted `issue-418` Record — re-aim every un-pinned hazard citation per citation on the
  merged tree onto the newest Record copy, destination opened before the digit is written |
  (d) escalate the fifth recurrence itself.
- Chose: (c) union the junction by ascending id, re-head by the standing convention — this round on
  top, both parents' heads demoted to `## Record —` in place, trunk's full stack byte-kept above
  this branch's demoted `issue-418` Record — re-aim every un-pinned hazard citation per citation
  on the merged tree onto the newest Record copy, destination opened before the digit is written
- Why: the landing copy was the `issue-417` Record, newest by position and the section that names
  itself as the anchor for the next rewriter. The thirteen digit hunks were PROVEN digits-only
  before any side was taken — every paired row of git's own diff3 (`merge-file -p`) reads equal
  under digit-run normalization, so no hunk hid wording behind a number, which earlier rounds
  asserted and this round measured. (b) failed the same test as `H-0330`'s: the unmarked middle
  needed the both-parents multiset census to prove it clean this time — and it IS clean, one head
  row per parent spent on the demotion, which is the outcome, not a loss; the census ran
  digits-folded over both blobs of both files and every flagged row was classified: sixteen
  ours-parent rows are exactly the rows this round re-aimed, five trunk-parent rows are two
  fold-count artifacts (the row survives digit-equal) plus three rows this branch's own `H-0327`
  round rewrote (trunk carries them base-identical). (a) deletes a shipped side. (d) is not this
  unit's call and nothing here is a guess a human must weigh: the merged tree answers every
  coordinate by open-and-compare, and the repair that would retire the class — the two-word fix to
  the hazard rows themselves, #428/#440 — stays on the owed list both parents already carry.
  Tie-breaks: 1 silent, no `go.mod`; the merge is one `git revert -m 1`; only the two colliding
  files were hand-touched, and the three auto-merged files are byte-identical to their single
  touching parent, proved per file.
- Effect: measured on these bytes before the commit. Fourteen hunks resolved: thirteen taken to
  the merged coordinates and one tail junction unioned by ascending id (`H-0328`, `H-0329`,
  `H-0330`, `H-0331`). Re-aims rewrote exactly the un-pinned hazard citations and nothing else:
  sixteen rows to `088826b3:NEXT.md:720` "quoted from it must name its clock" and sixteen rows to
  `088826b3:NEXT.md:723` "RED on its own shell.", each destination opened before its digit was written;
  revision-pinned rows were left alone. One trunk-authored row outside the hunks went false on
  the merged tree and was re-aimed on the shipped gate's refusal: the `H-0326` `Effect:` row now
  reads `docs/factory.md:2617` "asserts where the lines are" (was 2460; the merged file is this
  branch's for that path, `git diff HEAD -- docs/factory.md` empty). `NEXT.md` ships 4113 lines:
  this round's head, trunk's demoted `issue-399` round-4 head with its full stack, this branch's
  demoted `issue-418` record; the hazard pair now stands FOUR times in the hand-off (the live
  anchor set, a second Record copy, a deeper stack copy, and this Record's own pair). Gate
  numbers as this commit ships them, this entry included: 403 entries, 1312 `path:line`
  citations, 583 owing an anchor, 0 refused outright — a re-aim onto the same anchor moved no debt;
  `bash scripts/check-next-md.sh` ok at 4113 lines, one heading naming the unit;
  `python3 scripts/check-close-verb.py NEXT.md` stays rc 1 on the carried rows, baseline both
  sides, and this entry and this head mint no new occurrence of either fragment. The allocator
  was asked after `git fetch --prune origin` and before the checkpoint (`H-0334`, journalled
  `REFRESH 103s union`) and re-read after both resolutions were staged (`REFRESH 0s union`, again
  `H-0334`, no `PENDING`, no `REFRESH-BLIND`); `H-0332` and `H-0333` are journalled to the
  sibling unit `unclaimed:419`, whose refs carry both entries (read 20 Nov on
  `refs/remotes/origin/issue-419`) — gaps in this merge path, not holes. `make verify`'s verdict
  and the post-push review state are quoted in the pull-request body, never here (#1180).
- Checkpoint: ecb6b0d
- Follow-up: none this round authored. The owed list survives intact on both parents and is
  carried unrenumbered in the new head: the merge-census leg (#428's class) is still hand-run —
  this round ran it by hand over both blobs and classified every flagged row; the two-word repair
  of the hazard rows themselves (#428, #440) is what retires the doubling, and this merge moved
  the two pairs it was handed and minted nothing new. This entry cites no `path:line` into this
  log itself, on purpose: a self-coordinate here is false the moment the next sync appends below
  it.

## H-0335 · The review planted a mutant in the guards H-0333 called load-bearing and the suite stayed green while a killed-pass `died=EXIT` END was stamped over a clean activation: restate H-0333's "pinned by the control" honestly, or grow legs that die under the mutant?

- Question: H-0333 and the pull-request body both say the disarm-before-the-planned-END ordering
  is "load-bearing and pinned by the control, not by prose". It is load-bearing; the control did
  not pin it. Measured at `2ed83b29` by the review and re-measured here: a mutant that removes
  both guards at the planned END (`factory_disarmed=1` and `trap - EXIT TERM INT HUP`) passes all
  five shipped legs and the whole suite, while a clean conflict pass journals a second
  `END rc=0 … died=EXIT inside=unclaimed:901 after=0s` under its verdict;
  `grep -rn SUPERVISOR-RERUN factory/selftest.sh` was empty, so that stop path had never run in a
  leg, armed or not; and three places of prose printed exit 8 while the stop exits
  `FACTORY_EXIT_RERUN`, which is `factory/common.sh:506` "FACTORY_EXIT_RERUN=9". The shipped
  control removes both registrations and asserts the ABSENCE of any END -- the easy direction,
  never the forgery. What makes the claim true?
- Options: (a) restate the prose -- amend H-0333 and the body to say what is actually measured --
  cheap and honest, but the invariant keeps no machine answer, and the next editor who deletes
  one guard learns it only from a forged line on a future clean activation, the incident class
  H-0333 exists to narrate | (b) pin the invariant with four legs: a clean conflict pass
  asserting exactly one `END rc=` and no `died=` anywhere (it dies on the review's both-guards
  mutant), the same forgery journalled to prove the mutant lives so the invariant leg cannot pass
  vacuously, a `SUPERVISOR-RERUN` box asserting the stop line is the journal's last word -- exit
  9, no `END rc=`, no `died=`, no tick -- and a RERUN-flag forgery pinning that flag as the guard
  | (c) a general mutation harness in the suite, so every prose claim gets a planted mutant --
  the repo has no mutant runner, and one claim is not the branch that invents one.
- Chose: (b) pin the invariant with four legs: a clean conflict pass asserting exactly one
  `END rc=` and no `died=` anywhere (it dies on the review's both-guards mutant), the same
  forgery journalled to prove the mutant lives so the invariant leg cannot pass vacuously, a
  `SUPERVISOR-RERUN` box asserting the stop line is the journal's last word -- exit 9, no
  `END rc=`, no `died=`, no tick -- and a RERUN-flag forgery pinning that flag as the guard
- Why: the review's rejection was a claim without a leg; restating the prose (a) keeps the merge
  honest and the invariant still unowned, and (a) is also the direction a tired unit takes --
  which is exactly why prose needed replacing here, not polishing. The four mutants that survive
  (remove the flag alone, remove `trap -` alone, move the flag below the END line, remove the
  RERUN stop's flag while its trap stays armed) are inside the invariant's boundary, not holes in
  it: the two guards are individually redundant, and the legs pin the PAIR and the observable --
  one END, no `died=`, the stop line last -- never a single line. The code says so now, in the
  leg's failure text. (c) lost on scope: one plant for one claim, not a framework. The exit-code
  correction rides with the legs because the review named it in the same sentence: the
  `factory/factory.sh` RERUN-stop comment now prints the constant, not 8, and the leg H-0333
  claimed existed finally exists: `factory/selftest.sh:30059` "SUPERVISOR-RERUN stops with no END"
  pins rc 9, and `factory/selftest.sh:30102` "the RERUN flag is the guard" kills the mutant that
  stands that stop's guard down.
- Effect: `factory/selftest.sh` gains one leg family after the ctl-noreg leg -- two boxes, two
  mutant plants, four `proc_leg` legs on the same proc driver the shipped legs use: the invariant
  `factory/selftest.sh:29875` "a clean pass writes one verdict-shaped END and no death" and its
  `factory/selftest.sh:29918` "the disarm pair is the guard" journalling the forgery, and the
  stop-path pair named in `Why` above; `factory/factory.sh` changes only inside the RERUN-stop
  comment; this log gains this entry and
  H-0333's self-citation for the disarm ordering is re-aimed at the new pair in the same commit.
  Two fixture constraints came out of measurement and stand in the helpers' comments: the unit
  must exec the SAME checkout the pass runs from -- a unit execing another tree answers
  `UNIT-DIVERGED` before the repair verdict (#260) -- and the RERUN mutant must hide from
  `SUPERVISOR-AT dirty=` behind `git update-index --assume-unchanged`, because a dirty installed
  tree is `SUPERVISOR-FF-REFUSED`, not a fast-forward; the behind-commit therefore touches only
  `behind.txt`, so the fast-forward cannot rewrite the file bash is running. The suite tally and
  `make verify`'s exit are quoted in the pull-request body from the run that ships these exact
  bytes (#1180). Rollback: `git revert` this commit -- the four legs go and no production line
  moves, the factory.sh change being a comment.
- Follow-up: the 124-vs-137 branch of `push_why` still has no leg (the fixture's ssh answers
  TERM -- the review's non-blocking note, a forensics gap only), and `died=EXIT` remains the
  shared token for internal aborts (`set -u`, a failed redirection), as H-0333 discloses.
- Checkpoint: bc9dab8906a8df7a9558d6ce31c58500554913a1

## H-0336 · One guarded marker makes a single `--status` print "and not re-probed since" on its `verdict:` line and "re-probed on every activation without release" on its `halt:` line: choose the clause at the verdict's call site, inside the composer's default, or behind a shared helper?

- Question: #420, found in PR #405's review as a non-blocking item and filed rather than folded in.
  `factory_halt_report` parameterised its asking clause for #341 — a default
  `factory/common.sh:754` "asked='and not re-probed since'" replaced by `probed`/`guarded` — and the
  `halt:` line of `factory.sh --status` applies the marker test before calling it: the zero-write
  `factory_halt_target` read answers 0 exactly when the marker carries the ` :: halt-target: ` field
  the harness always stamps, so `factory/factory.sh:91` "&& halt_asking=guarded" prints the guarded
  clause. `factory_verdict` never got that test: it called the composer with no argument, so every
  marker written since #341 landed printed the pre-#341 promise on the one line a person types.
  Measured on this branch's pre-fix head with the issue's planted marker: `verdict: HALTED cause
  recorded 0s ago, and not re-probed since: tree dirty at activation: kept for the person` beside
  `halt:    YES -- cause recorded 0s ago, re-probed on every activation without release:` — and the
  hand-written null variant (no field) printed the default clause on BOTH lines, which is why the
  legs #341 shipped, pinning the guarded `halt:` line and the hand-written shape, never saw it.
  Report-accuracy only: the halt, the release and the streak budget read the marker, not this
  sentence.
- Options: (a) at the verdict's HALTED arm, apply the same `factory_halt_target` test and pass
  `guarded` when it answers 0, default otherwise | (b) move the test into the composer's default
  clause, so every zero-argument call becomes marker-aware | (c) mint a shared
  `factory_halt_asking` helper both readers call, leaving one site of the test | (d) neutralize the
  default clause (drop the promise so no reader can falsify it) | (e) leave `verdict:` alone and
  delete the `halt:` line's test instead.
- Chose: (a) at the verdict's HALTED arm, apply the same `factory_halt_target` test and pass
  `guarded` when it answers 0, default otherwise
- Why: tie-break 6 — the surrounding code already takes this shape: the shipped `halt:` arm is the
  two-line idiom the verdict now repeats verbatim (test the marker, never the tree), and the test is
  the zero-write read #341 built for exactly this question; tie-break 4 — (a) edits one function in
  `factory/common.sh` and leaves `factory.sh` byte-identical, while (c) re-edits the `halt:` arm that
  was already right and (b) redefines the contract of the shared composer for the readers the issue
  measured as correct: (b) would also silently turn the dry-run `HALTED` journal line into a
  re-probe claim about a pass that in the very next line says the marker "was not re-asked and
  cannot be released by a dry run" — a shipped-sentence change no ticket asked for; tie-break 3 — an
  absent or unreadable target falls to the clause that claims no asking, never the reverse;
  tie-break 5 — one `git revert` of the effect commit restores both lines. (d) was refused because
  #237's default clause is the true sentence for a stampless marker, and the null variant pinned
  here is what keeps it. What lost: the two-line test now exists at two call sites, so the
  anti-drift guarantee is the new process-level pair leg, not one definition — (c) bought that and
  paid for it by widening the change into code the ticket measured as correct; the dry-run `HALTED`
  line's clause over a stamped marker stays in the same defect class and stays owed, scoped out by
  #420's blast-radius note that the journal lines are correct; and the composer's doc comment
  carrying the now-false "`--status` and `factory_verdict` take no argument" sentence was rewritten
  as this commit's part, past-dated here so no anchor rides on it.
- Checkpoint: 2c93e0d
- Effect: `factory_verdict`'s HALTED arm now reads
  `factory/common.sh:1208` "&& halt_asking=guarded" — the marker test — and hands the result to
  `factory_halt_report`, so the guarded clause `factory/common.sh:757` "guarded) asked='re-probed on every activation without release' ;;" is what a stamped marker says on all three readers; the
  composer's contract comment and the SC2120 call-site comment were corrected in the same commit
  (an empty argument is now an explicit call, not a zero-argument one).
  `factory/selftest.sh:8585` "one marker, one asking clause, across the" opens three new legs: the
  pair spawned over `factory.sh --status` for a guarded marker, the null variant for a hand-written
  one, and a control that plants the pre-#420 zero-argument call in a copy OUTSIDE the repository and
  refuses the legs unless that copy disagrees while an unmutated copy of the same two files agrees.

## H-0337 · The base moved to `2ec2f91` while #420's fix was on the desk, and `make verify` went red in two families neither of which the fix touched: sync with the anchors as the only coordinate authority, hand-adjudicate the 90 hunks one by one, or leave the branch behind trunk for the supervisor?
- Question: trunk merged #485 during this unit (merge base `5d0e6e2`, trunk now `2ec2f91`, nine
  commits), and the suite that ran on this branch failed six legs in two families: five supervisor
  legs whose sandboxed pass fast-forwarded the *installed* tree (`SUPERVISOR-FF 5d0e6e2 -> 2ec2f91
  commits=9`) and stopped at exit 9 by that repair's own contract before any tick, and one MCP-fence
  control whose mutant session still read a fence because this tick-dispatched unit exports
  `OPENCODE_CONFIG_CONTENT` and the fixture inherits it (#425's family: the suite certifies the
  code, never the caller). The branch owed a sync; `factory/DECISIONS.md` conflicted in 90 hunks —
  89 where both sides re-aimed the same coordinate row to their own tree's numbers, one at the
  entry tail. Which side's numbers survive the seam, and what does a unit owe a queue when its
  verification is red for reasons that live in the machine?
- Options: hand-adjudicate all 90 hunks against the merged tree one at a time | take ours through
  the seams and re-aim afterward | hold the branch at `5d0e6e2` and let CI and the supervisor sort
  the stale base out | take theirs mechanically on skeleton-identical hunks and re-derive every
  moved pointer from the merged tree by the anchored-citation gate
- Chose: take theirs mechanically on skeleton-identical hunks and re-derive every moved pointer
  from the merged tree by the anchored-citation gate
- How: the skeleton test normalised every `:N` before comparing, so only coordinate digits could
  differ across a hunk; 89 of the 90 passed it and took trunk's digits. The entry tail unions
  trunk-first so the ids stay ascending. The re-derivation re-aimed 202 drifted rows in this
  commit, 15 of them multi-home rows seated at the line the citing sentence itself names (the
  escalation fixture at the first byte-identical home, the busy guard at its leg, the SKIP printf
  at its own line), each seat also verified to be exactly the cited number plus that region's
  insertion delta.
- Why: neither side's numbers are true of the merged tree — mine carried +175 into `selftest.sh`
  and trunk carried +4 above the same region, so a hunk-level judgement would have shipped 178
  pointers a reader cannot open, and the gate — which reads the anchor text at the cited line —
  is the only thing in this repository that knows the merged positions. The delta rule is what
  makes the multi-home seats re-runnable rather than vibes: the seat must be both a printed home
  and cited-plus-delta, and every one of the 15 satisfied both. On the red families: the five
  supervisor legs red on this machine because its main checkout sat behind the shared
  `origin/main` my own fetch had advanced — the repair did what #414 designed (moved the tree,
  stopped the pass, refused to tick against code it had just replaced) and healed the condition
  for the next run; the fence control red because a fenced tick cannot run the fixture's "session
  reads nothing at all" mutant with its own export in the environment. Both are caller-state
  defects, neither is this diff, and this entry says so where a queue can read it instead of
  leaving the next unit to rediscover it.
- Checkpoint: afa65ff
- Effect: `factory/DECISIONS.md` ships as the union — 89 skeleton-identical hunks resolved to
  trunk's text, the tail holding `H-0332`, `H-0333`, `H-0335` then `H-0336` in id order, and the
  202-row re-aim over `factory/common.sh`, `factory/factory.sh` and `factory/selftest.sh` —
  measured on the staged splice before this entry at rc 0, 404 entries, 1315 citations, the debt
  unchanged at 583 and 0 rows a reader cannot open; this entry adds no `path:line` coordinate, so
  the debt is 583 again with it in. `bash -n` parses all three merged scripts. The full-suite
  verdict this sync unblocks, run with `OPENCODE_CONFIG_CONTENT` removed from the caller's
  environment, is quoted in the pull-request body and not here (#1180). Nothing was merged into
  `main`, no reviewer was asked, and only this branch's own ref is pushed.
- What lost: both sides' pre-merge coordinates — 89 rows took trunk's digits sight unseen, because
  the digits were about to be re-derived anyway and the skeleton test is what licensed not reading
  them; the queue's silence about caller-state red — this entry pays a debt the #425 preamble
  states but no leg enforces, and a leg that `env -u`s the fence name is owed and stays owed
  (#425's family; naming it here is the cheapest place it has ever been recorded).

## H-0338 · The sixth sync of this family and the second of `issue-418`: trunk moved nine commits, the hand-off merged CLEAN for the first time, and the log still collided in sixty-three hunks — and the mechanical union of those hunks is measurably RED, 168 anchored pointers unopenable where both parents measure zero: inherit a side, ship the union, or re-aim every moved pointer by the shipped gate's own refusals?

- Question: `gh pr view 484` read back `OPEN`, `reviewDecision APPROVED` at head `6b4d193`,
  `mergeable CONFLICTING`, `mergeStateStatus DIRTY`, `headRefOid` matching this checkout — both type
  reads naming the pull (`gh issue view 484 --json url` → `/pull/484`, `gh pr view 484 --json
  headRefName` → `issue-418`) before any write. `git fetch --prune origin` had `main` at `2ec2f91`,
  the #485 merge carrying `H-0332`, `H-0333` and `H-0335`, nine commits past the `5d0e6e2` this branch
  last carried. `git merge origin/main` conflicted in exactly ONE file, `factory/DECISIONS.md`, over
  sixty-three hunks: `git diff --name-only 5d0e6e2 2ec2f91` answers four paths and `NEXT.md` is not
  among them, so the whole-file head-against-head of rounds 4 and 5 is absent and the hand-off merged
  clean for the first round of this family. Neither parent's digits open on the merged tree, and this
  round has no measured history of its own to inherit: whose digits, or a third file's?
- Options: (a) `--ours` or `--theirs`, one side of the file whole | (b) ship the mechanical union of
  the marked hunks and trust the auto-merged middle, as every round of this family has done since the
  junction was first unioned | (c) measure the union first, then re-aim every pointer the merged tree
  makes false per citation against the shipped gate's own refusal list, several-landing cases
  adjudicated by the physical continuation from the newest tree that measures zero | (d) escalate the
  sixth recurrence itself.
- Chose: (c) measure the union first, then re-aim every pointer the merged tree makes false per
  citation against the shipped gate's own refusal list, several-landing cases adjudicated by the
  physical continuation from the newest tree that measures zero
- Why: (b) was REJECTED by measurement, which no earlier round of this family did — each parent was
  archived to its own clean tree (`git archive 9b9a692`, `git archive origin/main`) and
  `python3 scripts/check-decisions.py --citations` answers `0` moved and `0` unopenable on both, while
  the same gate on the union of the same two files, over trunk's code bytes, answers `168` moved in
  114 rows (60 into `factory/common.sh`, 21 into `factory/factory.sh`, 87 into
  `factory/selftest.sh`). Two correct files unioned is not a correct file, because each parent's
  digits aimed at its own copy of the hand-off and the merge built a third tree that neither describes.
  Sixty-two hunks are equal-length and fifty-nine read digit-equal on their paired rows under
  digit-run normalization before any side was taken; the other three differ only by this branch's
  `#440` repair — one sentence quoting the ambiguous anchor twice where trunk quotes it once, at
  one in `H-0230`'s `Effect:` row, two in the `busy_guard_refuses_a_live_tree` sentences of `H-0299`
  and `H-0303` — classified row by row instead of folded away, because a fold that
  swallows a wording change is the same error as inheriting a digit. Thirteen of the 168 name several
  lines where their anchor now sits, and that is `#440` again: the gate proves a citation opens, never
  WHICH copy it opens, and this file now carries the hazard pair four times (284/287, 395/398,
  3423/3527, 4196/4199), so those thirteen were settled by walking the continuation downward from
  `9b9a692`, the newest tree the gate reads as zero moved. Tie-breaks: no `go.mod` and no new
  dependency; one silent conflict class, the append tails; the rollback is one `git revert -m 1` of
  the merge commit; only the two colliding files were hand-touched and the three auto-merged paths
  were checked per file against the parent that touched them. (d) stays not-this-unit's call: the
  repair that retires the class is two words on the hazard rows (#428, #440) and is on the owed list
  both parents carry.
- Effect: measured on these bytes before the commit. Sixty-three hunks resolved: sixty-two taken to
  the merged coordinates, the tail junction unioned by ascending id (`H-0331`, `H-0332`, `H-0333`,
  `H-0334`, `H-0335`). 207 `path:line` tokens rewritten in 144 rows — 59 into `factory/common.sh`, 21
  into `factory/factory.sh`, 93 into `factory/selftest.sh`, 34 into this hand-off — each landing
  opened on the merged bytes before its digit was written. 114 of those rows are the gate's own
  findings; the other thirty carry sibling tokens in the same sentence, and twenty-two of those are
  `NEXT.md` pointers ONLY, which no gate can refuse: the fragment they quote answers on four rows, so
  a stale copy still opens and only the convention says which copy is meant — this round aims all of
  them at the `Carried forward` pair at `284`/`287`, the section that names itself as the anchor for
  the next rewriter. `factory/DECISIONS.md` keeps the union's own 17422 lines under this entry's 79,
  and the gate answers `0` moved, `0` unopenable, `583` anchor debt unmoved — a re-aim onto a live row
  moves no debt — at 407 entries and 1321 citations, this entry included. `NEXT.md` ships 4199 lines,
  `+86` net with one row rewritten (round 1's head, demoted to `## Record —` in place, body
  byte-identical); the both-parents multiset census (digits folded, `H-0330`'s shape) loses nothing of
  ours — 0 of its 16423 non-blank census rows, its one missing `NEXT.md` row being the head the
  demotion spends. Trunk's census misses five log rows and no wording: three carry this branch's
  repeated-anchor repair of the same sentence, two carry a re-aim this branch did earlier that git
  took from the unmarked middle — trunk's `66` against this branch's `101` in `factory/selftest.sh`,
  trunk's `991` against `1000` in `docs/factory.md` — and the shipped gate reads both new numbers open
  on the merged bytes, so a digit-count change is what the fold reports, which is why the census is a
  lead to open and never a verdict. Trunk's one missing `NEXT.md` row is its own spent head.
  `bash scripts/check-next-md.sh` ok at 4199 lines with one heading naming the unit;
  `python3 scripts/check-close-verb.py NEXT.md` stays rc 1 on the carried rows, baseline both sides,
  and this entry mints no new occurrence of either hazard fragment. The allocator was asked after
  `git fetch --prune origin` and before the checkpoint (`H-0338`, journalled `REFRESH 21s union` at
  `2026-11-20T13:23:35Z`, one row, this unit's own), and re-read with both resolutions staged after a
  fresh fetch: the ceiling had moved to `H-0339` because this entry is now the log's own ceiling, and
  the instruction at that read is to keep the id already taken.
- Follow-up: the reproduction of this whole class is now two commands and fifteen seconds — archive
  both parents, union the hunks, run the gate, read the count — so #428's leg should assert on that
  count rather than on a hand-run census, and the two-word repair (#428, #440) is what makes the count
  unraisable: thirteen of 168 findings this round were the four-row ambiguity alone, and the file
  gains another copy every time it is re-headed. Its `Why` cites no `path:line`: every coordinate this
  entry could stamp into the merged files is one the next merge moves, so it names sentences instead.
- Checkpoint: 9b9a69277d9be01eee7572ed560ff0f02573ef5f

## H-0339 · The seventh sync of this family and the third of `issue-418`: trunk moved six commits, both append tails collided, and `NEXT.md` conflicted again for the first time since round 1 — whose digits, and where do the hazard pair's pointers land after the re-head?

- Question: `gh pr view 484` read back `OPEN`, `reviewDecision APPROVED`, `mergeable CONFLICTING`,
  `mergeStateStatus DIRTY` at head `90fb705` — both type reads naming the pull (`gh issue view 484
  --json url` → `/pull/484`, `gh pr view 484 --json headRefName` → `issue-418`) before any write.
  `git fetch --prune origin` had `main` at `629fb5c`, the #486 merge carrying `H-0336` and `H-0337`,
  six commits past the `2ec2f91` this branch last carried, and `git diff --name-only 2ec2f91 629fb5c`
  answers four paths — `NEXT.md`, `factory/DECISIONS.md`, `factory/common.sh`, `factory/selftest.sh`
  — so unlike round 2 the hand-off file itself was among them and collided head-against-head:
  both parents re-headed while trunk rewrote the shared `## Constraints` rows underneath, and
  `git merge origin/main` marked 78 hunks in `factory/DECISIONS.md` and 2 regions in `NEXT.md`.
  The auto-merge of the two scripts could not be trusted uncounted either: rounds before this one
  lost 36 lines at rc 0 with no marker (#330). Whose digits in the log, whose head in the hand-off,
  and where do the 186 pointers the union breaks aim when the file they cite is about to be
  re-headed underneath them?
- Options: (a) `--ours` or `--theirs`, one side of a conflicted file whole | (b) ship the mechanical
  union of the marked hunks and trust the auto-merged middle, as the family did before `H-0330`
  demanded the census | (c) measure first — classify every hunk, run the zero-deletion census
  against both parents of all four paths, then ship the union with every broken pointer re-aimed on
  the merged bytes, heading the hand-off file BEFORE the re-aim so the pointers land on the shipped
  file | (d) defer: leave the pull CONFLICTING for a human.
- Chose: (c) measure first — classify every hunk, run the zero-deletion census
  against both parents of all four paths, then ship the union with every broken pointer re-aimed on
  the merged bytes, heading the hand-off file BEFORE the re-aim so the pointers land on the shipped
  file
- Why: The hazard pair was re-seated by the standing rule — the `issue-417` Record copy, newest
  Record copy by position — and the multi-home rows adjudicated at cited-plus-regional-delta
  intersected with the gate's printed homes, never at whichever row a search finds first.
  (a) was refuted by the hunk classification itself: of the 78 marked hunks 74 read
  digit-equal on their paired rows — the same coordinate row carrying each parent's digits into its
  own copy — and taking a side would retire real rows from the other; the 3 unequal equal-length
  hunks are this branch's repeated-anchor repair quoting the ambiguous anchor twice where trunk
  quotes it once, so HEAD is the repair there and the union keeps it; the 78th is the tail junction,
  unioned in ascending id order over the shared ancestor `H-0335`, seating `H-0336`, `H-0337`
  (trunk) then `H-0338` (ours). (b) is REJECTED by `H-0330`: the census ran against both blobs of
  all four paths, and the two AUTO-merged files each miss rows against a parent — seven against
  HEAD and fourteen against trunk in `factory/common.sh`, sixteen against trunk in
  `factory/selftest.sh` — every one a row the other parent deliberately rewrote there (trunk's
  `factory_halt_report` rework owns all seven of ours), which counting alone can distinguish from
  a swallow. (d) is the state the supervisor cannot drain: the branch is paid-for work invisible to
  the queues that read issues.
- Effect: measured on these bytes before the commit. The log ships as the union at 17608 lines;
  the census answers ours 0 log rows missing and one spent head row, trunk 3 log rows missing —
  all three rows this branch's repeated-anchor repair rewrote — and one spent head row. Pointers:
  the union refused 186, of which 141 landed on the gate's own single refusals and 45 sat on
  multi-home rows — adjudicated at the uniform regional deltas the singles themselves measured
  (`+11` in `factory/common.sh`, `+175` in `factory/selftest.sh`) intersected with the printed
  homes, which is how `c87bc953:factory/common.sh:1819` "$FACTORY_LOG/supervisor.log"
  took the journal read over the `rev-list` twins and
  `783666b7:factory/selftest.sh:23586` "busy_guard_refuses_a_live_tree" the leg over its definition — the
  definition line at
  `factory/selftest.sh:24526` "busy_guard_refuses_a_live_tree() {" carrying the same token as the
  gate's other printed home, so the seat went to the call line the entry's own wording named.
  `NEXT.md` re-headed first (101 lines, `check-next-md` one heading),
  which moved the hazard pair to `088826b3:NEXT.md:720` "quoted from it must name its clock. And the row about #425 says"
  and `088826b3:NEXT.md:723` "RED on its own shell." — the log's 45 citations re-aimed onto those after,
  and the fragments still answer on FOUR rows (#440 unowed). `python3 scripts/check-decisions.py`
  reads rc 0 over 409 entries and 1326 citations, `POINTER_DEBT` held at 583 — it did not move, so
  no anchor was dropped to buy the green.
- Follow-up: one, named and not opened. The head edit BEFORE the re-aim is now load-bearing and
  lives only in this entry and the constraint row this merge wrote into the hand-off: round 3
  nearly shipped the reverse order, which would have aimed 45 citations at pre-head line numbers.
  #428's census leg, when it lands, should refuse a re-aim taken while the hand-off file is
  dirty-against-itself.
- Checkpoint: b944cda17fd70a9304b6eb8a23e16f41dc0a7ac0

## H-0340 · The journal cannot witness an activation before its own first line, so what makes "who is writing to this tree right now" answerable the instant it is asked: a claim file minted at activation with a self-imposed expiry, a kernel flock for the tick's life, or a wider journal read?

- Question: #421, measured 16 Nov: a second unit was dispatched into `wt/issue-341`
  2m16s before a session started a merge in the same resolution -- 8m05s of two
  writers on one index -- and the busy guard did nothing wrong: it was asked at
  15:31:50 about a dispatch whose `TICK-START` was written at 15:31:50, BY that
  same dispatch, and the second writer (a session merging outside the harness)
  was never going to ask a journal at all. `factory_worktree_busy` answers "did a
  dispatch claim this tree and never release it"; nothing answered "does anything
  hold this tree THIS SECOND". What instant guard closes that, is answerable by a
  writer the harness does not run, and cannot outlive its owner as a permanent
  lock?
- Options: a kernel `flock` held for the tick's life (the OS releases it at death,
  so no expiry arithmetic) | a claim file under `$FACTORY_RUN/claim/` minted after
  the content verdict and before the first write, read by every later arrival,
  carrying a deadline the minting activation set for itself | widen the journal
  read to pre-activation lines so `factory_worktree_busy` can see intentions
  before `TICK-START`
- Chose: a claim file under `$FACTORY_RUN/claim/` minted after
  the content verdict and before the first write, read by every later arrival,
  carrying a deadline the minting activation set for itself
- Why: the third option is refuted by the measurement itself -- the collision is
  inside one second of the journal's own first line, and a session writes no
  `TICK-START` ever, so no widening of a journal read can witness either half.
  `flock` loses three ways, and every loss is the ticket's own ask. (1) It only
  exists between cooperating processes: the 16 Nov second writer is a session,
  and `flock -n` from a process that never took the lock names nothing -- the
  ticket asks the refusal to be journalled *in words* naming the holder, its pid
  and when it must be gone, and a file whose content every reader parses is the
  shape that can say that; the same file is why a session can also MINT its own
  claim (the helper is a verb, not a side effect of dispatch). (2) A lock dies
  with its fd, but the fd lives in the process that bash started: a tick that
  survives via `setsid`/reparenting keeps locks no journal can attribute, and a
  tree-repair path that removes files silently breaks locks -- this harness
  quarantines trees (#326) and must never fight a lock it cannot see. (3) The
  kernel releases at death, yes -- which is the dangerous direction, not the
  safe one: the cgroup start deadline fires TERM and the lock clears
  *before* the teardown quarantine has finished moving the tree's work to the
  stash and the mirror; the release point must be the activation's last touch of
  the tree (after quarantine, after inventory), not the kernel's idea of when
  the process ended. The deadline is why the file is safe to sweep: it is the
  minting activation's own bound on its own life -- ceiling plus grace
  (`FACTORY_TICK_TIMEOUT + FACTORY_CLAIM_SLACK`), bounded by the tick's own
  `timeout(1)` ceiling and the cgroup belt `TimeoutStartSec` -- so a reader past the deadline holds proof nobody can still
  be working there, which is exactly the licence the sweep needs and exactly
  what a pid could never give (a dead pid gets reused; a deadline does not).
  Identity is judged before matching inside the read -- a member whose fields
  cannot be parsed could BE this tree's claim, so it answers `unknown`, and
  `unknown` refuses: the same polarity the busy guard learned from #232, because
  a guard whose read failed answering free is the incident all over again.
- Checkpoint: a5ba03be90faf7396a5d00b40158dac90ebd068f
- Effect: `factory/common.sh` gains the family `factory_claim_dir|norm|file|write|held|tree_claim_check|release|release_active`
  and the knob `FACTORY_CLAIM_SLACK` (default 60); `factory_claim_held` answers
  0 held / 1 free / 2 unknown / 3 expired-and-swept. `factory/factory.sh` asks
  the guard on both dispatch paths -- the tick between the content verdict and
  `TICK-START` (refusal: `TREE-HELD` + `NOT-STARTED`, budget unchanged) and the
  inline conflict merge before `git merge` (refusal: `TREE-HELD` +
  `CONFLICT-DEFERRED`, no model run queued) -- mints on both, releases at the
  activation's teardown and inside the death traps. The claim's sweep safety
  rests on two ceilings that exist -- the tick's `timeout(1)` kill window and
  the unit's `TimeoutStartSec` belt -- neither of which this Effect originally
  named correctly: an earlier shape of these lines claimed `install-timer.sh`'s
  `RuntimeMaxSec` arithmetic "now reads the slack", and no such change was
  ever made or needed (`H-0341` re-states it with the measurement, and two
  legs pin the arithmetic). Journal vocabulary added:
  `TREE-CLAIM`, `TREE-HELD`, `TREE-CLAIM-EXPIRED`, `TREE-CLAIM-FOREIGN`,
  `TREE-CLAIM-FAILED`. `AGENTS.md` gains the writer-side rule at the end of its
  Worktrees section: any session, person, or tool writing into a harness tree
  checks the claim, mints `human:<name>` before the first write, and releases as
  its last act there. The suite gains the unit family (held/free/unknown/expired
  polarities, foreign-release, five-field mint, pinned deadline arithmetic, the
  directory-as-file shape) plus four supervisor boxes -- tick-held, tick
  mint+release, tick expiry sweep, conflict-held -- each with the mutant control
  that reproduces the 16 Nov collision (`return 5`/`return 2` stood down: the
  journal reads `TREE-HELD` and the writer runs anyway). <leg delta after the
  post-merge suite run>
- What lost, as measured: a claim refuses only writers that ask -- it stops both
  harness paths and any session using the shipped verbs, not a raw `git` in an
  unclaimed cwd; the collision window becomes the deadline grace
  (`FACTORY_TICK_TIMEOUT + FACTORY_CLAIM_SLACK` after a SIGKILL) instead of
  zero, traded deliberately against a permanent lock; there is no self-exclusion
  -- the unit that holds a live claim is refused by it too (pinned by a leg), so
  a same-unit double dispatch loses one retry past the deadline rather than
  trusting a pid it cannot prove; and a mint that fails dispatches UNCLAIMED
  with `TREE-CLAIM-FAILED` in words -- the pre-#421 posture, said out loud,
  because refusing every dispatch whose tempdir broke would hand #421's fix the
  power to halt the queue.

## H-0341 · The claim family's prose leaned on a `RuntimeMaxSec` the installer never wrote and the live unit does not have: restate the sweep's safety on the two ceilings that actually exist, or write the missing one · issue #421

- Question: `H-0340`'s Effect says `install-timer.sh`'s `RuntimeMaxSec` arithmetic
  "now reads the slack so the deadline can never expire while the cgroup can still be
  alive", and its Why bounds the deadline "against the shipped `RuntimeMaxSec`" -- but
  `git grep -c RuntimeMaxSec origin/main -- factory/install-timer.sh` answers rc 1
  (zero rows, measured 20 Nov on `a3681a6`), the file this branch ships has no such
  line either, and the live unit reads `TimeoutStartSec=5460` and `TimeoutStopSec=60`
  with no `RuntimeMaxSec` anywhere in the rendered `[Service]` block. The kill a tick
  actually takes is `timeout(1)`'s -- `783666b7:factory/factory.sh:1544` "timeout --signal=TERM --kill-after="
  -- and the cgroup's outer belt is the start deadline derived at
  `factory/install-timer.sh:153` "STOP=$((FACTORY_BUDGET + 60))", 5460 s on this
  machine. Which statement does the claim sweep's licence rest on once the invented
  ceiling is taken away, and what keeps the restated one from drifting?
- Options: restate the prose on the two ceilings that exist and pin each with a leg
  and a control of its own | change `install-timer.sh` to render a `RuntimeMaxSec`
  line the unit has never needed | leave the prose unamended and let every later
  reader re-derive the arithmetic from scratch
- Chose: restate the prose on the two ceilings that exist and pin each with a leg
  and a control of its own
- Why: the second option builds a deadline to justify a sentence about a deadline --
  `TimeoutStartSec` already bounds the whole cgroup, and tightening it toward the
  tick's 2760 s would put the belt INSIDE the budget the pass is allowed to use,
  killing live ticks mid-commit, the exact defect `#246` and `H-0292` retired. The
  third leaves a reader to discover, as this unit did, that a quoted constant in the
  log names no line in the tree. The measurement: the claim's deadline is minted at
  `factory/common.sh:2001` "deadline=$((now + FACTORY_TICK_TIMEOUT + FACTORY_CLAIM_SLACK))"
  with `factory/common.sh:234` "FACTORY_CLAIM_SLACK=${FACTORY_CLAIM_SLACK:-60}", while
  the tick's own kill window is `FACTORY_TICK_TIMEOUT` to TERM plus
  `FACTORY_TICK_KILL_AFTER` (default 60) to SIGKILL -- so the sweep is licensed exactly
  when the deadline passes, and it is SAFE exactly because `FACTORY_CLAIM_SLACK >=
  FACTORY_TICK_KILL_AFTER` puts that moment no earlier than the last way the writer can
  still be alive; the equality of the two defaults is load-bearing, and a knob that
  cuts the slack below the grace makes the guard declare a tree free over a tick
  systemd is still trying to stop. Above that window sits the real cgroup belt,
  5460 s > 2760 s, which is why the belt never reopens a swept claim: it fires after
  every death `timeout(1)` can deliver. Two legs pin the two inequalities --
  `factory/selftest.sh:30132` "claim_slack_covers_kill_grace() {" and
  `factory/selftest.sh:30155` "claim_belt_clears_tick_ceiling() {" -- reading shipped
  defaults and the rendered unit, never a literal, each with the control that plants
  one knob (slack 30 under grace 60; a belt rendered 3600 s below the budget) and must
  turn exactly its leg. The prose this corrects: the Effect sentence above, the Why
  line `H-0340` bounds the deadline by, the two comments in the claim family of the
  suite, the docs sentence that called the invented ceiling "the shipped" one, and the
  `common.sh` header comment. What this entry does NOT touch: `H-0329`'s title and
  question and the #418 fixture comment carry the same misnomer for the 16 Nov
  activation, but that activation's own journal row -- transcribed verbatim into that
  fixture -- says `start operation timed out. Terminating.`, which is the start
  deadline, and those records are #418's, merged on its own ref; a supervisor that
  wants the name gone there should dispatch it with the fixture as the subject.
- Checkpoint: ac4ea69edcfcef7e74e4bb1cefb198061fd40cb4
- Effect: five prose corrections, all line-count-neutral -- the docs claim-section
  passage included, which now states the deadline against `timeout(1)` and
  `TimeoutStartSec` with this entry named, and moves no pointer under it;
  `H-0340`'s Effect loses its false installer claim and says the
  claim plainly was wrong, pointing here. The suite grows four legs and three helpers
  at `factory/selftest.sh:30132` "claim_slack_covers_kill_grace() {",
  `factory/selftest.sh:30155` "claim_belt_clears_tick_ceiling() {" and the control
  wrapper `factory/selftest.sh:30181` "claim_control_refused() {", plus the re-armed
  generator render the belt legs read. Live unit read back after these lines were
  written: `TimeoutStartSec=5460`, `TimeoutStopSec=60`, no `RuntimeMaxSec` row; the
  probe box rendered 5460 shipped and 1800 under the planted STOP, and the four legs
  answered ok against both. `make verify` is quoted with its exit status in the
  pull-request body from the run that ships these bytes, never here.
- What lost, as measured: five commits become seven on a branch that already shipped
  the prose being corrected, and the log grows an entry to say a sentence was wrong
  rather than silently editing the sentence -- the trade `DECISIONS.md` exists to make;
  the slack leg pins the DEFAULTS, so an operator who exports `FACTORY_CLAIM_SLACK=10`
  still walks past both inequalities at runtime -- the belt legs read the rendered
  unit, which does take live env, but nothing in the tree refuses a hostile knob pair,
  same standing exposure as every other knob here; and the equality slack==grace==60
  is pinned as `>=`, so a future that raises the grace alone fails the leg loudly
  rather than sweeping silently -- the loudness is the purchase, and it costs whoever
  raises the grace a knob edit in the same commit.

## H-0342 · An idle check aimed at the wrong systemd manager answered `inactive`/`dead` at exit 0 while a pass stood `activating`: the new guard reads `LoadState` first and refuses to call `not-found` idle, and no single signal may answer the question alone

- Question: what may an idle check of the factory unit answer when the properties it reads came
  from a manager that has never loaded the unit -- and which signals are allowed to say `idle`?
  Measured 16 Nov at 11:14:56Z, inside an activation with `MainPID=3224807` and a live `git fetch`
  child: `systemctl show parental-lockout-factory.service -p ActiveState -p SubState` against the
  SYSTEM manager returned `ActiveState=inactive SubState=dead` at exit 0, while `systemctl --user`
  on the same unit returned `LoadState=loaded`, `ActiveState=activating`, `SubState=start`. The
  lying pair is the precondition this page's recipes act on -- fast-forward `main`, edit
  `factory/*.sh`, remove a worktree -- and the unit lives only in the user manager
  (`FragmentPath=` under `~/.config/systemd/user/`).
- Options: **(a)** document the `--user` scope as convention and leave the property read thin --
  cheapest, and it leaves the lie available to whoever types the obvious command, which is the
  command the failing shape *is* | **(b)** a guard function that reads `LoadState` before any
  verdict, refuses `not-found`, `masked` and `failed` as `unknown` at rc 2 (never 0), and grants
  `idle` only when three signals agree: the user manager's keyed properties, a non-blocking
  `flock` on the run lock, and a pass-shaped process-table entry -- with the journal deliberately
  excluded because #380 measured that a lock-refused start exits 7 with a stderr sentence and no
  journal line, so `END rc=` with nothing after it can sit beside an armed queue and a missing
  `END` beside a pass that only failed to speak | **(c)** option (b) and additionally route the
  `--status` readout's `live:` half through the same refusal.
- Chose: **(b)** a guard function that reads `LoadState` before any verdict, refuses `not-found`,
  `masked` and `failed` as `unknown` at rc 2 (never 0), and grants `idle` only when three signals
  agree: the user manager's keyed properties, a non-blocking `flock` on the run lock, and a
  pass-shaped process-table entry -- with the journal deliberately excluded because #380 measured
  that a lock-refused start exits 7 with a stderr sentence and no journal line, so `END rc=` with
  nothing after it can sit beside an armed queue and a missing `END` beside a pass that only
  failed to speak
- Why: each signal misses what another sees, and the measured failure is invisible to any one of
  them. The unit properties lie through the wrong manager (the receipt above) and see nothing of a
  hand-started `bash factory/factory.sh` where no unit is installed; the lock cannot be answered
  by the wrong manager because it is path-shaped, but it arms only after the self-report hoist
  runs (H-0191), so the forked-but-unlocked activation window is invisible to it; the process
  table sees that window, and a runner-shaped argv0 is what keeps a `tail -f factory/factory.sh`
  -- a person reading the file -- from being called a pass. `LoadState` is what `ActiveState`
  cannot be asked to mean: four of the five properties the `live:` readout already prints are
  identical for a healthy idle unit and a unit the manager never loaded.
- What each cost: (a) bought one paragraph and lost the whole defect class -- the ticket exists
  because a careful person typed the documented-obvious command; (c) was refused because `live:`
  is a display, not a check: the two-field hold reading (H-0118: `MainPID=0` beside
  `TasksCurrent=10`) needs properties the guard summarizes away, and a display that can print a
  verdict is a check a human will be tempted not to make, so the display keeps its fields and the
  check gets its own verb. The guard as shipped costs one more call sites discipline: an `idle`
  line is not a lock -- the timer can arm a new activation the instant after it prints, so a
  mutation of trunk still owes `factory_tree_claim_check` and a worktree still owes
  `factory_worktree_busy` -- and the property signal reads the local user manager only, so an
  idle answer says nothing about another host's installed service.
- Effect: `factory_unit_idle` ships at the foot of `factory/common.sh`; `docs/factory.md` carries
  the receipts block and the closing section, and the stop-the-timer recipe bullet that printed the
  old bare-property command now names the guard -- rewritten line-count-neutrally, because the
  file carries the cited range `949-977` and pointers at `928` and `958` that a shifted line
  would move; eleven legs pin it in `factory/selftest.sh`'s closing family -- the measured
  not-found shape refused rather than idled, its control (the identical `inactive`/`dead` pair
  under `LoadState=loaded` reads idle, so what separates the two legs is exactly the property a
  wrong manager cannot produce), a held lock outranking a dead-looking unit, a real
  `#!/usr/bin/env bash` pass process seen in procfs while the lock still reads free, its negative
  control (a live `tail -f` of the same path is a reader, not a pass), an unreachable bus and a
  `failed` unit and an unusable `pgrep` each landing `unknown`, and the missing-run-directory arm
  proved not to mkdir what it only reads. Every canned reply is written in reverse ask order,
  because `systemctl show` answers in its own order and a parser indexing lines must fail here
  rather than on a stranger's box. The journal mirror #380 measured stays open on its own terms;
  this entry closes no verb the ticket does not finish.
- Follow-up: the ticket's shape-guard leg (#423's "a wrong scope must be refused rather than
  reported idle") is pinned for the unit named by `factory_service_unit` through stubbed replies;
  nobody has yet run the guard against a second real manager on a box where both managers answer
  live -- this unit's session harness refused every `systemctl` invocation (`Permission denied:
  shell`), so the 16 Nov receipts on the ticket are the live evidence and the suite's stubs are
  the repeatable one. Say which is quoted whenever the shape is claimed.
- Checkpoint: 444ab00

## H-0343 · The post-merge close check reads REST and compares GraphQL, so all seven measured merges graded `CLOSE-CHECK-UNKNOWN` and no verdict arm ever printed: normalise once at the read boundary, or lowercase the four comparisons? · issue #424

- Question: `factory_close_read` is a REST read and REST answers `state` in lowercase --
  the helper's own comment said so from the first commit that shipped it,
  `factory/factory.sh:1064` "REST `state` a pull request carries is `closed`. The raw REST read" --
  yet the first-pass comparisons were written against GraphQL casing, and the
  suite planted its payloads in that same wrong casing, so every leg passed and
  nothing live could match. `#424` measured seven merge journal lines reading
  verbatim `CLOSE-CHECK-UNKNOWN pr:407 issue:345 read back state=closed, which
  is neither answer` (and the same shape for pr:395, 398, 400, 403, 408, 411)
  while `CLOSE-OPEN`, `CLOSE-LATE`, `CLOSE-UNTIMED` and `CLOSE-SETTLED` sat at
  zero rows across every journal on this box. Where does the casing get
  reconciled so a fifth consumer cannot reintroduce the split?
- Options: normalise once inside `factory_close_read` with `ascii_upcase` and re-plant the close-verb fixtures in the casing the API actually sends, sharpening two legs to refuse `CLOSE-CHECK-UNKNOWN` | leave the helper alone and lowercase the four `[ "$state" = ... ]` comparisons at the call sites | re-plant nothing and let UNKNOWN stay the only live answer
- Chose: normalise once inside `factory_close_read` with `ascii_upcase` and re-plant the close-verb fixtures in the casing the API actually sends, sharpening two legs to refuse `CLOSE-CHECK-UNKNOWN`
- Why: the third option is the defect restated. The second fixes today's four
  sites and leaves the contract -- which boundary answers which casing -- unwritten
  for the next one, and this branch found a second instance of exactly that kind
  within sixty lines of the first (`H-0344` decides it); the arm vocabulary this
  file journals is uppercase (`CLOSE-OPEN`, `CLOSE-LATE`), so a helper that hands
  out what the vocabulary says costs every later reader zero mapping, and
  `factory/factory.sh:1077` "normalise once at the boundary" puts the repair where
  a consumer cannot be written wrong. The fixtures are the load-bearing half:
  `factory/selftest.sh:23925` "States carry REST's lowercase" records the
  byte shape the live read returns, so each re-planted leg is now the control
  `#424` says was never possible -- planted lowercase `closed` inside the window
  grades silent, and through the re-probe
  `factory/selftest.sh:24079` "CLOSE-SETTLED pr:85 issue:10" must print while
  `factory/factory.sh:1168` "state=$state, which is neither answer" must not. The red control
  was run before the repair, outside the tree: the shipped bytes over the
  journal's own plant (`{"state":"closed","closed_at":"2026-11-16T13:42:57Z"}`,
  merged_at the same second) printed the UNKNOWN line; after, the same plant
  prints nothing, a +22623 s plant prints `CLOSE-LATE`, and an open plant
  prints `CLOSE-OPEN` past the re-probe -- three arms that had never been
  observable, made observable by the same one-line change.
- Checkpoint: bef74030db5743566000412217b03a700cc442ab
- Effect: `factory/factory.sh` line 790 upcases the state at the boundary and
  line 779 now records that the payload was later proved live rather than
  claiming "not by a live read"; sixteen close-verb plants in
  `factory/selftest.sh` carry lowercase `open`/`closed` (the `issues_95`/`issues_96`
  `MERGED` plants stay -- they are the neither-answer anomaly by design, and the
  `cdec` family's uppercase plants stay too, because those stand in for
  `gh issue view`, whose GraphQL projection genuinely answers `CLOSED`); the
  CLOSE-OPEN and re-probe-SETTLED legs each gained a not-UNKNOWN clause. Both
  files are line-count-neutral (2416 and 28662 before and after), so no decision
  pointer moved.
- What lost, as measured: the suite can no longer show what a GraphQL-cased
  payload does to the helper, because no close-verb leg plants uppercase any
  more -- `ascii_upcase` accepts both casings, but only the live one is pinned;
  and the journal grows verdict lines that were previously unreachable by
  construction (`CLOSE-OPEN` notes land on tickets for the first time), which
  `#334`'s size discipline accepts because each such line is a finding, the
  healthy path staying silent. `POINTER_DEBT` is quoted from the gate in the
  pull-request body, not here -- prose is never re-run.

## H-0344 · The merge verdict's second signal compares a REST read against `MERGED`, a value the REST `pulls/.state` field has never answered: drop the dead belt, re-aim it at `merged_at`, or lowercase it to `closed`? · issue #424

- Question: `H-0343` normalised the close check's state at its boundary, and this
  file carries the same mistake sixty lines earlier: as read on 20 Nov the belt
  was `[ "$merged" != "true" ] && [ "$state_now" != "MERGED" ]`, where
  `state_now` is `api_get "pulls/$pr" '.state'` -- and REST answers `open` or
  `closed` for a pull request, never `MERGED`; that is the same fact
  `factory/factory.sh:1064` "REST `state` a pull request carries is `closed`. The raw REST read"
  records, and `#424`'s blast radius item 4 names it a belt that is always true.
  Every MERGED journal line on this box prints `merged_field=true` and
  `MERGE-FAILED` appears nowhere in `supervisor.log`, so no merge was ever
  graded by the dead clause and none ever will be. What should the second
  signal become -- or should there be one at all?
- Options: drop the dead clause and keep `state_now` as the diagnostic the MERGE-FAILED line prints | re-aim the belt at a second read of `merged_at` | lowercase the comparison to `closed`
- Chose: drop the dead clause and keep `state_now` as the diagnostic the MERGE-FAILED line prints
- Why: lowercasing to `closed` trades a dead belt for a wrong one: a pull
  closed WITHOUT merging is exactly the failure the arm exists to print, and
  `state=closed, merged=false` would silence it. Re-aiming at `merged_at` looks
  like the honest second signal but inverts the failure mode: `api_get` hands
  back its default, the non-empty string `UNKNOWN`, whenever the read itself
  fails, so a pull whose merge state cannot be read at all would pass the belt
  silently -- a phantom success of the `#1180` shape, and the tie-break that
  refuses rather than proceeds on a missing input selects against it. Dropping
  the clause changes no measured behaviour (the clause never fired) and keeps
  `if [ "$merged" != "true" ]; then` refusing on `merged=unknown`, while the
  journal line still prints `state=$state_now`, which tells a reader whether the
  pull they failed to merge is still `open` or was closed under them.
- Checkpoint: 25b00661a1b5a56ee451a112ae4035b917e6acd1
- Effect: one line, `factory/factory.sh:900` "state_now below is diagnostic only", line-count-neutral; the
  MERGE-FAILED arm, its log text, and the `MERGED` arms are untouched. A
  genuinely working second signal -- retrying `.merged` once before refusing --
  is NOT delivered here and is not claimed; this entry only stops the arm from
  pretending it has one.
- What lost, as measured: the nominal protection against a false `MERGE-FAILED`
  when a merge landed but `.merged` misreads is gone -- it never existed, since
  the value compared could not occur, and the exposure (a skipped ledger clear
  and worktree removal, the `#221` shape) predates this change unchanged; the
  second-option belt, had it been taken, would have bought that same protection
  with a silent-success door, and this entry is the record of paying the known
  exposure instead.

## H-0345 · Four pushes to one branch queued four ~12-minute CI passes and GitHub cancels nothing on its own: a per-pull-request concurrency group replaces the run nobody will read, or a cheaper group that also cancels trunk

- Question: what bounds the volume of CI runs on a branch that takes four base syncs, when the
  trigger itself must stay unfiltered? Measured on PR #401 on 2026-11-16: four pushes to
  `issue-334` started four runs of ~12 min over four legs, none cancelled anything, and three of
  them were still running heads no reviewer could ever be shown at 15:09Z, when all three were
  cancelled by hand. There is no repository or organisation setting that does this, so the only
  lever is the `concurrency:` key this workflow file did not have.
- Options: **(a)** `concurrency:` grouped per pull request with `cancel-in-progress` true only for a
  `pull_request` event -- group `ci-<PR number>`, and `ci-<run_id>` for anything that has no PR
  number | **(b)** group on `github.ref` and let `cancel-in-progress: true` stand unconditionally --
  one line shorter to read | **(c)** a group with no `cancel-in-progress`, which queues a superseded
  run instead of stopping it | **(d)** no group, and cut the volume at the trigger with
  `on.pull_request.types` so a push-triggered event that carries no new head starts nothing |
  **(e)** option (a) and additionally a never-cancelling group on `release.yml`, so two tags cannot
  publish at once.
- Chose: **(a)** `concurrency:` grouped per pull request with `cancel-in-progress` true only for a
  `pull_request` event -- group `ci-<PR number>`, and `ci-<run_id>` for anything that has no PR
  number
- Why: tie-break 3 decides the shape of the key. An event the expression cannot read as a pull
  request must not end up inside another run's group, so the fallback is `run_id` -- a group of one,
  which fails toward *not cancelling* -- and that is the same direction the unfiltered
  `pull_request:` trigger below it was chosen for: a volume optimization never gets to decide that a
  check did not run. Keying by PR number is also what keeps stacked PRs apart, which is the property
  #85 bought with that comment, and the cancellation cannot erase a completed run: a stopped run is
  an in-flight run of a head that no longer exists, and the review that would have read it was
  already spent by the push that superseded it. Tie-break 6: `concurrency` is GitHub's own spelling
  of this and no other mechanism in this repository (not `factory.sh`, not the supervisor) can reach
  a queued runner.
- What each cost: (b) is the cheapest to write and puts `main`'s own run inside the group -- a trunk
  verdict is what the supervisor merges against and what the next dispatch reads, so that saving
  comes out of the one consumer that cannot afford a missing verdict. (c) buys a queue label and
  nothing else: the four runs of 2026-11-16 finish green on dead SHAs exactly as they did, which is
  the placebo the ticket's null variant exists to catch. (d) aimed at the wrong axis -- all four of
  those runs were `synchronize` events, so filtering event types cancels none of them, and it
  reopens the trigger whose comment is the record of what narrowing it cost. (e) serializes
  publishing to solve a race nobody measured, against a workflow whose only input is a tag; #426
  names publishing as the thing not to disturb and `release.yml` still carries no key. What (a)
  itself costs, stated because it is not free: a superseded head now shows `cancelled` where it used
  to show a green nobody could use; cancellation is cooperative, so the runner is not released
  instantly and the saving is bounded by the gap between pushes rather than by the run's length; and
  nobody has totalled the runner-minutes saved -- #426's own blast-radius paragraph says nothing
  reports them, and this entry does not invent the number.
- Effect: `concurrency:` ships under `name:` -- `2adea1ba:.github/workflows/ci.yml:18-20` "group: ci-${{ github.event.pull_request.number || github.run_id }}" is the key line, with `cancel-in-progress`
  true only for a `pull_request` event on the row below it, so a push to `main` and a
  `workflow_dispatch`ed debug run each land in a group of one and no later PR push stops them.
  `release.yml` is untouched. The 19 lines the block inserts moved four rows in this log that aim
  into that file and all four were re-aimed in the same commit -- H-0054's job range and its
  `.opencode/` comment line, H-0266's pinned-shellcheck line, H-0267's pinned-tz step -- each
  destination opened on the shipped bytes before its digit was written, and the census the gate
  prints still reads 583 owing an anchor with 0 refused, which this round neither raised nor paid
  down.
- Follow-up: the positive result is one `cancelled` row on a branch whose head carries the block,
  from two pushes inside a single run's duration; the receipts belong in the pull body, and the
  null reading has to stay on the table -- `b8b36f2` ("this pull request scheduled no run, so this
  commit exists to fire the event that does") is this repository's own record that an event can
  schedule nothing, so an absent run says nothing about the tree and is not a failed group either.
  Unmeasured here and owed to whoever next cares: how many runner-minutes a cancellation actually
  returns on this workflow, which depends on where in the fetch-heavy leg the stop lands. The two
  volume sources beside this one -- #425, where a tick that cannot read a green local verdict pushes
  and re-pushes -- keep their own tickets and are not closed by this key.
- Checkpoint: bf5c6cb
## H-0346 · The first base sync of `issue-424`: trunk moved four commits and both append tails collided again — eighteen digit-drift rows aimed each parent's own coordinates at the carried hazard pair, and the tail junction had to seat trunk's `H-0342` under this branch's `H-0343`/`H-0344`; where do the thirty-six tokens land once the re-headed file ships? · issue #424

- Question: what resolves a collision whose eighteen body rows are the SAME sentence holding
  each parent's `NEXT.md` coordinates, when the resolution itself re-shapes the file those
  coordinates point into — our head stays on top, trunk's head is demoted to a `## Record —`
  below it, and every line under the seam moves twice: `+51` by the demoted block, `-1` by this
  unit's head rewrite? Ours reads `536/539`, trunk reads `540/543`; the merged shape is neither.
- Options: take either parent's digits | re-aim by the shipped gate's own anchor refusals on the
  merged bytes, landing on the topmost Record copy | splice one side's whole log or whole head
  | rebase or force-push
- Chose: re-aim by the shipped gate's own anchor refusals on the merged bytes, landing on the topmost Record copy
- Why: either parent's digits are a prophecy about a tree that will not ship: `536/539` was true
  of this branch's pre-merge head, `540/543` of trunk's, and the merged stack moved again under
  both. The gate reads the tree, so its refusals — not arithmetic — named the landing, twice:
  the first pass aimed `587/590` from the splice alone, and this unit's own head edit (item 1
  re-headed 4 rows to 3, disclosed in `Effect:`) moved the pair once more until the refusals
  printed `586/589`, the newest Record copy by position — rows `088826b3:NEXT.md:723` "RED on its own shell." and
  `088826b3:NEXT.md:720` "quoted from it must name its clock". Taking one side's
  whole log deletes entries the other parent paid for; rebase and force-push are not moves a
  unit has here, and this repository cannot survive them (squash and rebase merge are both off,
  so every merge is permanent history). Tie-break 4 (fewest files): the splice cuts only the two
  collided files; tie-break 6: the two-blob union is the convention `H-0334`, `H-0337`, `H-0338`
  and `H-0339` all used for this family.
- Checkpoint: 1a0bee61a75cd7368b995f8d87c418965bc1b456
- Effect: measured on the bytes this entry ships. `factory/DECISIONS.md` 18052 lines after
  this entry lands (18003 before), junction
  unioned ascending (`H-0342` seated before `H-0343`/`H-0344` by heading, not by alignment);
  digit-folded both-parents multiset census: ours 17075 non-blank rows 0 absent, trunk 17051 0
  absent. `NEXT.md` 4501 lines: trunk 3953 misses exactly one row, the
  `# NEXT — issue-423` head line whose demotion to `## Record —` IS this resolution's named
  rewrite; ours 3948 misses exactly five — the superseded `State at push:` row and the four
  owed-item-1 rows this merge re-headed to three, a rewrite this entry signs, not a deletion. The auto-merged files were censused too, because git's silence is not a verdict:
  `docs/factory.md` misses 5 rows against ours — base-shape lines this branch never touched
  since the merge-base, replaced by trunk's guard-named recipe rewrite — and `factory/selftest.sh`
  misses 21 rows against trunk — exactly the uppercase close-verb plants this branch rewrote
  21-for-21 in `H-0343`; `factory/common.sh` 0/0. Thirty-six tokens re-aimed to rows
  `088826b3:NEXT.md:723` "RED on its own shell." and `088826b3:NEXT.md:720` "quoted from it must name its clock";
  `python3 scripts/check-decisions.py` rc 0, 415 entries, 583 debt unmoved, 0 refused;
  `bash scripts/check-next-md.sh` OK; `bash -n` clean on all three harness scripts; the
  `make verify` verdict is quoted in the pull-request body, never here (#1180).
- What lost, as measured: nothing from either parent's log rows. Retired: trunk's `540/543`
  digits (true only of a shape this merge does not ship) and this branch's `536/539` likewise.
  Disclosed slips: the head rewrite was first written 3 rows to 5, which moved the pair by two
  and earned 36 fresh refusals before the re-aim — the census and gate caught it, no shipped
  row lost. The census caught this entry's own first `Effect:` draft too — an `ours 0 absent`
  stale against the head rewrite that caused the move — amended into the shipped text before
  the push. Disclosed further: this push spends the `APPROVED` read taken at `45011c5` — the #269/`H-0010` class —
  and nobody has been re-asked: the ask is the supervisor's poke, not this unit's.

## H-0347 · DECISION-ID-UNEARNED judges only what the tick could have done

- Question: when a heading is new against trunk and carries no journalled allocation, what may the
  end-of-tick pass say about it, given that for entries older than the journalling itself the journal
  cannot hold an allocation line whether or not the allocator ran?
- Options: baseline the pre-feature set once as its own journal event enumerating every heading
  new-against-trunk at the journalling's own commit (`148a7e8`, 15 Nov 08:18) — the ticket's
  spelling; costs: a per-id arrival judgement built on `git log -S'## <id>'`, which #427 measured
  answers nothing for `H-0219` that `64c6580` plainly contains, so a 400-row baseline would rest on
  a pickaxe already proven blind to merge-introduced content | judge only what the tick could have
  done: inventory the tree's headings at `TICK-START`, carry option 3's two words, and report
  UNEARNED only for ids that appear during the tick; costs: one file per unit under the run
  directory, and the pass goes silent about ids no tick introduced | one read, two words
  (UNEARNED / UNJOURNALABLE), no snapshot; costs: choosing the word still needs an age or a
  pickaxe, i.e. option 1's archaeology by another name | change nothing and let operators learn to
  ignore the line; costs: #345's signal, bought with the `D-0058` collision, dies of noise — five
  lines on the first tick that ran it, seventeen more queued on eight of nine open branches
- Chose: judge only what the tick could have done: inventory the tree's headings at `TICK-START`,
  carry option 3's two words, and report UNEARNED only for ids that appear during the tick; costs:
  one file per unit under the run directory, and the pass goes silent about ids no tick introduced
- Why: the chosen shape, in mechanics: `factory_decision_provenance_snapshot` writes the heading
  inventory at `TICK-START` and journals `DECISION-ID-BASELINE n=…`; the end-of-tick pass splits the
  new-against-trunk set into headings the branch already carried — one counted
  `DECISION-ID-UNJOURNALABLE n … ids=…` line per unit per log, deduped under its own ledger key — and
  ids the unit itself introduced, which keep the `DECISION-ID-UNEARNED` line with
  `baseline=tick-start|none` on it. Tie-break 3 decides it — the pass refuses rather than proceeds
  on a missing input, because the
  failure being fixed was precisely an absent read being read as a verdict: an empty earned-set was
  answering "nobody earned these" when it could only mean "nothing could have". Every id is then
  judged exactly once, at the end of the tick that introduced it, which is the only instant its
  allocation can be in the journal; a tick killed before its own end-of-tick read is covered by the
  allocator's `PENDING` line, not here, and the entry says so rather than pretending otherwise.
  Keeping both words is what makes the exemption auditable instead of a silent branch in the loop,
  and keeping the backlog off `unearned-reported` is what stops seventeen inherited ids spending each
  real claim's single report. Tie-break 4: two harness files plus the legs, no new knob, nothing
  outside `factory/` touched. Tie-break 6: the ledger stays one line per fact and the list goes in a
  file, following the claim directory's precedent under the run directory.
- Checkpoint: 416388edc3fc4f6ef354f8fdc05b476f15c0545a
- Effect: measured on the bytes this entry ships. Three new legs — `inherited is not unearned` (the
  control #427 asked for: a heading committed before the tick began must NOT read UNEARNED, beside the
  mid-tick id that must), `each word dedupes alone`, and the baseline event assertion inside the
  first; the six pre-#427 legs in the same section were left untouched on purpose, because with no
  baseline file they are the only thing that exercises the `baseline=none` arm. `bash -n` clean on
  `factory/common.sh`, `factory/factory.sh` and `factory/selftest.sh`;
  `python3 scripts/check-decisions.py` and `bash scripts/check-next-md.sh` verdicts, and the
  `make verify` verdict, are quoted in the pull-request body, never here (#1180).
- Review repair, measured 20 Nov before being written: the first push's body and `NEXT.md` claimed
  the refused citations were "PRE-EXISTING on trunk" — the reviewer's control and my own re-run
  agree the base `401dbdc` answers `check-decisions.py` rc 0 with 0 refused, so all 250 refusals at
  that head were this branch's insertions. The selftest drift was reshaped away (stray blank line
  at 18409 removed, tally comment re-seated below the new legs, diff vs trunk one tail hunk), and
  the remaining rows were re-aimed by the shipped gate's own refusals. Shellcheck's two findings
  were both branch-introduced; SC2100 anchored on the bare `baseline=tick-start` assignment —
  shellcheck reads the dash as subtraction, and an `if` wrapper does NOT dodge it (measured on
  0.10.0: still reported inside `if`; the quoted value is what silenced it). The snapshot guard
  became `[ -s "$snap" ]`, not `-r`: every git read in `factory_decision_headings` is `|| true`, so
  a zero-byte snapshot is a failed inventory and must answer `none`, not `tick-start`.
- What lost: the check no longer flags an id introduced by a tick that died before its own end-of-tick
  read — it lands in the next unit's baseline and is never judged by this pass. Accepted: that id was
  in the tree while the dead tick ran, so the dead tick's own pass was the one that could have spoken,
  and the allocator's `PENDING` line is what protects the next unit from it. Not delivered here, and
  still open on #427: the exemption's other half — `earned` exempts an id outright, so the one id the
  journal has ever journalled, `H-0219`, is also the one id that cannot be flagged when re-issued, and
  whether the allocator's union contains the calling branch's own log under a dispatch is unanswered.

## H-0348 · The suite's append tail is the largest measured conflict artifact in the repository: phase 1 seats a leg-file runner, or the split is done in one pass, or the collision is merged silently

- Question: what shape removes the shared append tail from `factory/selftest.sh` without invalidating a
  single open branch? Measured on #428's table at `6ca61c3`: the file held 18,450 lines touched by 147
  trunk commits, and 3 of 8 open branches conflicted on it, each carrying a 67–197-line appended tail
  rather than a line; one merge resolution has already dropped a unit's hand-off once on the same defect
  at one-fifth the size (#337, recorded in `NEXT.md` since). The suite cannot keep two append targets
  forever, and the falsification the ticket demanded — two appended monolith tails must still CONFLICT —
  had never been executed anywhere before this unit ran it on a throwaway fixture on 20 Nov.
- Options: **(a)** phase 1 lands a runner at the end of the monolith body that sources
  `factory/selftest.d/*.sh` at maxdepth one in `LC_ALL=C` byte order, the first leg family ships as a
  file containing the falsification as its own first leg, every inline leg stays where it is, and
  `NEXT.md` stays one gated file until its own gate can read a directory | **(b)** the same runner and
  every leg moved into files in one pass — the cleanest end state | **(c)** the runner alone, with the
  witness leg deferred to phase 2 so phase 1 touches nothing but the tail | **(d)** phase 1 and the
  `NEXT.d/` hand-off directory together, the gate following later | **(e)** a `merge=union` driver on
  the monolith so two appends merge green
- Chose: **(a)** phase 1 lands a runner at the end of the monolith body that sources
  `factory/selftest.d/*.sh` at maxdepth one in `LC_ALL=C` byte order, the first leg family ships as a
  file containing the falsification as its own first leg, every inline leg stays where it is, and
  `NEXT.md` stays one gated file until its own gate can read a directory
- Why: tie-break 1 (do not destroy in-flight work) kills (b): #381's table measured 437 lines of legs
  appended on three open branches, and every one of them would rebase over a rewritten monolith. (e) is
  #381's own rejected answer — a silent union of two intentions is exactly the swallow #337 measured,
  and (a) keeps the same-name collision a visible `add/add`, now pinned by a leg so the driver cannot
  arrive quietly. (d) would ship a home without its gate: a claim written where `scripts/check-next-md.sh`
  does not read is the #337 defect re-imported, so the hand-off split waits for its gate in the same
  commit that gets its reader. (c) fails H-0189's measured class — an enforcement nobody has exercised:
  a discovery loop with zero files in it has never sourced anything, and the contract (byte order,
  `*.sh`, maxdepth one, silent-and-green empties) would be prose before it was pinned. The witness lands
  with the mechanism it witnesses, and it carries the falsification the ticket asked for, so the premise
  stays executable: the leg asserts two real appended tails answer `CONFLICT (content)` — measured rc=1
  on 20 Nov — and if that ever goes green the leg goes red and says the premise is dead. Ordering is the
  filename under `LC_ALL=C`, which is why the numbering is padded and why the leg extracts the shipped
  loop by text rather than transcribing it: `factory/selftest.sh:30484` "source every leg file, sorted; silent and green"
  is what the loop must stay, read from the file that ships it.
  The checkpoint `bd7d309` is empty because the decision preceded its first edit, per H-0245.
- What each cost: (b) buys one clean tree at the price of every open branch and every phase-2 batch's
  green-before-next discipline in one commit. (c) keeps phase 1 minimal and leaves the new loop's
  discovery pinned only by code that does not exist yet. (d) makes today's claims ungated. (e) restores
  the silent swallow. (a)'s cost is a suite living in two places for a stretch: the inline body and the
  directory lint differently (a sourced file must name its inherited variables for the standalone
  `scripts/check-shell.sh:118` "git ls-files -z '*.sh' 'deploy/packaging/deb/*'" pass), and the self-reading
  legs keep scanning the monolith until they move — which is why the witness also runs
  `pos_unconfigured_repos` over every file in the directory: `2adea1ba:scripts/check-scripts.py:408` "def shell_files():"
  walks `factory/` recursively for the shape gate and `check-shell.sh` takes the tracked `*.sh` set, so
  the new files enter every gate silently, and only this leg says the identity scan sees them too.
- Checkpoint: bd7d309
- Effect: `factory/selftest.sh` gains `run_selftest_d_legs` between the last inline leg and the tally,
  above every line the logs cite in that file — `--citations factory/selftest.sh` re-run after the edit
  names every pointer still live on the edited tree — and
  `factory/selftest.d/000-split-merge-clean.sh` "shellcheck shell=bash" is the first file it sources:
  eight legs, the fixture's null variants, the falsification, the clean-merge repair sentence, the kept
  `add/add` hazard, the extracted-loop ordering pins, the real-merge end-to-end, and the identity-scan
  coverage of the directory. The skill page gains the new-leg procedure at EOF, below its highest cited
  line; `NEXT.md` swapped its head line-for-line and rode the demoted head to the foot so the 40
  hazard-pair pointers into that ledger stayed live — `--citations NEXT.md` names zero problems on
  the tree that ships this entry. the full suite `bash factory/selftest.sh` in the sanitized env #482 demands answered 964 passed, 0 failed, rc 0 on 20 Nov, with all eight new legs green inside it; the standalone smoke that sources the file against a copied `pos_unconfigured_repos` answered 8 passed 0 failed; `check-shell` rc 1 over 34 scripts at `45154ca`, re-measured on the clean pushed tree 20 Nov -- the rc 0 this entry first printed here was run over 33 scripts, the pre-leg tree, and could not have seen the leg file, a miss the #494 review measured independently; the six findings were fixed the same day (4 SC1091 disables with the runtime-fixture reason at the call sites, 2 SC2015 arms rewritten De Morgan), and the corrected step answers `check-shell: 0.10.0 over 34 scripts` rc 0 at `ba92d75`, the full suite still `964 passed, 0 failed` there, `check-scripts.py` rc 0 over 29 shell scripts, `check-next-md` rc 0, and `--citations` names zero problems on both edited files `POINTER_DEBT` stays 583: every coordinate this
  entry writes carries its fragment on its own physical line, and none aims at a line any later append
  of this unit can slide.

## H-0349 · GitHub's mergeability read answered `UNKNOWN` and the queue read it as "not conflicting": a new quiet class, a clock per wait, and a notice that may only name who the live read names · issue #430

- Question: what may the queue say about a pull request whose `mergeable` and `mergeStateStatus`
  are both `UNKNOWN` — GitHub's spelling of *not computed yet* — when the shipped fallthrough sent
  such a row into the review arms and the one human-facing surface aged a shared clock into a
  comment telling a maintainer their decision was missing on a pull request with no review request
  outstanding?
- Options: a vacuous mergeability read becomes its own quiet wait class, `mergeability_pending`,
  classified ahead of the checks and review arms; the wait clock resets when the class changes; and
  a notice, when it ages, reads `/requested_reviewers` at the moment it writes and names either the
  requester it finds or plainly no person at all — costs: one more class in both classifiers, the
  dispatcher's wait list and the guide's table must stay in step, and a row whose checks concluded
  red under a vacuous read waits one more re-read before a tick goes | keep one `stuck-since` per
  unit across every class and only reword the comment — costs: the comment's own sentence
  "watched this since <stamp> in <class>" keeps quoting a stamp taken during a different wait, so
  the lie survives in the one place a human reads | raise `FACTORY_ESCALATE_AFTER` — costs: every
  genuinely stalled pull request waits longer behind a silence nobody complained about, and the
  misattributed notice is only postponed | read `UNKNOWN` as `CONFLICTING` and let a tick
  re-derive — costs: a 2700s ceiling dispatched at a row GitHub resolves on its own within minutes,
  and a conflict arm that may merge `main` into a tree that was never in conflict
- Chose: a vacuous mergeability read becomes its own quiet wait class, `mergeability_pending`,
  classified ahead of the checks and review arms; the wait clock resets when the class changes; and
  a notice, when it ages, reads `/requested_reviewers` at the moment it writes and names either the
  requester it finds or plainly no person at all — costs: one more class in both classifiers, the
  dispatcher's wait list and the guide's table must stay in step, and a row whose checks concluded
  red under a vacuous read waits one more re-read before a tick goes
- Why: the read is the queue's most load-bearing field and the least honest answer it can get.
  `UNKNOWN` is a fact about the API's computation, not the branch, so the classifier says exactly
  that in the row's detail and stops — the row stays visible and waits, and because the class is
  not in `workable` no tick can be dispatched at it and the dispatcher's wait arm carries it under
  the existing throttle and daily notice, which is where the comment defect lives. The clock is the
  other half of the measured failure: one `stuck-since` across several distinct waits compounded
  their ages, and the notice posted under the newest class quoted the first wait's stamp —
  `mergeability_pending` while GitHub computes, then `awaiting_review` when the verdict lands, is
  not one wait but two, and the comment is a sentence about one. The reset also clears
  `last-notice`, and the new stamp is computed at the reset and passed down rather than re-read,
  because a dry run no-ops every ledger write: a re-read would rehearse a notice the real pass
  would never post. The evidence line is the ticket's third rule made mechanical: the sentence
  about a person may only name a person the live read actually finds holding a request, which is
  why the notice is asserted in the legs for its words and not only for existing. Tie-break 4: no
  new knob, the class rides the machinery every other wait uses, and the change is two classifiers,
  one dispatcher arm, the notice, and the guide. Tie-break 3: the vacuous read outranks even a
  concluded check failure — a row whose central field is absent gets no action at all, and its
  detail carries `checks fail` so the wait says what it is sitting on.
- Checkpoint: 38bbab3
- Effect: measured on the bytes this entry ships. Eleven legs in one new selftest section: the
  vacuous specimen classified with both fields named; `CONFLICTING` still conflict and a returned
  verdict still `awaiting_merge`; a red check under a vacuous read waits and says so; the quiet
  wait leg asserting journal-and-nothing, plus a mutant that drops the class from the wait list and
  must answer `UNKNOWN-CLASS`; the class-change reset staying quiet, plus a mutant with the reset
  disabled that must post the live bug from the same ledger; the aged same-class notice asserted for
  its quoted stamp, its read-detail, and its refusal to blame a maintainer the fixture does not
  name; the asked-team notice naming `team:workers` read live; and a mutant inverting the
  evidence read that must produce the wrong sentence at both ends. The classifier control that
  blinds the new arm answers `awaiting_merge` — the class the live comment was posted under. Full
  suite: 971 passed, 1 failed — the failure is `and nothing else does`, the `OPENCODE_CONFIG_CONTENT`
  environment leg, red identically at this branch's checkpoint commit with this branch's changes
  absent.
- What lost: a pull request whose checks concluded red under a vacuous mergeability read waits one
  more re-read before a tick goes — bounded by GitHub's own computation, minutes, and the row names
  the red it is sitting on. And the reset means a unit oscillating between two wait classes can
  never age a notice at all: an accepted silence, because the notice is a claim that one state has
  stalled, and a unit flapping between states is not stalling in any state. Not delivered here:
  `checks_pending` and `awaiting_review` still share nothing but the throttle, so a wait that
  changes class and comes back re-ages from zero each trip — a notice that never fires for a unit
  whose states alternate faster than the bound, which is the honest direction of the same reset.

## H-0350 · #494's base sync collides on all three append tails: the union seats them ascending with the runner behind trunk's fresh legs, and both parents' spent heads demote in place

- Question: how does this branch absorb `origin/main` `b195a5e` → `eef3210` (the #493 merge, carrying `H-0347` and three new legs at the suite's tail) when every append tail collided — one hunk each at `NEXT.md`'s head, the `factory/DECISIONS.md` tail junction, and the `factory/selftest.sh` tail before its tally — and the log's hazard-pair citations aim into this hand-off's own body, so a head edit that ships past this point moves forty pointers?
- Options: **(a)** take this branch's side of every hunk | **(b)** take trunk's side of every hunk | **(c)** union every hunk: the log's tail junction in ascending id order, trunk's legs inline in the suite tail with this branch's leg-file runner seated behind them before the tally, and `NEXT.md`'s head swapped line-for-line with both parents' heads demoted in place to `## Record —` and every body byte-kept | **(d)** the same union, but with this round's head prepended above `NEXT.md` (the rounds-3/4 demote-in-place shape) | **(e)** a `merge=union` driver on the monoliths so these tails never collide again
- Chose: **(c)** union every hunk: the log's tail junction in ascending id order, trunk's legs inline in the suite tail with this branch's leg-file runner seated behind them before the tally, and `NEXT.md`'s head swapped line-for-line with both parents' heads demoted in place to `## Record —` and every body byte-kept
- Why: (a) and (b) each retire content the other parent paid for — (a) deletes trunk's three baseline legs, `H-0347` and the `issue-427` hand-off; (b) deletes the leg-file runner, `H-0348` and the round-1 hand-off — and tie-break 3 refuses to proceed on a missing input whose loss the record has already measured once as an unmarked swallow (#337). The junction order is enforced, not chosen: `scripts/check-decisions.py`'s ascending-heading rule seats `H-0347` before `H-0348`, and the merged file answers `factory/DECISIONS.md:5011` "## H-0347 · DECISION-ID-UNEARNED judges only what the tick could have done" directly under `H-0346` with `factory/DECISIONS.md:5076` "## H-0348 · The suite's append tail is the largest measured conflict artifact" directly below it. Trunk's legs stay inline ahead of the runner because the block the runner ships with states its own contract: new legs arrive as files, in-flight branches keep appending to the old body until they merge, and the runner is the last block before the tally. (e) is #381's weighed-and-rejected answer — a silent union of two intentions — and this branch's first leg file pins the same-name collision as a visible `add/add` so no driver can arrive quietly. (d) moves trunk's sixty-seven-line head block above the hazard pair, drifting forty log pointers sixty-seven lines; (c) drifts them four — tie-break 4, fewest lines moved. Tie-break 6: the line-for-line head swap with the demoted head riding on this branch's own round-1 practice, written at this file's foot. Tie-breaks 1 and 2 are silent: no Go file and no config decode is in a merge whose changed paths are markdown and shell. Disclosed allocator slip, measured before this entry was written: the allocator answered `H-0350` on a `REFRESH 153s` read with no `PENDING` line, which means some ref already carries the id this branch held — the interrupted tick checkpointed `pre-H-0349` and `issue-430`'s pushed entry (commit `783666b`) took it — so this unit yields and follows `H-0297`'s precedent that an allocated-but-uncommitted id is invisible to the union; the checkpoint message keeps `H-0349` and this entry names why.
- Checkpoint: 3a91850
- Effect: measured on the bytes this entry ships. `NEXT.md`'s head region replaced 72 lines with 72, so only the uniform `+4` the gate's own refusals named moved the hazard pair: `2293e98:NEXT.md:771` "quoted from it must name its clock" and `2293e98:NEXT.md:774` "RED on its own shell." now answer inside the `issue-417` Record copy — the newest-Record landing the constraint rows name — and the forty re-aimed citations moved digits only. The runner block slid one hundred seven trunk lines plus one blank behind them and `H-0348`'s runner citation re-aimed by that much: `factory/selftest.sh:30484` "source every leg file, sorted; silent and green". Marker census of all three shapes answers 0 in all three files; `bash -n` is clean on `factory/selftest.sh`; the zero-deletion census (digit-folded multiset against both parent blobs) answers zero absent rows in both directions for `factory/DECISIONS.md` and `factory/selftest.sh`, and exactly one absent row per parent in `NEXT.md` — each the raw `# ` head line the demotion re-wrote, the spent head row this family's rounds disclose. `python3 scripts/check-decisions.py` reads rc 0 on this tree with `POINTER_DEBT` 583 unmoved — no anchor was traded away to buy the green. The suite tally and the `make verify` verdict are quoted in the pull-request body, never here (#1180).
- What lost: the id this unit was handed — the interrupted tick checkpointed `H-0349`, `issue-430` took it, this entry takes `H-0350` (measured 21 Nov before writing: `factory/next-decision-id.sh factory/DECISIONS.md` answered `H-0350`, `REFRESH 153s`, no `PENDING`). No content was traded: both sides' legs, entries and hand-off bodies ship. And the raw parent head lines are spent by their demotions, disclosed above.

## H-0351 · A row glues a commit token to a `(PR #N` reference and no gate opens either number: a rule resolves the commit and holds the pair to the commit's own message, or the pair keeps riding green gates

- Id: `bash factory/next-decision-id.sh --prefix H factory/DECISIONS.md` answered `H-0351` on two
  reads and journalled both: supervisor journal line 18054, `2026-11-21T03:00:44Z DECISION-ID H-0351
  unit=unclaimed:433 branch=issue-433 (allocator, factory/DECISIONS.md, REFRESH 205s union)`, and line
  18055, `2026-11-21T03:00:56Z DECISION-ID H-0351 unit=session:433-prov branch=issue-433 (allocator,
  factory/DECISIONS.md, REFRESH 217s union)` — both reads carried the allocator's own staleness
  warning (the union behind the number was 205s and 217s old against a 300s bound), which this entry
  records rather than absorbs. count_at was 340 `## H-` headings before this entry was appended.
- Question: a row of either log can glue a commit token to a pull-request reference — #433 measured
  it read `(PR #427, `H-0235`)` beside `cf00b44` for two review rounds on `issue-334`, every token
  false and each one command from checked at that head — and neither number is a `path:line`
  citation or a `Checkpoint:` field, so the gate read rc 0 and counted nothing that could fail. What
  should the gate do, and where is the boundary that lets a correction quote a false pair without
  being refused for quoting it?
- Options: classify `(PR #N)` as a citation kind in the existing machinery; costs: a pull-request
  number has no path to open and no row to anchor, and reclassifying these tokens would raise the
  counted `POINTER_DEBT`, which may only fall — the ticket names that cost itself
  | a separate rule over the raw text: a commit token GLUED to a `(<PR #` reference resolves through
  git and is held to the commit's own message — the merge subject naming one of the asserted numbers,
  or an asserted number appearing in the message, exactly the ticket's step 2 — and both git questions
  fail closed as `checkpoint_problems` already does; costs: the gate now asks git a second question
  per log, the glue must span a line-wrap or the wrapped half of the corpus hides, and a false claim
  phrased without the glue is out of the rule's reach by construction
  | count the pairs and print the number, the `Effect:`-tally shape #389 shipped; costs: the shipped
  row keeps lying, a count names no line, and `make verify` stays where #433 found it
  | adjudicate class 2 — a row's own row-number — in the same pass; costs: a row number has no
  external referent to open (this rule exists because a commit message IS an artefact a sync cannot
  rewrite), and #433 files that shape's design under `NEXT.md`'s row-level sibling, item 51 — refused
  before choosing
- Chose: a separate rule over the raw text: a commit token GLUED to a `(<PR #` reference resolves through
  git and is held to the commit's own message — the merge subject naming one of the asserted numbers,
  or an asserted number appearing in the message, exactly the ticket's step 2 — and both git questions
  fail closed as `checkpoint_problems` already does; costs: the gate now asks git a second question
  per log, the glue must span a line-wrap or the wrapped half of the corpus hides, and a false claim
  phrased without the glue is out of the rule's reach by construction
- Why: the mechanics, with the measurements that shaped each clause. The glue is whitespace-only but
  wraps: these logs reflow at ~110 columns, and the first matcher pinned to same-line glue let a
  wrapped pair through — the selftest row `pair-line-wrap` pins the fix. A bare (unbackticked) token
  needs boundaries on both sides so no word tail and no longer object name half-binds. A multi-number
  message, an asserted number like PR #432 beside `883b5e8` passes when ANY asserted number agrees —
  one landing named
  from two angles is what that spelling means, and requiring all of them would refuse `H-0241` for a
  style choice. A quotation binds nothing: `H-0237`'s own Correction bullet carries the false pair as
  quoted material, and a gate that refuses corrections gets corrected away — the row would be edited
  into a lie to quiet the gate, which is the failure #2694 prices. Both injectables are `None`
  fail-closed, the `checkpoint_problems` pattern, so the selftest asserts the refusal and the pass and
  both blind answers without git. The message reader keys on the token the row asserts, not the
  expanded name the object prints — an abbreviated lookup only finds its answer in request order,
  measured on this rule's first live run when a map keyed on the full name refused all fourteen
  shipped pairs "unreadable" at once. And the subcommand is the object question `the gate reads no
  branch refs` (#253) permits: the first live draft asked `git log --no-walk` and that leg refused
  it at this branch's first `make verify`, so the shipped reader parses `git cat-file --batch`
  records by size and returns the whole batch unreadable rather than guess past a stream that
  will not parse.
- Checkpoint: 468f80495cbca4e4813c037c3e5218e9c66c6175
- Effect: the rule, the row repair, and the corpus it had to leave true. The one genuinely mis-glued
  row in the tree (11533, `H-0213`) asserted `(PR #403 merged: ...)` beside the merge base token whose
  own landing is PR #402; measured before rewriting: `git rev-list --count 620bcb1..535e80c` answers 5,
  so "the PR #403 merge is one of the 5" is true, and `git show` answers both fresh headings
  (`H-0191`, `H-0208`) present in that landing and absent at the base, so the parenthetical's facts
  stand — the row now attaches them to what they describe and names the token's own PR. 63 anchored
  citations drifted when this script grew by ~230 lines, ALL of them this edit's doing: the base at
  `468f804` re-measured rc 0 with 0 drifted rows (stash, re-run, unstash — H-0347's review repaired
  exactly this claim made unmeasured, so it was measured here), and every row was re-aimed at the line
  the shipped rule's own refusal named. Four anchors matched several rows and each was disambiguated
  by reading the candidate rows and the citing sentence — `H-0271`'s constant pointer went to the
  `POINTER_DEBT` definition-comment row, not to the four prose copies of its fragment. Mutation
  probes against the real log, each restored byte-identically (md5 `18e223e2f5d63cbe44cd87ad673694db`
  both sides): restoring the false 11533 shape refuses rc 1 naming 11533; a dead token `deadbeef1`
  asserted as PR #99999 refuses as "not a commit in this repository"; the ticket's own specimen —
  `(PR #427, `H-0235`)` re-glued onto `cf00b44` at 12654 — refuses rc 1 naming 12654; the control
  restore reads rc 0. That closes the ticket's "no mutation probe has been run against a proposed
  check". Cost, measured as the whole-repo gate over both logs, three paired runs: 2.89–2.92 s with
  the rule against 2.78–2.81 s without, thirteen bound pairs and one resolver call plus one batched
  message read per log. `POINTER_DEBT` unmoved at 583 across the base run and the shipped run — this
  rule classifies nothing as a citation, so the ratchet never sees these tokens and cannot be raised
  by them. Twelve new selftest rows: seven must-refuse (the shipped drift, the dead object, a
  non-merge whose message lacks the number, the wrapped pair, both blind arms, the unreadable message)
  and five must-pass (agreement, the multi-number landing, the non-merge whose message carries the
  number, the unbound quotation, and a log with no pairs facing a blind git). The repair at 11533
  keeps the row's facts and un-glues its pair — the sha no longer sits on the parenthesis — and this
  entry cites its own specimen un-glued for the same reason a correction may quote one; the shipped
  log therefore binds thirteen pairs, all inherited. Gate, selftest and
  `make verify` verdicts on the bytes this ships are quoted in the pull-request body, never here
  (#1180).
- What lost: a false claim phrased WITHOUT the glue reads clean — "`cf00b44` — its landing is PR
  #427" is prose to this gate — because the glue is what makes a row assert a pair, and loosening it
  to any same-sentence `PR #N` would re-aim at whatever reference the sentence happens to contain,
  the within-the-sentence boundary `scan_citations` has refused since #318. A non-merge commit whose
  message mentions an asserted number in unrelated prose passes the second clause — that clause is
  the ticket's own step 2, and refusing it would refuse honest squash receipts. And class 2 — a row
  numbering itself — stays open with no gate, per the refused option (d): its coordinate has no
  artefact to open, and inventing one is item 51's decision, not this row's.
- Correction (`H-0355`, 21 Nov, on #498's review of `323ee8b`): two clauses of the `Why:` above are
  narrower than what they describe. "The glue is whitespace-only but wraps" calls `PROV_PAIR`'s window
  a line break; the pattern's glue is `\s*`, so a commit token at the foot of one paragraph and a
  `(PR #N` at the head of the next ARE a bound pair. Measured on the shipped corpus at this commit:
  thirteen bound pairs, zero of them bound across a blank line, so the window binds nothing today that
  this row did not intend and the repair is this sentence rather than a narrower regex, which would
  refuse nothing and buy nothing. And "the shipped reader parses `git cat-file --batch` records by size
  and returns the whole batch unreadable rather than guess past a stream that will not parse" described
  a reader whose size was wrong in a way this row could not see: the size is a BYTE count and the stream
  was char-decoded, so a true pair on a merge whose body carries an em dash answered "the provenance
  rule did not run" — `323ee8b:scripts/check-decisions.py:848` and `323ee8b:scripts/check-decisions.py:874`
  are the two lines that did it, and `H-0355` fixes it. Its arms are now pinned without git at
  `2adea1ba:scripts/check-decisions.py:840` "def parse_pair_batch(shas, raw):", which leaves the reader's one
  subprocess line unpinned; `H-0355`'s `What lost:` says so rather than this bullet. Nothing above is
  rewritten.

## H-0352 · #437 re-measured: the park is alive on trunk, so what is left of the ticket is the two sentences that still deny it

- Question: with H-0250 having replaced the name the park reads with one every repository is created
  with, and #313 having made `parked` a real class, which parts of #437's three-part proposed repair
  remain owed, and how does the residue land on a page 89 decision-log citations point at?
- Options: ship item 1 (an escalation-record column in `triage.sh`'s detail plus a prompt carry in
  `factory.sh`) and item 3's `--status` parked count as written; costs: two surfaces no reader reads
  since H-0250 -- a `parked` row starts no tick for a column to inform, and "the park has been dead
  for N days" is already a journal read (`PARKED` and `TRIAGE-STDERR` lines; measured 20 Nov: 134
  `PARKED` lines since H-0250 merged, and the pass in flight parks #334, #393 and #476) | close #437
  as satisfied by main and ship nothing; costs: `docs/factory.md` still carries, in the present tense,
  that the classifier "reads no label at all" and that the marker "is a signal for a person and
  nothing else" -- the live pass contradicts both (three `parked` rows emitted, and the supervisor's
  `parked` arm is a class that starts no tick), and that sentence is the false purpose #437's item 2
  asked to retire | re-aim the two stale sentences inside `docs/factory.md` with an edit that holds
  the page's line count and record items 1 and the `--status` count as retired by measurement beside
  this entry and in #437's close evidence; costs: nothing new ships, and a retired proposal is
  recoverable -- the reopen verb is named on the issue
- Chose: re-aim the two stale sentences inside `docs/factory.md` with an edit that holds the page's
  line count and record items 1 and the `--status` count as retired by measurement beside this entry
  and in #437's close evidence; costs: nothing new ships, and a retired proposal is recoverable --
  the reopen verb is named on the issue
- Why: the ticket's own finding is measured dead on `origin/main`, and that measurement is what
  decides -- a live `bash factory/triage.sh` parks #334, #393 and #476 under `question` and prints no
  missing-label sentence, `gh issue list --state open --label blocked` answers 0, and the parked arm
  in `factory/factory.sh` writes one journal line and dispatches nothing. The proposals that aimed at
  a live burn (a cheap dispatch for an escalated ticket; a count of parked rows) aim today at a queue
  that dispatches neither and journals the latter already, and shipping them anyway would reproduce
  the ticket's own pathology -- a unit spending its ceiling on a premise that is false. Tie-break 4
  then picks the one-file prose edit: no flag, no column, no leg, reversible by one `git revert`. The
  line-count condition is that page's own hazard (#373: a line added there moves citations below it):
  the census answers 89 pointers aimed at the page, none at either edited paragraph, so both edits
  replace equal line counts and no digit under the log moves. Tie-break 6: the surrounding page
  already repairs stale measurements by dating them and past-tensing them, and the replacement copies
  that form for the zero-count sentence and the #313 one.
- Checkpoint: adb4ab7233803c17991a339d91675b4f094e056f
- Effect: measured on the bytes this entry ships -- `docs/factory.md` stands at the same line count
  it held before the edits, `python3 scripts/check-decisions.py --citations docs/factory.md` answers
  the same 89 pointers with nothing newly refused, and the `make verify` verdict and the read-backs
  of #437 are quoted in the pull-request body, never here (#1180). One rewording cost is disclosed
  here because it was real: the first replacement dropped the whole clause `the unit is parked or
  released`, and the leg `esc_guide_agrees` reads that phrase as the guide half of the #272 pair --
  H-0141's own census records that such anchors break on a rewording by design. The shipped paragraph
  carries the clause again as the prohibition it is: what the marker forbids concluding about the
  unit is unchanged; what changed is what it states about the ticket.
- What lost: the replaced paragraphs carried two claims this entry retires without deleting the
  history they were measured in -- the grep the page quoted (`grep -c label factory/triage.sh`
  answered 0 on 12 Nov, and 39 on 20 Nov), and the blanket refusal of the word in the classifier
  H-0140 shipped, of which what survives is the window rule the replacement names. The retired items
  are recorded here rather than re-filed as tickets: a filed proposal whose premise is measured dead
  is exactly the re-dispatch cost #437 was filed against.

## H-0353 · #494 re-conflicts against a fourth trunk move: twenty digit-only hunks ride trunk's side, the tail junction interleaves H-0349 between our entries by id, and the census catches two swallows this unit authored before staging

- Question: how does this branch absorb `origin/main` `eef3210` → `fbb7764` (the #496 merge, carrying `H-0349` and fourteen new inline legs at the suite's tail) when the same append tails collide a third time — twenty-one hunks in `factory/DECISIONS.md` and a head collision in `NEXT.md`, with twenty of the twenty-one one carried sentence holding each parent's digits into its own copy of this file (trunk had re-aimed the hazard pair to 720/723; this branch still said 657/660)?
- Options: **(a)** take this branch's side of every hunk | **(b)** take trunk's side of every hunk | **(c)** the twenty digit-only hunks take trunk's fresher digits and every live pointer is then re-aimed at the merged tree's own lines; the tail junction interleaves ascending `H-0348`, `H-0349`, `H-0350`; `NEXT.md` is re-headed with this round on top, both parents' heads demoted in place to `## Record —`, every other line byte-kept | **(d)** rebuild `NEXT.md` whole from trunk's blob plus the assembled head region | **(e)** a `merge=union` driver on the monoliths
- Chose: **(c)** the twenty digit-only hunks take trunk's fresher digits and every live pointer is then re-aimed at the merged tree's own lines; the tail junction interleaves ascending `H-0348`, `H-0349`, `H-0350`; `NEXT.md` is re-headed with this round on top, both parents' heads demoted in place to `## Record —`, every other line byte-kept
- Why: (a) strands forty-two live pointers on digits that left the file with trunk's re-aim; (b) strands this branch's own two; a hunk census over all twenty-one (digit-folded line-for-line) answers twenty hunks equal except for digits — the single real-content hunk is the tail junction, where ascending id is enforced by the gate, not chosen. (d) is refused by a measured near-miss this unit authored and the census caught: rebuilding `NEXT.md` from trunk's blob plus the assembled head silently dropped (first pass) the `## Record — issue-428 unit` line sitting inside the conflict's ours-side region, and (second pass) the hundred-line phase-1 foot block git had auto-merged below the shared tail — 90 non-blank rows absent from this branch, exactly the #337 class; the shipped resolution edits only the conflict region of git's own conflicted file and leaves every auto-merged byte outside it. (e) stays #381's rejected answer, still pinned visible by `factory/selftest.d/000-split-merge-clean.sh`. Tie-breaks 1 and 2 silent: the changed paths are markdown and shell. Tie-break 4: taking trunk's digits re-aims 42 rows to one landing; taking ours would re-aim the same 42 plus contradict the round this very log records. Tie-break 6: the head-swap-with-demote convention this file's rounds have shipped since round 1.
- Checkpoint: 481c1e6
- Effect: measured on the tree before staging, on the bytes this entry ships. Marker census of all three shapes answers 0 in both files. Zero-loss census, digits folded, multiset against both parent blobs: `factory/DECISIONS.md` 0 rows absent in either direction — both parent blobs are exact subsequences; `NEXT.md` exactly 1 row absent per parent, each the raw `# ` head line its demotion rewrote, the spent-head disclosure this family's rounds carry. The hazard pair lands at `2293e98:NEXT.md:771` "quoted from it must name its clock" and `2293e98:NEXT.md:774` "RED on its own shell.", each destination opened before the digits were written; 42 citations re-aimed onto them (20+20 digit-only-hunk replacements plus this branch's 1+1 inside `H-0350`), and 2 runner coordinates re-aimed to `factory/selftest.sh:30484` "source every leg file, sorted; silent and green" — trunk's fourteen legs slid the runner that far, `H-0348`'s stale 28910 died with the re-aim. Log headings 343, ids unique and ascending, tail seated `H-0347` 18116, `H-0348` 18181, `H-0349` 18242, `H-0350` 18309 — `H-0350`'s own in-file citations still true because the interleave placed `H-0349` behind `H-0348`, not before. Leg additivity: base 736, ours +0, main +14, merged 750; `bash -n` clean on `factory/selftest.sh`. Both intents read in the four auto-merged files, not git's silence: trunk's `mergeability_pending` class is in both classifiers (3 sites in `factory/triage.sh`, 5 in `factory/factory.sh`), this branch's runner in `factory/selftest.sh`, and this branch touched no line of `factory/factory.sh`, `factory/triage.sh`, `docs/factory.md` since the base. `python3 scripts/check-decisions.py` rc 0, `bash scripts/check-next-md.sh` OK, `python3 scripts/check-close-verb.py NEXT.md` rc 1 on the two carried hazard rows — unchanged from what both parents disclose, owed, not authored here. `POINTER_DEBT` stays 583: every coordinate this entry writes carries its fragment on its own physical line. The suite tally and the `make verify` verdict are quoted in the pull-request body, never here (#1180).
- What lost: nothing in the tree — no row of either parent is absent beyond the two demoted head lines named above. What this unit nearly lost is disclosed in `Why:` as measured fact: two successive assemblies of `NEXT.md` each dropped content this branch paid for, and the zero-loss census — run before staging, because git reported no conflict in either dropped region — is what caught both. The hazard-pair digits every re-aimed row now carries are true of the merged tree and are the fourth owners of those lines since 14 Nov; `python3 scripts/check-close-verb.py NEXT.md` stays rc 1 there until the two-word repair lands, which is owed on #428 and #440 and is not this merge's to invent.
  Erratum, round 4 (21 Nov, the commit carrying `H-0359`): the rows this entry re-aimed moved
  again under the fourth sync, and the numbers this entry now carries are that landing, not
  the rows read at measurement time. The pair sits at `2293e98:NEXT.md:771` "quoted from it must name its clock. And the row about #425 says"
  and at `2293e98:NEXT.md:774` "RED on its own shell." on the tree that ships this text,
  and all 46 seam citations moved there digits-only.

## H-0354 · The second base sync of `issue-433`: trunk moved seven commits, both append tails collided again, and twenty-nine hunks arrived — twenty-eight of them ONE carried sentence holding each parent's own coordinates, which no eye separates from a swallowed row · issue #433

- Id: `bash factory/next-decision-id.sh --prefix H factory/DECISIONS.md` answered `H-0354` on three
  reads and journalled all three: supervisor journal lines 18371, 18372 and 18373, the same shape
  `2026-11-21T06:10:42Z DECISION-ID H-0354 unit=conflict:498 branch=issue-433 (allocator,
  factory/DECISIONS.md, REFRESH 83s union)` repeated at `REFRESH-BLIND 330s union` and again at
  `REFRESH 0s union` after `git fetch --prune origin`. The middle read carried the allocator's own
  staleness warning — the union behind the number was 330 s old against the 300 s bound — and this
  entry records that rather than absorbs it, because a sibling unit allocated the same number half an
  hour earlier (`2026-11-21T05:41:17Z DECISION-ID H-0354 unit=conflict:494 branch=issue-428`): the
  number was free in every ref this clone can read — a pass over `refs/heads` and `refs/remotes`
  answered zero `## H-0354` headings, in either layout — and free in the one sibling worktree file
  the union reads, and it was re-read at `REFRESH 0s` immediately before this entry was appended.
  count_at was 342 `## H-` headings in this log before this entry was appended.
- Question: what resolves a collision in which twenty-eight of the twenty-nine hunks are the SAME
  carried sentence holding each parent's own digits — #318's lesson, read again by #424 and repaired
  by #427 in this very file — while the twenty-ninth is a true union: both parents appended a whole
  entry at the end of the same log against an empty base, ninety-four lines against sixty-six, and
  the queue that merges this branch cannot tell a carried row from a lost one by counting hunks?
- Options: take either parent's digits wholesale, since one of them shipped; costs: each parent's
  numbers are true only of its own tree, so some fraction of the corpus lands on the wrong sentence
  and the one instrument that grades that per row — the shipped gate's own anchor refusals — is
  thrown away unrun
  | seat the tail union newest-first, this round's entry on top of the page it is reading; costs: the
  log stops being a history, which is what the sequence rule refuses, and a reader walking the file
  meets this round's reasoning before the entry that predates it
  | take ours wherever digit-folding proves the two sides are one sentence, seat the tail union
  ascending by id, and re-aim the digits by the shipped gate's own anchor refusals over the merged
  bytes; costs: the fold proves only that a row differs by digits, never which parent's digits suit
  the merged tree, so every drifted row must still be re-aimed rather than assumed, and the fold is
  blind to a row that differs in letters — that class is caught by the multiset census, not by this
  test
- Chose: take ours wherever digit-folding proves the two sides are one sentence, seat the tail union
  ascending by id, and re-aim the digits by the shipped gate's own anchor refusals over the merged
  bytes; costs: the fold proves only that a row differs by digits, never which parent's digits suit
  the merged tree, so every drifted row must still be re-aimed rather than assumed, and the fold is
  blind to a row that differs in letters — that class is caught by the multiset census, not by this
  test
- Why: the fold is the cheap test that says a hunk is not a content conflict, and it was run as an
  assertion rather than a vibe: for all twenty-eight, the two sides had equal line counts and each
  side's digit-folded lines were present among the other's, with the script aborting on the first
  hunk that failed — so a row differing in letters would have stopped this merge rather than joined
  it silently. The census is the test for what the fold cannot see: every non-blank row of each
  parent, digit-folded, as a multiset, subtracted from the merged file. It found exactly three rows
  across both files, and a lead worth naming: the one row missing against trunk looked like a
  swallowed trunk row and was not — it is row 11533, which this branch REWROTE as `H-0351`'s
  mis-glued-pair repair, and trunk and the merge base are byte-identical there (same md5 on all
  three reads), so nothing of trunk's was lost; only our own edit moved. The two rows missing
  against trunk in the hand-off file are the two this resolution spends by design: trunk's level-1
  head, demoted to a Record heading so its body survives under it, and trunk's trailing bare Record
  heading for the round beneath, which the shared tail already carries with this branch's demotion
  note. Ascending order is not a courtesy: the sequence rule reads the log as a history, and the
  tail union here put trunk's `H-0349` under this branch's `H-0351` for that reason alone.
- Checkpoint: 94075997fc4a93d9b17e1dcf7ee69414e4552ab8
- Effect: measured on the bytes this entry ships, at this commit — a later entry on this branch
  appends below this one and none of these counts claims to survive that. Merge base
  eef32107ab1f6442ea43a9423daeb0a0ca05ed17; trunk ahead by 7 commits to
  fbb7764e46149ffc933961b3e05d54e0333c1529, this side ahead by 4. Conflicts: 29 hunks in this log
  and 1 in `NEXT.md`. 28 of the 29 were digit-fold equal and took ours; the junction seated trunk's 66-line entry above this branch's
  94-line one. The gate refused 55 anchored pointers on the first pass: 15 had one printed home and
  were re-aimed to it verbatim, and 40 were the carried copies of two sentences whose homes were
  four apiece — adjudicated at the cited number plus the regional delta, which is +67 for that file
  and was measured not assumed: this branch's row 654 is byte-identical to the merged row 721 and
  its row 657 to the merged row 724, and both are the topmost of the four printed homes. After the
  re-aims
  `python3 scripts/check-decisions.py` answers rc 0 with 420 entries, 1352 citations, 583 owing an
  anchor — the recorded debt, unmoved, because this entry writes no coordinate of its own — and 0
  refused outright. `scripts/check-next-md.sh` is green (4695 lines, one heading naming the unit,
  226 sections), and `check-scripts.py`, `check-doc-labels.py` and `check-denies.py` each answer
  clean on the merged tree. Ids: this unit has journalled `H-0351`, which the tree already carries
  from 323ee8b, and `H-0354`, which is this entry; trunk's `H-0349` arrived from trunk and not from
  any allocator read of this unit's, which is what the baseline line 18369 — `DECISION-ID-BASELINE
  conflict:498 n=419` — is the before-image of.
- What lost, as measured: nothing from either parent's rows. Both parents' multiset census answers 0
  absent against this branch for both files; against trunk it answers the single already-named row
  this branch rewrote and the two hand-off headings the Record demotion spends. Retired: trunk's
  digits on 28 carried rows, each of which is this branch's digits for the same sentence and was
  re-aimed only where the gate could prove the landing; and this branch's digits on the 40 rows whose
  homes moved +67, replaced by the number the merged file actually shows.

## H-0355 · The pair rule's message reader framed a byte-counted `cat-file --batch` reply in characters, so a TRUE pair on a merge whose body is not pure ASCII was refused as "the provenance rule did not run": frame the reply in bytes and pin the framer without git · issue #433

- Id: `bash factory/next-decision-id.sh --prefix H factory/DECISIONS.md` answered `H-0355` on two
  reads and journalled both: supervisor journal line 18374, `2026-11-21T06:23:21Z DECISION-ID H-0355
  unit=conflict:498 branch=issue-433 (allocator, factory/DECISIONS.md, REFRESH-BLIND 505s union)`, and
  line 18375, `2026-11-21T06:23:24Z DECISION-ID H-0355 unit=conflict:498 branch=issue-433 (allocator,
  factory/DECISIONS.md, REFRESH 1s union)` — the first read carried the allocator's own staleness
  warning (the union behind the number was 505s old against a 300s bound), the `git fetch --prune
  origin` it names was run before the second read and before this entry was written, so the warning is
  recorded and closed rather than absorbed. count_at was 343 `## H-` headings before this entry was
  appended.
- Question: #498's review measured, on `issue-433` at `323ee8b`, that the pair rule's message reader
  asked git with `text=True, encoding="utf-8", errors="replace"` and then framed the reply with
  `323ee8b:scripts/check-decisions.py:874`, where the number it compares is a BYTE count and the thing
  it measures is a string of CHARACTERS. A record whose message is not pure ASCII is therefore always
  short by the number of multibyte characters in it, every short record answers `None` for the whole
  batch, and `provenance_pair_problems` turns that into "the provenance rule did not run" — a gate that
  reddens a row whose claim is true, with no way to say so. What is the repair, and what does the
  reader look like afterwards to someone reading the self-test?
- Options: read the reply as bytes and frame in bytes, hold the header's own name against the token that
  was asked for, and split the framing into a function that takes the raw batch so `--self-test` can
  pin both arms on synthetic records; costs: one more module-level function with exactly one caller, a
  header check that refuses a batch git did not send, and the subprocess call itself still outside the
  self-test by construction
  | keep text mode and re-encode the tail on every record to count its bytes; costs: one re-encode of
  the whole remaining stream per record, and `errors="replace"` has already rewritten any byte git sent
  that was not valid UTF-8, so the framer would be measuring a stream git did not send
  | ask `--batch-check` for the sizes first and slice the decoded reply by them; costs: a second git
  question per log whose answer is a count and not the message, and the same char-versus-byte mismatch
  returns the moment a header is trusted against a decoded body
  | leave the reader and keep non-ASCII out of commit bodies instead; costs: refused before choosing —
  the non-ASCII arrives inside the pull-request title that the merge quotes, so it is not a habit this
  repository could drop by wishing, and bending the corpus to a framing bug teaches the wrong lesson
- Chose: read the reply as bytes and frame in bytes, hold the header's own name against the token that
  was asked for, and split the framing into a function that takes the raw batch so `--self-test` can
  pin both arms on synthetic records; costs: one more module-level function with exactly one caller, a
  header check that refuses a batch git did not send, and the subprocess call itself still outside the
  self-test by construction
- Why: the arithmetic, on this repository's own objects. `git cat-file` answers `commit 1364` for
  `1c385b7` and the object is 1360 characters: line 26 of it is the quoted pull-request title
  `#355: make verify is red 23:59–00:00 UTC daily — …`, an en dash and an em dash, three bytes and one
  character each, so the shipped framer asked for 1364 characters of a 1360-character tail and refused
  the batch. `54610ca` answers 1337 against 1335 on one em dash; `e1633e1` is pure ASCII and was the
  only one of the three the shipped reader could read. Which rows reddened was a function of the
  multibyte count and of the batch order: called on the shipped bytes, the reader answers `None` for
  `["1c385b7"]` and for `["54610ca"]` and a dict for `["e1633e1"]`, and `["e1633e1", "1c385b7"]` answers
  `None` for the whole batch while the reverse order answers a dict whose second value is a byte window
  landing inside its neighbour's message. The asymmetry is why no corpus run localised it, and the
  second shape is the worse one: bytes belonging to one commit graded another row with no signal
  anywhere. End to end, a one-entry log whose only pair is the true `1c385b7, PR #411` — a subject
  reading `Merge pull request #411`, so the assertion holds — refuses rc 1 with "the provenance rule did
  not run" on the shipped gate and reads rc 0 on the fixed one, same bytes, only the decoding changed.
  The header-name check at `2adea1ba:scripts/check-decisions.py:881` "if not fields[0].decode(" is what turns
  that silent grade into a refusal, and the byte-tail check at `2adea1ba:scripts/check-decisions.py:886` "if len(rest) < size + 1 or rest[size] != 0x0A:"
  refuses a record that does not end where its own header said rather than reading three bytes into the
  next one. The arms are pinned without git — the review asked for that in the reader's own words, and
  a seam is the only way to give it: the fixture is synthetic batch bytes, so no git, no repository and
  no locale is consulted, the way `checkpoint_problems`'s injectables already work. Seven rows ride on
  the seam — five that must read the batch and two that must refuse it — and two of them are the
  control this branch's own discipline requires before a fix is believed: `pair-batch-control` fails if
  the multibyte fixture ever becomes ASCII and `pair-batch-control-char` fails if its character count
  ever stops being shorter than its byte count, because either of those would make the multibyte rows
  pass for a reason with nothing to do with the fix. The plant answers in both directions:
  re-implementing the shipped char-framed shape verbatim, inside a copy of the gate outside the
  repository, dies on three rows naming themselves (`pair-batch-multibyte`, `pair-batch-order`,
  `pair-batch-short-record`), and four one-line mutations each die on the row that claims that arm —
  dropping the header-name check on `pair-batch-desync-name`, dropping the terminator test on
  `pair-batch-short-record`, and skipping or filling the `missing` record on `pair-batch-missing-record`.
  The last two needed the assertion raised first: `.get(k) is not None` cannot tell a keyed `None` from a
  skipped key, and the first plant of that mutation survived the suite as written. Cost: the rule asks
  git the same one batched question per log it asked before — the fix changes how the reply is decoded,
  not how often git is called — and the question is still the object-only one permitted by
  `factory/selftest.sh:17253` "the gate asks git for a subcommand", which stays true because no other verb appears.
- Checkpoint: 1ef6b364234ccb2fdb947ac45a19ac581385371f
- Effect: measured on the bytes this entry ships, at this commit — `git diff --numstat HEAD~1 HEAD`
  answers `adds 300 (one heading) and deletes 64`: `scripts/check-decisions.py` +135/−31 (the framer,
  the byte-framed reader, the header check, the seven self-test rows) and `factory/DECISIONS.md`
  +164/−32, where every deleted row in the log is a re-aim rather than a removal — the script grew by
  104 lines, so each pointer the two logs aimed at it moved, and 30 of the 32 took the single home the
  shipped gate named. Two needed the candidate rows read first: one anchors on text that is both a call
  site (now line 3137 of the script) and the comment quoting it (now 3268), the other on the
  `POINTER_DEBT` definition (now 1074) and four prose copies of its fragment. A third shape is a trap
  rather than a judgement: one row carries two adjacent pointers, and a re-aim that rewrites the token
  text wholesale moves its neighbour's digits with it. `POINTER_DEBT` unmoved at 583: every
  citation this entry adds is anchored or names the revision it was read at, so the run reports 0
  refused outright and the ratchet never sees the rest. `--self-test` grew from 90 checks / 59
  must-pass to 93 / 63, and the #498 thread carries a five-plant mutation table — the char-framed
  reader restored verbatim, and each of the four seam guards removed one at a time — with the row that
  catches each printed beside it. Gate, selftest and `make verify` verdicts on the bytes this ships are
  quoted on the pull request, never here (#1180).
- What lost: one line of the reader stays outside `--self-test` — `323ee8b:scripts/check-decisions.py:848`
  is the `text=True, encoding="utf-8", errors="replace"` argument the review quoted, and the
  `subprocess.run` beside it is what a synthetic fixture cannot reach; pinning that would mean putting a
  fake git on `PATH` inside the gate's own self-test, which is a harness decision bigger than this
  defect. The disclosure sits in the correction bullet on `H-0351` and in the #498 thread rather than
  being counted away. A message body that is not valid UTF-8 now decodes per record with
  `errors="replace"`, so such a commit's TEXT stays lossy where the shipped reader's text was lossy for
  the whole stream — the framing is exact either way, and the rule reads a subject line, which is ASCII
  in practice. The desync arms fail the WHOLE batch, so a future git that changes `--batch`'s record
  shape reddens `make verify` with "the provenance rule did not run" instead of absorbing the change in
  silence: availability traded for the same fail-closed answer `git_checkpoint_resolver` already gives,
  and a green `verify` can no longer mean the pair rule skipped a row. `PROV_PAIR`'s glue stays `\s*`
  and is now documented as spanning a blank line, because narrowing it to one newline would refuse
  nothing today (measured: zero of thirteen bound pairs cross a paragraph) and would silently un-bind a
  claim shape the corpus has not written yet. Class 2 — a row numbering itself — stays open with no
  gate, per `H-0351`'s refused option (d). The checkpoint this entry names is an empty commit: the tree
  beneath it is `bb4939c`'s bytes, which hold the char-framed reader, so `git revert` of the single
  commit above it restores the defect exactly.
- Disclosed slip: this entry's first `Effect:` was applied by a replace keyed on the sentence
  `measured on the bytes this entry ships`, which eleven rows in this log share, and `str.index` gave
  the wrong one — it landed on `H-0346`'s `Effect:` and the swallow ran to the next literal
  `- What lost:`, which is two entries further down. The gate reddened fourteen problems and named none
  of them as a swallowed block; the row-level diff of `HEAD` against the worktree named it exactly. The
  file was rebuilt from `HEAD`'s bytes with this round's three edits re-applied — the correction bullet,
  the entry, the re-aims — and the re-check is a script in the round's scratch directory, not an eye: it
  answers 32 digit-only re-aimed rows, two insertions, `H-ids lost: []`, `H-0355` the one id gained.

## H-0356 · The second sync onto `issue-437` met two parents that had each re-aimed the SAME 40 hazard pointers — this branch to `NEXT.md:695/698`, main to its own copy's lines — 21 hunks of which 20 held one sentence and two digits, plus a tail junction seating `H-0349` under `H-0352`: does either parent's digit ship, and which of the four carried copies of the hazard pair is the landing?

- Question: the reviewer's recipe said a third re-aim is owed because neither parent's coordinate
  is true in the merged `NEXT.md`; 20 of the 21 hunks proved digit-fold-identical (one sentence,
  two numberings). Do the drifted rows take a side, take arithmetic on a side, or take the merged
  tree's own landing lines — and when the quoted hazard rows sit byte-identically in four Record
  copies, which copy do 40 pointers aim at?
- Options: take either parent's digits wholesale; costs: every one of the 40 pointers ships false
  on the tree this PR delivers — 695/698 true only on this branch, 720/723 only on main — and the
  log becomes a history of claims a reader cannot open | re-aim arithmetically, this branch's
  digits plus the head insert's measured shift; costs: arithmetic composed with git's alignment
  guess, the exact "read as if it were a verdict" failure `H-0168` names | resolve structure
  first — take one side as alignment only after proving the hunk is digit-fold-identical, seat the
  tail by ascending id, finish `NEXT.md` to its shipped bytes, then re-aim every bare anchored
  pointer the shipped gate refuses at the landing line that gate prints, choosing the hazard
  landing by the convention the carried entries state; costs: the gate must run to silence after
  every further move of the hand-off, so no head edit may follow the re-aim | `--ours` or
  `--theirs` whole-file; costs: deletes one parent's entries or re-aims, the class tie-break 3
  refuses
- Chose: resolve structure first — take one side as alignment only after proving the hunk is
  digit-fold-identical, seat the tail by ascending id, finish `NEXT.md` to its shipped bytes, then
  re-aim every bare anchored pointer the shipped gate refuses at the landing line that gate prints,
  choosing the hazard landing by the convention the carried entries state; costs: the gate must run
  to silence after every further move of the hand-off, so no head edit may follow the re-aim
- Why: each parent's digits are true only on its own tree — the standing verdict of this seam
  since `H-0252` and executed by `H-0271` through `H-0346` — so the merged tree is the ground and
  its gate the surveyor: all 43 refusals the gate printed on the resolved structure named their
  landing line, and every shipped digit is that landing opened and matched to the quote, never a
  side and never arithmetic. The fold census (20 of 21 hunks byte-identical with digits folded) is
  what licenses taking ours as alignment: the sentence is the same sentence, and its digits are
  re-derived anyway. The hazard pair sits four times in the hand-off; `H-0334`, `H-0338` and
  `H-0346` each settled the landing on the newest Record copy by position, the `issue-417`
  `Carried forward` section that names itself the anchor for the next rewriter — merged rows
  `cd2fa79:NEXT.md:763` "the row about #425 says" and `cd2fa79:NEXT.md:766` "RED on its own shell.", which are
  exactly the two quotes all 40 refused pointers carry. Tie-breaks: 1 silent, no `go.mod` line in
  this merge; 2 does not apply to harness prose; 4 (fewest files) is this choice — the two paths
  that collided are the two edited; 5 reversible by one `git revert -m 1`; 6 (convention) is the
  demote-and-splice resolution every recent conflict used. Escalation refused by tie-break 3
  inverted: the merged tree answers every coordinate by open-and-compare, so nothing here is a
  guess a human must weigh. The head demotion follows the reviewer's recipe as quoted material
  answered on the tree, not as authority: `issue-437` head on top, `issue-430` demoted verbatim to
  a Record under it carrying `PR #496 MERGED 2026-11-21T04:23:23Z read back from the API at
  re-heading`, one Record-427 heading kept — this branch's annotated copy over main's
  un-annotated twin — and the shared issue-427 body carried once.
- Checkpoint: 08e2f62
- Effect: measured on the bytes this entry ships, before the commit carrying it. 21 hunks
  resolved: 20 by one-side alignment under the fold census, 1 tail junction seating `H-0349`
  before `H-0352` with a blank-clean splice; ids unique and ascending, the marker census answers
  0 for all three shapes in both collided files. Zero-absence census (multiset, digits folded,
  every path either parent touched since base `eef3210`): ours `NEXT.md` 36 added / 6 absent and
  main's 61 / 2, the other four paths 0 absent in both directions — and all eight absences are
  the by-design replacements, itemized: this branch's six are the stale `PR #496 (issue-430,
  open)` constraint bullet rewritten post-merge (which pays both of the review's non-blocking
  nits — the stale open-state and the off-by-one line-range quote — in the same rewrite), main's
  two are the `issue-430` h1 renamed to its Record heading and main's un-annotated Record-427
  heading replaced by the annotated copy. The 43 refusals are paid at the gate's printed homes:
  40 `NEXT.md` tokens re-aimed onto the `issue-417` copy, `docs/factory.md:2617` "asserts where the lines are",
  moved by main's own 16-line guide insert, and the two `H-0313` pointers
  `factory/factory.sh:2531` "A queue that reports a thing once and" and
  `factory/factory.sh:2357` "The census of every tree", moved by the `mergeability_pending` code. `bash
  scripts/check-next-md.sh` rc 0 on the resolved hand-off. The allocator was asked after `git
  fetch --prune origin` and before the checkpoint (`H-0356`, journalled `REFRESH 0s union`, no
  `PENDING`) and re-read with the same answer immediately before this entry; the ids between —
  `H-0353` on `refs/remotes/origin/issue-428`, `H-0354` and `H-0355` on
  `refs/remotes/origin/issue-433` — are landed on sibling refs, so the hole set gains no
  unexplained member from this merge. `make verify`'s verdict, the final gate tally and the
  post-push review read are quoted in the pull-request body, never here (#1180: an `Effect:`
  written before the gate runs is a prophecy).
- What lost: neither parent's digits ship whole — 763/766 are true on the tree this PR delivers
  and false on both parents, the standing two-tree price `H-0168` and `H-0271` each paid; and the
  constraint bullet's quoted line-ranges retire with the rewrite, recoverable at
  `git show 90f62e0:NEXT.md`.

## H-0357 · The base sync whose seam was judged by the class this branch ships: 20 coordinate rows refused in main's digit-form, one main row repaired with the rule's own pin, and a tail junction seating `H-0352` under `H-0353` under `H-0356`

- Question: PR #500 (`issue-440`) read `OPEN`, `mergeStateStatus` `DIRTY`, `CONFLICTING` against `cd2fa79` — read raw after the fetched ref, and both type reads naming the pull before anything was written, because a bare number read is not a type test. `git merge --no-commit --no-ff origin/main` conflicted in `factory/DECISIONS.md` at 21 regions: 20 single-sentence coordinate rows where this branch carries the citation revision-pinned and main re-aimed the same sentence bare at its own copy's lines, and one tail junction. Which side's digit-form ships — and what does #500's red `verify` check, the `the mirror carries its binary` leg failing ONLY on the runner, owe this merge?
- Options: take one side's file whole | rebase onto `main` and force-push | union by entry id at the tail and ship this branch's pinned rows everywhere, because ours passes and main's reads older | union by entry id, every coordinate region adjudicated by running the merged tree's own gate against both sides, and treat the verify leg as this branch's open defect, instrumented rather than guessed at
- Chose: union by entry id, every coordinate region adjudicated by running the merged tree's own gate against both sides, and treat the verify leg as this branch's open defect, instrumented rather than guessed at
- Why: the seam is a question about the merged tree, not about a clock — the merge base ends at `H-0349`, each parent appended its own entries, so the union has exactly one seat per id and the junction is a collision of append points, not of claims. For the 20 coordinate rows the rule `H-0282` set binds — a citation is judged on the tree being gated — and the gate here is this branch's own `H-0361` scanner (then numbered `H-0353` — see `H-0362`), run against the merged bytes first, answered before any side was taken. That answer is the whole entry: the first resolution attempt took main's digit-form (its bare citations all TRUE by open-and-compare) and the shipped gate refused 38 rows, every one a `cd2fa79:NEXT.md:763`/`cd2fa79:NEXT.md:766` pair across 19 entries, every one class `indeterminate` — the fragment sits at the promised row AND on three byte-identical carried copies of the hazard sentence, which is exactly the class this branch ships and main's tree does not have. Main's bare form was green on MAIN because main's scanner still accepts an anchor answering several rows; this merge carries the bucket, so on these bytes the bare form is refused by construction and the revision-pinned form is the exempt class — ours is the only side that passes here, for a reason the next reader can re-measure rather than take on faith. The two regions where even that needed help (3 and 9) had theirs-sides citing two `scripts/check-decisions.py` coordinates this branch's own +3-line move had vacated — true digits on a dead tree, false on this one, the same two-tree price `H-0168` names. What lost: main's fresh digits on the 20 rows (true on `cd2fa79`'s copy, readable there, refused here); the force-push option, which the permanent-history rule forbids; and any claim that the verify redness is explained — git 2.56.1, the runner's exact version, was obtained from the git-core PPA and proven NOT the trigger by itself (the leg passes under it standalone 3/3 and inside the full suite), while the same suite run with a colon-clean PATH failed four unrelated legs for want of `go` on PATH — a false lead, disclosed: three earlier "reproductions under 2.56.1" were void, because `/usr/bin/git` shadowed the PPA binary behind a PATH that put it first; only the runner can say why its re-render declined, so the leg's `2>/dev/null` — the only place git's refusal reason could have been kept — is replaced by capture, and the next refusal quotes git's rc, the journal's `stash=` field, `git --version` and stderr. That is not a fix; it is deciding what the leg asks, on evidence the next CI pass is the only instrument that can produce. The negative control ran first: a sabotaged re-render (bogus flag) must FAIL with those fields — `rc 129`, the 9-char stash, `git version 2.53.0`, git's own usage text — and the clean leg must pass, 1/1; a check nobody can make fail is a branch nobody has seen run.
- Checkpoint: e081aff
- Effect: one merge commit, `Decision: H-0357`. The union ships `factory/DECISIONS.md` at 344 `##` headings — base 341, ours' 342 over the shared 341, main's 343 over it — ids unique and ascending through `H-0356`-then-this-entry, the tail seating `H-0349` → `H-0352` → `H-0353` → `H-0356`. The 20 coordinate rows ship this branch's pinned form; the added-line census (digits folded, multiset against the merge base over the five paths either parent touched — `.opencode/skills/factory/SKILL.md`, `NEXT.md`, `docs/factory.md`, `factory/DECISIONS.md`, `scripts/check-decisions.py`) shows this branch's added rows fully carried and main's side absent in exactly one row: `H-0356`'s `Effect:`, whose two bare `NEXT.md` coordinates this entry pins to `cd2fa79`, the revision they were read at, per `H-0361`'s own repair rule for byte-identical rivals (a row replaced by design, not lost) — the first time the shipped class repairs a row on another unit's entry, disclosed as such: that row quoted the hazard pair bare, green under main's scanner and indeterminate under the merged one, and it now reads pinned at the same two digits. The drift the instrumented leg causes is paid in the same commit it rides: the leg inserts 15 lines into `factory/selftest.sh`, and 170 anchored pointers in this log named rows above the insertion, all of them off by exactly +15 (the refusal list's own old→new pairs, verified by opening every destination before its digit was written, 110 coordinates, 171 token rows). One repair was wrong on the first pass and is disclosed here: two adjacent pointers were re-aimed sequentially and the second rename consumed the token the first had just written, which the shipped gate caught on its next run — sequential token replacement over a rename set is the cascade this tool's own re-aim rule forbids. The gate on these bytes reads 0 refused with the ratchet judged, not suspended — the 38-row refusal list the first resolution attempt produced is gone by construction, not by exemption-shopping. No merge of the pull request, no label, no reviewer ask, no issue write; the queue belongs to the supervisor.

## H-0359 · #494's fourth sync: trunk moved under the branch while this tick ran, the allocator's union was blind to a sibling's fresh `H-0357` and answered the taken `H-0358`, and the adjudication re-aimed 46 citations onto the pair's new rows with every added line attributed

- Question: `git merge origin/main` at the round-3 tip `2f0610c` produced 22 content
  hunks in `factory/DECISIONS.md` (20 pairs differ only in the pair's digits, 2 byte-identical)
  and one in `NEXT.md` whose trunk side is `issue-430`'s re-delivered record head, and both
  sides' hazard-pair coordinates are now false on the merged tree: the two hazard rows sit at
  `2293e98:NEXT.md:771` "quoted from it must name its clock. And the row about #425 says" and
  `2293e98:NEXT.md:774` "RED on its own shell." because the annotations both parents appended landed
  above them. Which side's digits ship, where do the 46 citations move, and what id is safe
  when the allocator itself is blind?
- Options: take our side for all 22 hunks and leave trunk's digit form in the tree.
  | take trunk's side, which deletes this PR's adjudicated rows.
  | union every hunk keep-both, duplicating the 20 rows.
  | keep both intents per hunk: our row bodies, re-aimed to the landing where each quote actually moved, trunk's whole entries spliced by id above this one, the head demoting every predecessor, and the hazard-pair record rows carrying both parents' annotations merged into one sentence each.
- Chose: keep both intents per hunk: our row bodies, re-aimed to the landing where each quote actually moved, trunk's whole entries spliced by id above this one, the head demoting every predecessor, and the hazard-pair record rows carrying both parents' annotations merged into one sentence each.
- Why: (a) leaves 29 trunk rows still claiming the old aim — `fbb7764:factory/DECISIONS.md:13781` "one, named and not opened" — a row the merged tree answers at 771, 46 refusals
  measured, not argued. (b) is a deletion
  the gate cannot see. (c) ships duplicate rows, and the duplicate-id and ordering refusals
  are this log's own recorded law (`H-0241`, `H-0263`), not a number re-measured this round.
  (d) is what the 46-citation repair costs: one sed of four digit pairs, each destination
  opened first. The id: `factory/next-decision-id.sh factory/DECISIONS.md` journalled
  `REFRESH-BLIND 318s` then `REFRESH 0s`, both answering `H-0358`, and both were blind —
  `origin/issue-440`, open as PR #500 and not on trunk, carries a `^## H-0357` heading the
  union never enumerated, and this ticket's own #500 review states that branch takes the
  allocator's next answer at its own merge, so `H-0358` is spoken for while the allocator
  still says it is free. `H-0359` is free in every local and remote ref and in no journal
  line, and the collision this entry dodged is #442's filed defect, re-measured live.
- Effect: merge of trunk commit `cd2fa79` into the branch, 22 content hunks adjudicated
  as (d); 46 hazard-pair citations re-aimed to the new rows, all digits-only, each of the
  four old numbers (two written by this branch, two by trunk) landing on 771 or 774; `H-0353` carries an erratum row naming the
  round-4 landing; the zero-loss census against both parent blobs reads 30 absent rows for
  our parent and 29 for trunk's, every one digits-only, and 3 plus 1 in `NEXT.md`, every one
  a demoted head or an annotation-merge whose digit-stripped twin is present; the gate on the
  merged bytes reads rc 0, this entry's three anchored pointers added to the read count, the
  owing number unmoved at 583, and `POINTER_DEBT` untouched. The mechanism behind the whole
  family: a single line added above a quoted row moves every published coordinate under it,
  which is why each round re-conflicts on the same digits and why the destination is opened
  by quote, never computed by offset.
- What lost: the checkpoint subject reads `pre-H-0358` — the id the allocator handed before the `origin/issue-440` collision was found — and a commit message cannot be reworded here, so this entry is the reconciliation between that subject and this heading, the `ed1954e` shape row 43 names. Disclosed further: this tick's control worktree at trunk `cd2fa79` could not be retired — the worktree-remove and worktree-move verbs are both refused by this session's harness permission layer (three refusals measured) — leaving a clean detached tree the supervisor's census will report `WORKTREE-ORPHAN` and reap.
- Checkpoint: 1dd1a22

## H-0360 · The third base sync of `issue-433` met trunk's #499 sync on the same carried sentences — 21 hunks in this log and two regions in the hand-off, both parents re-headed the same base head: does either parent's numbering ship, which copy of the hazard pair is the landing, and what does the merge spend?

- Id: `bash factory/next-decision-id.sh --prefix H factory/DECISIONS.md` answered `H-0360` and
  journalled it (`DECISION-ID H-0360 unit=conflict:498 branch=issue-433 (allocator,
  factory/DECISIONS.md, REFRESH 0s union)`), asked after `git fetch --prune origin` and after the
  checkpoint this entry names. The allocator's `REFRESH` line printed with a 0s-old union against the
  300s bound, which is the fresh answer, not the stale one.
- Question: the reviewer's ask said the merge is the deliverable and that the side kept in the
  conflict decides whether this PR's own gate reads green or red. 21 hunks sat in this log on the same
  carried rows — ours holding the revision-pinned `088826b3:` shape, trunk's copy re-aimed bare to its
  own hand-off numbering by `H-0356` — and the hand-off itself conflicted twice because both parents
  re-headed the same base head. Do the digits take a side, take arithmetic, or take the merged tree's
  own landing; where does this round's head sit over two foreign heads; and what does pushing a
  re-head spend on a pull already approved?
- Options: keep our side for every hunk and call it done; costs: leaves trunk's `H-0356` rows pointing
  at trunk's numbering, which the merged hand-off no longer has — the reviewer measured 18 problems
  and 42 indeterminate refusals under the opposite keeping, and neither bare side escapes it |
  re-aim arithmetically from either parent plus the measured shift; costs: arithmetic composed with
  git's alignment guess, the exact failure `H-0168` names | resolve structure under proof, then let
  the shipped gate survey the digits: take ours for a hunk only after an abort-on-first-difference
  assertion proves the two sides digit-fold identical, seat the tail union ascending by id with
  blank-clean splices, finish the hand-off first, then re-aim every bare pointer the gate refuses at
  the landing line that gate prints; costs: the gate must run to silence after every further move of
  either file, so no head edit may follow the re-aim | `--ours` or `--theirs` whole-file; costs:
  deletes one parent's entries or its re-aims — the class tie-break 3 refuses
- Chose: resolve structure under proof, then let the shipped gate survey the digits: take ours for a
  hunk only after an abort-on-first-difference assertion proves the two sides digit-fold identical,
  seat the tail union ascending by id with blank-clean splices, finish the hand-off first, then
  re-aim every bare pointer the gate refuses at the landing line that gate prints; costs: the gate
  must run to silence after every further move of either file, so no head edit may follow the re-aim
- Why: each parent's digits are true only on its own tree, the standing verdict of this seam since
  `H-0252`; the merged tree is the ground and its gate the surveyor. The fold assertion ran as a test,
  not a vibe: for all 20 it checked equal line counts and equal folded sequences, aborting on the
  first hunk where a letter differed — a row differing in words would have stopped this merge rather
  than joined it silently. The 21st hunk is the tail junction, and ascending seat is what the sequence
  rule reads: the ask's "seat `H-0353` above `H-0356`" was answered as quoted material on the tree —
  `H-0353` is in neither parent (it landed on `refs/remotes/origin/issue-428`), so this merge cannot
  seat it and does not fabricate it; the gate still reports it among the 24 hole ids, unmoved by this
  entry, and `H-0356` already records why. The hand-off: this round's head on top, the issue-433
  round head demoted in place to a Record with its body byte-kept, trunk's issue-437 head demoted
  beneath it with its three sections carried whole and `PR #499 MERGED 2026-11-21T08:13:24Z` stamped
  from an API read taken at the re-heading, trunk's API-annotated issue-430 Record line kept over
  ours' un-merged twin, and the issue-427 Record line carrying both parents' notes — trunk's `PR #493
  MERGED` stamp and this branch's demotion sentence. Tie-breaks: 1 silent, no `go.mod` line; 2 does
  not apply to harness prose; 4 (fewest files) — the two collided paths are the two adjudicated; 5
  reversible by one `git revert -m 1`; 6 (convention) is the demote-and-splice every recent conflict
  used. Escalation refused by tie-break 3 inverted: the merged tree answers every coordinate by
  open-and-compare, so nothing here is a guess a human must weigh. The checkpoint is an empty commit
  struck before the merge, so `git revert` of the merge restores the pre-sync bytes exactly.
- Checkpoint: fde7a6a1bf00242d50c332aa851fab6d76d09536
- Effect: measured on the bytes this entry ships, at this commit — a later entry on this branch
  appends below this one and none of these counts claims to survive that. Merge base
  fbb7764e46149ffc933961b3e05d54e0333c1529; trunk ahead by 6 commits to cd2fa79, this side ahead by 8
  including the checkpoint. Conflicts: 21 hunks in this log and 2 regions in the hand-off; 20 fold-
  proven and taken as alignment, 1 tail junction, 2 demote-and-splice. The zero-absence census
  (multiset, digits folded, every path either parent touched since base) answers 3 rows absent against
  ours and 2 against main in the hand-off, 7 against ours in the guide page, 1 against main in this
  log, 2 against main in the gate script, and all 15 are by-design: the two h1 demotions, the replaced
  un-merged Record-430 twin, the Record-427 union line against each parent's single-stamp copy, main's
  line-count-neutral rewrite of the park paragraphs, the row this branch rewrote as `H-0351`'s
  mis-glued-pair repair (disclosed there and re-disclosed here at its census position), and the two
  guide-script docstring rows this branch reflowed. The shipped gate refused 42 bare `NEXT.md`
  pointers on the merged bytes — 40 carried copies at ours' numbering and trunk's `H-0356` pair at
  its own — and every one landed on the hand-off's `issue-417` `Carried forward` copy, the first home
  the gate printed and the convention `H-0334`, `H-0338` and `H-0346` each settled; the digits moved
  token-by-token on the 29 refused rows only, so a neighbouring pointer on the same row kept its own.
  After the re-aims `python3 scripts/check-decisions.py` answers rc 0 with 346 entries, 1365
  citations, 583 owing an anchor — the recorded debt, unmoved, because this entry writes no coordinate
  of its own — and 0 refused outright; the hand-off gate reads OK at 4772 lines, one heading naming
  the unit, 234 sections. The guide page auto-merged taking trunk's rewrite untouched, and the
  `H-0313` `factory/factory.sh` pair trunk re-aimed stayed true here because neither parent touched
  the script. `make verify`'s verdict and the post-push review read are quoted on the pull request,
  never here (#1180).
- What lost: trunk's bare digits on the 42 re-aimed rows and ours' bare digits on the same rows —
  both were true only on their own parent, the standing two-tree price `H-0168` and `H-0271` each
  paid; ours' un-merged issue-430 Record line and trunk's un-annotated `issue-437` h1 retire into the
  API-stamped Record lines above, recoverable at each parent blob; and the push of this head spends
  the `APPROVED` read taken at head `91137efa` (the #269 class) — nobody has been re-asked, the ask
  being the supervisor's poke, not this unit's.

## H-0361 · An anchor satisfied by several rows verifies nothing: `classify()` gets an `indeterminate` bucket, the corpus gets a two-shape repair, and the pin that carried the repair turned out to orphan continuations · issue #440

- Question: what may the gate accept as an anchor when the quoted fragment is satisfied by rows other
  than the one promised — the accept branch asked *is the fragment on the promised row* and never *is
  it only on that row*, and #440 filed the result at 70 of 343 anchors answering more than one row —
  and what repair may a unit apply to the corpus's existing ones without unmaking what they claim?
- Options: a fourth must-be-zero bucket, `indeterminate`, refused when new, with the corpus repaired by
  lengthening the fragment unless the rival rows are byte-identical after `norm()`, in which case the
  citation is pinned to the revision it was read at (`sha:file:row`, the already-exempt class) — costs:
  two repair shapes instead of one, and a pin asserts nothing about today's tree, which is exactly why
  the class stays exempt rather than newly checked | report the multi-match rows in `--citations` only,
  refuse nothing new — costs: a report cannot stop the next ambiguous anchor, and the guide's own worked
  example is the shape every unit copies, so the boilerplate keeps arriving | refuse any anchor whose
  fragment matches more than one row with no exclusions — costs: measured unsatisfiable, a same-file
  citation quotes its own anchor by construction so the citing row is always in its own match set, and
  every cross-row pointer in the logs would refuse with no repair that removes it | lengthen every
  ambiguous anchor, no pins — costs: measured impossible for the byte-identical class (the `POINTER_DEBT`
  ledger row's own rivals are identical after `norm()`, so no fragment of the row distinguishes it; even
  a char-slice search finds no unique slice for several rows) | pin everything ambiguous — costs: a pin
  verifies against a frozen tree only, so a distinguishable anchor that lengthens gives up a live check
  for nothing, and pinning turned out to carry the one silent byproduct this entry had to fix anyway
- Chose: a fourth must-be-zero bucket, `indeterminate`, refused when new, with the corpus repaired by
  lengthening the fragment unless the rival rows are byte-identical after `norm()`, in which case the
  citation is pinned to the revision it was read at (`sha:file:row`, the already-exempt class) — costs:
  two repair shapes instead of one, and a pin asserts nothing about today's tree, which is exactly why
  the class stays exempt rather than newly checked
- Why: the accept branch verified `the fragment is at the cited row`, which answers *is it there*, never
  *is it only there* — an anchor's whole job. #440 traces what the blind spot cost: 284 coordinates
  re-aimed green with three landing in the wrong entry, because a boilerplate fragment copied from the
  guide's example passes on any row of boilerplate. Rivalry is counted after two exclusions, both
  measured rather than reasoned: rows inside the cited range (the promise covers every row of a span)
  and the citing row of a same-file citation (counting the self-match makes every cross-row pointer
  indeterminate with no repair that removes it). The ticket's 70-of-343 and this branch's 123 under the
  shipped classifier are not a contradiction: the ticket counted without the exclusions and the logs
  have grown since filing, and neither number is pinned in `--self-test`, because the corpus grows
  ~27 citations every four hours and a leg naming today's number is red before the branch merges.
- Checkpoint: c2b4723
- Erratum (2026-11-21, renumbered by `H-0362`): this entry was allocated `H-0353` (commit `5540d10`, trailer `Decision: H-0353`) while `origin/issue-428` held the same number on a different decision and landed it on `main` with `#494` (`2293e98`). Per the yield rule (`docs/factory.md`, "When two branches take the same number, the side that has not merged yields") the unmerged side moved: this decision now lives at `H-0361`, `H-0353` stays `#494`'s, and the two decisions share nothing but the digits — the trailer at `5540d10` is reconciled in `H-0362`, the one place a commit message can still be answered.
- Effect: measured on the bytes this entry ships. Four files. `scripts/check-decisions.py`: the bucket
  in `classify()` beside `broken`, the same new-refusal discipline, the report's named section in
  `--citations`, and `main()`'s verdict holding the ratchet shut while any indeterminate stands; the
  self-test grew both polarities of every exclusion (`anchor-duplicated-refused` refuses, `anchor-unique-ok`
  and `anchor-dupes-inside-range` pass, the `selfcite.md`/`selfcite-dup.md` pair holds the self-match
  exclusion and its control) plus the guide-copy leg and one real-corpus rule leg that re-derives the
  invariant with the module's own scanner and deliberately does not pin the tally. The repair over this
  branch's corpus: 123 indeterminate rows to 0 — 156 rows of `factory/DECISIONS.md` changed, 85 of them
  newly carrying revision-pinned coordinates, the rest lengthened or drift-re-aimed; the root
  `DECISIONS.md` needed nothing. Every quoted revision-pin in the repaired log (143, this entry's
  included) was then re-verified independently by expanding `<sha>:<path>:<row>` against `git show` and
  testing `norm()`-containment — the gate itself never reads git, so a pin is otherwise a claim with no
  checker: 140 hold, and the 3 that do not are pre-existing pins from other entries (rows 9219, 14320
  — its anchor nests a backtick, so my sweep's quote regex truncated it; and 14358, whose `POINTER_DEBT
  = 586` fragment is a line lower at `c855b11` than it claims). `POINTER_DEBT` rises 583 -> 589 under
  the rule that a rise is legal only beside the entry that records the measurement: +6 rows the
  continuation repair adopted — rows 8404, 8405 (H-0167's `factory/factory.sh` `:919`, `:632`, `:665`)
  and 13800 (H-0253's `factory/selftest.sh` `:402`, `:725`, `:1304`) — each already written, invisible
  before because the pinned row before them handed their file to nothing, and still true because the
  cited files are untouched at this head. The byproduct, found by diffing every citation's
  classification between HEAD and the repaired tree rather than waiting for the debt shape to complain
  (the debt check saw only one of the pair): pinning a row makes it revision-qualified, and
  revision-qualified rows did not fill the continuation store, so the bare `:NNN` rows later in the
  sentence silently degraded to `not-a-path`, checked by nothing — the `:263`/`:265` pair under
  H-0210's pinned row is the measured instance. `scan_citations` now fills the store from a pinned row
  when its path half resolves uniquely and leaves it alone otherwise, and the pair of self-test legs
  `pinned-half-carries-the-file`/`pinned-half-continuation-checked` asserts both that a continuation
  inherits and that a wrong inherited coordinate is still refused — `not-a-path` would pass either way,
  which is the hole the control exists to close. `docs/factory.md` gained the paragraph that teaches
  the bucket and the repair's two shapes; the teaching pass then required its own example in
  `.opencode/skills/factory/SKILL.md` to quote `AGENTS.md`'s instruction with the words the line
  actually carries now, which is that pass doing its job on the file that writes it.
- Not delivered here: revision-qualified coordinates remain unchecked by the gate — it reads no git by
  design, and making it read git is a different decision with a different cost — so the 3 stale pins
  row 14358 exemplifies are named, not fixed, and fixing them means either expanding each at review
  time or a gate that shells out; `indeterminate` shares only the must-be-zero discipline with `broken`,
  not its report line; and the lengthen pass distinguishes rows by content, so two entries that ever
  diverge and reconverge on one byte-identical line will keep arriving in the pin class.
## H-0362 · The #500 review made the merge itself the deliverable: 20 coordinate hunks to our side, main's `H-0353` kept at its seat, the unmerged side yields the shared number under the docs rule, and main's fresh hazard rows are pinned because their rivals are byte-identical · issue #440, review round 1

- Question: when a review says the sync is the shipping work — 21 conflicted hunks sitting on rows both parents rewrote, an entry id both branches allocated, and new rows on main's side that this branch's shipped rule refuses — which side's bytes go on each seam, who keeps the number, and what does the merge commit owe the record beyond the merge?
- Options: take GitHub's update-branch button with no adjudication (measured by the reviewer at 29 problems, a refused sequence among them) | take main's digits on the 20 coordinate rows (true on `cd2fa79`'s own copy; refused here as `indeterminate` on every one, because the fragment also sits on byte-identical carried copies in the merged tree) | take our side for all 20 coordinate hunks, repairing main's NEW rows where they collide with this branch's shipped rule, and renumber the unmerged side with an erratum row and a reconciliation entry | let both entries keep `H-0353` (one id, two decisions, and a merged row already cites the merged one) | renumber the merged side (impossible: a merged id is published history)
- Chose: take our side for all 20 coordinate hunks, repairing main's NEW rows where they collide with this branch's shipped rule, and renumber the unmerged side with an erratum row and a reconciliation entry
- Why: the merge asymmetry was measured, not argued — the reviewer's `merge-tree` builds ran THIS branch's scanner: branch-side kept answers rc 0, main-side kept answers rc 1 with 18 problems, and no side of any hunk fixes the refusals landing on main's new rows, so those rows are repaired in the resolution, not adjudicated by a side. Pin rather than lengthen for those rows because all four copies of each hazard row are byte-identical under the gate's own normalisation (opened and compared: 773/884/3912/4685 and 776/887/4016/4688 on this tree), so no fragment makes the cited row unique — lengthening is impossible and pinning is the only shape that keeps a live check, exactly the split `H-0361` ships. The seat: `scripts/check-decisions.py:252` "is out of order (%s came before it)" fires with our entry below `H-0356`, so `H-0361` sits above `H-0359`, and the bucket that produced this whole review is `2adea1ba:scripts/check-decisions.py:1726` "indeterminate with no repair available". The yield goes to the unmerged side because a merged id is a published coordinate: `H-0353` is cited by main's own rows, `H-0361` is on no ref (`next-decision-id.sh`'s PENDING read says so in terms — the ceiling on every visible ref is `H-0360`), and `H-0361` was journalled on a 217 s-old union with its REFRESH warning while `H-0362` was journalled after a fresh `git fetch` answered a 0 s union — the allocator's own lines, quoted rather than paraphrased, because this family's history (#442, H-0359's double blind read) says the allocation receipt is the thing that breaks. Main's drifted pointer: three rows named the runner at 29369; main's inline legs plus this branch's instrumented capture moved it, and `factory/selftest.sh:30484` "source every leg file, sorted; silent and green" is where it answers now, each destination opened on the quote before its digit was written.
- Checkpoint: c7a69e7
- Effect: one merge commit carrying `Decision: H-0362` — checkpoint `c7a69e7` was taken by the prior pass of this tick before its merge; this pass aborted that in-flight merge, replayed the resolution from a scripted recipe on a fresh `git merge 2293e98`, and proved the result byte-identical (`cmp` clean on `factory/DECISIONS.md` and `scripts/check-decisions.py`); a duplicate empty checkpoint this pass took before discovering `c7a69e7` existed was discarded by `reset --hard` while unpublished — local reflog only, disclosed — `git merge 2293e98` (main = the #494 merge), the 21 coordinate hunks to this branch's pinned form, `H-0353` (#494) byte-kept, this decision shipped as `H-0361` with its erratum row, the four main-side hazard citations pinned at `2293e98` with both destinations opened on the fragment at that revision before any digit was written, and the gate on these bytes: 428 entries, 1384 citations read, 589 owing (the ratchet unmoved by this entry: every coordinate in it is anchored or revision-qualified), 0 refused, the ratchet JUDGED (not suspended — the 18-refusal merged shape this entry prevents is gone by construction). `make verify` and the CI re-run of `the mirror carries its binary (capture)` go in the pull body as receipts with their read-backs, never here (#1180); merging stays the supervisor's, and the review's non-blocking list (unit-and-tree naming in the `POINTER_DEBT` foot-comment and its `docs/factory.md` twin — no row cited by number to avoid drifting either — the 143-pin sweep as a report-only script, the leg's hand-copied rival loop, the under-counting refusal message) is recorded as owed to the issue, not silently dropped.




## H-0363 · The fourth base sync of `issue-433` met trunk's #494 and #500 syncs on one carried sentence — 64 hunks in this log and one in the hand-off, 39 spans where both parents had rewritten the same pointer and each side was true on its own tree: is the union keyed by row or by entry, whose spelling survives, and do the pinned rows get re-aimed?

- Id: `bash factory/next-decision-id.sh --prefix H factory/DECISIONS.md` answered `H-0363` and
  journalled it (`DECISION-ID H-0363 unit=conflict:498 branch=issue-433 (allocator,
  factory/DECISIONS.md, REFRESH 75s union)`), asked after `git fetch --prune origin` and before the
  checkpoint this entry names. A mid-round re-read answered `REFRESH-BLIND 378s union` and was
  journalled too — both answers on the record, the blind one never taken as the grant — and the
  allocator was re-read with this entry in the working file immediately before the commit.
- Question: the supervisor's own `git merge origin/main` had already failed in this tree, and the
  live read said `OPEN`, base `main`, `reviewDecision APPROVED`, `mergeable CONFLICTING`,
  `mergeStateStatus DIRTY`, checks green. Sixty-four hunks sat in this log — thirty-nine of them a
  single carried sentence holding each parent's digits, its own revision-pin, or a wider anchor cut
  into the same pointer — and the hand-off collided in its head region because both parents had
  re-headed the same base head. Does the union key by row or by entry, does a side win where both
  sides' digits are true where they were written, and do trunk's pinned hazard rows get re-aimed
  onto this tree?
- Options: keep our side per hunk and call it done; costs: this branch's bare row-number spelling of
  the hazard pair is exactly what trunk's later rounds re-pinned, because the pair's copies are
  byte-identical under the gate's own normalisation and no fragment makes a cited row unique — so our
  side ships pointers this round's own tree refuses — and it drops trunk's seven ids this branch never
  saw (`H-0348`, `H-0350`, `H-0353`, `H-0357`, `H-0359`, `H-0361`, `H-0362`), #301's defect in the
  other direction | keep their side; costs: this branch's four ids since the merge base (`H-0351`,
  `H-0354`, `H-0355`, `H-0360`) are published entries, and deleting a published record is the failure
  `H-0180` refuses | replay the row-level git union the earlier rounds used; costs: every resolution
  was a read of its own merged tree (`H-0279`), and a row-union emits both parents' digits in both
  rows, so the same row would assert two different landings thirty-nine times | re-aim every
  coordinate onto today's tree, pinned or bare; costs: the pinned rows are claims about the tree they
  name (`H-0177`'s pointer-versus-claim test) and `H-0362` pinned the hazard pair as its measurement
  that lengthening is impossible; a bare re-aim of them lands in `H-0361`'s indeterminate bucket,
  which the shipped gate refuses outright | adjudicate the 64 hunks by hand; costs: that is the shape
  whose double-asserted rows the replay option refuses, and one deterministic id-keyed splice whose 39
  hand-off spans are logged with both parents' rows beside each other beats 64 silent picks | an id-keyed three-way union at entry level — ids one side lacks are carried byte-kept; ids both sides edited are merged span by span against the merge base as ancestor: a span byte-equal to one parent's base takes the other parent (35 spans), a span differing from both sides by digits alone takes this branch and enters the gate's re-aim pass (30 spans), a span neither relation reaches takes trunk's revision-pinned spelling (39 spans across 32 entries); then every bare coordinate the merged tree refuses lands on the row the shipped gate's own refusal prints, digits-only, anchors byte-kept; costs: the gate must run to silence after every further move of either file, so no head edit may follow the re-aim, and the 39 manual spans are judgement that must each be logged with both parents' rows beside it | park the
  branch for a person; costs: the resolution IS the ticket, the supervisor cannot merge CONFLICTING,
  and triage re-dispatches the class anyway
- Chose: an id-keyed three-way union at entry level — ids one side lacks are carried byte-kept; ids both sides edited are merged span by span against the merge base as ancestor: a span byte-equal to one parent's base takes the other parent (35 spans), a span differing from both sides by digits alone takes this branch and enters the gate's re-aim pass (30 spans), a span neither relation reaches takes trunk's revision-pinned spelling (39 spans across 32 entries); then every bare coordinate the merged tree refuses lands on the row the shipped gate's own refusal prints, digits-only, anchors byte-kept; costs: the gate must run to silence after every further move of either file, so no head edit may follow the re-aim, and the 39 manual spans are judgement that must each be logged with both parents' rows beside it
- Why: Tie-breaks: 1 stdlib only, no new dependency, nothing user-visible; 2 does not apply, this decides no lockout; 3 decides the side-keeping and parking options — each deletes somebody's published record or somebody's measurement; 4 (fewest files) is this choice — the two files the conflict named, nothing else; 5 a single merge commit reverts whole; 6 (convention) is this PR's own rounds one to three and `H-0353`/`H-0362`'s pinned-repair convention on trunk.  354 ids unique and ascending — the order arm at `scripts/check-decisions.py:252` "is out of order (%s came before it)"
  leaves exactly one seat per id — of which 306 are byte-kept from a
  parent and 48 recomposed by span: 39 of those recompositions equal one parent byte for byte span by
  span, 9 (`H-0172`, `H-0206`, `H-0208`, `H-0210`, `H-0216`, `H-0237`, `H-0263`, `H-0268`, `H-0276`)
  mix spans because both sides edited different sentences of one entry, and no span is authored —
  every run is verbatim from a parent. The gate then did the digits: its first pass refused 72
  pointers as "point at text that is not there", printed a landing for each, and a second pass showed
  `classify()` answers 0 rows in the `indeterminate` bucket on these bytes; all 72 were re-aimed
  digits-only in one simultaneous pass over 58 rows, each destination opened on its quote before its
  digit was written. No refusal ever named `NEXT.md` — taking trunk's pinned spelling for the manual
  spans had already retired every stale bare hazard-pair pointer, which is the whole argument for the
  pinned side made arithmetic instead of argued. The ratchet is unmoved: the number at
  `2adea1ba:scripts/check-decisions.py:1083` "citations that owe an anchor; may only fall" ships at 589 and the
  merged corpus answers 589 owing, so this entry and this merge book no rise. The zero-swallow census
  ran over all seven merged paths against both parents, pins stripped and digits folded: this side's
  69 absent rows are 63 base rows the other parent reworded (the auto-merge applied the reword) plus
  6 this adjudication replaced — one spent head and five re-aimed rows; trunk's 19 are 4 base rows
  this branch had already reworded plus 15 this adjudication replaced — one spent head and fourteen
  re-aimed rows; zero unaccounted swallows either direction. The rows no parent authored are eighteen
  in the hand-off — this round's head and its three sections — and one here: `H-0177`'s Why row, whose
  re-aim `866`→`1056` grew a digit no parent's shape held. The hand-off is re-headed by convention:
  this round on top, this branch's round-3 head and trunk's `issue-440` round-2 head demoted in place
  to `## Record —` with every body byte-kept, trunk's `issue-428` Record stack carried beneath whole.
  One disclosure in this entry's own shape: the first census script listed three paths
  (`scripts/check-selftest-shape.py`, `scripts/check-decisions-lib.py`, `docs/agent-factory.md`) as
  "gone in the merge"; all three are absent from the merge base, from both parents and from the merged
  tree — that line was the script's over-broad path list, not a merge event, and the seven real
  merged paths above are what the census actually adjudicated.
- Checkpoint: e23b11a
- Effect: one merge commit of `origin/main` (`7ebb4fa`, merge base `cd2fa79`, the #494 and #500 merges
  inside it) carrying `Decision: H-0363` in the commit itself, over the two conflicted files;
  `factory/selftest.sh`, `scripts/check-decisions.py`, `docs/factory.md` and
  `.opencode/skills/factory/SKILL.md` auto-merged, and trunk's new leg file
  `factory/selftest.d/000-split-merge-clean.sh` arrived with them. Gate on these bytes: `check-decisions`
  rc 0 at 433 entries, 1394 citations read, 589 owing an anchor (the ratchet, unmoved)
  and 0 refused; `bash scripts/check-next-md.sh` rc 0 with `NEXT.md` at 4917 lines, one heading;
  `python3 scripts/check-close-verb.py NEXT.md` still rc 1 on the carried hazard rows — re-measured on
  `git show origin/main:NEXT.md`, which answers the identical four lines at rc 1, so the refusal is
  trunk's, carried, disclosed and owed, not this merge's. `make verify` and `make check-mutations`
  verdicts ride the pull-request body as receipts with their read-backs, never here (#1180); the
  post-push review-state read rides there too (#269); merging stays the supervisor's.

## H-0364 · The allocator consumes its own journal: an id already journalled is taken while its branch lives, a claim expires with its branch, and the answer names what it stepped over and whose it was · issue #442

- Question: #442 measured the allocator writing a `DECISION-ID` claim line and then consulting
  nothing of the sort: the taken-set was log headings, a heading lands only when the unit commits,
  and the window between -- up to a whole `FACTORY_TICK_TIMEOUT` -- let one id reach three units in
  53 minutes, once on a `REFRESH 0s union` read. What does a journalled allocation cost the next
  reader, and for how long?
- Options: a journalled id is taken while its branch exists as a ref, expiring on branch existence |
  a claim is bounded by a clock window on the journal (`FACTORY_LOG_TAIL`-shaped) | dispensing ids
  at claim time, a lease the unit must redeem | staying blind and only reporting step-overs after
  the answer
- Chose: a journalled id is taken while its branch exists as a ref, expiring on branch existence
- Why: the clock loses to the ref on both edges, and the clock was the issue's own alternative: a
  live unit may legitimately outlast any fixed window, so the window either eats a working unit's
  id or outlives the dead -- while `issue-365`, the ticket's expiry case, is exactly a claim whose
  branch never existed, dead by the only signal the claim itself emits. Claim-time dispensing is
  not reopened: #345 refused it and measured why (`H-0195` "claim-time dispensing loses to
  measurement, not taste"), and this repair stays a read -- no reservation is minted, nothing is
  written early, and a claim journalled on another machine stays invisible exactly as a heading
  there does. Report-only loses because the collision still spends a full unit before
  `check-decisions` refuses the second entry -- the loser re-aimed 284 citation coordinates on the
  branch that found this. Same-unit idempotence is not a cost here: `unit=` is the key the line
  already carried, equality with `FACTORY_TICK_UNIT` keeps the owner its id, and #320's re-read is
  a leg, not a hope.
- Checkpoint: 3bcc9b7
- Effect: one commit carrying the claim read in `factory/next-decision-id.sh`
  (`factory/next-decision-id.sh:663` "claim_scan # the call is the read: the journal is asked before the answer is handed out"),
  the five polarities #442 asked for in
  `factory/selftest.d/442-journal-claims.sh` -- (a) two units one journal answer different ids,
  (b) one unit two reads keep their id, (c) a claim with no branch stops being taken, (d) the map
  reads the journal file, (control) the neutered call reproduces the collision verbatim -- and a
  `docs/factory.md` section appended at EOF so no existing citation pointer moved. Gate verdicts
  ride the pull-request body as receipts with their read-backs, never here (#1180); merging stays
  the supervisor's.

## H-0365 · The flag census asserted a range it could not read and the position test called a continued argument a command: split at unquoted control operators, retire names that store `$?`, judge position on the folded command · issue #447

- Id: `bash factory/next-decision-id.sh factory/DECISIONS.md` answered `H-0365` and journalled it
  (`REFRESH 0s union`), asked after `git fetch --prune origin` and before the checkpoint this entry
  names, and re-read immediately before this commit with the entry already in the working file —
  same answer, `REFRESH 165s union`, no PENDING line, nothing taken above the number held.
- Question: the shape guard printed `$X only ever holds 0 or 1 here` and appended the repair
  `Say [ "$X" = "1" ]` from a census anchored at the line head, so the status-capture idiom —
  `rc=0` opening a line where the anchored regex can see it, `cmd >out 2>&1 || rc=$?` hiding the
  write that decides the range — made an assertion about a value out of the initialiser alone.
  Measured 21 Nov against the shipped guard on this tree: 18 of the 55 names it called flags carry
  a real exit status through a mid-line `|| name=$?` (`proc_rc`, `rc_tick`, `sup_repair_rc`,
  `pos_rc`, `unit_rc`, `inst_rc`, `stop_rc` among them), and this repository's own suite compares
  `proc_rc` against 3 and against 8 — the file contradicts the sentence the guard prints about that
  name (the ticket measured 17 of 41 on `main` on 18 Nov; the tree has grown since). The same scan
  read one physical line at a time: a continued row's head is its indentation, indentation strips
  to nothing, the empty head is a member of the set that opens real commands, and the guard refused
  the house `printf '… %s …' \` continued onto `"$flag" "x"` — bash runs that printf; the variable
  is data (the ticket's leg A). How wide does the census read, what happens to a name whose range
  cannot be read, and how does position wake up without silencing the continuation that really is
  commanded?
- Options: narrow the census and blunt the message: keep the head-anchored assignment read and
  strike the 0-or-1 clause from the sentence; costs: the 18 status variables stay classed as flags
  and keep receiving the appended repair, so `[ "$X" = "1" ]` still converts their real contracts
  (`= 3`, `= 8`) into tests that are silently false — #440's wrong-advice-as-a-green-check with a
  hedged lead-in | widen the anchored regex only, so an assignment may follow anything on the line,
  and never cut the line; costs: the value then runs to end of line — `rc=$? ; echo hi` reads its
  value as `$? ; echo hi` and `x=1; y=2` never says `1` — so every mid-line flag write
  mis-classifies as other by accident and retires names the guard could have kept | read every
  write the line holds and judge position on the whole command: split the line at the shell's
  control operators that live outside quotes, match each segment head against the assignment
  shapes, let any name whose writes store `$?` classify as other and drop out of the census, and
  fold backslash continuations into one logical line joined with one space, carrying a
  per-character owner map so a finding still names the physical row the use sits on | exempt the
  empty head for rows that continue an open command and leave the rest of the position reading
  alone; costs: measured 21 Nov, `test -f x && \` continued onto `"$flag"` runs the flag for real,
  and an empty head cannot tell that continuation from an argument one, so the exemption silences
  the commanded row as thoroughly as the false one | parse the shell with a third-party parser;
  costs: a dependency is the user's (#856), `make verify` would carry it into every edit round,
  and nothing in the deny-table witness set could install it.
- Chose: read every write the line holds and judge position on the whole command: split the line at
  the shell's control operators that live outside quotes, match each segment head against the
  assignment shapes, let any name whose writes store `$?` classify as other and drop out of the
  census, and fold backslash continuations into one logical line joined with one space, carrying a
  per-character owner map so a finding still names the physical row the use sits on
- Why: Tie-breaks: 1 separates only against the parser, which dies at that rule; 3 decides the
  shape of both halves — a guard that cannot read a range goes SILENT (the name leaves the census
  and no sentence is printed about it), which is the rule #440 asks for, and the fold keeps the
  false shape red while accepting the true one: `continued-cmd.sh` (refused) and
  `continued-arg.sh` (accepted) now ship in the guard's own `--self-test`, which `make verify`
  already runs, beside the ticket's leg-B pair with its precondition asserted first — `pre.sh` must
  keep its census bite before `hid.sh` may prove the change. The rivals lost on measured ground:
  the struck-sentence option keeps shipping `[ "$X" = "1" ]` advice to 18 status variables; the
  regex-widen option mis-reads values as just shown; the exempt-empty-head option drops the
  `&&`-continued row leg A names. The census drift was audited both directions, not asserted: the
  set moved 55 to 53 — 19 names retired, the 18 that carry `$?` plus `open`, which
  `factory/selftest.sh:18213` "local open=$1 committed=$2 d" assigns to whatever a caller passes —
  and 17 enlisted that the head-anchored read had never seen (`local`-prefixed writes, a case arm,
  and the `cmd && X=1 || X=0` spelling). Every enlisted name was re-audited against a grep of all
  textual `NAME=` writes in the tree and holds only 0/1 writes; the class the ticket measured —
  names classed as flags while carrying a real exit status — is now 0, and the tree verdict is
  unchanged at 0 problems before and after. The repair
  measured its own first draft: the naive delimiter split enlisted a `skip` flag from a `skip=1`
  inside the awk program at `factory/selftest.sh:24288` "/^factory_verify_closure\(\) \{/ {print"
  — a write no shell performs, and the enlisting direction is the one "other-is-only-silence" cannot cover —
  so the splitter tracks quoting, and both directions of that slip ship as `--self-test` controls.
  Two blind spots stay disclosed rather than claimed away: a multi-assignment `local a=1 b=$?` line
  still exposes only its first name to the assignment match, which is pre-existing behaviour of the
  single-match reader, and a write inside `$(...)` counts for retirement even though the parent
  never sees it — retirement is silence, the conservative side. The position machinery is the
  house's own: this file already reads continuations for the #329 split-literal guard, and the
  readers this repair adds, `2adea1ba:scripts/check-scripts.py:114` "def _segments(cut):" and
  `2adea1ba:scripts/check-scripts.py:290` "def _logical_lines(text):", sit beside it. The repair also moved
  a coordinate the log had pinned: `scripts/check-scripts.py` grew 192 lines before the shell-files
  walker, so H-0348's pointer to it was re-aimed from line 216 to line 408 in the same commit, its
  quote re-opened first. A local adversarial round before the push found four fail-open seams and
  one false refusal in the first fold, each reproduced against `origin/main` and each now a
  `--self-test` leg: rows bash does not continue — an even trailing backslash run, a backslash
  escaping trailing whitespace, a backslash behind an unquoted `#` — folded as continuations and
  silently blessed fresh commands the pre-#447 guard caught; `&` and `|&` were missing from
  `COMMAND_WORD_BEFORE`, so the async operator's continued spelling went silent too; and a comment
  behind a continued command was scanned as code. The fold now asks a quote-tracking walker
  (`_continues`, `_comment_cut`) instead of `endswith`, and `NAME+=value` retires a name — it
  stores a status or ARITHMETICALLY adds, so even `+=1` can carry a flag past 1. Blind spots stay
  disclosed rather than claimed away: a multi-assignment `local a=1 b=$?` line still exposes only
  its first name to the assignment match (pre-existing single-match behaviour), a write inside
  `$(...)` counts for retirement even though the parent never sees it — retirement is silence, the
  conservative side — and writes outside the `NAME=`/`NAME+=` family (`read -r NAME`,
  `printf -v NAME`) are still invisible to the census; re-run at this commit over every
  unquoted segment of the shipped scripts: 0 sites of that family for any census name (the
  only grep hit is the English word `read` inside a quoted echo sentence).
- Checkpoint: 8b3cf50

## H-0367 · A host-dependent fixture takes the guard that asks the shipped discovery itself, from the fixture's own path, and answers SKIP with #371's one condition and one message · issue #448

- Question: #371's guarded in-repo matrix left two FAILs of one shape and one host condition (measured on `ffb0c43`, sanitized env, `TMPDIR` pointed inside a repository checkout: `975 passed, 2 failed`, git 2.53.0). Both fixtures are paths git must not read as a checkout -- a planted empty `.git` under `$FACTORY_TREES`, a plain `ghost` directory naming an install -- and both read THROUGH the enclosing repository the moment one exists: measured on git 2.53.0, from a planted empty `.git` inside a repository `rev-parse --git-dir` and `--abbrev-ref HEAD` answer the enclosing path at rc 0, while the same shape under no repository answers `fatal: not a git repository` at rc 128. So the tick's own read names a real tree, the `DELIVERED-TREE-UNREADABLE` row is never written, the unreadable arm counts, and the streak moves -- a FAIL about where the scratch sat, not about the shipped code. When does such a leg say SKIP, and against what condition?
- Options: wrap the claim in the shipped #371 guard -- same condition, same message, asked of the fixture path | pin discovery away with `GIT_CEILING_DIRECTORIES` over the fixture tree | move both fixtures out of `$TMPDIR` to a root that is no repository | leave the FAILs and document the host restriction in `docs/factory.md`
- Chose: wrap the claim in the shipped #371 guard -- same condition, same message, asked of the fixture path
- Why: the ceiling is the stronger mechanism and loses on what the legs actually run: every process inside them is the shipped tick inheriting the suite's environment, and a ceiling the suite sets and no shipped timer ever does makes the leg test an environment nobody ships -- discovery pinned by the test bench, not by the host. Moving out of `$TMPDIR` escapes the operator's scratch placement -- exactly the thing #371's guards exist to honor -- and abandons the cleanup contract that roots every fixture under `$work`. Documenting the FAIL keeps the cost #448 opened with: an operator points scratch at a repository and is sent to read `factory/common.sh` for a problem the environment made. What won is what the log already owns: the guard asks `git -C <path> rev-parse --git-dir`, the shipped read's own discovery, from the very path the fixture stands -- for the ghost, which the predicate builds after the claim opens, from the predicate's own root, because the nearest `.git` above any path under it is the ghost's -- so the guard cannot disagree with the leg it skips, and the message is #371's one line, not a third wording.
- Checkpoint: face774
- Effect: two claims in `factory/selftest.sh` wrapped in the guard, no shipped read changed -- `proc_leg` behind `factory/selftest.sh:12886` "printf '  SKIP  %-34s $TMPDIR is inside a work tree\n' 'the stale entry under the trees root'", and `gen_leg` behind `factory/selftest.sh:21689` "printf '  SKIP  %-34s $TMPDIR is inside a work tree\n' 'an activation that saw nothing'"; a FAIL that flips to `ok` on a plain host is a fixture escaping its enclosing repository, which is exactly the verdict these two lines refuse to render on such a host. The residual-class matrix the ticket asks for (the two `TMPDIR` states x the two environment states, bare and worktree, before and after) rides the pull-request body as receipts with their read-backs, never here (#1180). One disclosure in this entry's own shape: this unit's first baseline printed 29 FAILs and a crash, and the cause was the environment, not the tree -- the supervisor's scratch directory name embeds a `:` (`plock-unclaimed:448-XXXX`), which splits the `PATH="$shim:$PATH"` entry every `shim_install` leg depends on; measured 21 Nov, a shim planted under a colon-bearing path is not found (`command -v git` answers `/usr/bin/git`) while the colon-free control finds it, so a debug run pointing `TMPDIR` at a minted scratch reproduces a shadow class that is neither this ticket nor #371's; it is named to the queue as sibling issue #503, not fixed here. Merging stays the supervisor's.

## H-0370 · The branch carries a number and the body must name it back: `check-close-verb.py` refuses a body on an `issue-<N>` branch that names N with nothing, and a bare `#N` link is not a name-back · issue #457

- Question: #457 measured the pull request that delivered #375 while its body named that ticket
  with nothing. Re-derived 21 Nov from the live merged body: `#375` occurs zero times -- `375`
  occurs three times, twice as the branch string `issue-375` and once as a coincidence inside a
  quoted `factory/selftest.sh` line number -- GitHub registered no closing reference at the merge,
  `factory/triage.sh` counted the merged pull as claiming nothing (correctly, by its design), and
  a fresh unit was dispatched onto the ticket eight minutes after its delivery. Every reader of
  claims in the loop asks at merge time; nothing at write time required a body to name the ticket
  its own branch carries. What closes the window, and where?
- Options: unit-side refusal in `scripts/check-close-verb.py`: the same call that scans a body for
  forbidden closer derivations refuses, on a branch whose name claims a number, a body naming that
  number with nothing -- and a bare `#N` is not a name-back | supervisor-side: `factory/triage.sh`
  reports an OPEN pull whose head branch is `issue-<N>` and whose body names N with nothing, so a
  body edited after create is still caught | both halves in one unit | prose only: the skill tells
  writers to name their ticket and no code reads name and body together
- Chose: unit-side refusal in `scripts/check-close-verb.py`: the same call that scans a body for
  forbidden closer derivations refuses, on a branch whose name claims a number, a body naming that
  number with nothing -- and a bare `#N` is not a name-back
- Why: the checker is already the write-time gate the delivery contract makes every unit run
  against the body file before `gh pr create`, so the refusal needs no new call site -- and the
  Step 5 instruction to run it in the worktree is exactly where a HEAD read has an answer. The
  bare-link exclusion is the fact the tool has always printed as its escape hatch ("a bare `#N`
  here is a reference this tool does not look at"); #454 wore that shape, so the same fact now
  refuses it. Losses, all named: a branch whose name lies about its ticket passes while the body
  matches the lie, because the leg reads the name and not the intent; a body edited after create
  to drop the reference is re-checked by nothing -- only the supervisor-side arm catches that, and
  it loses because it touches the supervisor, which `AGENTS.md` "The queue belongs to the
  supervisor" assigns to whoever installed the timer, outside any unit's fence; a branch not named
  `issue-<N>` claims nothing, so triage-claimed deliveries on other branch spellings stay outside
  this leg, which is why the hand-off keeps that row owed. Prose-only loses because #457 IS the
  prose that did not hold.
- Id: `bash factory/next-decision-id.sh factory/DECISIONS.md` answered `H-0370` after
  `git fetch --prune origin` (the journalled line reads `REFRESH 1s union`), with stderr
  `STEPPED-OVER H-0368 -- journalled 2026-11-21T15:20:30Z by unclaimed:448, whose branch
  issue-448 still exists` and `STEPPED-OVER H-0369 -- journalled 2026-11-21T16:13:09Z by
  unclaimed:456, whose branch issue-456 still exists`. The pre-commit re-read, taken after this
  heading was written, answered the moved digits WITH the PENDING exculpation the contract
  promises: `PENDING H-0370 is in factory/DECISIONS.md and on no ref this clone can see` …
  `if H-0370 is the entry you are about to commit, H-0371 above it is what a SECOND entry would
  take, not a claim on yours: keep the id you already took` -- so this commit keeps H-0370 and
  H-0371 is nobody's claim here.
- Checkpoint: 4051831
- Effect: `scripts/check-close-verb.py` gained `BRANCH_ISSUE`, `branch_numbers`,
  `unnamed_branch_numbers`, `current_branch`, a `branch` argument to `report` with the refusal
  sentence and exit code, and `--branch NAME` parsing that `--branch ''` silences and
  `--span-blind` never reads -- self-test now carries eleven branch-name rows, ten name-back
  rows and four report rows; `factory/selftest.d/457-branch-body-claims.sh` is six new legs,
  its fixture leg first pinning the premise that `rev-parse --abbrev-ref HEAD` answers on a
  *committed* fixture branch (an unborn HEAD answers 128 with "HEAD" on stdout, measured 21 Nov,
  and the checker refuses to guess a branch it cannot read), and falsified 21 Nov against a
  scratch copy with `or missing` deleted from the verdict: the four refusal legs went red while
  the prose still printed and the three controls stayed green. `NEXT.md` and
  `.opencode/skills/factory/SKILL.md` gained EOF sections so no existing line moved. Gate
  verdicts ride the pull-request body with their read-backs, never here (#1180); merging and
  the supervisor-side row stay the timer owner's.
