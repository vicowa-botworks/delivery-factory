# shellcheck shell=bash
# shellcheck disable=SC2154
# 608-phase-markers.sh -- the phase markers of #148: the emitter prints only the grammar the reader
# can read, the reporter answers the planted transcript to exact numbers, and both refuse what they
# cannot vouch for.
#
# The defect #148 measured: ticks emit no timestamps, so per-phase time attribution needed forensic
# reconstruction -- the only timeline was the mtime of OpenCode's shell-output files, written
# atomically, so completions only and never starts, and a gap between two completions is a model
# turn plus a command, never separable. The repair is a marker line at each phase boundary of the
# tick's own log (factory/phase.sh) and a read side that turns the markers into per-phase durations
# (factory/phase-report.sh); the skill's phase-marker section is where a unit learns to emit them.
#
# What the legs pin:
#   (a) the emitter refuses an unknown phase, a missing FACTORY_TICK_UNIT, a unit carrying a
#       character outside the marker grammar, a bogus boundary, and a wrong arity -- each with
#       nothing on stdout, so a refused marker can never aggregate;
#   (b) the emitter's happy path IS the marker grammar, and the epoch is a clock (within 120s of
#       `date -u +%s`), not a typo -- the caller never types an epoch;
#   (c) the reporter pairs FIFO per (unit, phase) -- a reopened phase is two spans, not one -- and
#       counts open/stray/malformed/foreign/odd as honest counts; a unit the transcript never
#       mentions answers `none`; an unreadable transcript is rc 2 with the reason on stderr, never
#       a silent `none`, because "no markers" and "could not read the record" are different
#       answers;
#   (d) the fast-loop gate (scripts/check-phases.sh) exits 0 on this tree;
#   (e) the wiring: the Makefile carries the check-phases target, its verify recipe line, and the
#       .PHONY entry -- a mechanism nothing invokes is a mechanism nobody uses.
#
# Everything runs against fixtures under $work: the emitter gets the dispatch's attribution env per
# invocation (`FACTORY_TICK_UNIT`), the transcripts are planted by the legs. Nothing here touches a
# live tick, the live journal, or the state home.

d608_work=$work/pm-608
mkdir -p -- "$d608_work"

d608_say() { printf '            %s\n' "$1" >&2; }

# shellcheck disable=SC2317  # reached from the leg below
d608_emitter_refuses() {
	local out rc err
	# An unknown phase is a spelling to fix, not a hole to leave: refuse, name the vocabulary,
	# print no marker.
	rc=0
	out=$(FACTORY_TICK_UNIT=d608:1 "$HERE/phase.sh" bogus start 2>/dev/null) || rc=$?
	[ "$rc" -ne 0 ] || { d608_say 'an unknown phase was accepted'; return 1; }
	[ -z "$out" ] || { d608_say "the refused marker still printed: [$out]"; return 1; }
	err=$(FACTORY_TICK_UNIT=d608:1 "$HERE/phase.sh" bogus start 2>&1 >/dev/null) || true
	case "$err" in
	*recon*decision*implement*verify*push*pr*) ;;
	*) d608_say "the refusal does not name the vocabulary: [$err]"; return 1 ;;
	esac
	# A marker that names no unit names nothing: the dispatch's attribution env is the unit, and
	# `env -u` because the refusal is about this process's env.
	rc=0
	out=$(env -u FACTORY_TICK_UNIT "$HERE/phase.sh" recon start 2>/dev/null) || rc=$?
	[ "$rc" -ne 0 ] || { d608_say 'a missing FACTORY_TICK_UNIT was accepted'; return 1; }
	[ -z "$out" ] || { d608_say "the unit-less marker still printed: [$out]"; return 1; }
	err=$(env -u FACTORY_TICK_UNIT "$HERE/phase.sh" recon start 2>&1 >/dev/null) || true
	case "$err" in
	*FACTORY_TICK_UNIT*) ;;
	*) d608_say "the unit-less refusal does not name the variable: [$err]"; return 1 ;;
	esac
	# A unit carrying a character outside the marker grammar would print a line the reader cannot
	# parse -- six fields, not five -- so it is refused at emission, where the spelling can be
	# fixed, not counted malformed at read time (PR #150's review, point 2).
	rc=0
	out=$(FACTORY_TICK_UNIT='my unit' "$HERE/phase.sh" recon start 2>/dev/null) || rc=$?
	[ "$rc" -ne 0 ] || { d608_say 'a unit with a space was accepted'; return 1; }
	[ -z "$out" ] || { d608_say "the ungrammatical-unit marker still printed: [$out]"; return 1; }
	err=$(FACTORY_TICK_UNIT='my unit' "$HERE/phase.sh" recon start 2>&1 >/dev/null) || true
	case "$err" in
	*FACTORY_TICK_UNIT*) ;;
	*) d608_say "the unit-charset refusal does not name the variable: [$err]"; return 1 ;;
	esac
	# The boundary is a word, not a mood; and the arity is two, not one or three.
	rc=0
	out=$(FACTORY_TICK_UNIT=d608:1 "$HERE/phase.sh" recon middle 2>/dev/null) || rc=$?
	[ "$rc" -ne 0 ] || { d608_say 'a bogus boundary was accepted'; return 1; }
	[ -z "$out" ] || { d608_say "the bogus boundary still printed: [$out]"; return 1; }
	rc=0
	out=$(FACTORY_TICK_UNIT=d608:1 "$HERE/phase.sh" recon 2>/dev/null) || rc=$?
	[ "$rc" -ne 0 ] || { d608_say 'a one-argument call was accepted'; return 1; }
	[ -z "$out" ] || { d608_say "the one-argument call still printed: [$out]"; return 1; }
	return 0
}

