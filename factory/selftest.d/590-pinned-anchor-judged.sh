# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 590-pinned-anchor-judged.sh -- the shipped gate judges a revision-qualified anchor against the
# blob it names, end to end: the falsified anchor reddens and the intact one stays green (#25).
#
# The defect (measured by #25 on `8febcf5`): `scan_citations` classified `sha:path:line` rows as
# revision-qualified and `citation_problems` returned them unjudged, so falsifying a quotation on
# such a row answered rc 0 — probe 3 of the ticket aimed a row at commit `347fa14` inside the
# clone's own store with a deliberately false quote and the run stayed green, while the same
# falsification on a plain `path:line` row refused. H-0455 made the gate open those bytes through
# `scripts/extraction-commit-map` and one batched `git cat-file`, and pinned the polarities inside
# `check-decisions.py --self-test` (which `make verify` runs) — but there the revision store is an
# INJECTED `RevisionBlobs` fixture, so neither the resolution order nor the batch call is witnessed
# by that test, and the ticket asks for exactly this pair at gate level: "the falsified anchor must
# redden, and the intact one must stay green, because today neither outcome exists to be tested."
# The rev pass also runs on the default invocation only — `--log` leaves the pinned rows named by
# nothing — so the leg drives a whole probe repository, the shape leg 008 already establishes for
# the other default-run rules.
#
# What the legs pin, and why each assertion is the witness and not a gesture:
#   (a) the falsified pinned anchor REDDENS, and its refusal names the blob's own row
#       ("line 2 reads: ...") — text only the judging arm can produce: an exempt row never
#       refuses, and no other rule quotes the blob here;
#   (b) the intact pinned anchor stays GREEN, and its run counts the row
#       ("1 `path:line` citations") — read, judged, passed;
#   (c) non-vacuity by pair: the two fixtures differ in the anchor words only, same file, same
#       pinned commit, so no store shape lets both legs pass unless the blob is really opened and
#       really compared — exemption would green (a) and break it, blanket-refusal would red (b).
rp_work=$work/rp590
rp_gate=$HERE/../scripts/check-decisions.py

rp_say() { printf '            %s\n' "$1" >&2; }

# rp_repo <dir> <intact|falsified> -- a committed file whose second line one pinned row quotes,
# honestly in one mode and with one word retyped in the other, and one filed entry carrying it.
# shellcheck disable=SC2317  # reached from the legs below
rp_repo() {
	local d=$1 mode=$2 sha quote
	rm -rf -- "$d" || return 1
	mkdir -p -- "$d/scripts" "$d/factory/DECISIONS" || return 1
	cp -- "$rp_gate" "$d/scripts/" || return 1
	printf 'first line of the file\nthe judged line carries the anchor text\nthird line\n' >"$d/f.txt" || return 1
	git init -q -b main -- "$d" || return 1
	git -C "$d" config user.email fixture@invalid || return 1
	git -C "$d" config user.name fixture || return 1
	git -C "$d" add -A || return 1
	git -C "$d" commit -qm 'fixture: a blob whose bytes an anchor can promise about' || return 1
	sha=$(git -C "$d" rev-parse HEAD) || return 1
	quote='the judged line carries the anchor text'
	[ "$mode" = falsified ] && quote='the judged line carries the anchor typo'
	{
		printf '## H-0001 · Does a pinned anchor get judged against the blob it names?\n\n'
		printf '%s\n' '- Question: the specimen row below pins one line of f.txt at the commit recorded in Checkpoint; does a default gate run open those exact bytes and grade the fragment against them?'
		printf '%s\n' '- Options: judge the fragment against the blob the coordinate names | leave the pinned row exempt while it joins the citation total'
		printf '%s\n' '- Chose: judge the fragment against the blob the coordinate names'
		printf '%s\n' '- Why: an anchor that cannot fail reports a promise the gate never keeps, which is the class #25 measured on every revision-qualified row.'
		printf '%s\n' "- Checkpoint: $sha"
		printf '\n'
		printf 'The specimen row: `%s:f.txt:2` "%s" — coordinate and anchor on one physical line.\n' "$sha" "$quote"
	} >"$d/factory/DECISIONS/H-0001.md" || return 1
	return 0
}

# shellcheck disable=SC2317  # reached from the legs below
rp_falsified_reddens() {
	rp_repo "$rp_work/red" falsified || { rp_say 'fixture build failed'; return 1; }
	local out rc
	out=$( (cd -- "$rp_work/red" && python3 scripts/check-decisions.py) 2>&1 ); rc=$?
	if [ "$rc" -eq 0 ]; then
		rp_say 'a falsified anchor on a revision-qualified row answered rc 0 -- the exemption is back:'
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	fi
	[ "$rc" -eq 1 ] || { rp_say "expected rc 1, got rc $rc"; printf '%s\n' "$out" | sed 's/^/            /' >&2; return 1; }
	if ! printf '%s\n' "$out" | grep -q 'f\.txt:2'; then
		rp_say 'the refusal never named the pinned coordinate, so it refused something else:'
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	fi
	if ! printf '%s\n' "$out" | grep -q 'line 2 reads: the judged line carries the anchor text'; then
		rp_say 'the refusal did not quote the blob row back, so the judging arm did not open the bytes:'
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	fi
	return 0
}

# shellcheck disable=SC2317  # reached from the legs below
rp_intact_stays_green() {
	rp_repo "$rp_work/green" intact || { rp_say 'fixture build failed'; return 1; }
	local out rc
	out=$( (cd -- "$rp_work/green" && python3 scripts/check-decisions.py) 2>&1 ); rc=$?
	if [ "$rc" -ne 0 ]; then
		rp_say 'an intact pinned anchor was refused against the blob it names:'
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	fi
	if ! printf '%s\n' "$out" | grep -q '1 `path:line` citations'; then
		rp_say 'the green run did not count the specimen row, so nothing was judged:'
		printf '%s\n' "$out" | sed 's/^/            /' >&2
		return 1
	fi
	return 0
}

claim_leg '590: falsified pinned anchor reddens'  rp_falsified_reddens
claim_leg '590: intact pinned anchor stays green' rp_intact_stays_green
