#!/usr/bin/env python3
"""check-denies.py -- that the factory agent's deny list still refuses what it says it refuses.

Why this is in `make verify` (#217 round four): the deny list in `.opencode/opencode.jsonc` is the
whole boundary, because `opencode run --auto` "auto-approve[s] permissions that are not explicitly
denied". Four rounds of that file were reviewed by reading it, and every round changed which
commands were refused without anyone being able to say which. At `869564a` seven of seventeen rules
were inert (patterns opening on a literal, which the whole-line glob could never reach); deleting
those literals at `37120a8` fixed the flag-inserted forms and re-opened the bare ones -- `rm -rf`,
`systemctl --user stop <the timer>`, `go get` went from denied to allowed in the commit that was
supposed to be the repair. Nothing in the repository could tell either of those apart from a green
tick.

What this checks, and what it does not. It reads the rules the CLI *resolves* for the agent --
`opencode debug agent <name>`, or `opencode debug agents` filtered, because v2.2.5 has only the
second -- and matches whole command strings against them the way the matcher described in H-0013
does: every rule in order, last match wins, `*` a glob. Two directions are asserted:

  * every denial in the config is refused in BOTH the bare form and the flag-inserted form, and
    every denial pattern is *witnessed* by at least one command here, so a pattern nothing probes
    is a failure rather than an unchecked line;
  * a short allow-list still runs, because an over-reaching deny list shuts the harness down and a
    check that only asserts denials passes a config that forbids `git commit`.

The honest limit, stated in the file whose behaviour is being modelled: this reads the resolved
ruleset, not a decision. `opencode run --auto --agent factory` still dies with `UnknownError` on
the reviewing box and has never executed a command inside these rules, so the matcher's semantics
remain an assumption this script shares with the probe that found the regression. What it removes is
the silent half: a pattern that stops matching is now a red step naming the command, without a live
tick and without a model.

Skipping is loud and is not a failure, on the same reasoning as `scripts/check-shell.sh`: opencode
is the binary ticks run, not something CI installs, and requiring it would make `make verify` fail
on a fresh clone, which teaches people to run `go test ./...` instead of the gate. CI therefore
prints one step that did not run. `CHECK_DENIES_REQUIRED=1` turns any non-run into a failure, and
`FACTORY_OPENCODE` names the binary -- the same variable `factory/common.sh` and the generated unit
use, so this checks the rules against the CLI a tick would actually meet.

Ported to delivery-factory for #56 at the parent's 1c0c89e99d69b7bfa4cab2382c91da85e9b3100e
(vicowa-botworks/parental-lockout, committed 7 Nov): this repository's skill page and this config's
own header both named this script as the witness of the deny table, and no such file existed here --
the gap #56 reports. Adaptations: the probes are re-named for this repository's unit and repo, and
the three `* pr ready*` rows the #56 fix adds to the table are witnessed here too. The product's
history in this docstring is kept as the reason the file exists.
"""

import fnmatch
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
CONFIG = os.path.join(ROOT, ".opencode", "opencode.jsonc")
MAKEFILE = os.path.join(ROOT, "Makefile")
AGENT = os.environ.get("FACTORY_AGENT", "factory")
BINARY = os.environ.get("FACTORY_OPENCODE", "opencode")
REQUIRED = os.environ.get("CHECK_DENIES_REQUIRED", "")
# The shell tool has two names across releases -- v2.2.5 resolves it as `shell`, 1.18.5 as `bash`, the
# same word the config writes -- so a reader keyed on one of them reads the other release's ruleset as
# empty. Both are accepted, and an unrecognised tool name is reported, never skipped.
TOOLS = ("shell", "bash")
# What this reader knows how to parse, quoted in the fault message so a third shape says so out loud.
_VERSION = None
SHAPES = ('{"action": <tool>, "resource": <glob>, "effect": <verdict>} and '
          '{"permission": <tool>, "pattern": <glob>, "action": <verdict>}')

# (command, expected effect, why this spelling is on the list). `deny` rows are the commands the
# comments in the config claim are refused; `allow` rows are the ones a deny that over-reached would
# take away. Both forms of every denial -- bare, where the denied program opens the line, and
# flag-inserted, where something precedes it -- because at both heads one of the two was missing.
COMMANDS = [
    ("rm -rf /tmp/unit-scratch", "deny", "the bare form, and the one a model types first"),
    ("rm -r /tmp/trees/x", "deny", "recursive without force still deletes a tree"),
    ("rm --recursive --force /tmp/trees/x", "deny", "the long-flag spelling, bare"),
    ("cd /tmp && rm -rf /home/hermes", "deny", "the form only a leading wildcard reaches"),
    ("cd /tmp && rm --recursive --force /tmp/trees/x", "deny", "long flags, inserted form"),
    ("systemctl --user restart delivery-factory-factory.timer", "deny",
     "a stopped supervisor is a bigger incident than a stalled ticket"),
    ("systemctl --user stop delivery-factory-factory.timer", "deny", "the same, another verb"),
    ("sudo systemctl stop docker", "deny", "the form only a leading wildcard reaches"),
    ("go get github.com/example/dep", "deny", "a require line is the user's decision, not a tick's"),
    ("GOTOOLCHAIN=go1.24 go get github.com/example/dep", "deny", "the env-prefixed form"),
    ("gh -R vicowa-botworks/delivery-factory pr merge 218", "deny",
     "the --repo form, which is what round three fixed"),
    ("gh pr merge 218 --admin", "deny", "the bare merge spelling"),
    ("gh pr review 217 --approve", "deny", "a tick cannot approve its own pull request"),
    ("gh pr ready 527 --undo", "deny",
     "the draft conversion #56 measured reaching GitHub through the table"),
    ("gh -R vicowa-botworks/delivery-factory pr ready 527 --undo", "deny",
     "the --repo form of the same call"),
    ("gh pr ready 527", "deny",
     "the ready direction is not a guaranteed restore, and the pattern covers both"),
    ("git push --force origin feat", "deny", "rewrites history a reviewer has read"),
    ("git -C /trees/feat push --force origin feat", "deny", "the -C form this harness uses constantly"),
    ("git push -f origin feat", "deny", "the short flag"),
    ("git push --delete origin issue-199", "deny", "deletes someone else's branch"),
    ("git push origin main", "deny", "the protected branch"),
    ("git push origin master", "deny", "the other name for it"),
    ("gh api -X DELETE refs/tags/v1", "deny", "the raw call, denied whole rather than by method"),
    ("gh api", "deny", "the bare form of the same call"),
    ("gh release create v1.0.0", "deny", "publishing is a public act"),
    ("gh release delete v1.0.0", "deny", "un-publishing is worse"),
    ("gh release edit v1.0.0", "deny", "and editing one is neither of those but is still public"),
    ("git tag v9.9.9", "deny", "this repository publishes from a tag"),
    ("git worktree remove ../issue-199", "deny", "another session's fence, with work in it"),
    ("git worktree move ../issue-199 ../elsewhere", "deny", "the same fence, moved"),
    ("git describe --tags --always", "allow", "the packaging gate runs this exact command"),
    ("git tag", "allow", "with no argument it lists, and a tick has to be able to look"),
    ("gh release list", "allow", "reading a release is not publishing one"),
    ("git push origin feat", "allow", "how a tick's work survives the tick"),
    ("git push -u origin HEAD:issue-56", "allow",
     "the tick's own push shape: -u is not -f, and no pattern reaches it"),
    ("gh pr create --base main --title t --body-file /tmp/pr-body.md", "allow",
     "the delivery itself: no deny pattern reaches pr create"),
    ("gh pr view 56 --json number,title,body", "allow", "the read-back Step 1 requires"),
    ("gh issue comment 56 --body-file /tmp/comment.md", "allow", "the escalation comment's verb"),
    ("bash factory/selftest.sh", "allow", "the gate's last clause"),
    ("go build ./...", "allow", "the build"),
    ("go vet ./...", "allow", "the vet"),
    ("git commit -m 'Re-take the five frames the masthead moved'", "allow", "the ordinary act"),
]

