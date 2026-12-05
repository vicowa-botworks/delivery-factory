# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 570-resolver-url-forms.sh -- the repository identity derives from both real URL forms, and the
# two readers carry ONE shipped expression (#69, H-0446).
#
# The defect (measured 2 Dec, first activation of a freshly installed unit): the target resolver
# in `factory_preflight` reduced `git remote get-url origin` with
# `s#^([^/]+[:/])?([^/]+/[^/]+)$#` after the suffix strip, which matches the SSH scp form only --
# in `https://host/owner/name` the scheme can consume at most one slash before `[^/]+`, so the
# match answers NOTHING and `FACTORY_REPO` stayed empty. The fallback, `gh repo view`, died rc=2
# against this box's abox shim ("repo-view returns the GitHub API repo object, not gh's view
# fields"), so the preflight died on `cannot determine the repository from origin` and the unit
# failed EVERY activation while `list-timers` showed the timer active. The harness reader
# `factory_harness_repo` had already measured that same regex dead on 27 Nov and fixed itself;
# the resolver was left behind, and no leg ever drove the resolver with a URL at all -- every
# fixture passes `FACTORY_REPO=` explicitly, which short-circuits the derivation.
#
# What the legs pin, and the polarities:
#   (a) one expression: both call sites that pipe an origin URL to sed carry byte-identical
#       programs, and that program strips a `scheme://` prefix -- the drift that produced #69
#       was one reader fixed and the other left, so the copy is what this refuses;
#   (b) the resolver end to end: `factory_preflight` with `FACTORY_REPO` empty derives
#       owner/name from an https origin (the live shape), and from an SSH scp origin;
#   (c) control: a tree with no origin is still refused by the named sentence -- fixing the
#       parser must not manufacture an identity out of nothing.
it570_work=$work/inst570
mkdir -p -- "$it570_work" "$it570_work/log" "$it570_work/dir" "$it570_work/bin"
it570_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

# gh answers `auth status` and nothing else -- the resolver must not reach `repo view` on the
# URL path, so an honest stub is also the tripwire that it did not. opencode only has to exist
# for the PATH loop.
printf '#!/usr/bin/env bash\ncase "$1 $2" in "auth status") exit 0 ;; esac\nexit 9\n' \
	>"$it570_work/bin/gh"
