# shellcheck shell=bash
# shellcheck disable=SC2154,SC2317
# 598-regen-loss-journalled.sh -- a unit regeneration journals what the overwrite costs (#81).
#
# The measurement of 3 Dec: the tick ceilings were raised on the installed unit at 03:1xZ
# (FACTORY_TICK_TIMEOUT=14400, FACTORY_BUDGET=14460, TimeoutStartSec=28920, read back from
# systemd), the unit was regenerated from the generator at 13:18:41Z after a harness
# fast-forward, and the next dispatch carried the literal 2700 again -- a four-hour ruling
# silently back to 45 minutes, with no word anywhere in the journal naming the values lost.
# #81's three repairs are three arms of this file: the drop-in is documentation (docs/factory.md),
# the generator now takes the ceiling pair as install-time inputs, and the write path journals
# every assignment the overwrite does not carry over unchanged.
#
# What the legs pin:
#   (a) the render carries the ceiling pair at the values common.sh resolves;
#   (b) a tuned shell's values survive a reinstall -- repair 2 in the issue's own words;
#   (c) the write path journals UNIT-ENV-CHANGED per moved value, the measured trio verbatim,
#       and an overwrite that changes nothing is silent;
#   (d) a name the generator never writes is UNIT-ENV-LOST, naming its value;
#   (e) an unreadable old unit answers UNIT-ENV-UNKNOWN, because a failed read is not evidence
#       of a clean overwrite (#228's polarity);
#   (f) the belt control, the H-0184 shape: with both sentences rewritten away in the COPY of
#       common.sh the fixture sources, the same fixture installs and journals nothing -- so
#       every line above is witnessed by the arm that prints it.

k598_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

# Fixture paths. $work is the suite's throwaway root (selftest.sh); every byte this file writes is
# under it, so the leg touches neither the operator's units nor the harness tree. The journal is
# where the real write path logs (FACTORY_LOG/supervisor.log), and k598_count reads it.
k598_root=$work/regen598
k598_units=$k598_root/units
k598_log=$k598_root/log
k598_journal=$k598_log/supervisor.log
k598_stub=$k598_root/stub

k598_env_value() { # <unit file> <NAME> -> the value on the Environment=NAME= line
	awk -v n="$2" 'index($0, "Environment=" n "=") == 1 { print substr($0, length("Environment=" n "=") + 1); exit }' "$1"
}

k598_count() { # <pattern> -> how many journal lines carry it; 0 when the journal is absent
	local n
	n=$(grep -c -- "$1" "$k598_journal" 2>/dev/null) || true
	printf '%s\n' "${n:-0}"
}

k598_setup() {
	rm -rf -- "$k598_root" || return 1
	mkdir -p -- "$k598_units" "$k598_log" "$k598_root/ledger" "$k598_root/run" "$k598_stub" || return 1
	# The generator runs from the fixture tree so the control below can swap the common.sh it
	# sources -- install-timer.sh sources common.sh from its OWN directory, so both live together.
	cp -- "$HERE/install-timer.sh" "$gen_tree/factory/install-timer.sh" || return 1
	# The install asks a manager to reload and enable, and loginctl about linger; none of that is
	# this box's business, so the stubs answer and nothing reaches a real systemd.
	printf '#!/bin/sh\nexit 0\n' >"$k598_stub/systemctl" || return 1
	printf '#!/bin/sh\nprintf "yes\\n"\n' >"$k598_stub/loginctl" || return 1
	chmod +x -- "$k598_stub/systemctl" "$k598_stub/loginctl" || return 1
	return 0
}

k598_install() { # the real write path against the fixture; the journal is $k598_journal
	local -a scrub=(); local v
	for v in "${!FACTORY_@}"; do scrub+=(-u "$v"); done
	env ${scrub[@]+"${scrub[@]}"} \
		PATH="$gen_stub:$k598_stub:$PATH" \
		FACTORY_ROOT="$gen_tree" \
		FACTORY_DIR="$gen_tree/factory" \
		FACTORY_REPO='plock/plock' \
		FACTORY_REVIEWER='reviewer-other' \
		FACTORY_REVIEWER_TEAM='workers' \
		FACTORY_UNITS_DIR="$k598_units" \
		FACTORY_LOG="$k598_log" \
		FACTORY_LEDGER="$k598_root/ledger" \
		FACTORY_RUN="$k598_root/run" \
		bash "$gen_tree/factory/install-timer.sh" --install >>"$k598_root/install-out" 2>&1
}

