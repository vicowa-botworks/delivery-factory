# shellcheck shell=bash
# shellcheck disable=SC2154
# 597-next-page-shape.sh -- a wave page under NEXT/ keeps the shape the hand-off contract names:
# one `# ` heading naming the unit that wrote it, at least two `## ` sections, and no bullet above
# the first section (#76).
#
# Leg 023 pins the layout -- NEXT.md stays a written-once index, two waves writing distinct pages
# merge clean, two rewrites of one page collide -- but nothing reads a page's shape. The defect #76
# measured: a page added tomorrow with no heading naming its unit, no `## ` sections, or a bullet
# above the first section reaches main green. A bullet above the first heading belongs to no
# section, and it is precisely the line a merge resolution drops without noticing. This leg is the
# reader for that shape.
#
# The heading check names the unit by the page's own branch slug -- the file stem -- because the
# non-issue pages (h0444, h-archive, rescue-salvage) name their wave by branch, not by `issue-<n>`.
# A branch carries `/` where the filename slug carries `-`, so the heading is normalised to `-`
# before the comparison.

nps_say() { printf '            %s\n' "$1" >&2; }

# shellcheck disable=SC2317  # reached from the leg below
nps_pages_have_shape() {
	local f='' stem='' h1='' h1n='' n_h2='' first_h2='' bullets=''
	local bad=0 pages=0
	if [ ! -d "$HERE/../NEXT" ]; then
		nps_say 'NEXT/ is gone; the wave pages live here and this leg has nothing to stand on'
		return 1
	fi
	for f in "$HERE"/../NEXT/*.md; do
		[ -f "$f" ] || continue
		pages=$((pages + 1))
		stem=$(basename "$f" .md)
		# (a) a `# ` heading that names the unit: the heading carries the page's branch slug.
		h1=$(grep -m1 '^# ' "$f" || true)
		if [ -z "$h1" ]; then
			nps_say "${f##*/}: no '# ' heading naming the unit"
			bad=1
		else
			h1n=${h1////-}
			if [[ "$h1n" != *"$stem"* ]]; then
				nps_say "${f##*/}: the heading names no unit matching the page '$stem'"
				bad=1
			fi
		fi
		# (b) at least two `## ` sections.
		n_h2=$(grep -c '^## ' "$f" || true)
		if [ "$n_h2" -lt 2 ]; then
			nps_say "${f##*/}: $n_h2 '## ' section(s), the contract wants at least two"
			bad=1
		fi
		# (c) no bullet above the first `## ` section.
		first_h2=$(grep -n -m1 '^## ' "$f" | cut -d: -f1 || true)
		if [ -n "$first_h2" ]; then
			bullets=$(head -n $((first_h2 - 1)) "$f" | grep -c '^[-*] ' || true)
			if [ "$bullets" -gt 0 ]; then
				nps_say "${f##*/}: $bullets bullet(s) above the first '## ' section"
				bad=1
			fi
		fi
	done
	if [ "$pages" -eq 0 ]; then
		nps_say 'NEXT/ holds no wave page; a shape reader that checks nothing is not a green'
		return 1
	fi
	[ "$bad" -eq 0 ]
}

dpn_leg '597: NEXT/ wave pages keep their shape' \
	'heading names the unit, two sections, no bullet above the first' nps_pages_have_shape
