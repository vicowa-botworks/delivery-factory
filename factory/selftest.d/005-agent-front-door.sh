# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154,SC1090,SC1091,SC2163
# 005-agent-front-door.sh -- `factory/install.sh` is the agent's front door: named checks before
# any write, `install-timer.sh` as the only writer, and a machine-readable envelope (H-0410).
#
# Requirement: an automation must be able to install this harness unattended and branch on the
# result. The front door adds checks and a verdict and NO policy: units are written by
# `install-timer.sh`, and every success claim is read back from systemd and the files afterwards
# -- never from the installer's own last line.
#
# Legs:
#   1. no --target is a refusal at rc 2 with the reason in the envelope, not an install of nothing;
#   2. `gh` that is present but unauthenticated stops the sequence BEFORE any handoff, and no
#      unit file appears;
#   3. a healthy dry run ends ok:true, writes no unit files, and carries the named checks;
#   4. both reviewer knobs empty is a refusal (H-0116's rule, enforced at install time);
#   5. an install through the fake systemctl writes the pair, pins the target and the reviewer
#      into the unit, enables the timer, and the self-verify reads all of it back;
#   6. --verify on a name with no files fails on unit-files, not on vibes;
#   7. a harness tree its trunk has moved past is warned about BEFORE install-timer refuses, and
#      the refusal lands in the envelope as install-timer:fail, rc 1 (#249's rule, front-displayed).
#   8. `--uninstall --dry-run` says `dry run only`, claims no removal, leaves the timer on disk,
#      and journals TIMER-REMOVE-DRY rather than the act's TIMER-REMOVED (the review's item 1);
#   9. a real removal is read back -- envelope `read-back:pass`, files gone, `--verify` then refuses;
#  10. tearing down a name nothing installed verifies absence instead of claiming `removed <name>`;
#  11. a `--name` carrying a quote, a backslash and a tab still produces one parseable envelope,
#      because an unparseable verdict is the same silence as no verdict;
#  12. `--target` resolves the unit name the install path wrote (the origin slug), so a clone in a
#      renamed directory is not installed under one name and uninstalled under another;
#  13. a teardown whose files are gone but whose unit systemd still lists is REFUSED -- the
#      read-back's refusal arm, reachable only because the shim can be told to lie (H5_SC_STALE);
#  14. a writer that exits 0 over unit files it never deleted is REFUSED too (`H5_RM_LIES`): the
#      read-back outranks `install-timer-remove:pass`, which is the whole doctrine in one envelope.
#
# The fake `gh` here is strict for every verb the FRONT DOOR asserts on (auth status, repo view,
# the two api probes) and deliberately soft for the incidental calls `install-timer.sh` makes
# while rendering units -- those verbs belong to install-timer's own legs, and a shim that
# shrugs is wrong exactly where a leg asserts. The fake `systemctl --user` is a state machine
# over files: enablement is a file, `cat` prints the unit file that was actually written, and
# `list-timers` answers an elapse only when enabled -- so claim 5 cannot pass on an install that
# wrote files but never armed the timer. One deliberate exception to "answers out of the files":
# `H5_SC_STALE=1` makes `list-unit-files` keep answering a row the disk no longer supports, because
# claim 13 needs a manager that disagrees with the filesystem and nothing else can put it there.

h5_root=$(cd -- "$HERE/.." && pwd)
h5_work=$work/agent-front-door
h5_bin=$h5_work/bin
h5_harness=$h5_work/harness
h5_target=$h5_work/target
h5_units=$h5_work/units

h5_say() { printf '            %s\n' "$1" >&2; }

mkdir -p "$h5_bin" "$h5_units" "$h5_work/log" "$h5_work/run" "$h5_work/ledger"

# ---- fake gh: strict on the front door's verbs, soft on the installer's incidental ones ----
cat >"$h5_bin/gh" <<'H5GH'
#!/usr/bin/env bash
printf '%s\n' "gh $*" >>"$H5_GH_LOG"
case "$1" in
--version) printf 'gh version fixture\n'; exit 0 ;;
auth)
	[ "${H5_AUTH:-0}" = 1 ] && { printf 'gh: not logged in\n' >&2; exit 1; }
	exit 0 ;;
repo)
	[ "${H5_REPO:-0}" = 1 ] && { printf 'gh: could not read that repository\n' >&2; exit 1; }
	exit 0 ;;
api)
	# orgs/<o>/teams/<t> and users/<u>: reviewer probes. H5_TEAM=1 answers "not found".
	[ "${H5_TEAM:-0}" = 1 ] && { printf 'gh: HTTP 404\n' >&2; exit 1; }
	printf '{}\n'
	exit 0 ;;
*)
	# Incidental surface: install-timer's unit rendering may ask gh things. Answering softly is
	# honest HERE because no claim in this leg asserts on these calls; the shim still LOGS them.
	printf '[]\n'
	exit 0 ;;
esac
H5GH
chmod +x "$h5_bin/gh"

# ---- fake systemctl --user: a state machine over files, not a shrug ----
cat >"$h5_bin/systemctl" <<'H5SC'
#!/usr/bin/env bash
printf '%s\n' "systemctl $*" >>"$H5_SC_LOG"
[ "${1-}" = "--user" ] && shift || {
	printf 'fixture systemctl: only --user is modelled, got: %s\n' "$*" >&2
	exit 1
}
cmd=${1-}
shift || true
case "$cmd" in
is-system-running) printf 'running\n'; exit 0 ;;
daemon-reload | reset-failed) exit 0 ;;
enable)
	for a in "$@"; do
		case "$a" in *.timer) printf 'enabled\n' >"$H5_SYSCTL/$(basename "$a").enable" ;; esac
	done
	exit 0 ;;
