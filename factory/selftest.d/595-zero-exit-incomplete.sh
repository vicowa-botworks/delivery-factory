# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 595-zero-exit-incomplete.sh -- #50: a run that died before its verdict must not spend a zero
# status. The defect, measured twice on 30 Nov on agent/check-shell-batches: a leg file ending in a
# standalone `exit` is SOURCED by run_selftest_d_legs, and that exit ends the whole suite. The EXIT
# trap printed its notice --
#
#   factory/selftest.sh: RUN INCOMPLETE -- died with exit 0 after 1056 ok and 11 FAIL, before any verdict
#
# -- and `make verify` exited 0: bash passes the trap's status through untouched, so a death whose
# status happens to be 0 (a leg file ending in `exit 0`, or one whose last statement is a function
# definition answering `return 0`) was indistinguishable from success at the exit code. The trap had
# fixed the visibility half on 9 Nov and left the status half.
#
# The fix (H-0474) forces a status in cleanup() before leaving: bash honours an `exit` inside the
# trap and does not re-enter it; a death that already propagated keeps its observed status, so only
# the zero case changes. The fixture below runs the suite's OWN seam -- cleanup() and
# run_selftest_d_legs() extracted from the shipped bytes, over the same `set -euo pipefail`, trap and
# tally tail the suite runs -- because a driver that re-implements the trap would pass on a suite
# whose real trap never got the fix. The awk ranges anchor at `name()`: the bare call row
# `run_selftest_d_legs` restarts an unanchored range and swallows the file tail (measured while
# building this fixture).
#
# What the legs pin, and the polarities:
#   (a) the planted death: a fixture leg directory whose second file `exit 0`s mid-loop must produce
#       RUN INCOMPLETE AND a nonzero suite exit, and the notice must still report the OBSERVED status
#       ("died with exit 0") and how far the run got ("after 1 ok") -- the evidence is not rewritten;
#   (b) the controls that keep (a) honest: a complete run keeps verdict + exit unchanged (green exits
#       0 with its tally, red exits 1 with its tally, neither says RUN INCOMPLETE), and the same
#       planted death against a cleanup() with the #50 block cut out exits 0 again -- the bug state
#       reproduced -- so (a)'s nonzero is attributable to the shipped fix, not to the fixture. The cut
#       counts its anchor to exactly one before it cuts and re-reads after, the #503 family's shape.

# s595_extract <shipped> <box> -- the suite's two seam functions out of the shipped bytes. Both must
# carry their mark (RUN INCOMPLETE / SELFTEST_LEG_DIR) or the extraction is not the seam and the
# driver below would test a copy.
s595_extract() {
	local src=$1 box=$2
	awk '/^cleanup\(\)/,/^}/' "$src" >"$box/cleanup.sh"
	awk '/^run_selftest_d_legs\(\)/,/^}/' "$src" >"$box/loop.sh"
	grep -q 'RUN INCOMPLETE' "$box/cleanup.sh" && grep -q 'SELFTEST_LEG_DIR' "$box/loop.sh"
}

# s595_driver <box> <cleanup-path> -- assemble the fixture suite from the extracted seam: the two
# functions, the suite's trap, and a tally tail shaped like the shipped one (verdict row,
# reached_verdict, the red exit). The cleanup is a parameter, not a fixed path: the cut control
# feeds the driver the mutant.
s595_driver() {
	local box=$1 cleanup=$2
	{
		printf 'set -euo pipefail\n'
		printf 'pass=0\nfail=0\nunknown=0\nreached_verdict=0\n'
		printf 'work=%q\nHERE=%q\n' "$box/tree" "$HERE"
		cat "$cleanup"
		cat "$box/loop.sh"
		printf 'trap cleanup EXIT INT TERM\n'
		printf 'run_selftest_d_legs\n'
		printf 'printf "factory/selftest.sh: %%d passed, %%d failed, %%d unknown\\n" "$pass" "$fail" "$unknown"\n'
		printf 'reached_verdict=1\n'
		printf 'if [ "$fail" -ne 0 ] || [ "$unknown" -ne 0 ]; then\n\texit 1\nfi\n'
	} >"$box/driver.sh"
}

# s595_run <box> <legs-dir> -- run the fixture suite; the status lands in S595_RC and the combined
# output in S595_OUT. Always returns 0: a nonzero death is the measurement, not a failure of the leg.
s595_run() {
	local box=$1 legs=$2 rc=0
	S595_OUT=$(SELFTEST_LEG_DIR="$legs" bash "$box/driver.sh" 2>&1) || rc=$?
	S595_RC=$rc
	return 0
}

