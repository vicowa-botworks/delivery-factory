# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154,SC2317
# 599-project-brief.sh -- the per-project context brief reaches its own target's tick and no
# other, and its absence changes nothing observable (#114).
#
# The brief is the project's own words about what it is and where it is going, kept in the
# per-target state home -- $FACTORY_STATE_DIR/<repo-key>/brief.md, keyed by the repository
# identity the #16 family answers "same repository?" with -- and spliced into the tick's
# instruction by factory_tick at dispatch time. #114's acceptance criteria are this file's first
# three legs: a brief reaches X's tick and not Y's; a missing or empty brief changes nothing.
#
# What the legs pin:
#   (a) a brief planted for one target reaches that target's note -- framed, and saying it
#       authorises nothing -- and no other target's;
#   (b) planting a second target's brief keeps each target's note its own;
#   (c) missing, empty and whitespace-only briefs answer nothing with rc 0;
#   (d) the whole chain end to end: a checkout's origin -> repo key -> state dir -> brief.md ->
#       the note, resolved the way factory_tick resolves it (no argument to the resolver);
#   (e) the shipped factory_tick carries the wiring: the target resolution, the read, the
#       interpolation into the instruction and the journal line, all inside the function that
#       dispatches;
#   (f) the belt control, the H-0184 shape: the same scan of a copy of factory.sh with those
#       lines deleted answers zero -- so every green above is witnessed by the arm that prints it.

pb599_work=$work/brief-599
pb599_state=$pb599_work/state
mkdir -p -- "$pb599_state"

# pb599_note <target> -> the note the shipped functions build for that target over the fixture's
# state home. The subshell pins FACTORY_STATE_DIR and nothing else: the functions read the binding
# at call time, so the fixture's home is the only home these legs ever ask about.
pb599_note() {
	(
		FACTORY_STATE_DIR=$pb599_state
		factory_brief_note "$1"
	)
}

pb599_plant() { # <repo-key-dir> <contents> -> plant a brief where a maintainer would plant one
	mkdir -p -- "$pb599_state/$1"
	printf '%s\n' "$2" >"$pb599_state/$1/brief.md"
}

# (a) + (b): plant X's brief, then check X's note carries it framed while Y -- no brief planted --
# is answered with nothing; then plant Y's and check neither note took the other's words.
pb599_plant example.com-acme-widget 'the widget repo: a thing that spins, queued in #issues'
pb599_x=$(pb599_note 'https://example.com/acme/widget')
pb599_y=$(pb599_note 'https://example.com/acme/gadget')

pb599_reach() {
	case "$pb599_x" in
		*'the widget repo: a thing that spins'*) ;;
		*) echo "  X's planted brief did not reach X's note" >&2; return 1 ;;
	esac
	case "$pb599_x" in
		*'BEGIN PROJECT BRIEF'*'END PROJECT BRIEF'*) ;;
		*) echo "  X's note carries no framing markers" >&2; return 1 ;;
	esac
	case "$pb599_x" in
		*'authorises nothing'*) ;;
		*) echo "  X's note does not say the brief authorises nothing" >&2; return 1 ;;
	esac
	[ -z "$pb599_y" ] || { echo "  Y got a note although no brief was planted for it" >&2; return 1; }
	return 0
}
claim_leg '599: a brief reaches its own target' pb599_reach

pb599_plant example.com-acme-gadget 'the gadget repo: a thing that toasts'
pb599_y=$(pb599_note 'https://example.com/acme/gadget')

pb599_own() {
	case "$pb599_y" in
		*'the gadget repo: a thing that toasts'*) ;;
		*) echo "  Y's planted brief did not reach Y's note" >&2; return 1 ;;
	esac
	case "$pb599_y" in
		*'the widget repo'*) echo "  X's brief leaked into Y's note" >&2; return 1 ;;
	esac
	case "$pb599_x" in
		*'the widget repo: a thing that spins'*) ;;
		*) echo "  X's note changed when Y's brief was planted" >&2; return 1 ;;
	esac
	return 0
}
claim_leg '599: each target keeps its own brief' pb599_own

