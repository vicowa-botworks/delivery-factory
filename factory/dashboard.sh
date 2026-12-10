#!/usr/bin/env bash
# shellcheck shell=bash
# dashboard.sh -- one read-only view of every factory instance and every project's queue (#115).
#
# What it answers, per INSTANCE: liveness (is the timer armed and what does the manager say, is a
# pass running -- the run lock's holder -- is HALT set with its reason and age, harness HEAD vs
# origin/main), the last tick the journal records, the queue depth of the project it watches, and
# box health (MemAvailable / swap -- the #461 thrash class). Per PROJECT: open issues, open pull
# requests with mergeability and who is asked to review, and last activity.
#
# Sources, every one a direct measurement: the instance's own harness checkout (its journal, run
# lock, HALT marker, /proc/meminfo, and the installed unit's own files), the GitHub REST API
# anonymous (mergeability computes only on the single-PR GET, never in a list -- the same fact the
# approval sweep depends on, #223), and for remote instances a published status snapshot on
# refs/heads/h-status-<name>, fetched from a git origin. A remote row is as-of its publish and
# says so with its age; it is never presented as live.
#
# Rate budget: the anonymous API is 60 requests/hour per IP, shared by every process on
# the box. One full poll of one project costs 2 + open-PRs requests (issues list, one PRs list,
# one single-PR GET per open PR). Every response carries X-RateLimit-Remaining; the dashboard
# reads it, refuses a fresh poll the budget cannot pay for, and falls back to the labelled cache
# under factory/run/dashboard-cache (TTL 600 s) or to an honest "never polled" row. Cached rows
# are always labelled with their age; no cache is ever presented as live.
#
# Read-only: the only write this file reaches is --publish, one snapshot commit on
# refs/heads/h-status-<name>, append-only, never force. No merge, no review ask, and no other
# GitHub write exists in this file -- a selftest leg pins that by text and by behaviour.
#
# Sourced, never executed, the way common.sh is: a leg sources this file and calls the functions;
# the guard at the foot keeps sourcing silent. Dependencies: bash, git, curl and python3 (the
# JSON half -- the same interpreter `make verify` already runs every gate through). `gh` is NOT
# used: reads need no auth (#115's non-goal), and the review decision itself is GraphQL-only, so
# an anonymous read answers "who is asked" and "is it mergeable", not "is it approved".

set -euo pipefail

# --------------------------------------------------------------------------- configuration
# Every value is an environment override with a default, the shape common.sh takes: the dashboard
# has to be runnable from a human's shell, a tick, or a cron, and a box that needs a different home
# for any of it says so in its environment.