printf '#!/usr/bin/env bash\nexit 0\n' >"$it570_work/bin/opencode"
chmod +x "$it570_work/bin"/*

# it570_tree <name> <url-or-NONE> -- a planted target: one init, identity the next line, and an
# origin of the asked form (house seed shape, H-0059).
it570_tree() {
	local d=$it570_work/$1 url=$2
	rm -rf -- "$d"
	git init -q -b main "$d" || return 1
	git -C "$d" config user.email fixture@invalid || return 1
	git -C "$d" config user.name fixture || return 1
	printf 'base\n' >"$d/README" || return 1
	git -C "$d" add -A || return 1
	git -C "$d" commit -qm 'fixture: the trunk under a named origin' || return 1
	[ "$url" = NONE ] || git -C "$d" remote add origin "$url" || return 1
	printf '%s\n' "$d"
}

# it570_preflight <tree> -- one `factory_preflight` in a subshell that owns its whole
# environment (#18: no ambient FACTORY_* through the door), echoing stdout and stderr together.
# `$HERE` is the harness directory, the 530 convention for legs that need `common.sh`; the
# source stays under `selftest.d/` only through the `run_selftest_d_legs` loop.
it570_preflight() {
	local tree=$1
	env PATH="$it570_work/bin:$PATH" HOME="$it570_work/home" \
		FACTORY_DIR="$it570_work/dir" FACTORY_LOG="$it570_work/log" \
		FACTORY_LEDGER="$it570_work/ledger" FACTORY_ROOT="$tree" \
		FACTORY_HARNESS="$it570_work/harness" FACTORY_BASE=main \
		FACTORY_REPO='' FACTORY_REVIEWER='reviewer-other' FACTORY_REVIEWER_TEAM='' \
		GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null \
		bash -c "source '$HERE/common.sh'; factory_preflight; printf 'RESOLVED=%s\n' \"\$FACTORY_REPO\"" 2>&1
}

# shellcheck disable=SC2317  # reached from the legs below
it570_one_expression() {
	local progs n
	# Every line that follows an origin read piped into sed, whitespace-normalised. Two exist in
	# the shipped file -- `factory_harness_repo` and the target resolver -- and #69 was exactly
	# these two disagreeing, so: refuse if a reader stopped piping at all (count moves), and
	# refuse if the surviving programs differ (the drift itself).
	progs=$(awk '/remote get-url origin 2>\/dev\/null [|]$/{getline; gsub(/^[ \t]+/,""); print}' \
		"$HERE/common.sh")
	n=$(printf '%s\n' "$progs" | grep -c .)
	[ "$n" = 2 ] || {
		it570_say "expected two origin-read-into-sed call sites in factory/common.sh, found $n:"
		printf '%s\n' "$progs" | it570_say
		return 1
	}
	if [ "$(printf '%s\n' "$progs" | sort -u | wc -l)" != 1 ]; then
		it570_say 'the two readers carry DIFFERENT slug programs -- the drift #69 measured:'
		printf '%s\n' "$progs" | it570_say
		return 1
	fi
	printf '%s\n' "$progs" | grep -qF -e "s#^[^/]+://##" || {
		it570_say 'the shared program no longer strips a scheme:// prefix, so the https form'
		it570_say 'is back to answering empty for the resolver.'
		return 1
	}
	return 0
}

# shellcheck disable=SC2317
it570_https() {
	local tree out
	tree=$(it570_tree https 'https://github.com/example/repo.git') || {
		it570_say 'precondition: the https-origin fixture cannot be planted.'
		return 1
	}
	out=$(it570_preflight "$tree")
	printf '%s\n' "$out" | grep -qxF 'RESOLVED=example/repo' || {
		it570_say 'preflight did not derive example/repo from an https origin -- the live'
		it570_say 'failure of 2 Dec, where the regex answered empty and the unit died at:'
		printf '%s\n' "$out" | it570_say
		return 1
	}
	return 0
}

# shellcheck disable=SC2317
it570_ssh() {
	local tree out
	tree=$(it570_tree ssh 'git@github.com:example/repo.git') || {
		it570_say 'precondition: the ssh-form fixture cannot be planted.'
		return 1
	}
	out=$(it570_preflight "$tree")
	printf '%s\n' "$out" | grep -qxF 'RESOLVED=example/repo' || {
		it570_say 'preflight lost the SSH scp form it always answered:'
		printf '%s\n' "$out" | it570_say
		return 1
	}
	return 0
}

# shellcheck disable=SC2317
it570_no_origin_still_refused() {
	local tree out
	tree=$(it570_tree noorigin NONE) || {
		it570_say 'precondition: the origin-less fixture cannot be planted.'
		return 1
	}
	out=$(it570_preflight "$tree")
	if printf '%s\n' "$out" | grep -qxF 'RESOLVED=example/repo'; then
		it570_say 'an origin-less tree resolved an identity -- the fix must manufacture'
		it570_say 'nothing out of nothing.'
		return 1
	fi
	printf '%s\n' "$out" | grep -qF 'cannot determine the repository from origin' || {
		it570_say 'the origin-less tree neither resolved nor printed the named refusal:'
		printf '%s\n' "$out" | it570_say
		return 1
	}
	return 0
}

claim_leg '570: one slug program, both readers'    it570_one_expression
claim_leg '570: preflight resolves https origin'    it570_https
claim_leg '570: preflight resolves ssh-form origin' it570_ssh
claim_leg '570: origin-less tree still refused'     it570_no_origin_still_refused
