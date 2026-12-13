# shellcheck shell=bash
# shellcheck disable=SC2016,SC2154
# 606-merge-commit-only.sh -- only merge commits land here (#131, H-0508).
#
# The ruling (issue #131, and the comment it carries from #130, 12 Dec): only merge commits are
# allowed -- no squash and no rebase merges, locally or on GitHub. GitHub enforces its half as a
# repo restriction (allow_squash_merge=false, allow_rebase_merge=false); the anonymous REST API
# filters those fields out of its answers, so this box cannot re-read them -- measured 12 Dec, the
# same read on git/git answers only allow_forking. The local half was convention only until this
# leg: the two pull-request merge call sites asked --merge and nothing in the tree refused any
# other spelling. The gh shim on this box forwards --squash and --rebase to the broker whenever
# they are spelled (measured on ~/.local/bin/gh, 12 Dec: the translation demands an explicit
# style and passes whichever of the three it is given), so a future edit renaming a style flag
# would reach GitHub unopposed by anything in this tree except the repo setting.
#
# Measured before this leg shipped (12 Dec, origin/main 255148913): 2625 commits, 814 of them
# merge commits, zero single-parent commits with a pull-request-landing subject; zero executable
# lines in the scan set carry --squash, --rebase or --style. The history is clean and the leg
# pins it, because a guarantee that lives only in convention is what #130 measured: the ruling
# existed as a comment while the damage it names had already been done.
#
# The scan set is the surface that can touch real history: factory/*.sh (the top level --
# factory.sh, common.sh, harness-ff.sh, selftest.sh, install.sh and the rest), scripts/*.sh,
# scripts/*.py and the Makefile. Comment lines (leading whitespace then #) are stripped; a
# TRAILING comment on an executable line is not, so a fixture that must mention a forbidden flag
# in prose gives it its own comment line. factory/selftest.d/ is out of the set on purpose: the
# legs there carry the forbidden shapes as scan literals and as scratch-tree fixtures that never
# merge into real history -- this file is the first reason. scripts/check-denies.py is in the set
# and clean: its deny-table fixtures spell the invocation shape but carry no style flag, which is
# why arm 2 keys on the invocation wrapper rather than on prose-adjacent mentions.
#
# Arms, and what each one catches:
#   1. sw606_scan_forbidden -- no executable line may carry --squash or --rebase (the gh form and
#      the local `git merge --squash` form), and no executable line may carry --style whose line
#      does not carry the word merge (the broker verb's flag form, including a dangling --style
#      with no value at all);
#   2. sw606_scan_style -- every `run_action gh pr merge` call in factory/*.sh must spell --merge.
#      Keyed on the wrapper because that is the shape every real call takes (the direct-merge and
#      auto-enqueue arms of factory/factory.sh): a style-less call is refused by the shim anyway
#      ("pr merge needs an explicit style"), and arm 1 already forbids the wrong style everywhere
#      -- this arm pins the harness's own sites to ASK for the merge style rather than leave it to
#      a default.
#
# Two planted mutants witness the bite (dpn_mut's rule: a control that plants nothing prints its
# loudest sentence about nothing). The fixture tree is a copy under the suite's own $work: the
# direct-merge call flipped to --squash must turn BOTH sweeps red, and the same call stripped of
# its style flag must turn arm 2 red while arm 1 stays silent.
#
# The trunk repair is exempt by design and needs no exemption: harness-ff.sh merges --ff-only, a
# fast-forward mints no commit and rewrites nothing -- the #130 hazard is history being REPLACED,
# and a fast-forward cannot do that. Conflict resolution merges plain (`git merge --no-edit`),
# which is a merge commit or a fast-forward, never a squash.

# sw606_say <text...> -- evidence for a FAIL, indented like the other legs'.
sw606_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