DASH_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
DASH_SELF=${FACTORY_DASHBOARD_SELF_CHECKOUT:-$(cd -- "$DASH_DIR/.." && pwd)}
DASH_REGISTRY=${FACTORY_DASHBOARD_REGISTRY:-$DASH_DIR/dashboard-registry.conf}
DASH_UNITS_DIR=${FACTORY_DASHBOARD_UNITS_DIR:-${XDG_CONFIG_HOME:-${HOME:-/var/tmp}/.config}/systemd/user}
DASH_FETCH_TIMEOUT=${FACTORY_DASHBOARD_FETCH_TIMEOUT:-20}
DASH_API=${FACTORY_DASHBOARD_API:-https://api.github.com}
DASH_TRUNK=${FACTORY_DASHBOARD_TRUNK:-main}

# Flags, parsed by dashboard_main. The defaults are the read path's own: measure now, no writes.
DASH_JSON=0
DASH_NO_FETCH=0

# --------------------------------------------------------------------------- small helpers

# Seconds since a file was last touched; nothing when the file does not exist. The shape
# factory_file_age takes in common.sh, re-derived here because sourcing common.sh from a linked
# worktree can exit at its no-target door, and a dashboard is a reader: it must not die on the
# premise of the thing it reads.
dashboard_file_age() { # path -> seconds, or nothing when the file does not exist
	local m now
	now=$(date -u +%s)
	m=$(stat -c %Y -- "$1" 2>/dev/null) || return 0
	printf '%s\n' "$((now > m ? now - m : 0))"
}

# owner/name from an origin URL, the expression common.sh's repo resolution takes: both the SSH
# form (git@host:owner/name.git) and the HTTPS form (https://host/owner/name.git), with the .git
# suffix stripped BEFORE the match so the greedy capture cannot swallow it. What comes back is not
# yet trusted: dashboard_valid_repo is the gate, and a URL that shapes like nothing gets nothing.
dashboard_repo_from_url() { # url -> owner/name on stdout, nothing when not derivable
	local url=$1
	url=${url%.git}
	sed -E -e 's#^[^/]+://##' -e 's#.*[:/]([^/]+/[^/]+)$#\1#' <<<"$url"
}

dashboard_valid_repo() { # repo -> rc 0 when it is one owner/name pair of safe characters
	[[ $1 =~ ^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$ ]]
}

# The run lock's holder, the shape factory_lock_holder takes in common.sh: the pids fuser lists,
# first one wins, comm folded so the holder stays one field. An empty answer means no holder --
# the idle state -- and fuser's own failure prints nothing, so "nobody" is the only thing this
# probe can say, which is exactly what an idle instance answers.
dashboard_lock_holder() { # checkout-path -> "<pid>:<comm>" or nothing for idle
	local path=$1 pids pid comm
	pids=$({
		fuser "$path/factory/run/lock" 2>/dev/null
		printf '\n'
	} | tr -s '[:space:]' '\n' | grep -E '^[0-9]+$' | sort -n -u || true)
	[ -n "$pids" ] || return 0
	pid=$(printf '%s\n' "$pids" | head -1)
	comm=$(cat -- "/proc/$pid/comm" 2>/dev/null) || comm='?'
	comm=${comm//[[:cntrl:][:space:]]/_}
	printf '%s:%s\n' "$pid" "$comm"
}

# The rate-budget arithmetic, as functions so the leg can pin the numbers without a network.
# dashboard_poll_cost: one full poll of one project -- the two lists, then one single-PR GET per
# open PR, because mergeability exists only there (#223).
dashboard_poll_cost() { # <open-prs> -> requests one full poll costs
	printf '%s\n' $(($1 + 2))
}

# dashboard_budget_verdict: may a fresh poll proceed? An unknown remaining ("") answers poll --
# the guard only refuses on a measured insufficiency, and GitHub's own 403 is the backstop that
# catches the unknown case honestly.
dashboard_budget_verdict() { # <remaining> <needed> -> "poll" | "refuse"
	if [ -z "$1" ]; then
		printf 'poll\n'
	elif [ "$1" -ge "$2" ] 2>/dev/null; then
		printf 'poll\n'
	else
		printf 'refuse\n'
	fi
}

# --------------------------------------------------------------------------- the registry

# One entry per line: <name> <kind> <locator>. Whole-line # comments and blank lines are ignored;
# anything else is refused with its line number -- a registry line the dashboard cannot read is a
# line the operator believes, so it must not pass silently. Kinds: `local` (locator = a harness
# checkout path on this box, or @self@ for the checkout the script runs from).
dashboard_registry_read() { # path -> "<name>\t<kind>\t<locator>" per entry; rc 1 on any refusal
	local path=$1 line n=0 name kind locator rest
	[ -f "$path" ] || {
		printf 'dashboard: registry not found: %s\n' "$path" >&2
		printf '  the registry names every instance the dashboard reads; it holds one entry\n' >&2
		printf '  per line -- <name> local <checkout-path>  or  <name> remote <status-ref>\n' >&2
		return 1
	}
	while IFS= read -r line || [ -n "$line" ]; do
		n=$((n + 1))
		case $line in
		'' | '#'*) continue ;;
		esac
		read -r name kind locator rest <<<"$line" || true
		if [ -z "$name" ] || [ -z "$kind" ] || [ -z "$locator" ]; then
			printf 'dashboard: %s:%d: needs three fields: <name> <kind> <locator>\n' "$path" "$n" >&2
			return 1
		fi
		if [ -n "${rest:-}" ]; then
			printf 'dashboard: %s:%d: more than three fields; a path with a space is refused, not guessed at\n' \
				"$path" "$n" >&2
			return 1
		fi
		case $kind in
		local) ;;
		*)
			printf 'dashboard: %s:%d: unknown kind %s (want local)\n' "$path" "$n" "$kind" >&2
			return 1
			;;
		esac
		printf '%s\t%s\t%s\n' "$name" "$kind" "$locator"
	done <"$path"
	return 0
}

# --------------------------------------------------------------------------- the local probe
#
# One function gathers every measurement of one checkout and emits them as one JSON object. The
# fields travel through the environment into python3 so no value -- a path, a journal line, a
# comm with a space in it -- is ever interpolated into a JSON literal by hand.