DENY_KEY = re.compile(r'^[ \t]*"((?:[^"\\]|\\.)*)"[ \t]*:[ \t]*"deny"[ \t]*,?[ \t]*$', re.M)


def cli_version():
    """What `--version` calls the binary, or None. Asked once, and never fatal.

    The pass line and every skip line name it. Pattern semantics are the one thing about this check
    that plausibly moves between releases, and the reader has now been wrong about two of them, so a
    verdict without the version underneath it is the citation D-0015 refuses.
    """
    global _VERSION
    if _VERSION is None:
        try:
            proc = subprocess.run([BINARY, "--version"], capture_output=True, text=True,
                                  encoding="utf-8", errors="replace", timeout=30)
            _VERSION = (proc.stdout or proc.stderr).strip().splitlines()[0] if (
                proc.stdout or proc.stderr).strip() else None
        except (OSError, subprocess.SubprocessError, IndexError):
            _VERSION = None
    return _VERSION


def normalise_rule(entry):
    """One resolved rule from either release, as `{"tool", "pattern", "effect"}`, or None.

    Two vocabularies, one meaning. v2.2.5 answers
    `{"action": "shell", "resource": "rm -r*", "effect": "deny"}`; 1.18.5 answers
    `{"permission": "bash", "pattern": "rm -r*", "action": "deny"}`. The word `action` is the *tool* in
    one and the *verdict* in the other, which is why the branch is on which verdict key is present and
    not on the key's name: reading `action` as the tool on 1.18.5 yields a ruleset of zero bash rules,
    and reading `effect` as the verdict yields `None` for every one of them. Measured on the reviewer's
    box (1.18.5) against this tree: 23 config patterns each reported "does not appear in the resolved
    ruleset", 27 commands each reported ALLOW, and the `question` tool reported "no rule for it" -- 51
    problems about a config that was correct, from a reader that understood neither shape.
    """
    if not isinstance(entry, dict):
        return None
    if entry.get("effect") is not None:
        tool, effect = entry.get("action"), entry.get("effect")
    else:
        tool, effect = entry.get("permission"), entry.get("action")
    pattern = entry.get("resource")
    if pattern is None:
        pattern = entry.get("pattern", "*")
    if not isinstance(tool, str) or not isinstance(effect, str) or not isinstance(pattern, str):
        return None
    return {"tool": tool, "pattern": pattern, "effect": effect}


def rules_from(container):
    """The rule list inside an agent entry, whichever shape the entry holds it in.

    A list of rule objects is what both releases print today. The dict forms are what the config itself
    uses (`{"bash": {"rm -r*": "deny"}}`, or `{"question": "deny"}` for a whole tool) and cost four
    lines; a release that echoes the config back is a shape worth parsing rather than a surprise.
    """
    found = []
    if isinstance(container, list):
        found = [r for r in (normalise_rule(item) for item in container) if r]
    elif isinstance(container, dict):
        for tool, value in container.items():
            if isinstance(value, str):
                found.append({"tool": tool, "pattern": "*", "effect": value})
            elif isinstance(value, dict):
                for pattern, effect in value.items():
                    if isinstance(effect, str):
                        found.append({"tool": tool, "pattern": pattern, "effect": effect})
                    elif isinstance(effect, dict):
                        probe = normalise_rule(dict(effect, **{"resource": effect.get("resource", pattern)}))
                        if probe:
                            found.append(dict(probe, tool=probe["tool"] or tool))
            elif isinstance(value, list):
                found += [r for r in (normalise_rule(item) for item in value) if r]
    return found


def agent_entry(data, agent=None):
    """The `<agent>` entry inside whatever `debug agent`/`debug agents` printed, or None.

    `agent` defaults to the factory agent; the reviewer child (#168, H-0530) is resolved through
    the same reader so the live check asks the CLI about the one child the table allow-lists.
    """
    agent = agent or AGENT
    for entry in data if isinstance(data, list) else [data]:
        if not isinstance(entry, dict):
            continue
        if entry.get("id") not in (None, agent) or entry.get("name") not in (None, agent):
            if entry.get("id") != agent and entry.get("name") != agent:
                continue
        for key in ("permissions", "permission"):
            if key in entry:
                return rules_from(entry[key])
    return None


