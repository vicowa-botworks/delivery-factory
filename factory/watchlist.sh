#!/usr/bin/env bash
# shellcheck shell=bash
# watchlist.sh -- the watchlist store for #113: the repositories this supervisor watches.
#
# Sourced by common.sh, the shape state-root.sh set for the per-target state box: one home for the
# derivation, so the supervisor, the selftest legs that source common.sh, and every reader below all
# get the same store grammar from one file instead of three that can drift.
#
# The store is a single file, $FACTORY_WATCHLIST (default $FACTORY_DIR/watchlist, beside the HALT
# marker), one repository per line:
#
#     <forge> <url> <team> <budget> <enabled>
#
#   forge    the host of the canonical url (github.com, gitlab.com, ...). Never trusted alone: a
#            line whose forge is not its own url's host is malformed, and the gate that reads the
#            store fails closed on it, so the two fields can never drift apart silently.
#   url      the canonical https://host/owner/name form. `watch` derives it from whatever URL form
#            the operator typed through factory_repo_key -- the SAME expression the worktree origin
#            check uses -- so the watchlist accepts exactly the URL forms the rest of the harness
#            accepts, and no second URL grammar is introduced here to disagree with the first.
#   team     the reviewer team (or user) a tick for this repository is addressed to.
#   budget   whole seconds a tick for this repository may spend; a positive integer, nothing else.
#   enabled  yes or no. A `no` entry is on the list but gets no tick.
#
# Blank lines and `#` comments are allowed, so the file is hand-editable and explains itself (the
# header `watch` writes says the same). The file is written atomically -- mktemp in the target's own
# directory and mv -- so a killed writer never leaves a half store and a reader never sees one.
#
# What is here on top of the grammar: the whole-store read every writer shares
# (factory_watchlist_check, with its per-line accessor and grep), the activation's verdict
# (factory_watchlist_gate, which reads the store to decide whether a target gets a tick and at what
# budget), and the operator's hands (factory_watch_verb: watch, unwatch, watch --list, all honouring
# --dry-run). The shape was settled first, because all of them are only as correct as the grammar below.

# The store's path. A knob in the FACTORY_HALT shape: the selftest plants one without reaching into
# the operator's real state box, and a future state-root derivation can move it by re-pointing the
# name. Read by the verbs and the gate below and by the selftest legs.
# shellcheck disable=SC2034  # read by factory_watch_verb/factory_watchlist_gate and the legs, not here alone
FACTORY_WATCHLIST=${FACTORY_WATCHLIST:-$FACTORY_DIR/watchlist}

