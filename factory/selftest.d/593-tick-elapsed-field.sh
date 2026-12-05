# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 593-tick-elapsed-field.sh -- every terminal TICK line carries the seconds the turn MEASURED, or
# says `elapsed=unknown` when the turn never began (#28).
#
# The defect (#28, filed against the box's own supervisor.log): no terminal tick event carries a
# duration, so every row-cost figure a hand-off quotes is re-derived by hand from two stamps, and the
# one duration-shaped string on a terminal line is the CONFIGURED ceiling (`the 2700s ceiling`), not a
# measurement -- the hand-off has been carrying its own correction ("the exit=124 tick on this row ran
# 496 s, not 2,700") for two units. The fix stamps `FACTORY_TICK_STARTED` at the `TICK-START` line,
# empties it on every `factory_tick` entry, and carries `$(factory_tick_elapsed)` -- the helper
# prints the whole `elapsed=` field, so the call sites spell it bare -- on the four terminal verbs -- DONE, FAILED, SKIPPED, UNCHECKED -- in both files that emit them. The trap #28
# names: `TICK-START` is not written on every path, so the field must answer `elapsed=unknown` where
# no start was seen, never a silent zero -- or the arm that once dispatched without claiming becomes
# the arm that silently reports zero.
#
# What the legs pin, and the polarities:
#   (a) the helper's two arms, called directly: an empty stamp reads `elapsed=unknown`, and a stamp
#       three seconds old reads `elapsed=3s` (4s is honest under the truncation race between the two
#       `date` reads);
#   (b) the fail family, a real dispatch: `TICK-FAILED` carries a MEASURED field beside the untouched
#       ceiling sentence, and the healthy unit's `TICK-DONE` carries one too;
#   (c) the ceiling family, the 124 arm: the tick dies at the 5s ceiling and the line carries BOTH the
#       verbatim ceiling sentence H-0291 earned and a measured elapsed of at least 5 -- the two facts
#       #28 says belong side by side, the sentence not reworded;
#   (d) the unknown family: a unit whose worktree cannot be built never reaches `TICK-START`, and its
#       `TICK-SKIPPED` reads `elapsed=unknown` while the OTHER unit's `TICK-DONE` still measures --
#       the pre-start path says unknown, it does not report zero;
#   (e) the shape, over the shipped bytes: every terminal emit of the four verbs in both files carries
#       the field, the stamp is written at `TICK-START` and emptied at entry, and the helper keeps both
#       arms. This is the completeness pin -- (b) to (d) are three of the nine emit sites.
#
# The fixture knobs are the proc family's own (PROC_TICK_FAILS / PROC_TICK_HANGS), so each run is a
# real dispatch of the shipped supervisor over the fixture queue, not a fabricated journal line.
sp593_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

# sp593_elapsed <line> -> the value of the elapsed field, empty when the line carries no field. The
# regex takes the FIRST `elapsed=Ns` on the line, which is the shipped field: a reason tail quoted
# from a tick's log could carry the word, and the field sits before the `::` separator.
sp593_elapsed() {
	[[ "$1" =~ elapsed=([0-9]+)s ]] && printf '%s' "${BASH_REMATCH[1]}"
}

# ---- (a) the helper's two arms. The suite sources common.sh itself, so the shipped helper is
# already defined here; this leg calls it and nothing else.
sp593_helper() {
	local bad='' v=''
	FACTORY_TICK_STARTED=''
	[ "$(factory_tick_elapsed)" = 'elapsed=unknown' ] ||
		bad="the empty-stamp arm printed $(factory_tick_elapsed), want elapsed=unknown"
	FACTORY_TICK_STARTED=$(( $(date -u +%s) - 3 ))
	v=$(factory_tick_elapsed)
	if [[ ! "$v" =~ ^elapsed=([0-9]+)s$ ]]; then
		sp593_say "the three-second stamp printed $v, want elapsed=3s (4s under truncation)"
		return 1
	fi
	if [ "${BASH_REMATCH[1]}" -lt 3 ] || [ "${BASH_REMATCH[1]}" -gt 4 ]; then
		sp593_say "the three-second stamp printed elapsed=${BASH_REMATCH[1]}s, outside 3..4"
		return 1
	fi
	FACTORY_TICK_STARTED=''
	[ -z "$bad" ] || sp593_say "$bad"
	[ -z "$bad" ]
}
claim_leg 'helper: unknown empty, measured dated' sp593_helper

