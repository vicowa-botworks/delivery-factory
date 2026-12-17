# shellcheck shell=bash
# shellcheck disable=SC2154
# 609-tick-phases-journal.sh -- the supervisor's TICK-PHASES journal line (#149): the owed read side
# of #148's markers. `factory/phase-report.sh --line` answers the report-line; what this leg pins is
# the journaling posture at the end-of-tick zone: a tick whose transcript carries markers journals
# `TICK-PHASES <unit> <report-line>`, a tick that emitted none journals NOTHING, and a record the
# reporter cannot read journals its own line -- because a missing mechanism must never read as a
# quiet tick, which is the two answers collapsing into the same silence #149 exists to keep apart.
#
# What the legs pin:
#   (a) a planted transcript with markers journals the exact report-line the reporter answers for
#       it -- the journal line is the reporter's own output, not a re-derivation;
#   (b) a transcript carrying no marker for the unit journals nothing at all -- the pre-mechanism
#       tick is honestly silent, and a markerless transcript is not a failure;
#   (c) a transcript the reporter cannot read journals `record-unreadable` with the reporter's exit
#       code -- a line a reader can tell apart from (b)'s silence;
#   (d) the shape over the shipped bytes: factory.sh's end-of-tick zone carries the call above the
#       status branch that guards both exits, common.sh carries the helper, and the helper keeps
#       all three postures -- a call site nothing defines, or a helper that collapsed `none` and
#       rc 2 into one silence, reddens here.
#
# Everything runs against fixtures under $work: the journal is a planted FACTORY_LOG directory
# reached in a subshell, so nothing here touches the live journal or a live tick.

d609_work=$work/tp-609
mkdir -p -- "$d609_work"

d609_say() { printf '            %s\n' "$1" >&2; }

# d609_journal <transcript> <unit> <tag> -> the TICK-PHASES lines the planted journal carries for
# <unit>, nothing printed when it carries none. The FACTORY_LOG override lives in the subshell, so
# the suite's own journal is never the one written.
d609_journal() {
	local transcript=$1 unit=$2 tag=$3 logdir
	logdir="$d609_work/log-$tag"
	mkdir -p -- "$logdir"
	( export FACTORY_LOG="$logdir"
	  factory_journal_phases "$unit" "$transcript" ) >/dev/null 2>&1 || true
	[ -f "$logdir/supervisor.log" ] && grep -F "TICK-PHASES $unit " "$logdir/supervisor.log" || true
}

# shellcheck disable=SC2317  # reached from the leg below
d609_markers_journal_the_line() {
	local expected='' line='' n=''
	printf '%s\n' \
		'PHASE d609:1 recon start 100' \
		'PHASE d609:1 recon end 110' \
		'PHASE d609:1 verify start 120' \
		'PHASE d609:1 verify end 150' \
		>"$d609_work/transcript-marked.log"
	# The exact line, computed first and asserted twice: the reporter's own output for this
	# transcript, and the literal a hand-computed pairing gives (recon 100->110, verify 120->150,
	# span 150-100, gaps 50-40). A reporter that drifts reddens the literal; a journaling helper
	# that re-derives instead of carrying the reporter's words reddens the first.
	expected=$("$HERE/phase-report.sh" --line d609:1 "$d609_work/transcript-marked.log") || return 1
	if [ "$expected" = none ]; then
		d609_say 'the planted transcript answered none -- the leg would pin nothing'; return 1
	fi
	if [ "$expected" != 'spans=2 attributed=40s span=50s gaps=10s recon=10s verify=30s' ]; then
		d609_say "the planted transcript answered [$expected], want the exact hand-computed line"; return 1
	fi
	line=$(d609_journal "$d609_work/transcript-marked.log" d609:1 marked)
	case "$line" in
	*"TICK-PHASES d609:1 $expected") ;;
	*)
		d609_say "the journal carries [$line], want a line carrying [TICK-PHASES d609:1 $expected]"
		return 1
		;;
	esac
	n=$(grep -c 'TICK-PHASES' "$d609_work/log-marked/supervisor.log" 2>/dev/null || true)
	if [ "$n" != 1 ]; then
		d609_say "the journal carries $n TICK-PHASES lines for one marked tick, want exactly one"
		return 1
	fi
	return 0
}

