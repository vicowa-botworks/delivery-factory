# NEXT — `checks_failing:527`, the wave after `H-0443`, shipped as `H-0444` on `agent/h0444-worktree-identity-guard`

Rewritten before the push (2026-12-01, 23:10–23:30Z) per #337 — what is still true in the previous
wave's text is carried below in this wave's words with its date, what expired is corrected, nothing
is left silent. Written in delivery-factory, whose `make verify` has no clause that reads this file
(#19) — the honesty is the only gate. In the row's own counting this is the twenty-fifth artifact;
the `NEXT.md` this branch replaced still announced the twentieth (`H-0439`), because `H-0443`'s
wave is unmerged, sitting on #65 with the three other approved pulls this human move would land.

## What this wave ships

One decision file, `factory/DECISIONS/H-0444.md`, and this hand-off. No pin, no digest, no test
expectation, no `ci.yml`, no label, and — new this wave — **no harness code**: the guard this tick
came to write is already trunk, and writing a second one was declined in `H-0444`.

- **The repair for the mis-dispatch is trunk code, so the human move does two jobs, not one.** The
  deployed supervisor at `300f2ff` reuses any directory sitting at a branch-slug path: its
  `factory_worktree` tests `-d "$path"`, prints the path, returns — it asks nothing. The trunk tip
  `7cf9888` asks the tree who it is before handing it out:
  the reuse path of `factory_worktree`, `factory_worktree_origin_check "$path" "$target"`, refusing with
  `factory/common.sh:6534` `refusing to reuse $p: its origin is $tree_origin`. So the fast-forward below installs the parked arm (which stops this row's dispatches,
  `H-0443` finding 5) *and* the origin guard (which stops units being delivered into another
  repository's tree, the thing every `checks_failing:527` tick since 29 Nov has been doing).
- **What this tick's own tree is, measured.** `git -C /home/rodney/prj/delivery-factory-live worktree
  list --porcelain` names `/home/rodney/prj/wt/agent-split-tool-provenance`, the checkout this entry
  was written in; `git -C /home/rodney/prj/parental-lockout worktree list --porcelain` does not. Its
  origin is `github-vicowa:vicowa-botworks/delivery-factory.git`, its branch
  `agent/parked-row-twenty-fourth-park` (PR #65), and the queue ticket that landed here wanted
  product branch `agent/split-tool-provenance` for pull request 527 of `parental-lockout`.
- **The red is the pin, re-derived live rather than inherited.** `tzdata_2026e-0ubuntu1.26.04.1` and
  its `tzdata-legacy` sibling answer `404 404` at `archive.ubuntu.com` and `404 404` at
  `old-releases.ubuntu.com` (23:21Z and 23:23Z), while `2026f-0ubuntu0.26.04.1` answers `200 200` at
  both hosts for both halves (23:21Z; the `tzdata` half again at 23:25:55Z). That is the exact
  candidate whose digests the product workflow must be re-keyed to.
- **A correction, held as a disagreement.** `tzdata_2026e-0ubuntu0.24.04.1` answered `200` at
  `archive.ubuntu.com` at 23:21Z and `404` at the same host at 23:25:55Z. One mirror, four minutes,
  two answers — the 2026e series is being withdrawn while the row watches, which is also the last
  argument against the `retry: 3` backoff: the 404 is the file's new permanent state.
- **The price, this pass's count.** `grep -c 'TICK-START checks_failing:527' factory/log/supervisor.log`
  → `165` at 23:11Z, first start `2026-11-29T20:17:31Z`, newest `2026-12-01T23:19:31Z` (this tick).
  The `PARKED issue/528` line in the same journal stands at 4, unchanged since 16:57:12Z.

## What the one human move is

- **Fast-forward `/home/rodney/prj/delivery-factory-live` from `300f2ff` to `origin/main` `7cf9888`
  in place** — the trees directory holds no unique work, all twelve local branches have remotes.
  Nothing in this loop may do it: `run.sh` refuses the fetch because main is 139 behind (#287), and
  `AGENTS.md`'s `Do not merge a pull request by hand that the supervisor could merge` is the shape
  of the rule it would break. It lands the four approved pulls, the parked arm and the origin guard at
  once, and it ends eleven dispatch families including this row's.
- **Then the product fix, which nobody but a human or a properly dispatched unit may make**: bump
  `TZDATA_VERSION` in `parental-lockout/.github/workflows/ci.yml` to `2026f-0ubuntu0.26.04.1` with
  digests read from that release's `sha256sums` file, not copied from #527's body, which is keyed to
  the `2026e` line. #527 itself is `REVIEW_REQUIRED` with the `question` label — the decision there
  is a person's, and it has been made once already: the one human artifact on it is a `COMMENTED`
  review from `rodney1969` carrying the CI diagnosis.

## What is owed, by whom

- **A person, on #527.** It has carried the `question` label since 12 Nov: choose which artifact
  ships the pin (the pull, or the direct bump after it), and answer the diagnosis a human already
  posted there. Thirty-eight bot comments, no human reply since that review.
- **A person, on #434.** `REVIEW_REQUIRED` and `MERGEABLE` since 17 Nov — the test-visibility fix,
  the oldest harness pull in the repo.
- **A person, as a follow-up to #492.** `REVIEW_REQUIRED`/`DIRTY` since 24 Nov: its trunk-side
  selftest is merged and its product-side test is not, so no product commit may remove
  `factory/push-denylist.txt` until that gap closes.
- **A person, or the next tick with a real tree, on #528.** `REVIEW_REQUIRED` since 17 Nov, parked
  correctly by the deployed binary (4 `PARKED issue/528` lines, none after 16:57:12Z).
- **The next `H-`id, not this one: branch identity on the reuse path.** Trunk's reuse checks the
  origin only, so a tree of the *right* repository checked out on the *wrong* branch is still handed
  to a unit whose branch differs — the mismatch Step 0 of the tick's contract halts on. No journal
  line of that shape exists yet, so no guard is written for it on speculation; the measurement comes
  first, per `AGENTS.md`'s `rule that exists because of a measured failure`.
- **Whoever owns the dispatch template, two slips.** This ticket named scratch
  `/tmp/plock-checks_failing-527-scVe6d`, which does not exist, where every prior wave used the
  `/tmp/plock-next-*` convention; and its "branches with no pull request" list needs splitting, not
  clearing — re-derived against `parental-lockout` at 23:45Z, five named refs are *delivered*
  (`issue-301` → #338, `issue-249` → #293 and #252, `issue-341` → #432 and #405, `issue-362` → #434,
  `issue-365` → #444, all MERGED: the `branch delivered` shape nobody works) and nine have no pull
  request at all (`issue-404`, `issue-413`, `issue-436`, `issue-460`, `issue-470`, `issue-473`,
  `issue-490`, `preserve/issue-222-stale-base`, `local/e2e-rig`: the `branch_without_pr` shape). The
  first five want closing, the nine want dispatching; one list cannot serve both, which is a triage
  change and not a park entry.
- **Nobody: the fleet's branch-name collisions are structural.** `$FACTORY_TREES` defaults to
  `<repo>/../wt`, so every repository under `/home/rodney/prj` shares `/home/rodney/prj/wt`, and
  `factory_slug` keys the tree name on the branch alone. Trunk's origin guard is what makes that
  survivable; give it a real dispatch to prove itself on after the fast-forward.


## Merge note (2 Dec): the four approved pulls this page waits on have landed

This page (23:10–23:30Z, 1 Dec) opens by naming its unmerged predecessors — #65 and "the three other
approved pulls this human move would land". All of it has since landed, read from trunk rather than
memory: #62 `a9b3898`, #63 `2f744e5fd`, #64 `eef70667a`, #65 with trunk advancing to `d364e327b`, wave
24's page (`H-0443`) in trunk beneath this one. The rows above saying #65 is "unmerged" are expired
truth, corrected here by dated note and never by edit — the rule waves 22, 23 and 24 each recorded in
turn, and the reason #67 exists: one hand-off file per wave so a later page never rewrites or re-waits
on an earlier one. This page is not a wave page; it is the identity-guard record beside `H-0444`, and
the guard it reads is in trunk from the #16 work (`H-0434`), re-run here against the foreign tree only
to record the refusal. Only `NEXT.md` conflicted in this merge; the code files applied unchanged; the
measured gates at this head are posted on the pull request.
