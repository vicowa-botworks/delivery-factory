# delivery-factory

An unattended delivery harness for a GitHub repository. A supervisor wakes on
a timer, reads the repository's open issues and pull requests, and drives the
work — implement an issue and open a pull request, answer review comments,
request reviewers, keep checks green — through a coding agent
(the `factory` agent for [OpenCode](https://opencode.ai), or any harness
invoked the same way). You file issues and hold the reviews; the factory does
everything in between, unattended — including merging, once a pull request is
fully approved with every check green and nothing in conflict.

## Quick start

What you need: a Linux machine with a systemd user session, `git`, the `gh`
CLI ([authenticated](https://cli.github.com/): `gh auth status` must pass),
and your repository already on GitHub. `opencode` is needed for the coding
work itself; without it the mechanical half (review asks, merges, conflicts)
still runs.

**One harness checkout supervises one project.** Give each project its own
clone — the ledger, the journal and the halt flag live inside the checkout,
and two projects sharing one clone would share them.

```sh
# 1. clone the harness next to (or wherever, it doesn't matter) your project
git clone https://github.com/vicowa-botworks/delivery-factory ~/tools/my-project-factory
cd ~/tools/my-project-factory

# 2. rehearse: runs every machine check and prints what it would install,
#    writes nothing
factory/install.sh --target ~/prj/my-project --reviewer-team <your-team> --dry-run

# 3. install: arms a systemd user timer (<repo>-factory.timer, every 10 min)
factory/install.sh --target ~/prj/my-project --reviewer-team <your-team>

# 4. watch it work (also: journalctl --user -u <repo>-factory.service -n 50)
journalctl --user -u <repo>-factory.service -f
```

The installer refuses rather than guesses: it stops when `gh` cannot act on
the repository, when nobody is configured to receive review requests, or when
the harness checkout is behind its trunk, and it tells you the exact fix. If
it mentions **linger**, run the `loginctl enable-linger` command it prints —
without linger a user timer stops at logout.

Then open an issue in your project's repository. Within one interval the
factory claims it, opens a pull request against it, asks your team for a
review, answers review comments — and when the pull request is `APPROVED`,
every check has passed, and nothing conflicts, the supervisor merges it itself,
in bash, after re-reading all four facts from the API at the moment of the
merge (never on a triage verdict that aged a few minutes). What you hold is the
review: nothing merges without your approval, and a review you change pulls
the merge back. To stop the queue at any moment, touch the halt flag
(`touch factory/HALT` in the harness checkout); to take the timer off
entirely:

```sh
factory/install.sh --uninstall
```

### Installing it from an agent

The same front door is built for automation: `--json` prints a machine-readable
verdict on stdout (prose goes to stderr), exit codes branch, and nothing is
ever installed or removed unless you name the verb. An agent can go from a
fresh clone to a supervised project with:

```sh
git clone https://github.com/vicowa-botworks/delivery-factory <dir> && cd <dir>
factory/install.sh --json --target <project-checkout> --reviewer-team <team-slug>
```

`{"ok":true,"checks":{...}}` means the timer is armed and read back from
systemd; `"ok":false` names the failure in `reason`, and no unit was written.
The keys answer one question each: `ok` is this action's verdict, `checks`
holds only the probes this script ran (`pass`, `fail` or `warn`), and what the
supervisor itself said arrives as a top-level `status` string — never as a
check, because a probe named `verdict` answering `pass` inside four failing
probes once read to an automation as a healthy machine. Branch on the exit
code: `0` done — including tearing down a name that was never installed, which
answers `verified absent` rather than failing — `1` a named check failed, `2`
bad arguments or a name that cannot be resolved, `3` this machine cannot host
the harness at all. Checks that
matter to an operator: `"linger":"warn"` (the timer dies at logout until
`loginctl enable-linger <user>`), `"opencode":"warn"` (ticks will fail until
the CLI is on PATH), `"harness-current":"warn"` (pull the harness first). A
dry run with `--dry-run` answers the same questions without writing anything,
and its envelope says `dry run only` — never `removed`; `--verify` re-checks a
machine that already has an install. The full unit
file, knob table and journal vocabulary are in
[`docs/factory.md`](docs/factory.md); [`factory/install.sh --help`](factory/install.sh)
prints every option.

## How it works

Everything hangs off one distinction, the two trees:

- **the harness tree** — `$FACTORY_HARNESS`, a checkout of *this* repository.
  It holds the code that runs and the agent configuration (`.opencode/`) the
  coding harness resolves from its working directory. Override any state knob
  (`FACTORY_LOG`, `FACTORY_LEDGER`, `FACTORY_RUN`, `FACTORY_HALT`) to move one.
- **the target tree** — `$FACTORY_ROOT`, a checkout of the repository being
  delivered against. Per-unit working trees live beside it
  (`$FACTORY_TREES`, default `../wt` of the target's primary checkout).

The supervisor's state box — journal, issue ledger, run lock, worktree claims,
`HALT` marker — lives outside both trees, in the per-target state home
`$FACTORY_STATE_DIR/<repo>/` (default `~/.local/state/factory/<repo>/`), keyed
by the target's repository. Two checkouts of one repository share one box; two
repositories never share one, so a halt raised for one target stops only that
target. The project's own context brief (#114) lives in the same home, read
per target at dispatch time. A box that already sits beside the code — an
install upgrading from before this change — keeps its paths until the
per-target home has its own components, and a knob set in the environment
always keeps exactly the answer it was set to.

The harness repository is **not** a target by default. Pointing the factory
at its own source is a decision an operator makes explicitly
(`FACTORY_ROOT=<this checkout>` is accepted); the default never makes it, and
a run with no resolvable target refuses with exit 2 and names the knob. The
supervisor's staleness guards judge the harness tree (it is the code the
timer execs); the target is resolved fresh by every pass. See
`factory/DECISIONS/H-0406.md` (the extraction) and `H-0407` (the split).

### Running a pass by hand

```sh
# what would happen, without touching GitHub
FACTORY_ROOT=~/prj/my-project factory/factory.sh --dry-run

# the same questions, read-only
FACTORY_ROOT=~/prj/my-project factory/factory.sh --status
```

The timer installed above runs that same pass on a cadence; `install.sh` is a
front door over `install-timer.sh`, which remains the only writer of unit
files. `docs/factory.md` is the operations manual — the journal vocabulary,
the HALT path, the lock and claim rules, and the failure histories each guard
exists because of. A target must be a git checkout whose `origin` the `gh`
CLI can act on; reviewer, escalation label and budgets are environment knobs
documented in `factory/common.sh` and `docs/factory.md`.

### Watching repositories

The watchlist decides which targets this checkout ticks. It is a per-checkout
file — `factory/watchlist`, gitignored, one repository per line:

```
<forge> <url> <reviewer team> <budget> <enabled>
```

The operator's hands on it are the verbs, which exit before the pass
(watching is not a pass — no GitHub, no lock):

```sh
factory/factory.sh watch https://github.com/acme/widget  # defaults: the review target, the tick ceiling
factory/factory.sh watch <url> --team T --budget 900 --disabled
factory/factory.sh watch --list                         # the store verbatim
factory/factory.sh unwatch <url>                        # by key: whatever form was typed in
```

Every pass asks the gate about this tree's target before it spends a model
second. An unwatched or disabled target stands the pass down (exit 0,
`WATCH-STANDDOWN` in the journal — a decision, not a failure); an entry's
budget replaces the tick ceiling for this activation (`WATCH-BUDGET`); a store
the grammar cannot trust refuses the pass (`WATCH-REFUSED`) — nothing is
ticked until a hand edit fixes it. With no watchlist at all the harness
behaves exactly as it did before the watchlist existed: the gate answers
nothing and the ceiling stands.

### Watching every instance

```sh
factory/dashboard.sh            # the table: every instance, every project's queue
factory/dashboard.sh --json     # the same measurement, machine-readable
```

One read-only view. Per instance: whether a pass is running, the HALT marker, the
armed timer's state, the last tick, origin state and queue depth. Per project:
open issues and PRs, last activity, and the anonymous rate budget. The instances
come from a registry (`factory/dashboard-registry.conf`): a `local` entry is a
harness checkout on this box; a `remote` entry is a status snapshot published to
`refs/heads/h-status-<name>` on that instance's own origin, rendered as-of its
publish with its age labelled. `--publish` is the one write: it appends that
snapshot to the ref, chained and never forced. The budget is 60 requests/hour per
IP; a run refuses a poll it cannot pay for and falls back to the labelled cache
under `~/.local/state/factory/dashboard-cache`. The registry format, the publish
contract, the cache's TTL and the known triage collision are in `docs/factory.md`.

### Layout

```
factory/            the supervisor: factory.sh (a pass), common.sh (every rule),
                    install.sh (agent front door), install-timer.sh (the unit
                    writer), triage.sh, harness-ff.sh (the checkout's only
                    automated writer: a fast-forward on every activation),
                    dashboard.sh (the read-only instance view, #115),
                    selftest.sh (~1240 legs)
.opencode/          the `factory` agent, its deny rules, and its skill
docs/factory.md     operations manual
DECISIONS/          decision log, one file per entry (D- ids)
factory/DECISIONS/  the harness's decision log, one file per entry (H- ids)
scripts/            gates that run inside `make verify` (decision-log, close-verb,
                    deny-rules, shell and commit-verb checkers)
```

### Verification

```sh
make verify
```

Runs the decision-log gate (every `path:line` citation in the logs must open
at its quoted anchor) with the merge-decisions self-test, the commit/close-verb
guards, the agent deny-rules gate, shellcheck, and `factory/selftest.sh`. Keep
it green at every intermediate step; the gates refuse prose that stopped being
true.

### Where this is going

The extraction (phase 1), the harness/target split (phase 2), the per-target
state box (#112), the repository watchlist (#113) and the per-project context
brief (#114) are done. The state box — journal, ledger, run lock, worktree
claims and the HALT marker — lives under `~/.local/state/factory/<repo>/`,
keyed by the target, outside every tree. The brief's home is already that
directory — `$FACTORY_STATE_DIR/<repo>/brief.md`, keyed by the repository's
identity and read at dispatch time into every tick of that target; missing or
empty, it changes nothing observable. The watchlist is a per-checkout store
(`factory/watchlist`, gitignored), one repository per line — forge, canonical
url, reviewer team, budget, enabled — managed by the `factory watch` /
`unwatch` verbs: one checkout supervises one target, and "watched" means an
entry in that checkout's store — or, with no store at all, a timer armed
against it, which is what the quick start above does.
