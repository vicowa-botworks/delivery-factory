# issue-153 -- the committed dashboard registry names all four instances this box runs (H-0520)

## What this branch delivered

- `factory/dashboard-registry.conf` gained the three entries the box already runs:
  cinemaitor-factory, parental-lockout-factory and rusty-crab-factory, each
  `<name> local /home/aibot/factories/<name>`, beside the existing delivery-factory-live
  entry. The registry named one of the four factory checkouts under
  `/home/aibot/factories/`, and the dashboard answered INSTANCES (1) against a contract
  that says the registry names every instance the dashboard reads (#153).
- Decision H-0520 (checkpoint `fe647a038`): the committed registry is this box's registry
  (H-0492's split -- "the committed file names this box's instances, every box edits its
  own"), so the box's instances belong in it. What lost: the one-entry-by-default reading
  and a directory-discovery mode that would replace the registry's read path.
- Measured after the change, from this worktree: `factory/dashboard.sh --no-fetch` answers
  INSTANCES (4), every row populated (ORIGIN, timer ok/active, per-instance queue), with the
  four project rows and the open PRs across them rendered from the committed registry alone.
  The same shape was measured before the change against a four-entry registry in scratch.

## What this branch did not deliver

- Nothing beyond the three registry lines and the decision entry. The dashboard's read path
  is untouched, and no doc needed an edit: README.md and docs/factory.md describe the
  registry's format, not its entries, and neither carries a count this change invalidates.

## What is still owed

- Nothing from this unit; the merge belongs to the supervisor. Once it lands, each of the
  four checkouts picks the registry up on its own next activation: all four timers read
  ok/active in the measurement above, and each unit's `ExecStartPost=` is that tree's own
  `factory/harness-ff.sh` (read from the four unit files), which fast-forwards the tree --
  so no per-box edit is owed by anyone.
- The pre-fix measurement spent roughly 25 anonymous rate-budget requests on the four-entry
  trial (rem=57 before, 28 after). That is box budget spent answering the ticket, not a debt.

## Constraints a stranger would break

- The registry file ends without a trailing newline, before and after this change; the
  parser reads a final newline-less line through `read ... || [ -n "$line" ]`, so the shape
  is load-bearing only in the sense that a registry line the dashboard cannot read is
  refused with its line number and the whole run refuses -- a partial table never renders.
- `factory/dashboard-registry.conf` is this box's machine state (H-0492, H-0520): another
  box edits its own copy or passes `--registry` / `FACTORY_DASHBOARD_REGISTRY`; it is not
  this repo's copy that another box should reconcile against.