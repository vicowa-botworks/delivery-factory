# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 032-scanner-fail-closed.sh -- a dead scanner reaches no verdict (#32).
#
# The defect: the scanner helpers in factory/selftest.sh -- pos_verdict_calls, status_arm,
# unit_verdict_calls -- ran their grep/awk through `2>/dev/null`, and a pipe hides the scanner's
# exit status behind the next command's. A dead scanner printed nothing on stdout, and the legs
# downstream composed a CONTENT verdict out of the emptiness: unit_call_sites went red on a tree
# whose only diff was two markdown files, blaming a missing `unit:` sentence in --status for a
# scanner that had died before it ever read the file. The red was the scanner's, not the tree's.
#
# The repair, all in factory/selftest.sh:
#   * the three helpers fail closed -- a scanner death exits non-zero, prints SCANNER-FAILED with
#     the scanner's own words, and empties stdout, so no caller can read a death as "no match";
#   * legs run them through scan_into, which turns a death into leg_unknown + rc 2;
#   * claim_leg gained the third verdict: a leg that died in its scanner prints UNKN, is counted
#     in $unknown, and makes the run exit non-zero -- never a FAIL (the content question was never
#     asked) and never an ok (the verdict is missing).
#
# What the legs pin, and the polarities:
#   (a) each helper under a dead scanner -- a fake awk that exits 3 and a fake grep that exits 126,
#       with the words planted in their stderr -- answers non-zero with SCANNER-FAILED on stderr,
#       the scanner's words forwarded, and NOTHING on stdout; and the same helper over the real
#       tree with the real PATH answers 0 with content, so the death arm is a death, not a fixture;
#   (b) the incident leg itself: unit_call_sites under a PATH with no awk reaches the tally as
#       UNKNOWN -- rc 2, the UNKNOWN sentence on stderr, and NO content verdict (the strings the
#       red leg used to print are asserted absent);
#   (c) the tally counts the three verdicts apart, on the shipped claim_leg bytes extracted from
#       this file: one ok, one dead-scanner leg and one ordinary fail each count 1/1/1, and the
#       shipped verdict tail exits on unknown as well as on fail;
#   (d) the usage census: every `scan_into` call site in the shipped suite carries `|| return 2`,
#       because scan_into's UNKNOWN is only honest when the leg dies before its own greps run.
#
# (b) without (a) is a leg that could be green on a fixture that cannot die; (a) without the live
# control is a death arm that could be the fixture's normal answer; (c) pins the counter the whole
# mechanism feeds, because a tally that cannot count UNKNOWN spends it as a pass.
#
# What this file does NOT see: a scanner that is alive but reads the wrong file (the legs pin the
# scanner's contract, not the tree's content), and the 2>/dev/null sites elsewhere in the suite --
# this family is the three helpers named in #32 and their legs.

sc32_dir=$work/scanner-fail-closed
mkdir -p -- "$sc32_dir"

# The planted deaths. A fake scanner is used instead of a merely missing binary for the words
# half: "command not found" is the shell's sentence and its shape is the locale's, while a planted
# message is the fixture's own and asserts exactly what was forwarded. The rc half is pinned on
# the missing-binary path, where bash's own 127 is the death.
sc32_plant_fake() { # sc32_plant_fake <bin> <rc> <words> -> the path of the planted scanner
	local bin=$1 rc=$2 words=$3
	# Two statements, not one `local` line: every word of a `local` list expands BEFORE any of them
	# is assigned, so `dir=...-$bin` on the same line reads $bin unbound under `set -u`.
	local dir=$sc32_dir/fake-$words-$bin
	mkdir -p -- "$dir"
	printf '#!/bin/sh\nprintf "%%s\\n" %s >&2\nexit %s\n' "'$words'" "$rc" >"$dir/$bin"
	chmod +x -- "$dir/$bin"
	printf '%s' "$dir"
}

sc32_minbin() { # sc32_minbin <name> <bins...> -> a PATH dir holding symlinks to just those bins
	local name=$1 dir=$sc32_dir/min-$1
	shift
	mkdir -p -- "$dir"
	local b
	for b in "$@"; do
		ln -sf -- "$(command -v "$b")" "$dir/$b"
	done
	printf '%s' "$dir"
}

