# issue-168

## What this branch shipped

- The escalation record for #168 and nothing else: decision entry H-0529 (`factory/DECISIONS/H-0529.md` -- the reviewer-agent grant is a permission change on the harness, the class the ticket, H-0528 and AGENTS.md's four classes all reserve to a person, and the dispatch carried no word from that person), the receipts and ask comments on the issue in H-0285's shape (receipts in their own comment above the ask, each read back from the thread), the `question` label applied through `factory/escalation-label.sh` and read back, and this page. No code, no config change, no agent file, no skill re-point: an honest escalation ships no fix, and the dispatch carried no person's word to ship one.
- What the probes measured on the way (every config shape is quoted inline in the receipts comment on #168, so the probes are re-runnable by recreation): the per-child allow-list is expressible on opencode v2.7.0 in three resolved shapes; the ticket's scoped three-denial child leaves `execute` and `opencode_session_create` allowed -- two of H-0528's three measured doors; the corrected five-denial child closes the family; markdown agent files load from both `.opencode/agent/` and `.opencode/agents/` with `permission:` frontmatter resolving identically to the config-map shape.

## What is still owed

- A human word on #168: the ask carries three options with costs and a recommendation (the corrected grant); the answer arrives as a comment on the issue plus removal of the `question` label, which is what releases the row to the supervisor.
- For whichever option ships: the end-to-end both-directions measurement the receipts name as owed -- a tick under the allow-list shape actually spawning `reviewer` and being refused `general` at the tool surface, the proof shape H-0528 measurement 5 used for the deny side. Resolved rules are not runtime presence.
- Carried forward from NEXT/issue-167-subagent-deny.md, still true: the remaining session verbs (`interrupt`, `move`, `prompt`, `rename`) stay in the tick's runtime, none creating a session; cross-session injection is a separate threat class recorded in H-0528 measurement 8; the shell route to an unbound child (`opencode run --agent build "<denied>"`, `bash -c "<denied>"`) stays open by the table's own design -- closing it is a boundary decision the maintainer owns.

## Constraints a stranger would break

- The pull request carries the record only: do not add the reviewer agent file or the config change to this branch without the human's word on #168 -- that is the parked decision, not an oversight. The record-only pull request is the stranded-branch practice H-0512's superseding note records; the label is what parks the row, not the PR's absence.
- `.opencode/opencode.jsonc` is untouched by this branch; `scripts/check-denies.py` pins each of H-0528's three tool denials (#167's commit message: "pin each denial in the checker"), and any future edit to the agent table must keep those witnesses green and must carry the `*` deny beside any allow (the receipts' binding shape).
- The issue's `question` label parks the row: per docs/factory.md the supervisor logs the row and dispatches no tick while the label is on, and only a person removes it.