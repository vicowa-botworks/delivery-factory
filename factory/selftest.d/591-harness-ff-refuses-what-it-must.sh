# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 591-harness-ff-refuses-what-it-must.sh -- the fenced repair declines every tree it may not move.
#
# Issue #21 asked for a repair that runs where the pass may not -- after the main process, with the run
# lock free and an H-0340 claim minted. Every one of those preconditions is a refusal the other way, and
# the refusals are the safety: the hook is new code running on a box where a person may be mid-merge, a
# supervisor may be mid-dispatch, and the tree may be somebody's debugging ground. A repair that merges
# anyway is worse than the drift it closes, because the drift is only stale while the merge is wrong.
#
# The arms, and why each is a claim rather than a comment:
#   (a) `dirty=n` -- #249's quarantine owns a tree with uncommitted work, and the pass says the same
#       word about its own target tree; a repair that invents a second policy for the same condition is
#       a policy nobody can read off either;
#   (b) `diverged ahead=n` -- a fast-forward does not exist on a fork, and the tree the timer execs is
#       not a place to resolve one;
#   (c) `lock-held` -- `$FACTORY_RUN/lock` is the designed safe instant (AGENTS.md), and a person's
#       manual `factory.sh` holds it exactly while a dispatch is in flight. The holder here is a real
#       `flock`, backgrounded, the way `locksk_hold` does it in this file: a plant that only LOOKS held
#       proves nothing about the syscall;
#   (d) `claim-held` -- the H-0340 protocol is the precondition of EVERY writer into a harness tree, so
#       the hook asks before it writes and refuses when the answer is held, naming the writer through
#       the `TREE-HELD` line its helper journals;
#   (e) `halted` -- a halt freezes the queue on purpose and the tree a person is debugging with is part
#       of what they froze. This arm matters more than it looks: exit 8 is in the unit's
#       `SuccessExitStatus=`, so the post-exec DOES fire on a halted activation;
#   (f) `not-this-tree` -- #489's containment, stated about the hook. `$FACTORY_HARNESS` is an
#       environment variable and environment variables are inherited by things that are not systemd: a
#       terminal that exports another checkout's `$FACTORY_HARNESS` and runs this script from the real
#       one must be refused, not obeyed, because the tree the script can prove it was started in is the
#       only tree it has any business moving.
#
# Nothing here lets the ambient `FACTORY_*` through. The box that writes this file exports the live
# supervisor's `FACTORY_RUN` to its children, and a leg that inherits it reads a lock the fixture does
# not hold -- measured on the first run of its sibling leg 590.
it591_work=$work/ff591
it591_harness=$it591_work/harness
mkdir -p "$it591_work" "$it591_work/target"
it591_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }
it591_holder=''

# it591_plant -- a harness tree ONE commit behind its trunk, clean: every position condition for a
# fast-forward holds, so each refusal below is the arm being tested and not the tree being unreadable.
it591_plant() {
	rm -rf "$it591_harness" "$it591_work/origin.git" "$it591_work/ledger" "$it591_work/log" \
		"$it591_work/dir" "$it591_work/run"
	# The state box exists BEFORE the first run, because the arms that fire before `factory_paths`
	# journal with a plain append (`ff_note`): pointed at a directory that is not there, the refusal
	# falls back to stderr and the leg reports an empty journal -- a fixture that cannot be read looks
	# exactly like a component that says nothing, which is the sentence this leg exists to refuse.
	mkdir -p "$it591_work/log" "$it591_work/ledger" "$it591_work/run" "$it591_work/dir" || return 1
	git init -q --bare "$it591_work/origin.git" || return 1
	git --git-dir="$it591_work/origin.git" config user.email fixture@invalid || return 1
	git --git-dir="$it591_work/origin.git" config user.name fixture || return 1
	git init -q "$it591_harness" || return 1
	git -C "$it591_harness" config user.email fixture@invalid || return 1
	git -C "$it591_harness" config user.name fixture || return 1
	git -C "$it591_harness" checkout -qb main
	cp -R "$HERE" "$it591_harness/factory" || return 1
	printf 'one\n' >"$it591_harness/tracked.txt"
	git -C "$it591_harness" add -A
	git -C "$it591_harness" commit -qm 'fixture: the trunk the installed tree starts on' || return 1
	git -C "$it591_harness" remote add origin "$it591_work/origin.git"
	git -C "$it591_harness" push -q origin main || return 1
	printf 'two\n' >"$it591_harness/tracked.txt"
	git -C "$it591_harness" commit -qam 'fixture: a trunk commit the installed tree lacks' || return 1
	git -C "$it591_harness" push -q origin main || return 1
	git -C "$it591_harness" reset -q --hard HEAD~1 || return 1
	[ "$(it591_head)" != "$(git -C "$it591_harness" rev-parse --short origin/main)" ]
}

