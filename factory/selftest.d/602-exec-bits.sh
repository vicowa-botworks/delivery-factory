# shellcheck shell=bash
# shellcheck disable=SC2154
# 602-exec-bits.sh -- every script this repository ships executable keeps its bit in the index, in
# both directions (#124).
#
# The defect #124 measured: factory/dashboard.sh landed at 100644 while README.md told the
# operator to run `factory/dashboard.sh --json`, and nothing read the bit until a person ran the
# README and hit "Permission denied". The audit that followed (H-0500) found every other mode
# correct: sourced libraries -- common.sh, watchlist.sh, the selftest.d legs -- and scripts every
# call site runs through an interpreter (`bash X`, `python3 X`) keep 100644 on purpose, because a
# bit no call site reads is noise. What this leg pins is the shipped set: the files that carry
# 100755 -- thirteen after the #124 fix, sixteen since #148 added the phase-marker scripts --
# dashboard.sh among them.
#
# Both directions are checked, because each fails differently. Forward: a set member that loses
# its bit -- a core.fileMode=false checkout committing it back down, a hand-edited index -- or
# leaves the index entirely reddens here instead of shipping a README line that cannot run.
# Reverse: a script that gains the bit outside the set reddens too, so a new executable surface is
# recorded in the commit that adds it rather than appearing silently. The set is read from the
# index, not from the working tree: the index is what a clone gets, and the defect lived in the
# index's mode all along.
#
# The rule for a new script with a direct-run surface -- a usage line, a README line, a timer unit
# that names it by path: it ships 100755 and it joins the set below in the same commit. A script
# sourced by a library or run through an interpreter stays 100644 and stays out of the set.

eb_say() { printf '            %s\n' "$1" >&2; }

# shellcheck disable=SC2317  # reached from the leg below
eb_exec_bits_hold() {
	local root f setf mode member bad=0 missing=0 n=0
	root=$(cd -- "$HERE/.." && pwd) || return 1
	# The set, measured 11 Dec 2026: every factory/ script with a usage line or a timer arm, the
	# two scripts/ linters the Makefile runs by name, split-decisions.py which ships executable,
	# and dashboard.sh -- the #124 fix. Extended 16 Dec by #148: the two phase-marker scripts run
	# by path (`factory/phase.sh <phase> <start|end>`) and the check-phases linter the Makefile
	# runs by name join the same set.
	local -a set=(
		factory/dashboard.sh
		factory/escalation-label.sh
		factory/factory.sh
		factory/harness-ff.sh
		factory/install-timer.sh
		factory/install.sh
		factory/next-decision-id.sh
		factory/phase-report.sh
		factory/phase.sh
		factory/retention-census.sh
		factory/selftest.sh
		factory/triage.sh
		scripts/check-commit-verbs.sh
		scripts/check-phases.sh
		scripts/check-shell.sh
		scripts/split-decisions.py
	)
	# Forward: every member is in the index and carries 100755.
	for f in "${set[@]}"; do
		n=$((n + 1))
		mode=$(git -C "$root" ls-files -s -- "$f" 2>/dev/null | awk '{print $1}')
		if [ -z "$mode" ]; then
			eb_say "$f is not in the index: the set is stale -- fix the list or restore the file"
			missing=$((missing + 1))
		elif [ "$mode" != "100755" ]; then
			eb_say "$f carries index mode $mode; the shipped tree runs it by path, it needs 100755"
			bad=$((bad + 1))
		fi
	done
	# Reverse: nothing carries 100755 outside the set.
	local shipped
	shipped=$(git -C "$root" ls-files -s 2>/dev/null | awk '$1 == "100755" {print $4}')
	if [ -z "$shipped" ]; then
		eb_say 'the index carries no 100755 file at all; either the repo is unreadable or every bit was lost'
		return 1
	fi
	while IFS= read -r f; do
		member=0
		for setf in "${set[@]}"; do
			[ "$f" = "$setf" ] && member=1 && break
		done
		if [ "$member" -eq 0 ]; then
			eb_say "$f carries index mode 100755 but is not in the set; record it in the commit that adds it"
			bad=$((bad + 1))
		fi
	done <<< "$shipped"
	if [ "$n" -eq 0 ]; then
		eb_say 'the set is empty; a leg that checks nothing is not a green'
		return 1
	fi
	[ "$missing" -eq 0 ] && [ "$bad" -eq 0 ]
}

dpn_leg '602: executable scripts stay executable' \
	'every set member is 100755 in the index and no 100755 file ships outside the set' eb_exec_bits_hold