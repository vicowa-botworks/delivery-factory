# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154,SC2317
# 610-dashboard-state-box.sh -- the dashboard's local probe reads the #112 state box (#154).
#
# The probe read the checkout-local factory/{log,run,HALT} only, so on a box whose state moved to
# $FACTORY_STATE_DIR/<slug>/ -- the per-component state box H-0491 settled for #112 -- every row
# answered `?` for the tick and `idle` for the lock while the instance ran. The probe now resolves
# the box the same expression factory_state_home derives (factory_repo_key of the target URL under
# factory_slug, '!' folded), reads the box's HALT, run lock and journal first, and keeps the
# checkout-local paths as the fallback for a tree that has never moved -- the reader's side of
# factory_state_redefault's rule: read, never adopt, never create.
#
# What the legs pin:
#   (a) the slug mirror answers exactly what factory_state_home's own expression answers --
#       factory_slug of factory_repo_key, '!' folded -- on both URL dialects, on case, and on the
#       empty answer, with the two documented forms pinned as strings;
#   (b) the box answers: a fixture whose box and legacy paths carry DIFFERENT content gets the
#       box's HALT reason, its journal's last TICK line (not its last line), and the holder of a
#       process holding the box's run lock;
#   (c) the fallback: a fixture with no box for its target keeps answering its legacy paths beside
#       the code -- the 600 leg's fixture shape still reads;
#   (d) the control, the H-0184 shape: the same fixture pointed at an EMPTY state home answers its
#       legacy content, so (b)'s answers are witnessed by the box and not by a coincidence;
#   (e) the ownership gate (#112's rule, read side): a unit whose FACTORY_ROOT names ANOTHER repo
#       reads that repo's box, and with no box for it the checkout's legacy HALT does not answer.
#
# Every leg runs against fixtures under $work: the units dir is pinned empty, DASH_NO_FETCH keeps
# the origin undialled, and the state home is the fixture's -- nothing here touches the live box.

d610_work=$work/dash-610
d610_state=$d610_work/statehome
d610_slug=example.invalid-fx-checkout
d610_units=$d610_work/units
d610_empty=$d610_work/empty-state

mkdir -p -- "$d610_state/$d610_slug/log" "$d610_state/$d610_slug/run" \
	"$d610_units" "$d610_empty" \
	"$d610_work/co-a/factory/log" "$d610_work/co-a/factory/run" \
	"$d610_work/co-b/factory/log" "$d610_work/co-b/factory/run"

# Two fixture checkouts, each a repo whose origin names its target. co-a's target HAS a box in the
# fixture state home and a decoy legacy box beside the code; co-b's target has none of either in
# the state home -- the fallback shape.
git init -q "$d610_work/co-a"
git -C "$d610_work/co-a" config user.email fixture@example.invalid
git -C "$d610_work/co-a" config user.name 'selftest state-box dashboard leg'
git -C "$d610_work/co-a" remote add origin https://example.invalid/fx/checkout.git

git init -q "$d610_work/co-b"
git -C "$d610_work/co-b" config user.email fixture@example.invalid
git -C "$d610_work/co-b" config user.name 'selftest state-box dashboard leg'
git -C "$d610_work/co-b" remote add origin https://example.invalid/fx/other.git

# The decoys: content that names the legacy path, so an answer carrying it is evidence the probe
# read the wrong box.
printf 'legacy halt for a :: halt-target: dash-610-a' >"$d610_work/co-a/factory/HALT"
printf '2026-12-17T00:00:00Z TICK-START legacy-a:777 tree=/legacy log=/legacy.log\n' \
	>"$d610_work/co-a/factory/log/supervisor.log"
touch "$d610_work/co-a/factory/run/lock"
printf 'legacy halt for b' >"$d610_work/co-b/factory/HALT"
printf '2026-12-17T00:00:00Z TICK-START legacy-b:999 tree=/legacy-b log=/legacy-b.log\n' \
	>"$d610_work/co-b/factory/log/supervisor.log"
touch "$d610_work/co-b/factory/run/lock"

# The box co-a's target names: its own HALT, its own journal -- a TICK line followed by a line
# that is NOT a tick, so "the last TICK line" and "the last line" are different answers -- and its
# own run lock, which leg (b) holds open from this shell.
printf 'state-box halt for a :: halt-target: dash-610' >"$d610_state/$d610_slug/HALT"
{
	printf '2026-12-18T00:00:00Z TICK-START state-a:888 tree=/box log=/box.log\n'
	printf '2026-12-18T00:01:00Z a line that is not a tick -- the last TICK answers, not the last line\n'
} >"$d610_state/$d610_slug/log/supervisor.log"
touch "$d610_state/$d610_slug/run/lock"

