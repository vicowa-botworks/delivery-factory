#!/usr/bin/env bash
# check-shell.sh -- shellcheck over every shell script this repository ships.
#
# Why this is in `make verify` (issue #189): CI's shellcheck job takes 6-7 seconds, and `verify`
# had no shellcheck step at all, so a script-only change passed the pre-push gate with a lint
# error in it and found out nine minutes later on a runner. Same gap as the script-encoding
# guard, same cost, same fix.
#
# The list is derived from git rather than spelled out. The CI job used to carry a list of names,
# and a list of names is a list that goes stale: the next script added by a PR is not linted by
# anything until someone remembers to add it, and nothing fails when they don't. Two pathspecs,
# because one is not enough. `*.sh` is the set of scripts the repository ships by extension;
# `deploy/packaging/deb/*` is the set it ships by convention -- dpkg maintainer scripts are
# `postinst`, `prerm` and `postrm`, with no extension to match, and they are exactly the files the
# hand-maintained list had picked up. Dropping them would have been silent in the worst way: the
# step keeps printing a green tick and a smaller number. The invariant that makes the glob safe is
# that everything under that directory IS a maintainer script, so a non-script appearing there is
# itself the thing to catch.
#
# Measured on main the derived list was twelve files; on this branch it is twenty-one (five
# packaging drivers, three maintainer scripts, and the deriving script itself).
#
# `.opencode/` is excluded, for the reason the CI job gave when it was hand-maintained: that tree
# holds agent tooling that is installed nowhere and is written in bash with POSIX-undefined
# builtins. It is also untracked, so `git ls-files` already leaves it out -- the exclusion is
# here so that the day someone tracks one of those files, the answer is a deliberate edit to this
# line rather than a red tick that reads as noise.
#
# Skipping is loud, and skipping is not a failure. shellcheck is a Haskell binary this repository
# does not vendor, and CI fetches it at a pinned digest verified against its published hash --
# an unpinned third-party action running on every PR to a repo whose subject is a root daemon is
# its own problem. Requiring it locally would mean `make verify` fails on a fresh clone, which
# teaches people to run `go test ./...` instead of the gate. So the absence is printed as what it
# is -- one step that did not run -- and the version CI uses is named so the two can be compared.
#
# bash, not sh, for one reason: the file list is read NUL-delimited (see the note by the loop).
set -euo pipefail
# CDPATH makes `cd` consult the environment before the current directory, and the anchor below is
# a relative `cd` whenever the script was invoked as `bash scripts/check-shell.sh` (dirname of that
# $0 is `scripts`, which neither starts with `/` nor `./`). Measured with a decoy directory holding
# its own scripts/ and its own git tree: the step printed `over 1 scripts` and exited 0 -- a pass
# that linted one file from another repository and none of ours. Neither guard downstream
# can see it: one asks whether the binary exists, the other whether the list is empty, and a
# foreign list is neither. Of the three shapes this file exists to refuse -- linted nothing, linted
# a subset, linted the wrong thing -- this was the one that could still exit 0.
CDPATH=
unset CDPATH

SHELLCHECK=${SHELLCHECK:-shellcheck}
# `-`, not `:-`: an empty value is an answer ("exclude nothing"), not a request for the default.
EXCLUDE_PREFIX=${SHELLCHECK_EXCLUDE_PREFIX-.opencode/}
# CI sets this. Without it, a wrong path in the job's `env:` would print the skip note below and
# exit 0 -- a shellcheck job that green-ticks having linted nothing is worse than no shellcheck
# job, because it is the same colour as the real thing.
SHELLCHECK_REQUIRED=${SHELLCHECK_REQUIRED:-}

# Resolved before the anchor, not after it. `command -v` looks a relative path up in the current
# directory, so doing it after the `cd` above resolves `SHELLCHECK=./local-sc` against the
# repository root and prints "not installed" for a binary sitting in the directory the caller was
# standing in -- a green run that linted nothing, which is the exact shape this script exists to
# refuse. Absolute paths and bare names on PATH are unaffected; only a caller-supplied relative
# path could tell the difference, and it is the caller who would be surprised.
case "$SHELLCHECK" in
  # Absolute paths are already resolved -- and matching them here would be a real breakage, since
  # CI passes one: `/tmp/...` matches `*/*` and would be rewritten onto the repository root.
  /*) ;;
  */*) [ -f "$SHELLCHECK" ] && SHELLCHECK="$PWD/${SHELLCHECK#./}" ;;
esac

