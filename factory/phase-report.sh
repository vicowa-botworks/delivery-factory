#!/usr/bin/env bash
# phase-report.sh -- per-phase durations from a tick transcript's phase markers (#148).
#
# The read side of #148's repair: `factory/phase.sh` puts one marker line at each phase boundary
# of a tick's transcript (`PHASE <unit> <phase> <start|end> <epoch-utc>`); this script turns a
# transcript's markers into per-phase durations, so the question "where did this tick's time go"
# is a run of this script, not the forensic reconstruction the ticket measured (completion mtimes
# only, model turn plus command never separable).
#
# Usage:
#   factory/phase-report.sh <transcript>               human-readable report, every unit in it
#   factory/phase-report.sh --line <unit> <transcript>
#                                                      one journal-ready line for <unit>:
#                                                      `spans=N attributed=Ns span=Ns gaps=Ns
#                                                      <phase>=Ns ...`, plus `open=`, `stray=`,
#                                                      `odd=`, `malformed=`, `foreign=` whenever
#                                                      they are non-zero -- or `none` when the
#                                                      transcript carries no well-formed marker
#                                                      for <unit>. The `--line` shape is what the
#                                                      supervisor's future TICK-PHASES journal
#                                                      line will carry (owed, filed as #149); the
#                                                      counts ride along only when non-zero.
#
# Semantics, all of them honest counts rather than quiet repairs:
#   * pairing is FIFO per (unit, phase): a start opens, the next start of the same phase closes
#     the OLDEST open start -- a phase reopened without an end is two spans, not one;
#   * an end with no open start is `stray`;
#   * a start with no end at the end of the file is `open`, named with its epoch -- for a ceiling
#     death that is the phase the ceiling fired in;
#   * an end earlier than its start (a clock step) counts `odd` and contributes 0s, never a
#     negative span;
#   * a line starting `PHASE ` that does not parse is `malformed`, counted transcript-wide and
#     never aggregated -- a quoted example or a paste is noise, not time;
#   * `span` is first marker to last marker for the unit; `gaps` is span minus attributed and is
#     NEGATIVE when phases overlapped, which is information, not an error to hide;
#   * an unreadable transcript is a refusal (rc 2, stderr), never a silent `none`: "no markers"
#     and "could not read the record" are different answers.
#
# The transcript is the record -- markers live in the per-tick log the supervisor already keeps
# and already bounds with its retention contract; this script writes nothing anywhere.
#
# shellcheck shell=bash
# shellcheck disable=SC2016  # the `%s` in the refusal's format string is printf's, not a shell expansion
set -euo pipefail

mode=report
unit=''

if [ "${1:-}" = "--line" ]; then
	mode=line
	shift
	unit=${1:-}
	[ -n "$unit" ] || {
		printf 'phase-report.sh: --line needs the unit it reports\n' >&2
		exit 1
	}
	shift
fi

if [ "$#" -ne 1 ]; then
	printf 'phase-report.sh: usage: factory/phase-report.sh [--line <unit>] <transcript>\n' >&2
	exit 1
fi

transcript=$1
if [ ! -f "$transcript" ] || [ ! -r "$transcript" ]; then
	printf 'phase-report.sh: cannot read the transcript %s -- refusing to report `none` for a record it never opened\n' "$transcript" >&2
	exit 2
fi

