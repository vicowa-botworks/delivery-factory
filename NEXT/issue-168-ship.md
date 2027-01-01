# NEXT — `issue-168-ship`, the grant shipping wave: the read-only reviewer child, `H-0530`

## What this branch shipped

- The grant the human answered "Go with option 1" to on #168 (comment 2027-01-01T19:51:20Z, the `question` label read back off before the first write): the read-only `reviewer` child agent (`.opencode/agents/reviewer.md` -- `mode: subagent`, the five denials the receipts measured: edit, bash, question, execute, opencode_session_create), the factory agent's `subagent` permission as the binding table `{"*": "deny", "reviewer": "allow"}` replacing the bare deny, and the adversarial-review skill re-pointed at the child. Decision H-0530, checkpoint `8c2135708`, effect commit carries the `Decision: H-0530` trailer.
- The end-to-end both-directions spawn measurement the #168 receipts named as owed: a fresh tick under the shipping bytes (`opencode --standalone run --auto --agent factory`, MCP fence, this tree) spawned `reviewer` -- allowed, the child reporting the execution tools structurally absent from its toolset -- and was refused `general` with `Permission denied: subagent` at the parent's tool surface. The probe wrote nothing to the tree.
- The witness: `scripts/check-denies.py` now pins the table's both halves, the child file's mode and five denials, in its self-test (mutation controls proven red on throwaway mutation of the real files: bare-deny revert -> three named sentences; dropped `question: deny` -> the file witness names the re-opened door) and in its live ruleset check (the allow-list resolved both directions plus the child's own resolved table).
- What this branch does NOT ship: nothing merged (the supervisor's), no reviewer requested (the supervisor's poke, not the unit's), and the interactive route's other children (`build`, `explore`) are untouched by this grant -- they were never in the factory agent's table.

## What is still owed

- The next tick that runs the adversarial-review skill exercises the grant end-to-end in anger for the first time; if the spawn surface misbehaves there, the measurements in H-0530 are the baseline to compare against.
- Carried forward from NEXT/issue-168.md (the escalation wave), still true: the shell route to an unbound child (`opencode run --agent build "<denied>"`, `bash -c "<denied>"`) stays open by the table's own design -- closing it is a boundary decision the maintainer owns; the remaining session verbs (`interrupt`, `move`, `prompt`, `rename`) stay in the tick's runtime, none creating a session.

## Constraints a stranger would break

- The `subagent` rule is a table, not a bare deny: do not "simplify" it back to `"subagent": "deny"` -- the self-test reddens with three named sentences, and the adversarial-review skill's spawn dies with it. Any new child goes into the table as an allow row beside the `*` deny, with its own agent file witnessed the way `reviewer.md` is.
- H-0529's anchor on `.opencode/skills/adversarial-review/SKILL.md:35` is kept by the retired sentence surviving as a quotation on that line: do not delete or reword line 35's quoted predecessor without re-aiming H-0529 in the same commit.
- `.opencode/opencode.jsonc` deny-list changes remain the user's class (the project rule): this table shipped on the human's explicit word on #168; the next permission change needs its own word, not this one's.