# bash 4.4 at minimum, and said out loud. `mapfile -d` is what reads the NUL-delimited list below
# and arrived in 4.4 (`mapfile` itself in 4.0), while `#!/usr/bin/env bash` takes whatever is first
# on PATH -- macOS still ships 3.2, RHEL 7 ships 4.2. Without this the script dies at the mapfile
# with `mapfile: command not found` and rc 127, which does refuse rather than pass, but says
# nothing about a step whose entire claim is "N scripts linted".
if [ "${BASH_VERSINFO[0]}" -lt 4 ] ||
   { [ "${BASH_VERSINFO[0]}" -eq 4 ] && [ "${BASH_VERSINFO[1]}" -lt 4 ]; }; then
  printf 'check-shell: bash 4.4 or newer is required (the file list is read NUL-delimited by\n' >&2
  printf 'mapfile -d); this is %s. Refusing rather than linting an unknown subset.\n' "$BASH_VERSION" >&2
  exit 1
fi

# Anchored to the repository, not to the caller, and after the resolution above so that a
# caller-relative binary path still means what the caller meant. `git ls-files` limits its pathspec
# to the current directory and prints paths relative to it, so an unanchored run from testing/
# lints a subset -- 8 of 13 when measured on main -- and calls that a pass. It is the same shape
# the empty-list guard below refuses
# at zero. It gets worse than incomplete: shellcheck follows `source` only across the batch it is
# handed, so the subset also produced 11 SC2034/SC1091 findings for files that are clean when the
# whole set is passed. Both directions wrong, and only for whoever runs this directly, which is
# the reader of this script.
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

if ! command -v "$SHELLCHECK" >/dev/null 2>&1; then
  if [ -n "$SHELLCHECK_REQUIRED" ]; then
    printf 'check-shell: %s is not installed and SHELLCHECK_REQUIRED is set, so this is a\n' \
      "$SHELLCHECK" >&2
    printf 'failure rather than a skip: the caller asked for the lint and did not get one.\n' >&2
    exit 1
  fi
  printf 'check-shell: SKIPPED -- %s is not installed, so no shell script was linted here.\n' \
    "$SHELLCHECK"
  printf 'CI runs shellcheck %s fetched at a digest (.github/workflows/ci.yml); install it, or\n' \
    "${SHELLCHECK_VERSION:-v0.10.0}"
  printf 'point SHELLCHECK at a copy, to get this step locally.\n'
  exit 0
fi

# NUL-delimited, because a path may contain a space and word splitting would hand shellcheck two
# of them. `git ls-files -z` prints one NUL-terminated path per file; mapfile -d '' reads that
# exactly. A newline-delimited read would be the same bug wearing a loop.
#
# Through a temp file rather than a process substitution: `set -o pipefail` does not cover
# `< <(git …)`, so a git failure would leave an empty array and the only thing noticing would be
# the guard below -- which would then blame the pathspec when git is what failed. Here git's own
# complaint is followed by the reason that actually applies.
list=$(mktemp) || exit 1
trap 'rm -f "$list"' EXIT
if ! git ls-files -z '*.sh' 'deploy/packaging/deb/*' > "$list"; then
  printf 'check-shell: git ls-files failed, so there is no list of scripts to lint.\n' >&2
  printf 'That is usually a checkout outside a git tree, not a pathspec problem.\n' >&2
  exit 1
fi
all=()
mapfile -d '' -t all < "$list"

files=()
for f in "${all[@]}"; do
  # Prefix test by stripping, not with `case`: an empty pattern in a case arm matches every
  # path, so `SHELLCHECK_EXCLUDE_PREFIX=` -- "exclude nothing" -- would exclude the whole set and
  # the run would refuse for having found nothing. Measured, and it is the wrong failure to make
  # of a flag whose whole job is to be turned off. Stripping also stops a prefix containing `*`
  # from being read as a glob.
  if [ -n "$EXCLUDE_PREFIX" ] && [ "${f#"$EXCLUDE_PREFIX"}" != "$f" ]; then
    continue
  fi
  files+=("$f")
done

if [ "${#files[@]}" -eq 0 ]; then
  # Not "nothing to do, success". A gate that lints zero files prints the same green as a gate
  # that lints twenty-one, and the way that happens is the interesting one: a pathspec change, a
  # checkout outside a git tree, or an exclusion that grew. `verify`'s empty-selection step
  # refuses for exactly this reason.
  printf 'check-shell: no shell scripts found (excluded prefix %s), so this checked nothing.\n' \
    "$EXCLUDE_PREFIX" >&2
  printf 'That is not a pass. Check the pathspec and the exclusion rather than the exit status.\n' >&2
  exit 1
fi

printf 'check-shell: %s over %s scripts (batches of %s, files at or over %s bytes alone)\n' \
  "$("$SHELLCHECK" --version | sed -n 's/^version: //p')" "${#files[@]}" "${SHELLCHECK_BATCH:-8}" \
  "${SHELLCHECK_BIG_BYTES:-1000000}"