# shellcheck disable=SC2317  # reached from the leg below
d609_quiet_tick_is_silent() {
	local line=''
	printf '%s\n' 'nothing here carries a marker' >"$d609_work/transcript-quiet.log"
	printf '%s\n' \
		'PHASE other:1 recon start 100' \
		'PHASE other:1 recon end 110' \
		>"$d609_work/transcript-foreign.log"
	# A transcript with no markers at all: the pre-mechanism tick, honestly silent.
	line=$(d609_journal "$d609_work/transcript-quiet.log" d609:1 quiet)
	[ -z "$line" ] || { d609_say "a markerless transcript journalled [$line], want silence"; return 1; }
	# A transcript carrying only another unit's markers: this unit still answered `none`, so
	# still silence -- the foreign markers belong to a different tick's story.
	line=$(d609_journal "$d609_work/transcript-foreign.log" d609:1 foreign)
	[ -z "$line" ] || { d609_say "a transcript with only another unit's markers journalled [$line], want silence for d609:1"; return 1; }
	return 0
}

# shellcheck disable=SC2317  # reached from the leg below
d609_unreadable_records() {
	local line=''
	line=$(d609_journal "$d609_work/no-such-transcript.log" d609:1 unreadable)
	case "$line" in
	*"TICK-PHASES d609:1 record-unreadable"*exit=2*) ;;
	*)
		d609_say "the unreadable record journalled [$line], want a record-unreadable line naming exit=2"
		return 1
		;;
	esac
	# Distinguishable from the quiet tick's silence two ways over: this line exists where the
	# quiet tick's does not (leg b pins the absence), and it carries no breakdown it never measured.
	case "$line" in
	*spans=*) d609_say 'the unreadable arm printed a breakdown it never measured'; return 1 ;;
	esac
	return 0
}

# shellcheck disable=SC2317  # reached from the leg below
d609_shipped_shape() {
	local call_ln='' status_ln=''
	# The four greps below pin source text, so their patterns stay literal: the `$` in them is
	# what factory.sh and common.sh carry, not something this leg may expand.
	# shellcheck disable=SC2016
	call_ln=$(grep -nF 'factory_journal_phases "$unit" "$log"' "$HERE/factory.sh" | head -1 | cut -d: -f1)
	[ -n "$call_ln" ] || { d609_say 'factory.sh carries no TICK-PHASES call site'; return 1; }
	# shellcheck disable=SC2016
	status_ln=$(grep -nF 'if [ "$status" -eq 0 ]; then' "$HERE/factory.sh" | head -1 | cut -d: -f1)
	[ -n "$status_ln" ] || { d609_say 'the status-branch anchor is gone from factory.sh'; return 1; }
	if [ "$call_ln" -gt "$status_ln" ]; then
		d609_say "the call sits at :$call_ln, below the status branch at :$status_ln -- a ceiling-killed tick would journal no phases"; return 1
	fi
	grep -qF 'factory_journal_phases()' "$HERE/common.sh" || { d609_say 'the helper is gone from common.sh'; return 1; }
	grep -qF 'FACTORY_PHASE_REPORT' "$HERE/common.sh" || { d609_say 'the helper does not resolve the reporter next to common.sh (the suite fixture box re-points FACTORY_DIR at call time)'; return 1; }
	# shellcheck disable=SC2016
	grep -qF '[ "$line" = none ]' "$HERE/common.sh" || { d609_say 'the helper lost its none posture (silence for a markerless tick)'; return 1; }
	grep -qF 'record-unreadable' "$HERE/common.sh" || { d609_say 'the helper lost its unreadable posture (a loud line for rc 2)'; return 1; }
	# shellcheck disable=SC2016
	grep -qF -- '--line "$unit"' "$HERE/common.sh" || { d609_say 'the helper does not ask the reporter for the --line shape'; return 1; }
	return 0
}

dpn_leg '609: markers journal the exact line' \
	'a planted transcript answers TICK-PHASES <unit> <report-line>, the reporter'"'"'s own output' \
	d609_markers_journal_the_line
dpn_leg '609: a markerless tick journals nothing' \
	'a transcript with no marker for the unit journals no line at all -- silence is honest' \
	d609_quiet_tick_is_silent
dpn_leg '609: unreadable journals its own line' \
	'rc 2 journals record-unreadable with the exit code, never the quiet tick'"'"'s silence' \
	d609_unreadable_records
dpn_leg '609: the call site and the helper hold' \
	'factory.sh calls the helper above the status branch; common.sh keeps the three postures' \
	d609_shipped_shape
