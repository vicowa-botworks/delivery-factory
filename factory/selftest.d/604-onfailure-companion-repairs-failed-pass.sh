# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 604-onfailure-companion-repairs-failed-pass.sh -- the failed pass gets its repair too (#129, H-0505).
#
# The defect (issue #129, measured 12 Dec on rusty-crab-factory): systemd skips `ExecStartPost=` on a
# FAILED oneshot activation, and the unit's `SuccessExitStatus=8 9` makes 0/8/9 the only success
# classes -- so a pass exiting with any other code skipped the harness repair entirely, on every
# activation. 114/114 activations ended rc=4 (every tick dying in 2-3s on `Agent not found`), ZERO
# `HARNESS-FF` lines in the instance journal, and the harness tree sat 5 commits behind for the whole
# outage while the escalation streak read 76/3. The report path worked and still spent the queue,
# because reporting is not repairing (#21's shape, one layer down).
#
# The fix: the service arms `OnFailure=@NAME@-ff.service`, a companion unit this same generator
# writes beside the other two. It runs the SAME script (`factory/harness-ff.sh`) under the SAME
# protocol -- the run lock with `flock -n`, the H-0340 claim, always exit 0 -- so AGENTS.md's
# "exactly one automated writer" still holds: one writer, two triggers.
#
# What the legs pin, and the polarities:
#   (a) the wiring: a real install into the fixture units dir renders a service carrying EXACTLY ONE
#       `OnFailure=` naming the companion, and the companion file exists beside the other two;
#   (b) the pairing: the companion is the same repair -- `Type=oneshot`, an `ExecStart=` of
#       `-<harness>/factory/harness-ff.sh` in the tree the service's `ExecStart=` names, with
#       `Environment=FACTORY_HARNESS=` pointing at that same tree (the #489 containment the script's
#       outer block compares);
#   (c) the teardown: `--remove` takes all three files, and the journal line names all three;
#   (d) the witness: `install.sh --verify` answers `pass` on the `failure-repair` row when the loaded
#       unit names the companion and `warn` when it names nothing. Warn, never fail: an install
#       older than #129 is a working install, and a red row would make `--verify` refuse the
#       diagnosis it is for.
#
# The install here is REAL, not a dry run: the claim is about the files systemd would read, and the
# stub binaries keep the act off the machine -- `gh`/`opencode` answer the stub, `systemctl` is the
# same show/cat-reading stub leg 590 plants, and every state path is pinned in the subshell's own
# env list, never inherited (#18: a leg that lets the ambient env through reports the host instead
# of the code under test).
it604_work=$work/of604
it604_units=$it604_work/units
it604_harness=$it604_work/genrepo
mkdir -p "$it604_work" "$it604_units" "$it604_work/target"
it604_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

# ---------- the stubs: a generator that needs gh/opencode/systemctl, answered without a machine ----------
it604_stub=$it604_work/stubbin
mkdir -p "$it604_stub"
# shellcheck disable=SC2317  # the stubs are run by the generator and by install.sh, not by this file
cat >"$it604_stub/gh" <<'STUB604'
#!/bin/sh
case "$1 $2" in
"auth status") exit 0 ;;
esac
printf 'stub-login\n'
exit 0
STUB604
printf '#!/bin/sh\nexit 0\n' >"$it604_stub/opencode"
# The same systemctl stub leg 590 plants: `--user cat` answers with the planted unit body and
# `--user show ... --value` with the property the manager would hold, both read out of the same
# body; every other verb answers nothing.
cat >"$it604_stub/systemctl" <<'STUB604'
#!/bin/sh
if [ "$1 $2" = "--user cat" ] && [ -n "${IT604_UNIT_DIR:-}" ] && [ -f "$IT604_UNIT_DIR/$3" ]; then
	cat "$IT604_UNIT_DIR/$3"
	exit 0
fi
if [ "$1 $2" = "--user show" ] && [ -n "${IT604_UNIT_DIR:-}" ] && [ -f "$IT604_UNIT_DIR/$3" ]; then
	prop=$5
	grep "^$prop=" "$IT604_UNIT_DIR/$3" | head -1 | sed "s/^$prop=//"
	exit 0
fi
exit 0
STUB604
chmod +x -- "$it604_stub/gh" "$it604_stub/opencode" "$it604_stub/systemctl" || true

# The fixture the generator renders against: a repo with one commit and `origin/main` AT it, which
# is what #249's arm demands before it prints a single line (leg 590's trick: the remote-tracking
# ref written by hand, so the leg stays off the network).
it604_genarm() {
	rm -rf "$it604_harness"
	mkdir -p "$it604_harness/factory" || return 1
	cp -- "$HERE/common.sh" "$HERE/watchlist.sh" "$HERE/factory.sh" "$it604_harness/factory/" || return 1
	git init -q "$it604_harness" >/dev/null 2>&1 || return 1
	git -C "$it604_harness" config user.email fixture@invalid || return 1
	git -C "$it604_harness" config user.name fixture || return 1
	git -C "$it604_harness" remote add origin https://github.com/plock/plock.git >/dev/null 2>&1
	git -C "$it604_harness" commit -q --allow-empty \
		-m 'fixture: the trunk this tree is armable against' || return 1
	git -C "$it604_harness" update-ref refs/remotes/origin/main HEAD || return 1
}

