# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 590-harness-ff-repairs-the-exec-tree.sh -- the fenced post-pass repair moves the tree the unit execs.
#
# The defect (issue #21, measured 29 Nov on the box that runs the timer): since the H-0407 split the
# pass may not fast-forward `$FACTORY_HARNESS` -- `SUPERVISOR-FF-REFUSED not-this-pass` is true on every
# activation by construction, because `installed == harness && installed != root` IS the topology. The
# harness recorded that as report-only (H-0056, verified by #3/H-0408) and named the remedy as a
# person's command, but never said who may run it while the timer is armed: a tick is a child of a pass
# that is mid-loop, and `git merge` under it rewrites the bytes bash is still reading (#260, #332). So
# the checkout the unit execs advanced only when somebody typed. Measured 30 Nov: 51 activations, 51
# refusals, `supervisor.harness-streak` 195, and 26,108 s of tick ceiling on one parked row -- every
# dollar of it re-deriving a park the trunk already makes.
#
# What the legs pin, and the polarities:
#   (a) the repair: a behind-and-clean harness tree named by a planted unit, with the run lock free and
#       no claim on it, comes back `HARNESS-FF from=<old> to=<tip> commits=1`, with HEAD at the tip and
#       the streak ledger untouched. Against the code before this branch the leg is RED because there
#       is no such script: the arm that runs is the pass's, and it prints the refusal;
#   (b) the healthy constant: the same tree AT the trunk journals nothing at all -- this runs after
#       every activation, and 376 `not-this-pass` lines in one journal (H-0408) is what a healthy-state
#       log line costs;
#   (c) the rehearsal: `--dry-run` prints the merge it would run and leaves HEAD, the ledger and the
#       claim directory exactly as they were (H-0017: a dry run that arms something is not a rehearsal);
#   (d) the wiring: the unit `install-timer.sh` renders carries ONE `ExecStartPost=` naming
#       `factory/harness-ff.sh` IN THE SAME TREE as its `ExecStart=`, beside an
#       `Environment=FACTORY_HARNESS=` line naming that tree -- the pair the script's own #489
#       containment check compares. A hook aimed at the other tree (#260's shape) repairs a checkout
#       nothing runs while the stale one stays armed;
#   (e/f) the witness: `install.sh --verify` reads the hook off systemd like every row above it and
#       answers `pass` when the loaded unit names the script and `warn` when it names nothing. Warn, not
#       fail: an install older than #21 works, and a red row would make `--verify` refuse the diagnosis
#       it is for.
#
# Every fixture value is set in the subshell's own `env` list, never inherited: #18 measured a leg that
# let the ambient `FACTORY_HARNESS` through and reported the host instead of the code under test. The
# box that writes this file proved the same thing on the first run of this leg with `FACTORY_RUN` left
# out: the repair read the LIVE supervisor's `factory/run/lock`, found it held, and the leg reported a
# `lock-held` refusal that had nothing to do with the fixture -- a green suite would have been a suite
# reading somebody else's machine. `FACTORY_HALT` is pinned for the same reason at half the price: the
# first arm reads it before anything else does.
it590_work=$work/ff590
it590_harness=$it590_work/harness
it590_units=$it590_work/units
mkdir -p "$it590_work" "$it590_units" "$it590_work/target"
it590_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

