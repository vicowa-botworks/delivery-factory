# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 016-worktree-target.sh -- a dispatch cuts and reuses trees of the repository its queue belongs
# to, not of whatever repository happens to hold the harness (#16, H-0434).
#
# #16 measured the whole cost of the missing question. `factory_worktree` resolved a branch against
# `factory_main_checkout` -- the first row of the HARNESS's own worktree list -- and when the branch
# was absent there, the arm after the failed `--track` fabricated a fresh branch off the harness's
# `origin/main` and returned it as success. For `checks_failing` -- a unit whose contract is an
# EXISTING pull request -- that is not a fallback, it is a lie: the 29 Nov `checks_failing:527`
# tick was handed a tree whose HEAD could not contain the pull request's commits, on a slug path
# shared with two other repositories of the fleet whose branch of the same name had nothing to do
# with parental-lockout's.
#
# The polarities, each a claim the shipped arms must answer on their own:
#   (a) a tree already at the slug path whose origin is NOT the dispatch's target is refused, by
#       both names -- the reuse arm must stop asking nothing of a directory it did not create;
#   (b) `checks_failing` at a branch absent from the target HALTS naming the contract, and plants
#       no tree -- absent-where-it-must-exist is a halt, never a fresh cut;
#   (c) control for (b): a new issue's unit -- no branch yet by definition -- still gets its cut
#       from the target's trunk, at the same path the halt refused to fabricate;
#   (d) a branch that exists on the TARGET (not the harness) is cut from the target's real commits
#       and its origin names the target, not the cache it was cut through -- otherwise the (a)
#       check would refuse the very tree the fix produced;
#   (e) control for (a): reuse of a tree whose origin IS the target passes -- (a) rests on the
#       mismatch, not on a blanket refusal to share a path;
#   (f) the legacy shape the whole suite was built on: a fixture box that names no repository
#       anywhere keeps the old answer -- #16 is about the case where an origin DID name the queue.
wt_fx=$work/wt016
wt_out=$wt_fx/last.out
wt_err=$wt_fx/last.err
mkdir -p -- "$wt_fx/log" "$wt_fx/run" "$wt_fx/ledger" "$wt_fx/trees"

wt_say() { printf '            %s\n' "$1" >&2; }

# wt_seed <name> -> a bare remote holding one commit on main, and an origin of its own so trees
# cut through it can be asked the same origin question production trees are asked.
# shellcheck disable=SC2317  # reached from the legs below
wt_seed() {
	local d=$wt_fx/$1.git s=$wt_fx/$1-seed
	git init -q --bare -b main "$d" || return 1
	git -C "$d" config user.email fixture@invalid || return 1
	git -C "$d" remote add origin "$d" || return 1
	git clone -q "$d" "$s" 2>/dev/null || return 1
	git -C "$s" config user.email fixture@invalid || return 1
	git -C "$s" config user.name fixture || return 1
	printf '%s\n' "$1 content" >"$s/README" || return 1
	git -C "$s" add -A || return 1
	git -C "$s" commit -qm "the $1 first commit" || return 1
	git -C "$s" push -q origin main || return 1
	# The bare must hold its own remote-tracking refs: production targets get them from the
	# pushes the fleet makes against a fetched clone, and the fallback arm reads `origin/main`.
	git -C "$d" fetch -q origin 'refs/heads/*:refs/remotes/origin/*' || return 1
	printf '%s\n' "$d"
}

# wt_call <root> <unit> <target> <branch> -- the shipped function, alone, over fixture paths.
# FACTORY_DIR sits INSIDE the root on purpose: the legacy answer for a nameless box derives from
# `$FACTORY_DIR/..`, which is exactly how the shipped fixtures are shaped.
# shellcheck disable=SC2317  # reached from the legs below
wt_call() {
	mkdir -p -- "$1/factory"
	( cd -- "$1" && env \
		FACTORY_DIR="$1/factory" FACTORY_ROOT="$1" FACTORY_HARNESS="$1" \
		FACTORY_LOG="$wt_fx/log" FACTORY_RUN="$wt_fx/run" FACTORY_LEDGER="$wt_fx/ledger" \
		FACTORY_TREES="$wt_fx/trees" \
		bash -c '. "'"$HERE"'/common.sh" >/dev/null 2>&1; factory_worktree "$@"' \
			sh "$4" "$2" "$3" ) >"$wt_out" 2>"$wt_err"
}

