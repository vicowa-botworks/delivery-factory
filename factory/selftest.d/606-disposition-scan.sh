# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 606-disposition-scan.sh -- a branch whose drop disposition is already recorded is reported, not
# re-dispatched (#134); and a disposition read that fails refuses the row rather than re-dispatching
# it (#139, measured re-dispatching a dispositioned branch twice).
#
# The defect, measured on parental-lockout over 12-13 Dec: the branch `issue-248` carries WIP that
# two recorded verdicts forbid merging (D-0111), the reviewer closed five "please close this" pull
# requests in six hours, and the stranded-branch sweep re-fired within the hour of every closure --
# because `branch_without_pr` had no word for "decided". The head had not moved, the verdict sat on
# the closed pull request's own body ("should be dropped", "close without merging"), and the scan
# still read the ref as work already paid for and invisible. The fix is a mark, not a new class:
# the classifier writes `$FACTORY_DISPO_MARK` at the front of the detail and the dispatch loop
# refuses the row -- the shape `FACTORY_DUP_MARK` wears for content already on an open head.
#
# The fixture is the branch family's own repository ($branch_repo) and the claim shim's gh copy.
# The shim serves the closed read through its merged arm (`merged|closed)`), because a separate
# `closed)` arm would be an inserted line at factory/selftest.sh:9092 and the gate's own citation
# regex counts 155 merged entries' anchors above that line (#771 forbids moving them; the file
# holds its 30721 lines). The payload is this leg's own file -- the branch family's setup plants
# `[]` beside `pr-merged.json`, and the shim exits 8 naming the missing file rather than shrugging,
# so an absent plant is loud here and a planted empty scan keeps the rest of the suite clean.
#
# The polarities:
#   (a) the shipped text carries the scan, the mark, the refusal arm and the unread mark's wiring,
#       so nothing below can pass about a plant that matches nothing;
#   (b) the specimen -- closed-unmerged at the branch's CURRENT head, verdict vocabulary in the
#       body -- is marked, and the class is still branch_without_pr: the mark qualifies the row,
#       it does not replace the class;
#   (b2) of two verdict pull requests on one branch the newest-numbered names the mark: a min_by
#       or first-in-group mutant picks the older one, whose frozen head no longer matches;
#   (c) a head that moved past the verdict keeps the ordinary row: a disposition does not travel
#       across a new head, and the branch owes a fresh assessment;
#   (d) a closure WITHOUT the vocabulary keeps the ordinary row: the rule is the verdict, not the
#       closure -- retiring every closed-unmerged branch would strand real work by proxy;
#   (e) a merged pull request never marks, verdict body or not: the merged read owns that story;
#   (f) the branch half is the baseline plus exactly the five specimens;
#   (g) a refused read fails closed: the pass says so on stderr and EVERY ordinary row -- the
#       specimens included -- takes the unread mark the dispatch loop refuses (#139);
#   (h) the control: blinding the head test in a mutant takes the mark back off -- the control is
#       alive, not merely guilty;
#   (i) the unread control: blinding the unread mark takes the refusal back off the ordinary row --
#       the leg that pins #139 can go red, not merely guilty.
#   (j) the combination the review of #140 measured a hole in: a row carrying the informational
#       dup-scan-limited note during a failed read takes the unread mark IN FRONT of the note --
#       the note is prose, not a machine mark, and the row must not escape the refusal.

# (a) The shipped text must carry the scan before any leg below reads it. The literals: the
# classifier writes the mark, common.sh defines it, factory.sh refuses on it -- and the same trio
# for the unread mark #139's fail-closed wiring rides on.
h606_ships_the_scan() {
	grep -qF 'dispo_note="$FACTORY_DISPO_MARK$dispo_pr]' "$HERE/triage.sh" &&
		grep -qF "FACTORY_DISPO_MARK=\${FACTORY_DISPO_MARK:-'[disposition:PR#'}" "$HERE/common.sh" &&
		grep -qF '"$FACTORY_DISPO_MARK"*)' "$HERE/factory.sh" &&
		grep -qF 'lead_note="$FACTORY_DISPO_UNREAD_MARK$lead_note"' "$HERE/triage.sh" &&
		grep -qF "FACTORY_DISPO_UNREAD_MARK=\${FACTORY_DISPO_UNREAD_MARK:-'[disposition-unread]'}" "$HERE/common.sh" &&
		grep -qF '"$FACTORY_DISPO_UNREAD_MARK"*)' "$HERE/factory.sh"
}
claim_leg 'the shipped scan carries the mark' h606_ships_the_scan