# sw606_files <root> -- the scan set, one path per line; a glob that matches nothing contributes
# nothing, so the set is the same on a fresh clone as here. Byte order within each glob, globs in
# the order below.
sw606_files() { # <root>
	local f
	for f in "$1"/factory/*.sh "$1"/scripts/*.sh "$1"/scripts/*.py "$1"/Makefile; do
		if [ -f "$f" ]; then printf '%s\n' "$f"; fi
	done
	return 0
}

# sw606_scan_forbidden <root> -> 0 when no executable line carries a merge style that is not merge.
# shellcheck disable=SC2317  # reached from the legs below
sw606_scan_forbidden() { # <root>
	local root=$1 f hits all=''
	while IFS= read -r f; do
		# 1a: the style flags themselves. `-e` ends grep's options: the patterns begin with a dash.
		hits=$(grep -nE -e '--squash|--rebase' "$f" 2>/dev/null |
			grep -vE '^[0-9]+:[[:space:]]*#' || true)
		if [ -n "$hits" ]; then
			all="${all}$(printf '%s\n' "$hits" | sed "s|^|${f}: |")"$'\n'
		fi
		# 1b: the broker verb's flag form. A --style whose line does not carry the word merge is a
		# style that is not merge -- or a dangling flag with no value at all.
		hits=$(grep -n -e '--style' "$f" 2>/dev/null |
			grep -vE '^[0-9]+:[[:space:]]*#' | grep -v -e 'merge' || true)
		if [ -n "$hits" ]; then
			all="${all}$(printf '%s\n' "$hits" | sed "s|^|${f}: |")"$'\n'
		fi
	done < <(sw606_files "$root")
	if [ -n "$all" ]; then
		sw606_say 'executable lines carrying a merge style that is not merge:'
		printf '%s' "$all" | sed 's/^/            /' >&2
		return 1
	fi
	return 0
}

# sw606_scan_style <root> -> 0 when every pull-request merge call in factory/*.sh asks --merge.
# shellcheck disable=SC2317  # reached from the legs below
sw606_scan_style() { # <root>
	local root=$1 f hits all=''
	for f in "$1"/factory/*.sh; do
		if [ ! -f "$f" ]; then continue; fi
		hits=$(grep -n -e 'run_action gh pr merge' "$f" 2>/dev/null |
			grep -vE '^[0-9]+:[[:space:]]*#' | grep -v -e '--merge' || true)
		if [ -n "$hits" ]; then
			all="${all}$(printf '%s\n' "$hits" | sed "s|^|${f}: |")"$'\n'
		fi
	done
	if [ -n "$all" ]; then
		sw606_say 'pull-request merge call sites that do not spell --merge:'
		printf '%s' "$all" | sed 's/^/            /' >&2
		return 1
	fi
	return 0
}

# sw606_scan_set_is_real -- the precondition the sweeps cannot state about themselves: a scan over
# nothing passes vacuously, so the set must name the files whose bytes carry the guarantee.
# shellcheck disable=SC2317  # reached from the leg below
sw606_scan_set_is_real() {
	local root n f
	root=$(cd -- "$HERE/.." && pwd) || return 1
	n=$(sw606_files "$root" | wc -l)
	if [ "$n" -lt 15 ]; then
		sw606_say "the scan set holds $n file(s), under the 15 this tree measured -- a scan over nothing passes vacuously"
		return 1
	fi
	for f in "$root/factory/factory.sh" "$root/factory/harness-ff.sh" "$root/Makefile"; do
		if [ ! -f "$f" ]; then
			sw606_say "the scan set is missing $f -- the root is not the shipped tree"
			return 1
		fi
	done
	return 0
}

# sw606_shipped_forbidden -- arm 1 against the tree being verified.
# shellcheck disable=SC2317  # reached from the leg below
sw606_shipped_forbidden() {
	sw606_scan_forbidden "$(cd -- "$HERE/.." && pwd)"
}

# sw606_shipped_style -- arm 2 against the tree being verified.
# shellcheck disable=SC2317  # reached from the leg below
sw606_shipped_style() {
	sw606_scan_style "$(cd -- "$HERE/.." && pwd)"
}

# sw606_mutants_bite -- the control. Two copies of the shipped factory.sh under $work, each with
# one call-site edit planted by dpn_mut (exactly one hit, the copy parses, the copy differs -- a
# mutant planted nowhere is a control that prints its loudest sentence about nothing), and the
# sweeps' verdicts on them: flipped to --squash both arms must fire, stripped of style arm 2 must
# fire and arm 1 must stay silent. A sweep that cannot turn red on a planted mutant is a printout,
# and this leg would be one.
# shellcheck disable=SC2317  # reached from the leg below
sw606_mutants_bite() {
	local fx anchor
	if [ -z "${work:-}" ]; then
		sw606_say 'the suite did not supply $work, so there is no scratch to plant a mutant in'
		return 1
	fi
	fx=$work/m606
	anchor='run_action gh pr merge "$pr" --merge --delete-branch'
	rm -rf -- "$fx" || return 1
	mkdir -p "$fx/factory" || return 1
	# Mutant A: the direct-merge call asks for squash instead of merge.
	dpn_mut "$HERE/factory.sh" "$anchor" \
		$'\trun_action gh pr merge "$pr" --squash --delete-branch 2>"$gh_err" || merge_rc=$?' \
		"$fx/factory/factory.sh" || return 1
	if sw606_scan_forbidden "$fx"; then
		sw606_say 'mutant A (the call site flipped to --squash) passed the forbidden-style sweep -- arm 1 cannot bite'
		return 1
	fi
	if sw606_scan_style "$fx"; then
		sw606_say 'mutant A passed the style sweep -- arm 2 cannot bite'
		return 1
	fi
	# Mutant B: the same call stripped of its style flag. Arm 1 has nothing to forbid here and must
	# stay silent; arm 2 must catch the site that asks for no style at all.
	dpn_mut "$HERE/factory.sh" "$anchor" \
		$'\trun_action gh pr merge "$pr" --delete-branch 2>"$gh_err" || merge_rc=$?' \
		"$fx/factory/factory.sh" || return 1
	if ! sw606_scan_forbidden "$fx"; then
		sw606_say 'mutant B (style stripped) tripped the forbidden-style sweep -- arm 1 over-reaches onto a clean tree'
		return 1
	fi
	if sw606_scan_style "$fx"; then
		sw606_say 'mutant B (style stripped) passed the style sweep -- arm 2 cannot bite'
		return 1
	fi
	rm -rf -- "$fx" || return 1
	return 0
}

dpn_leg '606: the scan set is the shipped tree' \
	'the sweeps read factory.sh, harness-ff.sh and the Makefile, not an empty directory' \
	sw606_scan_set_is_real

dpn_leg '606: no style that is not merge' \
	'no executable line may spell --squash, --rebase, or a --style that is not merge' \
	sw606_shipped_forbidden

dpn_leg '606: every merge call asks --merge' \
	'every run_action pull-request merge call in factory/*.sh spells --merge' \
	sw606_shipped_style

dpn_leg '606: the sweeps bite planted mutants' \
	'a call site flipped to --squash and one stripped of style both turn the sweeps red' \
	sw606_mutants_bite