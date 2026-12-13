#!/usr/bin/env bash
# sweep-stale-fixtures.sh -- reclaim /tmp quota leaked by runs that died before their traps fire.
#
# Why this exists (H-0504). The suite's own EXIT trap removes its fixture root on every run that
# reaches it, but a run killed by a signal never does: measured 11 Dec, one killed verify left
# 372 MB in a single plock-factoryselftest-* root. /tmp here is a tmpfs mounted with usrquota and
# aibot's ceiling is ~1.7 GB -- a number `df` does not show, because the space belongs to other
# uids -- so the residue surfaces as EDQUOT in the NEXT run's first mktemp-backed write. Measured
# 12 Dec: `make verify` died inside check-shell.sh blaming the git tree for a disk problem.
#
# The mtime guard is the liveness proof: no run of the suite lasts a day, so a root older than 24 h
# belongs to a dead one. This runs at the top of `make verify`, before any leg's writes, so the
# quota is reclaimed before the next run can exhaust it. Report, never fail: the sweep reclaims
# quota, it judges nothing.

dir=${TMPDIR:-/tmp}
removed=0
# The read is NUL-delimited to match find -print0: a fixture path carrying a newline must never be
# split into fragments the sweep then rm -rf's (adversarial review of H-0504).
while IFS= read -r -d '' stale; do
	if rm -rf "$stale"; then
		removed=$((removed + 1))
	fi
done < <(find "$dir" -maxdepth 1 -name 'plock-factoryselftest-*' -mtime +0 -print0 2>/dev/null)

if [ "$removed" -gt 0 ]; then
	printf 'sweep-stale-fixtures: removed %d stale plock-factoryselftest-* root(s) from %s, left by runs that died before their trap\n' "$removed" "$dir"
fi
exit 0