# it604_install -- one REAL install into $it604_units, with every state path pinned. The three unit
# files land under plock-factory{,.timer,-ff}.service: origin plock/plock names the unit plock-factory.
it604_install() {
	mkdir -p "$it604_work/log" "$it604_work/ledger" "$it604_work/run" "$it604_work/home" || return 1
	rm -f -- "$it604_units"/plock-factory*.service "$it604_units"/plock-factory*.timer 2>/dev/null || true
	env PATH="$it604_stub:$PATH" HOME="$it604_work/home" \
		FACTORY_ROOT="$it604_harness" FACTORY_DIR="$it604_harness/factory" \
		FACTORY_HARNESS="$it604_harness" \
		FACTORY_RUN="$it604_work/run" FACTORY_LOG="$it604_work/log" \
		FACTORY_LEDGER="$it604_work/ledger" FACTORY_UNITS_DIR="$it604_units" \
		FACTORY_HALT="$it604_work/dir/HALT" \
		FACTORY_REPO='plock/plock' FACTORY_REVIEWER='reviewer-other' \
		GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null \
		bash "$HERE/install-timer.sh" --install 2>&1
}

it604_journal() { cat "$it604_work/log/supervisor.log" 2>/dev/null; }

# (a) The wiring: exactly one OnFailure=, naming the companion, and the companion file on disk.
it604_service_names_the_companion() {
	it604_genarm || { it604_say 'precondition: the armable fixture cannot be planted (#249).'; return 1; }
	it604_install >/dev/null || { it604_say 'the generator refused the fixture install; it refused with:'; it604_install | tail -6 | it604_say; return 1; }
	local n val
	n=$(grep -c '^OnFailure=' "$it604_units/plock-factory.service" 2>/dev/null)
	[ "$n" = "1" ] || {
		it604_say "the rendered service carries $n OnFailure= lines; the failed-pass repair is one"
		it604_say 'companion, and a second OnFailure= is a second unit systemd would start.'
		return 1
	}
	val=$(sed -n 's/^OnFailure=//p' "$it604_units/plock-factory.service")
	[ "$val" = "plock-factory-ff.service" ] || {
		it604_say "the service's OnFailure= names '$val', not the companion this generator arms"
		return 1
	}
	[ -f "$it604_units/plock-factory-ff.service" ] || {
		it604_say 'the service arms plock-factory-ff.service, but no such file was written: a failed'
		it604_say 'pass would start a unit the manager cannot load, and the repair would still not run.'
		return 1
	}
	return 0
}
claim_leg 'the service arms the companion' it604_service_names_the_companion