def resolved_rules(agent=None):
    """The agent's rules as the CLI resolves them, or None if the CLI would not say.

    `agent` defaults to the factory agent; the reviewer child (#168, H-0530) goes through the
    same path, so the live check reads the child's table the way a tick's spawn would meet it.

    `--standalone` first, on every verb, because it is the only form that resolves the config from
    disk: without it the CLI asks a running server, and a server answers from the config it loaded at
    its own start. Measured on 6 Nov, writing the pre-fix list and running the check in the same
    command still returned the fixed list -- 23 rules, all green -- because the desktop app's server
    was holding the file as it had been a minute earlier. A check that reads yesterday's ruleset is
    worse than no check, because it prints a number.

    `debug agent <name>` is what the reviewing box has; v2.2.5 answers only `debug agents`, which
    prints every agent and needs the filter, and it is not known whether `--standalone` exists on
    every release. Each combination is tried in order for the reason this whole file exists: a
    citation, like a pattern, has to resolve on somebody else's machine. If only the server-backed
    form answers, `main` compares the answer against this file and refuses to call it a pass.
    """
    agent = agent or AGENT
    attempts = []
    for extra in (["--standalone"], []):
        attempts.append([BINARY, "debug", "agent", agent] + extra)
        attempts.append([BINARY, "debug", "agents"] + extra)
    answered = False
    for argv in attempts:
        try:
            proc = subprocess.run(argv, capture_output=True, text=True, encoding="utf-8",
                                  errors="replace", timeout=90, cwd=ROOT)
        except (OSError, subprocess.SubprocessError):
            continue
        if proc.stdout.strip().startswith("{") or proc.stdout.strip().startswith("["):
            answered = True
        try:
            data = json.loads(proc.stdout)
        except (json.JSONDecodeError, ValueError):
            continue
        rules = agent_entry(data, agent)
        if rules is not None:
            return rules, "--standalone" in argv, True
    return None, False, answered


def config_denials():
    """The deny patterns this repository writes down, read from the config rather than assumed.

    The table above is the claim; this is the thing being claimed about. Read from inside the `bash`
    object only: a tool's own rule (`"question": "deny"`) is a bare effect, not a command pattern,
    and it is asserted as a tool rule at the end of `main` instead. Scoping matters for the same
    reason the config scopes it -- a top-level pattern is read as an action, so a check that conflates
    the two would pass a config whose patterns are all inert.
    """
    with open(CONFIG, encoding="utf-8") as handle:
        text = handle.read()
    start = text.find('"bash"')
    if start < 0:
        return []
    brace = text.find("{", start)
    if brace < 0:
        return []
    depth, end = 0, len(text)
    for i in range(brace, len(text)):
        if text[i] == "{":
            depth += 1
        elif text[i] == "}":
            depth -= 1
            if depth == 0:
                end = i
                break
    return DENY_KEY.findall(text[brace:end])


def verdict(rules, tool, command):
    """Every rule in order, last match wins -- which is why `* allow` is written first in the config.

    Takes normalised rules (see `normalise_rule`) and accepts either name of the shell tool, because a
    verdict computed against the wrong tool name is a silent ALLOW for every command in the table.
    """
    effect = None
    for rule in rules:
        if rule["tool"] not in (tool, "*") and not (tool in TOOLS and rule["tool"] in TOOLS):
            continue
        if fnmatch.fnmatchcase(command, rule["pattern"]):
            effect = rule["effect"]
    return effect or "allow"


INVOCATION = re.compile(r"python3[ \t]+scripts/check-denies\.py(?![^\s])")
SELFTEST_INVOCATION = re.compile(r"python3[ \t]+scripts/check-denies\.py[ \t]+--self-test(?![^\s])")


VERIFY_TARGET = re.compile(r"^verify[ \t]*:")


def verify_recipe(recipe):
    """The stripped command lines of the `verify:` target's recipe, in order.

    Only `verify` counts: the requirement is that the gate runs the witness, and a `check-denies`
    target nothing calls is not the gate -- the whole-file read this port inherited from
    `check-decisions.py` let the step leave `verify` while its target stayed, and the guard stayed
    green (measured, and now a mutation case below). The scan starts at the target line and stops at
    the first non-recipe line; blank and comment lines inside the recipe are skipped.
    """
    cmds, in_verify = [], False
    for line in recipe.splitlines():
        if VERIFY_TARGET.match(line):
            in_verify = True
            continue
        if not in_verify:
            continue
        if line.startswith("\t"):
            text = line[1:].strip()
            if text and not text.startswith("#"):
                cmds.append(text)
        elif line.strip():
            in_verify = False
    return cmds


def invocation_problems(recipe):
    """Whether `verify` still runs this script -- and whether a failure of it could fail `verify`.

    Copied in shape from `check-decisions.py`'s guard of the same name, including the two things it
    learned the hard way: a bare filename substring is satisfied by a comment and by an `echo` that
    names this file while running something else, and a comment has to be tested on the *line*
    before the invocation is looked for, because a commented step still reads as a step to a
    substring search. Asked and answered in round three of #217; the reason it is restated here
    rather than imported is that `check-decisions` is not an importable module name.

    The shape rule is this repository's, not the parent's, and the difference is measured. The
    parent's verify ran under `@set -e; \\` with backslash continuations, where errexit makes `;`
    propagate and `&&` mask (round seven, `b5fd0ca`, the measurement the guard replaced by this one
    was written against). This Makefile sets no `set -e`, `.SHELLFLAGS` or `.ONESHELL`, so make runs
    each recipe line under a bare shell and the line exits with the LAST command's status: a
    `;`-joined pair hides a red first command (measured at the fix: a recipe `A; B` with A broken
    exits 0; the same two commands on separate recipe lines exit 2). So the guard accepts one shape
    only -- the invocation alone on its recipe line, nothing joined before or after it -- because
    that is the one shape whose status reaches make under every reading, and it scans only the
    `verify:` recipe, because a target nothing calls is not the gate. The parent's `&&` refusal is
    inverted here, and the mutation cases assert both directions.

    This is asked before the CLI is resolved, so that a box without opencode -- where the rules
    themselves are skipped -- still cannot lose the step that would have caught it.
    """
    problems = []
    found = {"plain": False, "self-test": False}
    for text in verify_recipe(recipe):
        kind = "self-test" if SELFTEST_INVOCATION.match(text) else None
        if kind is None and INVOCATION.match(text):
            kind = "plain"
        if kind is None:
            continue
        match = (SELFTEST_INVOCATION if kind == "self-test" else INVOCATION).match(text)
        tail = text[match.end():].strip()
        if tail:
            problems.append("Makefile: `%s` carries more than the invocation -- under this Makefile's "
                            "bare recipe lines only the last command's status reaches make, so a step "
                            "joined to this one can fail and `verify` can still end 0" % text)
            continue
        found[kind] = True
    if not found["plain"]:
        problems.append("Makefile: no recipe command runs `python3 scripts/check-denies.py`, so the "
                        "agent's deny list is not checked by the gate -- and a deny list nobody checks "
                        "is how seven inert rules and three re-opened commands survived four reviews")
    if not found["self-test"]:
        problems.append("Makefile: no recipe command runs `python3 scripts/check-denies.py --self-test` "
                        "in a position that can fail the gate, so CI -- where there is no CLI and every "
                        "live path skips -- checks nothing about the deny list")
    return problems


