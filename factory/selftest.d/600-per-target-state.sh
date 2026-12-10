# shellcheck shell=bash
# shellcheck disable=SC2016,SC2154,SC2317  # SC2016: every single-quoted string here is the inner shell's -- the bash -c and sed bodies quote $0, $(...) and \t for the callee, and expanding them in this one would be the bug
# 600-per-target-state.sh -- the state box belongs to the target, not the checkout (#112).
#
# Beside the code, one harness checkout supervises one target's state: arming a second target from
# the same checkout shares one ledger, one lock and one halt. The box now lives outside every tree,
# at `$FACTORY_STATE_DIR/<repo>/`, keyed by the same `factory_repo_key` the #16 family answers
# "same repository?" with, and the four knobs keep their answers for anyone who sets them.
#
# What the legs pin -- the issue's own acceptance criteria, one leg each, plus the controls:
#   (a) two targets armed from one harness checkout resolve disjoint boxes: their journals, ledgers,
#       run dirs and HALT files are disjoint paths under the state home;
#   (b) a halt raised for target A does not stop target B: A's box carries the HALT file and
#       `factory_halted` answers it; B's box does not see it;
#   (c) the upgrade path: a legacy box beside the code that this target owns keeps its paths -- the
#       journal is found where it was written, content intact -- and moves to the box only when the
#       box's own component appears; a box this target does not own is never adopted;
#   (d) an explicit knob keeps exactly the answer it was set to (the snapshot at the door);
#   (e) a box that names no repository -- the fixture shape -- keeps today's behaviour exactly;
#   (f) the belt control, the H-0184 shape: with the four re-default assignments rewritten away in
#       the COPY of common.sh the fixture sources, the same two targets resolve the SAME paths -- so
#       the disjointness above is witnessed by the new block and not by something else.

k600_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

# Fixture paths. $work is the suite's throwaway root (selftest.sh); every byte this file writes is
# under it, so the leg touches neither the operator's state home nor the harness tree.
k600_root=$work/state600
k600_fix=$work/state600-fix

k600_init_repo() { # <dir> <origin-url> -> a repository whose origin names the URL; no commit needed
	# Fresh every time: leg 2 re-runs leg 1's fixture on targets that already exist, and a second
	# `remote add origin` on a repo that already has one is an error, not an idempotence. The identity
	# lines are what the identity scan (000-split-merge-clean.sh -> pos_unconfigured_repos) requires
	# within 3 lines of every `git init` in this directory, whether or not the fixture ever commits.
	rm -rf -- "$1" || return 1
	mkdir -p -- "$1" || return 1
	git init -q -- "$1" || return 1
	git -C "$1" config user.email fixture@example.invalid
	git -C "$1" config user.name 'selftest state-box leg'
	git -C "$1" remote add origin "$2" || return 1
}

# k600_knobs <harness-factory-dir> <target-dir> <state-home> -> the four knobs, one word per line.
# Every FACTORY_* the door re-pinned is scrubbed, so the source-time derivation runs from the same
# clean environment an installed unit gives a pass: the snapshot sees no intent and the box decides.
k600_knobs() {
	env -u FACTORY_LOG -u FACTORY_LEDGER -u FACTORY_RUN -u FACTORY_HALT -u FACTORY_STATE_DIR \
		FACTORY_DIR="$1" FACTORY_HARNESS="${1%/factory}" FACTORY_ROOT="$2" FACTORY_STATE_DIR="$3" \
		bash -c '. "$0/common.sh" >/dev/null 2>&1
printf "%s\n%s\n%s\n%s\n" "$FACTORY_LOG" "$FACTORY_LEDGER" "$FACTORY_RUN" "$FACTORY_HALT"' "$HERE"
}

# k600_halted <target-dir> <state-home> -> yes when factory_halted answers the resolved HALT file
k600_halted() {
	env -u FACTORY_LOG -u FACTORY_LEDGER -u FACTORY_RUN -u FACTORY_HALT -u FACTORY_STATE_DIR \
		FACTORY_DIR="$k600_fix/harness/factory" FACTORY_HARNESS="$k600_fix/harness" \
		FACTORY_ROOT="$1" FACTORY_STATE_DIR="$2" \
		bash -c '. "$0/common.sh" >/dev/null 2>&1; if factory_halted; then printf yes; else printf no; fi' "$HERE"
}