# (c): the three shapes of absence. A missing file, a zero-byte file and a whitespace-only file are
# all "no brief yet", and all three must answer nothing with rc 0 -- #114's second criterion.
pb599_absent() {
	local w
	mkdir -p -- "$pb599_state/example.com-acme-blank"
	printf ' \n\t\n' >"$pb599_state/example.com-acme-blank/brief.md"
	mkdir -p -- "$pb599_state/example.com-acme-empty"
	: >"$pb599_state/example.com-acme-empty/brief.md"
	w=$(pb599_note 'https://example.com/acme/blank') || { echo "  rc != 0 on a whitespace-only brief" >&2; return 1; }
	[ -z "$w" ] || { echo "  a whitespace-only brief produced a note" >&2; return 1; }
	w=$(pb599_note 'https://example.com/acme/empty') || { echo "  rc != 0 on an empty brief" >&2; return 1; }
	[ -z "$w" ] || { echo "  an empty brief produced a note" >&2; return 1; }
	w=$(pb599_note 'https://example.com/acme/never-planted') || { echo "  rc != 0 on a missing brief" >&2; return 1; }
	[ -z "$w" ] || { echo "  a missing brief produced a note" >&2; return 1; }
	return 0
}
claim_leg '599: absent/empty/blank change nothing' pb599_absent

# (d): the chain factory_tick walks at dispatch time, from a real checkout's origin to the note.
# The seed is the queue's repository shape the resolver reads: a checkout whose origin names the
# target; the resolver gets no argument, exactly as factory_tick hands it.
pb599_seed=$pb599_work/seed-checkout
mkdir -p -- "$pb599_seed"
git init -q -b main -- "$pb599_seed"
git -C "$pb599_seed" config user.email brief@example.invalid
git -C "$pb599_seed" config user.name "selftest project-brief leg"
git -C "$pb599_seed" remote add origin 'https://example.com/acme/e2e'
pb599_plant example.com-acme-e2e 'the end-to-end brief: planted where the origin says'
pb599_resolved=$(
	FACTORY_STATE_DIR=$pb599_state
	FACTORY_ROOT=$pb599_seed
	factory_worktree_target ''
)
pb599_e2e_note=$(
	FACTORY_STATE_DIR=$pb599_state
	factory_brief_note "$pb599_resolved"
)
pb599_chain() {
	[ "$pb599_resolved" = 'https://example.com/acme/e2e' ] \
		|| { echo "  the checkout's origin resolved to: $pb599_resolved" >&2; return 1; }
	case "$pb599_e2e_note" in
		*'the end-to-end brief: planted where the origin says'*) return 0 ;;
		*) echo "  the checkout's origin reached no brief" >&2; return 1 ;;
	esac
}
claim_leg '599: the origin keys the brief end to end' pb599_chain

# (e) + (f): the wiring inside the dispatch function itself. The scan reads factory_tick's body
# and counts the four marks the feature is made of: the target resolution, the read, the
# interpolation into the instruction, the journal line. The control deletes those lines from a
# copy and demands the same scan answer zero -- a scan that cannot go red proves nothing.
# The scanned body is a file, not a pipeline: `printf | grep -q` under pipefail loses the race
# where grep exits on the first match, printf dies of SIGPIPE, and the leg reads the whole body
# as missing a mark it carries -- measured flaky in exactly this file's first draft.
pb599_scan() { # <factory.sh> -> factory_tick's body, on stdout
	awk '/^factory_tick\(\) \{$/,/^\}$/' "$1"
}

pb599_wiring() {
	local body=$pb599_work/tick-body.txt n_ctrl
	pb599_scan "$HERE/factory.sh" >"$body"
	grep -q 'factory_worktree_target' "$body" || {
		echo "  factory_tick does not resolve the target for the brief" >&2; return 1; }
	grep -q 'factory_brief_note' "$body" || {
		echo "  factory_tick does not call factory_brief_note" >&2; return 1; }
	grep -qF '$brief_note' "$body" || {
		echo "  factory_tick does not interpolate \$brief_note into the instruction" >&2; return 1; }
	grep -q 'BRIEF-INJECTED' "$body" || {
		echo "  factory_tick journals no BRIEF-INJECTED line" >&2; return 1; }
	mkdir -p -- "$pb599_work/note"
	grep -v 'brief_note\|BRIEF-INJECTED\|factory_worktree_target' \
		"$HERE/factory.sh" >"$pb599_work/note/factory.sh"
	n_ctrl=$(pb599_scan "$pb599_work/note/factory.sh" >"$pb599_work/ctrl-body.txt"; \
		grep -c 'factory_worktree_target\|factory_brief_note\|\$brief_note\|BRIEF-INJECTED' \
		"$pb599_work/ctrl-body.txt" || true)
	[ "$n_ctrl" = 0 ] || { echo "  the control copy still carries $n_ctrl wiring lines" >&2; return 1; }
	return 0
}
claim_leg '599: factory_tick wires the brief in' pb599_wiring
