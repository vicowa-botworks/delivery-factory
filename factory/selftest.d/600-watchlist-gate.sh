# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154,SC2317
# 600-watchlist-gate.sh -- the activation's gate on the #113 watchlist: the verdict family called
# directly, and the two acceptance verdicts driven end to end against a real pass.
#
# The gate (factory_watchlist_gate, factory/watchlist.sh) is the store's third reader -- the verbs
# write it, `--list` shows it, the gate decides from it -- and the pass asks it one question before
# it spends a model second: is this target watched, is it enabled, and at what budget? Acceptance
# criterion 2 of #113 is the wiring half: "A disabled entry gets no tick, and a budgeted entry
# stops at its budget -- legs."
#
# The fixture trap this leg exists around: the proc fixture's origin is a local path, and a path
# derives a key no valid entry can match -- the grammar requires the canonical https form. So the
# wiring legs repoint the fixture's origin at an .invalid https URL. The stand-down happens before
# the sweep and the refresh, so the unreachable origin is never dialed on that path; the budgeted
# path's refresh fetch fails at once ("Could not resolve host", measured 0.02 s) and is tolerated
# -- a fetch is not a verdict -- and the budget's proof is the tick dying at the budget's ceiling:
# "the 5s ceiling", where the fixture's own pinned ceiling is 30.
#
# What the legs pin, and the polarities:
#   (a) the tick family, called directly: no store answers rc 0 with nothing on stdout (the harness
#       keeps its own ceiling -- the watchlist is a knob, not a requirement), an enabled entry
#       answers rc 0 carrying its budget, and the ssh form of a watched repo answers the same;
#   (b) the stand-down family: a disabled entry, an unwatched repo, a local-path origin and an
#       empty origin all answer rc 2, naming the reason on stdout;
#   (c) the refusal family: a malformed line and a repeated key both answer rc 1, and the refusal
#       names the offending line on stderr -- the fix is a hand edit, not a guess;
#   (d) disabled gets no tick, end to end: the shipped pass stands down, exits 0 -- a decision is
#       not a failure -- and no TICK line exists in the journal;
#   (e) budgeted stops at its budget, end to end: the WATCH-BUDGET line carries the number, the
#       hung tick dies at the budget's ceiling with the verbatim 124 sentence, and the healthy unit
#       behind it still completes;
#   (f) the shape over the shipped bytes: the gate sits between the halt check and the sweep, so a
#       proceeding pass sets its budget before the claim bound reads it, and both stand-down and
#       refusal exit 0 -- the unit re-arms on a decision.
#
# The fixture knobs are the proc family's own (PROC_TICK_HANGS, the pass bound), so each wiring run
# is a real dispatch of the shipped supervisor over the fixture queue, not a fabricated journal.

g600_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

g600_root=$work/watch600
g600_store=$g600_root/watchlist
g600_url=https://github.com/acme/widget
g600_entry='github.com https://github.com/acme/widget team:workers 600 yes'

g600_setup() {
	rm -rf -- "$g600_root" || return 1
	mkdir -p -- "$g600_root" || return 1
	return 0
}

# g600_gate <store-content-or-__ABSENT__> <url> -> g600_rc, g600_out; the body is planted as the
# store (or removed for __ABSENT__), and the gate is called with FACTORY_WATCHLIST pointed at it
# inside the command substitution, so the planted name never leaks into the suite's own world. The
# gate's stderr lands in $g600_root/stderr for the refusal legs to read.
g600_gate() {
	local content=$1 url=$2
	g600_rc=0
	if [ "$content" = __ABSENT__ ]; then
		rm -f -- "$g600_store"
	else
		printf '%s\n' "$content" >"$g600_store"
	fi
	g600_out=$(FACTORY_WATCHLIST="$g600_store" factory_watchlist_gate "$url" 2>"$g600_root/stderr") || g600_rc=$?
	return 0
}