# The repointed fixture for leg (e): a unit whose ExecStart names co-a but whose FACTORY_ROOT names
# a DIFFERENT repo -- and that repo's box in the fixture state home. co-a's own legacy decoys above
# belong to co-a's origin, not to this target, and must not answer for it.
d610_units2=$d610_work/units-repointed
mkdir -p -- "$d610_units2" "$d610_work/target-b" "$d610_state/example.invalid-fx-target-b"
git init -q "$d610_work/target-b"
git -C "$d610_work/target-b" config user.email fixture@example.invalid
git -C "$d610_work/target-b" config user.name 'selftest state-box dashboard leg'
git -C "$d610_work/target-b" remote add origin https://example.invalid/fx/target-b.git
printf 'ExecStart=%s/factory/factory.sh\nEnvironment=FACTORY_ROOT=%s\n' \
	"$d610_work/co-a" "$d610_work/target-b" >"$d610_units2/fx-repoint.service"
printf '[Timer]\nOnUnitInactiveSec=10m\n' >"$d610_units2/fx-repoint.timer"
printf 'box-for-b' >"$d610_state/example.invalid-fx-target-b/HALT"

# The functions under test, sourced once for the whole leg; the state home and the units dir are
# pinned to the fixture so no leg reads the live box or a live unit (#120's observation 4, the
# same "fixture sees the live machine" class the 600 leg pins beside its own source).
# shellcheck disable=SC1091
. "$HERE/dashboard.sh"
DASH_UNITS_DIR=$d610_units
DASH_STATE_HOME=$d610_state

d610_slug_mirror() {
	local u got want
	for u in \
		'https://example.invalid/fx/checkout.git' \
		'https://GitHub.Example.Invalid/FX/Checkout' \
		'git@example.invalid:fx/checkout.git' \
		'ssh://git@example.invalid/fx/checkout.git' \
		''; do
		want=$(factory_slug "$(factory_repo_key "$u")" | tr '!' '-')
		got=$(dashboard_state_slug "$u")
		if [ "$got" != "$want" ]; then
			echo "  slug for [$u]: got [$got] want [$want]" >&2
			return 1
		fi
	done
	# The two documented forms pinned as strings beside the oracle loop, so a change in
	# common.sh's expression reddens here rather than silently re-keying every box on the box.
	[ "$(dashboard_state_slug 'https://example.invalid/fx/checkout.git')" = "$d610_slug" ] || return 1
	[ -z "$(dashboard_state_slug '')" ] || return 1
	return 0
}
claim_leg '610: the slug mirror answers what factory_state_home answers' d610_slug_mirror

d610_state_box_answers() {
	local out=$d610_work/snap-a.json errf=$d610_work/snap-a.err rc holderpid=$d610_work/holder.pid
	# A dedicated holder process stands in for the tick and is the ONLY holder: python opens
	# the box's run lock, writes its pid, and sleeps. It forks no children, so no fd
	# inheritance can add a holder, and the probe's smallest-pid answer is this process's pid
	# under any pid-allocation state. The earlier shape held the lock in the suite shell with
	# `exec 9>`: bash leaves that fd to every descendant it forks while held, and a post-wrap
	# descendant pid -- lower than the suite shell's -- won the answer once, measured
	# 2026-12-19: holder '120798:bash' against a suite pid of 3822140, the box mid pid-wrap.
	rm -f -- "$holderpid"
	python3 - "$d610_state/$d610_slug/run/lock" "$holderpid" <<'PY' &
import os
import sys
import time

fd = os.open(sys.argv[1], os.O_WRONLY)
with open(sys.argv[2], 'w') as f:
    f.write('%d\n' % os.getpid())
time.sleep(60)
PY
	local hpid=$! i=0
	while [ ! -s "$holderpid" ] && [ "$i" -lt 100 ]; do sleep 0.05; i=$((i + 1)); done
	if [ ! -s "$holderpid" ]; then
		kill "$hpid" 2>/dev/null || true
		echo '  the holder process never planted its fd' >&2
		return 1
	fi
	DASH_NO_FETCH=1
	dashboard_local_snapshot fx-a "$d610_work/co-a" >"$out" 2>"$errf"
	rc=$?
	DASH_NO_FETCH=0
	kill "$hpid" 2>/dev/null || true
	wait "$hpid" 2>/dev/null || true
	[ "$rc" = 0 ] || { echo "  the snapshot died: $(cat "$errf")" >&2; return 1; }
	python3 - "$out" "$(cat "$holderpid")" <<'PY' || return 1
import json
import sys

d = json.load(open(sys.argv[1]))
pid = sys.argv[2]
want = [
    ('halt.set', True),
    ('halt.reason', 'state-box halt for a'),
    ('last_tick.verb', 'TICK-START'),
    ('last_tick.unit', 'state-a:888'),
    ('pass_running', True),
]
problems = []
for path, expected in want:
    cur = d
    for part in path.split('.'):
        cur = cur.get(part) if isinstance(cur, dict) else None
    if cur != expected:
        problems.append('%s=%r want %r' % (path, cur, expected))
holder = d.get('lock_holder') or ''
if not holder.startswith(pid + ':'):
    problems.append('lock_holder=%r want a holder of pid %s' % (holder, pid))
if problems:
    print('  snapshot: ' + '; '.join(problems), file=sys.stderr)
    sys.exit(1)
PY
}
claim_leg '610: the state box answers HALT, the last TICK and the lock' d610_state_box_answers

