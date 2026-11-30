#!/usr/bin/env bash
# check-shell batches its shellcheck invocation (H-0435).
#
# The defect (measured 30 Nov on the box that runs the timer, on trunk itself): check-shell.sh ran
# one process over every tracked script; the linter accumulates across its file
# arguments, factory/selftest.sh alone peaks at 4,848,504 KB RSS, and the kernel killed the step
# (make Error 137) — a gate that cannot execute, at the same place on every branch. The lint was
# clean. The fix batches (SHELLCHECK_BATCH, default 8) and accumulates rc. Run against the
# pre-H-0435 arm these legs are RED: one invocation, and rc is whatever the last batch said.
#
# Self-contained like the other files here: it runs the shipped scripts/check-shell.sh against a
# stub SHELLCHECK (the script's own documented seam), so no real lint runs and no fixture tree is
# seeded — nothing to satisfy the identity scan beyond this header.
set -euo pipefail

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
CHECK_SHELL="$HERE/../scripts/check-shell.sh"

# shellcheck disable=SC2329
shellcheck_stub() { # <dir> <fail-file-or-empty> — records one line per invocation
	local dir=$1 fail=$2
	cat >"$dir/sc" <<EOF
#!/usr/bin/env bash
if [ "\${1:-}" = --version ]; then echo 'version: 0.0.0-stub'; exit 0; fi
echo "\$*" >>"$dir/calls"
for a in "\$@"; do [ "\$a" = "$fail" ] && exit 3; done
exit 0
EOF
	chmod +x "$dir/sc"
}

# shellcheck disable=SC2329
leg() { # <name> <body...>
	local name=$1; shift
	if "$@"; then printf 'ok - %s\n' "$name"
	else printf 'not ok - %s\n' "$name"; SHELLED=1; fi
}

# shellcheck disable=SC2329
t_coverage() { # every tracked, unexcluded file exactly once; more than one call at default batch
	local d; d=$(mktemp -d)
	shellcheck_stub "$d" ''
	SHELLCHECK="$d/sc" SHELLCHECK_BATCH=8 bash "$CHECK_SHELL" >"$d/out" 2>&1 || return 1
	grep -q 'over [0-9]* scripts (batches of 8, files at or over' "$d/out" || return 1
	local n calls
	n=$(git -C "$HERE/.." ls-files '*.sh' 'deploy/packaging/deb/*' | grep -vc '^\.opencode/')
	calls=$(grep -c "" "$d/calls")
	[ "$calls" -gt 1 ] || { printf '  one invocation over %s files: the pre-H-0435 shape\n' "$n"; return 1; }
	# flatten calls, count per file
	tr ' ' '\n' <"$d/calls" | grep -v '^$' | sort | uniq -c | awk -v n="$n" '
		{ if ($1 != 1) { print "  file seen " $1 " times: " $2; bad=1 } c++ }
		END { if (c != n) { printf "  %s files linted, %s tracked\n", c, n; bad=1 } exit bad+0 }'
}

# shellcheck disable=SC2329
t_rc_propagates() { # a finding in ANY batch reddens the whole step, not just the last
	local d; d=$(mktemp -d)
	local victim
	victim=$(git -C "$HERE/.." ls-files '*.sh' | head -1)
	shellcheck_stub "$d" "$victim"
	if SHELLCHECK="$d/sc" SHELLCHECK_BATCH=64 bash "$CHECK_SHELL" >"$d/out" 2>&1; then
		printf '  rc 0 with %s refused: only the last batch was believed\n' "$victim"; return 1
	fi
	return 0
}

# shellcheck disable=SC2329
t_clean_is_green() { # no findings: exit 0, exactly the printed pass
	local d; d=$(mktemp -d)
	shellcheck_stub "$d" ''
	SHELLCHECK="$d/sc" bash "$CHECK_SHELL" >"$d/out" 2>&1 || return 1
	grep -q 'over [0-9]* scripts' "$d/out"
}

# shellcheck disable=SC2329
t_batch_knob_refused() { # SHELLCHECK_BATCH=0 is a refusal, not a silent single-call fallback
	local d; d=$(mktemp -d)
	shellcheck_stub "$d" ''
	if SHELLCHECK="$d/sc" SHELLCHECK_BATCH=0 bash "$CHECK_SHELL" >"$d/out" 2>&1; then
		printf '  rc 0 with SHELLCHECK_BATCH=0\n'; return 1
	fi
	grep -q 'not a positive count' "$d/out"
}

SHELLED=0
leg 'check-shell coverage: batches cover every tracked file exactly once' t_coverage
leg 'check-shell rc: a finding in the first batch fails the step' t_rc_propagates
leg 'check-shell pass: a clean run exits 0 and prints its count' t_clean_is_green
leg 'check-shell knob: SHELLCHECK_BATCH=0 refuses loudly' t_batch_knob_refused
exit "$SHELLED"