# ---- (b) the fail family: unit A's session exits 1, unit B runs clean. Both terminal lines must
# carry a measured field, and the ceiling sentence must still be on the failure line -- #28 says the
# ceiling and the elapsed are two facts and the line carries both.
sp593_fail_family() {
	local bad='' line='' v=''
	proc_new el593-f
	proc_tick_fails=unclaimed:900
	proc_run el593-f
	proc_tick_fails=''
	line=$(proc_journal_line "$proc_journal" 'TICK-FAILED unclaimed:900')
	if [ -z "$line" ]; then
		sp593_say "the fail family journalled no TICK-FAILED for unclaimed:900:"
		sed 's/^/              /' "$proc_journal" | cut -c1-150 >&2
		return 1
	fi
	[[ "$line" == *'exit=1 ('* ]] || bad="the failing line is not the exit=1 arm: $line"
	[[ "$line" == *'(not a ceiling death'* ]] || bad="${bad:+$bad; }the ceiling sentence moved off the line: $line"
	v=$(sp593_elapsed "$line")
	[ -n "$v" ] || bad="${bad:+$bad; }the TICK-FAILED line carries no measured elapsed field: $line"
	if [ -n "$v" ] && [ "$v" -ge 120 ]; then
		bad="${bad:+$bad; }elapsed=${v}s on an instant death -- the stamp is not this unit's turn"
	fi
	line=$(proc_journal_line "$proc_journal" 'TICK-DONE unclaimed:901')
	if [ -z "$line" ]; then
		bad="${bad:+$bad; }the healthy unit journalled no TICK-DONE"
	else
		v=$(sp593_elapsed "$line")
		[ -n "$v" ] || bad="${bad:+$bad; }the TICK-DONE line carries no measured elapsed field: $line"
	fi
	[ -n "$bad" ] && sp593_say "$bad"
	[ -z "$bad" ]
}
claim_leg 'fail family: measured elapsed on both' sp593_fail_family

# ---- (c) the ceiling family, the 124 arm: the session sleeps under default TERM handling, so the
# ceiling fires and the tick dies of it. The verbatim sentence must survive beside a measured elapsed
# of at least the ceiling -- the number the hand-off used to re-derive by hand (#28's 496s correction).
sp593_ceiling_family() {
	local bad='' line='' v=''
	proc_new el593-c
	proc_tick_hangs=unclaimed:900
	proc_tick_timeout=5
	proc_pass_timeout=30
	proc_run el593-c
	proc_tick_hangs=''
	proc_tick_timeout=''
	proc_pass_timeout=''
	line=$(proc_journal_line "$proc_journal" 'TICK-FAILED unclaimed:900')
	if [ -z "$line" ]; then
		sp593_say "the hang fixture died without a TICK-FAILED line:"
		sed 's/^/              /' "$proc_journal" | cut -c1-150 >&2
		return 1
	fi
	[[ "$line" == *'exit=124'* ]] || bad="the hung tick did not die at the ceiling as 124: $line"
	[[ "$line" == *'the 5s ceiling: TERM landed at it and the tick died'* ]] ||
		bad="${bad:+$bad; }the verbatim ceiling sentence moved: $line"
	v=$(sp593_elapsed "$line")
	[ -n "$v" ] || bad="${bad:+$bad; }no measured elapsed beside the ceiling sentence: $line"
	if [ -n "$v" ] && { [ "$v" -lt 5 ] || [ "$v" -ge 60 ]; }; then
		bad="${bad:+$bad; }elapsed=${v}s outside 5..59 for a death at the 5s ceiling"
	fi
	[ -n "$bad" ] && sp593_say "$bad"
	[ -z "$bad" ]
}
claim_leg 'ceiling family: elapsed beside 124 note' sp593_ceiling_family

# ---- (d) the unknown family: the worktree path exists as a plain file, so `git worktree add`
# refuses and the unit is TICK-SKIPPED before `TICK-START` -- the path #28 names. The field must say
# unknown there, and the unit behind the blocked one must still measure from its own start.
sp593_unknown_family() {
	local bad='' line='' v=''
	proc_new el593-u
	printf 'a file where a worktree directory belongs\n' >"$proc_trees/issue-900"
	proc_run el593-u
	rm -f "$proc_trees/issue-900"
	line=$(proc_journal_line "$proc_journal" 'TICK-SKIPPED unclaimed:900')
	if [ -z "$line" ]; then
		sp593_say "the blocked worktree journalled no TICK-SKIPPED for unclaimed:900:"
		sed 's/^/              /' "$proc_journal" | cut -c1-150 >&2
		return 1
	fi
	[[ "$line" == *'elapsed=unknown'* ]] || bad="the pre-start SKIPPED line measures instead of saying unknown: $line"
	[[ "$line" == *'no worktree for issue-900'* ]] || bad="${bad:+$bad; }the skip lost its reason: $line"
	if grep -q 'TICK-START unclaimed:900' "$proc_journal"; then
		bad="${bad:+$bad; }the skipped unit reached TICK-START, so this fixture is not the pre-start path"
	fi
	line=$(proc_journal_line "$proc_journal" 'TICK-DONE unclaimed:901')
	if [ -z "$line" ]; then
		bad="${bad:+$bad; }the healthy unit behind the blocked one journalled no TICK-DONE"
	else
		v=$(sp593_elapsed "$line")
		[ -n "$v" ] || bad="${bad:+$bad; }the TICK-DONE line carries no measured field: $line"
	fi
	[ -n "$bad" ] && sp593_say "$bad"
	[ -z "$bad" ]
}
claim_leg 'unknown family: pre-start reads unknown' sp593_unknown_family