it591_head() { git -C "$it591_harness" rev-parse --short HEAD 2>/dev/null; }
it591_journal() { cat "$it591_work/log/supervisor.log" 2>/dev/null; }

# it591_run <script> [args...] -- one repair of the fixture tree, from the named copy of the script.
it591_run() {
	local -a envkv=()
	while [ "$#" -gt 0 ] && [ "${1%=*}" != "$1" ]; do
		envkv+=("$1")
		shift
	done
	local script=$1
	shift
	env PATH="$PATH" HOME="$it591_work/home" \
		FACTORY_DIR="$it591_work/dir" FACTORY_LOG="$it591_work/log" \
		FACTORY_LEDGER="$it591_work/ledger" FACTORY_RUN="$it591_work/run" \
		FACTORY_ROOT="$it591_work/target" \
		FACTORY_HARNESS="$it591_harness" FACTORY_BASE=main FACTORY_TREES="$it591_work/trees" \
		FACTORY_HALT="$it591_work/dir/HALT" \
		GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null "${envkv[@]+"${envkv[@]}"}" \
		bash "$script" "$@" 2>&1
}
it591_self() { it591_run "$it591_harness/factory/harness-ff.sh"; }

# it591_refused <token> <label> -- the arm every claim below runs: the tree was planted behind, the
# repair ran, and the outcome must be a named refusal of THIS condition with HEAD exactly where it was.
# The "unmoved" half is not decoration: a refusal that journalled and merged is the worst shape this
# component can have, because the journal is the only thing a reader trusts.
it591_refused() {
	local token=$1 head_before=$2 line
	line=$(it591_journal | grep -F "HARNESS-FF-REFUSED $token" | tail -1)
	[ -n "$line" ] || {
		it591_say "no \`HARNESS-FF-REFUSED $token\` line reached the journal. The tree was one commit"
		it591_say 'behind and every other condition held, so a repair that neither moved it nor said'
		it591_say "why is the silence #21 was filed against. The journal read:"
		it591_journal | it591_say
		return 1
	}
	[ "$(it591_head)" = "$head_before" ] || {
		it591_say "it journalled \`$token\` and moved HEAD anyway ($head_before -> $(it591_head))."
		it591_say 'A refusal must be a refusal. The line was:'
		printf '            %s\n' "$line"
		return 1
	}
	return 0
}

it591_dirty_is_refused() {
	it591_plant || { it591_say 'precondition: the behind tree cannot be planted.'; return 1; }
	printf 'uncommitted\n' >>"$it591_harness/tracked.txt"
	local before
	before=$(it591_head)
	it591_self >/dev/null || true
	it591_refused 'dirty=' "$before"
}
claim_leg 'a dirty harness tree is refused' it591_dirty_is_refused

