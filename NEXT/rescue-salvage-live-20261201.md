# rescue/salvage-live-20261201 — salvage assessed 2026-12-02: every quarantined byte had landed; the pull request ships zero content diff, drop-recommended

## What this pass shipped

- The revert of the branch tip's stale overwrite of `factory/selftest.d/005-agent-front-door.sh` —
  restored to the shipped blob `e60152832`, byte-identical to trunk's at read time `c73e2388c`. The
  branch's only content change against `main` is now nothing; the regressed state stays reachable as
  the tree of `6a720d0`, which `check-decisions.py` refuses (the anchored pointer
  `factory/DECISIONS/H-0410.md:164` "clone for the renamed-directory fixture failed" cannot open
  against it).
- `factory/DECISIONS/H-0459.md` — the supersession ledger: the twenty-third-park stash landed via
  pull request 64 (MERGED, 2026-12-02T03:31:29Z); the split-tool-provenance stash landed as
  `H-0418`, the streak printf at `factory/common.sh:4888` "HARNESS-STALE streak=%s/%s harness=%s is %s commit(s) behind", and
  the reviewed leg 530 (stashed `bc1185d71` shipped revised as `67ae591ac`); the 005 snapshot adds
  two lines, both evolved wording of shipped text.
- The pull request itself — the queue row existed precisely because the branch had none.

## What is still owed (none of it a unit's move)

- The human call on the pull request: merge (content-safe at the head commit, and it makes the six
  quarantine stash commits permanent ancestry) or close (the bytes still stand on the origin ref
  `rescue/salvage-live-20261201`). Either end preserves the salvage; the body recommends by
  preference, not necessity.
- The sibling `rescue/salvage-dev-20261201` (origin tip `4b52bf652`) has the same shape —
  quarantine commits, no pull request — and its own message claims supersession "by #16/#49" without
  a ledger. This unit was scoped to the live branch; a future pass owes that one the same
  assessment.
- The reviewer ask belongs to the supervisor's poke (`FACTORY_REVIEWER_TEAM`); this pass sent none,
  because `gh pr edit --add-reviewer` exits 1 on this account's retired `projectCards` field and
  writes nothing (H-0010).

## Constraints a stranger would break

- Do not merge this branch at any head older than the `H-0459` commit: those heads delete shipped
  legs 8–13 of `factory/selftest.d/005-agent-front-door.sh` and unopen
  `factory/selftest.d/005-agent-front-door.sh:595` "clone for the renamed-directory fixture failed"
  as `H-0410` cites it.
- Do not delete the branch ref while the pull request is open, or before a person has chosen: the
  six stash commits are the only still-standing copies of the quarantined bytes this unit could
  verify — the workstation the brief decommissioned answers nothing from this box.

## 4 Dec 2026 — rebase, renumber, rename, ship (same wave, before first publication)

- Trunk moved `c73e2388c` → `4978ec2fc` (the merge of pull request 84). Every anchor this page and
  the ledger cite was re-read against the new trunk and still resolves: the 005 blob is still
  `e60152832`; the pointer `factory/DECISIONS/H-0410.md:164` "clone for the renamed-directory fixture failed" still opens; and trunk's
  `factory/common.sh:4888` "HARNESS-STALE streak=%s/%s harness=%s is %s commit(s) behind" still stands.
- The sibling `H-0449` (pull request 79, merged `c76f91ee4`) adjudicated this carrier on trunk —
  `rescue[-/]*` joined the refuse-to-work name family, with leg
  `factory/selftest.d/580-rescue-name-guard.sh` pinning its polarity — and this entry's id collided
  with it. The entry is now `factory/DECISIONS/H-0459.md`; the collision is chained in its Id
  bullet, and the sibling's Affects line ("reported row until its owner retires the ref") is
  executed by the rename below.
- The branch is renamed `rescue/salvage-live-20261201` → `agent/rescue-salvage-live-20261201` (the
  broker's push confinement allows `agent/`, `h-`, `issue-` only) and ships under that name. The
  close disposition's bytes therefore stand on the origin ref `agent/rescue-salvage-live-20261201`,
  not the ref named in "What is still owed" above; the pre-rename state at `1344b5b72` stays
  bundled at
  `/home/aibot/prj/at-risk/branch-branch_without_pr:rescue-salvage-live-20261201-1344b5b72.bundle`
  (`git bundle verify` exit 0, re-run 4 Dec).
- `git merge-tree --write-tree origin/main HEAD` at the renumbered head: clean. The pre-renumber
  head's single conflict was the add/add of the two `factory/DECISIONS/H-0449.md` files.
- The sibling row this page names as owed, `rescue/salvage-dev-20261201` (origin tip `4b52bf652`):
  its origin ref is gone too, and its tip stood unreachable from every ref on this box when found —
  bundled 4 Dec to
  `/home/aibot/prj/at-risk/branch-rescue-salvage-dev-20261201-unreachable-4b52bf652.bundle`
  (2354 commits, verify exit 0). Its assessment is still owed by a future pass, now against the
  bundle.

Note (5 Dec 2026): the "What is still owed" section above was written before the operator's 3 Dec
instruction deleted the origin ref — the merge-or-close call was resolved by that deletion
(recorded on issue #77). This pull request is the drop record the page waited for: content-safe
(the tree takes main's; the only content delta against trunk is the ledger entry and this page),
and merging it makes the six quarantine stash commits permanent ancestry on origin. The bytes stand
in two at-risk bundles under `/home/aibot/prj/at-risk/` regardless (pre-rename `1344b5b72`,
post-revert `12428988a`, both `git bundle verify` clean on 4 Dec). The sibling
`rescue/salvage-dev-20261201` is gone the same way, adjudicated cherry-equivalent to trunk on 2
Dec. The entry's id yielded twice (H-0449 → H-0459 → H-0462, each yield chained in the entry's Id
bullet), and the zero-content-diff claim was re-measured against trunk `c0c31c7` at push time
(`git merge-tree` clean, rc 0).
