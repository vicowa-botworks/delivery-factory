# shellcheck shell=bash
# shellcheck disable=SC2016,SC2154
# 607-conflict-push-broker.sh -- the conflict arm's push rides the broker (#142, H-0513).
#
# The defect: factory_resolve_conflict pushed with raw `git push`, which cannot authenticate on
# a machine whose only door to GitHub is the broker -- measured on parental-lockout pr:567,
# 82 consecutive `CONFLICT-UNPUSHED ... could not read Username for 'https://github.com'`
# rows, every supervisor activation since 2026-12-15T03:02Z, the resolution recomputed and
# re-discarded every ~11-minute pass: merged-but-never-pushed forever. The fix routes the push
# through `abox push --repo owner/name --ref heads/<branch> --cwd <tree>` (the door
# factory/dashboard.sh publishes through, H-0493) and corroborates the effect with
# `git ls-remote` -- the broker can answer silence (#183), so an exit code is not the verdict.
#
# This leg pins the shape in text, the way leg 600 pins the dashboard's push and leg 606 pins
# the merge style: a guarantee that lives only in convention is what #142 measured. Three arms
# against the shipped tree, and three planted mutants that must turn each arm red -- a scan
# that cannot go red is a print, not a gate (leg 600's read-only pin, leg 606's mutants).
#
# Arms:
#   1. s607_scan_no_raw_push -- no executable line of factory/factory.sh pushes with raw git
#      (the defect's own shape: `git ... push`);
#   2. s607_scan_broker_door -- factory.sh calls the door (factory_broker_push), and every
#      executable `abox push` line in common.sh carries --repo, --ref and --cwd;
#   3. s607_scan_corroborated -- common.sh corroborates the push with an `ls-remote` of the
#      pushed ref (#183: the effect, not the exit, is the verdict).
#
# Comment lines are stripped before the scan (606's shape): prose naming a forbidden form is
# not the form. A trailing comment on an executable line is kept, and none of the pinned lines
# carries one.

# s607_say <text...> -- evidence for a FAIL, indented like the other legs'.
s607_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

# s607_exec_grep <file> <pattern> -- the file's executable lines matching the pattern, with
# their line numbers; comments (leading whitespace then #) contribute nothing.
s607_exec_grep() { # <file> <pattern>
	grep -nE -e "$2" "$1" 2>/dev/null | grep -vE '^[0-9]+:[[:space:]]*#' || true
}

# s607_scan_no_raw_push <root> -- arm 1: the defect's shape must be gone from factory.sh.
# shellcheck disable=SC2317  # reached from the legs below
s607_scan_no_raw_push() { # <root>
	local f hits
	f="$1/factory/factory.sh"
	hits=$(s607_exec_grep "$f" 'git .* push')
	if [ -n "$hits" ]; then
		s607_say 'factory.sh pushes with raw git -- on a broker-only machine it cannot authenticate (#142):'
		printf '%s\n' "$hits" | sed 's/^/            /' >&2
		return 1
	fi
	return 0
}

# s607_scan_broker_door <root> -- arm 2: the call site exists and the door is addressed whole.
# shellcheck disable=SC2317  # reached from the legs below
s607_scan_broker_door() { # <root>
	local root=$1 f hits bad='' line flag
	f="$root/factory/factory.sh"
	if ! s607_exec_grep "$f" 'factory_broker_push' | grep -q .; then
		s607_say 'factory.sh carries no factory_broker_push call: the conflict arm has no push door left'
		return 1
	fi
	f="$root/factory/common.sh"
	hits=$(s607_exec_grep "$f" 'abox push')
	if [ -z "$hits" ]; then
		s607_say 'common.sh carries no abox push: the door the conflict arm rides is gone'
		return 1
	fi
	while IFS= read -r line; do
		[ -n "$line" ] || continue
		for flag in --repo --ref --cwd; do
			case "$line" in
			*"$flag"*) ;;
			*) bad="${bad}${line} lacks ${flag}"$'\n' ;;
			esac
		done
	done <<<"$hits"
	if [ -n "$bad" ]; then
		s607_say 'abox push lines missing a flag the broker needs:'
		printf '%s' "$bad" | sed 's/^/            /' >&2
		return 1
	fi
	return 0
}