dashboard_local_snapshot() { # <name> <checkout-path> -> one JSON object on stdout
	local name=$1 path=$2
	local halt_set=0 halt_reason='' halt_age='' holder=''
	local jline='' tick_at='' tick_verb='' tick_unit='' tick_tree='' tick_log=''
	local utimer='' uservice='' candidate='' f es t_active='' t_last='' t_next='' t_state='none-armed'
	local head_sha='' origin_sha='' behind='' origin_state='absent'
	local froot='' target_url='' repo='' repo_source='none'
	local mem_avail='' swap_free='' swap_total=''

	if [ -e "$path/factory/HALT" ]; then
		halt_set=1
		halt_reason=$(tr -d '\n' <"$path/factory/HALT" | sed 's/ :: halt-target: .*$//' || true)
		halt_age=$(dashboard_file_age "$path/factory/HALT")
	fi
	holder=$(dashboard_lock_holder "$path" || true)

	# The journal's last TICK line: the tick the instance last ran or is running. The verbs the
	# supervisor writes are TICK-START, TICK-DONE, TICK-FAILED and TICK-UNDELIVERED; the match is
	# on the word shape, not the list, so a verb added later still reads.
	local j="$path/factory/log/supervisor.log"
	if [ -f "$j" ]; then
		jline=$(tail -n 400 "$j" | grep -E ' TICK-[A-Z-]+ ' | tail -1 || true)
	fi
	if [ -n "$jline" ]; then
		tick_at=$(awk '{print $1}' <<<"$jline")
		tick_verb=$(awk '{print $2}' <<<"$jline")
		tick_unit=$(awk '{print $3}' <<<"$jline")
		tick_tree=$(grep -oE 'tree=[^ ]+' <<<"$jline" | head -1 | cut -d= -f2- || true)
		tick_log=$(grep -oE 'log=[^ ]+' <<<"$jline" | head -1 | cut -d= -f2- || true)
	fi

	# The unit armed to exec this checkout: the .service whose ExecStart is this tree's
	# factory.sh, the mapping #260 installed and factory_installed_tree reads. The timer's own
	# state is asked of the manager; a box without systemctl answers unknown, and a checkout
	# with no unit answers none-armed. The service is named only on a match -- a loop variable
	# that survives the loop unmatched lets every checkout read some other instance's unit,
	# which is how the publish-path fixture saw the live box's FACTORY_ROOT as its own project.
	for f in "$DASH_UNITS_DIR"/*.timer; do
		[ -e "$f" ] || continue
		candidate=${f%.timer}.service
		[ -f "$candidate" ] || continue
		es=$(grep -m1 '^ExecStart=' "$candidate" | cut -d= -f2- || true)
		if [ "$es" = "$path/factory/factory.sh" ]; then
			uservice=$candidate
			utimer=${f##*/}
			t_state='unknown'
			if command -v systemctl >/dev/null 2>&1; then
				t_active=$(systemctl --user is-active "$utimer" 2>/dev/null || true)
				t_last=$(systemctl --user show "$utimer" -p LastTriggerUSec --value 2>/dev/null || true)
				t_next=$(systemctl --user show "$utimer" -p NextElapseUSecRealtime --value 2>/dev/null || true)
				t_state='ok'
			fi
			break
		fi
	done

	head_sha=$(git -C "$path" rev-parse HEAD 2>/dev/null || true)
	if [ -z "$head_sha" ]; then
		origin_state='no-repo'
	else
		if [ "$DASH_NO_FETCH" = 1 ]; then
			origin_state='unfetched'
		elif timeout "$DASH_FETCH_TIMEOUT" git -C "$path" fetch --quiet origin >/dev/null 2>&1; then
			origin_state='measured'
		else
			origin_state='fetch-failed'
		fi
		origin_sha=$(git -C "$path" rev-parse --verify -q "refs/remotes/origin/$DASH_TRUNK" || true)
		if [ -n "$origin_sha" ]; then
			behind=$(git -C "$path" rev-list --count "HEAD..refs/remotes/origin/$DASH_TRUNK" 2>/dev/null || true)
		fi
	fi

	# The project this instance watches: the unit's own FACTORY_ROOT first -- that is the tree
	# the instance is armed to supervise -- then the checkout's own origin. Both are reads of
	# git config and the filesystem; neither touches the network.
	if [ -n "$uservice" ] && [ -f "$uservice" ]; then
		froot=$(grep -m1 '^Environment=FACTORY_ROOT=' "$uservice" |
			sed -e 's/^Environment=FACTORY_ROOT=//' || true)
		if [ -n "$froot" ] && [ -d "$froot" ]; then
			target_url=$(git -C "$froot" remote get-url origin 2>/dev/null || true)
			if [ -n "$target_url" ]; then
				repo=$(dashboard_repo_from_url "$target_url")
				repo_source='unit-factory-root'
			fi
		fi
	fi
	if [ -z "$repo" ]; then
		target_url=$(git -C "$path" remote get-url origin 2>/dev/null || true)
		if [ -n "$target_url" ]; then
			repo=$(dashboard_repo_from_url "$target_url")
			repo_source='checkout-origin'
		fi
	fi
	if [ -n "$repo" ] && ! dashboard_valid_repo "$repo"; then
		repo=''
		repo_source='none'
	fi

	if [ -r /proc/meminfo ]; then
		mem_avail=$(awk '/^MemAvailable:/{print $2}' /proc/meminfo || true)
		swap_free=$(awk '/^SwapFree:/{print $2}' /proc/meminfo || true)
		swap_total=$(awk '/^SwapTotal:/{print $2}' /proc/meminfo || true)
	fi

	DASH_INSTANCE="$name" DASH_PATH="$path" DASH_KIND=local \
		DASH_MEASURED_AT=$(date -u +%FT%TZ) DASH_HOST=$(hostname 2>/dev/null || true) \
		DASH_REPO="$repo" DASH_REPO_SOURCE="$repo_source" \
		DASH_HALT_SET="$halt_set" DASH_HALT_REASON="$halt_reason" DASH_HALT_AGE="$halt_age" \
		DASH_PASS_RUNNING=$([ -n "$holder" ] && printf 1 || printf 0) DASH_LOCK_HOLDER="$holder" \
		DASH_TIMER_UNIT="$utimer" DASH_TIMER_ACTIVE="$t_active" \
		DASH_TIMER_LAST="$t_last" DASH_TIMER_NEXT="$t_next" DASH_TIMER_STATE="$t_state" \
		DASH_HEAD_SHA="$head_sha" DASH_ORIGIN_SHA="$origin_sha" DASH_BEHIND="$behind" \
		DASH_ORIGIN_STATE="$origin_state" \
		DASH_TICK_AT="$tick_at" DASH_TICK_VERB="$tick_verb" DASH_TICK_UNIT="$tick_unit" \
		DASH_TICK_TREE="$tick_tree" DASH_TICK_LOG="$tick_log" \
		DASH_MEM_AVAIL="$mem_avail" DASH_SWAP_FREE="$swap_free" DASH_SWAP_TOTAL="$swap_total" \
		python3 - <<'PY'