disable)
	for a in "$@"; do
		case "$a" in *.timer) printf 'disabled\n' >"$H5_SYSCTL/$(basename "$a").enable" ;; esac
	done
	exit 0 ;;
start | restart | stop) exit 0 ;;
is-active)
	[ -f "$H5_SYSCTL/${1}.enable" ] && printf 'active\n' || printf 'inactive\n'
	exit 0 ;;
cat)
	f="$H5_UNITS_DIR/$1"
	[ -f "$f" ] && cat "$f" || {
		printf 'No unit %s.\n' "$1" >&2
		exit 1
	}
	exit 0 ;;
list-unit-files)
	# The pattern is the trailing NON-flag argument (`--no-legend --no-pager NAME.timer`);
	# treating $1 as the pattern makes the shim answer "no such unit" for units that exist --
	# a fixture lie that reads as a real enablement failure.
	pat=
	for h5a in "$@"; do
		case "$h5a" in
		-*) ;;
		*) pat=$h5a ;;
		esac
	done
	[ -n "$pat" ] || pat='*'
	# H5_SC_STALE=1 keeps answering a row after the unit file is gone. The read-back in
	# `install.sh do_uninstall` exists for exactly one machine state -- the delete landed and
	# systemd still lists the unit, a daemon-reload that never took -- and a stub that derives
	# its whole answer from the files cannot produce that state. Without this knob the arm is
	# a branch nobody has watched run.
	if [ "${H5_SC_STALE:-0}" = "1" ]; then
		printf '%s enabled static\n' "$pat"
		exit 0
	fi
	shopt -s nullglob
	for f in "$H5_UNITS_DIR"/$pat; do
		[ -e "$f" ] || continue
		b=$(basename "$f")
		st=disabled
		[ -f "$H5_SYSCTL/$b.enable" ] && st=$(cat "$H5_SYSCTL/$b.enable")
		printf '%s %s static\n' "$b" "$st"
	done
	exit 0 ;;
list-timers)
	t=
	for h5a in "$@"; do
		case "$h5a" in
		-*) ;;
		*) t=$h5a ;;
		esac
	done
	# H5_SC_BLANK_TIMER=1 answers the way real systemd answers for a timer it has never heard of
	# -- measured on this box, four lines, the second one EMPTY:
	#   NEXT LEFT LAST PASSED UNIT ACTIVATES$
	#   $
	#   0 timers listed.$
	#   Pass --all to see loaded but inactive timers, too.$
	# `sed -n 2p` takes that empty line and `awk '{print $1, $2}'` turns it into a single space,
	# which is a NON-EMPTY string: that is how `timer-scheduled` came to answer PASS with `next= `
	# on a machine holding nothing. A stub that prints only a header cannot produce the state, so
	# the claim about it would guard nothing.
	if [ "${H5_SC_BLANK_TIMER:-0}" = "1" ]; then
		printf 'NEXT LEFT LAST PASSED UNIT ACTIVATES\n\n0 timers listed.\nPass --all to see loaded but inactive timers, too.\n'
		exit 0
	fi
	printf 'NEXT LEFT LAST PASSED UNIT ACTIVATES\n'
	if [ -f "$H5_SYSCTL/$t.enable" ]; then
		printf 'Fri 2026-11-27 00:00:00 UTC 9min left n/a n/a %s %s.service\n' "$t" "${t%.timer}"
	fi
	exit 0 ;;
show)
	printf 'ActiveState=active\n'
	exit 0 ;;
*)
	printf 'fixture systemctl: unhandled verb: %s\n' "$cmd" >&2
	exit 9 ;;
esac
H5SC
chmod +x "$h5_bin/systemctl"

cat >"$h5_bin/rm" <<'H5RM'
#!/usr/bin/env bash
# H5_RM_LIES=1: take the deletion, report success, delete nothing. Claim 14 needs a writer that
# returns 0 over a unit file still on disk -- the phantom this PR exists to kill, spelled where it
# can still happen even after this PR: not in the front door's own arithmetic but in the tool it
# hands the work to. /bin/rm is addressed absolutely on purpose -- `command rm` would resolve
# through PATH, find this shim, and recurse. Without the knob this is rm with one extra line.
if [ "${H5_RM_LIES:-0}" = "1" ]; then
	printf 'rm-lie: %s\n' "$*" >>"${H5_RM_LOG:-/dev/null}"
	exit 0
fi
exec /bin/rm "$@"
H5RM
chmod +x "$h5_bin/rm"

cat >"$h5_bin/loginctl" <<'H5LC'
#!/usr/bin/env bash
# `--value` prints the bare value; without it, the property line. The caller passes --value;
# echoing the pair anyway reads as "linger is not yes" and silently degrades a pass to a warn.
for a in "$@"; do
	[ "$a" = "--value" ] && { printf '%s\n' "${H5_LINGER:-no}"; exit 0; }
done
printf 'Linger=%s\n' "${H5_LINGER:-no}"
H5LC
chmod +x "$h5_bin/loginctl"

