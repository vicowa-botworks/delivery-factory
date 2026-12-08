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

# The memory governance: a solo big-file lint runs in a cgroup scope with MemoryMax at
# SHELLCHECK_MEM_FRACTION percent of MemAvailable and MemorySwapMax=0, at most
# SHELLCHECK_SLOTS of them at once box-wide, and a lint the ceiling kills is a LOUD SKIP
# -- the file was not linted, the step says so, and SHELLCHECK_REQUIRED=1 turns the skip
# into the failure it is. A lint that died is not a lint verdict, in either direction.
# The stubs below are the whole fixture: a killed stub exits 137 (the shell's "killed by
# signal 9") on the selftest file only, so the legs exercise the signal arm without a
# 4.8 GB lint and the batches still pass through it.

# cs_stub_killed <dir> -- a SHELLCHECK that dies (137) on any path ending in selftest.sh,
# survives --version, and answers 0 to everything else.
# shellcheck disable=SC2317  # reached from the legs below
cs_stub_killed() {
	local dir=$1
	mkdir -p -- "$dir" || return 1
	cat >"$dir/sc-killed" <<'EOF'
#!/usr/bin/env bash
if [ "${1:-}" = --version ]; then echo 'version: 0.0.0-stub'; exit 0; fi
for a in "$@"; do case "$a" in */selftest.sh|selftest.sh) exit 137 ;; esac; done
exit 0
EOF
	chmod +x "$dir/sc-killed" || return 1
	printf '%s\n' "$dir/sc-killed"
}

# cs_stub_ok <dir> -- a SHELLCHECK that always answers 0, for the ceiling-line legs.
# shellcheck disable=SC2317  # reached from the legs below
cs_stub_ok() {
	local dir=$1
	mkdir -p -- "$dir" || return 1
	cat >"$dir/sc-ok" <<'EOF'
#!/usr/bin/env bash
if [ "${1:-}" = --version ]; then echo 'version: 0.0.0-stub'; exit 0; fi
exit 0
EOF
	chmod +x "$dir/sc-ok" || return 1
	printf '%s\n' "$dir/sc-ok"
}

# cs022_killed_is_a_skip: the ceiling's kill is a loud skip, not a pass and not a red.
# shellcheck disable=SC2317  # reached from the legs below
cs022_killed_is_a_skip() {
	local d=$cs_work/killed stub out rc
	stub=$(cs_stub_killed "$d") || return 1
	# default: the run ends 0, and says the big file was NOT linted
	out=$(SHELLCHECK="$stub" SHELLCHECK_SLOT_DIR="$d/slots" bash "$CHECK_SHELL" 2>&1)
	rc=$?
	if [ "$rc" -ne 0 ]; then
		cs_say "a killed lint returned $rc by default; a skip is not a failure"
		return 1
	fi
	grep -q 'SKIP' <<<"$out" || { cs_say 'the killed lint did not say SKIP'; return 1; }
	grep -q 'NOT linted' <<<"$out" || { cs_say 'the killed lint did not say the file was not linted'; return 1; }
	grep -q 'A skip is not a pass' <<<"$out" || { cs_say 'the summary did not keep the skip honest'; return 1; }
	# REQUIRED: the same skip becomes the failure it is
	out=$(SHELLCHECK="$stub" SHELLCHECK_REQUIRED=1 SHELLCHECK_SLOT_DIR="$d/slots" bash "$CHECK_SHELL" 2>&1)
	rc=$?
	if [ "$rc" -eq 0 ]; then
		cs_say 'SHELLCHECK_REQUIRED=1 still answered 0 for a killed lint'
		return 1
	fi
	grep -q 'NOT linted' <<<"$out" || { cs_say 'the REQUIRED run did not name what went unhedged'; return 1; }
	return 0
}

