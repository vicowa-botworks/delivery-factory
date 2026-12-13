# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2153,SC2154,SC2317
# 600-dashboard-read-path.sh -- the dashboard reads what it says, refuses what it cannot read,
# and writes nothing but its own status ref (#115).
#
# What the legs pin:
#   (a) the registry refuses any line it cannot read -- naming the line -- and reads back every
#       line it can;
#   (b) a fixture checkout answers every local field: the HALT marker, the journal's last TICK
#       line, the armed unit (none-armed under a pinned units dir), the unfetched origin, the
#       repo derived from the checkout's own origin;
#   (c) the budget arithmetic: a full poll costs 2 + open PRs, and the verdict refuses only a
#       measured insufficiency;
#   (d) the cache labels its age, honours its TTL, and a stale cache answers `stale`, never a row;
#   (e) end to end: --cache-only answers an error row when the cache is empty and the labelled
#       cached row when it is planted -- never an empty table;
#   (f) the read-only pin, in text and in a mutant: the only push invocations ride
#       refs/heads/h-status-*, never a force, and no GitHub write verb exists in the file -- the
#       control plants a force push and demands the scan fire;
#   (g) the timer stamps: both dialects the manager prints -- raw microseconds and systemd 259's
#       human stamp -- answer one sane ISO instant, and the floor (never, empty, unparseable,
#       overflow) answers nothing without killing the snapshot.
#
# Every leg runs against a fixture: the units dir is pinned empty (no live unit is read), the API
# is a dead port, the cache and the registry are scratch files. Nothing here touches the live box.

d600_work=$work/dash-600
d600_co=$d600_work/checkout
d600_units=$d600_work/units
d600_cache=$d600_work/cache
d600_reg=$d600_work/registry.conf
mkdir -p -- "$d600_co/factory/log" "$d600_co/factory/run" "$d600_units" "$d600_cache"

# The fixture checkout: a git repo whose origin is a URL shape (so the derived repo is stable and
# independent of the scratch path), a HALT marker, a journal with one TICK line, an empty run
# lock. --no-fetch means the origin is never dialled.
git -C "$d600_co" init --quiet -b main
echo fixture >"$d600_co/README"
git -C "$d600_co" add README
git -C "$d600_co" -c user.name=dash -c user.email=dash@example.invalid \
	commit --quiet -m 'fixture: the checkout the dashboard reads'
git -C "$d600_co" remote add origin https://example.invalid/fx/checkout.git
printf 'halted for the leg :: halt-target: dash-600' >"$d600_co/factory/HALT"
printf '2026-12-10T00:00:00Z TICK-START unclaimed:99 tree=%s log=%s\n' \
	"$d600_co" "$d600_work/tick.log" >"$d600_co/factory/log/supervisor.log"
touch "$d600_co/factory/run/lock"
printf 'fx local %s\n' "$d600_co" >"$d600_reg"

# The functions under test, sourced once for the whole leg; the cache is pinned to the fixture so
# no leg ever reads or writes the state home.
# shellcheck disable=SC1091
. "$HERE/dashboard.sh"
DASH_CACHE_DIR=$d600_cache
# The units dir is pinned for the in-process legs too: sourcing dashboard.sh leaves DASH_UNITS_DIR
# at the live user's units dir, and only the two subprocess legs passed the fixture's. The header's
# claim above ("no live unit is read") is true of every leg in this file only with this pin beside
# it -- #120's observation 4, the same "fixture sees the live machine" class c1c90cf fixed.
DASH_UNITS_DIR=$d600_units

d600_registry_refuses() {
	local tab=$'\t' errf
	errf=$d600_work/refuse.err
	printf 'inst local %s\n' "$d600_co" >"$d600_reg"
	printf 'two fields only\n' >>"$d600_reg"
	if dashboard_registry_read "$d600_reg" >/dev/null 2>"$errf"; then
		echo '  a two-field line was read as an entry' >&2
		return 1
	fi
	grep -q ':2:' "$errf" || { echo '  the refusal did not name the line' >&2; return 1; }
	printf 'weird kind x y\n' >"$d600_reg"
	if dashboard_registry_read "$d600_reg" >/dev/null 2>&1; then
		echo '  an unknown kind was read as an entry' >&2
		return 1
	fi
	printf '# a comment\n\ninst local %s\n' "$d600_co" >"$d600_reg"
	local out
	out=$(dashboard_registry_read "$d600_reg" 2>/dev/null) || {
		echo '  a good registry refused' >&2
		return 1
	}
	[ "$out" = "inst${tab}local${tab}$d600_co" ] || {
		echo "  the good registry read back as [$out]" >&2
		return 1
	}
	return 0
}
claim_leg '600: the registry refuses what it cannot read' d600_registry_refuses