it591_ahead_is_refused() {
	it591_plant || { it591_say 'precondition: the behind tree cannot be planted.'; return 1; }
	printf 'fork\n' >"$it591_harness/forked.txt"
	git -C "$it591_harness" add -A
	git -C "$it591_harness" commit -qm 'fixture: a commit the trunk does not have' || return 1
	local before
	before=$(it591_head)
	it591_self >/dev/null || true
	it591_refused 'diverged ahead=1' "$before"
}
claim_leg 'a fork has no fast-forward, so none is tried' it591_ahead_is_refused

it591_lock_is_refused() {
	it591_plant || { it591_say 'precondition: the behind tree cannot be planted.'; return 1; }
	# A real flock, held by a background process that execs `sleep` so its name is stable while the
	# repair asks. The margin is an event, not a nap: the holder writes its marker only AFTER
	# `flock -n` returns, so the file appearing is proof the descriptor is locked -- the first version
	# of this leg guessed at 0.3 s, which is a race that happens to win on an idle box.
	local sig=$it591_work/lock-held
	rm -f -- "$sig"
	bash -c 'exec 9>"$1"; flock -n 9 || exit 9; : >"$2"; exec sleep 45' \
		_ "$it591_work/run/lock" "$sig" &
	it591_holder=$!
	local waited=0
	while [ ! -e "$sig" ] && [ "$waited" -lt 200 ]; do
		sleep 0.05
		waited=$((waited + 1))
	done
	[ -e "$sig" ] || {
		it591_say 'the holder never reported the descriptor locked, so the refusal below proves nothing.'
		kill -- "$it591_holder" 2>/dev/null || true
		wait -- "$it591_holder" 2>/dev/null || true
		it591_holder=''
		return 1
	}
	local before rc=0
	before=$(it591_head)
	it591_self >/dev/null || true
	it591_refused 'lock-held' "$before" || rc=1
	kill -- "$it591_holder" 2>/dev/null || true
	wait -- "$it591_holder" 2>/dev/null || true
	it591_holder=''
	return "$rc"
}
claim_leg 'a held run lock refuses the repair' it591_lock_is_refused

it591_claim_is_refused() {
	it591_plant || { it591_say 'precondition: the behind tree cannot be planted.'; return 1; }
	# A live claim, minted by the protocol itself rather than written by hand: its deadline is what
	# makes it live, so the minting shell may be gone. This is the guard a person's hand pull is under
	# too, which is the point -- the hook and a person answer to the same file.
	FACTORY_DIR="$it591_work/dir" FACTORY_RUN="$it591_work/run" FACTORY_LOG="$it591_work/log" \
		FACTORY_LEDGER="$it591_work/ledger" \
		bash -c "source '$it591_harness/factory/common.sh'; \
			factory_claim_write human:it591 '$it591_harness'" >/dev/null || return 1
	local before
	before=$(it591_head)
	it591_self >/dev/null || true
	it591_refused 'claim-held' "$before" || return 1
	# The helper journals `TREE-HELD` itself, so the refusal is not the only line a reader gets: pin
	# that it is there, because a hook that swallows it leaves the tree claimed and nameless.
	it591_journal | grep -qF 'TREE-HELD harness-ff' || {
		it591_say 'the refusal said the tree is claimed and no TREE-HELD line names the writer above it.'
		it591_say 'A dead end is not a refusal; the helper prints the line for free.'
		return 1
	}
	return 0
}
claim_leg 'a claimed tree is refused by the protocol' it591_claim_is_refused