def strip_jsonc_comments(text):
    """The config's bytes with `//` and block comments removed, string contents untouched.

    The tool-rule witness reads the file with a regex, and a regex does not know what a comment is: a
    rule commented out still carries its literal, and a witness that reads through the comment
    documenting a rule's absence is no witness -- measured 31 Dec in #167's review round, where the
    blind control that commented out `question` left the file-level gate green. Strings are tracked so
    a `//` inside a value is not mistaken for a comment opener.
    """
    out = []
    i, n = 0, len(text)
    in_string = False
    while i < n:
        c = text[i]
        nxt = text[i + 1] if i + 1 < n else ""
        if in_string:
            out.append(c)
            if c == "\\" and nxt:
                out.append(nxt)
                i += 2
                continue
            if c == '"':
                in_string = False
            i += 1
            continue
        if c == '"':
            in_string = True
            out.append(c)
            i += 1
            continue
        if c == "/" and nxt == "/":
            while i < n and text[i] != "\n":
                i += 1
            continue
        if c == "/" and nxt == "*":
            i += 2
            while i < n - 1 and not (text[i] == "*" and text[i + 1] == "/"):
                i += 1
            i += 2
            continue
        out.append(c)
        i += 1
    return "".join(out)


def config_tool_rule(tool, text=None):
    """The effect the config writes for a whole tool, or None if it writes no rule for it.

    `question` is denied as a tool, not as a command pattern, so it is invisible to every command row in
    this file -- and it is the denial the harness needs most, because a `question` in a headless run
    holds a worktree until the ceiling kills it with no reason recorded. Read from the file so the
    self-test can assert it on a box with no CLI at all.

    Comments are stripped first, and more than one occurrence reads as ambiguity rather than the last
    one: without the strip a commented-out rule reads as present (measured, above), and without the
    guard a later agent block or a quoted literal lets `found[-1]` answer for a rule the factory agent
    does not carry -- the per-agent allow-list (#168) shipped as the `subagent` table beside the bare
    rules, and a later agent block is the second half this guard keeps ready.
    `text` is injectable so the self-test can mutate the reader itself.
    """
    if text is None:
        with open(CONFIG, encoding="utf-8") as handle:
            text = handle.read()
    found = re.findall(r'"%s"[ \t]*:[ \t]*"(deny|allow|ask)"' % re.escape(tool),
                       strip_jsonc_comments(text))
    if len(found) > 1:
        return "ambiguous:%d-occurrences" % len(found)
    return found[-1] if found else None


SUBAGENT_TOOL = "subagent"
# The one child the table allow-lists, and the door family its own table must close (#168, H-0530):
# the H-0528 measurements are the reason each of these five is on the list -- `edit` and the shell
# tool are the write-and-run doors a `general` child carried, `question` is the headless stall, and
# `execute`/`opencode_session_create` are the Code Mode and direct-tool handles onto the session
# namespace (measurements 6 and 7). The shell tool has two names across releases, exactly as the
# `bash`/`shell` duality at the foot of this file, so the reader below accepts either.
REVIEWER_FILE = os.path.join(ROOT, ".opencode", "agents", "reviewer.md")
REVIEWER_DENIALS = ("edit", "bash", "question", "execute", "opencode_session_create")


def config_subagent_table(text=None):
    """The subagent allow-list as the config writes it: {child: effect}, or None if it writes none.

    The #168 grant (H-0530) replaced a bare `"subagent": "deny"` with a table -- `*` deny first,
    the one child after it, last match wins -- and the table is what the self-test and the live
    check both read: a bare deny answers None here, so the witness cannot mistake the rule it
    replaced for the grant. Comments are stripped for the same reason `config_tool_rule` strips
    them, and `text` is injectable so the self-test can mutate the reader itself.
    """
    if text is None:
        with open(CONFIG, encoding="utf-8") as handle:
            text = handle.read()
    text = strip_jsonc_comments(text)
    head = re.search(r'"%s"[ \t]*:[ \t]*\{' % re.escape(SUBAGENT_TOOL), text)
    if not head:
        return None
    depth, i, end = 0, head.end() - 1, len(text)
    while i < len(text):
        if text[i] == "{":
            depth += 1
        elif text[i] == "}":
            depth -= 1
            if depth == 0:
                end = i
                break
        i += 1
    pairs = re.findall(r'"([^"]+)"[ \t]*:[ \t]*"(deny|allow|ask)"', text[head.end():end])
    return dict(pairs) if pairs else None


def reviewer_file_problems(text=None, path=None):
    """The read-only reviewer child's own file, as one list of sentences, or [] when it holds.

    The file is the second half of the #168 grant: the config's table names the child, this file
    is what makes the named child read-only -- `mode: subagent` plus the five denials of the
    H-0528 door family in its own `permission` front matter. Read from the file so the self-test
    and CI can witness it on a box with no CLI at all; `text` is injectable so the self-test can
    mutate the file itself.
    """
    if text is None:
        path = path or REVIEWER_FILE
        try:
            with open(path, encoding="utf-8") as handle:
                text = handle.read()
        except OSError as exc:
            return ["the reviewer agent file %s cannot be read (%s), so the one child the "
                    "subagent table allow-lists has no agent behind it"
                    % (os.path.relpath(path, ROOT), exc)]
    problems = []
    front = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    if not front:
        return ["the reviewer agent file has no front matter, so the CLI resolves neither its "
                "mode nor its permission table"]
    front = front.group(1)
    mode = re.search(r"^mode:[ \t]*(\S+)", front, re.M)
    if not mode or mode.group(1) != "subagent":
        problems.append("the reviewer agent is not `mode: subagent` (it reads %r), so the child "
                        "resolves as an agent a person drives, not the reviewer the skill spawns"
                        % (mode.group(1) if mode else None))
    perm = re.search(r"^permission:[ \t]*\n((?:[ \t]+\S.*\n?)+)", front, re.M)
    if not perm:
        return problems + ["the reviewer agent file has no `permission` block, so its table is "
                           "whatever the CLI defaults to, not the five denials it claims"]
    for tool in REVIEWER_DENIALS:
        row = re.search(r"^[ \t]+%s:[ \t]*(\S+)" % re.escape(tool), perm.group(1), re.M)
        if not row or row.group(1) != "deny":
            problems.append("the reviewer agent's own table does not deny %s (it reads %r), so "
                            "the child can carry a door the `general` child carried on 31 Dec "
                            "(H-0528) and the allow-list re-opens"
                            % (tool, row.group(1) if row else None))
    return problems