import json
import os
import time

E = os.environ


def g(k, d=''):
    return E.get('DASH_' + k, d)


def gi(k):
    v = g(k).strip()
    return int(v) if v.lstrip('-').isdigit() else None


def us_to_iso(v):
    # systemd answers microseconds; 0 means "never", which reads as nothing, not as 1970.
    try:
        n = int(str(v).strip())
    except ValueError:
        return ''
    return '' if n == 0 else time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime(n))


snap = {
    'instance': g('INSTANCE'),
    'kind': g('KIND'),
    'measured_at': g('MEASURED_AT'),
    'host': g('HOST') or None,
    'repo': g('REPO') or None,
    'repo_source': g('REPO_SOURCE'),
    'halt': {'set': g('HALT_SET') == '1', 'reason': g('HALT_REASON') or None,
             'age_s': gi('HALT_AGE')},
    'pass_running': g('PASS_RUNNING') == '1',
    'lock_holder': g('LOCK_HOLDER') or None,
    'timer': {'unit': g('TIMER_UNIT') or None, 'active': g('TIMER_ACTIVE') or None,
              'last_trigger': us_to_iso(g('TIMER_LAST')), 'next': us_to_iso(g('TIMER_NEXT')),
              'state': g('TIMER_STATE')},
    'head': g('HEAD_SHA') or None,
    'origin_main': g('ORIGIN_SHA') or None,
    'behind_origin_main': gi('BEHIND'),
    'origin_state': g('ORIGIN_STATE'),
    'last_tick': {'at': g('TICK_AT') or None, 'verb': g('TICK_VERB') or None,
                  'unit': g('TICK_UNIT') or None, 'tree': g('TICK_TREE') or None,
                  'log': g('TICK_LOG') or None},
    'mem_available_kb': gi('MEM_AVAIL'),
    'swap_free_kb': gi('SWAP_FREE'),
    'swap_total_kb': gi('SWAP_TOTAL'),
    'source': 'measured',
}
if g('PATH'):
    snap['path'] = g('PATH')
print(json.dumps(snap, sort_keys=True))
PY
}

# --------------------------------------------------------------------------- the GitHub probe
#
# Anonymous REST only. The issues list carries pull requests as items with a `pull_request` key;
# the PR list is the PR list; mergeability and the requested reviewers come from the single-PR
# GET, because the list endpoint answers mergeable=null for every row (#223 -- measured, and the
# reason the approval sweep fetches each PR alone). One full poll therefore costs 2 + open-PRs
# requests, and the rate-limit headers on every response are the budget's own ledger.