k600_two_targets_disjoint() {
	local a b
	k600_init_repo "$k600_fix/targetA" 'https://example.test/acme/a.git' || return 1
	k600_init_repo "$k600_fix/targetB" 'https://example.test/acme/b.git' || return 1
	rm -rf -- "$k600_root" || return 1
	a=$(k600_knobs "$k600_fix/harness/factory" "$k600_fix/targetA" "$k600_root") || {
		k600_say 'the source for target A failed'; return 1; }
	b=$(k600_knobs "$k600_fix/harness/factory" "$k600_fix/targetB" "$k600_root") || {
		k600_say 'the source for target B failed'; return 1; }
	# The key is the repository, and the directory name is the slug expression the target cache and
	# the #114 brief already use -- so both ends are pinned, not just the inequality. Fail on equal
	# boxes, and on any knob that left its own target's slug directory: `grep -qv` answers 0 the
	# moment one line is OUTSIDE the prefix, which is the finding.
	if [ "$a" = "$b" ] || printf '%s\n' "$a" | grep -qv "^$k600_root/example.test-acme-a/" ||
		printf '%s\n' "$b" | grep -qv "^$k600_root/example.test-acme-b/"; then
		k600_say "target A resolved:"; printf '%s\n' "$a" | sed 's/^/              /' >&2
		k600_say "target B resolved:"; printf '%s\n' "$b" | sed 's/^/              /' >&2
		k600_say 'want all four knobs under their own slug directory: example.test-acme-a / example.test-acme-b'
		return 1
	fi
	return 0
}

k600_halt_isolated() {
	k600_two_targets_disjoint || { k600_say 'the fixture below needs the disjoint resolution first'; return 1; }
	mkdir -p -- "$k600_root/example.test-acme-a" || return 1
	printf 'target A is stopped\n' >"$k600_root/example.test-acme-a/HALT" || return 1
	local ha hb
	ha=$(k600_halted "$k600_fix/targetA" "$k600_root") || { k600_say 'the source for target A failed'; return 1; }
	hb=$(k600_halted "$k600_fix/targetB" "$k600_root") || { k600_say 'the source for target B failed'; return 1; }
	if [ "$ha" != yes ] || [ "$hb" != no ]; then
		k600_say "the halt planted for A answered A='$ha' B='$hb', want A=yes B=no"
		k600_say 'a halt is raised for one target and stops the other: the box is not the target any more'
		return 1
	fi
	return 0
}

k600_upgrade_keeps_the_journal() {
	# The upgrade path, criterion 3: the legacy box beside the code, owned by this target, keeps its
	# paths -- the journal is found where it was written and the content is intact.
	rm -rf -- "$k600_root" "$k600_fix/harness" || return 1
	k600_init_repo "$k600_fix/harness" 'https://example.test/acme/a.git' || return 1
	mkdir -p -- "$k600_fix/harness/factory/log" || return 1
	printf 'the journal an upgrade must not lose\n' >"$k600_fix/harness/factory/log/supervisor.log" || return 1
	local out log
	out=$(k600_knobs "$k600_fix/harness/factory" "$k600_fix/targetA" "$k600_root") || {
		k600_say 'the source failed'; return 1; }
	log=$(printf '%s\n' "$out" | sed -n 1p)
	if [ "$log" != "$k600_fix/harness/factory/log" ]; then
		k600_say "the owned legacy journal moved to '$log' on an upgrade with an empty box"
		k600_say 'want the legacy path kept: the journal, the lock and a standing HALT keep flowing'
		return 1
	fi
	if ! grep -qF 'the journal an upgrade must not lose' "$log/supervisor.log" 2>/dev/null; then
		k600_say "the legacy journal at '$log' does not carry the planted line"
		return 1
	fi
	# And the box's own component appears -> the knob moves: the migration is the operator's, and
	# once the box has the component it is the answer.
	mkdir -p -- "$k600_root/example.test-acme-a/log" || return 1
	out=$(k600_knobs "$k600_fix/harness/factory" "$k600_fix/targetA" "$k600_root") || {
		k600_say 'the re-source failed'; return 1; }
	log=$(printf '%s\n' "$out" | sed -n 1p)
	if [ "$log" != "$k600_root/example.test-acme-a/log" ]; then
		k600_say "with the box's own log present the knob still answers '$log'"
		k600_say 'want the per-target component to win once it exists'
		return 1
	fi
	return 0
}