# (b) The pairing: the companion is the same repair, in the tree the service execs, under the same
# environment the script's #489 containment compares.
it604_companion_is_the_same_repair() {
	it604_genarm || { it604_say 'precondition: the armable fixture cannot be planted (#249).'; return 1; }
	it604_install >/dev/null || return 1
	local body execsvc envh
	body="$it604_units/plock-factory-ff.service"
	[ -f "$body" ] || { it604_say "the companion file is missing: $body"; return 1; }
	grep -q '^Type=oneshot$' "$body" || {
		it604_say 'the companion is not Type=oneshot: the repair is one pass, and a timer-shaped'
		it604_say 'companion would need its own arm this generator does not write.'
		return 1
	}
	execsvc=$(sed -n 's/^ExecStart=//p' "$it604_units/plock-factory.service" | head -1)
	# The `-` prefix is the post-exec's argument here too: a tree moved back to a revision without
	# the script fails at exec with status 203 and journals nothing, because the journalling code
	# IS the missing file.
	grep -q "^ExecStart=-${execsvc%%/factory/factory.sh}/factory/harness-ff.sh$" "$body" || {
		it604_say "the companion does not exec -<the tree the service execs>/factory/harness-ff.sh:"
		sed -n 's/^ExecStart=//p' "$body" | it604_say
		return 1
	}
	envh=$(sed -n 's/^Environment="FACTORY_HARNESS=//p' "$body" | head -1)
	envh=${envh%\"}
	[ "$envh" = "${execsvc%%/factory/factory.sh}" ] || {
		it604_say "the companion sets FACTORY_HARNESS=$envh, but the service execs ${execsvc%%/factory/factory.sh} -- the script's"
		it604_say 'outer block compares its own directory with that variable and refuses when they differ, so this'
		it604_say 'companion would only ever journal not-this-tree.'
		return 1
	}
	return 0
}
claim_leg 'the companion is the same repair' it604_companion_is_the_same_repair

# (c) The teardown: all three files, and the journal line that names all three.
it604_remove_takes_all_three() {
	it604_genarm || { it604_say 'precondition: the armable fixture cannot be planted (#249).'; return 1; }
	it604_install >/dev/null || return 1
	local rc=0
	env PATH="$it604_stub:$PATH" HOME="$it604_work/home" \
		FACTORY_ROOT="$it604_harness" FACTORY_DIR="$it604_harness/factory" \
		FACTORY_HARNESS="$it604_harness" \
		FACTORY_RUN="$it604_work/run" FACTORY_LOG="$it604_work/log" \
		FACTORY_LEDGER="$it604_work/ledger" FACTORY_UNITS_DIR="$it604_units" \
		FACTORY_HALT="$it604_work/dir/HALT" \
		GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null \
		bash "$HERE/install-timer.sh" --remove --name plock-factory >/dev/null 2>&1 || rc=$?
	[ "$rc" = "0" ] || { it604_say "install-timer.sh --remove exited $rc"; return 1; }
	local left
	left=$(find "$it604_units" -mindepth 1 -maxdepth 1 -name 'plock-factory*' 2>/dev/null | tr '\n' ' ')
	[ -z "${left// /}" ] || {
		it604_say "the removal left unit files behind: $left -- a leftover companion is a timer"
		it604_say 'that still fires one unit name away from a teardown a person believes complete.'
		return 1
	}
	it604_journal | grep -F 'TIMER-REMOVED plock-factory' | grep -qF 'plock-factory-ff.service' || {
		it604_say 'the TIMER-REMOVED line does not name the companion: the record of the teardown'
		it604_say 'should say what left the machine.'
		return 1
	}
	return 0
}
claim_leg 'remove takes all three units' it604_remove_takes_all_three

# ---------- the witness: what --verify reads back ----------
# it604_verify <with-companion|without> -- install.sh --verify against a planted unit body, answered
# by the stub systemd. Only the failure-repair row is this leg's subject.
it604_verify() {
	local want=$1 body="$it604_work/unit-body"
	mkdir -p "$it604_work/vunits"
	{
		printf '[Unit]\nDescription=plock fixture unit\n[Service]\n'
		printf 'Environment=FACTORY_ROOT=%s\n' "$it604_work/target"
		printf 'ExecStart=%s/factory/factory.sh\n' "$it604_harness"
		[ "$want" = with-companion ] && printf 'OnFailure=plock-factory-ff.service\n'
		printf '[Install]\nWantedBy=default.target\n'
	} >"$body"
	cp -- "$body" "$it604_work/vunits/plock-factory.service" || return 1
	cp -- "$body" "$it604_work/vunits/plock-factory.timer" || return 1
	mkdir -p "$it604_work/vharness/factory"
	printf '#!/bin/sh\nprintf "verdict: IDLE nothing outstanding\\n"\n' >"$it604_work/vharness/factory/factory.sh"
	chmod +x "$it604_work/vharness/factory/factory.sh" || return 1
	IT604_UNIT_DIR="$it604_work/vunits" \
		env PATH="$it604_stub:$PATH" HOME="$it604_work/home" \
		FACTORY_DIR="$it604_work/dir" FACTORY_LOG="$it604_work/log" \
		FACTORY_LEDGER="$it604_work/ledger" FACTORY_RUN="$it604_work/run" \
		FACTORY_ROOT="$it604_work/target" \
		FACTORY_HARNESS="$it604_work/vharness" FACTORY_UNITS_DIR="$it604_work/vunits" \
		FACTORY_HALT="$it604_work/dir/HALT" \
		GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null \
		bash "$HERE/install.sh" --name plock-factory --verify 2>&1
}

it604_verify_reads_the_companion() {
	local out
	out=$(it604_verify with-companion)
	printf '%s\n' "$out" | grep -qF -- '[pass] failure-repair -- plock-factory-ff.service' || {
		it604_say 'an installed unit whose loaded body names the companion did not read as an'
		it604_say 'armed failed-pass repair. `--verify` is the one command a person runs to ask'
		it604_say 'whether a failing pass will still move the tree; its report said:'
		printf '%s\n' "$out" | grep -F 'failure-repair' | it604_say
		printf '%s\n' "$out" | tail -8 | it604_say
		return 1
	}
	return 0
}
claim_leg '--verify reads the companion' it604_verify_reads_the_companion

it604_verify_warns_when_absent() {
	local out
	out=$(it604_verify without)
	printf '%s\n' "$out" | grep -qF -- '[warn] failure-repair' || {
		it604_say 'a unit with no OnFailure did not read as an un-armed failed-pass repair. The'
		it604_say 'polarity is the point of the row: an install predating #129 is a working'
		it604_say 'install, and the row has to say which of the two it is looking at. Report:'
		printf '%s\n' "$out" | grep -F 'failure-repair' | it604_say
		return 1
	}
	if printf '%s\n' "$out" | grep -qF -- '[fail] failure-repair'; then
		it604_say 'the row failed an install that predates #129. The companion is an upgrade, not a'
		it604_say 'precondition of the queue running at all.'
		return 1
	fi
	return 0
}
claim_leg 'a unit with no OnFailure warns' it604_verify_warns_when_absent