# factory_watch_key <url> -> host/owner/name, the identity the store keys on, or rc 1.
#
# The derivation is factory_repo_key -- the same expression factory_worktree_origin_check uses to
# decide whether a tree belongs to its target -- so a URL the harness can name, the watchlist can
# name, and `unwatch <url>` finds the entry `watch <url>` wrote whatever form either was typed in.
# A key with fewer than two slashes (a host with no owner/name, or a string that is not a URL at
# all) is refused: there is no repository there to watch.
factory_watch_key() {
	local k
	k=$(factory_repo_key "${1:-}")
	case $k in
	*/*/*) printf '%s\n' "$k" ;;
	*) return 1 ;;
	esac
}

# factory_watchlist_valid_line <line> -> 0 when the line is a whole, well-formed entry.
#
# Five fields; the forge must be the url's own host; the url must be the canonical form the key
# derives (so a hand-edited file cannot carry a URL the watchlist would read differently than it
# writes); the budget a positive whole number of seconds; the enabled flag yes or no. Anything else
# is malformed, and the gate fails closed on it rather than guessing what was meant.
factory_watchlist_valid_line() {
	local -a fields=()
	read -ra fields <<<"${1-}"
	[ "${#fields[@]}" -eq 5 ] || return 1
	local forge=${fields[0]} url=${fields[1]} team=${fields[2]} budget=${fields[3]} enabled=${fields[4]}
	[ -n "$forge" ] && [ -n "$url" ] && [ -n "$team" ] || return 1
	local key
	key=$(factory_watch_key "$url") || return 1
	[ "$forge" = "${key%%/*}" ] || return 1
	[ "$url" = "https://$key" ] || return 1
	[[ $budget =~ ^[1-9][0-9]*$ ]] || return 1
	case $enabled in
	yes | no) ;;
	*) return 1 ;;
	esac
	return 0
}

# factory_watchlist_write <file> <body> -> replace <file> with <body>, atomically.
#
# mktemp in the target's own directory and mv: the rename is atomic within a filesystem, so a
# reader never sees a half-written store and a writer killed mid-body leaves the old one standing.
# The temp is in the target's directory, not /tmp, because a cross-filesystem mv is a copy, not a
# rename, and the atomicity this exists for is the rename's. The `.tmp` suffix is for the same
# reason the store itself is gitignored: the temp lives in the harness checkout while it lives, and
# the checkout's hygiene gate must never read a writer's transient as untracked work -- `*.tmp` is
# already an ignore rule, so the suffix costs nothing (#113).
factory_watchlist_write() {
	local dest=$1 body=$2 dir tmp
	dir=$(dirname -- "$dest")
	mkdir -p -- "$dir" || return 1
	tmp=$(mktemp --suffix=.tmp "$dir/.watchlist.XXXXXX") || return 1
	if ! printf '%s\n' "$body" >"$tmp"; then
		rm -f -- "$tmp"
		return 1
	fi
	mv -- "$tmp" "$dest" || {
		rm -f -- "$tmp"
		return 1
	}
	return 0
}

# factory_watchlist_line_key <line> -> the key the line's canonical url names, or rc 1.
#
# Field 2 of a well-formed line. The caller validates first (factory_watchlist_valid_line), so the
# field is there; the rc 1 is the belt for a caller that did not.
factory_watchlist_line_key() {
	local -a f=()
	read -ra f <<<"${1-}"
	[ "${#f[@]}" -eq 5 ] || return 1
	factory_watch_key "${f[1]}"
}

# factory_watchlist_grep <body> <key> -> every entry line whose url names <key>, one per line.
#
# Blank and comment lines are not entries and never match. A malformed line matches nothing: the
# store's integrity is factory_watchlist_check's job, and a grep that answered from broken bytes
# would be a second opinion free to disagree with the first.
factory_watchlist_grep() {
	local body=$1 key=$2 line
	local -a f=()
	while IFS= read -r line; do
		case $line in
		'' | \#*) continue ;;
		esac
		read -ra f <<<"$line"
		[ "${#f[@]}" -eq 5 ] || continue
		[ "$(factory_watch_key "${f[1]}")" = "$key" ] || continue
		printf '%s\n' "$line"
	done <<<"$body"
}

# factory_watchlist_check <body> -> 0 when every entry line is whole and no key repeats.
#
# The whole-store read: the grammar one line at a time (factory_watchlist_valid_line) plus the one
# rule no single line can carry -- a key may appear once. The first problem goes to stderr named by
# line number, because the fix is a hand edit and the file explains itself. Every writer asks this
# before it rewrites -- a writer that carried a malformed line forward would launder it as bytes
# that survived a write -- and so does the activation gate: one definition, three readers, one
# refusal.
factory_watchlist_check() {
	local body=$1 n=0 line key seen=''
	while IFS= read -r line; do
		n=$((n + 1))
		case $line in
		'' | \#*) continue ;;
		esac
		if ! factory_watchlist_valid_line "$line"; then
			printf 'factory: %s line %d is malformed: %s\n' "$FACTORY_WATCHLIST" "$n" "$line" >&2
			return 1
		fi
		key=$(factory_watchlist_line_key "$line") || return 1
		case " $seen " in
		*" $key "*)
			printf 'factory: %s line %d repeats the key %s\n' "$FACTORY_WATCHLIST" "$n" "$key" >&2
			return 1
			;;
		esac
		seen="$seen $key"
	done <<<"$body"
	return 0
}

# factory_watchlist_gate <target-url> -> the activation's verdict on <target-url> (#113).
#
# The third reader of the store -- "one definition, three readers, one refusal": the verbs write
# it, `--list` shows it, and the gate decides from it. It answers the one question the pass must
# answer before it spends a model second: is this target watched, is it enabled, and at what
# budget? The return code is the verdict and stdout is the number the caller acts on:
#
#   rc 0  the target gets a tick. stdout is the entry's budget -- a positive integer the caller
#         sets as the tick's ceiling -- or nothing at all when there is no store, and the caller
#         keeps the harness's own FACTORY_TICK_TIMEOUT. The watchlist is a knob, not a requirement:
#         an absent store is the harness as it always was.
#   rc 2  stand down -- the target is not watched, or its entry is disabled. stdout names the
#         reason so the pass journals it, and the pass ticks nothing this activation.
#   rc 1  refuse -- the store cannot be trusted (a malformed line, a repeated key; factory_watchlist_check
#         names the line on stderr) or cannot be read. The gate fails closed: a store it cannot
#         trust ticks nothing, and the fix is a hand edit, not a guess.
#
# Fail closed in both directions. A target whose url names no repository -- no origin at all, or a
# url without a host/owner/name -- is not watched, because there is nothing to match an entry to.
factory_watchlist_gate() {
	local url=${1-}
	local body key line
	local -a f=()
	# No store: nothing is watched, but the watchlist is optional -- the harness keeps its own
	# ceiling and the pass ticks as it always has. An absent store is not a refusal.
	if [ ! -f "$FACTORY_WATCHLIST" ]; then
		return 0
	fi
	body=$(cat -- "$FACTORY_WATCHLIST") || {
		printf 'factory: cannot read %s\n' "$FACTORY_WATCHLIST" >&2
		return 1
	}
	# One definition, three readers, one refusal: the whole-store read before any decision, so a
	# gate answering from broken bytes would be a second opinion free to disagree with the first.
	if ! factory_watchlist_check "$body"; then
		return 1
	fi
	# The target must name a repository. A url with no host/owner/name -- an empty origin, a local
	# path, a bare host -- names nothing to match an entry against, so it is not watched.
	if ! key=$(factory_watch_key "$url" 2>/dev/null); then
		printf 'not-watched %s\n' "${url:-<no origin>}"
		return 2
	fi
	# Not on the list: nothing is watched. A key factory_watchlist_grep finds nothing for is a
	# target the operator never added -- the list is the answer, not a gap to fill.
	line=$(factory_watchlist_grep "$body" "$key")
	if [ -z "$line" ]; then
		printf 'not-watched %s\n' "$key"
		return 2
	fi
	# The entry is on the list and the store is whole, so the line carries the five fields the
	# grammar promises: budget is field 4, enabled field 5. A `no` entry is watched but gets no tick.
	read -ra f <<<"$line"
	if [ "${f[4]}" != yes ]; then
		printf 'disabled %s\n' "$key"
		return 2
	fi
	printf '%s\n' "${f[3]}"
	return 0
}

# factory_watch_add <key> <team> <budget> <disabled> <dry> -> append the entry, or refuse.
#
# The defaults are the harness's own, not new numbers: the team is the review target the supervisor
# already addresses asks to (factory_review_target, in its `team:`/`user:` form), the budget is the
# current tick ceiling (FACTORY_TICK_TIMEOUT), and the entry is enabled. A team with spaces is
# refused because the store is one space-separated grammar and a space would silently split the
# field. A budget that is not a positive whole number is refused by the same grammar the validator
# enforces, so nothing can be written that a later read would reject.
factory_watch_add() {
	local key=$1 team=$2 budget=$3 disabled=$4 dry=$5
	local body='' forge canon enabled newline out
	if [ -z "$team" ]; then
		team=$(factory_review_target)
	fi
	if [ -z "$team" ]; then
		printf 'factory: no reviewer team configured -- pass --team, or set FACTORY_REVIEWER_TEAM or FACTORY_REVIEWER\n' >&2
		return 2
	fi
	case $team in
	*[[:space:]]*)
		printf 'factory: the team must not contain spaces -- the store is one space-separated grammar: %s\n' "$team" >&2
		return 2
		;;
	esac
	if [ -z "$budget" ]; then
		budget=$FACTORY_TICK_TIMEOUT
	fi
	if [[ ! $budget =~ ^[1-9][0-9]*$ ]]; then
		printf 'factory: the budget is whole seconds, a positive integer, got: %s\n' "$budget" >&2
		return 2
	fi
	if [ -f "$FACTORY_WATCHLIST" ]; then
		body=$(cat -- "$FACTORY_WATCHLIST") || {
			printf 'factory: cannot read %s\n' "$FACTORY_WATCHLIST" >&2
			return 1
		}
	else
		body='# factory watchlist (#113) -- one repository per line:'
		body+=$'\n#   <forge> <url> <team> <budget> <enabled>'
		body+=$'\n# written by `factory.sh watch`; hand-editable, and every read validates the whole file.'
	fi
	factory_watchlist_check "$body" || return 1
	if [ -n "$(factory_watchlist_grep "$body" "$key")" ]; then
		printf 'factory: %s is already watched -- unwatch it first, or hand-edit the entry\n' "$key" >&2
		return 1
	fi
	forge=${key%%/*}
	canon="https://$key"
	enabled=yes
	if [ "$disabled" = 1 ]; then
		enabled=no
	fi
	newline="$forge $canon $team $budget $enabled"
	if [ "$dry" = 1 ]; then
		printf 'DRY-RUN watch: would append to %s:\n%s\n' "$FACTORY_WATCHLIST" "$newline"
		return 0
	fi
	if [ -n "$body" ]; then
		out="$body
$newline"
	else
		out=$newline
	fi
	factory_watchlist_write "$FACTORY_WATCHLIST" "$out" || {
		printf 'factory: could not write %s\n' "$FACTORY_WATCHLIST" >&2
		return 1
	}
	printf '%s\n' "$newline"
	return 0
}

# factory_watch_unwatch <key> <dry> -> remove the entry, or refuse.
#
# Removal is by key, so whatever form the url was typed in, the entry `watch` wrote under the
# canonical form is the one that goes. An absent store is a refusal, not a success: the operator
# believes something was removed, and "there was nothing to remove" is a different sentence. The
# rebuilt body keeps every line that is not the entry -- comments and blank lines included -- so a
# hand-edited file survives its own store's verbs.
factory_watch_unwatch() {
	local key=$1 dry=$2
	local body line kept='' first=1 row
	[ -f "$FACTORY_WATCHLIST" ] || {
		printf 'factory: no watchlist at %s -- nothing to unwatch\n' "$FACTORY_WATCHLIST" >&2
		return 1
	}
	body=$(cat -- "$FACTORY_WATCHLIST") || {
		printf 'factory: cannot read %s\n' "$FACTORY_WATCHLIST" >&2
		return 1
	}
	factory_watchlist_check "$body" || return 1
	line=$(factory_watchlist_grep "$body" "$key")
	if [ -z "$line" ]; then
		printf 'factory: %s is not on the watchlist\n' "$key" >&2
		return 1
	fi
	if [ "$dry" = 1 ]; then
		printf 'DRY-RUN unwatch: would remove from %s:\n%s\n' "$FACTORY_WATCHLIST" "$line"
		return 0
	fi
	while IFS= read -r row; do
		if [ "$row" = "$line" ]; then
			continue
		fi
		if [ "$first" = 1 ]; then
			kept=$row
			first=0
		else
			kept="$kept
$row"
		fi
	done <<<"$body"
	factory_watchlist_write "$FACTORY_WATCHLIST" "$kept" || {
		printf 'factory: could not write %s\n' "$FACTORY_WATCHLIST" >&2
		return 1
	}
	printf '%s\n' "$line"
	return 0
}

# factory_watch_verb -- the operator's hands on the store (#113).
#
# factory.sh's argument loop routes `watch` and `unwatch` here and exits with the return code:
#
#   factory.sh watch <url> [--team T] [--budget N] [--disabled]   add an entry
#   factory.sh watch --list                                       print the store verbatim
#   factory.sh unwatch <url>                                      remove an entry
#
# The url may be any form factory_repo_key accepts -- https, ssh, scp, with or without .git -- and
# the entry is stored under the canonical https://host/owner/name the key derives, so `unwatch`
# finds what `watch` wrote whatever form either was typed in. `--list` prints the store verbatim:
# a second rendering is a second thing free to disagree with the first.
#
# A key already on the list is refused, not updated -- the way to change an entry is unwatch then
# watch, or the hand edit the grammar allows. Both writers refuse to write to a store carrying a
# malformed line or a repeated key (factory_watchlist_check names the line), because a rewrite
# through broken bytes is how a hand-editing mistake becomes a shipped one.
#
# --dry-run, before or after the verb, prints the line that would change and writes nothing -- the
# house rule a rehearsal answers the same questions and writes nothing.
factory_watch_verb() {
	local verb=${1-}
	shift || true
	local url='' team='' budget='' disabled=0 list=0 dry=${DRY_RUN:-0} arg
	while [ $# -gt 0 ]; do
		arg=$1
		case $arg in
		--team)
			if [ $# -lt 2 ] || [ -z "${2-}" ]; then
				printf 'factory: %s wants a value\n' "$arg" >&2
				return 2
			fi
			team=$2
			shift
			;;
		--budget)
			if [ $# -lt 2 ] || [ -z "${2-}" ]; then
				printf 'factory: %s wants a value\n' "$arg" >&2
				return 2
			fi
			budget=$2
			shift
			;;
		--disabled) disabled=1 ;;
		--list) list=1 ;;
		--dry-run) dry=1 ;;
		-*)
			printf 'factory: unknown option for %s: %s\n' "$verb" "$arg" >&2
			return 2
			;;
		*)
			if [ -n "$url" ]; then
				printf 'factory: %s takes one url, got two: %s %s\n' "$verb" "$url" "$arg" >&2
				return 2
			fi
			url=$arg
			;;
		esac
		shift
	done
	case $verb in
	watch | unwatch) ;;
	*)
		printf 'factory: unknown watch verb: %s\n' "$verb" >&2
		return 2
		;;
	esac

	if [ "$verb" = watch ] && [ "$list" = 1 ]; then
		if [ -n "$url" ] || [ -n "$team" ] || [ -n "$budget" ] || [ "$disabled" = 1 ]; then
			printf 'factory: watch --list takes no url, --team, --budget or --disabled\n' >&2
			return 2
		fi
		if [ ! -f "$FACTORY_WATCHLIST" ]; then
			printf 'watchlist: none at %s -- nothing is watched\n' "$FACTORY_WATCHLIST"
			return 0
		fi
		cat -- "$FACTORY_WATCHLIST"
		return 0
	fi

	if [ -z "$url" ]; then
		printf 'factory: %s wants a url\n' "$verb" >&2
		return 2
	fi
	local key
	key=$(factory_watch_key "$url") || {
		printf 'factory: %s is not a repository url -- no host/owner/name in it\n' "$url" >&2
		return 2
	}

	if [ "$verb" = unwatch ]; then
		factory_watch_unwatch "$key" "$dry"
		return $?
	fi
	factory_watch_add "$key" "$team" "$budget" "$disabled" "$dry"
}