# The baseline is measured before the plant, so (f)'s count is a measurement of this fixture and
# not a number remembered from whenever the disposition scan was written.
branch_rows >/dev/null
h606_base=$(awk -F'\t' '$1 == "branch"' "$branch_rows_file" | wc -l | tr -d '[:space:]')

# The specimens. Five branches in the fixture repo, six closed pull requests in this leg's own
# payload file -- five unmerged, one merged -- and the head shas are read off the fixture, never
# typed, so the head test below is a git answer and not a remembered constant.
h606_plant() {
	local tip1 tip2 tip3 tip4 tipA
	git -C "$branch_repo" checkout -qb br-dispo main || return 1
	printf 'the work that is to be dropped\n' >"$branch_repo/dispo.txt"
	git -C "$branch_repo" add -A || return 1
	git -C "$branch_repo" commit -qm 'fixture: the dropped work' || return 1
	tip1=$(git -C "$branch_repo" rev-parse br-dispo) || return 1
	git -C "$branch_repo" checkout -qb br-dispo-moved br-dispo || return 1
	printf 'and then the branch moved on\n' >>"$branch_repo/dispo.txt"
	git -C "$branch_repo" commit -qam 'fixture: moved past the verdict' || return 1
	git -C "$branch_repo" checkout -qb br-novocab main || return 1
	printf 'ordinary stranded work\n' >"$branch_repo/plain.txt"
	git -C "$branch_repo" add -A || return 1
	git -C "$branch_repo" commit -qm 'fixture: work with no verdict recorded' || return 1
	tip3=$(git -C "$branch_repo" rev-parse br-novocab) || return 1
	git -C "$branch_repo" checkout -qb br-mergedonly main || return 1
	printf 'merged and forgotten\n' >"$branch_repo/merged.txt"
	git -C "$branch_repo" add -A || return 1
	git -C "$branch_repo" commit -qm 'fixture: the merged-only specimen' || return 1
	tip4=$(git -C "$branch_repo" rev-parse br-mergedonly) || return 1
	git -C "$branch_repo" checkout -qb br-two main || return 1
	printf 'two verdicts, one branch\n' >"$branch_repo/two.txt"
	git -C "$branch_repo" add -A || return 1
	git -C "$branch_repo" commit -qm 'fixture: the first attempt' || return 1
	tipA=$(git -C "$branch_repo" rev-parse br-two) || return 1
	printf 'and the branch tried again\n' >>"$branch_repo/two.txt"
	git -C "$branch_repo" commit -qam 'fixture: the second attempt' || return 1
	tip2=$(git -C "$branch_repo" rev-parse br-two) || return 1
	git -C "$branch_repo" checkout -q main || return 1
	# #605's payload head is tip1 -- the head that pull request was closed AT -- while
	# br-dispo-moved now stands one commit past it: that gap is the whole of (c). #608 closed
	# at tipA, #609 at tip2 where br-two stands: the newest number names (b2).
	jq -n --arg o1 "$tip1" --arg o2 "$tip2" --arg o3 "$tip3" --arg o4 "$tip4" --arg oA "$tipA" \
		'[{number: 604, title: "WIP on the dropped work", state: "CLOSED", mergedAt: null, headRefName: "br-dispo", headRefOid: $o1, body: "**The work inside should be dropped.** Close without merging, per the disposition recorded in D-0111. Do not merge."}, {number: 605, title: "More WIP on the dropped work", state: "CLOSED", mergedAt: null, headRefName: "br-dispo-moved", headRefOid: $o1, body: "The work inside should be dropped; close without merging."}, {number: 606, title: "A superseded attempt", state: "CLOSED", mergedAt: null, headRefName: "br-novocab", headRefOid: $o3, body: "Superseded by a later pull request. See the linked issue for the context."}, {number: 607, title: "The merged-only specimen", state: "MERGED", mergedAt: "2026-12-13T00:00:00Z", headRefName: "br-mergedonly", headRefOid: $o4, body: "The work inside should be dropped."}, {number: 608, title: "Two verdicts, first attempt", state: "CLOSED", mergedAt: null, headRefName: "br-two", headRefOid: $oA, body: "The work inside should be dropped; close without merging."}, {number: 609, title: "Two verdicts, second attempt", state: "CLOSED", mergedAt: null, headRefName: "br-two", headRefOid: $o2, body: "The work inside should be dropped. Close without merging."}]' \
		>"$branch_fix/pr-closed.json" || return 1
	return 0
}
claim_leg 'the fixture plants five specimens' h606_plant