# it590_plant <current|behind> -- a harness tree holding this harness's `factory/`, plus a trunk commit
# it may or may not have, with the tree left clean either way. `behind` resets to the first commit after
# pushing both, so every position condition for a fast-forward holds and only the missing move stands in
# the way: the shape the live refusal was. The two shas come back in `it590_first` / `it590_tip`.
it590_plant() {
	local state=$1
	rm -rf "$it590_harness" "$it590_work/origin.git" "$it590_work/ledger" "$it590_work/log" \
		"$it590_work/dir" "$it590_work/run"
	# The state box exists before the first run: an arm that fires ahead of `factory_paths` journals by
	# plain append, and an append to a missing directory is a silent refusal.
	mkdir -p "$it590_work/log" "$it590_work/ledger" "$it590_work/run" "$it590_work/dir" || return 1
	git init -q --bare "$it590_work/origin.git" || return 1
	git --git-dir="$it590_work/origin.git" config user.email fixture@invalid || return 1
	git --git-dir="$it590_work/origin.git" config user.name fixture || return 1
	git init -q "$it590_harness" || return 1
	git -C "$it590_harness" config user.email fixture@invalid || return 1
	git -C "$it590_harness" config user.name fixture || return 1
	git -C "$it590_harness" checkout -qb main
	cp -R "$HERE" "$it590_harness/factory" || return 1
	printf 'one\n' >"$it590_harness/tracked.txt"
	git -C "$it590_harness" add -A
	git -C "$it590_harness" commit -qm 'fixture: the trunk the installed tree starts on' || return 1
	git -C "$it590_harness" remote add origin "$it590_work/origin.git"
	git -C "$it590_harness" push -q origin main || return 1
	it590_first=$(git -C "$it590_harness" rev-parse --short HEAD)
	printf 'two\n' >"$it590_harness/tracked.txt"
	git -C "$it590_harness" commit -qam 'fixture: a trunk commit the installed tree lacks' || return 1
	git -C "$it590_harness" push -q origin main || return 1
	it590_tip=$(git -C "$it590_harness" rev-parse --short HEAD)
	[ "$it590_first" != "$it590_tip" ] || return 1
	if [ "$state" = "behind" ]; then
		git -C "$it590_harness" reset -q --hard "$it590_first" || return 1
		[ "$(git -C "$it590_harness" rev-parse --short HEAD)" = "$it590_first" ] || return 1
	fi
}

# it590_run [VAR=value ...] [script args...] -- one repair, in an environment the leg owns. The script
# is the fixture's own copy, so it stands in the tree it repairs the way the unit's post-exec does.
it590_run() {
	local -a envkv=()
	while [ "$#" -gt 0 ] && [ "${1%=*}" != "$1" ]; do
		envkv+=("$1")
		shift
	done
	env PATH="$PATH" HOME="$it590_work/home" \
		FACTORY_DIR="$it590_work/dir" FACTORY_LOG="$it590_work/log" \
		FACTORY_LEDGER="$it590_work/ledger" FACTORY_RUN="$it590_work/run" \
		FACTORY_ROOT="$it590_work/target" \
		FACTORY_HARNESS="$it590_harness" FACTORY_BASE=main FACTORY_TREES="$it590_work/trees" \
		FACTORY_HALT="$it590_work/dir/HALT" \
		GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null "${envkv[@]+"${envkv[@]}"}" \
		bash "$it590_harness/factory/harness-ff.sh" "$@" 2>&1
}

it590_head() { git -C "$it590_harness" rev-parse --short HEAD 2>/dev/null; }
it590_journal() { cat "$it590_work/log/supervisor.log" 2>/dev/null; }

it590_fast_forwards() {
	it590_plant behind || { it590_say 'precondition: the behind-and-clean harness tree cannot be planted.'; return 1; }
	it590_run >/dev/null || true
	local line
	line=$(it590_journal | grep -F 'HARNESS-FF from=' | tail -1)
	[ -n "$line" ] || {
		it590_say 'a behind-and-clean harness tree, an unlocked run dir and no claim on it, and the'
		it590_say 'repair journalled no `HARNESS-FF from=` line at all. Everything the pass checks was'
		it590_say 'true; the repair is the only thing left, and it said nothing. The journal read:'
		it590_journal | it590_say
		return 1
	}
	printf '%s\n' "$line" | grep -qF "from=$it590_first to=$it590_tip commits=1 " || {
		it590_say "the line does not name the move ($it590_first -> $it590_tip, 1 commit):"
		printf '%s\n' "$line" | it590_say
		return 1
	}
	[ "$(it590_head)" = "$it590_tip" ] || {
		it590_say "the journal claims the move and HEAD is still $(it590_head)."
		return 1
	}
	# The streak stays the pass's record (H-0408): 376 lines of a hook arguing with the ledger is the
	# saturation this file's own sibling was filed against.
	local files
	files=$(find "$it590_work/ledger" -mindepth 1 -maxdepth 1 2>/dev/null | tr '\n' ' ')
	[ -z "${files// /}" ] || {
		it590_say "the repair wrote into the ledger it does not own: $files"
		it590_say 'the harness streak belongs to the pass, which clears it on the next behind=0 read.'
		return 1
	}
	# The H-0340 half of the rule: a writer into a harness tree files a claim before it writes, and
	# AGENTS.md asks it of EVERY writer -- a hook included, because the protocol is what makes a person's
	# hand pull and this script the same kind of actor. The mint journals its own filing, so the claim is
	# observable after the fact rather than raced for; `deadline=` is the writer's promise about its own
	# life, and this writer's life is a fetch and a merge, not a tick (H-0454).
	local cl deadline now
	cl=$(it590_journal | grep -F 'TREE-CLAIM' | tail -1)
	[ -n "$cl" ] || {
		it590_say 'the repair wrote into the tree and filed no claim. The merge is the write, and the'
		it590_say 'claim is what every other writer -- a tick, a person at a terminal -- reads first.'
		return 1
	}
	printf '%s\n' "$cl" | grep -qF harness-ff || {
		it590_say "the claim the repair filed does not name it: $cl"
		return 1
	}
	deadline=${cl##*deadline=}
	now=$(date +%s)
	case $deadline in
	*[!0-9]*) it590_say "the minted claim has no numeric deadline: $cl"; return 1 ;;
	esac
	[ "$deadline" -le $((now + 330)) ] || {
		it590_say "the claim promises $((deadline - now)) s of possession for a fetch and a merge."
		it590_say 'A killed hook then refuses this tree -- to itself and to every hand pull -- for that'
		it590_say "long, and the promise was never this writer's to make. The bound is FACTORY_CLAIM_WINDOW."
		return 1
	}
	local left
	left=$(find "$it590_work/run/claim" -mindepth 1 -maxdepth 1 2>/dev/null | tr '\n' ' ')
	[ -z "${left// /}" ] || {
		it590_say "the repair left its claim behind: $left -- the tree stays refused to every writer after"
		it590_say "the one that filed it is gone. Release is the last act in the tree, or the trap's."
		return 1
	}
	return 0
}
claim_leg 'the repair fast-forwards the exec tree' it590_fast_forwards