# Batches, not one call over every file. Measured 30 Nov on the box that runs the timer, on trunk
# itself: the single invocation was OOM-killed (`Killed  "$SHELLCHECK" "${files[@]}"`, make Error
# 137) -- shellcheck accumulates across its file arguments, and `/usr/bin/time -v` puts one file,
# the 30.5k-line `factory/selftest.sh` (1,677,163 bytes), at 4,848,504 KB of peak RSS by itself.
# The lint was clean; the gate could not execute, at the same place on every branch, which is how a
# verify step teaches people to skip it. A file at or over SHELLCHECK_BIG_BYTES gets a call of its
# own -- the measured 4.85 GB peak is a single file, so count-batching the small files is not what
# bounds memory; the solo calls are. rc accumulates across every call so one finding anywhere still
# redden the step: pass and refusal keep their same meaning, only the memory shape changes. The
# knobs are what the legs pin with.
batch=${SHELLCHECK_BATCH:-8}
big=${SHELLCHECK_BIG_BYTES:-1000000}
case "$batch" in '' | *[!0-9]* | 0)
  printf 'check-shell: SHELLCHECK_BATCH=%s is not a positive count, so batching cannot run.\n' "$batch" >&2
  exit 1 ;;
esac
case "$big" in '' | *[!0-9]* | 0)
  printf 'check-shell: SHELLCHECK_BIG_BYTES=%s is not a positive byte count.\n' "$big" >&2
  exit 1 ;;
esac

# Memory governance -- the #461 shape, from the side that creates it. shellcheck is a
# Haskell binary whose peak RSS over the 30.5k-line `factory/selftest.sh` alone was
# measured at 4,848,504 KB (30 Nov, above); one backgrounded lint on this 6-7 GB box
# fills the swap and starves every process on it (measured again 7 Dec: a 2.0 GB D-state
# lint process, 1,400,122 major faults, the supervisor's own teardown burning 51 minutes
# behind it). The ceiling cannot be set inside the process -- the shipped 0.11.0 binary
# refuses `+RTS -M` ("Most RTS options are disabled. Link with -rtsopts", rc=1, measured
# 8 Dec) -- so it is set from outside, on a transient cgroup scope: MemoryMax at
# SHELLCHECK_MEM_FRACTION (default 33) percent of MemAvailable as read at launch, and
# MemorySwapMax=0 so the run cannot fill the swap instead of dying. A lint the ceiling
# kills exits 137; that is a loud skip, not a pass and not a red verdict -- the step says
# the file was NOT linted and what would lint it here, and SHELLCHECK_REQUIRED=1 turns
# the skip into the failure it is. Concurrency is the other half of the same shape: at
# most SHELLCHECK_SLOTS (default 2) solo big-file lints at once box-wide, so two ticks on
# one box cannot multiply the ceiling; slot exhaustion after SHELLCHECK_SLOT_WAIT
# (default 300 s) is the same loud skip. No systemd-run (a CI runner, macOS) or
# MemAvailable unreadable: no ceiling, and the line below says so rather than implying
# one. The skip semantics are the same either way, because a linter killed by a signal
# never linted the file -- and a batch of small files stays uncapped and unslotted: the
# measured hazard is the solo call over the one big file, and the count-batching above
# is what keeps the rest modest.
mem_fraction=${SHELLCHECK_MEM_FRACTION:-33}
case "$mem_fraction" in '' | *[!0-9]*)
  printf 'check-shell: SHELLCHECK_MEM_FRACTION=%s is not a percentage, so the ceiling cannot run.\n' "$mem_fraction" >&2
  exit 1 ;;
esac
scope_args=()
ceiling_note='no ceiling (no systemd-run --user scope, or SHELLCHECK_MEM_FRACTION=0, or MemAvailable unreadable)'
if command -v systemd-run >/dev/null 2>&1 && [ "$mem_fraction" != 0 ] && [ -r /proc/meminfo ]; then
  avail_kb=$(awk '/^MemAvailable:/{print $2}' /proc/meminfo)
  case "$avail_kb" in
  '' | *[!0-9]*) ;;
  *)
    cap_bytes=$((avail_kb * 1024 * mem_fraction / 100))
    if [ "$cap_bytes" -gt 0 ]; then
      scope_args=(-p "MemoryMax=$cap_bytes" -p MemorySwapMax=0)
      ceiling_note="MemoryMax=$((cap_bytes / 1048576))MiB ($mem_fraction% of MemAvailable $((avail_kb / 1024))MiB at launch), MemorySwapMax=0"
    fi ;;
  esac