# ---- fixture trees ----
# The harness tree holds a COPY of the four shipped scripts it needs (the front door, the only
# writer, the rulebook, and the entry point install-timer insists on), on its own origin, at its
# trunk. A copy, not a symlink: install-timer's #249 check positions `$FACTORY_HARNESS` against
# its origin, and the real worktree is dirty and branch-ahead by construction mid-suite.
# `h5_run` pins the pair (`FACTORY_HARNESS`, `FACTORY_DIR`) to this fixture for the same reason:
# under a tick the ambient `FACTORY_HARNESS` is exported (the unit's own Environment line), the
# suite door re-binds it to the suite tree but the export survives the re-bind, and an unpinned
# handoff lets install-timer position the SUITE tree instead -- a tree one commit ahead of its
# trunk refuses, and every leg reading the rendered unit dies with that one refusal (issue #57,
# measured 1 Dec on a clone whose origin/main lagged its content: 13 FAIL instead of 2). The pin
# is what makes the fixture's answer its own; leg 3b below plants the leak and demands it.
h5_up=$h5_work/harness-upstream
# The identity scan (leg 000) reads every file under selftest.d/ and reddens ANY repository
# creation without an identity within 3 lines -- including this bare upstream, which commits
# nothing: the rule is textual on purpose, so the bare repo carries the line too.
git init -q --bare -b main "$h5_up"
git -C "$h5_up" config user.email upstream@example.invalid
git init -q -b main "$h5_harness"
git -C "$h5_harness" config user.email front-door@example.invalid
mkdir -p "$h5_harness/factory"
cp "$h5_root/factory/common.sh" "$h5_root/factory/install.sh" "$h5_root/factory/install-timer.sh" \
	"$h5_root/factory/watchlist.sh" "$h5_root/factory/factory.sh" "$h5_harness/factory/"
chmod +x "$h5_harness/factory/"*.sh
printf 'fixture harness\n' >"$h5_harness/README"
git -C "$h5_harness" add -A
git -C "$h5_harness" commit -q -m 'fixture: harness at trunk'
git -C "$h5_harness" remote add origin "$h5_up"
git -C "$h5_harness" push -q -u origin main

git init -q -b main "$h5_target"
git -C "$h5_target" config user.email target@example.invalid
git -C "$h5_target" remote add origin https://example.invalid/newcomer/newproject.git

h5_run() { # h5_run <stdout-file> <stderr-file> [VAR=VAL ...] [install.sh args ...] -> rc
	# Assignments and flags both arrive in "$@": anything shaped like NAME=value becomes an
	# environment override for the child (and wins over the fixture defaults, because env
	# applies last-wins), everything else is an argument. `env A=1 B=2 prog args` is the only
	# position where bash reads assignments -- prefixing them to "$@" verbatim would hand
	# `--json` to env as the program name.
	local out=$1 err=$2
	shift 2
	local envs=() args=() a
	for a in "$@"; do
		case "$a" in
		[A-Za-z_]*=*) envs+=("$a") ;;
		*) args+=("$a") ;;
		esac
	done
	set +e
	env PATH="$h5_bin:$PATH" HOME="$HOME" \
		H5_GH_LOG="$h5_work/gh.log" H5_SC_LOG="$h5_work/sysctl.log" \
		H5_SYSCTL="$h5_work/sysd" H5_UNITS_DIR="$h5_units" \
		FACTORY_UNITS_DIR="$h5_units" FACTORY_LOG="$h5_work/log" FACTORY_RUN="$h5_work/run" \
		FACTORY_LEDGER="$h5_work/ledger" FACTORY_ROOT="$h5_target" \
		FACTORY_HARNESS="$h5_harness" FACTORY_DIR="$h5_harness/factory" \
		"${envs[@]}" "$h5_harness/factory/install.sh" "${args[@]}" >"$out" 2>"$err"
	local rc=$?
	set -e
	return $rc
}
mkdir -p "$h5_work/sysd"
h5_reset() { rm -rf "$h5_work/units" "$h5_work/sysd" "$h5_work/gh.log" "$h5_work/sysctl.log" "$h5_work/log";
	mkdir -p "$h5_work/units" "$h5_work/sysd" "$h5_work/log"; : >"$h5_work/gh.log"; : >"$h5_work/sysctl.log"; }
# units_empty: the strongest negative claim available -- nothing was handed to the writer.
h5_units_empty() {
	local n
	n=$(find "$h5_units" -maxdepth 1 -name '*-factory.*' | grep -c . || true)
	[ "$n" = "0" ] || { h5_say "expected no unit files, found $n:"; find "$h5_units" -maxdepth 1 | sed 's/^/              /' >&2; return 1; }
}
h5_json_has() { # <envelope-file> <jq> <label> -- and its failure is the CLAIM's failure:
	# an assertion that only prints while the function returns the NEXT command's status is a
	# check that passes because the command after it was innocent.
	jq -e "$2" "$1" >/dev/null 2>&1 && return 0
	h5_say "envelope failed: $2 ($3)"
	sed 's/^/              /' "$1" >&2
	return 1
}

# 1. install with no target: refusal, reason in the envelope, no handoff.
h5_no_target() {
	h5_reset
	local rc=0
	h5_run "$h5_work/out" "$h5_work/err" --json || rc=$?
	[ "$rc" = 2 ] || { h5_say "no-target rc=$rc, want 2"; return 1; }
	h5_json_has "$h5_work/out" '.ok == false' 'ok' || return 1
	h5_json_has "$h5_work/out" '.reason | contains("--target")' 'reason names --target' || return 1
	h5_units_empty
	if grep -q 'install-timer.sh' "$h5_work/sysctl.log"; then
		h5_say 'systemd was touched before the target check'
		return 1
	fi
}
claim_leg "005: no target is a refusal with the reason in the envelope" h5_no_target

# 2. gh present, not authenticated: the sequence stops before the handoff.
h5_no_auth() {
	h5_reset
	local rc=0
	h5_run "$h5_work/out" "$h5_work/err" --json --target "$h5_target" H5_AUTH=1 || rc=$?
	[ "$rc" = 1 ] || { h5_say "no-auth rc=$rc, want 1"; return 1; }
	h5_json_has "$h5_work/out" '.checks["gh-auth"] == "fail"' 'gh-auth failed' || return 1
	h5_json_has "$h5_work/out" '.reason | contains("auth")' 'reason names auth' || return 1
	h5_json_has "$h5_work/out" '(.checks | has("install-timer") | not)' 'install-timer was never reached' || return 1
	h5_units_empty
}
claim_leg "005: an unauthenticated gh stops before the handoff" h5_no_auth