it590_silent_when_current() {
	it590_plant current || { it590_say 'precondition: the current harness tree cannot be planted.'; return 1; }
	it590_run >/dev/null || true
	if it590_journal | grep -qF 'HARNESS-FF'; then
		it590_say 'a tree CURRENT at its trunk journalled something. This runs after every activation,'
		it590_say 'and a healthy-state line is the 376-refusal journal re-created:'
		it590_journal | grep -F 'HARNESS-FF' | it590_say
		return 1
	fi
	[ "$(it590_head)" = "$it590_tip" ] || {
		it590_say 'a tree at the trunk was moved anyway.'
		return 1
	}
	# Nothing to do is decided before the protocol is entered, so a healthy activation files nothing and
	# leaves nothing: the tree stays open to the next writer with no claim to expire.
	local left
	left=$(find "$it590_work/run/claim" -mindepth 1 -maxdepth 1 2>/dev/null | tr '\n' ' ')
	[ -z "${left// /}" ] || {
		it590_say "a tree with nothing to repair still holds a claim: $left"
		return 1
	}
	return 0
}
claim_leg 'a current exec tree keeps the log silent' it590_silent_when_current

it590_dry_run_moves_nothing() {
	it590_plant behind || { it590_say 'precondition: the behind-and-clean harness tree cannot be planted.'; return 1; }
	it590_run --dry-run >/dev/null || true
	it590_journal | grep -qF "DRY-RUN  git -C $it590_harness merge --ff-only" || {
		it590_say '--dry-run did not print the command it declined to run. The rehearsal has to be'
		it590_say 'readable or a person cannot check a tree against it before an install:'
		it590_journal | it590_say
		return 1
	}
	[ "$(it590_head)" = "$it590_first" ] || {
		it590_say '--dry-run moved HEAD. Nothing a rehearsal touches may be a side effect (H-0017).'
		return 1
	}
	local claims
	claims=$(find "$it590_work/run/claim" -mindepth 1 -maxdepth 1 2>/dev/null | tr '\n' ' ')
	[ -z "${claims// /}" ] || {
		it590_say "--dry-run minted a claim: $claims -- a rehearsal that holds the tree out of every"
		it590_say 'other writer is not a rehearsal.'
		return 1
	}
	# The journal half of the same claim: the mint prints `TREE-CLAIM` when it files, so a rehearsal that
	# touched the protocol is visible even after it cleaned up after itself.
	it590_journal | grep -qF 'TREE-CLAIM' && {
		it590_say 'the rehearsal filed a claim in the journal. It reads the tree and prints; it does not'
		it590_say 'stand between that tree and the next writer:'
		it590_journal | grep -F 'TREE-CLAIM' | tail -1 | it590_say
		return 1
	}
	return 0
}
claim_leg 'a dry run names the merge, moves nothing' it590_dry_run_moves_nothing