# The fixture's first leg: it increments the tally, so "after 1 ok" in the notice is proof the death
# happened MID-LOOP -- at least one sourced leg ran before the poison -- and not at the loop's door.
s595_plant_first() { printf 'pass=$((pass + 1))\n' >"$1/10-first.sh"; }

s595_zero_exit() {
	local box=$work/595-zero out rc
	mkdir -p "$box/tree" "$box/legs"
	[ -f "$HERE/selftest.sh" ] || {
		printf '            precondition: %s is not a readable file, so the seam cannot be\n' "$HERE/selftest.sh" >&2
		printf '            extracted and the fixture would test nothing.\n' >&2
		return 1
	}
	s595_extract "$HERE/selftest.sh" "$box" || {
		printf '            precondition: cleanup() or run_selftest_d_legs() did not extract whole\n' >&2
		printf '            from the shipped bytes (no RUN INCOMPLETE, or no SELFTEST_LEG_DIR), so\n' >&2
		printf '            the driver below would not run the suite'"'"'s own trap and loop.\n' >&2
		return 1
	}
	s595_plant_first "$box/legs"
	printf 'exit 0\n' >"$box/legs/50-poison.sh"
	s595_driver "$box" "$box/cleanup.sh"
	s595_run "$box" "$box/legs"
	out=$S595_OUT
	rc=$S595_RC
	[ "$rc" -ne 0 ] || {
		printf '            the planted `exit 0` leg let the suite exit 0: an incomplete run spends\n' >&2
		printf '            a zero status and `make verify` reads it green (#50). Output was:\n' >&2
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	}
	printf '%s\n' "$out" | grep -q 'RUN INCOMPLETE' || {
		printf '            the nonzero exit came without the notice: a dead run must SAY it died\n' >&2
		printf '            incomplete, or the status is all a supervisor has and the log stays\n' >&2
		printf '            silent about how far the run got. Output was:\n' >&2
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	}
	printf '%s\n' "$out" | grep -q 'died with exit 0' || {
		printf '            the notice no longer reports the OBSERVED status: a death at 0 must\n' >&2
		printf '            still read `died with exit 0` -- forcing the exit must not rewrite the\n' >&2
		printf '            evidence line (#50). Output was:\n' >&2
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	}
	printf '%s\n' "$out" | grep -q 'after 1 ok' || {
		printf '            the death did not happen mid-loop: no leg ran before the poison, so\n' >&2
		printf '            the case never exercised the sourced-leg exit (#50). Output was:\n' >&2
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	}
	printf '%s\n' "$out" | grep -q 'passed,' && {
		printf '            the run reached the tally after the planted death, so the case is not\n' >&2
		printf '            a death at all. Output was:\n' >&2
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	}
	return 0
}
claim_leg 'a zero-status death exits non-zero' s595_zero_exit

# The green control: the same driver over the same seam with the poison absent. A complete run keeps
# verdict + exit unchanged -- this is the half of #50's ask that says the fix must not reddened a
# run that finished.
s595_green_control() {
	local box=$work/595-green out rc
	mkdir -p "$box/tree" "$box/legs"
	s595_extract "$HERE/selftest.sh" "$box" || {
		printf '            precondition: the seam did not extract; see the leg above for the\n' >&2
		printf '            missing mark. A control that cannot build its driver proves nothing.\n' >&2
		return 1
	}
	s595_plant_first "$box/legs"
	s595_driver "$box" "$box/cleanup.sh"
	s595_run "$box" "$box/legs"
	out=$S595_OUT
	rc=$S595_RC
	[ "$rc" -eq 0 ] || {
		printf '            the complete green run exited %s: the fix reddened a run that finished\n' "$rc" >&2
		printf '            (#50 asks the verdict AND the exit to stay unchanged). Output was:\n' >&2
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	}
	printf '%s\n' "$out" | grep -q 'passed,' || {
		printf '            the complete run did not print its tally: the exit is 0 but the run\n' >&2
		printf '            never reached the verdict, which is a different defect. Output was:\n' >&2
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	}
	printf '%s\n' "$out" | grep -q 'RUN INCOMPLETE' && {
		printf '            a run that printed its verdict also said it had not. Output was:\n' >&2
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	}
	return 0
}
claim_leg 'control: a complete green run stays 0' s595_green_control