sc32_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

# (a) the helpers, dead and alive.
sc32_helpers_fail_closed() {
	local out rc err bin
	# status_arm: a dead awk.
	bin=$(sc32_plant_fake awk 3 planted-awk-death) || return 1
	err=$sc32_dir/err-arm-fake
	out=$(PATH="$bin:$PATH" status_arm "$HERE/factory.sh" 2>"$err")
	rc=$?
	[ "$rc" -ne 0 ] || { sc32_say 'status_arm answered 0 under a dead awk'; return 1; }
	[ -z "$out" ] || { sc32_say "status_arm printed '$out' under a dead awk"; return 1; }
	grep -q 'SCANNER-FAILED status_arm' "$err" || {
		sc32_say 'status_arm did not print SCANNER-FAILED under a dead awk:'; cat "$err" >&2; return 1; }
	grep -q 'planted-awk-death' "$err" || {
		sc32_say 'the scanner words were not forwarded beside SCANNER-FAILED:'; cat "$err" >&2; return 1; }
	# unit_verdict_calls and pos_verdict_calls: a dead grep.
	for fn in unit_verdict_calls pos_verdict_calls; do
		bin=$(sc32_plant_fake grep 126 planted-grep-death) || return 1
		err=$sc32_dir/err-grep-$fn
		out=$(PATH="$bin:$PATH" "$fn" "$HERE/factory.sh" 2>"$err")
		rc=$?
		[ "$rc" -ne 0 ] || { sc32_say "$fn answered 0 under a dead grep"; return 1; }
		[ -z "$out" ] || { sc32_say "$fn printed '$out' under a dead grep"; return 1; }
		grep -q "SCANNER-FAILED $fn" "$err" || {
			sc32_say "$fn did not print SCANNER-FAILED under a dead grep:"; cat "$err" >&2; return 1; }
		grep -q 'planted-grep-death' "$err" || {
			sc32_say "the scanner words were not forwarded beside $fn's SCANNER-FAILED:"
			cat "$err" >&2; return 1; }
	done
	# The missing-binary death: bash's own 127, pinned as rc only -- the sentence is the locale's.
	# The helper answers 1 for every death; the SCANNER-FAILED line is what carries the scanner's rc.
	bin=$(sc32_minbin no-awk grep sort rm) || return 1
	err=$sc32_dir/err-arm-127
	out=$(PATH="$bin" status_arm "$HERE/factory.sh" 2>"$err")
	rc=$?
	{ [ "$rc" -ne 0 ] && [ -z "$out" ] && grep -q 'SCANNER-FAILED status_arm rc=127' "$err"; } || {
		sc32_say "status_arm under a PATH with no awk: rc=$rc, stdout='$out', stderr:"; cat "$err" >&2
		return 1; }
	# The live control: the same helpers over the real tree answer 0 with content. A death arm
	# without this is a fixture that cannot answer either way.
	rc=0
	out=$(status_arm "$HERE/factory.sh" 2>/dev/null) || rc=$?
	{ [ "$rc" = 0 ] && [ -n "$out" ]; } || {
		sc32_say "the live control died: status_arm on the real tree rc=$rc"; return 1; }
	rc=0
	out=$(unit_verdict_calls "$HERE/factory.sh" 2>/dev/null) || rc=$?
	printf '%s\n' "$out" | grep -qF 'factory_unit_lines "$FACTORY_HARNESS"' && [ "$rc" = 0 ] || {
		sc32_say "the live control died: unit_verdict_calls on the real tree rc=$rc, out='$out'"
		return 1; }
	return 0
}
claim_leg '032: the scanner helpers fail closed' sc32_helpers_fail_closed