# ---- (a) the tick family, called directly. The suite sources common.sh itself, so the shipped
# gate is already defined here; this leg calls it and nothing else.
g600_tick_family() {
	g600_setup || { g600_say 'the fixture root could not be built'; return 1; }
	# no store: the harness keeps its own ceiling, and says nothing -- the watchlist is a knob,
	# not a requirement, and an absent store is the harness as it always was
	g600_gate __ABSENT__ "$g600_url"
	[ "$g600_rc" = 0 ] || { g600_say "no store answered rc $g600_rc, want 0"; return 1; }
	[ -z "$g600_out" ] || { g600_say "no store answered with a budget: $g600_out"; return 1; }
	# an enabled entry: the budget rides on stdout
	g600_gate "$g600_entry" "$g600_url"
	[ "$g600_rc" = 0 ] || { g600_say "an enabled entry answered rc $g600_rc, want 0"; return 1; }
	[ "$g600_out" = 600 ] || { g600_say "the budget did not ride on stdout: $g600_out"; return 1; }
	# the ssh form of the same repo answers the same: the key normalises the url forms
	g600_gate "$g600_entry" 'git@github.com:acme/widget.git'
	[ "$g600_rc" = 0 ] || { g600_say "the ssh form answered rc $g600_rc, want 0"; return 1; }
	[ "$g600_out" = 600 ] || { g600_say "the ssh form did not carry the budget: $g600_out"; return 1; }
	return 0
}
claim_leg '600: tick family, called directly' g600_tick_family

# ---- (b) the stand-down family: four verdicts, all rc 2, each naming its reason on stdout.
g600_standdown_family() {
	g600_setup || { g600_say 'the fixture root could not be built'; return 1; }
	# disabled: on the list, but gets no tick
	g600_gate 'github.com https://github.com/acme/widget team:workers 600 no' "$g600_url"
	[ "$g600_rc" = 2 ] || { g600_say "a disabled entry answered rc $g600_rc, want 2"; return 1; }
	[ "$g600_out" = 'disabled github.com/acme/widget' ] || { g600_say "the stand-down did not name the reason: $g600_out"; return 1; }
	# unwatched: never added
	g600_gate "$g600_entry" 'https://gitlab.com/other/thing'
	[ "$g600_rc" = 2 ] || { g600_say "an unwatched target answered rc $g600_rc, want 2"; return 1; }
	[ "$g600_out" = 'not-watched gitlab.com/other/thing' ] || { g600_say "the not-watched verdict lost its key: $g600_out"; return 1; }
	# a local-path origin: the key it derives is path-shaped, and no valid entry can match it
	g600_gate "$g600_entry" '/tmp/some/local/path'
	[ "$g600_rc" = 2 ] || { g600_say "a local-path origin answered rc $g600_rc, want 2"; return 1; }
	# an empty origin names nothing at all
	g600_gate "$g600_entry" ''
	[ "$g600_rc" = 2 ] || { g600_say "an empty origin answered rc $g600_rc, want 2"; return 1; }
	[ "$g600_out" = 'not-watched <no origin>' ] || { g600_say "the empty origin did not say <no origin>: $g600_out"; return 1; }
	return 0
}
claim_leg '600: stand-down family, four verdicts' g600_standdown_family

