# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 023-next-per-wave.sh -- the hand-off lives one file per wave under NEXT/, and the index at
# NEXT.md stays an index (#67, H-0445).
#
# The monolith's cost was measured three times in one day: waves 22, 23 and 24 each rewrote the
# whole of NEXT.md per #337, and git cannot merge two whole-file rewrites, so every two open waves
# collided on that one path -- #64 was hand-resolved twice before it merged. The prescription is
# the one #428 applied to this suite's own append tail (the block at the end of factory/selftest.sh
# records it): move the append target so concurrent writers touch distinct paths, and a collision
# becomes the visible same-filename kind this repository chose over `merge=union` (#381).
#
# The polarities:
#   (a) the shipped NEXT.md is an index -- short, and it names NEXT/ as where the live hand-off is;
#   (b) two waves writing distinct NEXT/ files merge with zero conflicts -- the property the
#       layout exists to buy, and what a whole-file rewrite can never have;
#   (c) the old shape still collides: two branches rewriting one NEXT.md conflict -- the control
#       that keeps the reason, not just the shape, under test.

nx_out=$work/nx023
mkdir -p -- "$nx_out"

nx_say() { printf '            %s\n' "$1" >&2; }

# nx_repo <name> -> a repo with one commit on main, committer configured, bare path printed.
# Named per caller on purpose: two legs re-initializing one path share a HEAD and the control
# leg then merges a graph it did not write -- measured in the smoke run, a warning not a halt.
# shellcheck disable=SC2317  # reached from the legs below
nx_repo() {
	local d=$nx_out/$1.git s=$nx_out/$1-seed
	git init -q --bare -b main "$d" || return 1
	git -C "$d" config user.email fixture@invalid || return 1
	git clone -q "$d" "$s" 2>/dev/null || return 1
	git -C "$s" config user.email fixture@invalid || return 1
	git -C "$s" config user.name fixture || return 1
	printf 'one\n' >"$s/README" || return 1
	git -C "$s" add -A || return 1
	git -C "$s" commit -qm 'the first commit' || return 1
	git -C "$s" push -q origin main || return 1
	printf '%s\n' "$d"
}

# shellcheck disable=SC2317
nx_index_is_index() {
	local f=$HERE/../NEXT.md n
	[ -f "$f" ] || { nx_say 'NEXT.md is gone; the index must stay, frozen'; return 1; }
	n=$(wc -l <"$f")
	[ "$n" -le 20 ] || { nx_say "NEXT.md is $n lines: a page moved back onto the index"; return 1; }
	grep -q 'under `NEXT/`' "$f" || { nx_say 'NEXT.md no longer names NEXT/ as the hand-off'; return 1; }
	return 0
}

# shellcheck disable=SC2317
nx_distinct_files_merge() {
	local up s t
	up=$(nx_repo merge) || return 1
	# nx_repo already holds its seed at <name>-seed; clone the work copy elsewhere.
	s=$nx_out/merge-work
	git clone -q "$up" "$s" 2>/dev/null || return 1
	git -C "$s" config user.email fixture@invalid || return 1
	git -C "$s" config user.name fixture || return 1
	mkdir -p "$s/NEXT" || return 1
	git -C "$s" checkout -qb wave-a || return 1
	printf 'wave a says this\n' >"$s/NEXT/wave-a.md" || return 1
	git -C "$s" add -A && git -C "$s" commit -qm 'hand-off a' || return 1
	git -C "$s" checkout -q -b wave-b main || return 1
	# NEXT/ came from wave a's commit, so checking out main removes the directory again;
	# the directory has to exist on this branch before this branch can add to it.
	mkdir -p "$s/NEXT" || return 1
	printf 'wave b says this\n' >"$s/NEXT/wave-b.md" || return 1
	git -C "$s" add -A && git -C "$s" commit -qm 'hand-off b' || return 1
	# merge-tree judges without a working tree: zero conflicts is the bought property.
	t=$(git -C "$s" merge-tree --write-tree wave-a wave-b 2>&1) || {
		nx_say 'two NEXT/ files of different names conflict:'
		printf '%s\n' "$t" >&2
		return 1
	}
	return 0
}

# shellcheck disable=SC2317
nx_monolith_still_collides() {
	local up s
	up=$(nx_repo mono) || return 1
	s=$nx_out/mono-work
	git clone -q "$up" "$s" 2>/dev/null || return 1
	git -C "$s" config user.email fixture@invalid || return 1
	git -C "$s" config user.name fixture || return 1
	git -C "$s" checkout -qb mono-a || return 1
	printf 'wave a rewrote the page\n' >"$s/NEXT.md" || return 1
	git -C "$s" add -A && git -C "$s" commit -qm 'rewrite a' || return 1
	git -C "$s" checkout -q -b mono-b main || return 1
	printf 'wave b rewrote the page\n' >"$s/NEXT.md" || return 1
	git -C "$s" add -A && git -C "$s" commit -qm 'rewrite b' || return 1
	if git -C "$s" merge-tree --write-tree mono-a mono-b >/dev/null 2>&1; then
		nx_say 'two whole-file rewrites of one NEXT.md merged -- the fixture lost its conflict'
		return 1
	fi
	return 0
}

dpn_leg '023: NEXT.md stays a written-once index' \
	'short file naming NEXT/ as the hand-off location' nx_index_is_index
dpn_leg '023: distinct NEXT/ files merge clean' \
	'two waves, two files, merge-tree reports no conflict' nx_distinct_files_merge
dpn_leg '023: one page two rewrites still collide' \
	'the monolith shape conflicts, so the layout carries a reason' nx_monolith_still_collides