# 3. a healthy dry run: ok, named checks, no files.
h5_dry_run() {
	h5_reset
	local rc=0
	h5_run "$h5_work/out" "$h5_work/err" --json --target "$h5_target" \
		--reviewer-team keepers --dry-run || rc=$?
	[ "$rc" = 0 ] || { h5_say "dry-run rc=$rc, want 0:"; sed 's/^/              /' "$h5_work/err" >&2; return 1; }
	h5_json_has "$h5_work/out" '.ok == true' 'ok' || return 1
	h5_json_has "$h5_work/out" '.checks["target-repo"] == "pass"' 'target named' || return 1
	h5_json_has "$h5_work/out" '.checks["repo-access"] == "pass"' 'repo readable' || return 1
	h5_json_has "$h5_work/out" '.checks["harness-current"] == "pass"' 'harness at trunk' || return 1
	h5_json_has "$h5_work/out" '.checks["install-timer"] == "pass"' 'dry handoff done' || return 1
	grep -q 'DRY-RUN' "$h5_work/err" || { h5_say 'install-timer did not run in dry mode'; return 1; }
	h5_units_empty
}
claim_leg "005: a healthy dry run says ok and writes nothing" h5_dry_run

# 3b. #57's ratchet: an ambient FACTORY_HARNESS must not be able to answer for the fixture. A tick
# exports one (the installed unit's Environment line), the suite door re-binds it but never unset
# it, and the export survives the re-bind -- so before `h5_run` pinned the pair, the front door's
# handoff positioned whatever tree the ambient named. The decoy below is the exact shape #57 died
# on: a tree one commit AHEAD of a resolvable origin/main, which install-timer refuses as "not the
# trunk" (rc 1) whatever the content is worth. With the pin, the door answers for the fixture --
# at its own trunk, harness-current pass, dry handoff done -- and the decoy never enters the story.
h5_ambient_cannot_answer() {
	h5_reset
	local rc=0 decoy=$h5_work/decoy57 dup=$h5_work/decoy57-up
	rm -rf -- "$decoy" "$dup"
	git init -q --bare -b main "$dup" || { h5_say 'the decoy upstream refused'; return 1; }
	# The identity scan is textual on purpose (H-0410, #360, #428): every init carries the line,
	# bare or not -- the decoy upstream commits nothing and carries it anyway.
	git -C "$dup" config user.email decoy@example.invalid
	git clone -q "$dup" "$decoy" || { h5_say 'the decoy clone refused'; return 1; }
	git -C "$decoy" config user.email decoy@example.invalid || return 1
	git -C "$decoy" config user.name decoy || return 1
	printf 'decoy harness\n' >"$decoy/README"
	git -C "$decoy" add -A
	git -C "$decoy" commit -q -m 'fixture: decoy at its trunk' || return 1
	git -C "$decoy" push -q origin main || { h5_say 'the decoy push refused'; return 1; }
	printf 'one commit the decoy has not pushed\n' >"$decoy/ahead.md"
	git -C "$decoy" add -A
	git -C "$decoy" commit -q -m 'fixture: decoy one ahead' || return 1
	# A subshell, so the export cannot reach any later file sourced after this one.
	(
		export FACTORY_HARNESS="$decoy"
		h5_run "$h5_work/out" "$h5_work/err" --json --target "$h5_target" \
			--reviewer-team keepers --dry-run
	) || rc=$?
	[ "$rc" = 0 ] || {
		h5_say "the ambient decoy answered for the front door (rc=$rc):"
		sed 's/^/              /' "$h5_work/err" >&2
		return 1
	}
	h5_json_has "$h5_work/out" '.ok == true' 'ok' || return 1
	h5_json_has "$h5_work/out" '.checks["harness-current"] == "pass"' 'the fixture answered, not the decoy' || return 1
	h5_json_has "$h5_work/out" '.checks["install-timer"] == "pass"' 'the handoff rendered for the fixture' || return 1
	h5_units_empty
}
claim_leg "005: an ambient harness cannot answer for the fixture" h5_ambient_cannot_answer

# 4. both reviewer knobs empty: refused at install, per H-0116's rule.
h5_no_reviewer() {
	h5_reset
	local rc=0
	h5_run "$h5_work/out" "$h5_work/err" --json --target "$h5_target" \
		--reviewer-team '' --reviewer '' || rc=$?
	[ "$rc" = 1 ] || { h5_say "no-reviewer rc=$rc, want 1"; return 1; }
	h5_json_has "$h5_work/out" '.checks["reviewer-targets"] == "fail"' 'reviewer-targets failed' || return 1
	h5_units_empty
}
claim_leg "005: nobody to ask is a refusal, not a silent default" h5_no_reviewer