# ---- (c) the refusal family: a store the grammar cannot trust refuses, and the refusal names the
# offending line on stderr -- the fix is a hand edit, not a guess.
g600_refusal_family() {
	g600_setup || { g600_say 'the fixture root could not be built'; return 1; }
	# a malformed line: budget 0 is the validator's refusal, and the gate fails closed on it
	g600_gate 'github.com https://github.com/acme/widget team:workers 0 yes' "$g600_url"
	[ "$g600_rc" = 1 ] || { g600_say "a malformed store answered rc $g600_rc, want 1"; return 1; }
	grep -qF 'line 1 is malformed' "$g600_root/stderr" || {
		g600_say "the malformed refusal did not name the line: $(cat "$g600_root/stderr")"
		return 1
	}
	# a repeated key refuses the same way -- the one rule no single line carries
	g600_gate "$g600_entry
github.com https://github.com/acme/widget team:workers 600 yes" "$g600_url"
	[ "$g600_rc" = 1 ] || { g600_say "a repeated key answered rc $g600_rc, want 1"; return 1; }
	grep -qF 'line 2 repeats the key' "$g600_root/stderr" || {
		g600_say "the repeated-key refusal did not name the line: $(cat "$g600_root/stderr")"
		return 1
	}
	return 0
}
claim_leg '600: refusal names the offending line' g600_refusal_family

# ---- (d) disabled gets no tick, end to end: the fixture's origin repointed at an .invalid https
# URL -- the proc fixture's own origin is a local path, and a path derives a key no valid entry can
# match -- a store planted for the pass, and the shipped pass stands down before the sweep and the
# refresh, so the unreachable origin is never dialed on this path. The stand-down exits 0: a
# decision is not a failure, and the unit re-arms on it.
g600_disabled_gets_no_tick() {
	local line=''
	proc_new wg600-dis
	git -C "$proc_repo" remote set-url origin 'https://factory600.invalid/acme/widget'
	printf 'factory600.invalid https://factory600.invalid/acme/widget team:workers 2700 no\n' \
		>"$proc_work/watchlist-wg600-dis" || { g600_say 'the fixture store could not be planted'; return 1; }
	proc_extra_env=(FACTORY_WATCHLIST="$proc_work/watchlist-wg600-dis")
	proc_run wg600-dis
	proc_extra_env=()
	[ "$proc_rc" = 0 ] || { g600_say "the stand-down pass exited $proc_rc, want 0"; return 1; }
	line=$(proc_journal_line "$proc_journal" 'WATCH-STANDDOWN')
	if [ -z "$line" ]; then
		g600_say 'the disabled pass journalled no WATCH-STANDDOWN; the journal carried:'
		sed 's/^/              /' "$proc_journal" | cut -c1-150 >&2
		return 1
	fi
	[[ "$line" == *'disabled factory600.invalid/acme/widget'* ]] || {
		g600_say "the stand-down lost its reason: $line"
		return 1
	}
	if grep -qE 'TICK-(START|DONE|FAILED|SKIPPED|UNCHECKED)' "$proc_journal"; then
		g600_say "the disabled entry got a tick after all: $(grep -E 'TICK-' "$proc_journal" | head -2 | tr '\n' ';')"
		return 1
	fi
	return 0
}
claim_leg '600: disabled entry gets no tick' g600_disabled_gets_no_tick