# ---------- the wiring: what the generator renders, and what --verify reads back ----------
# The two claims below ask `install-timer.sh` questions rather than reading its text: it is the only
# thing that knows what a token becomes. The stub binaries exist because the generator refuses to
# start without `gh` and `opencode` on PATH and `--dry-run` exits before either is asked for anything
# (the same pair `gen_setup` plants at the deadline section of this file).
it590_stub=$it590_work/stubbin
mkdir -p "$it590_stub"
# shellcheck disable=SC2317  # the stub is run by the generator and by install.sh, not by this file
cat >"$it590_stub/gh" <<'STUB590'
#!/bin/sh
case "$1 $2" in
"auth status") exit 0 ;;
esac
printf 'stub-login\n'
exit 0
STUB590
printf '#!/bin/sh\nexit 0\n' >"$it590_stub/opencode"
# `install.sh --verify` asks systemd what the machine holds, so the leg hands it a systemd: `cat`
# answers with the planted unit body (the file on disk) and `show --value` with the property the
# manager holds, both read out of the same body; every other verb answers nothing, which is the same
# silence a unit that was never loaded answers. The rows that read those verbs are not this leg's subject.
cat >"$it590_stub/systemctl" <<'STUB590'
#!/bin/sh
# `--user cat` answers with the planted unit body -- the file on disk. `--user show ... --value`
# answers with the property the MANAGER holds, read back out of the same planted body: the two
# readings the repair-hook row distinguishes (H-0466). Every other verb answers nothing, which is
# the same silence a unit that was never loaded answers. The rows that read those verbs are not
# this leg's subject.
if [ "$1 $2" = "--user cat" ] && [ -n "${IT590_UNIT_DIR:-}" ] && [ -f "$IT590_UNIT_DIR/$3" ]; then
	cat "$IT590_UNIT_DIR/$3"
	exit 0
fi
if [ "$1 $2" = "--user show" ] && [ -n "${IT590_UNIT_DIR:-}" ] && [ -f "$IT590_UNIT_DIR/$3" ]; then
	prop=$5
	grep "^$prop=" "$IT590_UNIT_DIR/$3" | head -1 | sed "s/^$prop=//"
	exit 0
fi
exit 0
STUB590
chmod +x -- "$it590_stub/gh" "$it590_stub/opencode" "$it590_stub/systemctl" || true

# The fixture the generator renders against: a repo with one commit and `origin/main` AT it, which is
# what #249's arm demands before it prints a single line. `gen_setup`'s trick of writing the
# remote-tracking ref by hand keeps the leg off the network and off a second push.
it590_genroot=$it590_work/genrepo
it590_genarm() {
	rm -rf "$it590_genroot"
	mkdir -p "$it590_genroot/factory" || return 1
	cp -- "$HERE/common.sh" "$HERE/watchlist.sh" "$HERE/factory.sh" "$it590_genroot/factory/" || return 1
	git init -q "$it590_genroot" >/dev/null 2>&1 || return 1
	git -C "$it590_genroot" config user.email fixture@invalid || return 1
	git -C "$it590_genroot" config user.name fixture || return 1
	git -C "$it590_genroot" remote add origin https://github.com/plock/plock.git >/dev/null 2>&1
	git -C "$it590_genroot" commit -q --allow-empty \
		-m 'fixture: the trunk this tree is armable against' || return 1
	git -C "$it590_genroot" update-ref refs/remotes/origin/main HEAD || return 1
}