# `F3` of `H-0454`. The harness root can arrive as a literal, because `factory/install-timer.sh` puts
# it in the unit's own `Environment=` line and systemd does NOT expand `$PWD` there for a non-root
# user -- measured on this box by installing a probe unit whose ExecStart was `/bin/sh -c 'printf
# %s > …' "$PWD"`: the file held the six characters `$PWD`, while a sibling `sh -c 'echo $PWD'` in the
# same unit printed the directory. So the value this script trusts may be a metacharacter string, and
# the guard has to refuse it rather than let a glob decide which tree is the harness.
it591_unexpanded_root_is_refused() {
	it591_plant || { it591_say 'precondition: the behind tree cannot be planted.'; return 1; }
	local before out
	before=$(it591_head)
	# The literal that actually reaches this box from an `Environment=` line: systemd does not expand
	# `$PWD` for a non-root user, so the value can arrive as those five characters. Measured on this box
	# by installing a probe unit whose ExecStart was `/bin/sh -c 'printf %s > …' "$PWD"`: the file held
	# `$PWD`, while a sibling `sh -c 'echo $PWD'` in the same unit printed the directory.
	out=$(it591_run 'FACTORY_HARNESS=$PWD' "$it591_harness/factory/harness-ff.sh")
	it591_journal | grep -qF 'HARNESS-FF-REFUSED no-harness FACTORY_HARNESS=$PWD' || {
		it591_say 'a harness root handed over as the unexpanded word `$PWD` was not refused by name.'
		it591_say 'The value names no tree this script stands in, and a repair that guessed one would'
		it591_say 'move a checkout nobody asked it to move. Output and journal:'
		printf '%s\n' "$out" | tail -2 | it591_say
		it591_journal | tail -2 | it591_say
		return 1
	}
	[ "$(it591_head)" = "$before" ] || {
		it591_say 'the unexpanded word moved the tree anyway.'
		return 1
	}
	# Now the shape a glob would turn into another tree. `ha?ness` and `harness` differ by one character,
	# so an unquoted expansion of a root named with `?` matches the real fixture -- which is planted
	# behind, and would be merged by a match. The copy really named `ha?ness` is not a repository, so
	# the honest outcome is a refusal naming the literal path, and the fixture beside it unmoved.
	rm -rf -- "$it591_work/ha?ness"
	mkdir -p -- "$it591_work/ha?ness" || return 1
	cp -R "$it591_harness/factory" "$it591_work/ha?ness/factory" || return 1
	it591_run "FACTORY_HARNESS=$it591_work/ha?ness" \
		"$it591_work/ha?ness/factory/harness-ff.sh" --dry-run >/dev/null || true
	it591_journal | grep -qF "tree=$it591_work/ha?ness" || {
		it591_say 'a root containing `?` produced no line naming that literal path, so nothing here says'
		it591_say 'which tree the repair believed it was told about.'
		it591_journal | tail -2 | it591_say
		return 1
	}
	it591_journal | grep -F 'ha?ness' | grep -qF 'HARNESS-FF-REFUSED' || {
		it591_say 'the metacharacter root was not refused.'
		return 1
	}
	[ "$(it591_head)" = "$before" ] || {
		it591_say "a root named with \`?\` moved $it591_harness, which is the tree a glob would have"
		it591_say 'matched. Every use of that value has to stay quoted, and this claim is what says so.'
		return 1
	}
	return 0
}
claim_leg 'a root that is a literal or a glob is refused' it591_unexpanded_root_is_refused

it591_halt_is_refused() {
	it591_plant || { it591_say 'precondition: the behind tree cannot be planted.'; return 1; }
	mkdir -p "$it591_work/dir"
	printf 'a person is debugging\n' >"$it591_work/dir/HALT"
	local before
	before=$(it591_head)
	it591_self >/dev/null || true
	it591_refused 'halted' "$before"
}
claim_leg 'a halted queue keeps its tree out of reach' it591_halt_is_refused

it591_foreign_copy_is_refused() {
	it591_plant || { it591_say 'precondition: the behind tree cannot be planted.'; return 1; }
	# The stale export, exactly: `$FACTORY_HARNESS` names the fixture, the script being executed is a
	# copy that stands somewhere else. systemd's invocation always gives the matching pair; a shell that
	# inherits somebody else's export does not, and #489's lesson is that the pair must be checked
	# rather than believed.
	local before
	before=$(it591_head)
	it591_run "$HERE/harness-ff.sh" >/dev/null || true
	it591_refused 'not-this-tree' "$before"
}
claim_leg 'a stale export cannot aim the repair' it591_foreign_copy_is_refused