k600_foreign_box_is_not_adopted() {
	# The same legacy box, but the code's checkout names a DIFFERENT repository than the target:
	# the box is not this target's to adopt. It stays where it is; this checkout starts its own.
	rm -rf -- "$k600_root" "$k600_fix/harness" || return 1
	k600_init_repo "$k600_fix/harness" 'https://example.test/acme/b.git' || return 1
	mkdir -p -- "$k600_fix/harness/factory/log" || return 1
	printf 'a box belonging to another repository\n' >"$k600_fix/harness/factory/log/supervisor.log" || return 1
	local out log
	out=$(k600_knobs "$k600_fix/harness/factory" "$k600_fix/targetA" "$k600_root") || {
		k600_say 'the source failed'; return 1; }
	log=$(printf '%s\n' "$out" | sed -n 1p)
	if [ "$log" = "$k600_fix/harness/factory/log" ]; then
		k600_say 'a legacy box named for a different repository was adopted by this target'
		k600_say 'want the per-target box: ownership is the repository the code names, and it is not this one'
		return 1
	fi
	case "$log" in
	"$k600_root/example.test-acme-a/"*) ;;
	*)
		k600_say "the foreign case resolved to '$log', want the target's own box"
		return 1;;
	esac
	return 0
}

k600_explicit_knobs_keep_their_answer() {
	# The knobs stay the knobs: an environment that sets one keeps exactly the answer it set.
	rm -rf -- "$k600_root" || return 1
	local out
	out=$(env -u FACTORY_LEDGER -u FACTORY_RUN -u FACTORY_HALT \
		FACTORY_LOG=/opt/state/custom-journal FACTORY_DIR="$k600_fix/harness/factory" \
		FACTORY_HARNESS="$k600_fix/harness" FACTORY_ROOT="$k600_fix/targetA" \
		FACTORY_STATE_DIR="$k600_root" \
		bash -c '. "$0/common.sh" >/dev/null 2>&1; printf "%s\n%s\n%s\n%s\n" \
			"$FACTORY_LOG" "$FACTORY_LEDGER" "$FACTORY_RUN" "$FACTORY_HALT"' "$HERE") || {
		k600_say 'the source failed'; return 1; }
	if [ "$(printf '%s\n' "$out" | sed -n 1p)" != /opt/state/custom-journal ]; then
		k600_say "the explicit FACTORY_LOG was overridden: $(printf '%s\n' "$out" | sed -n 1p)"
		k600_say 'want /opt/state/custom-journal: a knob the environment set keeps its answer'
		return 1
	fi
	# The other three, unset, still follow the box -- the snapshot is per knob, not per box.
	case "$(printf '%s\n' "$out" | sed -n 2p)" in
	"$k600_root/example.test-acme-a/ledger"*) ;;
	*)
		k600_say "the unset ledger knob answered '$(printf '%s\n' "$out" | sed -n 2p)', want the box"
		return 1;;
	esac
	return 0
}

k600_nameless_box_keeps_today() {
	# The fixture shape: nothing on this box names a repository. The derivation answers nothing and
	# the knobs keep today's behaviour exactly -- the legacy default beside the code. The target gets
	# its own nameless directory here: targetA has named example.test/acme/a.git since the first leg
	# and the belt control below still reads it, so reusing it would name a repository after all.
	rm -rf -- "$k600_root" "$k600_fix/harness" "$k600_fix/targetNameless" || return 1
	mkdir -p -- "$k600_fix/harness/factory/log" "$k600_fix/targetNameless" || return 1
	local out log
	out=$(k600_knobs "$k600_fix/harness/factory" "$k600_fix/targetNameless" "$k600_root") || {
		k600_say 'the source failed'; return 1; }
	log=$(printf '%s\n' "$out" | sed -n 1p)
	if [ "$log" != "$k600_fix/harness/factory/log" ]; then
		k600_say "a box that names no repository moved the journal to '$log'"
		k600_say 'want the legacy default: the fixture shape keeps today'"'"'s behaviour exactly'
		return 1
	fi
	return 0
}

