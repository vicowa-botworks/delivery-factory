# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154,SC2317
# 592-fixture-knob-scrub.sh -- the render fixture must own its knobs (H-0461).
#
# The measurement of 3 Dec: on a box that runs the installed supervisor, any process line
# descending from the tick carries FACTORY_BUDGET=14460 and FACTORY_TICK_TIMEOUT=14400 in its
# environment. `gen_dry_run` rendered the unit through that ambient environment, so the belt
# control -- which plants STOP = FACTORY_BUDGET - 3600 and expects the checker to REFUSE the
# render -- saw TimeoutStartSec=10860, a number the ambient budget produced, and "accepted the
# planted state instead of refusing it". Two in-tick unit logs (20261203T032748Z.unclaimed:19,
# 20261203T061424Z.unclaimed:21) carry that FAIL verbatim: the gate was red on machine shape,
# not on the branch. This leg plants the same ambient poison and demands the shipped default.

k592_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

k592_render_with_poison() { # -> 0 when a poisoned-environment render still carries the shipped belt
	local want got budget
	budget=$(knob_default "$HERE/common.sh" FACTORY_BUDGET)
	[ -n "$budget" ] || { k592_say 'FACTORY_BUDGET could not be read out of factory/common.sh'; return 1; }
	want=$((budget + 60))
	(export FACTORY_BUDGET=99999 FACTORY_TICK_TIMEOUT=99999
		gen_dry_run "$HERE/install-timer.sh") || {
		k592_say "the poisoned render exited nonzero: $(sed -n '1,2p' "$gen_err")"; return 1; }
	gen_split
	got=$(deadline_value "$gen_svc" TimeoutStartSec)
	[ "$got" = "$want" ] || {
		k592_say "the poisoned render carried TimeoutStartSec=${got:-<absent>}, want $want"
		k592_say 'an ambient FACTORY_BUDGET=99999 reached the render: gen_dry_run must scrub'
		k592_say 'FACTORY_* before invoking the generator (H-0461) -- the belt control below'
		k592_say 'reads whatever this render says, and on a supervisor box it read 10860,'
		k592_say 'which is why unit gates turned red on a tree that changed nothing.'
		return 1; }
	return 0
}

k592_explicit_assignments_survive() { # -> 0 when the fixture's own FACTORY_* still reach the render
	grep -q 'plock-factory' "$gen_out" || {
		k592_say 'the scrub swallowed the fixture: no plock-factory unit in the render'
		k592_say 'env applies removals BEFORE assignments; FACTORY_REPO must survive (H-0461)'
		return 1; }
	return 0
}

k592_belt_control_still_refuses() { # -> 0 when the planted-belows mutant is refused under poison
	local mut
	mut=$(gen_planted "$work/knob592-mut" 's/^STOP=.*$/STOP=$((FACTORY_BUDGET - 3600))/') || {
		k592_say 'the mutant generator could not be planted'; return 1; }
	(export FACTORY_BUDGET=99999
		gen_dry_run "$mut") || {
		k592_say "the mutant render exited nonzero: $(sed -n '1,2p' "$gen_err")"; return 1; }
	gen_split
	claim_control_refused claim_belt_clears_tick_ceiling "$HERE/common.sh" "$gen_svc" || {
		k592_say 'under ambient poison the belt control accepted the planted state again --'
		k592_say 'that acceptance IS the 3 Dec failure, word for word (H-0461)'
		return 1; }
	return 0
}

claim_leg '592: a poisoned render takes the shipped default' k592_render_with_poison
claim_leg '592: the fixture keeps its own knobs' k592_explicit_assignments_survive
claim_leg '592: belt control refuses under poison' k592_belt_control_still_refuses