branch_rows >/dev/null

# (b) The mark qualifies the row; the class does not change. A detail without the mark prefix is
# the defect exactly as measured: the row prints, the sweep dispatches, the unit opens a PR whose
# body says drop it, the reviewer closes it, and the cycle restarts.
h606_specimen_marked() {
	local row detail
	row=$(branch_row_for br-dispo)
	[ -n "$row" ] || {
		printf '            no row for br-dispo; the pass printed:\n' >&2
		branch_rows_printed
		return 1
	}
	detail=$(printf '%s' "$row" | cut -f4)
	printf '%s' "$detail" | grep -qF '[disposition:PR#604]' || {
		printf '            br-dispo detail lacks the mark: %s\n' "$detail" >&2
		return 1
	}
	[ "$(printf '%s' "$row" | cut -f3)" = branch_without_pr ]
}
claim_leg 'the specimen is marked at its head' h606_specimen_marked

# (b2) The newest verdict names the mark. #608 closed at the head br-two has moved past and #609
# at the head it stands at, so max_by(.pr) picks #609 and the head test passes; a min_by or
# first-in-group mutant picks #608, whose frozen head is no longer the branch's, and the mark
# vanishes.
h606_newest_names() {
	local row detail
	row=$(branch_row_for br-two)
	[ -n "$row" ] || {
		printf '            no row for br-two; the pass printed:\n' >&2
		branch_rows_printed
		return 1
	}
	detail=$(printf '%s' "$row" | cut -f4)
	printf '%s' "$detail" | grep -qF '[disposition:PR#609]' || {
		printf '            br-two detail lacks the newest-pr mark: %s\n' "$detail" >&2
		return 1
	}
	[ "$(printf '%s' "$row" | cut -f3)" = branch_without_pr ]
}
claim_leg 'the newest verdict pr names the mark' h606_newest_names

# (c)-(e) share one reader: the row exists, it is branch_without_pr, and its detail carries no
# disposition mark. Each polarity below plants a different reason the mark must NOT fire.
h606_unmarked() { # <branch>
	local row detail
	row=$(branch_row_for "$1")
	[ -n "$row" ] || {
		printf '            no row for %s; the pass printed:\n' "$1" >&2
		branch_rows_printed
		return 1
	}
	[ "$(printf '%s' "$row" | cut -f3)" = branch_without_pr ] || {
		printf '            %s is not branch_without_pr\n' "$1" >&2
		return 1
	}
	detail=$(printf '%s' "$row" | cut -f4)
	if printf '%s' "$detail" | grep -qF '[disposition:'; then
		printf '            %s is marked although its verdict does not apply: %s\n' "$1" "$detail" >&2
		return 1
	fi
	return 0
}

h606_moved_keeps() { h606_unmarked br-dispo-moved; }
claim_leg 'a moved head keeps its ordinary row' h606_moved_keeps

# The reader (g) and (i) need: the row exists, it is branch_without_pr, its detail carries the
# unread mark at the front, and no disposition mark rides it -- under a failed read nothing was
# disposition-checked, so a disposition mark there would mean the mark fired on stale data.
h606_unread_marked() { # <branch>
	local row detail
	row=$(branch_row_for "$1")
	[ -n "$row" ] || {
		printf '            no row for %s; the pass printed:\n' "$1" >&2
		branch_rows_printed
		return 1
	}
	[ "$(printf '%s' "$row" | cut -f3)" = branch_without_pr ] || {
		printf '            %s is not branch_without_pr\n' "$1" >&2
		return 1
	}
	detail=$(printf '%s' "$row" | cut -f4)
	case "$detail" in
	"$FACTORY_DISPO_UNREAD_MARK"*) : ;;
	*)
		printf '            %s detail lacks the unread mark: %s\n' "$1" "$detail" >&2
		return 1
		;;
	esac
	if printf '%s' "$detail" | grep -qF '[disposition:PR#'; then
		printf '            %s carries a disposition mark although the read failed: %s\n' "$1" "$detail" >&2
		return 1
	fi
	return 0
}