d600_local_fields() {
	local out=$d600_work/snap.json errf=$d600_work/snap.err rc
	DASH_NO_FETCH=1
	dashboard_local_snapshot fx "$d600_co" >"$out" 2>"$errf"
	rc=$?
	DASH_NO_FETCH=0
	[ "$rc" = 0 ] || { echo "  the snapshot died: $(cat "$errf")" >&2; return 1; }
	python3 - "$out" <<'PY' || return 1
import json
import sys

d = json.load(open(sys.argv[1]))
want = [
    ('instance', 'fx'),
    ('kind', 'local'),
    ('halt.set', True),
    ('last_tick.verb', 'TICK-START'),
    ('last_tick.unit', 'unclaimed:99'),
    ('timer.state', 'none-armed'),
    ('origin_state', 'unfetched'),
    ('repo', 'fx/checkout'),
    ('repo_source', 'checkout-origin'),
    ('source', 'measured'),
]
missing = []
for path, expected in want:
    cur = d
    for part in path.split('.'):
        cur = cur.get(part) if isinstance(cur, dict) else None
    if cur != expected:
        missing.append('%s=%r want %r' % (path, cur, expected))
if missing:
    print('  snapshot: ' + '; '.join(missing), file=sys.stderr)
    sys.exit(1)
PY
}
claim_leg '600: a fixture checkout answers every field' d600_local_fields

d600_budget_arithmetic() {
	[ "$(dashboard_poll_cost 3)" = 5 ] || return 1
	[ "$(dashboard_poll_cost 0)" = 2 ] || return 1
	[ "$(dashboard_budget_verdict 5 2)" = poll ] || return 1
	[ "$(dashboard_budget_verdict 1 2)" = refuse ] || return 1
	[ "$(dashboard_budget_verdict '' 2)" = poll ] || return 1
	return 0
}
claim_leg '600: the budget arithmetic pins 2 + open PRs' d600_budget_arithmetic

d600_cache_cycle() {
	local rowf=$d600_work/cache-row.json row
	printf '{"repo":"fx/checkout","open_issues":4,"open_prs":1,"pull_requests":[]}' >"$rowf"
	dashboard_cache_write fx/checkout "$rowf" || { echo '  the cache write failed' >&2; return 1; }
	dashboard_cache_state fx/checkout || {
		echo '  the cache did not serve its own write' >&2
		return 1
	}
	row=$(dashboard_cache_emit fx/checkout) || { echo '  the emit died' >&2; return 1; }
	grep -q '"source": "cache"' <<<"$row" || { echo "  the row is not labelled cache: $row" >&2; return 1; }
	# The label is pinned as an integer, not as 0: the write stamps `date -u +%s` and the state
	# recomputes it, so a second-boundary crossing between the two reads makes the age 1 --
	# measured 3/3 by construction (spin to frac >= 0.90, write, 0.2 s load gap, state) and hit
	# naturally by the loaded suite run at cc2b100a. Production is correct at 1 (the renderer
	# prints cache(1s)); the exact-instant contract is the TTL half below, which is deterministic
	# through the hand-aged polled_at. Decision: H-0499.
	grep -Eq '"cache_age_s": [0-9]+' <<<"$row" || { echo '  the row carries no integer age' >&2; return 1; }
	# age the write backwards: past the TTL the ttl mode must refuse, naming the age
	python3 - "$DASH_CACHE_DIR/fx-checkout.json" <<'PY' || return 1
import json
import sys

p = sys.argv[1]
d = json.load(open(p))
d['polled_at'] = 1
json.dump(d, open(p, 'w'))
PY
	dashboard_cache_state fx/checkout ttl && {
		echo '  a stale cache answered under the TTL' >&2
		return 1
	}
	case $DASH_CACHE_ERR in
	stale*) ;;
	*)
		echo "  the stale reason did not name its age: [$DASH_CACHE_ERR]" >&2
		return 1
		;;
	esac
	dashboard_cache_state fx/checkout || {
		echo '  without a TTL the stale cache still answers' >&2
		return 1
	}
	return 0
}
claim_leg '600: the cache labels its age and honours its TTL' d600_cache_cycle