k600_control_belt() {
	# The H-0184 shape: rewrite the four re-default assignments away in a COPY of common.sh, verify
	# the rewrite landed, and run the same two-target fixture against the copy. The same resolution
	# that was disjoint above must now answer the SAME paths for both targets -- the disjointness is
	# witnessed by the new block, and a fixture that never was would leave this control agreeing
	# with the leg, which is why the rewritten run must still resolve per-target directories.
	local src=$HERE/common.sh copy=$k600_fix/common600.sh n_src n_copy a b
	mkdir -p -- "$k600_fix" || return 1
	sed 's/^\tFACTORY_\(LOG\|LEDGER\|RUN\|HALT\)=\$(factory_state_redefault .*/\t:/' "$src" >"$copy" || {
		k600_say 'the control copy could not be written'; return 1; }
	n_src=$(grep -c 'factory_state_redefault ' "$src" || true)
	n_copy=$(grep -c 'factory_state_redefault ' "$copy" || true)
	if [ "$n_src" -lt 4 ] || [ "$n_copy" != 0 ]; then
		k600_say "the rewrite did not land: the shipped common.sh carries $n_src re-default calls, the copy $n_copy"
		return 1
	fi
	a=$(env -u FACTORY_LOG -u FACTORY_LEDGER -u FACTORY_RUN -u FACTORY_HALT -u FACTORY_STATE_DIR \
		FACTORY_DIR="$k600_fix/harness/factory" FACTORY_HARNESS="$k600_fix/harness" \
		FACTORY_ROOT="$k600_fix/targetA" FACTORY_STATE_DIR="$k600_root" \
		bash -c '. "$0" >/dev/null 2>&1
printf "%s\n%s\n%s\n%s\n" "$FACTORY_LOG" "$FACTORY_LEDGER" "$FACTORY_RUN" "$FACTORY_HALT"' "$copy") || {
		k600_say 'the control source for target A failed'; return 1; }
	b=$(env -u FACTORY_LOG -u FACTORY_LEDGER -u FACTORY_RUN -u FACTORY_HALT -u FACTORY_STATE_DIR \
		FACTORY_DIR="$k600_fix/harness/factory" FACTORY_HARNESS="$k600_fix/harness" \
		FACTORY_ROOT="$k600_fix/targetB" FACTORY_STATE_DIR="$k600_root" \
		bash -c '. "$0" >/dev/null 2>&1
printf "%s\n%s\n%s\n%s\n" "$FACTORY_LOG" "$FACTORY_LEDGER" "$FACTORY_RUN" "$FACTORY_HALT"' "$copy") || {
		k600_say 'the control source for target B failed'; return 1; }
	if [ "$a" != "$b" ]; then
		k600_say 'with the re-default block rewritten away the two targets still resolved differently:'
		printf '%s\n' "$a" | sed 's/^/              /' >&2
		printf '%s\n' "$b" | sed 's/^/              /' >&2
		k600_say 'so the disjointness above is witnessed by something other than the new block'
		return 1
	fi
	return 0
}

claim_leg '600: two targets, disjoint boxes' k600_two_targets_disjoint
claim_leg '600: a halt stops one target only' k600_halt_isolated
claim_leg '600: an upgrade keeps the journal' k600_upgrade_keeps_the_journal
claim_leg '600: a foreign box is not adopted' k600_foreign_box_is_not_adopted
claim_leg '600: an explicit knob keeps its answer' k600_explicit_knobs_keep_their_answer
claim_leg '600: a nameless box keeps today' k600_nameless_box_keeps_today
claim_leg '600: belt control: block removed, same paths' k600_control_belt