mkdir -p -- "$wt_fx"
wt_remoteA=$(wt_seed repoA)
wt_remoteB=$(wt_seed repoB)
wt_rootA=$wt_fx/checkoutA
git clone -q "$wt_remoteA" "$wt_rootA"
git -C "$wt_rootA" config user.email fixture@invalid
git -C "$wt_rootA" config user.name fixture
# branch feat-b exists on remote B only -- the fleet collision in miniature.
git -C "$wt_fx/repoB-seed" checkout -qb feat-b
git -C "$wt_fx/repoB-seed" commit -q --allow-empty -m 'the feat-b commit B alone holds'
git -C "$wt_fx/repoB-seed" push -q origin feat-b

# (a) the measured fault, first half: a tree at the slug path belongs to another repository.
wt_wrong_origin() {
	mkdir -p -- "$wt_fx/trees/agent-shared" || return 1
	git init -q "$wt_fx/trees/agent-shared" || return 1
	git -C "$wt_fx/trees/agent-shared" config user.email fixture@invalid || return 1
	git -C "$wt_fx/trees/agent-shared" remote add origin "$wt_remoteA" || return 1
	if wt_call "$wt_rootA" issue:9 "$wt_remoteB" agent-shared; then
		wt_say 'it REUSED a tree of repository A for a dispatch targeting repository B:'
		sed 's/^/              /' "$wt_out" >&2
		return 1
	fi
	grep -qF 'refusing to reuse' "$wt_err" || {
		wt_say 'it refused, but not the reuse question -- some other rule decided (a):'
		sed 's/^/              /' "$wt_err" >&2
		return 1
	}
	if ! grep -qF "$wt_remoteA" "$wt_err" || ! grep -qF "$wt_remoteB" "$wt_err"; then
		wt_say 'the refusal did not name BOTH origins -- reader cannot tell wrong from missing:'
		sed 's/^/              /' "$wt_err" >&2
		return 1
	fi
	return 0
}
dpn_leg '016: reuse asks the tree who it is' \
	'slug-path tree of repo A + dispatch to repo B -> refuse, naming both origins' wt_wrong_origin

# (b) the measured fault, second half: the fabrication. checks_failing names an existing pull
# request; its branch absent from the target is a halt, and the path must stay empty.
wt_fabrication_halts() {
	if wt_call "$wt_rootA" checks_failing:527 '' ghost-branch; then
		wt_say 'it returned a tree for checks_failing at a branch nowhere on the target --'
		wt_say 'the fabrication is back:'
		sed 's/^/              /' "$wt_out" >&2
		return 1
	fi
	grep -qF 'names an existing branch' "$wt_err" || {
		wt_say 'it refused, but not as a contract breach -- (b):'
		sed 's/^/              /' "$wt_err" >&2
		return 1
	}
	[ ! -e "$wt_fx/trees/ghost-branch" ] || { wt_say 'it refused AND planted the tree anyway'; return 1; }
	return 0
}
dpn_leg '016: checks_failing halts where the branch is absent' \
	'absent-where-it-must-exist -> die, no tree fabricated' wt_fabrication_halts

# (c) control for (b) on the same path's rules: a new issue has no branch yet, so the cut from the
# target trunk is its contract; the tree must answer to the target repository.
wt_new_issue_cuts() {
	wt_call "$wt_rootA" issue:7 '' fresh-7 || {
		wt_say 'the new-issue cut refused -- (b) cannot have taught it to halt everywhere:'
		sed 's/^/              /' "$wt_err" >&2
		return 1
	}
	local want
	want=$(git -C "$wt_remoteA" rev-parse main) || return 1
	[ "$(git -C "$wt_fx/trees/fresh-7" rev-parse HEAD)" = "$want" ] || {
		wt_say 'the cut tree is not at the TARGET trunk head -- it was cut from somewhere else'
		return 1
	}
	[ "$(git -C "$wt_fx/trees/fresh-7" remote get-url origin)" = "$wt_remoteA" ] || {
		wt_say 'the cut tree names a repository other than the target:'
		git -C "$wt_fx/trees/fresh-7" remote get-url origin >&2
		return 1
	}
	return 0
}
dpn_leg '016: a new issue still gets its cut, from the target' \
	'issue unit -> tree at the target trunk head, origin = target' wt_new_issue_cuts

