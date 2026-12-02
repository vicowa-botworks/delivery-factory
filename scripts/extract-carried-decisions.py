#!/usr/bin/env python3
"""Extract decision entries carried from the parent repository into one-file-per-entry logs.

Issue #12 measured the hazard this tool answers in one of its two directions: the harness log
cites 66 ids no local entry carries; 33 of them are real published entries of
`vicowa-botworks/parental-lockout`'s root `DECISIONS.md` (the product log the extraction left
behind), cited by `factory/DECISIONS/H-*.md` as precedent. A citation is "a promise that a
reader can go and look" (`AGENTS.md`); a reader of THIS repository cannot open the parent's
file, so the promise lands in a hole. The repair that keeps the promise is to carry the entry
itself here -- and #12 warns that naive copying re-strands citations, which is what the two
mechanics below exist to disarm:

* Checkpoints. Parent shas do not resolve in this repository. They are NOT rewritten: the
  extraction's own `scripts/extraction-commit-map` (old-sha -> new-sha, zeros where the graft
  dropped the commit) is what `check-decisions.py::parent_lineage` already consults, and the
  census over the 33 measured 33/33 coverage ("dropped" for product-path commits, "carried"
  where the graft kept them). So the published `Checkpoint:` value passes the existence rule
  verbatim and stays the sha a parent-history reader would type.
* Citations. A `path:line` coordinate inside a carried entry aims at the PARENT tree -- at
  product files this repository never had, and at rows of shared harness files whose local
  content drifted. This tool rewrites every full coordinate `` `path:123` `` into the
  revision-qualified form `` `2adea1ba:path:123` `` -- the convention `H-0406` established and
  `check-decisions.py` honors: revision-qualified pointers are not opened against HEAD and are
  not counted in `POINTER_DEBT`. Bare `` `:123` `` continuation rows are EXPANDED to full
  qualified coordinates inheriting the nearest preceding path, because `H-0440` made qualified
  coordinates fill the continuation store with their path half -- left bare, a continuation of
  a pinned row resolves as a live unanchored pointer into THIS tree's same-named file
  (measured: carried `D-0061`'s `:654` arrived as +1 pointer debt against our own
  `scripts/check-decisions.py`).

The revision is an argument because the pin is a judgement about which parent state the entry
was written against, not a constant; 2adea1ba is the commit #12 names, and the repaired rows
of `factory/DECISIONS/H-0130.md` already cite it.

What is deliberately NOT touched: ids; every word of the entry body; the published
`Checkpoint:` value. The entry's text is the published record.

Usage:
  git -C ../parental-lockout show 2adea1ba:DECISIONS.md > /tmp/parent.txt
  python3 scripts/extract-carried-decisions.py --parent-log /tmp/parent.txt --rev 2adea1ba \
      --ids D-0011,D-0012,... [--out-dir DECISIONS] [--dry-run] [--self-test]
"""

import argparse
import os
import re
import sys

# One scanner, so a continuation row inherits the NEAREST preceding coordinate, not the last
# one anywhere. The full-coordinate arm needs a path that starts with a letter and carries at
# least one letter before the colon -- which lets the extension-less root files the parent
# cites (`Makefile:155`, measured on the carried `D-0085`) through while `16:28` times stay
# alone, and a colon-dense span (an ISO timestamp in a journal quote) can never match because
# the whole backtick span must be the coordinate. The bare arm matches `` `:123` `` only.
TOKEN = re.compile(r'`(?:(?P<path>[A-Za-z.][^`\s:]*?):(?P<line>\d+)(?:-(?P<to>\d+))?|:(?P<bare>\d+))`')


def pin(text, rev):
    """Qualify every coordinate in `text` with `rev`; expand bare rows. Returns (text, count)."""
    count = 0
    last_path = [None]
    out, pos = [], 0
    for m in TOKEN.finditer(text):
        out.append(text[pos:m.start()])
        pos = m.end()
        if m.group("bare") is not None:
            if last_path[0] is None:
                out.append(m.group(0))  # nothing to inherit -- leave it for the gate to name
                continue
            count += 1
            out.append("`%s:%s:%s`" % (rev, last_path[0], m.group("bare")))
            continue
        path = m.group("path")
        if re.match(r'^[0-9a-f]{7,40}:', path) or re.fullmatch(r'[DH]-\d{4}', path):
            out.append(m.group(0))  # already qualified, or an id with a line, not a path
            continue
        last_path[0] = path
        count += 1
        rng = "-%s" % m.group("to") if m.group("to") else ""
        out.append("`%s:%s:%s%s`" % (rev, path, m.group("line"), rng))
    out.append(text[pos:])
    return "".join(out), count