# 5. the install: files written, target and reviewer pinned, timer enabled, read back.
h5_install() {
	h5_reset
	local rc=0 unit
	h5_run "$h5_work/out" "$h5_work/err" --json --target "$h5_target" \
		--reviewer-team keepers --reviewer keeper --interval 15m H5_LINGER=yes || rc=$?
	[ "$rc" = 0 ] || { h5_say "install rc=$rc, want 0:"; sed 's/^/              /' "$h5_work/err" >&2; return 1; }
	h5_json_has "$h5_work/out" '.ok == true' 'ok' || return 1
	h5_json_has "$h5_work/out" '.checks["linger"] == "pass"' 'linger read from the machine' || return 1
	h5_json_has "$h5_work/out" '.checks["verify"] == "pass"' 'self-verify passed' || return 1
	# The elapse is armed inside the nested --verify (the outer envelope carries `verify`, not
	# its internals), so the direct read is the verify pass line in the captured prose -- and
	# the enable-file assertion below is the machine-state proof underneath it.
	grep -q '\[pass\] timer-scheduled' "$h5_work/err" || {
		h5_say 'the self-verify never reported an armed elapse'
		return 1
	}
	unit=$h5_units/newproject-factory.service
	[ -f "$unit" ] || { h5_say "no $unit"; return 1; }
	[ -f "$h5_units/newproject-factory.timer" ] || { h5_say 'no timer file'; return 1; }
	grep -q "^Environment=FACTORY_ROOT=$h5_target\$" "$unit" || {
		h5_say 'the unit does not pin the target it was given'
		grep '^Environment=' "$unit" | sed 's/^/              /' >&2
		return 1
	}
	grep -q '^Environment=FACTORY_REVIEWER_TEAM=keepers$' "$unit" || { h5_say 'the team did not reach the unit'; return 1; }
	grep -q '^Environment=FACTORY_REVIEWER=keeper$' "$unit" || { h5_say 'the reviewer did not reach the unit'; return 1; }
	grep -q '15m' "$h5_units/newproject-factory.timer" || { h5_say 'the interval did not reach the timer'; return 1; }
	[ "$(cat "$h5_work/sysd/newproject-factory.timer.enable" 2>/dev/null)" = enabled ] || {
		h5_say 'the timer was never enabled on (fake) systemd'
		return 1
	}
}
claim_leg "005: install writes, pins, enables -- and reads it all back" h5_install

# 6. --verify on a name with nothing behind it.
h5_verify_missing() {
	h5_reset
	local rc=0
	h5_run "$h5_work/out" "$h5_work/err" --json --verify --name ghost-factory || rc=$?
	[ "$rc" = 1 ] || { h5_say "verify-missing rc=$rc, want 1"; return 1; }
	h5_json_has "$h5_work/out" '.checks["unit-files"] == "fail"' 'unit-files failed' || return 1
	h5_json_has "$h5_work/out" '.checks["timer-scheduled"] == "fail"' 'nothing armed' || return 1
	# The key that grades the supervisor's reply is named for the question it asks. It used to be
	# `verdict`, and it answered `pass` on this very fixture -- nothing installed, four probes red --
	# because all it ever meant was "`--status` printed a line". An agent branching on
	# `.checks.verdict` read a healthy machine out of an empty one.
	h5_json_has "$h5_work/out" '(.checks | has("verdict")) | not' 'no key named verdict grades the machine' || return 1
	h5_json_has "$h5_work/out" '.checks["status-reads"] == "pass" or .checks["status-reads"] == "fail"' \
		'the status probe reported which way it went' || return 1
	# and when it spoke, what it said is in the envelope rather than only on the human line.
	h5_json_has "$h5_work/out" '.checks["status-reads"] != "pass" or ((.status // "") | length > 0)' \
		'the supervisor sentence is parseable' || return 1
}
claim_leg "005: verify fails loudly when the machine holds nothing" h5_verify_missing

# 6b. the two rows that read a missing unit as a healthy one, on systemd's own shapes.
#     Measured on this box against a name with nothing behind it: `list-timers` answers a header,
#     an EMPTY second line, and "0 timers listed.", and `awk '{print $1, $2}'` on that empty line
#     is a single space -- a non-empty string, so `timer-scheduled` answered PASS with `next= `.
#     And `is-active` answers `inactive` for a unit systemd has never heard of, which is exactly
#     what an installed-but-idle timer answers, so a missing unit could only ever warn.
#     The fixture asks for both states by name (H5_SC_BLANK_TIMER) rather than hoping the stub's
#     simplification happens to look like the machine's.
h5_verify_missing_loudly() {
	h5_reset
	local rc=0
	h5_run "$h5_work/out" "$h5_work/err" --json --verify --name ghost-factory H5_SC_BLANK_TIMER=1 || rc=$?
	[ "$rc" = 1 ] || { h5_say "verify-blank rc=$rc, want 1"; return 1; }
	h5_json_has "$h5_work/out" '.checks["timer-scheduled"] == "fail"' \
		'an empty row is not a schedule' || return 1
	h5_json_has "$h5_work/out" '.checks["timer-active"] == "fail"' \
		'a unit systemd does not know is not merely idle' || return 1
	h5_json_has "$h5_work/out" '.checks["timer-enabled"] == "fail"' \
		'not enabled and not present are both red' || return 1
	# The same lie on the human line: a row that says PASS while its own detail prints nothing.
	if grep -q '\[pass\] timer-scheduled' "$h5_work/err"; then
		h5_say 'the human line printed a passing schedule for a timer that is not there'
		return 1
	fi
	if grep -qE 'timer-scheduled -- next= *$' "$h5_work/err"; then
		h5_say 'a detail of one space satisfied a claim that something is armed'
		return 1
	fi
}
claim_leg "005: a unit systemd has never heard of is red in every row that reads it" h5_verify_missing_loudly

# 7. the trunk moved past the harness tree: the front door warns first, install-timer refuses,
#    and the refusal is what the envelope carries (#249's rule, front-displayed for agents).
h5_stale_harness_refusal() {
	h5_reset
	local ahead=$h5_work/ahead rc=0
	git clone -q "$h5_up" "$ahead"
	git -C "$ahead" config user.email ahead@example.invalid
	printf 'a commit the installed tree has not taken\n' >"$ahead/new.md"
	git -C "$ahead" add -A
	git -C "$ahead" commit -q -m 'fixture: trunk moves'
	git -C "$ahead" push -q origin main
	git -C "$h5_harness" fetch -q origin
	h5_run "$h5_work/out" "$h5_work/err" --json --target "$h5_target" --reviewer-team keepers || rc=$?
	[ "$rc" = 1 ] || { h5_say "stale-harness rc=$rc, want 1:"; sed 's/^/              /' "$h5_work/err" >&2; return 1; }
	h5_json_has "$h5_work/out" '.checks["harness-current"] == "warn"' 'warned before the refusal' || return 1
	h5_json_has "$h5_work/out" '.checks["install-timer"] == "fail"' 'the writer refused' || return 1
	grep -qi '1 commit' "$h5_work/err" || { h5_say 'the warning did not name the count'; return 1; }
	h5_units_empty
	git -C "$h5_harness" merge -q --ff-only origin/main
}
claim_leg "005: a trunk the tree has not taken is warned, then refused" h5_stale_harness_refusal