# s607_scan_corroborated <root> -- arm 3: the effect, not the exit, is the verdict (#183).
# shellcheck disable=SC2317  # reached from the legs below
s607_scan_corroborated() { # <root>
	local hits
	hits=$(s607_exec_grep "$1/factory/common.sh" 'ls-remote.*refs/heads/')
	if [ -z "$hits" ]; then
		s607_say 'common.sh never reads the pushed ref back -- an uncorroborated push is the #183 silence'
		return 1
	fi
	return 0
}

# s607_shipped_no_raw_push -- arm 1 against the tree being verified.
# shellcheck disable=SC2317  # reached through dpn_leg below
s607_shipped_no_raw_push() {
	s607_scan_no_raw_push "$(cd -- "$HERE/.." && pwd)"
}

# s607_shipped_broker_door -- arm 2 against the tree being verified.
# shellcheck disable=SC2317  # reached through dpn_leg below
s607_shipped_broker_door() {
	s607_scan_broker_door "$(cd -- "$HERE/.." && pwd)"
}

# s607_shipped_corroborated -- arm 3 against the tree being verified.
# shellcheck disable=SC2317  # reached through dpn_leg below
s607_shipped_corroborated() {
	s607_scan_corroborated "$(cd -- "$HERE/.." && pwd)"
}

# s607_mutants_bite -- three planted mutants, one per arm, each in its own fixture copy under
# the suite's $work. dpn_mut's rule applies: an anchor that does not land exactly once, or a
# mutant that does not parse, fails the control loudly instead of measuring nothing.
# shellcheck disable=SC2317  # reached through dpn_leg below
s607_mutants_bite() {
	local fx="$work/607" src
	rm -rf -- "$fx" || return 1
	mkdir -p -- "$fx/factory" || return 1
	src=$(cd -- "$HERE/.." && pwd) || return 1

	# Mutant A: the raw push is back -- arm 1 must go red.
	cp -- "$src/factory/common.sh" "$fx/factory/common.sh" || return 1
	dpn_mut "$src/factory/factory.sh" 'factory_broker_push "$tree" "$branch" "$push_repo"' \
		$'\t\ttimeout --signal=TERM --kill-after=5 "$FACTORY_PUSH_TIMEOUT" git -C "$tree" push origin "HEAD:refs/heads/$branch" 2>"$push_err" || push_rc=$?' \
		"$fx/factory/factory.sh" || return 1
	if s607_scan_no_raw_push "$fx"; then
		s607_say 'mutant A (raw push restored) passed arm 1 -- the scan cannot bite'
		return 1
	fi

	# Mutant B: the broker door loses --cwd -- arm 2 must go red.
	cp -- "$src/factory/factory.sh" "$fx/factory/factory.sh" || return 1
	dpn_mut "$src/factory/common.sh" 'abox push --repo "$repo" --ref "heads/$branch" --cwd "$tree"' \
		$'\ttimeout --signal=TERM --kill-after=5 "$FACTORY_PUSH_TIMEOUT" abox push --repo "$repo" --ref "heads/$branch" 2>/dev/null || return $?' \
		"$fx/factory/common.sh" || return 1
	if s607_scan_broker_door "$fx"; then
		s607_say 'mutant B (--cwd stripped) passed arm 2 -- the scan cannot bite'
		return 1
	fi

	# Mutant C: the read-back is gone -- arm 3 must go red.
	dpn_mut "$src/factory/common.sh" 'ls-remote origin "refs/heads/$branch"' \
		$'\ttrue' "$fx/factory/common.sh" || return 1
	if s607_scan_corroborated "$fx"; then
		s607_say 'mutant C (read-back stripped) passed arm 3 -- the scan cannot bite'
		return 1
	fi
	rm -rf -- "$fx" || return 1
	return 0
}

dpn_leg '607: no raw git push in factory.sh' \
	'no executable line of factory.sh pushes with raw git -- the #142 defect shape' \
	s607_shipped_no_raw_push

dpn_leg '607: the push door is the broker' \
	'factory.sh calls the door and every abox push line carries --repo --ref --cwd' \
	s607_shipped_broker_door

dpn_leg '607: the push is corroborated' \
	'the door reads the pushed ref back before it can answer 0 (#183)' \
	s607_shipped_corroborated

dpn_leg '607: the mutants bite' \
	'a raw push, a stripped door and a missing read-back each turn an arm red' \
	s607_mutants_bite