d600_end_to_end() {
	# A cache dir of its own: the cache-cycle leg leaves its aged row behind in the shared one,
	# and this leg's first demand is that the cache be empty.
	local e2e_cache=$d600_work/cache-e2e out rc
	mkdir -p -- "$e2e_cache"
	out=$(FACTORY_DASHBOARD_REGISTRY=$d600_reg FACTORY_DASHBOARD_UNITS_DIR=$d600_units \
		FACTORY_DASHBOARD_CACHE_DIR=$e2e_cache FACTORY_DASHBOARD_API=http://127.0.0.1:9 \
		bash "$HERE/dashboard.sh" --no-fetch --cache-only --json 2>&1)
	rc=$?
	[ "$rc" = 0 ] || { echo "  the run died: rc=$rc out=$out" >&2; return 1; }
	grep -q 'the cache is absent' <<<"$out" || {
		echo '  an empty cache did not answer an error row' >&2
		return 1
	}
	# plant the cached row for the fixture's repo: the same run now answers it, labelled
	printf '{"repo":"fx/checkout","open_issues":4,"open_prs":1,"pull_requests":[]}' \
		>"$d600_work/plant-row.json"
	DASH_CACHE_DIR=$e2e_cache dashboard_cache_write fx/checkout "$d600_work/plant-row.json" || {
		echo '  the planted cache write failed' >&2
		return 1
	}
	out=$(FACTORY_DASHBOARD_REGISTRY=$d600_reg FACTORY_DASHBOARD_UNITS_DIR=$d600_units \
		FACTORY_DASHBOARD_CACHE_DIR=$e2e_cache FACTORY_DASHBOARD_API=http://127.0.0.1:9 \
		bash "$HERE/dashboard.sh" --no-fetch --cache-only --json 2>&1) || {
		echo '  the planted-cache run died' >&2
		return 1
	}
	grep -q '"source": "cache"' <<<"$out" || {
		echo "  the planted cache did not answer a labelled row: $out" >&2
		return 1
	}
	grep -q 'fx/checkout' <<<"$out" || { echo '  the planted project row is missing' >&2; return 1; }
	return 0
}
claim_leg '600: --cache-only answers, never an empty table' d600_end_to_end

d600_readonly_pin() {
	local f=$HERE/dashboard.sh mut=$d600_work/mutant.sh n withref force verb
	# Every push invocation in the file rides $ref -- the h-status ref -- and none is a force.
	n=$(grep -cE '^[[:space:]]*(if |elif )?git .* push |^[[:space:]]*abox push ' "$f" || true)
	[ "$n" = 2 ] || { echo "  $n push invocations, want 2" >&2; return 1; }
	withref=$(grep -E '^[[:space:]]*(if |elif )?git .* push |^[[:space:]]*abox push ' "$f" |
		grep -vc '\$ref' || true)
	[ "$withref" = 0 ] || { echo '  a push does not ride $ref' >&2; return 1; }
	force=$(grep -E '^[[:space:]]*(if |elif )?git .* push |^[[:space:]]*abox push ' "$f" |
		grep -cE '\-\-force|(^|[[:space:]])-f([[:space:]]|$)' || true)
	[ "$force" = 0 ] || { echo '  a push is a force' >&2; return 1; }
	# No GitHub write verb exists in the file at all: the dashboard reads state, it never moves it.
	for verb in pr-merge pr-close pr-reopen issue-close issue-create; do
		if grep -q "$verb" "$f"; then
			echo "  the file carries $verb" >&2
			return 1
		fi
	done
	# The control, the H-0184 shape: a planted force push must make the scan fire -- a scan that
	# cannot go red proves nothing. The mutant is scanned, never run. Two traps in the plant, both
	# measured: the file ends without a trailing newline, so the plant carries its own or it joins
	# `fi`; and the scan's grammar is `git .* push `, which wants a token between git and push --
	# a bare `git push --force` never matches it. The plant wears the file's own shape.
	cat "$f" >"$mut"
	printf '\n\tgit -C "$rdir" push --quiet --force origin main\n' >>"$mut"
	n=$(grep -cE '^[[:space:]]*(if |elif )?git .* push |^[[:space:]]*abox push ' "$mut" || true)
	[ "$n" = 3 ] || { echo "  the mutant scan read $n pushes, want 3" >&2; return 1; }
	force=$(grep -E '^[[:space:]]*(if |elif )?git .* push |^[[:space:]]*abox push ' "$mut" |
		grep -cE '\-\-force|(^|[[:space:]])-f([[:space:]]|$)' || true)
	[ "$force" -ge 1 ] || { echo '  the mutant force push went unread' >&2; return 1; }
	return 0
}
claim_leg '600: the only write is the status ref, never a force' d600_readonly_pin

