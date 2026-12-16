# shellcheck shell=bash
# shellcheck disable=SC2154
# selftest-fixture.sh -- the fixture's scripted broker door and the control mutator that reaches
# common.sh (#142). Sourced by `factory/selftest.sh` beside the `mkdir -p` that creates $proc_bin.
#
# Why this is its own file: `factory/selftest.sh` carries some 170 anchored `selftest.sh:NNNN`
# citations in the decision logs, and the gate checks them line for line with no window
# (check-decisions.py) -- an inserted line anywhere mid-file shifts every citation below it and
# the gate refuses. So the fixture code that grows with a new door goes here, where nothing cites
# it, and the sourcing site stays net-zero. The shape is the one the legs in `selftest.d/` already
# use: sourced into the suite's shell, functions available to every box below.
#
# The scripted broker: the conflict arm's push rides `abox`, not raw git (#142), so every fixture
# box that reaches the push meets this door instead of the real one -- `proc_run` puts $proc_bin
# first on PATH. Modes are explicit and the default is a loud refusal: a box that reaches the
# write without saying what the write should do is a box being wrong, the way `fake-ssh-push`
# keeps it.
#   park  -- hold for FAKE_ABOX_HOLD seconds, then fail with a broker sentence (#419's park, moved
#            to the write side: the bound is what must kill it)
#   push  -- move the ref into the private bare FAKE_ABOX_REAL, the way a taken push does
#   fail  -- refuse at once with a broker sentence (the shape a box expecting CONFLICT-UNPUSHED
#            quotes; #183's silence is a different shape, and no box here pins it)
cat >"$proc_bin/abox" <<'FAKEABOX'
#!/usr/bin/env bash
rec=${FAKE_ABOX_REC:-/dev/null}
[ "${1:-}" = push ] || { printf 'the scripted broker was asked for no verb this box knows: %s\n' "$*" >&2; exit 255; }
shift
repo='' ref='' cwd=''
while [ $# -gt 0 ]; do
	case "$1" in
	--repo) [ $# -ge 2 ] || { printf 'the scripted broker got a truncated flag: %s\n' "$1" >&2; exit 255; }; repo=$2; shift 2 ;;
	--ref) [ $# -ge 2 ] || { printf 'the scripted broker got a truncated flag: %s\n' "$1" >&2; exit 255; }; ref=$2; shift 2 ;;
	--cwd) [ $# -ge 2 ] || { printf 'the scripted broker got a truncated flag: %s\n' "$1" >&2; exit 255; }; cwd=$2; shift 2 ;;
	*) shift ;;
	esac
done
printf 'abox push --repo %s --ref %s --cwd %s\n' "$repo" "$ref" "$cwd" >>"$rec"
case "${FAKE_ABOX_MODE:-}" in
park)
	sleep "${FAKE_ABOX_HOLD:-8}"
	printf 'abox: broker: connection timed out\n' >&2
	exit 1 ;;
push)
	git -C "${cwd:?FAKE_ABOX_MODE=push needs --cwd}" push --quiet \
		"${FAKE_ABOX_REAL:?FAKE_ABOX_MODE=push needs FAKE_ABOX_REAL}" \
		"${ref#heads/}:refs/heads/${ref#heads/}" ;;
fail)
	printf 'abox: broker: refused the ref %s\n' "$ref" >&2
	exit 1 ;;
*)
	printf 'the scripted broker was asked for a mode no box sets: %s\n' "${FAKE_ABOX_MODE:-<unset>}" >&2
	exit 255 ;;
esac
FAKEABOX
chmod +x "$proc_bin/abox"

# proc_mutate_common_last <needle> -> the fixture's common.sh with the LAST line carrying needle
# replaced by $PROC_MUT_LINE. The #419 push family's control needs this shape once the bound moved
# into `factory_broker_push` (common.sh, #142): the mutant strips the bound from the door itself,
# and the factory.sh-only mutator in selftest.sh cannot reach it. Same refusals, same checks,
# other file.
proc_mutate_common_last() { # <needle>
	local needle=$1 hits
	hits=$(grep -cF -- "$needle" "$HERE/common.sh" || true)
	[ "$hits" -ge 1 ] || {
		printf '            nothing in factory/common.sh carries %s, so this control ran shipped\n' "$needle" >&2
		printf '            code while reporting a mutation.\n' >&2
		return 1
	}
	if ! PROC_MUT_NEEDLE=$needle awk -v n="$hits" '
		{
			if (index($0, ENVIRON["PROC_MUT_NEEDLE"]) && ++seen == n) {
				if (length(ENVIRON["PROC_MUT_LINE"]) > 0) print ENVIRON["PROC_MUT_LINE"]
				next
			}
			print
		}' "$HERE/common.sh" >"$proc_dir/common.sh"; then
		printf '            the mutant could not be written at all: the pass would have run shipped code\n' >&2
		printf '            or none. A dead mutant is not a guilty one.\n' >&2
		return 1
	fi
	[ -s "$proc_dir/common.sh" ] || {
		printf '            the mutant is empty: a dead mutant, not a guilty one.\n' >&2
		return 1
	}
	if [ -n "${PROC_MUT_LINE:-}" ]; then
		grep -qF -- "$PROC_MUT_LINE" "$proc_dir/common.sh" || {
			printf '            the mutant line is not in the copy, so the control ran shipped code:\n' >&2
			printf '              %s\n' "$PROC_MUT_LINE" >&2
			return 1
		}
	fi
	bash -n "$proc_dir/common.sh" || {
		printf '            the mutant does not parse: the pass would die before it journalled a row,\n' >&2
		printf '            and the control would read as the effect it claims to test.\n' >&2
		return 1
	}
	cmp -s "$HERE/common.sh" "$proc_dir/common.sh" && {
		printf '            the mutant is byte-identical to the shipped file, so this control\n' >&2
		printf '            measured nothing.\n' >&2
		return 1
	}
	return 0
}