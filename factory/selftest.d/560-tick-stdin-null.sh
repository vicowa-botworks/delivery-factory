# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 560-tick-stdin-null.sh -- the tick's model run does not inherit the dispatch loop's stdin.
#
# The loop ranks its workable rows and feeds them to `while read` through a process substitution, so
# fd 0 of that loop IS the pipe holding the rows -- and fd 0 is inherited. The dispatch line hands
# the child `>"$log" 2>&1` and nothing on stdin, so the session reads the queue. On the live pass of
# 30 Nov 03:50:31Z the supervisor (pid 2146281), its `timeout` wrapper (21462812) and the dispatched
# unit's own `opencode --standalone run` (2148613) each held fd 0 and fd 63 on pipe:[53756087]: six
# descriptors in the whole of /proc and every one `lr-x`, a read end with no writer left open, so
# the rows still buffered when the `printf | sort` subshell exited survive for the session to eat.
# What that costs, both halves measured on that one pass (delivery-factory #36):
#   (a) the rows the loop never reached are spliced into the instruction of the single unit that was
#       started -- the nine workable rows minus the one the loop read = the eight `branch_without_pr`
#       lines that unit was handed after the scratch paragraph, verbatim and in the loop's sort
#       order -- and a unit that acts on them runs someone else's ticket in its own tree;
#   (b) the loop's next `read` hits EOF, so one tick is started per pass whatever the queue holds:
#       19 of 19 `TICK-START` lines since 2026-11-29T20:17:31Z name `checks_failing:527` while every
#       pass closes `ticks_started=1` against `QUEUED 9 unit(s) remain`.
#
# The polarities, and what each one refuses to let happen silently:
#   (a) the fixture's own precondition: a child that inherits the loop's stdin reads the rows the
#       loop never got, and the loop then starts ONE tick. On a fixture where that does not happen
#       this leg is RED and says its fixture is broken -- a control that cannot fail certifies
#       nothing;
#   (b) the shipped invoke: the command the dispatcher starts with `--kill-after` closes with
#       `</dev/null`. The extraction is asserted non-empty BEFORE the token is looked for, because a
#       scanner whose errors are swallowed prints an empty answer and the empty answer is the same
#       sentence as "the token is gone" and as "the anchor moved" -- the class `H-0423` filed;
#   (c) the behaviour the token buys, asserted unconditionally rather than derived from (b): with the
#       redirect the loop starts every row and no child reads a single line. Drop the token and (b)
#       and (c) both go red -- (b) because the text lost it, (c) because the rows start moving again.

sp560_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

sp560_dir=$work/stdin-560
mkdir -p "$sp560_dir" || sp560_say 'precondition: the fixture root is not writable.'

# The stub stands in for the model run. It reads stdin to EOF and records how many lines it took --
# which is the whole question: a tick's session has no business reading anything.
cat >"$sp560_dir/stub.sh" <<'SP560'
#!/usr/bin/env bash
n=0
while IFS= read -r _line; do n=$((n + 1)); done
printf '%s\n' "$n"
SP560
chmod +x "$sp560_dir/stub.sh"

# sp560_pass <with-null|without-null> -- the dispatch loop's shape and no more of it: five ranked
# rows through a process substitution, one child per row up to a budget of five, the child's
# stdout/stderr redirected as the shipped invoke redirects them. Prints `started=<n> took=<lines>`
# where <lines> is everything every child pulled off fd 0.
sp560_pass() {
	local mode=$1 started=0 row out total=0
	while IFS= read -r row; do
		[ "$started" -ge 5 ] && break
		if [ "$mode" = with-null ]; then
			out=$("$sp560_dir/stub.sh" </dev/null 2>/dev/null)
		else
			out=$("$sp560_dir/stub.sh" 2>/dev/null)
		fi
		total=$((total + ${out:-0}))
		started=$((started + 1))
	done < <(printf '%s\n' '1 row-one' '2 row-two' '3 row-three' '4 row-four' '5 row-five' |
		sort -n)
	printf 'started=%s took=%s\n' "$started" "$total"
}

# ---- (a) does this fixture leak at all? Without the redirect the first child must eat the four
# rows behind it and the loop must then find EOF.
sp560_ground() {
	local got
	got=$(sp560_pass without-null)
	if [ "$got" != 'started=1 took=4' ]; then
		sp560_say "fixture: with the child INHERITING fd 0 this loop printed '$got',"
		sp560_say 'not `started=1 took=4`. The leak the ticket is about is what this arm has to'
		sp560_say 'reproduce: one child drains the buffered rows and the loop starts one tick. On a'
		sp560_say 'fixture where it does not, the legs below would be green about nothing.'
		return 1
	fi
	return 0
}
claim_leg 'fixture: an inherited stdin drains the queue' sp560_ground

# ---- (b) the shipped text. Anchor on the dispatcher's own kill-after argument, then read the line
# that closes that command; both are the dispatcher's, so no other `timeout` in the file answers.
sp560_tail=$(awk '
	index($0, "kill-after=\"$FACTORY_TICK_KILL_AFTER\"") { hit = 1; next }
	hit && index($0, "|| status=") { print; exit }
' "$HERE/factory.sh" 2>"$sp560_dir/awk.err")

sp560_shipped() {
	if [ -z "${sp560_tail:-}" ]; then
		sp560_say "the extraction printed nothing from $HERE/factory.sh"
		sp560_say "(awk: $(tr '\n' ' ' <"$sp560_dir/awk.err" 2>/dev/null)). It looks for the line"
		sp560_say 'closing the command that opens with --kill-after="$FACTORY_TICK_KILL_AFTER",'
		sp560_say 'the one command in the file that starts a tick. An empty answer here is not'
		sp560_say 'evidence the token went missing -- it is evidence this leg can no longer see the'
		sp560_say 'invoke, which is why the answer is checked before the token is.'
		return 1
	fi
	case "$sp560_tail" in
	*'</dev/null'*) return 0 ;;
	esac
	sp560_say "the tick's invoke closes $(printf '%s' "$sp560_tail" | sed 's/^[[:space:]]*//')."
	sp560_say 'No </dev/null: the dispatched session inherits the loop stdin, reads the rows the'
	sp560_say 'loop had not reached into its own prompt, and leaves the loop an EOF -- one tick a'
	sp560_say 'pass with a queue that says otherwise (#36).'
	return 1
}
claim_leg 'the tick invoke closes its stdin' sp560_shipped

# ---- (c) the behaviour, asserted on its own: with the redirect every row is dispatched and nothing
# is read off fd 0. This is the arm that would also go red if the token were dropped, so a
# regression spends two claims and the second one names the damage, not the spelling.
sp560_fixed() {
	local got
	got=$(sp560_pass with-null)
	if [ "$got" != 'started=5 took=0' ]; then
		sp560_say "with fd 0 closed on the invoke this loop printed '$got',"
		sp560_say 'not `started=5 took=0`. Either a child still read queue rows, or the loop lost'
		sp560_say 'the rows the token was added to leave it -- and the second is the real risk of'
		sp560_say 'this fix, so this leg refuses it rather than trusting the diff.'
		return 1
	fi
	return 0
}
claim_leg 'closed stdin: every row dispatches, none is read' sp560_fixed
