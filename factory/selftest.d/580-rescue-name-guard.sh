# shellcheck shell=bash
# shellcheck disable=SC2016,SC2034,SC2154
# 580-rescue-name-guard.sh -- the backup-name guard knows `rescue`, and the family's polarity is
# pinned by a test for the first time (#78, H-0449).
#
# The defect (measured 2-3 Dec): `rescue/salvage-live-20261201` is a quarantine-stash carrier --
# two `On/index/untracked` stash triplets and an untracked probe, no deliverable content -- and
# the supervisor dispatched a model at it twice, each dying at the full 2700 s ceiling
# (`TICK-DELIVERY branch_without_pr:rescue-salvage-live-20261201 exit=124` at 23:53:20Z and
# 01:34:33Z). `factory_refuseto_work` reports-and-skips safety-copy-shaped names, but its family
# was `backup[-/]* | local[-/]* | integration[-/]* | wip[-/]* | tmp[-/]* | preserve[-/]*` and
# `rescue/` -- the same sentence in another word -- was absent. #284 had already priced this
# class: `backup/*` missing `backup-tip` by one separator cost a ceiling re-deriving work that
# held an open pull request. No leg had ever pinned the family, which is how the guard could be
# widened once (H-0157) and still miss the name that cost two ceilings next.
#
# What the legs pin:
#   (a) polarity: every family member refuses with both separators, `rescue` among them; real
#       work shapes (`issue-19`, `agent/x`, `main`) and a name merely STARTING with a family
#       word without a separator (`rescuey`, `preserveit`) still dispatch -- the guard is about
#       the kind of ref, and over-refusing a real branch is the failure mode H-0157 recorded as
#       what loses;
#   (b) non-vacuity: the extraction below reads the shipped function from `factory.sh` itself,
#       so a renamed guard or an emptied pattern fails the leg rather than passing silently.
it580_load() {
	local src="$HERE/factory.sh"
	[ -f "$src" ] || return 9
	local body
	body=$(sed -n '/^factory_refuseto_work() {/,/^}/p' "$src")
	[ -n "$body" ] || return 9
	eval "$body"
	command -v factory_refuseto_work >/dev/null
}

# it580_polarity <name> <expect:0|1> -- one table row evaluated against the shipped guard.
it580_polarity() {
	factory_refuseto_work "$1"
	local got=$?
	local want=$2
	if [ "$got" -eq "$want" ]; then
		return 0
	fi
	local want_s=dispatch got_s=dispatch
	[ "$want" -eq 0 ] && want_s=refuse
	[ "$got" -eq 0 ] && got_s=refuse
	it580_say "name '$1': want $want_s, got $got_s."
	return 1
}

it580_say() { printf '%s\n' "$*" | sed 's/^/            /' >&2; }

it580_family_refuses() {
	it580_load || { it580_say 'could not extract factory_refuseto_work from factory.sh'; return 1; }
	local n
	for n in backup-x backup/x local-y local/y integration-z integration/z wip-a wip/a tmp-b tmp/b \
		preserve-c preserve/d rescue-e rescue/f; do
		it580_polarity "$n" 0 || return 1
	done
	return 0
}

it580_work_dispatches() {
	it580_load || { it580_say 'could not extract factory_refuseto_work from factory.sh'; return 1; }
	local n
	for n in main issue-19 issue-301 agent/rescue-name-guard h-archive-main-pre-sync-triage \
		fix/nav-marks-the-current-page rescuey preserveit; do
		it580_polarity "$n" 1 || return 1
	done
	return 0
}

claim_leg '580: rescue-shaped names refuse'  it580_family_refuses
claim_leg '580: real work names dispatch'    it580_work_dispatches
