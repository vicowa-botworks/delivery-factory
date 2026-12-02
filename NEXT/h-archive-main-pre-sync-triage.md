# NEXT — `branch_without_pr:archive/main-pre-sync-20261201`, the drop-record wave, shipped as `H-0448` on `h-archive-main-pre-sync-triage`

Written 2 Dec 2026 from the checkout `/home/aibot/prj/wt/archive-main-pre-sync-20261201`, whose branch is the archive branch itself and whose delivered head is the merge commit joining that lineage to `origin/main` `c73e2388c`. This page replaces, by supersession not by editing, the root `NEXT.md` the wave first wrote in effect `2c0531e74` under the archive-era layout.

## What this wave ships

- The decision record `factory/DECISIONS/H-0448.md` (checkpoint `4e8100e5f`, effect `2c0531e74`, note appended in the merge commit) and this hand-off. No harness code, no script, no pin, no label.
- The disposition, measured: the archive branch `archive/main-pre-sync-20261201` (1098 commits, root 12 Oct 2026, tip 25 Nov 2026) is content-contained in main's own lineage — its tip tree `23c3e5c41e11eac0a207a81c6df18f90c779b9d0` is carried by main's commits `2033ff1fd7d2bf226364cf31a5967daf2c03a44f` and `d69e96e944645b53eb64d896cd00365d92547676`, and its only main-absent file is the retired pre-split monolith whose 359 headings all stand as filed entries on main. A merge could deliver nothing and would regress 20 files to their 24 Nov state, so the merge is dropped; the pull request carries the record.
- The construction, measured: GitHub's `createPullRequest` refuses unrelated histories (audit `d93603090617`), so the head joins both lineages with a merge commit whose tree took main whole plus the two record files — the pull-request diff is the record and nothing else, and no archive byte crosses into main through it.

## What is owed

- The archive ref must never be merged, rebased, or cherry-picked into main: its differing files are the 24 Nov side of main's own lineage and its log carries the monolith main retired. Keep the ref as-is — the 114 pre-rewrite commit subjects the 1 Dec re-sync dropped live only there.
- The abox broker confines agent pushes to `refs/heads/agent/`, `refs/heads/h-`, `refs/heads/issue-` (refusal audit `e62ceced0663`), which is why the record rides an `h-` ref and not the archive branch. If the queue should ever read a pull request on an `archive/*` head, that is a broker-config ask for whoever installed the timer, not a unit move.
- Gate state of the archive tree, measured 2 Dec 2026: `make verify` cannot run — the verify target's second clause names `scripts/check-scripts.py`, a path that never existed anywhere in that history; the factory selftest runs to `1057 passed, 7 failed`, six failures being the 469-pinned-fetch-retry legs starved of the pruned `.github/workflows/ci.yml` and the seventh the box's systemd-in-container baseline leg, which also fails against trunk here.

## Constraints a stranger would break

- Do not "repair" the archive tree by grafting the pruned paths (`scripts/check-scripts.py`, `.github/`) back in: the tip is a frozen mid-extraction snapshot, and the adaptation of Makefile and gates landed in main's lineage instead.
- Do not delete `archive/main-pre-sync-20261201` or this `h-` ref before the disposition is read back from the pull request; the queue row is answered by that pull request, not by deletion.

## Note — 2 Dec 2026, second tick on the same row: re-measurement, the verb-guard waivers, and the gate

- The audit was independently re-measured at this head before delivering: the two roots (`0ff7b5169` main, `f6da6ec88` archive) carry the same subject and date; the tip tree `23c3e5c41` is carried verbatim by main's `2033ff1fd` and `d69e96e94`, both in main's lineage; the diff at the stranded tip is 503 main-only / 1 archive-only (`factory/DECISIONS.md`) / 20 older; the comm over the monolith's 359 `## H-` ids against main's 427 filed entries answers empty; 114 of 1096 distinct commit subjects are absent from `origin/main`. Every axis of `H-0448` stands.
- The merge construction has a consequence the first tick did not reach: `check-commit-verbs` reads every message between base and HEAD, so the archive lineage brings its two pre-existing offenders into scope — `9db832a4e544634dfa51404000483956a535b758` (`closes #421` in plain text on a negating line) and `d87089f1792b99fd90d219d11195d438e5528f8a` (`Closing #77` / `Resolving #78` as quoted specimens). Both are published on the stranded ref and force-push is denied, so the guard's own published remedy was taken: two waiver lines in `factory/close-verb-waivers` naming the exact number sets and the read-back. The read-back measured 2 Dec: this GitHub repository is the post-1-Dec namespace (newest object #74); anonymous REST answers 404 for issues/421, issues/77 and issues/78 with control #18 resolving closed, and `gh pr view` resolves none of them — the claims point at objects of the pre-resync repository and fire on nothing here. `check-commit-verbs` at this head: `1101 message(s) between origin/main and HEAD, no claim outside the keyword set`, 2 adjudicated.
- The delivered head was then gated with the full `make verify`, whose verdict line the pull-request body quotes beside its `GATE:` line.
