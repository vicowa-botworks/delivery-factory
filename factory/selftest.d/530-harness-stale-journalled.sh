# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 530-harness-stale-journalled.sh -- the escalated harness streak is journalled, not only verdicted.
#
# The defect (H-0418, measured 29 Nov on the box that runs the timer): `factory_verdict` has printed
# `HARNESS-STALE` since #3/H-0408, but only from `factory.sh --status`, a verb nothing in the loop or
# the systemd unit calls. The pass journals its `SUPERVISOR-FF-REFUSED not-this-pass` line and stops,
# so the streak -- the one number that says a person owes the harness checkout a pull -- reached 119
# (`factory/ledger/supervisor.harness-streak`, reason `harness-behind=40`) while `grep -c HARNESS-STALE
# factory/log/supervisor.log` answered 0 at that reading and again at the next, and the same journal
# carried 374 refusals. Cost, same day:
# parental-lockout #527 was parked by `8febcf5`, merged 21:52:43Z, and the next `checks_failing` tick
# at it started 108 s later off the very tree this arm refuses.
#
# What the legs pin, and the polarities:
#   (a) at the threshold: a behind-and-clean harness tree named by a planted unit, refused by the
#       #489 ownership gate, whose ledger streak sits one below `FACTORY_STALE_ESCALATE`, comes back
#       with a `HARNESS-STALE` line carrying `streak=3/3` and the pull command for that tree, beside
#       the refusal. Run against the pre-H-0418 arm this leg is RED: the refusal prints and nothing
#       else does, which is the silence #418 files;
#   (b) below the threshold: the same tree, streak 0, keeps its refusal and prints NO `HARNESS-STALE`
#       -- an escalation that fires on the first sighting is a second name for the refusal line, and
#       the threshold is what makes the word mean "a person is owed this";
#   (c) cleared: a harness tree current at its trunk clears the streak and prints nothing, so the
#       escalation cannot be armed by a stale ledger after somebody does the pull.
#
# Every fixture value is set in the subshell's own `env` list, never inherited: #18 measured a leg
# that let the ambient `FACTORY_HARNESS` through and reported the host instead of the code under test.
it530_work=$work/inst530
it530_harness=$it530_work/harness
it530_units=$it530_work/units
mkdir -p "$it530_work" "$it530_units" "$it530_work/target"
it530_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

# it530_plant <current|behind> -- a harness tree with a trunk commit it may or may not have, plus the
# unit file whose `ExecStart` is what `factory_installed_tree` reads. `behind` resets the tree to the
# first commit after pushing both, so the tree is clean and a pure descendant: every position
# condition for a fast-forward holds and only the ownership gate stands in the way, which is the
# exact shape the live refusal is.
it530_plant() {
	local state=$1 first
	rm -rf "$it530_harness" "$it530_work/origin.git" "$it530_work/ledger" "$it530_work/log" "$it530_work/dir"
	# Every repository here carries its own identity, the bare origin included: leg 000's scan
	# (`pos_unconfigured_repos`) cannot tell a repo that will never commit from one that will, so a
	# `git init` with no `user.email` inside the three lines after it reddens the suite (H-0059). The
	# shape is 489-installed-tree-containment's, the nearest sibling in the same fixture family.
	git init -q --bare "$it530_work/origin.git" || return 1
	git --git-dir="$it530_work/origin.git" config user.email fixture@invalid || return 1
	git --git-dir="$it530_work/origin.git" config user.name fixture || return 1
	git init -q "$it530_harness" || return 1
	git -C "$it530_harness" config user.email fixture@invalid || return 1
	git -C "$it530_harness" config user.name fixture || return 1
	git -C "$it530_harness" checkout -qb main
	cp -R "$HERE" "$it530_harness/factory" || return 1
	printf 'one\n' >"$it530_harness/tracked.txt"
	git -C "$it530_harness" add -A
	git -C "$it530_harness" commit -qm 'fixture: the trunk the installed tree starts on' || return 1
	git -C "$it530_harness" remote add origin "$it530_work/origin.git"
	git -C "$it530_harness" push -q origin main || return 1
	first=$(git -C "$it530_harness" rev-parse HEAD)
	printf 'two\n' >"$it530_harness/tracked.txt"
	git -C "$it530_harness" commit -qam 'fixture: a trunk commit the installed tree lacks' || return 1
	git -C "$it530_harness" push -q origin main || return 1
	if [ "$state" = "behind" ]; then
		git -C "$it530_harness" reset -q --hard "$first" || return 1
	fi
	printf '[Unit]\nDescription=plock fixture unit\n[Service]\nExecStart=%s/factory/factory.sh\n' \
		"$it530_harness" >"$it530_units/probe-harness.service"
}

