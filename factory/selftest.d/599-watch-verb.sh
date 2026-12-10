# shellcheck shell=bash
# shellcheck disable=SC2154,SC2317
# 599-watch-verb.sh -- the operator's hands on the #113 watchlist: watch, unwatch, --list, --dry-run.
#
# Every leg here drives the REAL cli -- `bash factory.sh watch …` in a subprocess with
# FACTORY_WATCHLIST pointed into the suite's throwaway root -- because the question a verb answers
# is "what does typing this do", and a function called directly answers a different one. The verb
# exits before the preflight and the run lock, so no leg needs GitHub, a journal or the lock; what
# each leg pins instead:
#
#   (a) the round trip: watch writes the canonical line, the same repository under another url form
#       is refused rather than doubled, unwatch finds the entry in whatever form it is typed in, and
#       a second unwatch is a refusal -- `no` is a state, not a success;
#   (b) `--list` prints the store VERBATIM: a second rendering is a second thing free to disagree
#       with the first, and with no store the sentence is "nothing is watched", at rc 0;
#   (c) `--dry-run` answers the same questions and writes nothing -- the house rule, on both verbs;
#   (d) the defaults are the harness's own knobs (the review target in its team:/user: form, the
#       tick ceiling), and with neither reviewer knob set the verb REFUSES rather than invents a
#       team;
#   (e) a store carrying a malformed line or a repeated key refuses BOTH writers, because a rewrite
#       through broken bytes is how a hand-editing mistake becomes a shipped one;
#   (f) the argument grammar refuses what it cannot honour: no url, no host/owner/name, a budget
#       that is not positive whole seconds, a team with spaces, --list with anything beside it.

k599_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

k599_root=$work/watch599
k599_store=$k599_root/watchlist

k599_setup() {
	rm -rf -- "$k599_root" || return 1
	mkdir -p -- "$k599_root" || return 1
	return 0
}

k599_run() { # <args...> -> the real cli over the fixture store, knobs at their shipped defaults
	env FACTORY_WATCHLIST="$k599_store" FACTORY_REVIEWER_TEAM=workers FACTORY_TICK_TIMEOUT=2700 \
		bash "$HERE/factory.sh" "$@"
}

# shellcheck disable=SC2317  # reached only as the predicate of claim_leg
k599_watch_unwatch_roundtrip() {
	local rc=0 out
	k599_setup || { k599_say 'the fixture root could not be built'; return 1; }
	k599_run watch https://github.com/acme/widget.git >/dev/null 2>&1 || {
		k599_say 'watch refused a plain https url'; return 1; }
	[ -f "$k599_store" ] || { k599_say 'watch wrote no store'; return 1; }
	grep -qx 'github.com https://github.com/acme/widget team:workers 2700 yes' "$k599_store" || {
		k599_say "the store does not carry the canonical line: $(cat "$k599_store")"; return 1; }
	# the same repository under the ssh form is refused, not doubled
	rc=0
	k599_run watch git@github.com:acme/widget.git >/dev/null 2>&1 || rc=$?
	[ "$rc" -eq 1 ] || {
		k599_say "watch accepted the same repository twice under another form (rc $rc)"; return 1; }
	# unwatch by the ssh form finds the entry the https form wrote
	k599_run unwatch git@github.com:acme/widget.git >/dev/null 2>&1 || {
		k599_say 'unwatch by the ssh form did not find the https entry'; return 1; }
	! grep -q 'acme/widget' "$k599_store" || {
		k599_say 'unwatch left the entry behind'; return 1; }
	# a second unwatch is a refusal: "there was nothing to remove" is a different sentence
	rc=0
	k599_run unwatch https://github.com/acme/widget.git >/dev/null 2>&1 || rc=$?
	[ "$rc" -eq 1 ] || {
		k599_say "unwatch accepted a key that is not on the list (rc $rc)"; return 1; }
	# --disabled plants the `no` the gate stands down on
	k599_run watch --disabled https://github.com/acme/gadget.git >/dev/null 2>&1 || {
		k599_say 'watch --disabled refused'; return 1; }
	grep -qx 'github.com https://github.com/acme/gadget team:workers 2700 no' "$k599_store" || {
		k599_say "--disabled did not plant a \`no\` entry: $(cat "$k599_store")"; return 1; }
	return 0
}

