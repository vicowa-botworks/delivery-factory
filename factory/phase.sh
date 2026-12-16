#!/usr/bin/env bash
# phase.sh -- emit one machine-parseable phase marker for the running tick (#148).
#
# The problem #148 measured: a tick's transcript carries no timestamps of its own, so "where did
# this tick's time go" was answerable only by forensics -- the sole timeline was the mtime of
# OpenCode's shell-output files, written atomically, so completions only and never starts, and a
# gap between two completions is a model turn plus a command, never separable. The repair is a
# marker line at each phase boundary, in the tick's own log: run this script at a boundary and its
# one stdout line lands in the transcript, stamped by the clock that stamps it, and
# `factory/phase-report.sh` turns a transcript's markers into per-phase durations. A marker is a
# grep, not a reconstruction.
#
# The line is five fields and nothing else -- no secrets, nothing to redact:
#
#   PHASE <unit> <phase> <start|end> <epoch-utc>
#
# The vocabulary is fixed (`recon decision implement verify push pr`, mapped to the skill's steps
# in its phase-marker section), and an unknown phase is REFUSED rather than emitted: a typo
# accepted here is a phase that never aggregates, and the hole it leaves reads as time nobody
# worked in. The refusal is a spelling to fix, not a hole to leave.
#
# The unit comes from the dispatch's own `FACTORY_TICK_UNIT` (#345's attribution env), so a
# marker is only ever emitted by a process the supervisor dispatched as that unit; unset or empty,
# the script refuses rather than printing `unknown` -- a marker that names no unit names nothing.
# A unit carrying a character outside the marker grammar (`[A-Za-z0-9:._-]`) is refused too: it
# would print a line the reader counts as malformed, and the refusal contract is total -- every
# field of the marker is validated before the line prints (PR #150's review, point 2).
# The epoch is stamped here, never typed by the caller: a hand-written epoch is a hallucination
# with a timestamp, and the whole point of the marker is that a clock, not a model, says when.
#
# Usage: factory/phase.sh <phase> <start|end>
#   phases: recon decision implement verify push pr
#
# shellcheck shell=bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
	printf 'phase.sh: usage: factory/phase.sh <phase> <start|end> -- phases: recon decision implement verify push pr\n' >&2
	exit 1
fi

phase=$1
boundary=$2

if [ -z "${FACTORY_TICK_UNIT:-}" ]; then
	printf 'phase.sh: FACTORY_TICK_UNIT is not set -- a phase marker names the unit that emitted it, and this process was not dispatched as one\n' >&2
	exit 1
fi

case "$FACTORY_TICK_UNIT" in
*[!A-Za-z0-9:._-]*)
	printf 'phase.sh: FACTORY_TICK_UNIT "%s" carries a character outside the marker grammar -- a unit that cannot appear in one field would print a line the reader counts as malformed, so it is refused here, at emission, where the spelling can be fixed\n' "$FACTORY_TICK_UNIT" >&2
	exit 1
	;;
esac

case "$phase" in
recon | decision | implement | verify | push | pr) ;;
*)
	printf 'phase.sh: "%s" is not a phase -- the vocabulary is recon decision implement verify push pr; a refused marker is a spelling to fix, not a hole to leave\n' "$phase" >&2
	exit 1
	;;
esac

case "$boundary" in
start | end) ;;
*)
	printf 'phase.sh: boundary must be start or end, got "%s"\n' "$boundary" >&2
	exit 1
	;;
esac

printf 'PHASE %s %s %s %s\n' "$FACTORY_TICK_UNIT" "$phase" "$boundary" "$(date -u +%s)"