# (g) The manager's two dialects, both measured on systemd 259.9 -- the blocking review item of
# #120. A planted .timer/.service pair whose ExecStart is the fixture checkout's factory.sh, and a
# fake systemctl on PATH answering only that pair: the leg never dials the real manager, and the
# whole leg runs in a subshell so the fake PATH, the planted units dir and the exported answers
# cannot leak into any later leg. set +e inside the subshell because the suite's errexit state is
# not the leg's to inherit: every case below captures the snapshot's rc by hand.
d600_timer_stamps() {
	(
		set +e
		tdir=$d600_work/units-timer
		fakebin=$d600_work/fakebin
		mkdir -p -- "$tdir" "$fakebin"
		printf 'ExecStart=%s/factory/factory.sh\n' "$d600_co" >"$tdir/fx-dash.service"
		printf '[Timer]\nOnUnitInactiveSec=10m\n' >"$tdir/fx-dash.timer"
		cat >"$fakebin/systemctl" <<'FAKE'
#!/bin/sh
# The fake manager: answers the planted pair and nothing else.
case "$*" in
*is-active*) printf 'active\n' ;;
*LastTriggerUSec*) printf '%s\n' "${D600_LAST-}" ;;
*NextElapseUSecRealtime*) printf '%s\n' "${D600_NEXT-}" ;;
esac
exit 0
FAKE
		chmod +x -- "$fakebin/systemctl"
		PATH="$fakebin:$PATH"
		export PATH
		DASH_UNITS_DIR=$tdir
		DASH_NO_FETCH=1
		errf=$d600_work/timer-stamps.err

		# One case: plant the manager's answers, snapshot, pin the rendered JSON. Every case
		# asserts the unit and the state too, so none can pass vacuously on a none-armed timer.
		d600_case() { # <last> <next> <want-last> <want-next> <label>
			D600_LAST=$1
			D600_NEXT=$2
			export D600_LAST D600_NEXT
			out=$d600_work/timer-snap.json
			dashboard_local_snapshot fx "$d600_co" >"$out" 2>"$errf"
			rc=$?
			[ "$rc" = 0 ] || { echo "  [$5] the snapshot died rc=$rc: $(cat "$errf")" >&2; return 1; }
			python3 - "$out" "$3" "$4" <<'PY' || return 1
import json, sys

d = json.load(open(sys.argv[1]))
want_last, want_next = sys.argv[2], sys.argv[3]
t = d.get('timer', {})
problems = []
if t.get('unit') != 'fx-dash.timer':
    problems.append('timer.unit=%r want fx-dash.timer' % t.get('unit'))
if t.get('active') != 'active':
    problems.append('timer.active=%r want active' % t.get('active'))
if t.get('last_trigger') != want_last:
    problems.append('last_trigger=%r want %r' % (t.get('last_trigger'), want_last))
if t.get('next') != want_next:
    problems.append('next=%r want %r' % (t.get('next'), want_next))
if problems:
    print('  ' + '; '.join(problems), file=sys.stderr)
    sys.exit(1)
PY
		}

		# The raw-µs dialect: 1765357200123456 µs is 2025-12-10T09:00:00Z (the oracle:
		# date -u -d @1765357200). The pre-fix code rendered year 55943912 from this shape.
		d600_case 1765357200123456 1765357260123456 '2025-12-10T09:00:00Z' '2025-12-10T09:01:00Z' raw-µs || exit 1
		# systemd 259's human stamp, measured on this box: the EST abbreviation is UTC-5, and GNU
		# date knows that -- python's %Z would not. us_to_iso pins LC_ALL=C on its date call, so
		# the stamp must be planted in C-locale weekday spelling (Fri, not Fri) or date refuses it.
		d600_case 'Fri 2026-12-11 10:05:52 EST' '' '2026-12-11T15:05:52Z' '' human-stamp || exit 1
		# 0 means never; empty means the manager has no realtime next (an OnUnitInactiveSec timer).
		d600_case 0 '' '' '' never-and-empty || exit 1
		# The documented floor: unparseable reads as nothing, and the snapshot lives.
		d600_case 'not-a-timestamp' '' '' '' unparseable-floor || exit 1
		# The sharp edge the review named: a value whose seconds overflow gmtime must empty its
		# field, not kill the python block -- the pre-fix code had gmtime outside the try.
		d600_case 99999999999999999999 '' '' '' overflow-edge || exit 1
		# The ceiling's two sides: the last printable instant answers, one second past it is floor.
		d600_case 253402300799000000 '' '9999-12-31T23:59:59Z' '' ceiling-edge || exit 1
		d600_case 253402300800000000 '' '' '' above-ceiling || exit 1
		exit 0
	)
}
claim_leg '600: the timer stamps answer both dialects as one instant' d600_timer_stamps