# (d) a branch that lives on the target, not the harness: cut from real target commits, through
# the per-target cache, with the tree naming the TARGET as its origin afterwards -- because the
# (a) check reads origins, and a cache-wearing tree would be refused by the guard it just fed.
wt_cross_repo_cut() {
	wt_call "$wt_rootA" checks_failing:527 "$wt_remoteB" feat-b || {
		wt_say 'the cross-repo cut refused although the branch IS on the target:'
		sed 's/^/              /' "$wt_err" >&2
		return 1
	}
	local want
	want=$(git -C "$wt_remoteB" rev-parse feat-b) || return 1
	[ "$(git -C "$wt_fx/trees/feat-b" rev-parse HEAD)" = "$want" ] || {
		wt_say 'the tree does not hold the commit only repository B has'
		return 1
	}
	[ "$(git -C "$wt_fx/trees/feat-b" remote get-url origin)" = "$wt_remoteB" ] || {
		wt_say 'the tree still wears the CACHE as its origin -- the next reuse of this slug'
		wt_say 'would be refused by check (a) it just satisfied:'
		git -C "$wt_fx/trees/feat-b" remote get-url origin >&2
		return 1
	}
	return 0
}
dpn_leg '016: a target-only branch is cut from the target' \
	'feat-b on B, dispatch rooted at A -> B commits, origin = B' wt_cross_repo_cut

# (e) control for (a): the SAME reuse call with a matching origin passes -- the guard is the
# mismatch, not a refusal to hand out existing trees.
wt_reuse_matches() {
	wt_call "$wt_rootA" issue:7 '' fresh-7 || {
		wt_say 'reuse of the tree this fixture cut in (c) was refused -- blanket refusal:'
		sed 's/^/              /' "$wt_err" >&2
		return 1
	}
	[ "$(cat "$wt_out")" = "$wt_fx/trees/fresh-7" ] || {
		wt_say 'reuse printed a path other than the tree it found:'
		sed 's/^/              /' "$wt_out" >&2
		return 1
	}
	return 0
}
dpn_leg '016: reuse with the target as origin still passes' \
	'control: (a) rests on the mismatch' wt_reuse_matches

# (f) the nameless box: a planted tree at the slug path in a fixture world that names no
# repository anywhere keeps the legacy answer -- reuse, no halt. (A FRESH cut always needed
# `origin/main` even before #16, so that is not the legacy shape this leg pins; the shape the
# suite's fixtures actually present is a directory already sitting at the path.)
wt_nameless_legacy() {
	local n=$wt_fx/repoN
	mkdir -p -- "$n" || return 1
	git init -q -b main "$n" || return 1
	git -C "$n" config user.email fixture@invalid || return 1
	git -C "$n" config user.name fixture || return 1
	git -C "$n" commit -q --allow-empty -m 'a box that names no remote' || return 1
	mkdir -p -- "$wt_fx/trees/nl-1" || return 1
	git init -q "$wt_fx/trees/nl-1" || return 1
	git -C "$wt_fx/trees/nl-1" config user.email fixture@invalid || return 1
	git -C "$wt_fx/trees/nl-1" config user.name fixture || return 1
	wt_call "$n" issue:1 '' nl-1 || {
		wt_say 'the nameless fixture box halted -- #16 broke the shape the suite is built on:'
		sed 's/^/              /' "$wt_err" >&2
		return 1
	}
	[ "$(cat "$wt_out")" = "$wt_fx/trees/nl-1" ] || {
		wt_say 'the nameless reuse printed something other than the planted path'
		return 1
	}
	return 0
}
dpn_leg '016: a box naming no repository keeps the legacy answer' \
	'no origin anywhere + planted tree -> reuse, no halt' wt_nameless_legacy
