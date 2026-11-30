# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 019-install-env-pin.sh -- the install legs answer the FIXTURE, never the caller's environment
# (#18, H-0436).
#
# `pos_install` pinned FACTORY_DIR, ROOT, LOG, LEDGER and RUN -- but not `FACTORY_HARNESS` or
# `FACTORY_BASE`, and `install-timer.sh` asks THOSE for the trunk position it refuses on. A tick
# exports the harness environment by design, so every `make verify` from inside a tick handed the
# installer the operator's live tree: `install_refuses_stale` grepped for a behind-count about a
# fixture it planted and got the host's answer instead. Measured 29 Nov on the tick host: 23
# install/005 legs red against green trunk, 0 red the same evening with `env -u FACTORY_HARNESS
# -u FACTORY_ROOT …` -- one commit between the two readings, nothing else changed.
#
# The polarities:
#   (a) the leak itself, planted: an ambient FACTORY_HARNESS naming an UP-TO-DATE decoy, the
#       fixture root two behind -- the refusal must still arrive, and name the fixture's count,
#       because `pos_install` pins FACTORY_HARNESS to the tree the leg passed;
#   (b) control: the same decoy as the root installs silent -- the decoy is installable, so (a)'s
#       refusal is the fixture's position, not a broken installer;
#   (c) the wiring bargain (#425): the pin line and the door re-bind are shipped text, and a leg
#       that only greps keeps them there.
pin_work=$work/inst019
pin_up=$pin_work/upstream
pin_bin=$pin_work/bin
pin_units=$pin_work/xdg

# A private, quiet installer box: the same four shims `pos_install` runs behind, rebuilt here so
# this file does not depend on the position of the fixture it is named for.
mkdir -p -- "$pin_bin" "$pin_units" "$pin_work"
printf '#!/usr/bin/env bash\ncase "$1 $2" in "auth status") exit 0 ;; esac\nexit 9\n' >"$pin_bin/gh"
printf '#!/usr/bin/env bash\nexit 0\n' >"$pin_bin/systemctl"
printf '#!/usr/bin/env bash\nprintf "yes\\n"\nexit 0\n' >"$pin_bin/loginctl"
for pin_tool in opencode go gofmt make python3; do
	printf '#!/usr/bin/env bash\nexit 0\n' >"$pin_bin/$pin_tool"
