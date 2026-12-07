# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 047-trees-derivation.sh -- the trees derivation fails closed where the rescue derivation already did.
#
# #47 measured the open input class: `factory_trees_default` trusted FACTORY_ROOT verbatim whenever
# `git rev-parse --git-common-dir` answered nothing -- the path gone, never a repository, or relative
# and unresolvable -- and derived from it anyway. Two answers, each a line of the issue's probe:
# `/home/rodney/prj/wt/gone-unit` answered `/home/rodney/prj/wt/wt`, a nest inside the trees
# directory no census can find afterwards, and a relative root answered `wt/wt`, a relative path a
# caller then lays down wherever it happens to stand. The sibling `factory_at_risk_default` already
# refused exactly these classes and fell back to the home box; this leg pins the trees box now does
# the same, and that the good case -- a FACTORY_ROOT that names a repository -- is untouched.
#
# The polarities:
#   (a) a nameless root -- absolute, inside a planted trees fixture, naming no repository -- answers
#       the pinned home box, never a nest under the trees fixture and never a relative path;
#   (b) a relative root naming no repository answers the home box, absolute, never relative;
#   (c) control for (a)/(b): a root that names a real repository still derives its neighbour `wt`,
#       so the guard is the nameless class and not a blanket refusal of derived paths;
#   (d) control for (b)'s edge: a relative root that DOES name a repository (cwd-relative) answers
#       the absolute derivation -- `--path-format=absolute` carries it, the guard stays silent;
#   (e) an explicit FACTORY_TREES still wins over the derivation: the guard fixes what the function
#       answers when nothing is set, not an operator's override.
td_fx=$work/td047
mkdir -p -- "$td_fx/trees" "$td_fx/home" "$td_fx/checkout"

# td_say detail to stderr, the house shape: the tally reads the verdict, the reader reads this.
# shellcheck disable=SC2317  # reached from the legs below
td_say() { printf '            %s\n' "$1" >&2; }

# The checkout fixture: planted here rather than inside a leg because all three legs read it. A
# failure is printed, never an `exit` -- this file is SOURCED, and a top-level exit ends the whole
# suite (#50's shape). The control legs answer for a fixture that did not plant.
if ! git init -q -b main "$td_fx/checkout" 2>/dev/null ||
	! git -C "$td_fx/checkout" config user.email fixture@invalid ||
	! git -C "$td_fx/checkout" config user.name fixture; then
	td_say 'the checkout fixture did not plant; the control legs will report it'
fi

# td_probe <root> <cwd> [preset-FACTORY_TREES] -- source the shipped file with FACTORY_ROOT set and
# FACTORY_TREES unset (the shape every ad-hoc caller and the source-time assignment consume), print the
# resulting FACTORY_TREES. HOME is pinned so the home-box answer is the fixture's, not the box's.
# shellcheck disable=SC2317  # reached from the legs below
td_probe() {
	(
		cd -- "$2" &&
			env -u FACTORY_TREES -u FACTORY_AT_RISK ${3:+FACTORY_TREES=$3} \
				HOME="$td_fx/home" FACTORY_ROOT="$1" \
				bash -c '. "'"$HERE"'/common.sh" >/dev/null 2>&1; printf "%s\n" "$FACTORY_TREES"'
	)
}

# (a)+(b): the two measured answers, both refused into the home box.
# shellcheck disable=SC2317  # reached from the legs below
td_fail_closed() {
	local got want=$td_fx/home/prj/wt
	got=$(td_probe "$td_fx/trees/gone-unit" "$td_fx") || return 1
	if [ "$got" != "$want" ]; then
		td_say "a root naming no repository answered '$got', not the home box '$want'"
		return 1
	fi
	case $got in
	"$td_fx/trees"/*)
		td_say "the answer is a nest under the trees fixture: $got"
		return 1
		;;
	esac
	got=$(td_probe 'gone/wt-relative' "$td_fx") || return 1
	if [ "$got" != "$want" ]; then
		td_say "a relative root answered '$got', not the home box '$want'"
		return 1
	fi
	case $got in
	/*) : ;;
	*)
		td_say "the answer is relative: $got"
		return 1
		;;
	esac
	return 0
}
dpn_leg '047: nameless roots fail closed' \
	'nested and relative roots answer the home box, never a nest or a relative path' td_fail_closed

# (c)+(d): the guard is the nameless class. A root that names a repository -- absolute, or relative
# to the cwd -- still derives its neighbour wt, absolute.
# shellcheck disable=SC2317  # reached from the legs below
td_real_repo() {
	local want=$td_fx/wt got
	got=$(td_probe "$td_fx/checkout" "$td_fx") || return 1
	if [ "$got" != "$want" ]; then
		td_say "a real repository root answered '$got', not the neighbour derivation '$want'"
		return 1
	fi
	got=$(td_probe 'checkout' "$td_fx") || return 1
	if [ "$got" != "$want" ]; then
		td_say "a cwd-relative repository root answered '$got', not '$want'"
		return 1
	fi
	return 0
}
dpn_leg '047: a real root keeps its derivation' \
	'control: repo roots, absolute and cwd-relative, still answer the neighbour wt' td_real_repo

# (e): the override survives the guard -- an explicit FACTORY_TREES is never re-derived over.
# shellcheck disable=SC2317  # reached from the legs below
td_explicit_wins() {
	local got
	got=$(td_probe "$td_fx/trees/gone-unit" "$td_fx" "$td_fx/trees") || return 1
	if [ "$got" != "$td_fx/trees" ]; then
		td_say "an explicit FACTORY_TREES was re-derived over: answered '$got'"
		return 1
	fi
	return 0
}
dpn_leg '047: explicit FACTORY_TREES still wins' \
	'control: the guard fixes the derivation, not the override' td_explicit_wins