# shellcheck disable=SC2317  # reached from the leg below
d608_emitter_grammar() {
	local line epoch now
	line=$(FACTORY_TICK_UNIT=d608:1 "$HERE/phase.sh" recon start)
	case "$line" in
	'PHASE d608:1 recon start '*) ;;
	*) d608_say "the start marker is not the grammar: [$line]"; return 1 ;;
	esac
	line=$(FACTORY_TICK_UNIT=d608:1 "$HERE/phase.sh" pr end)
	case "$line" in
	'PHASE d608:1 pr end '*) ;;
	*) d608_say "the end marker is not the grammar: [$line]"; return 1 ;;
	esac
	# The epoch is stamped here, never typed by the caller: it is a clock within 120s of now, and
	# a hand-typed epoch would be a hallucination with a timestamp.
	epoch=${line##* }
	case "$epoch" in
	*[!0-9]*) d608_say "the marker stamped a non-epoch: [$epoch]"; return 1 ;;
	esac
	now=$(date -u +%s)
	if [ $((now - epoch)) -gt 120 ] || [ $((epoch - now)) -gt 120 ]; then
		d608_say "the marker's epoch is more than 120s from now: $epoch"
		return 1
	fi
	return 0
}

# shellcheck disable=SC2317  # reached from the leg below
d608_reporter_pairs_and_refuses() {
	local line rc out err
	# The planted transcript, epoch for epoch the one scripts/check-phases.sh plants: recon
	# 100->110; implement reopened without an end (120 and 130 open, 145 and 200 close them FIFO);
	# verify left open; a stray pr end at 999, which is also the last marker, so the span runs to
	# it; a quoted placeholder that must count as malformed; another unit's marker that must count
	# as foreign.
	printf '%s\n' \
		'PHASE fixture:1 recon start 100' \
		'PHASE fixture:1 recon end 110' \
		'PHASE fixture:1 implement start 120' \
		'PHASE fixture:1 implement start 130' \
		'PHASE fixture:1 implement end 145' \
		'PHASE fixture:1 implement end 200' \
		'PHASE fixture:1 verify start 210' \
		'PHASE fixture:1 pr end 999' \
		'PHASE fixture:1 <phase> <start|end> <epoch-utc>' \
		'PHASE other:1 recon start 500' >"$d608_work/transcript.log"
	line=$("$HERE/phase-report.sh" --line fixture:1 "$d608_work/transcript.log")
	if [ "$line" != 'spans=3 attributed=105s span=899s gaps=794s recon=10s implement=95s open=1 stray=1 malformed=1 foreign=1' ]; then
		d608_say "the planted transcript answered [$line]"
		return 1
	fi
	# FIFO is the pairing: a phase reopened without an end is two spans (120<->145 and 130<->200),
	# never LIFO and never a merge of the two.
	# The unit the transcript never mentions answers `none`, at rc 0.
	line=$("$HERE/phase-report.sh" --line nobody:1 "$d608_work/transcript.log") || return 1
	[ "$line" = 'none' ] || { d608_say "an unknown unit answered [$line], want none"; return 1; }
	# The human report carries the same numbers, per phase, with the open start named by its epoch.
	out=$("$HERE/phase-report.sh" "$d608_work/transcript.log") || return 1
	printf '%s\n' "$out" | grep -q 'PHASES unit=fixture:1 markers=8 spans=3' || {
		d608_say 'the human report lost the per-unit header'; return 1; }
	printf '%s\n' "$out" | grep -q 'recon spans=1 seconds=10' || {
		d608_say 'the human report lost the recon span'; return 1; }
	printf '%s\n' "$out" | grep -q 'implement spans=2 seconds=95' || {
		d608_say 'the human report lost the reopened implement span'; return 1; }
	printf '%s\n' "$out" | grep -q 'attributed=105s span=899s gaps=794s open=1 stray=1 odd=0' || {
		d608_say 'the human report lost the summary line'; return 1; }
	printf '%s\n' "$out" | grep -q 'open phases: verify@210' || {
		d608_say 'the human report lost the open start'; return 1; }
	printf '%s\n' "$out" | grep -q 'malformed=1 (transcript-wide' || {
		d608_say 'the human report lost the malformed count'; return 1; }
	# A clock step (an end earlier than its start) counts `odd` and contributes 0s, never a
	# negative span.
	printf '%s\n' 'PHASE fixture:1 recon start 200' 'PHASE fixture:1 recon end 100' \
		>"$d608_work/clockstep.log"
	line=$("$HERE/phase-report.sh" --line fixture:1 "$d608_work/clockstep.log")
	if [ "$line" != 'spans=1 attributed=0s span=100s gaps=100s recon=0s odd=1' ]; then
		d608_say "the clock-step fixture answered [$line]"
		return 1
	fi
	# An unreadable transcript is a refusal: rc 2, nothing on stdout, the reason on stderr. A
	# silent `none` here would read "no markers" as "could not read the record".
	rc=0
	out=$("$HERE/phase-report.sh" --line fixture:1 "$d608_work/no-such.log" 2>"$d608_work/err") || rc=$?
	[ "$rc" = 2 ] || { d608_say "an unreadable transcript answered rc=$rc, want 2"; return 1; }
	[ -z "$out" ] || { d608_say "the refusal still printed a report: [$out]"; return 1; }
	err=$(cat "$d608_work/err")
	case "$err" in
	*'cannot read the transcript'*) ;;
	*) d608_say "the refusal does not name the transcript: [$err]"; return 1 ;;
	esac
	return 0
}