done
chmod +x "$pin_bin"/*

# pin_repo_pair -> $pin_stale (two behind its origin/main, as git last learned it) and
# $pin_decoy (current). The installer never fetches, which is exactly why an ambient harness
# tree answers the question when the leg forgets to pin one.
# pin_up is a BARE upstream -- the mover must be able to push the world forward while clones
# watch it, which a checked-out non-bare refuses (measured: receive.denyCurrentBranch, and the
# leg then truthfully reports it cannot plant its precondition).
pin_seed=$pin_work/seed
git init -q --bare -b main "$pin_up" || pin_moved=0
git -C "$pin_up" config user.email fixture@invalid || pin_moved=0
git -C "$pin_up" config user.name fixture || pin_moved=0
# `rm -rf` before every clone is load-bearing, not tidiness: the suite runs with `set -e`, and a
# clone over a path an earlier run left (fixture roots are reused until restart) fails -- and an
# unguarded failing statement at SOURCE time ends the whole suite silently here, verdict line
# never printed (measured 29 Nov: 286 legs never ran and make exited with no explanation).
rm -rf -- "$pin_seed"
git clone -q "$pin_up" "$pin_seed" 2>/dev/null || pin_moved=0
{
	git -C "$pin_seed" config user.email fixture@invalid
	git -C "$pin_seed" config user.name fixture
	printf 'base\n' >"$pin_seed/README"
	mkdir -p "$pin_seed/factory"
	cp "$HERE/factory.sh" "$pin_seed/factory/factory.sh"
	chmod +x "$pin_seed/factory/factory.sh"
	git -C "$pin_seed" add -A
	git -C "$pin_seed" commit -qm 'fixture trunk'
	git -C "$pin_seed" push -q origin main
} 2>/dev/null
pin_moved=0
pin_stale=$pin_work/stale
git clone -q "$pin_up" "$pin_stale" || pin_moved=0
git -C "$pin_stale" config user.email fixture@invalid || pin_moved=0
git -C "$pin_stale" config user.name fixture || pin_moved=0
pin_moved=0
(
	git clone -q "$pin_up" "$pin_work/mover" 2>/dev/null
	git -C "$pin_work/mover" config user.email fixture@invalid
	git -C "$pin_work/mover" config user.name fixture
	for i in 1 2; do
		printf 'advance %s\n' "$i" >>"$pin_work/mover/README"
		git -C "$pin_work/mover" commit -qam "advance $i" || exit 1
	done
	git -C "$pin_work/mover" push -q origin main || exit 1
) && pin_moved=1
git -C "$pin_stale" fetch -q origin || pin_moved=0
pin_decoy=$pin_work/decoy
git clone -q "$pin_up" "$pin_decoy" 2>/dev/null || pin_moved=0
git -C "$pin_decoy" config user.email fixture@invalid || pin_moved=0
git -C "$pin_decoy" config user.name fixture || pin_moved=0

pin_say() { printf '            %s\n' "$1" >&2; }

# `pos_install` is the shipped function under test. In the suite it is already defined (this file
# is sourced after the install section); standalone, extract the definition verbatim from the
# file so the smoke run and the suite run drive the SAME text. Its fixtures' names are rebound
# to this file's box either way.
if ! declare -F pos_install >/dev/null; then
	eval "$(awk '/^pos_install\(\)/,/^}/' "$HERE/selftest.sh")"
fi
pos_bin=$pin_bin
pos_units=$pin_units
pos_log=$pin_work/poslog
mkdir -p -- "$pos_log"

# (a) the leak planted: the shipped `pos_install` called with an ambient FACTORY_HARNESS naming
# an UP-TO-DATE decoy and an ambient FACTORY_BASE naming no branch; the fixture is two behind;
# the refusal must arrive, with the position sentence, because the pin line overrides the leak.
# (A subshell, so the export cannot reach any later file sourced after this one.)
pin_leak_refused() {
	[ "$pin_moved" = 1 ] || { pin_say 'the fixture pair could not be planted -- the leg cannot plant its precondition'; return 1; }
	(
		export FACTORY_HARNESS="$pin_decoy" FACTORY_BASE=trunk
		pos_install "$pin_stale" "$pin_stale" --install
		if [ "$pos_rc" = 0 ]; then
			pin_say 'the install ran on a two-behind fixture because the ambient HARNESS said current:'
			printf '%s\n' "$pos_out" | sed 's/^/              /'
			exit 1
		fi
		printf '%s\n' "$pos_out" | grep -qiF 'behind' || {
			pin_say 'it refused, but not on position -- a different rule decided (a):'
			printf '%s\n' "$pos_out" | sed 's/^/              /'
			exit 1
		}
	)
}
dpn_leg '019: the ambient host harness cannot answer for the fixture' \
	'ambient HARNESS current + fixture two behind -> still refuses' pin_leak_refused

# (b) control: the same shipped function, no leak, on the up-to-date decoy installs silent --
# so (a) rested on the pin, not on a broken installer or a shims box that never installs.
pin_decoy_installs() {
	local rc=0 out
	(
		pos_install "$pin_decoy" "$pin_decoy" --install
		rc=$pos_rc
		out=$pos_out
		[ "$rc" = 0 ] || {
			pin_say 'the control install refused -- the box, not the pin, decided (a) too:'
			printf '%s\n' "$out" | sed 's/^/              /'
			exit 1
		}
	)
}
dpn_leg '019: control: the up-to-date tree installs silent' \
	'same installer, same shims, position 0 -> rc 0' pin_decoy_installs

# (c) the wiring bargain: the two texts #18 shipped are grepped so a future edit that drops the
# pin or the door re-bind reddens here instead of 23 legs red on someone's tick.
pin_wired() {
	local self="$HERE/selftest.sh"
	grep -qF 'FACTORY_HARNESS="$harness" FACTORY_BASE=main' "$self" || {
		pin_say 'pos_install no longer pins the installer pair -- #18 is undone:'
		grep -n 'FACTORY_REPO=example/repo FACTORY_DIR' "$self" | sed 's/^/              /' >&2
		return 1
	}
	grep -qF 'FACTORY_HARNESS=$(cd -- "$HERE/.." && pwd)' "$self" || {
		pin_say 'the door re-bind is gone -- ambient FACTORY_HARNESS survives sourcing again'
		return 1
	}
	return 0
}
dpn_leg '019: the pin and the re-bind are shipped text' \
	'wired_into_verify: both sentences must stand in selftest.sh' pin_wired