# cs022_slots_bound_the_big_call: at most SHELLCHECK_SLOTS solo lints at once box-wide.
# Two holders stand in for the other tick's lint and refuse to let go; the bounded wait
# must turn into the same loud skip, not a queue behind them forever.
# shellcheck disable=SC2317  # reached from the legs below
cs022_slots_bound_the_big_call() {
	local d=$cs_work/slots stub out rc i h holders=()
	stub=$(cs_stub_killed "$d") || return 1
	mkdir -p -- "$d/slots" || return 1
	for i in 0 1; do
		(
			exec 9>"$d/slots/$i.lock"
			flock 9
			touch "$d/slots/$i.held"
			sleep 30
		) &
		holders+=("$!")
	done
	# wait for both holders to actually hold, bounded
	i=0
	while [ ! -e "$d/slots/0.held" ] || [ ! -e "$d/slots/1.held" ]; do
		sleep 0.1
		i=$((i + 1))
		[ "$i" -lt 100 ] || { cs_say 'the slot holders never took their locks'; return 1; }
	done
	out=$(SHELLCHECK="$stub" SHELLCHECK_SLOTS=2 SHELLCHECK_SLOT_WAIT=1 \
		SHELLCHECK_SLOT_DIR="$d/slots" bash "$CHECK_SHELL" 2>&1)
	rc=$?
	for h in "${holders[@]}"; do kill "$h" 2>/dev/null; done
	if [ "$rc" -ne 0 ]; then
		cs_say "a slot-starved lint returned $rc; a refusal is a skip, not a failure"
		return 1
	fi
	grep -q 'slots are held' <<<"$out" || { cs_say 'the slot-starved lint did not say why it skipped'; return 1; }
	grep -q 'NOT linted' <<<"$out" || { cs_say 'the slot-starved lint did not say the file was not linted'; return 1; }
	return 0
}

# cs022_ceiling_line: the ceiling is computed from MemAvailable at launch, or the line
# says there is none -- never implied. The arithmetic is checked against /proc/meminfo
# itself within a read-window tolerance, so the leg fails if the formula drifts.
# shellcheck disable=SC2317  # reached from the legs below
cs022_ceiling_line() {
	local d=$cs_work/ceiling stub out printed lo hi avail
	stub=$(cs_stub_ok "$d") || return 1
	out=$(SHELLCHECK="$stub" SHELLCHECK_SLOT_DIR="$d/slots" bash "$CHECK_SHELL" 2>&1) || {
		cs_say 'the clean run went red:'
		# shellcheck disable=SC2001  # prefixing every line of a variable is what sed is for here
		sed 's/^/              /' <<<"$out" >&2
		return 1
	}
	if command -v systemd-run >/dev/null 2>&1 && [ -r /proc/meminfo ] &&
		[ -n "$(awk '/^MemAvailable:/{print $2}' /proc/meminfo)" ]; then
		grep -q 'MemorySwapMax=0' <<<"$out" || {
			cs_say 'the ceiling does not bound swap -- the swap-filling shape walks free'
			return 1
		}
		avail=$(awk '/^MemAvailable:/{print $2}' /proc/meminfo)
		printed=$(sed -n 's/.*MemoryMax=\([0-9]*\)MiB.*/\1/p' <<<"$out" | head -1)
		[ -n "$printed" ] || { cs_say 'no MemoryMax=<MiB> in the ceiling line'; return 1; }
		lo=$((avail * 1024 * 30 / 100 / 1048576))
		hi=$((avail * 1024 * 36 / 100 / 1048576))
		{ [ "$printed" -ge "$lo" ] && [ "$printed" -le "$hi" ]; } || {
			cs_say "the ceiling ${printed}MiB is outside 30-36% of MemAvailable ${avail}kB"
			return 1
		}
	else
		grep -q 'no ceiling' <<<"$out" || {
			cs_say 'no ceiling was in force and the line did not say so'
			return 1
		}
	fi
	# the knob: 0 means no ceiling, and the line says so; garbage is a refusal
	out=$(SHELLCHECK="$stub" SHELLCHECK_MEM_FRACTION=0 SHELLCHECK_SLOT_DIR="$d/slots" bash "$CHECK_SHELL" 2>&1) || {
		cs_say 'SHELLCHECK_MEM_FRACTION=0 went red; it means no ceiling, not a failure'
		return 1
	}
	grep -q 'no ceiling' <<<"$out" || { cs_say 'MEM_FRACTION=0 still implied a ceiling'; return 1; }
	SHELLCHECK="$stub" SHELLCHECK_MEM_FRACTION=abc bash "$CHECK_SHELL" >/dev/null 2>&1 && {
		cs_say 'a non-numeric SHELLCHECK_MEM_FRACTION was accepted'
		return 1
	}
	return 0
}

dpn_leg '022: a killed lint is a loud skip' \
	'a lint that died was not a lint; REQUIRED turns the skip into the failure' cs022_killed_is_a_skip
dpn_leg '022: the slots bound the big call' \
	'two lints at once is how one box ends with two 4.8 GB peaks' cs022_slots_bound_the_big_call
dpn_leg '022: the ceiling line is honest' \
	'the cap is MemAvailable percent, or the line says there is none' cs022_ceiling_line