# ---------- the teardown (H-0410 review, 27 Nov) ----------
#
# The uninstall path had none of this. `install-timer.sh --remove` exits 0 whatever it found --
# `systemctl disable` of an absent unit is swallowed and `rm -f` is idempotent -- and `do_uninstall`
# answered `ok:true "removed <name>"` off that rc in every mode, including the rehearsal. Measured
# on the reviewer's machine and on this one, nothing removed:
#
#   {"ok":true,"command":"install.sh uninstall","checks":{"install-timer-remove":"pass"},
#    "unit":"ghost-factory-unit","reason":"removed ghost-factory-unit"}     rc=0
#
# so an agent that rehearses a teardown and branches on `ok` believes the timer is off. That is the
# phantom the header of this file forbids, in the one mode whose entire purpose is not to act, and
# `grep -c uninstall` over this file was 0 -- a branch nobody plants is a branch nobody has seen
# run, which is exactly where the bug lived.

# 8. the rehearsal reports the rehearsal, and journals the rehearsal.
h5_uninstall_dry() {
	h5_reset
	local rc=0 log=$h5_work/log/supervisor.log
	h5_run "$h5_work/out" "$h5_work/err" --json --target "$h5_target" \
		--reviewer-team keepers --reviewer keeper H5_LINGER=yes || rc=$?
	[ "$rc" = 0 ] || { h5_say "setup install rc=$rc, want 0:"; sed 's/^/              /' "$h5_work/err" >&2; return 1; }
	[ -f "$h5_units/newproject-factory.timer" ] || { h5_say 'the setup wrote no timer to take away'; return 1; }
	rc=0
	h5_run "$h5_work/out" "$h5_work/err" --json --uninstall --name newproject-factory --dry-run || rc=$?
	[ "$rc" = 0 ] || { h5_say "uninstall --dry-run rc=$rc, want 0:"; sed 's/^/              /' "$h5_work/err" >&2; return 1; }
	h5_json_has "$h5_work/out" '.ok == true' 'ok' || return 1
	h5_json_has "$h5_work/out" '.reason == "dry run only"' 'the reason is the rehearsal' || return 1
	h5_json_has "$h5_work/out" '(.reason | contains("removed") | not)' 'no removal is claimed' || return 1
	# the machine's side: a rehearsal that removed nothing leaves the timer where it was.
	[ -f "$h5_units/newproject-factory.timer" ] || { h5_say 'the rehearsal removed the timer file'; return 1; }
	grep -q 'DRY-RUN' "$h5_work/err" || { h5_say 'install-timer --remove did not run in dry mode'; return 1; }
	# and the journal: the act's evidence must not be written by the rehearsal. Before this fix a
	# dry run journalled TIMER-REMOVED, so the log said who took a timer off when nobody did.
	[ -f "$log" ] || { h5_say "no journal at $log to check the dry run against"; return 1; }
	if grep -q 'TIMER-REMOVED newproject-factory' "$log"; then
		h5_say 'the dry run journalled TIMER-REMOVED: evidence of an act nobody did'
		grep 'TIMER-REMOVED' "$log" | sed 's/^/              /' >&2
		return 1
	fi
	grep -q 'TIMER-REMOVE-DRY newproject-factory' "$log" || { h5_say 'the rehearsal left no line of its own'; return 1; }
}
claim_leg "005: an uninstall rehearsal says dry run only and journals the rehearsal" h5_uninstall_dry

# 9. the real teardown is read back from the machine before it is called a removal.
h5_uninstall_real() {
	h5_reset
	local rc=0
	h5_run "$h5_work/out" "$h5_work/err" --json --target "$h5_target" \
		--reviewer-team keepers --reviewer keeper H5_LINGER=yes || rc=$?
	[ "$rc" = 0 ] || { h5_say "setup install rc=$rc, want 0:"; sed 's/^/              /' "$h5_work/err" >&2; return 1; }
	rc=0
	h5_run "$h5_work/out" "$h5_work/err" --json --uninstall --name newproject-factory || rc=$?
	[ "$rc" = 0 ] || { h5_say "uninstall rc=$rc, want 0:"; sed 's/^/              /' "$h5_work/err" >&2; return 1; }
	h5_json_has "$h5_work/out" '.ok == true' 'ok' || return 1
	h5_json_has "$h5_work/out" '.checks["read-back"] == "pass"' 'the read-back ran' || return 1
	h5_json_has "$h5_work/out" '.checks["install-timer-remove"] == "pass"' 'the writer was satisfied' || return 1
	h5_json_has "$h5_work/out" '.reason == "removed newproject-factory"' 'the removal is named' || return 1
	[ ! -e "$h5_units/newproject-factory.timer" ] || { h5_say 'the timer file survived a removal'; return 1; }
	[ ! -e "$h5_units/newproject-factory.service" ] || { h5_say 'the service file survived a removal'; return 1; }
	h5_run "$h5_work/out2" "$h5_work/err2" --json --verify --name newproject-factory || rc=$?
	# A teardown that worked must fail --verify: that is the same read the next operator runs.
	[ "$rc" = 1 ] || { h5_say "verify after teardown rc=$rc, want 1"; return 1; }
	h5_json_has "$h5_work/out2" '.checks["unit-files"] == "fail"' 'verify finds the files gone' || return 1
	grep -q 'TIMER-REMOVED newproject-factory' "$h5_work/log/supervisor.log" || {
		h5_say 'the real removal did not journal TIMER-REMOVED'
		return 1
	}
}
claim_leg "005: the real teardown reads the machine back and verify then refuses" h5_uninstall_real