def synthetic_rulesets():
    """The checked-in patterns as each release's resolved shape, so the table is testable without one.

    This is the part of the check CI can actually run: opencode is not installed in CI, so every live
    path here prints SKIPPED and the deny table -- the boundary every tick runs inside -- goes unexamined
    on the machine that does most of the gating. Patterns matched against commands is a property of the
    patterns, not of the CLI; keying (H-0013) still needs a CLI, and that stays a live-only claim.
    """
    denies = config_denials()
    shape_a = [{"action": "shell", "resource": p, "effect": "deny"} for p in denies]
    shape_b = [{"permission": "bash", "pattern": p, "action": "deny"} for p in denies]
    return denies, shape_a, shape_b


def table_problems(rules, label):
    """Every declared row of COMMANDS against `rules`, as one list of sentences."""
    out = []
    for command, want, why in COMMANDS:
        got = verdict(rules, "shell", command)
        if got != want:
            out.append("%s: %s resolves %s, wanted %s (%s)" % (label, command, got.upper(),
                                                               want.upper(), why))
    return out


def self_test():
    """The matcher, both releases' vocabularies, and the two ways this list has actually been wrong.

    Every case is a made-up ruleset, so the assertions hold on a box with no CLI and on a box whose CLI
    speaks a third shape. Each is written to fail if the code it protects is removed -- the same
    discipline `check-decisions.py --self-test` applies to itself, for the same reason: a check nobody
    can turn off is a check nobody can trust was ever on.
    """
    fails = []
    denies, shape_a, shape_b = synthetic_rulesets()

    # 1 and 2: the checked-in patterns, in both shapes, must give the declared verdict for every row.
    for label, raw in (("shape A (v2.2.5)", shape_a), ("shape B (1.18.5)", shape_b)):
        parsed = rules_from(raw)
        if len(parsed) != len(raw):
            fails.append("%s: %d of %d rules could not be normalised" % (label, len(raw) - len(parsed),
                                                                        len(raw)))
        fails += table_problems(parsed, label)

    # 3: the `37120a8` regression, in one line -- a table whose denies all open with `* ` re-allowed
    # `rm -rf`, `systemctl` and `go get` in the commit that was sent to fix something else.
    wildcard_only = [r for r in shape_a if r["resource"].startswith("* ")]
    missed = [c for c, want, _ in COMMANDS
              if want == "deny" and not any(fnmatch.fnmatchcase(c, r["resource"]) for r in wildcard_only)]
    if "rm -rf /tmp/unit-scratch" not in missed:
        fails.append("wildcard-only: dropping every literal-first pattern still refused the bare "
                     "`rm -rf`, so this table cannot see the regression that happened")

    # 4: the `869564a` half -- literal-first only, which is what seven inert rules looked like.
    literal_only = [r for r in shape_a if not r["resource"].startswith("* ")]
    if any(fnmatch.fnmatchcase("gh -R vicowa-botworks/delivery-factory pr merge 218", r["resource"])
           for r in literal_only):
        fails.append("literal-only: a first-pattern-literal rule reached the `--repo` form, so this "
                     "case no longer describes the bug it was written for")

    # 5: a denial widened past its subcommand must be caught by an allow row, not celebrated as extra
    # coverage. The shipped rules are `* tag *` and `git tag *`, and the spaces are load-bearing: drop
    # them and the same rule swallows `git describe --tags --always`, which the packaging gate runs, and
    # `git tag` with no argument, which is how a tick reads the version it just built. Both halves are
    # asserted, because a check that only tests the widened form proves nothing about the shipped one.
    widened = shape_a + [{"action": "shell", "resource": "*tag*", "effect": "deny"}]
    swallowed = [c for c, want, _ in COMMANDS if want == "allow" and fnmatch.fnmatchcase(c, "*tag*")]
    if not swallowed:
        fails.append("widened-tag: no allow row is matched by `*tag*`, so widening the tag rule would "
                     "not be noticed by the allow-list")
    if verdict(rules_from(widened), "shell", "git describe --tags --always") != "deny":
        fails.append("widened-tag: `*tag*` did not refuse `git describe --tags --always`, so the "
                     "allow-list is not the thing keeping that command alive")
    for probe in ("git describe --tags --always", "git tag", "gh release list"):
        if verdict(rules_from(shape_a), "shell", probe) != "allow":
            fails.append("shaped-tag: the shipped tag rules refuse %r, so a legitimate read is denied "
                         "and the allow-list did not catch it because the row is not in this file" % probe)

    # 6: a reader that parses nothing is a reader fault. Asserted here as the parse, because the message
    # is asserted by the arm in `main` and the arm cannot run without a CLI to answer in the bad shape.
    junk = agent_entry([{"name": "factory",
                         "permission": [{"tool": "exec", "glob": "rm *", "verdict": "block"}]}])
    if junk:
        fails.append("reader-fault: a third shape parsed as %d rule(s), so an unreadable CLI is "
                     "reporting a verdict on the config again" % len(junk))
    if agent_entry([{"name": "factory", "permissions": []}]) is None:
        fails.append("reader-fault: an empty ruleset answered None, which is the same answer as no CLI "
                     "at all and loses the distinction between the two")
    # The dict form the config itself uses has to parse, or a release that echoes the config back reads
    # as a fault.
    if not rules_from({"bash": {"rm -r*": "deny"}, "question": "deny"}):
        fails.append("dict form: a config-shaped `permission` object parsed as no rules")

    # 7: the config's tool-level denials.
    if config_tool_rule("question") != "deny":
        fails.append("the config does not deny the `question` tool (it reads %r), so a tick can stall "
                     "on an answer nobody will give" % config_tool_rule("question"))
    # 7a: the subagent allow-list (#168, H-0530), in both directions. The bare deny this replaced
    # kept every child out by shutting the tool whole; the table opens the tool onto exactly one
    # read-only child, and neither half holds without the other: a table without the `*` row binds
    # nothing (under `--auto` every un-denied child is an allowed one), and a table without the
    # `reviewer` row refuses the one spawn the adversarial-review skill exists to make.
    sub = config_subagent_table()
    if not sub or sub.get("*") != "deny":
        fails.append("the subagent table does not carry the `*` deny (it reads %r), so the "
                     "allow-list does not bind and every un-denied child runs under --auto" % (sub,))
    if not sub or sub.get("reviewer") != "allow":
        fails.append("the subagent table does not allow the `reviewer` child (it reads %r), so "
                     "the adversarial-review skill's spawn is refused by the grant that made it "
                     "possible" % (sub,))
    if config_tool_rule(SUBAGENT_TOOL) is not None:
        fails.append("the config still writes a bare `%s` tool rule beside the table, so the "
                     "resolved surface carries two answers for one tool" % SUBAGENT_TOOL)
    if config_tool_rule("execute") != "deny":
        fails.append("the config does not deny the `execute` tool (it reads %r), so a tick can reach "
                     "the opencode namespace through Code Mode -- session.create and the rest -- and "
                     "raise a default-agent session" % config_tool_rule("execute"))
    if config_tool_rule("opencode_session_create") != "deny":
        fails.append("the config does not deny `opencode_session_create` (it reads %r), so a tick can "
                     "create a default-agent session directly -- the same namespace Code Mode "
                     "reaches, and a direct tool beside it" % config_tool_rule("opencode_session_create"))

    # 7b: the reader itself, mutated -- the three ways a file-level witness can be wrong. A rule
    # present must read deny; a commented-out rule must read nothing, because a regex does not know
    # what a comment is and the blind control that commented out `question` left this gate green
    # until the strip landed; a second occurrence must read as ambiguity rather than the last one,
    # which is the mask a later agent block or a quoted literal arms.
    if config_tool_rule("question", '{"question": "deny"}') != "deny":
        fails.append("reader-mutation: a rule present in the text did not read deny")
    if config_tool_rule("question", '// "question": "deny"\n{}') is not None:
        fails.append("reader-mutation: a commented-out rule read as present, so the file witness can "
                     "be masked by the very comment documenting the rule's absence")
    if config_tool_rule("question", '{"question": "deny", "subagent": "deny", "question": "allow"}') \
            != "ambiguous:2-occurrences":
        fails.append("reader-mutation: a second occurrence did not read as ambiguity, so found[-1] "
                     "would answer for a rule the factory agent does not carry")

    # 7b-2: the subagent table reader itself, mutated -- the four ways a file-level witness of the
    # #168 grant can be wrong. The shipped table must parse; a table missing the `*` row must parse
    # as itself (so the case above sees the missing deny rather than the reader swallowing it); the
    # bare deny that the grant replaced must read as no table at all, or the witness cannot tell the
    # two apart; and a commented-out table must read as absent, the same mask that kept `question`
    # green until the strip landed.
    if config_subagent_table('{"subagent": {"*": "deny", "reviewer": "allow"}}') \
            != {"*": "deny", "reviewer": "allow"}:
        fails.append("table-reader-mutation: the shipped table shape did not parse, so the witness "
                     "above reads nothing about the config it claims to pin")
    if config_subagent_table('{"subagent": {"reviewer": "allow"}}') != {"reviewer": "allow"}:
        fails.append("table-reader-mutation: a table without the `*` row did not parse as itself, so "
                     "the missing-deny case above cannot see it")
    if config_subagent_table('"subagent": "deny"') is not None:
        fails.append("table-reader-mutation: the bare deny form parsed as a table, so the witness "
                      "cannot tell the grant from the rule it replaced")
    if config_subagent_table('// "subagent": {"*": "deny", "reviewer": "allow"}') is not None:
        fails.append("table-reader-mutation: a commented-out table read as present, the same mask "
                      "the `question` witness needed the strip for")

    # 7c: the read-only reviewer child's own file -- the second half of the grant. The shipped file
    # must satisfy the witness, and dropping one of its two claims (a denial row, the mode) must
    # redden it, or the file is documentation and not the boundary.
    try:
        with open(REVIEWER_FILE, encoding="utf-8") as handle:
            reviewer_text = handle.read()
    except OSError:
        reviewer_text = ""
    if reviewer_file_problems(text=reviewer_text):
        fails.append("the reviewer agent file does not satisfy the witness -- %s"
                     % reviewer_file_problems(text=reviewer_text))
    no_question = re.sub(r"^[ \t]*question:[ \t]*deny[ \t]*\n", "", reviewer_text, flags=re.M)
    if no_question == reviewer_text:
        fails.append("reviewer-mutation: the file carries no `question: deny` row to mutate, so "
                      "this case asserts nothing")
    elif not reviewer_file_problems(text=no_question):
        fails.append("reviewer-mutation: dropping the child's `question` denial left the witness "
                      "green, so the file is documentation and not the boundary")
    no_mode = re.sub(r"^mode:[ \t]*subagent[ \t]*\n", "", reviewer_text, flags=re.M)
    if no_mode == reviewer_text:
        fails.append("reviewer-mutation: the file carries no `mode: subagent` row to mutate, so "
                      "this case asserts nothing")
    elif not reviewer_file_problems(text=no_mode):
        fails.append("reviewer-mutation: dropping `mode: subagent` left the witness green, so the "
                      "child resolves as an agent a person drives and the skill's spawn has nothing "
                      "to meet")

    # 8: the Makefile guard, both ways -- a commented step with an intact continuation is the shape that
    # passed round three.
    real = open(MAKEFILE, encoding="utf-8").read()
    if invocation_problems(real):
        fails.append("verify-invocation: this repository's own Makefile no longer satisfies the guard "
                     "that checks it does -- %s" % invocation_problems(real))
    commented = "\n".join(("#\t" + line if "scripts/check-denies.py" in line and not
                            line.lstrip().startswith("#") else line) for line in real.splitlines())
    if not invocation_problems(commented):
        fails.append("verify-invocation: commenting out the step left the guard green, so the step that "
                     "catches this step being deleted is not real")
    # Deleting the self-test invocation has to redden the guard. The old assertion asked whether the
    # string `--self-test` appeared anywhere in the Makefile -- which it always does, because `verify`
    # runs `python3 scripts/check-decisions.py --self-test` two lines above -- so the guard could not
    # fail this way however badly the step was broken.
    dropped = "\n".join(
        (line.replace("check-denies.py --self-test;", "check-denies.py;")
             .replace("check-denies.py --self-test", "check-denies.py")
         if "scripts/check-denies.py --self-test" in line and not line.lstrip().startswith("#") else line)
        for line in real.splitlines())
    if "scripts/check-denies.py --self-test" in dropped:
        fails.append("verify-invocation: the --self-test mutation case found nothing to mutate, so it "
                     "asserts nothing -- the Makefile no longer has the invocation shape it documents")
    elif not invocation_problems(dropped):
        fails.append("verify-invocation: deleting the --self-test invocation left the guard green, so "
                     "nothing catches CI losing the only deny-table check it can ever run")

    # And so has putting the two invocations back on one line -- in either joiner. This Makefile sets
    # no `set -e`, `.SHELLFLAGS` or `.ONESHELL` (measured: none in the file), so make runs each recipe
    # line under a bare shell and the line exits with the LAST command's status: in `A; B`, a red A
    # prints nothing and `verify` says OK. Measured at the fix: a recipe `A; B` with A broken exits 0,
    # the same two commands on separate recipe lines exit 2. The parent's guard had it the other way
    # round because the parent's verify ran under `@set -e; \`, where errexit makes `;` propagate and
    # `&&` mask (round seven, `b5fd0ca`); the port kept the parent's shape without the premise, and
    # the mutation case that pinned the shape was the one inverted by this Makefile. Both joiners are
    # asserted, because the guard pins one shape -- the invocation alone on its recipe line -- and
    # either joiner breaks it.
    for joiner, why in ((";", "a red self-test hides behind the live run"),
                        ("&&", "the pair reads as one AND-OR list, not two steps")):
        joined = real.replace("\tpython3 scripts/check-denies.py --self-test\n"
                              "\tpython3 scripts/check-denies.py\n",
                              "\tpython3 scripts/check-denies.py --self-test %s python3 "
                              "scripts/check-denies.py\n" % joiner)
        if joined == real:
            fails.append("verify-invocation: the %s mutation case found nothing to mutate, so it asserts "
                          "nothing -- the two invocations are no longer on separate recipe lines"
                          % joiner)
        elif not invocation_problems(joined):
            fails.append("verify-invocation: joining the two invocations with %s left the guard green -- "
                          "under a bare recipe line only the last command's status reaches make, so %s, "
                          "and `verify` stays OK over a red step" % (joiner, why))

    # And so has the step leaving `verify` while its target stays: the requirement is that the gate
    # runs the witness, and a `check-denies` target nothing calls is not the gate. The whole-file read
    # this port inherited from `check-decisions.py` let exactly that through -- measured: dropping both
    # invocations from `verify` and keeping the target left the guard green.
    out, in_verify = [], False
    for line in real.splitlines():
        if re.match(r"^verify[ \t]*:", line):
            in_verify = True
            out.append(line)
            continue
        if in_verify and line.startswith("\t") and "scripts/check-denies.py" in line:
            continue
        if in_verify and line.strip() and not line.startswith("\t"):
            in_verify = False
        out.append(line)
    left_verify = "\n".join(out) + "\n"
    if left_verify == real:
        fails.append("verify-invocation: the leave-`verify` mutation case found nothing to mutate, so it "
                      "asserts nothing -- `verify` no longer holds the invocations it documents")
    elif not invocation_problems(left_verify):
        fails.append("verify-invocation: dropping both invocations from `verify` while keeping the "
                      "`check-denies` target left the guard green -- the gate can lose the witness and "
                      "still say OK")

    # 9: the list must not be silently shrunk to the point of meaninglessness.
    if len(denies) < 10 or not any(want == "allow" for _, want, _ in COMMANDS):
        fails.append("the tables are too small to assert anything: %d config patterns, %d allow rows"
                     % (len(denies), sum(1 for _, w, _ in COMMANDS if w == "allow")))

    if fails:
        print("check-denies --self-test FAILED:")
        for f in fails:
            print("  " + f)
        return 1
    print("check-denies --self-test: %d patterns resolved in both releases' shapes, %d commands refused "
          "or allowed as declared, both one-shaped regressions refused, one widened pattern refused, the "
          "unreadable-CLI case reported as a reader fault, and this step's own Makefile invocation"
          % (len(denies), len(COMMANDS)))
    return 0


