# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 007-completed-log.sh -- a monolith whose every entry has been filed out is a COMPLETED log (H-0412).
#
# Phase 3 of the layout split (#429; batches H-0383) ends with both monoliths holding nothing but
# preamble. The gate's zero-entry refusal ("no entry found ... what a log that has stopped being
# written looks like", scripts/check-decisions.py) fired the moment batch ten filed H-0370 out and
# left factory/DECISIONS.md empty -- measured on this branch, rc 1, the completion state redder than
# the half-finished one, with the monolith's deletion reserved to a human (docs/factory.md #429
# phase 1). The repair is scripts/check-decisions.py `completed_log`: a zero-entry file reads clean
# only when it is one of the two monolith paths, holds no `## ` row whose next token is id-shaped
# (`^## [DH]-\d{4}`, readable separator or not -- a preamble SECTION heading like the harness log's
# own `## Bootstrap entries` carries no id and must not un-complete a finished log), and the filed
# directories hold at least one entry (a wiped monolith beside empty directories stays red).
#
# The polarities, and the controls that keep each leg measuring the rule:
#   (a) a preamble-only pair beside filed entries reads clean;
#   (b) the same pair with the filed entries REMOVED still refuses -- leg (a) is the corroboration
#       demand working, not a gate that stopped reading;
#   (c) a preamble-only monolith with one unreadable-heading row planted refuses (the #393 class
#       cannot wear the completion crown);
#   (d) control: the same fixture with an ordinary readable entry in the monolith reads clean, so
#       the green of (a) is not the green of a gate that accepts everything.
cl_work=$work/cl007
cl_gate=$HERE/../scripts/check-decisions.py
cl_out=$cl_work/last.out

cl_say() { printf '            %s\n' "$1" >&2; }

# cl_repo <dir> -- a tree whose HARNESS log finished phase 3: both monoliths preamble-only, one
# filed entry `factory/DECISIONS/H-0001.md` whose checkpoint names the fixture's own commit.
# shellcheck disable=SC2317  # reached from the legs below
cl_repo() {
	local d=$1 sha
	rm -rf -- "$d" || return 1
	mkdir -p -- "$d/scripts" "$d/factory/DECISIONS" || return 1
	cp -- "$cl_gate" "$d/scripts/" || return 1
	git init -q -b main -- "$d" || return 1
	git -C "$d" config user.email fixture@invalid || return 1
	git -C "$d" config user.name fixture || return 1
	git -C "$d" commit -q --allow-empty -m 'fixture: a commit an entry can cite' || return 1
	sha=$(git -C "$d" rev-parse HEAD) || return 1
	printf '# Decisions\n\nBoth logs of this fixture finished the split; nothing is left in either.\n' \
		>"$d/DECISIONS.md" || return 1
	printf '# Harness decisions\n\nThe preamble is all this monolith holds now.\n' \
		>"$d/factory/DECISIONS.md" || return 1
	{
		printf '## H-0001 · Does a preamble-only monolith read as a completed log?\n\n'
		printf '%s\n' '- Question: phase 3 files every entry out; what does the gate make of what remains?'
		printf '%s\n' '- Options: refuse it | accept it while its entries live as files beside it'
		printf '%s\n' '- Chose: accept it while its entries live as files beside it'
		printf '%s\n' '- Why: the filed entry beside this fixture is the corroboration the rule demands.'
		printf '%s\n' "- Checkpoint: $sha"
	} >"$d/factory/DECISIONS/H-0001.md" || return 1
	return 0
}

# cl_gate <dir> -- run the shipped gate over the tree, verdict and all in $cl_out.
# shellcheck disable=SC2317  # reached from the legs below
cl_gate_run() {
	(cd -- "$1" && python3 scripts/check-decisions.py) >"$cl_out" 2>&1
}

# (a) the completed pair reads clean.
cl_completed() {
	cl_repo "$cl_work/a" || return 1
	cl_gate_run "$cl_work/a" || {
		cl_say 'the gate refused the completed pair; its verdict:'
		sed 's/^/              /' "$cl_out" >&2
		return 1
	}
	return 0
}
dpn_leg '007: a monolith whose entries all live as files reads clean' \
	'preamble-only pair + filed entry -> exit 0' cl_completed

# (b) the demand is the filed entries: take them away and the old refusal stands, same bytes.
cl_no_filed() {
	cl_repo "$cl_work/b" || return 1
	rm -rf -- "$cl_work/b/factory/DECISIONS" || return 1
	if cl_gate_run "$cl_work/b"; then
		cl_say 'the empty pair PASSED with no filed entry anywhere -- the corroboration demand'
		cl_say 'is not the rule the gate is applying'; return 1
	fi
	grep -qF 'no entry found' "$cl_out" || {
		cl_say 'it refused, but not with the no-entry sentence -- some OTHER rule is deciding (b):'
		sed 's/^/              /' "$cl_out" >&2
		return 1
	}
	return 0
}
dpn_leg '007: control: with no filed entries the refusal stands' \
	'the corroboration demand is what green (a) rests on' cl_no_filed

# (c) an unreadable heading row is #393's invisible record, not a completion: `parse` answers zero
# entries while a `## `-shaped row sits in the file, and that shape must stay refused.
cl_planted() {
	cl_repo "$cl_work/c" || return 1
	printf '\n## H-0002 ‣ the record behind a separator the parser does not read\n' \
		>>"$cl_work/c/factory/DECISIONS.md" || return 1
	if cl_gate_run "$cl_work/c"; then
		cl_say 'a monolith with a planted unreadable heading read CLEAN -- the completion rule'
		cl_say 'just crowned #393s invisible record'; return 1
	fi
	grep -qF 'no entry found' "$cl_out" || {
		cl_say 'it refused, but not as the no-entry shape; the plant may not be what refused:'
		sed 's/^/              /' "$cl_out" >&2
		return 1
	}
	return 0
}
dpn_leg '007: an unreadable heading cannot wear the completion crown' \
	'zero parse + a `## ` row -> the no-entry refusal, #393' cl_planted

# (d) control: the same tree with an ordinary readable entry reads clean, so (a) measures the new
# rule and not a fixture the gate accepts whatever it is handed.
cl_readable() {
	cl_repo "$cl_work/d" || return 1
	sha=$(git -C "$cl_work/d" rev-parse HEAD) || return 1
	{
		printf '\n## H-0002 · Is the ordinary shape still green?\n\n'
		printf '%s\n' '- Question: does a live monolith still read?'
		printf '%s\n' '- Options: yes | the split changed the readable shape too'
		printf '%s\n' '- Chose: yes'
		printf '%s\n' '- Why: this control is the subject of this leg.'
		printf '%s\n' "- Checkpoint: $sha"
	} >>"$cl_work/d/factory/DECISIONS.md" || return 1
	cl_gate_run "$cl_work/d" || {
		cl_say 'the ordinary shape went RED -- the gate no longer reads a live monolith:'
		sed 's/^/              /' "$cl_out" >&2
		return 1
	}
	return 0
}
dpn_leg '007: control: a live monolith still reads clean' \
	'the green of (a) is the rule, not a gate gone soft' cl_readable