DASH_HTTP=0
DASH_RATE_REMAINING=''
DASH_RATE_RESET=''

dashboard_api_get() { # <url> <body-out-file> -> rc 0 on HTTP 200; DASH_HTTP/DASH_RATE_* always set
	local url=$1 out=$2 hdr code
	hdr=$(mktemp)
	code=$(curl -sS --max-time 20 -D "$hdr" -o "$out" -w '%{http_code}' "$url" 2>/dev/null) || code=''
	DASH_HTTP=${code:-0}
	DASH_RATE_REMAINING=$(grep -im1 '^x-ratelimit-remaining:' "$hdr" | tr -dc '0-9' || true)
	DASH_RATE_RESET=$(grep -im1 '^x-ratelimit-reset:' "$hdr" | tr -dc '0-9' || true)
	rm -f -- "$hdr"
	[ "$DASH_HTTP" = 200 ]
}

# Extract one field from a JSON file: dashboard_json_field <file> <python-expression-on-d>
dashboard_json_field() { # file expr -> one line of stdout, nothing on any failure
	python3 -c '
import json
import sys
try:
    d = json.load(open(sys.argv[1]))
    v = eval(sys.argv[2], {"d": d})
except Exception:
    v = None
if v is not None:
    print(v)
' "$1" "$2" 2>/dev/null || true
}