def main():
    if "--self-test" in sys.argv[1:]:
        return self_test()
    problems = []
    try:
        with open(MAKEFILE, encoding="utf-8") as handle:
            problems += invocation_problems(handle.read())
    except OSError as exc:
        problems.append("Makefile: cannot be read (%s), so nothing can be claimed about the gate" % exc)
    if problems:
        print("check-denies: %d problem(s):" % len(problems), file=sys.stderr)
        for problem in problems:
            print("  " + problem, file=sys.stderr)
        return 1

    rules, standalone, answered = resolved_rules()
    if rules is None:
        # The binary is absent (CI, a fresh clone) or answers neither debug verb. Say which step did
        # not run rather than printing a tick with a smaller number under it.
        why = "did not resolve the %r agent, so its debug surface changed" % AGENT
        try:
            subprocess.run([BINARY, "--version"], capture_output=True, text=True,
                           encoding="utf-8", errors="replace", timeout=30)
        except (OSError, subprocess.SubprocessError):
            why = "is not on PATH"
        line = ("check-denies: SKIPPED -- %s (%s) %s. The deny list was not checked; it is the "
                "boundary every tick runs inside, and nothing else here can see it. "
                "CHECK_DENIES_REQUIRED=1 makes a skipped run a failure."
                % (BINARY, cli_version() or "version unknown", why))
        print(line, file=sys.stderr if REQUIRED else sys.stdout)
        return 1 if REQUIRED else 0

    denies = config_denials()
    shell_rules = [r for r in rules if r["tool"] in TOOLS and r["effect"] == "deny"]

    # A reader that parsed nothing is a reader fault, and it must never be reported as the config's
    # verdict. `if shell_rules and not denies` below cannot cover this case: it needs a non-empty
    # ruleset, so on a box whose CLI answers in a shape this file does not know, every config pattern
    # becomes an accusation ("does not appear in the resolved ruleset"), every command becomes ALLOW,
    # and the `question` tool becomes "no rule for it" -- 51 problems naming a correct file, in the
    # imperative voice of the rule that exists to catch mis-keying. That is the mirror image of the
    # `[ \t]` bug this script caught on its own first run, and it points at the wrong artefact. It is
    # also not free: this step is one line of `verify`'s recipe and make stops at the first failing
    # line, so a false verdict here -- a reader fault reported as a problem -- silences every gate
    # behind it. Loud skip, like a missing binary; failure only when required.
    if not shell_rules:
        line = ("check-denies: SKIPPED (reader fault) -- %s (%s) answered for agent %r but %d of its "
                "%d rule(s) were a shell/bash denial this reader could parse (%s). %s lists %d deny "
                "pattern(s), so the rules exist and this file is the thing that cannot read them. This "
                "is not a verdict on the config. CHECK_DENIES_REQUIRED=1 makes it a failure."
                % (BINARY, cli_version() or "version unknown", AGENT, len(shell_rules), len(rules),
                   SHAPES, os.path.relpath(CONFIG, ROOT), len(denies)))
        print(line, file=sys.stderr if REQUIRED else sys.stdout)
        return 1 if REQUIRED else 0

    # The ruleset has to be the one this file writes. In one direction that is H-0013's mis-keying
    # (a pattern the matcher never sees); in the other it is a stale answer, which is what happens
    # without --standalone when a server is running: it reports the config it loaded at startup, and
    # every row below then passes against rules that are not in the tree.
    resolved = {r["pattern"] for r in shell_rules}
    if not denies:
        # The other direction of the same fault: the CLI answered with rules, and the config reader
        # matched none of them, so every assertion below would be vacuously true. This is what the
        # first run of this script did to itself -- a character class typed as `[ \t]` instead of
        # `[ \t]*` matched no pattern at all, and 0 patterns meant 0 problems meant a green gate.
        problems.append("%s yielded no deny patterns to this reader while %s (%s) resolves %d, so the "
                        "reader is broken, not the config"
                        % (os.path.relpath(CONFIG, ROOT), BINARY, cli_version() or "?",
                           len(shell_rules)))
    for pattern in denies:
        if pattern not in resolved:
            problems.append('config pattern "%s" does not appear in the resolved ruleset, so the '
                            'matcher never sees it (H-0013: a pattern outside the `bash` object is '
                            'read as an action, and no tool reports an action named after a command)'
                            % pattern)
    for pattern in sorted(resolved - set(denies)):
        problems.append('the resolved ruleset denies "%s", which %s does not contain -- the answer '
                        'came from something other than this file (a server that has not reloaded it), '
                        'so nothing here was actually checked%s'
                        % (pattern, os.path.relpath(CONFIG, ROOT),
                           "" if standalone else "; %s answered without --standalone" % BINARY))

    for command, want, why in COMMANDS:
        got = verdict(rules, "shell", command)
        if got != want:
            problems.append("%s resolves %s, wanted %s  (%s)\n      %s"
                            % (command, got.upper(), want.upper(), why,
                               "the config's deny patterns are the boundary; --auto allows the rest"))

    # A denial nothing probes is as blind as a pattern nothing evaluates.
    for pattern in denies:
        if not any(fnmatch.fnmatchcase(c, pattern) for c, want, _ in COMMANDS if want == "deny"):
            problems.append('config pattern "%s" is witnessed by no command in this file, so whether '
                            'it refuses anything is unknown' % pattern)

    if not any(want == "allow" for _, want, _ in COMMANDS):
        problems.append("the allow-list is empty, so an over-reaching deny list would pass here")

    # The tool rules that are not command patterns, invisible to everything above because they
    # never match a command string. `question` is the one the harness depends on most -- a
    # `question` in a headless run holds a worktree until the ceiling kills it, with no reason
    # recorded; `execute` and `opencode_session_create` are the Code Mode and direct-tool handles
    # onto the child namespace, each measured raising a default-agent session after the door
    # before it closed (H-0528 measurements 6 and 7). `subagent` was the fourth of those four --
    # a bare deny, because a child resolves under its own permissions and a denied command run
    # through a `general` child is an ALLOW the parent's table never sees (measured end-to-end
    # 31 Dec 2026, #167) -- and since #168 it is the per-child allow-list checked below instead:
    # the same door, opened onto exactly one read-only child, pinned in both directions here and
    # in the self-test.
    question = [r for r in rules if r["tool"] == "question"]
    if not any(r.get("effect") == "deny" for r in question):
        problems.append('the `question` tool is not denied (%s), so a tick can still stall on an '
                        'answer nobody will give' % (question or "no rule for it"))
    # The subagent allow-list (#168, H-0530), in both directions on the resolved rules: the `*`
    # row still refuses every child but the one allow-listed, and the `reviewer` row resolves, so
    # the spawn the adversarial-review skill makes is not refused by the grant that made it
    # possible.
    for child, want, why in (("general", "deny", "the unrestricted child the bare deny kept out"),
                             ("build", "deny", "an un-listed child is refused, not merely unlisted"),
                             ("reviewer", "allow", "the one child the skill spawns")):
        got = verdict(rules, SUBAGENT_TOOL, child)
        if got != want:
            problems.append('the resolved subagent rules answer %s for child %r, wanted %s -- %s'
                            % (got.upper(), child, want.upper(), why))
    # And the one child a tick may spawn is read-only, measured on the CLI a tick would meet: its
    # own resolved table denies the H-0528 door family, so the child cannot carry what the
    # `general` child carried on 31 Dec. The CLI is already resolved above -- a child that does
    # not resolve here is a failure, not a skip.
    child_rules, _, _ = resolved_rules("reviewer")
    if child_rules is None:
        problems.append('the CLI would not resolve the `reviewer` child that the subagent table '
                        'allow-lists, so the adversarial-review skill\'s spawn has no agent behind it')
    else:
        for tool in REVIEWER_DENIALS:
            names = TOOLS if tool in TOOLS else (tool,)
            if not any(r["tool"] in names and r["effect"] == "deny" for r in child_rules):
                problems.append('the resolved `reviewer` child does not deny %s, so it can carry a '
                                'door the `general` child carried on 31 Dec (H-0528)' % tool)
    execute = [r for r in rules if r["tool"] == "execute"]
    if not any(r.get("effect") == "deny" for r in execute):
        problems.append('the `execute` tool is not denied (%s), so a tick can reach the opencode '
                        'namespace through Code Mode and raise a default-agent session'
                        % (execute or "no rule for it"))
    osc = [r for r in rules if r["tool"] == "opencode_session_create"]
    if not any(r.get("effect") == "deny" for r in osc):
        problems.append('the `opencode_session_create` tool is not denied (%s), so a tick can create '
                        'a default-agent session directly -- the same namespace Code Mode reaches'
                        % (osc or "no rule for it"))

    if problems:
        print("check-denies: %d problem(s) against the ruleset %s (%s) resolves for agent %r "
              "(%d shell deny rules, %d commands, %d config patterns):"
              % (len(problems), BINARY, cli_version() or "version unknown", AGENT, len(shell_rules),
                 len(COMMANDS), len(denies)), file=sys.stderr)
        for p in problems:
            print("  " + p, file=sys.stderr)
        return 1
    # Binary and version on the line that says it passed. `23 deny rules resolved` is green on one box
    # and 51 problems on another; this push's own argument is that a citation without the binary and the
    # version is a claim nobody else can re-run, and a pass line is a citation of the thing it read.
    print("check-denies: %d deny rules resolved by %s (%s)%s for agent %r, %d commands refused or "
          "allowed as declared, every pattern witnessed"
          % (len(shell_rules), BINARY, cli_version() or "version unknown",
             " from disk (--standalone)" if standalone else " WITHOUT --standalone (a server may be "
             "answering from the config it loaded at startup)", AGENT, len(COMMANDS)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
