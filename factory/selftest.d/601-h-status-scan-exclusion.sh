# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 601-h-status-scan-exclusion.sh -- the status family leaves the branch scan at the read, and the
# exclusion is the published family and nothing wider (#119, H-0496).
#
# The defect, planted on the fixture rather than argued: the publish path #115 ships chains an
# orphan snapshot commit onto `refs/heads/h-status-<name>` -- append-only by design, every publish
# chaining on the ref's tip, the push never a force -- and a full fetch materializes the ref under
# `refs/remotes/origin/` with no merge base against main. The scan's content question can only
# answer `content not comparable to main` for such a ref, so every pass after the first publish
# would offer it as `branch_without_pr`, a dispatched class: phantom stranded work of exactly the
# shape #291 taught the harness to tell apart from real work, except the content question can never
# make the call on a history that cannot answer. H-0496 excludes the family at the read; these legs
# pin that the exclusion fires, that it is the family and nothing wider, that real work keeps its
# row, and that the check is not blind.
#
# The fixture is the branch family's own repository ($branch_repo, cut in factory/selftest.sh):
# every ref below is genuinely orphaned the way dashboard_publish's first publish cuts it -- an
# empty-tree root commit, then a chain -- so the verdict is a git answer, not a planted table.
#
# The polarities:
#   (a) the shipped text must carry the exclusion at all, so (b) cannot pass about nothing the way
#       a plant that matches nothing passes;
#   (b) the family specimen -- a two-commit orphan chain under the published name -- prints no row,
#       and the branch half of the table is the baseline plus exactly the bare name;
#   (c) bare `h-status`, the publisher's own suffix dropped, is NOT the family: it keeps the
#       ordinary verdict, because the glob is `h-status-*` and over-refusing a real branch is the
#       failure H-0157 recorded as what loses;
#   (d) real work keeps its row: `br-work` is offered exactly as before the plant;
#   (e) the control: one edit of the shipped file neutralizes the pattern and the specimen comes
#       back as `branch_without_pr` -- the mutant is alive, not merely guilty.

# (a) The shipped text must carry the exclusion before any leg below reads it. The anchor is the
# whole line, quoted literally: a guard renamed or emptied reddens here instead of passing (b)
# about nothing.
h601_ships_the_exclusion() {
	grep -qF 'case "$branch" in h-status-*) continue ;; esac' "$HERE/triage.sh"
}
claim_leg 'the shipped scan carries the exclusion' h601_ships_the_exclusion

# The plant: an n-commit orphan chain, one snapshot file per commit -- the shape
# dashboard_publish's own comment names (an orphan commit first, every publish chaining on it).
h601_publish_chain() { # <n> -> the tip sha; stdout is the answer only
	local n=$1 i=1 tip='' blob tree
	while [ "$i" -le "$n" ]; do
		blob=$(printf '{"publish":%s}\n' "$i" | git -C "$branch_repo" hash-object -w --stdin) || return 1
		tree=$(printf '100644 blob %s\tfactory-status.json\n' "$blob" |
			git -C "$branch_repo" mktree) || return 1
		if [ -n "$tip" ]; then
			tip=$(git -C "$branch_repo" commit-tree "$tree" -p "$tip" \
				-m "fixture: status snapshot $i") || return 1
		else
			tip=$(git -C "$branch_repo" commit-tree "$tree" \
				-m "fixture: status snapshot $i") || return 1
		fi
		i=$((i + 1))
	done
	printf '%s\n' "$tip"
}

h601_plant() {
	local fam bare
	fam=$(h601_publish_chain 2) || return 1
	bare=$(h601_publish_chain 1) || return 1
	git -C "$branch_repo" update-ref refs/remotes/origin/h-status-selftest "$fam" || return 1
	git -C "$branch_repo" update-ref refs/remotes/origin/h-status "$bare" || return 1
	return 0
}

# The baseline is measured before the plant, so (b)'s count is a measurement of this fixture and
# not a number remembered from whenever the branch family was written.
branch_script=''
branch_rows >/dev/null
h601_base=$(awk -F'\t' '$1 == "branch"' "$branch_rows_file" | wc -l | tr -d '[:space:]')

claim_leg 'the fixture plants the two refs' h601_plant

branch_rows >/dev/null

# (b) The precondition first: the specimen ref has to be in the fixture before "the scan saw it
# and said nothing" can mean anything -- the trap #511's control exists for.
h601_family_silent() {
	git -C "$branch_repo" rev-parse -q --verify refs/remotes/origin/h-status-selftest >/dev/null || {
		printf '            the specimen ref is not in the fixture, so a missing row means nothing\n' >&2
		return 1
	}
	branch_no_row h-status-selftest
}
claim_leg 'the family specimen prints no row' h601_family_silent

h601_count_is_base_plus_one() {
	local n want=$((h601_base + 1))
	n=$(awk -F'\t' '$1 == "branch"' "$branch_rows_file" | wc -l | tr -d '[:space:]')
	[ "$n" = "$want" ] || {
		printf '            %s branch rows, not %s (baseline %s + the bare name):\n' \
			"$n" "$want" "$h601_base" >&2
		branch_rows_printed
		return 1
	}
	return 0
}
claim_leg '…and the branch half is baseline plus the bare name' h601_count_is_base_plus_one

# (c) The near-miss: the family is `h-status-*`, the dash included. A publisher bug that dropped
# the suffix produces this name, and it is not one the scan may retire by pattern.
h601_bare_keeps_its_verdict() {
	git -C "$branch_repo" rev-parse -q --verify refs/remotes/origin/h-status >/dev/null || {
		printf '            the bare ref is not in the fixture, so its verdict means nothing\n' >&2
		return 1
	}
	branch_class_is h-status branch_without_pr
}
claim_leg '…while bare h-status keeps its verdict' h601_bare_keeps_its_verdict

# (d) The polarity that keeps this from being a rule that retires work by its name.
claim_leg '…and real work keeps its row' branch_class_is br-work branch_without_pr

# (e) The control. The anchor is the case line's prefix, which occurs once in the shipped file and
# carries no bracket: `*` in a BRE is a quantifier, and an anchor holding one lands nowhere while
# reading as landed -- the shape 520 measured.
claim_leg 'the control edit lands once' claim_mutate_triage \
	"$work/mutant/triage-h-status.sh" \
	'case "$branch" in h-status' 'case "$branch" in zz-status'
branch_script=$work/mutant/triage-h-status.sh
branch_rows >/dev/null
claim_leg '…and the specimen comes back when it is blinded' \
	branch_class_is h-status-selftest branch_without_pr
branch_script=''
branch_rows >/dev/null
claim_leg '…while the shipped scan still excludes it' h601_family_silent