dashboard_project_snapshot() { # <repo> <workdir> -> one JSON object on stdout
	local repo=$1 work=$2
	local owner=${repo%%/*} name=${repo##*/}
	local f_issues="$work/issues.json" f_pulls="$work/pulls.json"
	local issues_count='' prs_count='' last_activity='' truncated=''
	local rate_remaining='' rate_reset='' source='fresh' err=''

	if dashboard_api_get "$DASH_API/repos/$owner/$name/issues?state=open&per_page=100" "$f_issues"; then
		rate_remaining=${DASH_RATE_REMAINING:-}
		rate_reset=${DASH_RATE_RESET:-}
		issues_count=$(dashboard_json_field "$f_issues" 'len([i for i in d if "pull_request" not in i])')
		last_activity=$(dashboard_json_field "$f_issues" \
			'max([i["updated_at"] for i in d if "pull_request" not in i], default="")')
		[ "${issues_count:-}" = 100 ] && truncated='issues'
	else
		source='error'
		err="issues list: HTTP $DASH_HTTP"
		rate_remaining=${DASH_RATE_REMAINING:-}
		rate_reset=${DASH_RATE_RESET:-}
	fi

	# The PR list, then one single-PR GET per open PR while the budget can pay for it. The guard
	# reads the remaining count the PRs-list response just carried: when it cannot pay for the
	# detail, the mergeability column reads budget-refused rather than a verdict never asked for.
	if [ "$source" != error ] &&
		dashboard_api_get "$DASH_API/repos/$owner/$name/pulls?state=open&per_page=100" "$f_pulls"; then
		rate_remaining=${DASH_RATE_REMAINING:-$rate_remaining}
		rate_reset=${DASH_RATE_RESET:-$rate_reset}
		prs_count=$(dashboard_json_field "$f_pulls" 'len(d)')
		[ "${prs_count:-}" = 100 ] && truncated="${truncated:+$truncated,}pulls"
		local verdict
		verdict=$(dashboard_budget_verdict "$rate_remaining" "${prs_count:-0}")
		local detail_files=() i num out url
		if [ "$verdict" = poll ]; then
			for ((i = 0; i < ${prs_count:-0}; i++)); do
				num=$(dashboard_json_field "$f_pulls" "d[$i]['number']")
				[ -n "$num" ] || continue
				out="$work/pr-$num.json"
				url="$DASH_API/repos/$owner/$name/pulls/$num"
				if dashboard_api_get "$url" "$out"; then
					detail_files+=("$out")
					rate_remaining=${DASH_RATE_REMAINING:-$rate_remaining}
					rate_reset=${DASH_RATE_RESET:-$rate_reset}
					[ -n "$rate_remaining" ] && [ "$rate_remaining" -le 0 ] 2>/dev/null && break
				elif [ "$DASH_HTTP" = 403 ] || [ "$DASH_HTTP" = 429 ]; then
					break
				fi
			done
		fi
		# One python pass merges the list with the per-PR detail files and answers the newest
		# updated_at across issues and PRs -- last activity, at no request cost.
		local merged
		merged=$(python3 - "$f_pulls" "$f_issues" "${detail_files[@]}" <<'PY'
import json
import sys

pulls = json.load(open(sys.argv[1]))
try:
    issues = json.load(open(sys.argv[2]))
except (OSError, ValueError):
    issues = []
by_number = {}
for path in sys.argv[3:]:
    try:
        d = json.load(open(path))
    except (OSError, ValueError):
        continue
    by_number[d.get('number')] = d
rows = []
for p in pulls:
    n = p.get('number')
    d = by_number.get(n)
    rows.append({
        'number': n,
        'title': p.get('title'),
        'head_ref': (p.get('head') or {}).get('ref'),
        'draft': p.get('draft'),
        'updated_at': p.get('updated_at'),
        'mergeable': d.get('mergeable') if d else 'unknown (rate budget: not fetched)',
        'mergeable_state': d.get('mergeable_state') if d else 'unknown',
        'requested_reviewers': [r.get('login') for r in (d or {}).get('requested_reviewers', [])],
        'requested_teams': [t.get('slug') for t in (d or {}).get('requested_teams', [])],
    })
cands = [p.get('updated_at') for p in pulls]
cands += [i.get('updated_at') for i in issues if isinstance(i, dict) and 'pull_request' not in i]
cands = [c for c in cands if c]
print(json.dumps({'pull_requests': rows,
                  'last_activity': max(cands) if cands else ''}, sort_keys=True))
PY
		) || merged=''
		if [ -n "$merged" ]; then
			last_activity=$(python3 -c '
import json
import sys
print(json.loads(sys.argv[1]).get("last_activity", ""))
' "$merged" 2>/dev/null || true)
		fi
		DASH_PRS_JSON="$merged" DASH_REPO="$repo" DASH_SOURCE="$source" DASH_ERR="$err" \
			DASH_ISSUES_COUNT="$issues_count" DASH_PRS_COUNT="$prs_count" \
			DASH_LAST_ACTIVITY="$last_activity" DASH_TRUNCATED="$truncated" \
			DASH_RATE_REMAINING_OUT="$rate_remaining" DASH_RATE_RESET_OUT="$rate_reset" \
			DASH_MEASURED_AT=$(date -u +%FT%TZ) \
			python3 - <<'PY' || true
import json
import os

E = os.environ


def g(k, d=''):
    return E.get('DASH_' + k, d)


def gi(k):
    v = g(k).strip()
    return int(v) if v.lstrip('-').isdigit() else None


merged = {}
try:
    merged = json.loads(g('PRS_JSON')) if g('PRS_JSON') else {}
except ValueError:
    merged = {}
snap = {
    'repo': g('REPO'),
    'source': g('SOURCE'),
    'error': g('ERR') or None,
    'fetched_at': g('MEASURED_AT'),
    'open_issues': gi('ISSUES_COUNT'),
    'open_prs': gi('PRS_COUNT'),
    'last_activity': g('LAST_ACTIVITY') or None,
    'truncated': g('TRUNCATED') or None,
    'rate_remaining': gi('RATE_REMAINING_OUT'),
    'rate_reset': gi('RATE_RESET_OUT'),
    'pull_requests': merged.get('pull_requests', []),
}
print(json.dumps(snap, sort_keys=True))
PY
	else
		if [ "$source" != error ]; then
			source='error'
			err="pulls list: HTTP $DASH_HTTP"
		fi
		rate_remaining=${DASH_RATE_REMAINING:-$rate_remaining}
		rate_reset=${DASH_RATE_RESET:-$rate_reset}
		DASH_REPO="$repo" DASH_SOURCE="$source" DASH_ERR="$err" \
			DASH_ISSUES_COUNT="$issues_count" DASH_PRS_COUNT="$prs_count" \
			DASH_LAST_ACTIVITY="$last_activity" DASH_TRUNCATED="$truncated" \
			DASH_RATE_REMAINING_OUT="$rate_remaining" DASH_RATE_RESET_OUT="$rate_reset" \
			DASH_MEASURED_AT=$(date -u +%FT%TZ) \
			python3 - <<'PY' || true
import json
import os

E = os.environ


def g(k, d=''):
    return E.get('DASH_' + k, d)


def gi(k):
    v = g(k).strip()
    return int(v) if v.lstrip('-').isdigit() else None


print(json.dumps({
    'repo': g('REPO'),
    'source': g('SOURCE'),
    'error': g('ERR') or None,
    'fetched_at': g('MEASURED_AT'),
    'open_issues': gi('ISSUES_COUNT'),
    'open_prs': gi('PRS_COUNT'),
    'last_activity': g('LAST_ACTIVITY') or None,
    'truncated': g('TRUNCATED') or None,
    'rate_remaining': gi('RATE_REMAINING_OUT'),
    'rate_reset': gi('RATE_RESET_OUT'),
    'pull_requests': [],
}, sort_keys=True))
PY
	fi
}

# --------------------------------------------------------------------------- rendering

dashboard_render() { # <instances-ndjson> <projects-ndjson> <mode: table|json> -> stdout
	local instances=$1 projects=$2 mode=$3
	python3 - "$instances" "$projects" "$mode" "$(date -u +%FT%TZ)" <<'PY'
import json
import sys


def load_ndjson(path):
    rows = []
    with open(path) as fh:
        for line in fh:
            line = line.strip()
            if not line:
                continue
            try:
                rows.append(json.loads(line))
            except ValueError:
                rows.append({'error': 'unparsable probe row', 'raw': line})
    return rows


def human_kb(v):
    if v is None:
        return '?'
    kb = float(v)
    for unit in ('K', 'M', 'G', 'T'):
        if kb < 1024 or unit == 'T':
            return ('%d%s' % (kb, unit)) if unit == 'K' else ('%.1f%s' % (kb, unit))
        kb /= 1024


def age_s(a):
    if a is None:
        return '?'
    a = int(a)
    if a < 60:
        return '%ds' % a
    if a < 3600:
        return '%dm' % (a // 60)
    if a < 86400:
        return '%dh' % (a // 3600)
    return '%dd' % (a // 86400)


instances = load_ndjson(sys.argv[1])
projects = load_ndjson(sys.argv[2])
mode, generated = sys.argv[3], sys.argv[4]

if mode == 'json':
    print(json.dumps({'generated_at': generated, 'instances': instances,
                      'projects': projects}, sort_keys=True, indent=1))
    sys.exit(0)

out = []
out.append('factory dashboard -- generated %s UTC' % generated)
out.append('')

by_repo = {p['repo']: p for p in projects if p.get('repo')}

out.append('INSTANCES (%d)' % len(instances))
if not instances:
    out.append('  (the registry named no instance)')
out.append('  %-22s %-6s %-11s %-8s %-22s %-22s %6s  %s' %
           ('NAME', 'KIND', 'PASS', 'HALT', 'ORIGIN', 'LAST TICK', 'QUEUE', 'HEALTH'))
for i in instances:
    name = i.get('instance', '?')
    kind = i.get('kind', '?')
    if i.get('error'):
        out.append('  %-22s %-6s %s' % (name[:22], kind, i['error']))
        continue
    hal = i.get('halt') or {}
    halt = ('YES %s' % age_s(hal.get('age_s'))) if hal.get('set') else 'no'
    pas = ('RUN %s' % i.get('lock_holder', '?')[:7]) if i.get('pass_running') else 'idle'
    tick = i.get('last_tick') or {}
    at = tick.get('at') or ''
    tick_s = '%s %s' % (at[-9:] if at else '?', tick.get('verb') or '?')
    head = (i.get('head') or '?')[:9]
    behind = i.get('behind_origin_main')
    origin = i.get('origin_state', '?')
    origin_s = '%s%s%s' % (head, ('+%s' % behind) if behind else '',
                           '' if origin == 'measured' else ' (%s)' % origin)
    repo = i.get('repo')
    queue = '?'
    if repo and repo in by_repo:
        p = by_repo[repo]
        q = p.get('open_issues')
        queue = q if isinstance(q, int) and q >= 0 else p.get('source', '?')
    health = 'mem %s swap %s' % (human_kb(i.get('mem_available_kb')),
                                 human_kb(i.get('swap_free_kb')))
    extra = []
    timer = i.get('timer') or {}
    if timer.get('unit'):
        extra.append('timer %s/%s' % (timer.get('state'), timer.get('active') or '?'))
    if kind == 'remote':
        extra.append('as-of-publish %s' % age_s(i.get('published_age_s')))
    out.append('  %-22s %-6s %-11s %-8s %-22s %-22s %6s  %s%s' % (
        name[:22], kind, pas[:11], halt[:8], origin_s[:22], tick_s[:22], str(queue), health,
        ('  [%s]' % '; '.join(extra)) if extra else ''))
out.append('')

out.append('PROJECTS (%d)' % len(projects))
if not projects:
    out.append('  (no project was derived from the registered instances)')
else:
    out.append('  %-38s %-12s %6s %4s  %-20s %s' %
               ('REPO', 'SOURCE', 'ISSUES', 'PRS', 'LAST ACTIVITY', 'RATE'))
    for p in projects:
        src = p.get('source', '?')
        if p.get('error'):
            src += ' (%s)' % p['error']
        out.append('  %-38s %-12s %6s %4s  %-20s rem=%s' % (
            p.get('repo', '?')[:38], src[:12], p.get('open_issues'), p.get('open_prs'),
            p.get('last_activity') or '?', p.get('rate_remaining')))
out.append('')

prs = [(p.get('repo', '?'), r) for p in projects for r in p.get('pull_requests') or []]
out.append('OPEN PULL REQUESTS (%d)' % len(prs))
if not prs:
    out.append('  (none)')
for repo, r in prs:
    asked = list(r.get('requested_reviewers') or [])
    asked += ['team:' + t for t in r.get('requested_teams') or []]
    out.append('  #%-5s %-30s %-40s mergeable=%s state=%s asked=%s updated=%s' % (
        r.get('number'), repo[:30], (r.get('title') or '')[:40],
        r.get('mergeable'), r.get('mergeable_state'),
        ','.join(asked) or '-', r.get('updated_at')))
out.append('')
out.append('BUDGET: anonymous 60/hr per IP; one full poll of one project = 2 + open-PRs requests;')
out.append('        cached rows carry their age and are never presented as live.')
print('\n'.join(out))
PY
}

# --------------------------------------------------------------------------- main

dashboard_usage() {
	cat <<'EOF'
usage: factory/dashboard.sh [flags]

  --json            machine-readable output instead of the table
  --registry PATH   the instance registry (default: factory/dashboard-registry.conf
                    beside this script, or FACTORY_DASHBOARD_REGISTRY)
  --no-fetch        do not fetch origins; HEAD-vs-origin reads the last-known refs, labelled
  -h, --help        this text

Read-only. See the header of this file for the rate budget.
EOF
}

dashboard_main() {
	local tmp entries name kind locator line repo
	tmp=$(mktemp -d)
	# shellcheck disable=SC2064  # the trap must fire with THIS tmp, not a later value of the variable
	trap "rm -rf -- '$tmp'" EXIT

	while [ $# -gt 0 ]; do
		case $1 in
		--json) DASH_JSON=1 ;;
		--no-fetch) DASH_NO_FETCH=1 ;;
		--registry)
			shift
			[ $# -gt 0 ] || {
				printf 'dashboard: --registry needs a path\n' >&2
				return 2
			}
			DASH_REGISTRY=$1
			;;
		-h | --help)
			dashboard_usage
			return 0
			;;
		*)
			printf 'dashboard: unknown argument: %s\n' "$1" >&2
			dashboard_usage >&2
			return 2
			;;
		esac
		shift
	done

	local instances_file="$tmp/instances.ndjson" projects_file="$tmp/projects.ndjson"
	: >"$instances_file"

	# A refused registry is a refused dashboard: the error already named the line, and a table
	# rendered from a registry the script could not fully read would be a lie by omission.
	entries=$(dashboard_registry_read "$DASH_REGISTRY") || return 1

	while IFS=$'\t' read -r name kind locator; do
		[ -n "$name" ] || continue
		case $kind in
		local)
			[ "$locator" = '@self@' ] && locator=$DASH_SELF
			if [ ! -d "$locator" ]; then
				printf '{"instance":"%s","kind":"local","error":"missing checkout: %s"}\n' \
					"$name" "$locator" >>"$instances_file"
				continue
			fi
			dashboard_local_snapshot "$name" "$locator" >>"$instances_file"
			;;
		*)
			printf 'dashboard: registry entry %s: kind %s has no probe in this build\n' \
				"$name" "$kind" >&2
			return 1
			;;
		esac
	done <<<"$entries"

	# The projects: every repo the instances derived, deduplicated, polled once each.
	local repos=() seen=' '
	while IFS= read -r line; do
		[ -n "$line" ] || continue
		case $seen in
		*" $line "*) ;;
		*)
			seen+="$line "
			repos+=("$line")
			;;
		esac
	done < <(python3 -c '
import json
import sys
for line in open(sys.argv[1]):
    line = line.strip()
    if not line:
        continue
    try:
        r = json.loads(line).get("repo")
    except ValueError:
        r = None
    if r:
        print(r)
' "$instances_file")

	: >"$projects_file"
	for repo in ${repos[@]+"${repos[@]}"}; do
		dashboard_project_snapshot "$repo" "$tmp" >>"$projects_file"
	done

	if [ "$DASH_JSON" = 1 ]; then
		dashboard_render "$instances_file" "$projects_file" json
	else
		dashboard_render "$instances_file" "$projects_file" table
	fi
}

# Sourced: the functions above are the deliverable of a leg's source; executed: run the main.
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
	dashboard_main "$@"
fi