# The red control: a leg that counts a FAIL must still exit 1 through the tally. The fix forces a
# status only on runs that reached NO verdict; a red verdict is a verdict.
s595_red_control() {
	local box=$work/595-red out rc
	mkdir -p "$box/tree" "$box/legs"
	s595_extract "$HERE/selftest.sh" "$box" || {
		printf '            precondition: the seam did not extract; the control has no driver.\n' >&2
		return 1
	}
	s595_plant_first "$box/legs"
	printf 'fail=$((fail + 1))\n' >"$box/legs/20-red.sh"
	s595_driver "$box" "$box/cleanup.sh"
	s595_run "$box" "$box/legs"
	out=$S595_OUT
	rc=$S595_RC
	[ "$rc" -eq 1 ] || {
		printf '            the red run exited %s, not 1: the fix changed the status of a verdict\n' "$rc" >&2
		printf '            the run DID reach (#50). Output was:\n' >&2
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	}
	printf '%s\n' "$out" | grep -q 'passed,' || {
		printf '            the red run did not print its tally. Output was:\n' >&2
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	}
	printf '%s\n' "$out" | grep -q 'RUN INCOMPLETE' && {
		printf '            a run that printed its verdict also said it had not. Output was:\n' >&2
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	}
	return 0
}
claim_leg 'control: a red run still exits 1' s595_red_control

# The cut control: falsify the fix with the fixture's own bytes. The #50 block is cut out of the
# extracted cleanup() -- anchor counted to exactly one BEFORE the cut, the cut re-read after -- and
# the planted death runs against the mutant. It must exit 0 again with the notice intact: that is
# the bug state as shipped on 30 Nov, visibility without status. If the mutant comes back nonzero,
# the fixture does not reproduce the defect and the green verdict above is not attributable to the
# fix; if the anchor is missing or duplicated, the fix is not in the tree or was rewritten around a
# copy, and this control has nothing to falsify.
s595_cut_control() {
	local box=$work/595-cut out rc n
	mkdir -p "$box/tree" "$box/legs"
	s595_extract "$HERE/selftest.sh" "$box" || {
		printf '            precondition: the seam did not extract; the control has no driver.\n' >&2
		return 1
	}
	n=$(grep -cF '# #50:' "$box/cleanup.sh" || true)
	if [ "$n" != 1 ]; then
		printf '            the shipped cleanup() carries %s `# #50:` rows (want exactly one): the\n' "$n" >&2
		printf '            fix this control exists to falsify is not in the tree, or the block was\n' >&2
		printf '            rewritten around a copy. Land or repair the fix first; do not delete\n' >&2
		printf '            this control.\n' >&2
		return 1
	fi
	# The range starts at the marker and ends at the first ONE-TAB `fi` -- the outer guard of the
	# block; the inner `fi` carries two tabs and cannot end the range early.
	awk '
		!cut && /# #50:/ { cut = 1; next }
		cut && /^\tfi$/   { cut = 0; next }
		!cut              { print }
	' "$box/cleanup.sh" >"$box/cleanup-cut.sh"
	{ grep -qF '# #50:' "$box/cleanup-cut.sh" || grep -q 'exit 1' "$box/cleanup-cut.sh" ||
		grep -qF 'exit "$rc"' "$box/cleanup-cut.sh"; } && {
		printf '            the cut did not apply: the mutant cleanup still carries the marker or\n' >&2
		printf '            a forced exit, so a verdict below would not be the bug state.\n' >&2
		return 1
	}
	grep -q 'RUN INCOMPLETE' "$box/cleanup-cut.sh" || {
		printf '            the cut over-matched: the mutant lost the notice too, and the bug state\n' >&2
		printf '            is visibility WITHOUT status, not silence. Re-derive the range.\n' >&2
		return 1
	}
	s595_plant_first "$box/legs"
	printf 'exit 0\n' >"$box/legs/50-poison.sh"
	s595_driver "$box" "$box/cleanup-cut.sh"
	s595_run "$box" "$box/legs"
	out=$S595_OUT
	rc=$S595_RC
	[ "$rc" -eq 0 ] || {
		printf '            the cut cleanup still exits nonzero on the zero death (%s): the fixture\n' "$rc" >&2
		printf '            does not reproduce the bug state, so the leg above is not measuring the\n' >&2
		printf '            shipped fix. Output was:\n' >&2
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	}
	printf '%s\n' "$out" | grep -q 'RUN INCOMPLETE' || {
		printf '            the cut cleanup exited 0 WITHOUT the notice: the bug state is the notice\n' >&2
		printf '            plus a zero status; silence here means the cut broke the wrong half.\n' >&2
		printf '            Output was:\n' >&2
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	}
	return 0
}
claim_leg 'control: the cut cleanup exits 0 again' s595_cut_control