h606_novocab_keeps() { h606_unmarked br-novocab; }
claim_leg 'a verdict-less closure keeps its row' h606_novocab_keeps

h606_merged_never_marks() { h606_unmarked br-mergedonly; }
claim_leg 'a merged pull request never marks' h606_merged_never_marks

h606_count_is_base_plus_five() {
	local n want=$((h606_base + 5))
	n=$(awk -F'\t' '$1 == "branch"' "$branch_rows_file" | wc -l | tr -d '[:space:]')
	[ "$n" = "$want" ] || {
		printf '            %s branch rows, not %s (baseline %s + five specimens):\n' \
			"$n" "$want" "$h606_base" >&2
		branch_rows_printed
		return 1
	}
	return 0
}
claim_leg 'the branch half is baseline plus five' h606_count_is_base_plus_five

# (g) The failure direction is the refusal, never the re-dispatch (#139): a closed read that
# refuses leaves its notice on stderr and EVERY ordinary row -- the specimens included -- takes the
# unread mark the dispatch loop refuses. The measured cost of the old fail-open: a dispositioned
# branch re-dispatched twice within the hour, each cycle re-arming the loop #134 was filed to end.
h606_refused_read_fails_closed() {
	local bak=$work/c606-payload.bak b
	cp "$branch_fix/pr-closed.json" "$bak" || return 1
	rm -f "$branch_fix/pr-closed.json"
	export CLAIM_CLOSED_FAIL=1
	branch_rows >/dev/null
	unset CLAIM_CLOSED_FAIL
	if ! grep -qF 'closed pull requests unreadable' "$branch_err"; then
		printf '            the refused read said nothing on stderr\n' >&2
		cp "$bak" "$branch_fix/pr-closed.json"
		return 1
	fi
	for b in br-dispo br-dispo-moved br-novocab br-mergedonly br-two; do
		h606_unread_marked "$b" || {
			cp "$bak" "$branch_fix/pr-closed.json"
			return 1
		}
	done
	cp "$bak" "$branch_fix/pr-closed.json"
	return 0
}
claim_leg 'a refused read fails closed on every row' h606_refused_read_fails_closed

# The same failure direction for the second refusal arm: a payload the jq scan cannot read costs
# the attribution and nothing else -- but no branch was disposition-checked, so the rows take the
# unread mark exactly as the unread read does. The payload's values are dead data -- the point is
# its SHAPE: a row whose body is a number survives the shim's field check (the key is present, and
# the shim only refuses what gh itself would refuse) and kills triage's jq program at `test`, which
# is what a malformed broker answer looks like from here. Unparseable bytes never reach this arm:
# the shim refuses them first and the read lands on the unread-read branch (g) pins.
h606_refused_scan_fails_closed() {
	local bak=$work/c606-payload.bak
	printf '[{"number": 1, "title": "a title", "state": "CLOSED", "mergedAt": null, "headRefName": "br-dispo", "headRefOid": "0000000000000000000000000000000000000000", "body": 42}]' \
		>"$branch_fix/pr-closed.json"
	branch_rows >/dev/null
	if ! grep -qF 'closed-PR disposition scan refused' "$branch_err"; then
		printf '            the refused scan said nothing on stderr\n' >&2
		cp "$bak" "$branch_fix/pr-closed.json"
		return 1
	fi
	h606_unread_marked br-dispo || {
		cp "$bak" "$branch_fix/pr-closed.json"
		return 1
	}
	cp "$bak" "$branch_fix/pr-closed.json"
	return 0
}
claim_leg 'a refused scan fails closed too' h606_refused_scan_fails_closed