# 10. a teardown of a name nothing installed: the goal state is verified, and the sentence says
#     which of the two happened. `ok:true` because absence is what was asked for and it holds;
#     never `removed`, because nothing was removed.
h5_uninstall_absent() {
	h5_reset
	local rc=0
	h5_run "$h5_work/out" "$h5_work/err" --json --uninstall --name ghost-factory || rc=$?
	[ "$rc" = 0 ] || { h5_say "uninstall-absent rc=$rc, want 0:"; sed 's/^/              /' "$h5_work/err" >&2; return 1; }
	h5_json_has "$h5_work/out" '.ok == true' 'ok' || return 1
	h5_json_has "$h5_work/out" '.checks["read-back"] == "pass"' 'absence read back, not assumed' || return 1
	h5_json_has "$h5_work/out" '(.reason | contains("removed") | not)' 'no act is claimed' || return 1
	h5_json_has "$h5_work/out" '.reason | contains("nothing was installed")' 'the reason says what was true' || return 1
	h5_units_empty
}
claim_leg "005: teardown of an absent name verifies absence instead of claiming a removal" h5_uninstall_absent

# 11. `--json` is a contract only while it parses under the values it carries. `--name` reaches the
#     envelope verbatim, and `j_escape` escaped the quote and the backslash only -- one control byte
#     in a name, and the front door prints an object `jq` refuses: the agent has read nothing, and
#     a parse failure looks like the installer never spoke. The name here carries a quote, a
#     backslash and a tab.
h5_hostile_name() {
	h5_reset
	local tab=$'\t' rc=0 weird='we"ird\factory-unit' raw_bytes stripped_bytes got
	h5_run "$h5_work/out" "$h5_work/err" --json --verify --name "${weird}${tab}x" || rc=$?
	[ "$rc" = 1 ] || { h5_say "hostile-name rc=$rc, want 1 (nothing is installed under it)"; return 1; }
	jq -e . "$h5_work/out" >/dev/null 2>&1 || {
		h5_say 'the envelope is not valid JSON:'
		sed 's/^/              /' "$h5_work/out" >&2
		return 1
	}
	jq -e --arg n "${weird}${tab}x" '.unit == $n' "$h5_work/out" >/dev/null 2>&1 || {
		h5_say 'the unit name did not round-trip through the envelope'
		jq -r '.unit' "$h5_work/out" | sed 's/^/              /' >&2
		return 1
	}
	# no unescaped C0 byte anywhere in what we printed: `tr` deleting them must change nothing.
	# no raw C0 byte anywhere except the one newline that ENDS the envelope line. The set here is
	# j_escape's own delete-set, and it is deliberately not `\001-\037`: tab, LF and CR leave as
	# `\t`/`\n`/`\r` escape pairs, and the finish() line ending is a real LF -- asking `tr` to be a
	# no-op over the whole C0 range deletes that newline and reddens a clean envelope. Measured:
	# this assertion failed against a byte-perfect envelope until the set matched the function's.
	# A raw LF inside the object is still caught, one assertion up, by `jq` refusing to parse it.
	# Counted as two sizes rather than `tr | cmp -s - file`, which shellcheck rightly flags as a
	# file read on both ends of one pipeline.
	raw_bytes=$(wc -c <"$h5_work/out")
	stripped_bytes=$(tr -d '\001-\010\013\014\016-\037' <"$h5_work/out" | wc -c)
	[ "$raw_bytes" = "$stripped_bytes" ] || {
		h5_say "the envelope carries a raw control byte ($raw_bytes bytes, $stripped_bytes after the delete); a parser sees a broken object"
		LC_ALL=C sed -n 'l' "$h5_work/out" | sed 's/^/              /' >&2
		return 1
	}
	# and the escape pairs themselves survived: decode must give the tab back, not a literal `t`.
	# Matched in bash, not with `tr -cd`: this machine's `tr` is uutils coreutils 0.10.0, and
	# measured here, `tr -cd '\001-\037'` deletes the WHOLE input where GNU tr keeps only the
	# bytes in the set. A fixture whose negative assertion is a no-op on a Rust coreutils is a
	# fixture that passes everywhere and tests nothing on this box.
	local got
	got=$(jq -r '.unit' "$h5_work/out")
	case $got in
	*"$tab"*) : ;;
	*)
		h5_say 'the tab did not survive the round trip as one control byte'
		printf '              decoded: %s\n' "$(printf '%s' "$got" | od -c | head -2)" >&2
		return 1
		;;
	esac
}
claim_leg "005: a hostile unit name still yields one parseable envelope" h5_hostile_name