it590_unit_names_the_hook() {
	it590_genarm || { it590_say 'precondition: the armable fixture cannot be planted (#249).'; return 1; }
	local out post exec envline n
	out=$(env PATH="$it590_stub:$PATH" FACTORY_ROOT="$it590_genroot" FACTORY_DIR="$it590_genroot/factory" \
		FACTORY_HARNESS="$it590_genroot" FACTORY_RUN="$it590_work/run" FACTORY_LOG="$it590_work/log" \
		FACTORY_LEDGER="$it590_work/ledger" \
		FACTORY_REPO='plock/plock' FACTORY_REVIEWER='reviewer-other' \
		bash "$HERE/install-timer.sh" --install --dry-run 2>&1) || {
		it590_say 'the generator refused to render the fixture, so there is no unit for this claim to'
		it590_say 'read. It refused with:'
		printf '%s\n' "$out" | tail -6 | it590_say
		return 1
	}
	n=$(printf '%s\n' "$out" | grep -c '^ExecStartPost=')
	[ "$n" = "1" ] || {
		it590_say "the rendered service carries $n ExecStartPost= lines; the repair is one post-exec"
		it590_say 'and systemd runs every line it is given, so a second one is a second writer.'
		return 1
	}
	post=$(printf '%s\n' "$out" | sed -n 's/^ExecStartPost=//p')
	# The `-` prefix is part of the wiring, not decoration: without it, a tree moved back to a revision
	# that has no `factory/harness-ff.sh` fails the post-exec at exec time -- status 203, on every
	# activation, journalling nothing because the journalling code IS the missing file -- and marks a
	# working queue `failed`. It comes off here so the comparison below compares paths, and it is pinned
	# at the end of this claim so nobody renders it away.
	post_optional=''
	case $post in
	-*)
		post_optional=yes
		post=${post#-}
		;;
	esac
	# The companion unit (#129, H-0505) renders an `ExecStart=` of its own into the same dry-run
	# output, so the extraction takes only the line that execs the PASS -- the one whose tail is
	# `/factory/factory.sh`. Taking every `ExecStart=` line would compare the hook's tree against a
	# two-line string and read the pairing as broken on a render that is exactly right.
	exec=$(printf '%s\n' "$out" | grep -F '/factory/factory.sh' | sed -n 's/^ExecStart=//p')
	envline=$(printf '%s\n' "$out" | sed -n 's/^Environment=FACTORY_HARNESS=//p' | head -1)
	[ "${post##*/}" = "harness-ff.sh" ] || {
		it590_say "the post-exec is not the repair script: ExecStartPost=$post"
		return 1
	}
	# #260's invariant, stated about the hook: the tree the repair moves has to be the tree the next
	# activation execs, and the script compares its own directory with `$FACTORY_HARNESS`, so the two
	# lines and the Environment= line have to name one tree or the hook only refuses.
	[ "${post%/factory/harness-ff.sh}" = "${exec%%/factory/factory.sh}" ] || {
		it590_say "the post-exec ($post) is not in the tree the ExecStart execs ($exec)."
		return 1
	}
	[ "$envline" = "${post%/factory/harness-ff.sh}" ] || {
		it590_say "the unit sets FACTORY_HARNESS=$envline, which is not the tree the hook stands in."
		return 1
	}
	# The prefix, pinned on its own: it is the part that makes a missing script survivable, and it is
	# easy to render away by someone tidying the template.
	[ -n "$post_optional" ] || {
		it590_say 'the rendered post-exec carries no `-` prefix, so a checkout moved back to a revision'
		it590_say 'without factory/harness-ff.sh would fail every activation at exec -- status 203, with'
		it590_say 'nothing in the journal -- and read as a failed unit over a queue that is working.'
		return 1
	}
	return 0
}
claim_leg 'the unit hands the exec tree to the hook' it590_unit_names_the_hook

# it590_verify <with-hook|without> -- `install.sh --verify` against a planted unit body, answered by
# the stub systemd. rc and the whole report come back; only the repair-hook row is this leg's subject.
it590_verify() {
	local want=$1 body=$it590_work/unit-body
	mkdir -p "$it590_work/vunits"
	{
		printf '[Unit]\nDescription=plock fixture unit\n[Service]\n'
		printf 'Environment=FACTORY_ROOT=%s\n' "$it590_work/target"
		printf 'ExecStart=%s/factory/factory.sh\n' "$it590_harness"
		# The dash is what `install-timer.sh` actually renders (H-0454): systemd's optional-command
		# prefix. Planting the undashed form here would leave the row's stripping unexercised -- a
		# mutant that stops stripping reads `pass` on the undashed fixture and only flips a real box.
		[ "$want" = with-hook ] && printf 'ExecStartPost=-%s/factory/harness-ff.sh\n' "$it590_harness"
		printf '[Install]\nWantedBy=default.target\n'
	} >"$body"
	cp -- "$body" "$it590_work/vunits/ffprobe.service" || return 1
	cp -- "$body" "$it590_work/vunits/ffprobe.timer" || return 1
	mkdir -p "$it590_work/vharness/factory"
	printf '#!/bin/sh\nprintf "verdict: IDLE nothing outstanding\\n"\n' >"$it590_work/vharness/factory/factory.sh"
	chmod +x "$it590_work/vharness/factory/factory.sh" || return 1
	IT590_UNIT_DIR="$it590_work/vunits" \
		env PATH="$it590_stub:$PATH" HOME="$it590_work/home" \
		FACTORY_DIR="$it590_work/dir" FACTORY_LOG="$it590_work/log" \
		FACTORY_LEDGER="$it590_work/ledger" FACTORY_RUN="$it590_work/run" \
		FACTORY_ROOT="$it590_work/target" \
		FACTORY_HARNESS="$it590_work/vharness" FACTORY_UNITS_DIR="$it590_work/vunits" \
		FACTORY_HALT="$it590_work/dir/HALT" \
		GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null \
		bash "$HERE/install.sh" --name ffprobe --verify 2>&1
}