# ---- (e) budgeted stops at its budget, end to end: the entry carries 5, the fixture pins the tick
# ceiling at 30, and the hung tick dies at the budget's ceiling -- the verbatim 5s sentence is the
# proof the number is the entry's and not the fixture's. The budget's refresh fetch fails at once
# (an .invalid host cannot resolve, measured 0.02 s) and is tolerated -- a fetch is not a verdict
# -- so the tick is reached and bounded. The healthy unit behind it still completes.
g600_budgeted_stops_at_budget() {
	local bad='' line=''
	proc_new wg600-bud
	git -C "$proc_repo" remote set-url origin 'https://factory600.invalid/acme/widget'
	printf 'factory600.invalid https://factory600.invalid/acme/widget team:workers 5 yes\n' \
		>"$proc_work/watchlist-wg600-bud" || { g600_say 'the fixture store could not be planted'; return 1; }
	proc_extra_env=(FACTORY_WATCHLIST="$proc_work/watchlist-wg600-bud")
	proc_tick_hangs=unclaimed:900
	proc_pass_timeout=60
	proc_run wg600-bud
	proc_tick_hangs=''
	proc_pass_timeout=''
	proc_extra_env=()
	line=$(proc_journal_line "$proc_journal" 'WATCH-BUDGET')
	if [ -z "$line" ]; then
		g600_say 'the budgeted pass journalled no WATCH-BUDGET; the journal carried:'
		sed 's/^/              /' "$proc_journal" | cut -c1-150 >&2
		return 1
	fi
	[[ "$line" == *'ceiling=5s'* ]] || bad="the budget line does not carry the entry's number: $line"
	line=$(proc_journal_line "$proc_journal" 'TICK-FAILED unclaimed:900')
	if [ -z "$line" ]; then
		bad="${bad:+$bad; }the budgeted pass died without a TICK-FAILED line"
	elif [[ "$line" != *'exit=124'* ]]; then
		bad="${bad:+$bad; }the hung tick did not die at the ceiling as 124: $line"
	elif [[ "$line" != *'the 5s ceiling: TERM landed at it and the tick died'* ]]; then
		bad="${bad:+$bad; }the ceiling is not the budget's: $line"
	fi
	line=$(proc_journal_line "$proc_journal" 'TICK-DONE unclaimed:901')
	[ -n "$line" ] || bad="${bad:+$bad; }the healthy unit behind the budgeted one journalled no TICK-DONE"
	[ -n "$bad" ] && g600_say "$bad"
	[ -z "$bad" ]
}
claim_leg '600: budgeted entry stops at budget' g600_budgeted_stops_at_budget

# ---- (f) the shape over the shipped bytes: the gate call sits between the halt check and the
# sweep -- a proceeding pass sets its budget before the claim bound reads FACTORY_TICK_TIMEOUT --
# and both non-tick verdicts exit 0, the unit's own "nothing failed" code, so the timer re-arms on
# a decision instead of seeing a failure.
g600_shape() {
	local bad='' halt_last gate_line bound_line
	halt_last=$(grep -nF 'exit "$FACTORY_EXIT_HALT"' "$HERE/factory.sh" | tail -1 | cut -d: -f1)
	gate_line=$(grep -nF 'gate_out=$(factory_watchlist_gate' "$HERE/factory.sh" | head -1 | cut -d: -f1)
	bound_line=$(grep -nF 'FACTORY_TICK_KILL_AFTER + FACTORY_CLAIM_SLACK' "$HERE/factory.sh" | head -1 | cut -d: -f1)
	if [ -z "$halt_last" ] || [ -z "$gate_line" ] || [ -z "$bound_line" ]; then
		g600_say "the shape anchors moved: halt=$halt_last gate=$gate_line bound=$bound_line"
		return 1
	fi
	[ "$halt_last" -lt "$gate_line" ] || bad="the gate (line $gate_line) no longer sits after the halt check (line $halt_last)"
	[ "$gate_line" -lt "$bound_line" ] || bad="${bad:+$bad; }the gate (line $gate_line) no longer sits before the claim bound (line $bound_line), so the budget would land after the sweep read it"
	grep -qF 'factory_watchlist_gate()' "$HERE/watchlist.sh" || bad="${bad:+$bad; }the gate function is gone from watchlist.sh"
	grep -A1 -F 'log_event "WATCH-STANDDOWN $gate_out"' "$HERE/factory.sh" | grep -qF 'exit 0' ||
		bad="${bad:+$bad; }the stand-down arm no longer exits 0"
	grep -A1 -F 'log_event "WATCH-REFUSED' "$HERE/factory.sh" | grep -qF 'exit 0' ||
		bad="${bad:+$bad; }the refusal arm no longer exits 0"
	grep -qF 'FACTORY_TICK_TIMEOUT=$gate_out' "$HERE/factory.sh" ||
		bad="${bad:+$bad; }the budget no longer replaces the harness ceiling"
	[ -n "$bad" ] && g600_say "$bad"
	[ -z "$bad" ]
}
claim_leg '600: shape of the gate call site' g600_shape