# (b) the incident, end to end: unit_call_sites under a PATH with no awk.
sc32_leg_unknown_under_dead_awk() {
	local bin rc=0 err=$sc32_dir/err-unitcalls
	bin=$(sc32_minbin no-awk grep sort rm) || return 1
	leg_verdict=''
	PATH="$bin" unit_call_sites 2>"$err" || rc=$?
	[ "$rc" = 2 ] || { sc32_say "unit_call_sites under a dead awk rc=$rc, want 2"; cat "$err" >&2; return 1; }
	[ "$leg_verdict" = unknown ] || {
		sc32_say "the leg did not raise the UNKNOWN flag (leg_verdict='$leg_verdict')"; return 1; }
	grep -q 'UNKNOWN' "$err" || { sc32_say 'the leg said nothing about UNKNOWN:'; cat "$err" >&2; return 1; }
	grep -q 'SCANNER-FAILED status_arm' "$err" || {
		sc32_say 'the scanner death was not journalled beside the UNKNOWN:'; cat "$err" >&2; return 1; }
	# No content verdict: the strings the red leg used to print about the tree are absent.
	grep -qE 'no (matched|diverged|none armed|unreadable|foreign)|nothing logs the installed unit' "$err" && {
		sc32_say 'a dead scanner still composed a content verdict:'; cat "$err" >&2; return 1; }
	return 0
}
claim_leg '032: a dead scanner reaches the leg as UNKNOWN' sc32_leg_unknown_under_dead_awk

# (c) the tally: claim_leg counts the three verdicts apart, on the shipped bytes.
sc32_claim_leg_counts_apart() {
	local fn1=$sc32_dir/claim-leg.sh fn2=$sc32_dir/leg-unknown.sh mini=$sc32_dir/mini.sh out rc=0
	awk '/^claim_leg\(\)/,/^}/' "$HERE/selftest.sh" >"$fn1"
	awk '/^leg_unknown\(\)/,/^}/' "$HERE/selftest.sh" >"$fn2"
	{ [ -s "$fn1" ] && [ -s "$fn2" ]; } || {
		sc32_say 'the extraction came back empty, so the control would test nothing'; return 1; }
	grep -q 'unknown=$((unknown + 1))' "$fn1" || {
		sc32_say 'the shipped claim_leg carries no UNKNOWN count -- the repair is absent'; return 1; }
	{
		printf 'set -euo pipefail\npass=0\nfail=0\nunknown=0\nleg_verdict=""\n'
		cat "$fn2" "$fn1"
		printf 'leg_ok() { return 0; }\n'
		printf 'leg_dead() { leg_unknown "planted scanner death"; return 2; }\n'
		printf 'leg_bad() { return 1; }\n'
		printf 'claim_leg ok leg_ok\nclaim_leg dead leg_dead\nclaim_leg bad leg_bad\n'
		printf 'printf "RESULT %%d %%d %%d\\n" "$pass" "$fail" "$unknown"\n'
	} >"$mini"
	out=$(bash "$mini" 2>&1) || rc=$?
	[ "$rc" = 0 ] || { sc32_say "the mini-suite died rc=$rc:"; printf '%s\n' "$out" >&2; return 1; }
	printf '%s\n' "$out" | grep -q 'RESULT 1 1 1' || {
		sc32_say "the three verdicts did not count apart: $(printf '%s\n' "$out" | grep RESULT)"; return 1; }
	{ printf '%s\n' "$out" | grep -q 'UNKN' && printf '%s\n' "$out" | grep -q 'FAIL'; } || {
		sc32_say 'the UNKN or the FAIL row is missing from the tally output'; return 1; }
	# And the shipped verdict tail exits on unknown as well as on fail.
	grep -qF 'if [ "$fail" -ne 0 ] || [ "$unknown" -ne 0 ]; then' "$HERE/selftest.sh" || {
		sc32_say 'the verdict tail does not exit on unknown'; return 1; }
	return 0
}
claim_leg '032: UNKN counts apart from FAIL' sc32_claim_leg_counts_apart

# (d) the usage census: a scan_into call without `|| return 2` lets the leg run on past the death
# and compose a verdict from the empty SCAN_OUT -- the defect one line away from being fixed.
sc32_scan_into_propagated() {
	local bare
	bare=$(grep -n 'scan_into ' "$HERE/selftest.sh" |
		grep -v 'scan_into() {' |
		grep -v '^[0-9]*:[[:space:]]*#' |
		grep -v '|| return 2' || true)
	[ -z "$bare" ] || {
		sc32_say 'a scan_into call site does not propagate the death:'
		printf '%s\n' "$bare" | sed 's/^/            /' >&2
		return 1; }
	return 0
}
claim_leg '032: scan_into is never called bare' sc32_scan_into_propagated