def extract(log_text, ids):
    """Split the monolith text and return {id: entry_text} for the ids requested."""
    out = {}
    for m in re.finditer(r'^## ([DH]-\d{4}) ·.*?(?=^## [DH]-\d{4}|\Z)', log_text, re.M | re.S):
        if m.group(1) in ids:
            out[m.group(1)] = m.group(0).rstrip() + "\n"
    missing = ids - set(out)
    if missing:
        raise SystemExit("extract-carried-decisions: ids not found in the parent log: %s"
                         % ", ".join(sorted(missing)))
    return out


def self_test():
    log = (
        "## D-0002 · Two\n\n"
        "- Why: read `profiles.tmpl:101` and `:204` and `x.tmpl:11-12` and `:9`; `Makefile:155` "
        "pins with no slash; `./DECISIONS.md:2706` pins from a relative root; the earlier "
        "`2adea1ba:old.tmpl:9` stays; `D-0003:7` stays; ids like "
        "`D-0004` stay; a time `16:28` stays.\n"
        "- Checkpoint: 3b32af6e1d3424eb6f62\n\n"
        "## D-0003 · Three\n\n- Body.\n"
    )
    ents = extract(log, {"D-0002", "D-0003"})
    assert set(ents) == {"D-0002", "D-0003"}
    pinned, n = pin(ents["D-0002"], "2adea1ba")
    assert "`2adea1ba:profiles.tmpl:101`" in pinned
    assert "`2adea1ba:profiles.tmpl:204`" in pinned, "a bare row must expand to the nearest path"
    assert "`2adea1ba:x.tmpl:11-12`" in pinned, "a line RANGE must pin whole"
    assert "`2adea1ba:x.tmpl:9`" in pinned, "the second bare row inherits the SECOND path"
    assert "`2adea1ba:Makefile:155`" in pinned, "extension-less root files must pin too"
    assert "`2adea1ba:./DECISIONS.md:2706`" in pinned, "a parent-relative root path must pin too"
    assert pinned.count("2adea1ba:old.tmpl:9") == 1, "an already-qualified coord must not double-pin"
    assert "`D-0003:7`" in pinned and "`D-0004`" in pinned and "`16:28`" in pinned, "ids and times are not paths"
    assert "Checkpoint: 3b32af6e1d3424eb6f62" in pinned, "the published checkpoint is never rewritten"
    assert n == 6, "expected exactly six rewrites, got %d" % n
    try:
        extract(log, {"D-0404"})
        assert False, "a missing id must raise, not silently skip"
    except SystemExit:
        pass
    print("extract-carried-decisions self-test: 10 assertions, all passed")


def main(argv):
    ap = argparse.ArgumentParser()
    ap.add_argument("--parent-log", help="parent monolith text (export it first: `git show rev:DECISIONS.md`)")
    ap.add_argument("--rev", help="parent revision to qualify coordinates with")
    ap.add_argument("--ids", help="comma-separated ids to carry")
    ap.add_argument("--out-dir", default="DECISIONS")
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args(argv)
    if a.self_test:
        self_test()
        return 0
    for req in ("parent_log", "rev", "ids"):
        if not getattr(a, req):
            ap.error("--%s is required (or run --self-test)" % req.replace("_", "-"))
    ids = set(x.strip() for x in a.ids.split(",") if x.strip())
    with open(a.parent_log, encoding="utf-8") as fh:
        ents = extract(fh.read(), ids)
    total = 0
    for i in sorted(ents):
        body, n = pin(ents[i], a.rev)
        total += n
        path = os.path.join(a.out_dir, i + ".md")
        if a.dry_run:
            print("would write %s (%d coordinates qualified)" % (path, n))
            continue
        os.makedirs(a.out_dir, exist_ok=True)
        with open(path, "w", encoding="utf-8") as fh:
            fh.write(body)
        print("wrote %s (%d coordinates qualified)" % (path, n))
    print("extract-carried-decisions: %d entries, %d coordinates qualified to %s"
          % (len(ents), total, a.rev))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
