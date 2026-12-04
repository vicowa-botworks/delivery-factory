# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 590-decision-shape-help.sh -- every decision-shape refusal teaches its own fix, and a `Chose:`
# that starts with a recorded option passes even with commentary after it (H-0452).
#
# The cost (measured 3 Dec): one unit tick logged TEN refused decision entries
# (`20261203T102602Z.unclaimed:25.log`) -- chose strings paraphrased past the option, checkpoints
# wrapped in backticks, missing bullets named without their full set. Each refusal costs a commit
# and a gate cycle; the gate itself is seconds, but units learn the shape only by failing inside
# the nine-minute `make verify`. The same traps bit a session hand twice the same morning
# (H-0449's four amend rounds). The repair in scripts/check-decisions.py: the refusal messages
# now carry the fix (`the required bullets are Question, Options, Chose, Why, Checkpoint`, `write
# the bare sha alone, no backticks or prose`, `paste one recorded option verbatim after
# 'Chose: '`), `Chose` accepts a recorded option as a PREFIX so trailing commentary is legal, and
# the skill says to run the seconds-long gate standalone before the nine-minute one.
#
# What the legs pin:
#   (a) control: a well-shaped entry passes -- the teaching never became a new refusal;
#   (b) the prefix polarity: commentary after a verbatim option passes; a paraphrase still refuses,
#       and the refusal carries the paste instruction;
#   (c) the checkpoint refusal names the bare-sha shape;
#   (d) the missing-field refusal lists the full required set.
it590_tree() {
	local d=$1 body=$2 sha
	rm -rf -- "$d" || return 1
	mkdir -p -- "$d/scripts" "$d/factory/DECISIONS" || return 1
	cp -- "$HERE/../scripts/check-decisions.py" "$d/scripts/" || return 1
	git init -q -b main -- "$d" || return 1
	git -C "$d" config user.email fixture@invalid || return 1
	git -C "$d" config user.name fixture || return 1
	git -C "$d" commit -q --allow-empty -m 'fixture: a commit an entry can cite' || return 1
	sha=$(git -C "$d" rev-parse HEAD) || return 1
	{
		printf '## H-0001 · Does the gate teach its own repair?\n\n'
		printf '%b\n' "${body//SHA/$sha}"
	} >"$d/factory/DECISIONS/H-0001.md" || return 1
	return 0
}

it590_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

it590_run() { # <dir> -> verdict in $it590_out, rc = gate rc
	(cd -- "$1" && python3 scripts/check-decisions.py) >"$it590_out" 2>&1
}

it590_good() {
	# (a) well-shaped: exact Chose, bare sha.
	it590_tree "$1" '- Question: does a clean entry still pass after the messages grew?
- Options: pass | refuse a clean entry
- Chose: pass
- Why: a gate that teaches must not trade false passes for false refusals.
- Checkpoint: SHA' || return 1
	it590_out="$2"
	it590_run "$1" && return 0
	it590_say 'a well-shaped entry was refused; verdict:'
	sed 's/^/              /' "$it590_out" >&2
	return 1
}

it590_prefix_and_paraphrase() {
	# (b) commentary after a verbatim option passes; a paraphrase refuses with the paste hint.
	it590_tree "$1" '- Question: does commentary after the option break the match?
- Options: chose the narrow fix | chose the broad fix
- Chose: chose the narrow fix -- the broad one would have touched the anchor ratchet.
- Why: the prefix keeps the anti-drift promise: the option text is present verbatim or the
  entry refuses.
- Checkpoint: SHA' || return 1
	it590_out="$2"
	it590_run "$1" || {
		it590_say 'a Chose that STARTS with a recorded option was refused; verdict:'
		sed 's/^/              /' "$it590_out" >&2
		return 1
	}
	it590_tree "$1" '- Question: and a paraphrase of the same option?
- Options: chose the narrow fix | chose the broad fix
- Chose: the narrow fix was picked, narrowly
- Why: paraphrase is exactly the drift the match exists to refuse.
- Checkpoint: SHA' || return 1
	it590_run "$1" && { it590_say 'a paraphrased Chose passed -- the match went vacuous'; return 1; }
	grep -qF "paste one recorded option verbatim after 'Chose: '" "$it590_out" || {
		it590_say 'the refusal did not carry the paste instruction:'
		sed 's/^/              /' "$it590_out" >&2
		return 1
	}
	return 0
}

it590_checkpoint_shape() {
	# (c) the backticked checkpoint refuses and names the bare-sha shape.
	it590_tree "$1" '- Question: does the checkpoint refusal teach the shape?
- Options: accept a bare sha | accept prose around the sha
- Chose: accept a bare sha
- Why: `git revert` takes an argument, not a sentence.
- Checkpoint: `SHA`.' || return 1
	it590_out="$2"
	it590_run "$1" && { it590_say 'a backticked checkpoint passed'; return 1; }
	grep -qF 'bare sha alone, no backticks or prose' "$it590_out" || {
		it590_say 'the checkpoint refusal did not name the shape:'
		sed 's/^/              /' "$it590_out" >&2
		return 1
	}
	return 0
}

it590_missing_lists_all() {
	# (d) a missing Options bullet: the refusal lists the full required set.
	it590_tree "$1" '- Question: what exactly does an entry need?
- Chose: escalated
- Why: the set is short and the refusal can just say it.
- Checkpoint: n/a' || return 1
	it590_out="$2"
	it590_run "$1" && { it590_say 'an entry missing Options passed'; return 1; }
	grep -qF 'required bullets are Question, Options, Chose, Why, Checkpoint' "$it590_out" || {
		it590_say 'the missing-field refusal did not list the full set:'
		sed 's/^/              /' "$it590_out" >&2
		return 1
	}
	return 0
}

it590_out=$work/it590.last.out

claim_leg '590: a well-shaped entry still passes'      it590_good "$work/it590-a" "$it590_out"
claim_leg '590: Chose prefix passes, paraphrase taught' it590_prefix_and_paraphrase "$work/it590-b" "$it590_out"
claim_leg '590: checkpoint refusal names bare sha'     it590_checkpoint_shape "$work/it590-c" "$it590_out"
claim_leg '590: missing fields listed in full'         it590_missing_lists_all "$work/it590-d" "$it590_out"
