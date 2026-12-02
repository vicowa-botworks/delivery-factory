# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 008-retired-monolith.sh -- a monolith path a human deleted reads as RETIRED, not unreadable (H-0414).
#
# #429 phase 1 reserved deleting a monolith to a human, and phase 3 ended with both files as bare
# preambles; the human act landed here. But the shipped gate read the two LOG_REL paths unconditionally
# and `read()` refuses an absent file ("a run that reads nothing must not report that as clean"), so
# deleting the preambles reddened `make verify` at the first Makefile step -- the completion was
# shippable only while its leftovers were kept. The repair in scripts/check-decisions.py: the default
# union skips an absent LOG_REL path ONLY while the union holds filed entries -- corroboration, in
# H-0412's shape, because the pre-existing `decisions_absent_dir_is_no_error` leg pins the other
# half: a `git rm` of a monolith from a tree where every entry still lives in monoliths must stay as
# loud as an unread log, and filed entries are the fact that tells the two trees apart. An explicit
# `--log` never skips; the tally stops counting retired paths as logs.
#
# The polarities, and the controls that keep each leg measuring the rule:
#   (a) a tree with both monoliths deleted and one filed entry reads clean and SAYS the retirement;
#   (b) monoliths gone AND filed entries gone refuses with the new empty-union sentence -- green (a)
#       rests on the filed entries, not on a gate that stopped asking;
#   (c) an explicit `--log` of a deleted monolith still refuses: the retirement is the default
#       union's semantics, not a licence to aim a reader at a name that is gone;
#   (d) control: with the monoliths gone, a broken filed entry is still refused -- the gate is not
#       soft because there is less to read;
#   (e) the tally counts logs that exist: (a) prints "across 1 log(s)", not 3.
cl_work=$work/cl008
cl_gate=$HERE/../scripts/check-decisions.py
cl_out=$cl_work/last.out

cl_say() { printf '            %s\n' "$1" >&2; }

# cl_repo <dir> -- a tree whose human retired both monoliths: neither LOG_REL file exists, and one
# filed entry `factory/DECISIONS/H-0001.md` names the fixture's own commit as checkpoint.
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
	{
		printf '## H-0001 · Does a deleted monolith read as retired?\n\n'
		printf '%s\n' '- Question: the human took the preamble files out; what reads the union now?'
		printf '%s\n' '- Options: refuse the absent path | skip it while entries are filed'
		printf '%s\n' '- Chose: skip it while entries are filed'
		printf '%s\n' '- Why: the filed entry beside this fixture is the record the rule rests on.'
		printf '%s\n' "- Checkpoint: $sha"
	} >"$d/factory/DECISIONS/H-0001.md" || return 1
	return 0
}

# cl_gate_run <dir> -- the shipped gate over the tree, verdict and all in $cl_out.
# shellcheck disable=SC2317  # reached from the legs below
cl_gate_run() {
	(cd -- "$1" && python3 scripts/check-decisions.py) >"$cl_out" 2>&1
}

# (a) both monoliths absent, one filed entry: clean, and the retirement is said out loud.
cl_retired_clean() {
	cl_repo "$cl_work/a" || return 1
	cl_gate_run "$cl_work/a" || {
		cl_say 'the gate refused the retired pair beside a filed entry; its verdict:'
		sed 's/^/              /' "$cl_out" >&2
		return 1
	}
	grep -qF 'out of the tree' "$cl_out" || {
		cl_say 'it passed but never named the retirement -- the skip is silent again:'
		sed 's/^/              /' "$cl_out" >&2
		return 1
	}
	return 0
}
dpn_leg '008: a deleted monolith reads retired, and says so' \
	'no LOG_REL files + filed entry -> exit 0 with the retirement line' cl_retired_clean

# (e) the log count counts logs that exist: one filed entry across one log, not across three paths.
cl_count() {
	cl_repo "$cl_work/e" || return 1
	cl_gate_run "$cl_work/e" || return 1
	grep -qF '1 entries across 1 log(s)' "$cl_out" || {
		cl_say 'the tally still counts the retired paths -- expected "across 1 log(s)", got:'
		grep -F 'across' "$cl_out" | sed 's/^/              /' >&2
		return 1
	}
	return 0
}
dpn_leg '008: the tally stops counting retired paths as logs' \
	'"1 entries across 1 log(s)", not 3' cl_count

# (b) monoliths gone AND nothing filed: with no corroboration the skip is OFF, so the very first
# monolith path falls to `read`'s fail-closed sentence -- the same one the pre-existing
# `decisions_absent_dir_is_no_error` leg pins. Green (a) rests on the filed entries.
cl_wiped() {
	cl_repo "$cl_work/b" || return 1
	rm -rf -- "$cl_work/b/factory/DECISIONS" || return 1
	if cl_gate_run "$cl_work/b"; then
		cl_say 'the empty tree PASSED with no entry anywhere -- a wiped record reported clean'; return 1
	fi
	grep -qF 'cannot be read' "$cl_out" || {
		cl_say 'it refused, but not with the unreadable sentence -- some OTHER rule decided (b):'
		sed 's/^/              /' "$cl_out" >&2
		return 1
	}
	return 0
}
dpn_leg '008: retired monoliths beside no filed entries stay refused' \
	'no corroboration -> read() refuses the first monolith path' cl_wiped

# (c) `--log` of a deleted monolith is still an unreadable input: retirement is union semantics,
# not a licence to aim a reader at a name the tree no longer holds.
cl_explicit() {
	cl_repo "$cl_work/c" || return 1
	if (cd -- "$cl_work/c" && python3 scripts/check-decisions.py --log DECISIONS.md) \
		>"$cl_out" 2>&1; then
		cl_say '--log DECISIONS.md PASSED against a deleted file -- an explicit reader must not'; return 1
	fi
	grep -qF 'cannot be read' "$cl_out" || {
		cl_say 'it refused, but not with the unreadable sentence (c):'
		sed 's/^/              /' "$cl_out" >&2
		return 1
	}
	return 0
}
dpn_leg '008: control: --log of a deleted monolith still refuses' \
	'the retirement is the default union, not any reader' cl_explicit

# (d) control: the gate is not soft with less to read -- a broken filed entry is still refused.
cl_broken() {
	cl_repo "$cl_work/d" || return 1
	printf '%s\n' '- Chose: something that was never an option' >>"$cl_work/d/factory/DECISIONS/H-0001.md" || return 1
	if cl_gate_run "$cl_work/d"; then
		cl_say 'a filed entry choosing an unrecorded option PASSED -- the retired skip widened'
		cl_say 'past the paths into the rules'; return 1
	fi
	grep -qF 'not among the recorded options' "$cl_out" || {
		cl_say 'it refused, but not on the planted defect (d):'
		sed 's/^/              /' "$cl_out" >&2
		return 1
	}
	return 0
}
dpn_leg '008: control: with monoliths gone a broken entry is still refused' \
	'the green of (a) is the rule, not a gate gone soft' cl_broken