# shellcheck disable=SC2317  # reached from the leg below
d608_gate_script_holds() {
	local out rc
	rc=0
	out=$(bash "$HERE/../scripts/check-phases.sh") || rc=$?
	[ "$rc" = 0 ] || { d608_say "the fast-loop gate exited $rc on this tree"; return 1; }
	case "$out" in
	*'check-phases: ok'*) ;;
	*) d608_say "the gate lost its ok line: [$out]"; return 1 ;;
	esac
	return 0
}

# shellcheck disable=SC2317  # reached from the leg below
d608_recipe_is_wired() {
	local mk=$HERE/../Makefile
	[ -f "$mk" ] || { d608_say 'no Makefile to wire'; return 1; }
	grep -q '^check-phases:' "$mk" || { d608_say 'the Makefile carries no check-phases target'; return 1; }
	grep -q 'bash scripts/check-phases.sh' "$mk" || { d608_say 'the Makefile never invokes the gate'; return 1; }
	grep -q '^\.PHONY:.*check-phases' "$mk" || { d608_say 'check-phases is missing from .PHONY'; return 1; }
	# The verify recipe itself carries the gate, not only the fast-loop target: a mechanism that
	# only runs when someone remembers the target is a mechanism the queue can grow around.
	awk '/^verify:/ {inv=1; next} inv && /^$/ {inv=0} inv && /bash scripts\/check-phases\.sh/ {found=1} END {exit !found}' "$mk" || {
		d608_say 'verify does not run the phase gate'; return 1; }
	return 0
}

dpn_leg '608: the emitter refuses what it cannot vouch for' \
	'unknown phase, missing unit, ungrammatical unit, bogus boundary and wrong arity all refuse with no marker' \
	d608_emitter_refuses
dpn_leg '608: the emitter'"'"'s marker is the grammar' \
	'the happy path prints PHASE <unit> <phase> <start|end> <epoch> and the epoch is a clock' \
	d608_emitter_grammar
dpn_leg '608: the reporter pairs, counts, and refuses' \
	'the planted transcript answers the exact journal line; unreadable is rc 2, never a silent none' \
	d608_reporter_pairs_and_refuses
dpn_leg '608: the fast-loop gate holds on this tree' \
	'scripts/check-phases.sh exits 0 with its ok line' \
	d608_gate_script_holds
dpn_leg '608: the recipe is wired' \
	'the Makefile carries the target, the verify recipe line, and the .PHONY entry' \
	d608_recipe_is_wired