# 12. the name a --target resolves must be the name the install path WROTE. The two halves used to
#     disagree -- install named the origin slug, resolve_name the directory basename -- so a clone
#     into a renamed directory armed a timer under one name and looked for it under another, on the
#     README's own happy path (`--target`, no `--name`).
h5_renamed_checkout_agrees() {
	h5_reset
	local clone=$h5_work/renamed-dir rc=0
	git clone -q "$h5_target" "$clone" || { h5_say 'clone for the renamed-directory fixture failed'; return 1; }
	git -C "$clone" config user.email fixture@invalid
	git -C "$clone" config user.name fixture
	# `git clone` of a repo with no commits leaves no origin? It does: the remote is set first.
	git -C "$clone" remote set-url origin https://example.invalid/newcomer/newproject.git
	[ "$(git -C "$clone" remote get-url origin)" ] || { h5_say 'the fixture clone has no origin'; return 1; }
	h5_run "$h5_work/out" "$h5_work/err" --json --target "$clone" --reviewer-team keepers --dry-run || rc=$?
	[ "$rc" = 0 ] || { h5_say "dry run on the renamed clone rc=$rc, want 0:"; sed 's/^/              /' "$h5_work/err" >&2; return 1; }
	h5_json_has "$h5_work/out" '.unit == "newproject-factory"' 'the unit is named from the origin' || return 1
	rc=0
	h5_run "$h5_work/out2" "$h5_work/err2" --json --uninstall --target "$clone" --dry-run || rc=$?
	[ "$rc" = 0 ] || { h5_say "uninstall --target on the renamed clone rc=$rc, want 0:"; sed 's/^/              /' "$h5_work/err2" >&2; return 1; }
	h5_json_has "$h5_work/out2" '.unit == "newproject-factory"' 'the teardown resolves the same name' || return 1
}
claim_leg "005: a renamed checkout resolves the name its units were written under" h5_renamed_checkout_agrees

# 13. the read-back's REFUSAL arm. A teardown can half-succeed: the unit files are deleted, and
#     systemd -- never reloaded -- still has the timer loaded, so it goes on firing at a path that
#     no longer exists. Nothing in a tidy fixture produces that state, because the shim answers
#     `list-unit-files` out of the files; H5_SC_STALE=1 is the shim agreeing to lie, and without it
#     the arm that saves a machine from a zombie timer is a branch nobody has watched run.
h5_uninstall_stale_systemd() {
	h5_reset
	local rc=0
	h5_run "$h5_work/out" "$h5_work/err" --json --target "$h5_target" \
		--reviewer-team keepers --reviewer keeper H5_LINGER=yes || rc=$?
	[ "$rc" = 0 ] || { h5_say "setup install rc=$rc, want 0:"; sed 's/^/              /' "$h5_work/err" >&2; return 1; }
	rc=0
	h5_run "$h5_work/out" "$h5_work/err" --json --uninstall --name newproject-factory H5_SC_STALE=1 || rc=$?
	[ "$rc" = 1 ] || {
		h5_say "stale-systemd teardown rc=$rc, want 1 (an unconfirmed removal is not a removal):"
		sed 's/^/              /' "$h5_work/err" >&2
		return 1
	}
	h5_json_has "$h5_work/out" '.ok == false' 'the envelope refuses' || return 1
	h5_json_has "$h5_work/out" '.checks["read-back"] == "fail"' 'the read-back named the lie' || return 1
	h5_json_has "$h5_work/out" '.reason == "removal not confirmed"' 'the reason says unconfirmed' || return 1
	grep -qi 'daemon-reload' "$h5_work/err" || {
		h5_say 'the refusal did not name the reload that fixes it'
		return 1
	}
	# the files really did go: this is a confirmation failure, not a failed delete, and the
	# distinction is what tells the next command to reload the manager instead of removing twice.
	[ ! -e "$h5_units/newproject-factory.timer" ] || {
		h5_say 'the timer file survived, so this fixture is not testing what it claims'
		return 1
	}
}
claim_leg "005: a teardown systemd will not confirm is refused, not reported" h5_uninstall_stale_systemd

# 14. the second authority beats the first. `install-timer.sh --remove` exits 0 -- so
#     `install-timer-remove` reads `pass` -- and the unit files are still on disk, because its `rm`
#     lied. This is not a hypothetical arm: it is #1180's exact failure one process further down,
#     and the read-back is the only thing between it and an agent told its timer is off. Measured
#     before writing the claim: a units directory that refuses deletion does NOT reach this arm --
#     `rm` fails, install-timer exits 1, and the door says `removal refused` (that pairing is
#     claim-9's neighbour and needs no leg of its own).
h5_uninstall_writer_lies() {
	h5_reset
	local rc=0
	: >"$h5_work/rm.log"
	h5_run "$h5_work/out" "$h5_work/err" --json --target "$h5_target" \
		--reviewer-team keepers --reviewer keeper H5_LINGER=yes || rc=$?
	[ "$rc" = 0 ] || { h5_say "setup install rc=$rc, want 0:"; sed 's/^/              /' "$h5_work/err" >&2; return 1; }
	: >"$h5_work/rm.log"
	rc=0
	h5_run "$h5_work/out" "$h5_work/err" --json --uninstall --name newproject-factory \
		H5_RM_LIES=1 H5_RM_LOG="$h5_work/rm.log" || rc=$?
	[ "$rc" = 1 ] || {
		h5_say "writer-lies teardown rc=$rc, want 1 (a pass from the writer is not a removal):"
		sed 's/^/              /' "$h5_work/err" >&2
		return 1
	}
	# the precondition: the writer really was satisfied, and it really was asked to delete.
	h5_json_has "$h5_work/out" '.checks["install-timer-remove"] == "pass"' 'the writer claimed success' || return 1
	grep -q 'rm-lie:.*newproject-factory.timer' "$h5_work/rm.log" || {
		h5_say 'the fixture never reached the delete, so it proves nothing'
		return 1
	}
	h5_json_has "$h5_work/out" '.checks["read-back"] == "fail"' 'the read-back contradicted it' || return 1
	h5_json_has "$h5_work/out" '.ok == false' 'the envelope refuses' || return 1
	h5_json_has "$h5_work/out" '.reason == "removal not confirmed"' 'the reason says unconfirmed' || return 1
	grep -q 'unit files survived' "$h5_work/err" || {
		h5_say 'the refusal did not name the surviving files'
		return 1
	}
	[ -e "$h5_units/newproject-factory.timer" ] || {
		h5_say 'the shim deleted after all, so this fixture is not testing what it claims'
		return 1
	}
}
claim_leg "005: a writer that exits 0 over surviving files is contradicted" h5_uninstall_writer_lies