it590_verify_reads_the_hook() {
	it590_plant current >/dev/null 2>&1 || true
	local out
	out=$(it590_verify with-hook)
	printf '%s\n' "$out" | grep -qF -- "[pass] repair-hook -- $it590_harness/factory/harness-ff.sh" || {
		it590_say 'an installed unit whose loaded body names factory/harness-ff.sh did not read as an'
		it590_say 'armed repair. `--verify` is the one command a person runs to ask whether the loop'
		it590_say 'will still need them tomorrow; its report said:'
		printf '%s\n' "$out" | grep -F 'repair-hook' | it590_say
		printf '%s\n' "$out" | tail -8 | it590_say
		return 1
	}
	return 0
}
claim_leg 'install --verify reads the repair hook' it590_verify_reads_the_hook

it590_verify_warns_when_absent() {
	local out
	out=$(it590_verify without)
	printf '%s\n' "$out" | grep -qF -- '[warn] repair-hook' || {
		it590_say 'a unit with no ExecStartPost did not read as an un-armed repair. The polarity is the'
		it590_say 'point of the row: a pass that always answers pass cannot tell an install from #21'
		it590_say 'from one that predates it. Its report said:'
		printf '%s\n' "$out" | grep -F 'repair-hook' | it590_say
		return 1
	}
	# Warn, never fail: an install predating #21 is a working install, and `finish false` on a fail
	# would make `--verify` refuse the diagnosis it exists to give.
	if printf '%s\n' "$out" | grep -qF -- '[fail] repair-hook'; then
		it590_say 'the row failed an install that predates #21. The repair is an upgrade, not a'
		it590_say 'precondition of the queue running at all.'
		return 1
	fi
	return 0
}
claim_leg 'a unit with no post-exec reads un-armed' it590_verify_warns_when_absent

# The fetch and the merge each carry the house bound (H-0454's start-deadline arithmetic): a wedged
# git must not hold the unit's start job past TimeoutStartSec, and the refusal it produces names
# rc=124, a number a person can chase. No behavioural leg can wedge a real git cheaply, so this
# pins the two `timeout ... $FACTORY_FETCH_TIMEOUT` wrappers by text -- removing either bound, or
# re-pointing either command off its bound, reddens it.
it590_git_carries_the_bound() {
	local f=$HERE/harness-ff.sh n
	n=$(grep -cF 'timeout --signal=TERM --kill-after=5 "$FACTORY_FETCH_TIMEOUT"' "$f")
	if [ "$n" -ne 2 ]; then
		it590_say "harness-ff.sh carries $n bounded git calls; want 2 -- the fetch and the merge each"
		it590_say "run under \`timeout ... \$FACTORY_FETCH_TIMEOUT\`, so a wedged git cannot hold the"
		it590_say "unit's start job past TimeoutStartSec. A bound that is gone is the silence class"
		it590_say "#21 was filed against: no journal line of ours, and the lock held for the ceiling."
		return 1
	fi
	grep -qF 'ff_fetched=$(timeout' "$f" || {
		it590_say 'the fetch is no longer the command the bound wraps'
		return 1
	}
	grep -qF 'ff_moved=$(timeout' "$f" || {
		it590_say 'the merge is no longer the command the bound wraps'
		return 1
	}
	return 0
}
claim_leg 'the fetch and merge carry the house bound' it590_git_carries_the_bound
