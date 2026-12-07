# issue-47 — the trees derivation fails closed where FACTORY_ROOT names no repository

## Delivered

- The fix: `factory_trees_default` in `factory/common.sh` no longer trusts a `FACTORY_ROOT` that names
  no repository. An empty `--git-common-dir` — the signature of a gone root, a path that was never a
  repository, or a relative one that cannot resolve — answers the home box `$HOME/prj/wt`, and a
  relative derived answer is refused with the same fallback, the shape the sibling
  `factory_at_risk_default` guard already takes. The good case is unchanged: a real root still derives
  its neighbour `wt`, and an explicit `FACTORY_TREES` still wins. Decision `H-0472`, checkpoint
  `5fb098f0e`, effect commit `97a819907`.
- The leg: `factory/selftest.d/047-trees-derivation.sh` pins five polarities — a gone root and a
  relative root answer the pinned home box and never the planted trees, a real root still derives
  `<parent>/wt`, a cwd-relative repo root still derives it, and an explicit `FACTORY_TREES` still wins.
  The suite sources every file under `factory/selftest.d/` in sorted order, so the leg needs no wiring.
- The citation debt: the +13 lines the fix added re-aimed the 78 anchored citations the gate's own
  moved-list named, every one at shift +13, in the effect commit; `POINTER_DEBT` measured 363 before
  and after, `scripts/check-decisions.py` rc=0 at 525 entries.

## Still owed

- Merging is the supervisor's; this branch stops at the open pull request, per the unit rule.
- The live specimen `/home/rodney/prj/wt/wt` on the box is a person's act to remove: the issue itself
  says so and `rm -rf` is denied to units. Nothing on this branch touches it.
- The sibling's `/tmp` refusal is deliberately NOT copied into the trees guard — a repository under
  `/tmp` still derives its trees under `/tmp`, the operator's own choice and outside #47's measured
  class. The entry records it under Lost.
- Carried forward from the issue-46 page (PR #97, merged 2026-12-07): the correction trail for the two
  false public claims on parental-lockout #527 lives on that issue, and its "not established here"
  items — whether any merge decision was ever taken off a stale target ref, and whether the `REFRESH`
  line's `0 moved` count is the right currency for "the target is current" — stay unmeasured. They are
  issue-46's record, not this branch's debt.

## Constraints a stranger would break

- Do not "simplify" the two guards into one case: the empty-arm refuses the no-repository class BEFORE
  the trust arm (`*) primary=$FACTORY_ROOT`), and the relative case refuses the legacy sed arm's
  relative output — the two refusal classes the leg pins separately.
- Do not cite `factory/common.sh` rows in new entries without re-running the gate's moved-list: the
  house rule is the same-commit re-aim of every citation the shift moves, which is what this commit
  does for its own +13.
- The leg file is sourced by the suite, never executed standalone: it inherits `$HERE`, `$work`,
  `$pass`/`$fail` and ends with `dpn_leg` calls — a top-level `exit` in a sourced leg ends the whole
  suite, and with `exit 0` the gate stays silent-green (issue #50).