k598_tune() { # plant the 3 Dec hand tuning, verbatim, on the installed unit
	sed -i -e 's/^Environment=FACTORY_TICK_TIMEOUT=.*/Environment=FACTORY_TICK_TIMEOUT=14400/' \
		-e 's/^Environment=FACTORY_BUDGET=.*/Environment=FACTORY_BUDGET=14460/' \
		-e 's/^TimeoutStartSec=.*/TimeoutStartSec=28920/' -- "$k598_units/plock-factory.service"
}

k598_render_carries_the_pair() {
	local want got_t got_b start want_t want_b
	want=$(
		unset FACTORY_TICK_TIMEOUT FACTORY_BUDGET
		# shellcheck disable=SC2034  # read by the sourced common.sh at source time, not by this subshell
		FACTORY_ROOT="$HERE"
		# shellcheck disable=SC1091
		. "$HERE/common.sh" >/dev/null 2>&1
		printf '%s %s\n' "$FACTORY_TICK_TIMEOUT" "$FACTORY_BUDGET"
	) || {
		k598_say 'sourcing common.sh for the shipped defaults failed'; return 1; }
	want_t=${want%% *}
	want_b=${want##* }
	# gen_dry_run scrubs every FACTORY_* (H-0461), so this render answers the shipped defaults.
	gen_dry_run "$HERE/install-timer.sh" || {
		k598_say "the clean render exited nonzero: $(sed -n '1,2p' "$gen_err")"; return 1; }
	gen_split
	got_t=$(k598_env_value "$gen_svc" FACTORY_TICK_TIMEOUT)
	got_b=$(k598_env_value "$gen_svc" FACTORY_BUDGET)
	if [ "$got_t" != "$want_t" ] || [ "$got_b" != "$want_b" ]; then
		k598_say "the render carries TICK_TIMEOUT='$got_t' BUDGET='$got_b', common.sh resolves '$want_t'/'$want_b'"
		k598_say 'the ceiling pair is what #81 repaired: the unit is the environment a pass runs in'
		return 1
	fi
	start=$(deadline_value "$gen_svc" TimeoutStartSec)
	is_a_number "$start" || { k598_say "TimeoutStartSec is '$start', not a number"; return 1; }
	if [ "$start" -le "$want_b" ]; then
		k598_say "TimeoutStartSec=$start does not clear the budget $want_b; the derivation must follow FACTORY_BUDGET"
		return 1
	fi
	return 0
}

k598_tuned_shell_survives() {
	gen_dry_run "$HERE/install-timer.sh" FACTORY_TICK_TIMEOUT=14400 FACTORY_BUDGET=14460 || {
		k598_say "the tuned render exited nonzero: $(sed -n '1,2p' "$gen_err")"; return 1; }
	gen_split
	local got_t got_b start
	got_t=$(k598_env_value "$gen_svc" FACTORY_TICK_TIMEOUT)
	got_b=$(k598_env_value "$gen_svc" FACTORY_BUDGET)
	if [ "$got_t" != 14400 ] || [ "$got_b" != 14460 ]; then
		k598_say "a tuned shell rendered TICK_TIMEOUT='$got_t' BUDGET='$got_b', want 14400/14460"
		k598_say 'repair 2 of #81: a re-install from a tuned shell keeps the tuning'
		return 1
	fi
	start=$(deadline_value "$gen_svc" TimeoutStartSec)
	is_a_number "$start" || { k598_say "TimeoutStartSec is '$start', not a number"; return 1; }
	if [ "$start" -le 14460 ]; then
		k598_say "TimeoutStartSec=$start does not clear the tuned budget 14460"
		return 1
	fi
	return 0
}

k598_regen_journals_the_loss() {
	local svc=$k598_units/plock-factory.service before new_t new_b new_start
	k598_setup || { k598_say 'the fixture could not be set up'; return 1; }
	# The new values are read off a clean render, not spelled here: the ceiling formula has moved
	# before (46db3a1, #86) and a hardcoded number is the stale shape 592 named. The render is
	# independent of the fixture -- it runs the shipped generator against the armed fixture tree and
	# writes nothing -- so it can happen before the installs below.
	gen_dry_run "$HERE/install-timer.sh" || {
		k598_say "the clean render exited nonzero: $(sed -n '1,2p' "$gen_err")"; return 1; }
	gen_split
	new_t=$(k598_env_value "$gen_svc" FACTORY_TICK_TIMEOUT)
	new_b=$(k598_env_value "$gen_svc" FACTORY_BUDGET)
	new_start=$(deadline_value "$gen_svc" TimeoutStartSec)
	# 1. the first install: nothing on disk, so nothing to lose. The journal carries the install
	#    and not one UNIT-ENV line.
	k598_install || { k598_say "the first install failed: $(tail -3 "$k598_root/install-out")"; return 1; }
	if [ "$(k598_count 'TIMER-INSTALLED')" != 1 ]; then
		k598_say 'the first install did not journal TIMER-INSTALLED'; return 1; fi
	if [ "$(k598_count 'UNIT-ENV-')" != 0 ]; then
		k598_say 'the first install journalled a loss with nothing on disk to lose:'
		grep 'UNIT-ENV-' "$k598_journal" | sed 's/^/              /' >&2; return 1; fi
	if [ "$(k598_env_value "$svc" FACTORY_TICK_TIMEOUT)" != "$new_t" ]; then
		k598_say 'the installed unit does not carry the default ceiling, so the tuning below would not be a change'; return 1; fi
	# 2. the 3 Dec hand tuning, verbatim: the trio raised on the installed unit.
	k598_tune || { k598_say 'the hand tuning could not be planted'; return 1; }
	# 3. the reinstall the reconcile arm performs. Three values moved, so the journal carries
	#    three CHANGED lines, each naming the value it cost.
	k598_install || { k598_say "the reinstall failed: $(tail -3 "$k598_root/install-out")"; return 1; }
	if [ "$(k598_count 'TIMER-INSTALLED')" != 2 ]; then
		k598_say 'the reinstall did not journal TIMER-INSTALLED'; return 1; fi
	if [ "$(k598_count 'UNIT-ENV-CHANGED ')" != 3 ]; then
		k598_say "the overwrite moved three values and journalled $(k598_count 'UNIT-ENV-CHANGED ') CHANGED lines:"
		grep 'UNIT-ENV-' "$k598_journal" | sed 's/^/              /' >&2; return 1; fi
	if ! grep -qF "name=FACTORY_TICK_TIMEOUT old=14400 new=$new_t" "$k598_journal" ||
		! grep -qF "name=FACTORY_BUDGET old=14460 new=$new_b" "$k598_journal"; then
		k598_say "the CHANGED lines do not name the moved values (want old=14400 new=$new_t and old=14460 new=$new_b):"
		grep 'UNIT-ENV-' "$k598_journal" | sed 's/^/              /' >&2; return 1; fi
	if ! grep -qF "name=TimeoutStartSec old=28920 new=$new_start" "$k598_journal"; then
		k598_say "the TimeoutStartSec line does not name old=28920 new=$new_start:"
		grep 'UNIT-ENV-' "$k598_journal" | sed 's/^/              /' >&2; return 1; fi
	# And the file itself is back to the defaults: the overwrite really happened, the journal
	# names the cost instead of hiding it.
	if [ "$(k598_env_value "$svc" FACTORY_TICK_TIMEOUT)" != "$new_t" ] ||
		[ "$(k598_env_value "$svc" FACTORY_BUDGET)" != "$new_b" ]; then
		k598_say 'the unit did not come back to the defaults, so the overwrite did not happen'; return 1; fi
	# 4. the overwrite that changes nothing is silent -- a reinstall from the same environment.
	before=$(k598_count 'UNIT-ENV-')
	k598_install || { k598_say "the no-op reinstall failed: $(tail -3 "$k598_root/install-out")"; return 1; }
	if [ "$(k598_count 'UNIT-ENV-')" != "$before" ]; then
		k598_say 'a no-op overwrite journalled a loss, so the silence claim above means nothing'; return 1; fi
	if [ "$(k598_count 'TIMER-INSTALLED')" != 3 ]; then
		k598_say 'the no-op reinstall did not journal TIMER-INSTALLED'; return 1; fi
	return 0
}

k598_lost_names_its_value() {
	local svc=$k598_units/plock-factory.service
	k598_setup || { k598_say 'the fixture could not be set up'; return 1; }
	k598_install || { k598_say "the first install failed: $(tail -3 "$k598_root/install-out")"; return 1; }
	# A hand line the generator never writes: the overwrite drops it, and the journal must say
	# which name and which value went -- the loss is the fact, not the name.
	sed -i '/^Environment=PWD=/a Environment=FACTORY_EXTRA=1' -- "$svc" || {
		k598_say 'the extra line could not be planted'; return 1; }
	k598_install || { k598_say "the reinstall failed: $(tail -3 "$k598_root/install-out")"; return 1; }
	if [ "$(k598_count 'UNIT-ENV-LOST ')" != 1 ]; then
		k598_say "the dropped name did not produce one LOST line: $(k598_count 'UNIT-ENV-') UNIT-ENV lines total"
		grep 'UNIT-ENV-' "$k598_journal" | sed 's/^/              /' >&2; return 1; fi
	if ! grep -qF 'name=FACTORY_EXTRA value=1' "$k598_journal"; then
		k598_say 'the LOST line does not name the value that went:'
		grep 'UNIT-ENV-' "$k598_journal" | sed 's/^/              /' >&2; return 1; fi
	if grep -q '^Environment=FACTORY_EXTRA=' "$svc"; then
		k598_say 'the extra line survived the overwrite, so nothing was lost and the leg proves nothing'; return 1; fi
	return 0
}

k598_unreadable_is_unknown() {
	local d=$work/regen598-dir out=''
	# A directory at the unit path, not `chmod 000`: root ignores a mode, and a leg that only
	# goes red for non-root reads green in a container -- the fixture choice the #377 legs made
	# for the generator side, here for the installed unit.
	mkdir -p -- "$d" || return 1
	out=$(factory_unit_regen_lines "$d" </dev/null) || out=''
	rmdir -- "$d" || k598_say "the directory fixture could not be removed: $d"
	if ! printf '%s\n' "$out" | grep -q '^UNIT-ENV-UNKNOWN '; then
		k598_say "the directory-at-the-unit-path answered: '$out'"
		k598_say 'a failed read is not evidence of a clean overwrite (#228'"'"'s polarity, #81)'
		return 1
	fi
	return 0
}

k598_control_belt() {
	local src=$HERE/common.sh copy=$gen_tree/factory/common.sh n_src n_copy
	k598_setup || { k598_say 'the fixture could not be set up'; return 1; }
	# Rewrite BOTH sentences away in the copy the fixture sources, verify the rewrite landed
	# before believing it, then run the same lossy fixture against the copy. Two things are
	# proved at once: the lines above come from that arm, and the fixture really was lossy (a
	# fixture that never was would leave this control agreeing with the leg -- which is why the
	# rewritten run must still print the ARM-DELETED sentences: the arm ran, with something to
	# say, and only its vocabulary changed).
	sed -e 's/UNIT-ENV-CHANGED/UNIT-ENV-ARM-DELETED/g' -e 's/UNIT-ENV-LOST/UNIT-ENV-ARM-DELETED/g' \
		"$src" >"$copy" || {
		k598_say 'the control copy could not be written'
		cp -- "$src" "$copy" || k598_say 'and the shipped bytes could not be put back'
		return 1; }
	n_src=$(grep -c 'UNIT-ENV-CHANGED\|UNIT-ENV-LOST' "$src" || true)
	n_copy=$(grep -c 'UNIT-ENV-CHANGED\|UNIT-ENV-LOST' "$copy" || true)
	if [ "$n_src" -lt 1 ] || [ "$n_copy" != 0 ]; then
		k598_say "the rewrite did not land: the shipped common.sh carries $n_src, the copy $n_copy"
		cp -- "$src" "$copy" || k598_say 'and the shipped bytes could not be put back'
		return 1
	fi
	k598_install || { k598_say "the first install failed: $(tail -3 "$k598_root/install-out")"; cp -- "$src" "$copy"; return 1; }
	k598_tune || { k598_say 'the hand tuning could not be planted'; cp -- "$src" "$copy"; return 1; }
	k598_install || { k598_say "the reinstall failed: $(tail -3 "$k598_root/install-out")"; cp -- "$src" "$copy"; return 1; }
	cp -- "$src" "$copy" || k598_say 'the control could not put the shipped common.sh back'
	if [ "$(k598_count 'TIMER-INSTALLED')" != 2 ]; then
		k598_say 'the rewritten copy broke the install itself, so its silence is a sourcing failure'; return 1; fi
	if [ "$(k598_count 'UNIT-ENV-CHANGED ')" != 0 ] || [ "$(k598_count 'UNIT-ENV-LOST ')" != 0 ]; then
		k598_say 'the original sentences survived the rewrite, so some other arm is answering:'
		grep 'UNIT-ENV-' "$k598_journal" | sed 's/^/              /' >&2; return 1; fi
	if [ "$(k598_count 'UNIT-ENV-ARM-DELETED ')" = 0 ]; then
		k598_say 'the rewritten arm printed nothing on a fixture that loses three values, so the'
		k598_say 'silence above is an arm that never ran, not an arm whose vocabulary changed'
		return 1; fi
	return 0
}

claim_leg '598: the render carries the ceiling pair' k598_render_carries_the_pair
claim_leg '598: a tuned shell survives a reinstall' k598_tuned_shell_survives
claim_leg '598: the overwrite journals the loss' k598_regen_journals_the_loss
claim_leg '598: a dropped name is LOST with value' k598_lost_names_its_value
claim_leg '598: an unreadable old unit is UNKNOWN' k598_unreadable_is_unknown
claim_leg '598: belt control: arm deleted, silent' k598_control_belt