# it530_repair <streak> [KEY=VAL ...] -- one activation's `factory_supervisor_repair` output, in a
# subshell that owns its whole environment.
it530_repair() {
	local streak=$1
	shift
	env PATH="$PATH" HOME="$it530_work/home" \
		FACTORY_DIR="$it530_work/dir" FACTORY_LOG="$it530_work/log" \
		FACTORY_LEDGER="$it530_work/ledger" FACTORY_ROOT="$it530_work/target" \
		FACTORY_HARNESS="$it530_harness" FACTORY_BASE=main FACTORY_TREES="$it530_work/trees" \
		DRY_RUN=0 GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null "$@" \
		bash -c "source '$it530_harness/factory/common.sh'; \
			factory_ledger_set supervisor harness-streak '$streak'; \
			factory_supervisor_repair '$it530_units/probe-harness.service'" 2>&1
}

it530_escalates() {
	it530_plant behind || { it530_say 'precondition: the behind-and-clean harness tree cannot be planted.'; return 1; }
	local out
	out=$(it530_repair 2)
	printf '%s\n' "$out" | grep -qF 'SUPERVISOR-FF-REFUSED not-this-pass' || {
		it530_say 'precondition: the ownership gate did not refuse, so the arm below was never reached.'
		printf '%s\n' "$out" | it530_say
		return 1
	}
	printf '%s\n' "$out" | grep -qF 'HARNESS-STALE streak=3/3' || {
		it530_say "the streak reached the threshold against a tree 1 commit behind and no"
		it530_say 'HARNESS-STALE line was printed -- the escalation stayed inside `--status`,'
		it530_say 'which is the silence H-0418 files. The pass said only:'
		printf '%s\n' "$out" | it530_say
		return 1
	}
	printf '%s\n' "$out" | grep -qF -- "pull --ff-only; until then every tick runs the code in that tree" || {
		it530_say 'the line printed but does not name the owed repair (a pull by hand, under the'
		it530_say 'claim protocol) -- an escalation nobody can act on is a log line, not an ask.'
		printf '%s\n' "$out" | it530_say
		return 1
	}
	printf '%s\n' "$out" | grep -qF "harness=$it530_harness" || {
		it530_say 'the line names a tree that is not the fixture harness.'
		printf '%s\n' "$out" | it530_say
		return 1
	}
	return 0
}
claim_leg 'the escalated harness streak is journalled' it530_escalates

it530_quiet_below() {
	it530_plant behind || { it530_say 'precondition: the behind-and-clean harness tree cannot be planted.'; return 1; }
	local out
	out=$(it530_repair 0)
	printf '%s\n' "$out" | grep -qF 'SUPERVISOR-FF-REFUSED not-this-pass' || {
		it530_say 'precondition: the refusal did not print, so silence below would prove nothing.'
		return 1
	}
	if printf '%s\n' "$out" | grep -qF 'HARNESS-STALE'; then
		it530_say 'the escalation fired on the FIRST behind activation, before the threshold:'
		printf '%s\n' "$out" | grep -F 'HARNESS-STALE' | it530_say
		return 1
	fi
	return 0
}
claim_leg 'the streak stays quiet under the threshold' it530_quiet_below

it530_clears_when_current() {
	it530_plant current || { it530_say 'precondition: the current harness tree cannot be planted.'; return 1; }
	local out
	out=$(it530_repair 5)
	if printf '%s\n' "$out" | grep -qF 'HARNESS-STALE'; then
		it530_say 'a harness tree CURRENT at its trunk still escalated -- the pull happened and the'
		it530_say 'arm stayed armed, which is the stuck arm #3 refuses:'
		printf '%s\n' "$out" | grep -F 'HARNESS-STALE' | it530_say
		return 1
	fi
	[ "$(cat "$it530_work/ledger/supervisor.harness-streak" 2>/dev/null)" = "0" ] || {
		it530_say 'the current tree did not clear `supervisor.harness-streak` (it reads'
		it530_say "$(cat "$it530_work/ledger/supervisor.harness-streak" 2>/dev/null || echo nothing)),"
		it530_say 'so the next behind activation would escalate from an old number.'
		return 1
	}
	return 0
}
claim_leg 'a current harness tree disarms the escalation' it530_clears_when_current
