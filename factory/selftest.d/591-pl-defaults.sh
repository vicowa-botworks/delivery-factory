# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 591-pl-defaults.sh -- no LIVE harness line names parental-lockout any more (H-0453).
#
# The audit of 3 Dec: the extraction left three instructions (not history) pointing at the
# parent -- the FACTORY_TIMER_UNIT fallback in common.sh, the --name example in install-timer.sh,
# and the REST-fallback example in the issue-check skill. The first is live every status read:
# the installed unit passes no FACTORY_TIMER_UNIT, so the probe asked systemd about a unit only
# the decommissioned parent machine had -- the measured cause of `timer-scheduled -- next=- -`.
# #19 priced this class (a promise that travelled with the page but not its repo, rc=127);
# this leg is the ratchet so it cannot travel back.
#
# What the legs pin:
#   (a) sourcing common.sh with the environment clear reads the delivery-factory unit default;
#   (b) no non-comment line of common.sh / factory.sh / install-timer.sh names the parent --
#       comments, decisions and docs keep the provenance, executables must not keep instructions;
#   (c) the issue-check skill, which units read as procedure, carries no parent example either.

pd591_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

pd591_default_reads_this_repo() {
	local got=''
	got=$(env -u FACTORY_TIMER_UNIT -u FACTORY_ROOT FACTORY_ROOT="$HERE" bash -c \
		'. "$1/common.sh" >/dev/null 2>&1; printf "%s" "$FACTORY_TIMER_UNIT"' _ "$HERE") || {
		pd591_say 'sourcing common.sh failed outright'; return 1; }
	[ "$got" = 'delivery-factory-factory.timer' ] || {
		pd591_say "the timer-unit default is '$got', want delivery-factory-factory.timer"
		pd591_say 'a default is consulted live: the installed unit passes no FACTORY_TIMER_UNIT,'
		pd591_say 'so --status asks systemd whatever this line says (H-0453)'
		return 1; }
	return 0
}

pd591_no_parent_instruction() {
	local f hit bad=''
	for f in common.sh factory.sh install-timer.sh; do
		hit=$(grep -nE 'parental-lockout' "$HERE/$f" | grep -vE '^[0-9]+:[[:space:]]*#' || true)
		[ -z "$hit" ] || bad="$bad$f: $hit"$'\n'
	done
	[ -z "$bad" ] && return 0
	pd591_say 'non-comment lines still instruct the parent box instead of this one:'
	printf '%s' "$bad" | sed '/^$/d;s/^/              /' >&2
	return 1
}

pd591_skill_example_local() {
	local skill
	skill=$(realpath "$HERE/../.opencode/skills/issue-check/SKILL.md") || return 1
	if grep -nE 'parental-lockout' "$skill"; then
		pd591_say 'the issue-check skill aims a copy-paste example at the parent repo --'
		pd591_say 'units read skills as procedure; #19 is the price (H-0453)'
		return 1
	fi
	return 0
}

claim_leg '591: timer-unit default names this repo' pd591_default_reads_this_repo
claim_leg '591: no non-comment harness line names the parent' pd591_no_parent_instruction
claim_leg '591: issue-check skill example is local' pd591_skill_example_local
