#!/usr/bin/env bash
# check-phases.sh -- the phase-marker round trip: the emitter's line is the grammar, the reporter
# reads a planted transcript back to exact numbers, and both refuse what they cannot vouch for
# (#148).
#
# Why this is in `make verify` (#148's repair): the mechanism the ticket asked for is a marker line
# at each phase boundary of a tick's transcript plus a read side that turns the markers into
# per-phase durations. A marker grammar that drifts from the reader is worse than no markers --
# every transcript then answers `spans=0` and the holes read as time nobody worked in. The full
# legs run inside `factory/selftest.sh` (leg 608); this is the fast-loop twin that answers before
# the 30k-line suite does, in the shape of the check-shell/check-denies targets: one command per
# recipe line, everything under a mktemp'd scratch, nothing written into the tree.
#
# What it pins, in the order a regression would show up:
#   1. the emitter's stdout is exactly the marker grammar and its epoch is a clock, not a typo
#      (within 120s of `date -u +%s` -- the emitter stamps here, the caller never types an epoch);
#   2. the emitter refuses an unknown phase and a missing FACTORY_TICK_UNIT, printing no marker --
#      a typo accepted is a phase that never aggregates, and a marker that names no unit names
#      nothing;
#   3. the reporter pairs a planted transcript FIFO and answers the exact journal line, counts a
#      foreign unit as foreign, and answers `none` for a unit the transcript never mentions;
#   4. an unreadable transcript is a refusal (rc 2), never a silent `none`: "no markers" and
#      "could not read the record" are different answers.
set -euo pipefail
# The anchor below is a relative `cd` whenever the script was invoked as `bash
# scripts/check-phases.sh`; CDPATH would let the environment answer it first (check-shell.sh's
# measured decoy). Same guard, same reason.
CDPATH=
unset CDPATH

HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
PHASE=$HERE/factory/phase.sh
REPORT=$HERE/factory/phase-report.sh

work=$(mktemp -d "${TMPDIR:-/tmp}/plock-checkphases-XXXXXX")
# shellcheck disable=SC2064  # expand now, on purpose: the trap removes THIS run's scratch
trap "rm -rf '$work'" EXIT

fail() { printf 'check-phases: %s\n' "$1" >&2; exit 1; }

# 1. The emitter: one well-formed line per boundary, the epoch a clock.
line=$(FACTORY_TICK_UNIT=check-phases:1 "$PHASE" recon start)
case "$line" in
'PHASE check-phases:1 recon start '*) ;;
*) fail "the emitter's line is not the marker grammar: [$line]" ;;
esac
epoch=${line##* }
case "$epoch" in
*[!0-9]*) fail "the emitter stamped a non-epoch: [$epoch]" ;;
esac
now=$(date -u +%s)
if [ $((now - epoch)) -gt 120 ] || [ $((epoch - now)) -gt 120 ]; then
	fail "the emitter's epoch is more than 120s from now: $epoch"
fi

# 2. The refusals: no marker on stdout, a non-zero status, and the vocabulary named on stderr.
#    `env -u` because the refusal is about THIS process's env, and a caller that happens to carry
#    FACTORY_TICK_UNIT must not be able to mute it.
err=$(env -u FACTORY_TICK_UNIT "$PHASE" recon start 2>&1 >/dev/null) && fail 'the emitter accepted a missing FACTORY_TICK_UNIT'
case "$err" in
*FACTORY_TICK_UNIT*) ;;
*) fail "the missing-unit refusal does not name the variable: [$err]" ;;
esac
out=$(FACTORY_TICK_UNIT=check-phases:1 "$PHASE" bogus start 2>/dev/null) && fail 'the emitter accepted an unknown phase'
[ -z "$out" ] || fail "the refused marker still printed: [$out]"
out=$(FACTORY_TICK_UNIT=check-phases:1 "$PHASE" recon middle 2>/dev/null) && fail 'the emitter accepted a bogus boundary'
[ -z "$out" ] || fail "the refused boundary still printed: [$out]"

# 3. The reporter: a planted transcript answers the exact journal line. The fixture is the one
#    leg 608 plants, down to the epochs: recon 100->110, implement reopened without an end
#    (120 and 130 open, 145 and 200 close them FIFO), verify left open, a stray pr end at 999
#    (which is also the last marker, so span runs to it), a quoted placeholder that must count as
#    malformed, and another unit's marker that must count as foreign.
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
	'PHASE other:1 recon start 500' >"$work/transcript.log"
line=$("$REPORT" --line fixture:1 "$work/transcript.log")
want='spans=3 attributed=105s span=899s gaps=794s recon=10s implement=95s open=1 stray=1 malformed=1 foreign=1'
[ "$line" = "$want" ] || fail "the planted transcript answered [$line], want [$want]"
line=$("$REPORT" --line nobody:1 "$work/transcript.log")
[ "$line" = 'none' ] || fail "a unit the transcript never mentions answered [$line], want none"

# 4. The unreadable record: rc 2, nothing on stdout, the reason on stderr.
rc=0
out=$("$REPORT" --line fixture:1 "$work/no-such-transcript.log" 2>"$work/err") || rc=$?
[ "$rc" = 2 ] || fail "an unreadable transcript answered rc=$rc, want 2"
[ -z "$out" ] || fail "the refusal still printed a report: [$out]"
grep -q 'cannot read the transcript' "$work/err" || fail "the refusal does not name the transcript: [$(cat "$work/err")]"

printf 'check-phases: ok -- emitter grammar and refusals hold, the planted transcript answers the exact journal line\n'