# The transcript is a TUI rendering: strip whole ANSI escape sequences and carriage returns before
# matching -- `tr -d '\033\r'` is not enough, because it leaves the `[32m` residue behind and a
# line no longer starts with PHASE. awk filters its own lines -- there is no grep in the pipeline,
# because a grep that finds nothing would fail the pipeline under `pipefail` before the awk END
# ever ran, and "no markers" must answer, not die. The mode variables ride on awk's environment,
# and awk reads them through ENVIRON[]: an assignment prefix never initializes an awk variable, it
# only sets the environment, and a bare PR_MODE would silently be the empty string -- the report
# format wearing the line mode's name.
sed -e 's/\x1b\[[0-9;]*[a-zA-Z]//g' -e 's/\r//g' <"$transcript" | PR_MODE=$mode PR_UNIT=$unit awk '
	BEGIN { PR_MODE = ENVIRON["PR_MODE"]; PR_UNIT = ENVIRON["PR_UNIT"] }
	function phase_seen(u, p) {
		if (index(" " pu[u] " ", " " p " ") == 0) pu[u] = pu[u] p " "
	}
	/^PHASE / {
		if (NF == 5 && ($4 == "start" || $4 == "end") && $5 ~ /^[0-9]+$/) {
			u = $2; p = $3; b = $4; e = $5 + 0
			if (PR_MODE == "line" && u != PR_UNIT) { foreign++; next }
			key = u SUBSEP p
			if (!(u in first_u)) first_u[u] = e; else if (e < first_u[u]) first_u[u] = e
			if (!(u in last_u) || e > last_u[u]) last_u[u] = e
			if (!(u in seen_u)) { seen_u[u] = 1; uorder = (uorder == "" ? u : uorder " " u) }
			markers[u]++
			phase_seen(u, p)
			if (b == "start") {
				open_n[key] = open_n[key] + 1
				open_e[key, open_n[key] - 1] = e
				next
			}
			if (open_n[key] > 0) {
				s = open_e[key, 0]
				for (i = 0; i < open_n[key] - 1; i++) open_e[key, i] = open_e[key, i + 1]
				delete open_e[key, open_n[key] - 1]
				open_n[key] = open_n[key] - 1
				d = e - s
				if (d < 0) { d = 0; odd_u[u]++ }
				dur[key] += d
				spans[key]++
				attributed[u] += d
				next
			}
			stray_u[u]++
			next
		}
		malformed++
	}
	END {
		if (PR_MODE == "line") {
			if (!(PR_UNIT in seen_u)) { print "none"; exit 0 }
			tsp = 0
			np = split(pu[PR_UNIT], P, " ")
			for (j = 1; j <= np; j++) tsp += spans[PR_UNIT SUBSEP P[j]]
			span = last_u[PR_UNIT] - first_u[PR_UNIT]
			out = sprintf("spans=%d attributed=%ds span=%ds gaps=%ds", tsp, attributed[PR_UNIT], span, span - attributed[PR_UNIT])
			for (j = 1; j <= np; j++) {
				p = P[j]
				if (spans[PR_UNIT SUBSEP p] > 0) out = out sprintf(" %s=%ds", p, dur[PR_UNIT SUBSEP p])
			}
			opens = 0
			for (j = 1; j <= np; j++) opens += open_n[PR_UNIT SUBSEP P[j]]
			if (opens > 0) out = out sprintf(" open=%d", opens)
			if (stray_u[PR_UNIT] > 0) out = out sprintf(" stray=%d", stray_u[PR_UNIT])
			if (odd_u[PR_UNIT] > 0) out = out sprintf(" odd=%d", odd_u[PR_UNIT])
			if (malformed > 0) out = out sprintf(" malformed=%d", malformed)
			if (foreign > 0) out = out sprintf(" foreign=%d", foreign)
			print out
			exit 0
		}
		found = 0
		n = split(uorder, U, " ")
		for (i = 1; i <= n; i++) {
			u = U[i]
			found = 1
			tsp = 0
			np = split(pu[u], P, " ")
			for (j = 1; j <= np; j++) tsp += spans[u SUBSEP P[j]]
			printf "PHASES unit=%s markers=%d spans=%d\n", u, markers[u], tsp
			for (j = 1; j <= np; j++) {
				p = P[j]
				printf "  %s spans=%d seconds=%d\n", p, spans[u SUBSEP p], dur[u SUBSEP p]
			}
			span = last_u[u] - first_u[u]
			opens = 0
			olist = ""
			for (j = 1; j <= np; j++) {
				p = P[j]
				if (open_n[u SUBSEP p] > 0) {
					opens += open_n[u SUBSEP p]
					olist = olist sprintf(" %s@%d", p, open_e[u SUBSEP p, 0])
				}
			}
			printf "  attributed=%ds span=%ds gaps=%ds open=%d stray=%d odd=%d\n", \
				attributed[u], span, span - attributed[u], opens, stray_u[u], odd_u[u]
			if (olist != "") printf "  open phases:%s\n", olist
		}
		if (!found) print "no PHASE markers in the transcript"
		if (malformed > 0) printf "malformed=%d (transcript-wide: a PHASE line that does not parse is counted, never aggregated)\n", malformed
	}
	'