# shellcheck disable=SC2317  # reached only as the predicate of claim_leg
k599_list_prints_the_store_verbatim() {
	local out
	k599_setup || { k599_say 'the fixture root could not be built'; return 1; }
	out=$(k599_run watch --list 2>&1) || {
		k599_say "watch --list refused with no store at all: $out"; return 1; }
	case $out in
	*'nothing is watched'*) ;;
	*) k599_say "--list with no store said: $out"; return 1 ;;
	esac
	printf '# a hand-edited comment\n\ngithub.com https://github.com/acme/widget team:workers 2700 yes\n' \
		>"$k599_store" || { k599_say 'the fixture store could not be planted'; return 1; }
	out=$(k599_run watch --list 2>&1) || {
		k599_say "--list refused the hand-edited store: $out"; return 1; }
	[ "$out" = "$(cat "$k599_store")" ] || {
		k599_say '--list did not print the store verbatim'; return 1; }
	return 0
}

# shellcheck disable=SC2317  # reached only as the predicate of claim_leg
k599_dry_run_writes_nothing() {
	local rc=0 out
	k599_setup || { k599_say 'the fixture root could not be built'; return 1; }
	out=$(k599_run watch --dry-run https://github.com/acme/widget.git 2>&1) || {
		k599_say "dry-run watch failed: $out"; return 1; }
	case $out in
	*'DRY-RUN watch:'*) ;;
	*) k599_say "dry-run watch did not answer with the line it would append: $out"; return 1 ;;
	esac
	[ ! -e "$k599_store" ] || { k599_say 'dry-run watch created the store'; return 1; }
	# unwatch over an absent store refuses before dry-run matters: the state, not the rehearsal, decides
	rc=0
	k599_run unwatch --dry-run https://github.com/acme/widget.git >/dev/null 2>&1 || rc=$?
	[ "$rc" -eq 1 ] || { k599_say "dry-run unwatch with no store exited $rc, want 1"; return 1; }
	# over an existing store it prints and leaves the bytes alone
	printf 'github.com https://github.com/acme/widget team:workers 2700 yes\n' \
		>"$k599_store" || { k599_say 'the fixture store could not be planted'; return 1; }
	out=$(k599_run unwatch --dry-run https://github.com/acme/widget.git 2>&1) || {
		k599_say "dry-run unwatch failed: $out"; return 1; }
	case $out in
	*'DRY-RUN unwatch:'*) ;;
	*) k599_say "dry-run unwatch did not answer with the line it would remove: $out"; return 1 ;;
	esac
	[ "$(cat "$k599_store")" = 'github.com https://github.com/acme/widget team:workers 2700 yes' ] || {
		k599_say 'dry-run unwatch changed the store'; return 1; }
	return 0
}

# shellcheck disable=SC2317  # reached only as the predicate of claim_leg
k599_defaults_come_from_the_knobs() {
	local rc=0 out
	k599_setup || { k599_say 'the fixture root could not be built'; return 1; }
	out=$(env FACTORY_WATCHLIST="$k599_store" FACTORY_REVIEWER_TEAM=widget-team FACTORY_REVIEWER= \
		FACTORY_TICK_TIMEOUT=999 bash "$HERE/factory.sh" watch https://github.com/acme/widget.git 2>&1) || {
		k599_say "watch with tuned knobs failed: $out"; return 1; }
	[ "$out" = 'github.com https://github.com/acme/widget team:widget-team 999 yes' ] || {
		k599_say "the entry was not the knobs' own: $out"; return 1; }
	k599_setup || { k599_say 'the fixture root could not be rebuilt'; return 1; }
	# the budget is pinned, not left to the default: this box exports FACTORY_TICK_TIMEOUT=14400 from
	# the installed unit's environment, and `env` passes the ambient world through -- the leg asserts
	# the shipped default by naming it, the way k599_run does for every other knob.
	out=$(env FACTORY_WATCHLIST="$k599_store" FACTORY_REVIEWER_TEAM= FACTORY_REVIEWER=hermesvicowa \
		FACTORY_TICK_TIMEOUT=2700 \
		bash "$HERE/factory.sh" watch https://github.com/acme/widget.git 2>&1) || {
		k599_say "watch with the user: form failed: $out"; return 1; }
	grep -qx 'github.com https://github.com/acme/widget user:hermesvicowa 2700 yes' "$k599_store" || {
		k599_say "the user: form was not stored: $(cat "$k599_store")"; return 1; }
	# neither knob set: the verb refuses rather than invents a team -- an entry with a team nobody
	# configured would ask a reviewer that does not exist. The fixture is reset first: the user: watch
	# above already wrote a store, and "the refusal wrote nothing" only means anything over a store
	# that starts absent -- factory_watch_add refuses at its reviewer arm before it opens the writer.
	k599_setup || { k599_say 'the fixture root could not be rebuilt for the refusal'; return 1; }
	rc=0
	env FACTORY_WATCHLIST="$k599_store" FACTORY_REVIEWER_TEAM= FACTORY_REVIEWER= \
		bash "$HERE/factory.sh" watch https://github.com/acme/widget.git >/dev/null 2>&1 || rc=$?
	[ "$rc" -eq 2 ] || { k599_say "watch with no reviewer configured exited $rc, want 2"; return 1; }
	[ ! -e "$k599_store" ] || { k599_say 'the refusal wrote a store'; return 1; }
	return 0
}