fi
slots=${SHELLCHECK_SLOTS:-2}
case "$slots" in '' | *[!0-9]* | 0)
  printf 'check-shell: SHELLCHECK_SLOTS=%s is not a positive count, so the concurrency bound cannot run.\n' "$slots" >&2
  exit 1 ;;
esac
slot_wait=${SHELLCHECK_SLOT_WAIT:-300}
case "$slot_wait" in '' | *[!0-9]*)
  printf 'check-shell: SHELLCHECK_SLOT_WAIT=%s is not a count of seconds.\n' "$slot_wait" >&2
  exit 1 ;;
esac
slot_dir=${SHELLCHECK_SLOT_DIR:-${TMPDIR:-/tmp}/check-shell-slots-$(id -u)}
printf 'check-shell: ceiling: %s; slots: %s (wait %ss)\n' "$ceiling_note" "$slots" "$slot_wait"

# slot_take -- hold one of the $slots lock files, or wait up to $slot_wait seconds for
# one and then refuse. The fd number lives in the global `slot_fd` (a function-local
# would vanish at return while the fd stayed open); every failure path closes what it
# opened, because an fd left open is a slot left held for the rest of the run.
slot_fd=''
slot_take() {
  local i f waited=0
  mkdir -p -- "$slot_dir" 2>/dev/null || return 1
  while :; do
    for ((i = 0; i < slots; i++)); do
      f="$slot_dir/$i.lock"
      exec {slot_fd}>"$f" 2>/dev/null || continue
      if flock -n "$slot_fd"; then return 0; fi
      exec {slot_fd}>&- 2>/dev/null || true
      slot_fd=''
    done
    [ "$waited" -lt "$slot_wait" ] || return 1
    sleep 5
    waited=$((waited + 5))
  done
}
slot_release() {
  if [ -n "$slot_fd" ]; then
    exec {slot_fd}>&- 2>/dev/null || true
  fi
  slot_fd=''
}

# run_big -- one solo big-file lint: slotted, capped, and a signal death a skip. The
# skip is loud because a lint that did not finish is not a lint verdict, in either
# direction: under the ceiling, 137 is the ceiling doing its job (the cgroup's OOM kill,
# measured on this box: a 200 MB touch under MemoryMax=50M exits 137, and the box keeps
# breathing); without it, the box's own OOM killer reached first. Either way the file
# was NOT linted, and the step says so with the knob that would change the answer.
big_skipped=0
run_big() {
  local f=$1 lrc=0
  if ! slot_take; then
    printf 'check-shell: SKIP -- %s was NOT linted: all %s lint slots are held and the %ss wait expired.\n' \
      "$f" "$slots" "$slot_wait"
    printf '  Other big-file lints are running on this box; this step will not queue behind them forever.\n'
    big_skipped=$((big_skipped + 1))
    return 0
  fi
  if [ "${#scope_args[@]}" -gt 0 ]; then
    systemd-run --user --scope -q "${scope_args[@]}" -- "$SHELLCHECK" "$f" || lrc=$?
  else
    "$SHELLCHECK" "$f" || lrc=$?
  fi
  slot_release
  if [ "$lrc" -ge 128 ]; then
    printf 'check-shell: SKIP -- shellcheck on %s was killed by signal %s (rc=%s); the file was NOT linted.\n' \
      "$f" "$((lrc - 128))" "$lrc"
    printf '  Ceiling in force: %s\n' "$ceiling_note"
    printf '  Free memory or raise SHELLCHECK_MEM_FRACTION to lint it here; SHELLCHECK_REQUIRED=1 makes this the failure it is.\n'
    big_skipped=$((big_skipped + 1))
    return 0
  fi
  if [ "$lrc" -ne 0 ]; then rc=$lrc; fi
  return 0
}

rc=0
pending=()
run_pending() {
  [ "${#pending[@]}" -gt 0 ] || return 0
  "$SHELLCHECK" "${pending[@]}" || rc=$?
  pending=()
}
for f in "${files[@]}"; do
  if [ "$(stat -c %s "$f")" -ge "$big" ]; then
    run_pending
    run_big "$f"
  else
    pending+=("$f")
    if [ "${#pending[@]}" -ge "$batch" ]; then run_pending; fi
  fi
done
run_pending
if [ "$big_skipped" -gt 0 ]; then
  if [ -n "$SHELLCHECK_REQUIRED" ]; then
    printf 'check-shell: %s file(s) were NOT linted (killed or slot-starved) and SHELLCHECK_REQUIRED is set, so this is a failure rather than a skip.\n' \
      "$big_skipped" >&2
    exit 1
  fi
  printf 'check-shell: %s of %s scripts were linted; %s were NOT (named above). A skip is not a pass.\n' \
    "$(( ${#files[@]} - big_skipped ))" "${#files[@]}" "$big_skipped"
fi
exit "$rc"