# (h) The control. The anchor carries the comparison's closing bracket so the replacement does not
# contain it -- claim_mutate_triage refuses an edit whose anchor survives beside it.
claim_leg 'the control edit lands once' claim_mutate_triage \
	"$work/mutant/triage-dispo.sh" \
	'dispo_oid" = "$sha" ]' 'dispo_oid" = "zz" ]'
branch_script=$work/mutant/triage-dispo.sh
branch_rows >/dev/null
h606_blinded_unmarked() { h606_unmarked br-dispo; }
claim_leg 'the mark comes off when blinded' h606_blinded_unmarked

# (i) The unread control: blinding the mark the classifier writes under a failed read takes the
# refusal back off the ordinary row -- the leg pinning #139 can go red, not merely guilty. The
# anchor is the case arm's prepend assignment, which occurs exactly once in the shipped triage.sh.
claim_leg 'the unread control edit lands once' claim_mutate_triage \
	"$work/mutant/triage-unread.sh" \
	'lead_note="$FACTORY_DISPO_UNREAD_MARK$lead_note"' "lead_note='zz-blind'"
branch_script=$work/mutant/triage-unread.sh
export CLAIM_CLOSED_FAIL=1
branch_rows >/dev/null
unset CLAIM_CLOSED_FAIL
h606_blinded_unread_gone() { ! h606_unread_marked br-dispo; }
claim_leg 'the unread mark comes off when blinded' h606_blinded_unread_gone
branch_script=''
branch_rows >/dev/null

# (j) The combination the review of #140 measured a hole in: a row carrying the informational
# dup-scan-limited note during a failed-read pass must not escape the refusal. The note is prose,
# not a machine mark -- it matches none of the dispatch loop's three refusal arms -- so the unread
# mark goes in FRONT of it and the loop refuses the row on the head match. This leg pins the row
# half of the conjunction: the refused read says so on stderr, both notes ride, and the mark is at
# the head. The fixture is the bound's own two-open-head shape -- the non-matching head first --
# driven with FACTORY_DUP_SCAN=1 and CLAIM_CLOSED_FAIL=1 together, the pairing neither refusal leg
# above plants. What this leg does not pin is the dispatch loop's refusal itself: that is the
# shipped arm (a) carries into factory.sh and the supervisor's process-level pin.
h606_dupscan_combo() {
	local bak=$work/c606-open.bak
	cp "$branch_fix/pr-open.json" "$bak" || return 1
	branch_plant_open 902 br-div || {
		cp "$bak" "$branch_fix/pr-open.json"
		return 1
	}
	jq -c -n --slurpfile b "$branch_fix/pr-open.json" --argjson n 901 \
		--arg h pr-anc --arg o "$(git -C "$branch_repo" rev-parse --verify -q 'pr-anc^{commit}')" \
		'$b[0] + [{number:$n, title:"fixture: the matching head", headRefName:$h, isDraft:false,
		   reviewDecision:"REVIEW_REQUIRED", mergeable:"MERGEABLE", mergeStateStatus:"BEHIND",
		   updatedAt:"2026-11-13T00:00:00Z", headRefOid:$o, statusCheckRollup:[], labels:[]}]' \
		>"$branch_work/pr-open.combo.json" || {
		cp "$bak" "$branch_fix/pr-open.json"
		return 1
	}
	jq -e 'type == "array" and length == 2' "$branch_work/pr-open.combo.json" >/dev/null || {
		cp "$bak" "$branch_fix/pr-open.json"
		return 1
	}
	cp "$branch_work/pr-open.combo.json" "$branch_fix/pr-open.json"
	export CLAIM_CLOSED_FAIL=1
	FACTORY_DUP_SCAN=1 branch_rows >/dev/null
	unset CLAIM_CLOSED_FAIL
	local rc=0
	if ! grep -qF 'closed pull requests unreadable' "$branch_err"; then
		printf '            the refused read said nothing on stderr\n' >&2
		rc=1
	fi
	h606_unread_marked br-dispo || rc=1
	branch_detail_has br-dispo \
		'[dup-scan-limited:1 open pull request(s) past FACTORY_DUP_SCAN=1 were not asked]' || rc=1
	cp "$bak" "$branch_fix/pr-open.json"
	return $rc
}
claim_leg 'the dup-scan-limited row takes the unread mark in front' h606_dupscan_combo
branch_rows >/dev/null