# ---- (e) the shape over the shipped bytes: (b) to (d) witness three of the emit sites, this leg
# counts them all. Every terminal emit of the four verbs in both files carries the field, and so do
# the two other terminal verdicts (TICK-CLOSED, TICK-UNDELIVERED). The dispatch-skip line (case 6,
# "keeps its row in the queue") is pinned as the boundary and must NOT carry the field: no tick ran
# for it, and the only stamp it could read is the previous unit's. The stamp is written at
# `TICK-START` and emptied at `factory_tick` entry; the helper keeps both arms.
sp593_shipped_shape() {
	local bad='' total='' n=''
	total=$(grep -cE 'log_event "TICK-(DONE|FAILED|SKIPPED|UNCHECKED)' "$HERE/factory.sh" "$HERE/common.sh" |
		awk -F: '{ s += $NF } END { print s + 0 }')
	[ "$total" -gt 0 ] || {
		sp593_say "the sweep found no terminal TICK emits at all -- the verbs moved, and this leg"
		sp593_say 'would then be counting nothing. Anchor: log_event "TICK-(DONE|FAILED|...)'
		return 1
	}
	n=$(grep -nE 'log_event "TICK-(DONE|FAILED|SKIPPED|UNCHECKED)' "$HERE/factory.sh" "$HERE/common.sh" |
		grep -v 'keeps its row in the queue' |
		grep -vc 'factory_tick_elapsed' || true)
	[ "$n" = 0 ] || bad="$n terminal TICK emit(s) carry no elapsed field:
$(grep -nE 'log_event "TICK-(DONE|FAILED|SKIPPED|UNCHECKED)' "$HERE/factory.sh" "$HERE/common.sh" |
	grep -v 'keeps its row in the queue' | grep -v 'factory_tick_elapsed' | cut -c1-160 | sed 's/^/              /')"
	grep -qF 'FACTORY_TICK_STARTED=$(date -u +%s)' "$HERE/factory.sh" ||
		bad="${bad:+$bad; }no stamp is written at TICK-START"
	grep -qF "FACTORY_TICK_STARTED=''" "$HERE/factory.sh" ||
		bad="${bad:+$bad; }the stamp is not emptied at factory_tick entry"
	grep -qF 'factory_tick_elapsed()' "$HERE/common.sh" ||
		bad="${bad:+$bad; }the helper is gone from common.sh"
	grep -qF "printf 'elapsed=unknown'" "$HERE/common.sh" ||
		bad="${bad:+$bad; }the helper lost its unknown arm"
	grep -qF 'log_event "TICK-START $unit tree=$tree log=' "$HERE/factory.sh" ||
		bad="${bad:+$bad; }the TICK-START line moved, so the stamp has no anchor"
	grep -qE 'log_event "TICK-CLOSED \$unit \$\(factory_tick_elapsed\)' "$HERE/factory.sh" ||
		bad="${bad:+$bad; }TICK-CLOSED does not carry the field"
	grep -qF 'factory_stop_marker TICK-UNDELIVERED "$unit" "$branch" "$log") $(factory_tick_elapsed)' "$HERE/factory.sh" ||
		bad="${bad:+$bad; }TICK-UNDELIVERED does not carry the field at the line's end"
	grep -qE 'log_event "TICK-SKIPPED \$bclass:\$bkey the unit keeps its row in the queue' "$HERE/factory.sh" ||
		bad="${bad:+$bad; }the case-6 dispatch-skip line moved or vanished; the boundary pin lost its anchor"
	if grep -E 'log_event "TICK-SKIPPED' "$HERE/factory.sh" | grep 'keeps its row' | grep -q 'factory_tick_elapsed'; then
		bad="${bad:+$bad; }the case-6 dispatch-skip carries elapsed -- no tick ran for it, so the only stamp it could read is the previous unit's"
	fi
	[ -n "$bad" ] && sp593_say "$bad"
	[ -z "$bad" ]
}
claim_leg 'shape: every terminal emit carries it' sp593_shipped_shape