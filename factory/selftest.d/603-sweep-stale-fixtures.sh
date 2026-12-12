# shellcheck shell=bash
# shellcheck disable=SC2154
# 603-sweep-stale-fixtures.sh -- the stale-fixture sweep reclaims dead roots and spares living ones.
#
# H-0504 added scripts/sweep-stale-fixtures.sh: at the top of `make verify` it reclaims the /tmp
# usrquota a signal-killed suite run leaked (measured 11 Dec, one killed run left 372 MB in a single
# plock-factoryselftest-* root). The WIRING is already pinned by the decision gate -- H-0504 cites
# `Makefile:10` with the sentence "bash scripts/sweep-stale-fixtures.sh", and check-decisions.py
# refuses an entry whose quoted citation parts from its line -- so what this leg pins is what no gate
# can see: the sweep's own judgement of WHICH roots are stale. A future edit that flips `-mtime +0`
# toward sweeping fresh roots would delete a LIVE run's fixture root -- destructive, and invisible to
# every other check.
#
# The scratch is a directory under the suite's own $work whose name does NOT match the fixture
# prefix, so the planted roots sit one level below anything a -maxdepth 1 scan of $work could reach,
# and the suite's teardown reclaims the whole thing.

sw603_scratch=$work/sweep-603-scratch

# sw603_say <text...> -- evidence for a FAIL, indented like the other legs'.
sw603_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

# sw603_plant -- rebuild the scratch with one stale root, one fresh root, one stale root OUTSIDE the
# fixture prefix, and one stale root whose NAME carries a newline (the shape that split into
# fragments before the sweep read NUL-delimited).
sw603_plant() {
	[ -n "$work" ] && [ -d "$work" ] || { sw603_say 'precondition: the suite work root is not a directory'; return 1; }
	rm -rf "$sw603_scratch" || return 1
	mkdir -p "$sw603_scratch/plock-factoryselftest-stale" \
		"$sw603_scratch/plock-factoryselftest-fresh" \
		"$sw603_scratch/plock-other-stale" || return 1
	touch -d '2 days ago' "$sw603_scratch/plock-factoryselftest-stale" "$sw603_scratch/plock-other-stale" || return 1
	mkdir -p "$sw603_scratch/plock-factoryselftest-a"$'\n'"nl" || return 1
	touch -d '2 days ago' "$sw603_scratch/plock-factoryselftest-a"$'\n'"nl" || return 1
	return 0
}

# sw603_run -- the shipped script, pointed at the scratch and nothing else.
sw603_run() {
	TMPDIR=$sw603_scratch bash "$HERE/../scripts/sweep-stale-fixtures.sh" >/dev/null 2>&1
}

# shellcheck disable=SC2317  # reached from the leg below
sw603_stale_gone_fresh_stands() {
	local bad=''
	sw603_plant || { sw603_say 'precondition: the scratch could not be built'; return 1; }
	sw603_run
	[ ! -e "$sw603_scratch/plock-factoryselftest-stale" ] ||
		bad='the stale root SURVIVED the sweep -- it is past the mtime bound and should have been reclaimed'
	[ -e "$sw603_scratch/plock-factoryselftest-fresh" ] ||
		bad='the fresh root was REMOVED -- a run in flight would lose the fixture root it is working in'
	[ -e "$sw603_scratch/plock-other-stale" ] ||
		bad='a stale root OUTSIDE the fixture prefix was removed -- the sweep must only touch plock-factoryselftest-*'
	[ -n "$bad" ] && sw603_say "$bad"
	[ -z "$bad" ]
}

# shellcheck disable=SC2317  # reached from the leg below
sw603_newline_name_not_split() {
	local bad=''
	sw603_plant || { sw603_say 'precondition: the scratch could not be built'; return 1; }
	sw603_run
	# The newline-laden stale root must be reclaimed WHOLE. Before the sweep read NUL-delimited,
	# find -print plus a line read split its path at the newline and rm -rf'd the fragments instead
	# (the adversarial review of H-0504).
	[ ! -e "$sw603_scratch/plock-factoryselftest-a"$'\n'"nl" ] ||
		bad='the stale root whose name carries a newline survived -- the path was split, not reclaimed whole'
	[ -n "$bad" ] && sw603_say "$bad"
	[ -z "$bad" ]
}

dpn_leg '603: sweep reclaims stale, spares fresh' \
	'an over-bound plock-factoryselftest-* root is reclaimed and a fresh one is left standing' \
	sw603_stale_gone_fresh_stands
dpn_leg '603: a newline in a name is not split' \
	'a stale root whose name carries a newline is reclaimed whole, not as fragments' \
	sw603_newline_name_not_split