# shellcheck disable=SC2317  # reached only as the predicate of claim_leg
k599_a_malformed_store_refuses() {
	local rc=0
	k599_setup || { k599_say 'the fixture root could not be built'; return 1; }
	# budget 0 is the validator's own refusal; both writers must see it before they write
	printf 'github.com https://github.com/acme/widget team:workers 0 yes\n' \
		>"$k599_store" || { k599_say 'the fixture store could not be planted'; return 1; }
	rc=0
	k599_run watch https://github.com/other/thing.git >/dev/null 2>&1 || rc=$?
	[ "$rc" -eq 1 ] || { k599_say "watch over a malformed store exited $rc, want 1"; return 1; }
	rc=0
	k599_run unwatch https://github.com/acme/widget.git >/dev/null 2>&1 || rc=$?
	[ "$rc" -eq 1 ] || { k599_say "unwatch over a malformed store exited $rc, want 1"; return 1; }
	# a repeated key is the one rule no single line carries, and it refuses the same way
	printf 'github.com https://github.com/acme/widget team:workers 2700 yes\ngithub.com https://github.com/acme/widget team:workers 2700 yes\n' \
		>"$k599_store" || { k599_say 'the fixture store could not be replanted'; return 1; }
	rc=0
	k599_run watch https://github.com/other/thing.git >/dev/null 2>&1 || rc=$?
	[ "$rc" -eq 1 ] || { k599_say "watch over a repeated key exited $rc, want 1"; return 1; }
	return 0
}

# shellcheck disable=SC2317  # reached only as the predicate of claim_leg
k599_bad_arguments_are_refused() {
	local rc=0
	k599_setup || { k599_say 'the fixture root could not be built'; return 1; }
	rc=0
	k599_run watch >/dev/null 2>&1 || rc=$?
	[ "$rc" -eq 2 ] || { k599_say "watch with no url exited $rc, want 2"; return 1; }
	rc=0
	k599_run watch notaurl >/dev/null 2>&1 || rc=$?
	[ "$rc" -eq 2 ] || { k599_say "watch with no host/owner/name exited $rc, want 2"; return 1; }
	rc=0
	k599_run watch https://github.com/acme/widget.git --budget 0 >/dev/null 2>&1 || rc=$?
	[ "$rc" -eq 2 ] || { k599_say "watch --budget 0 exited $rc, want 2"; return 1; }
	rc=0
	k599_run watch https://github.com/acme/widget.git --team 'two words' >/dev/null 2>&1 || rc=$?
	[ "$rc" -eq 2 ] || { k599_say "watch --team with a space exited $rc, want 2"; return 1; }
	rc=0
	k599_run watch --list https://github.com/acme/widget.git >/dev/null 2>&1 || rc=$?
	[ "$rc" -eq 2 ] || { k599_say "watch --list with a url exited $rc, want 2"; return 1; }
	rc=0
	k599_run watch --nope >/dev/null 2>&1 || rc=$?
	[ "$rc" -eq 2 ] || { k599_say "watch with an unknown option exited $rc, want 2"; return 1; }
	[ ! -e "$k599_store" ] || { k599_say 'a refused argument wrote a store'; return 1; }
	return 0
}

claim_leg '599: watch adds and unwatch removes' k599_watch_unwatch_roundtrip
claim_leg '599: --list prints the store verbatim' k599_list_prints_the_store_verbatim
claim_leg '599: --dry-run writes nothing' k599_dry_run_writes_nothing
claim_leg '599: defaults come from the knobs' k599_defaults_come_from_the_knobs
claim_leg '599: a malformed store refuses' k599_a_malformed_store_refuses
claim_leg '599: bad arguments are refused' k599_bad_arguments_are_refused