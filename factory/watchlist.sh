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
# What is NOT here yet, and why: the gate that reads this store at activation (factory_watchlist_gate)
# and the verbs that write it (factory_watch_verb) are the next two decisions on this issue. The
# store's shape is settled first, because both of them are only as correct as the grammar below.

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
# rename, and the atomicity this exists for is the rename's.
factory_watchlist_write() {
	local dest=$1 body=$2 dir tmp
	dir=$(dirname -- "$dest")
	mkdir -p -- "$dir" || return 1
	tmp=$(mktemp "$dir/.watchlist.XXXXXX") || return 1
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