d610_legacy_fallback() {
	local out=$d610_work/snap-b.json errf=$d610_work/snap-b.err rc
	DASH_NO_FETCH=1
	dashboard_local_snapshot fx-b "$d610_work/co-b" >"$out" 2>"$errf"
	rc=$?
	DASH_NO_FETCH=0
	[ "$rc" = 0 ] || { echo "  the snapshot died: $(cat "$errf")" >&2; return 1; }
	python3 - "$out" <<'PY' || return 1
import json
import sys

d = json.load(open(sys.argv[1]))
want = [
    ('halt.reason', 'legacy halt for b'),
    ('last_tick.unit', 'legacy-b:999'),
    ('pass_running', False),
]
problems = []
for path, expected in want:
    cur = d
    for part in path.split('.'):
        cur = cur.get(part) if isinstance(cur, dict) else None
    if cur != expected:
        problems.append('%s=%r want %r' % (path, cur, expected))
if problems:
    print('  snapshot: ' + '; '.join(problems), file=sys.stderr)
    sys.exit(1)
PY
}
claim_leg '610: no box for the target falls back to the legacy paths' d610_legacy_fallback

d610_empty_home_control() {
	local out=$d610_work/snap-a-ctl.json errf=$d610_work/snap-a-ctl.err rc
	# The control: the SAME fixture, pointed at a state home that holds no box for it. If this
	# leg answered the box's content too, leg (b) would prove nothing -- the decoy legacy paths
	# must be what an empty home falls through to.
	DASH_STATE_HOME=$d610_empty
	DASH_NO_FETCH=1
	dashboard_local_snapshot fx-a-ctl "$d610_work/co-a" >"$out" 2>"$errf"
	rc=$?
	DASH_NO_FETCH=0
	DASH_STATE_HOME=$d610_state
	[ "$rc" = 0 ] || { echo "  the snapshot died: $(cat "$errf")" >&2; return 1; }
	python3 - "$out" <<'PY' || return 1
import json
import sys

d = json.load(open(sys.argv[1]))
want = [
    ('halt.reason', 'legacy halt for a'),
    ('last_tick.unit', 'legacy-a:777'),
]
problems = []
for path, expected in want:
    cur = d
    for part in path.split('.'):
        cur = cur.get(part) if isinstance(cur, dict) else None
    if cur != expected:
        problems.append('%s=%r want %r' % (path, cur, expected))
if problems:
    print('  snapshot: ' + '; '.join(problems), file=sys.stderr)
    sys.exit(1)
PY
}
claim_leg '610: an empty state home answers the legacy content' d610_empty_home_control

# (e) The gate: co-a's unit repointed at target-b. (a) the box for the TARGET answers and the row's
# repo follows the target; (b) with that box removed, the legacy HALT beside co-a's code does NOT
# answer -- the fallback belongs to a tree whose target is its own origin, never another's.
d610_repointed_gate() {
	(
		set +e
		fakebin=$d610_work/fakebin2
		mkdir -p -- "$fakebin"
		# A fake manager: the real systemctl would dial the live user bus from a leg, and the
		# probe asks it for the fixture unit the moment a unit matches.
		printf '#!/bin/sh\ncase "$*" in *is-active*) printf "inactive\\n" ;; esac\nexit 0\n' \
			>"$fakebin/systemctl"
		chmod +x -- "$fakebin/systemctl"
		PATH="$fakebin:$PATH"
		export PATH
		DASH_UNITS_DIR=$d610_units2
		DASH_NO_FETCH=1
		out=$d610_work/snap-repoint.json
		# (a) The target's box answers; the repo follows the target, not the checkout.
		dashboard_local_snapshot fx-r "$d610_work/co-a" >"$out" 2>/dev/null || exit 1
		python3 - "$out" <<'PY' || exit 1
import json
import sys

d = json.load(open(sys.argv[1]))
want = [
    ('repo', 'fx/target-b'),
    ('repo_source', 'unit-factory-root'),
    ('halt.reason', 'box-for-b'),
]
problems = []
for path, expected in want:
    cur = d
    for part in path.split('.'):
        cur = cur.get(part) if isinstance(cur, dict) else None
    if cur != expected:
        problems.append('%s=%r want %r' % (path, cur, expected))
if problems:
    print('  repointed: ' + '; '.join(problems), file=sys.stderr)
    sys.exit(1)
PY
		# (b) No box for the target: the legacy answer is refused.
		rm -f -- "$d610_state/example.invalid-fx-target-b/HALT"
		dashboard_local_snapshot fx-r "$d610_work/co-a" >"$out" 2>/dev/null || exit 1
		python3 - "$out" <<'PY' || exit 1
import json
import sys

d = json.load(open(sys.argv[1]))
if d.get('halt', {}).get('set'):
    print('  repointed: a box-less target answered halt %r' % d.get('halt'), file=sys.stderr)
    sys.exit(1)
PY
		exit 0
	)
}
claim_leg '610: a repointed target reads its own box, never the legacy' d610_repointed_gate
