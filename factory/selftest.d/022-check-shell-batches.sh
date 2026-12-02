#!/usr/bin/env bash
# shellcheck shell=bash
# shellcheck disable=SC2154  # $work and $HERE are the suite's, bound before it sources this file
# check-shell batches its shellcheck invocation (H-0435).
#
# The defect (measured 30 Nov on the box that runs the timer, on trunk itself): check-shell.sh ran
# one process over every tracked script; the linter accumulates across its file
# arguments, factory/selftest.sh alone peaks at 4,848,504 KB RSS, and the kernel killed the step
# (make Error 137) — a gate that cannot execute, at the same place on every branch. The lint was
# clean. The fix batches (SHELLCHECK_BATCH, default 8), one solo call per file at or over
# SHELLCHECK_BIG_BYTES, and accumulates rc. Every leg below runs scripts/check-shell.sh with a
# stub SHELLCHECK (the script's own documented seam), so no real lint runs and no fixture tree is
# seeded — nothing to satisfy the identity scan beyond this header.

cs_work=$work/cs022
CHECK_SHELL="$HERE/../scripts/check-shell.sh"
cs_say() { printf '            %s\n' "$1" >&2; }

# cs_stub <dir> <fail-file-or-empty> — a SHELLCHECK that records one line per invocation and
# refuses the named file, so a batch's rc is distinguishable from another batch's.
# shellcheck disable=SC2317  # reached from the legs below
cs_stub() {
	local dir=$1 fail=$2
	mkdir -p -- "$dir" || return 1
	cat >"$dir/sc" <<EOF
#!/usr/bin/env bash
if [ "\${1:-}" = --version ]; then echo 'version: 0.0.0-stub'; exit 0; fi
echo "\$*" >>"$dir/calls"
for a in "\$@"; do [ "\$a" = "$fail" ] && exit 3; done
exit 0
EOF
	chmod +x "$dir/sc"
}

# cs022_coverage: every tracked, unexcluded file exactly once, and more than one invocation at the
# default batch size. Against the pre-H-0435 arm this is RED: one invocation carries every file.
# shellcheck disable=SC2317  # reached from the legs below
cs022_coverage() {
	local d=$cs_work/cov n calls
	cs_stub "$d" ''
	SHELLCHECK="$d/sc" SHELLCHECK_BATCH=8 bash "$CHECK_SHELL" >"$d/out" 2>&1 || {
		cs_say 'the batched step went red on a clean stub:'; sed 's/^/              /' "$d/out" >&2
		return 1
	}
	grep -q 'over [0-9]* scripts (batches of 8, files at or over' "$d/out" || {
		cs_say 'the count line does not name both bounds it ran under'
		return 1
	}
	n=$(git -C "$HERE/.." ls-files '*.sh' 'deploy/packaging/deb/*' | grep -vc '^\.opencode/')
	calls=$(grep -c "" "$d/calls")
	[ "$calls" -gt 1 ] || { cs_say "one invocation over $n files: the pre-H-0435 shape"; return 1; }
	tr ' ' '\n' <"$d/calls" | grep -v '^$' | sort | uniq -c | awk -v n="$n" '
		{ if ($1 != 1) { print "  file seen " $1 " times: " $2; bad=1 } c++ }
		END { if (c != n) { printf "  %s files linted, %s tracked\n", c, n; bad=1 } exit bad+0 }'
}

# cs022_rc: a finding in ANY batch reddens the whole step. The victim is the FIRST tracked file and
# the batch is the whole tree, so a step that believed only its last batch would exit 0 here.
# shellcheck disable=SC2317  # reached from the legs below
cs022_rc() {
	local d=$cs_work/rc victim
	victim=$(git -C "$HERE/.." ls-files '*.sh' | head -1)
	cs_stub "$d" "$victim"
	if SHELLCHECK="$d/sc" SHELLCHECK_BATCH=64 bash "$CHECK_SHELL" >"$d/out" 2>&1; then
		cs_say "rc 0 with $victim refused: only the last batch was believed"
		return 1
	fi
	return 0
}

# cs022_clean: no findings anywhere -- exit 0 and the printed pass.
# shellcheck disable=SC2317  # reached from the legs below
cs022_clean() {
	local d=$cs_work/clean
	cs_stub "$d" ''
	SHELLCHECK="$d/sc" bash "$CHECK_SHELL" >"$d/out" 2>&1 || {
		cs_say 'a clean stub run went red:'; sed 's/^/              /' "$d/out" >&2
		return 1
	}
	grep -q 'over [0-9]* scripts' "$d/out"
}

# cs022_knob: SHELLCHECK_BATCH=0 is a refusal, not a silent single-call fallback.
# shellcheck disable=SC2317  # reached from the legs below
cs022_knob() {
	local d=$cs_work/knob
	cs_stub "$d" ''
	if SHELLCHECK="$d/sc" SHELLCHECK_BATCH=0 bash "$CHECK_SHELL" >"$d/out" 2>&1; then
		cs_say 'rc 0 with SHELLCHECK_BATCH=0: the knob degraded silently'
		return 1
	fi
	grep -q 'not a positive count' "$d/out" || {
		cs_say 'the refusal did not name the knob'
		return 1
	}
}

dpn_leg '022: batching covers every file exactly once' \
	'the pre-H-0435 arm makes ONE call over every file, so it is RED' cs022_coverage
dpn_leg '022: a finding in the first batch reddens the step' \
	'rc accumulates across batches, not just the last one' cs022_rc
dpn_leg '022: a clean run exits 0 and prints its count' \
	'the count line names both bounds it ran under' cs022_clean
dpn_leg '022: SHELLCHECK_BATCH=0 refuses loudly' \
	'a knob that silently degrades is the silence this step refuses' cs022_knob
