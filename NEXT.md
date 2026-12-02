# NEXT — the hand-off index (this file is written once and never rewritten)

The live hand-off is **the newest file under `NEXT/`**, by commit date: `git log -1 --format=%ci -- NEXT/`.
Each parked-row wave writes exactly one file, `NEXT/<branch-slug>.md`, and never edits another wave's file.
Expired truth in an older page is corrected by the newer page — by a dated note or a superseding sentence —
never by rewriting the older file (#337's honesty, kept whole: every wave's belief stays readable as it
was written, like a decision entry).

This file itself is the one exception to being written: it is the index, it says what you are reading, and
a wave that rewrites it re-creates the monolith (#65/#63/#64 each collided on this one path while waves
lived here; #67 retired that). `factory/selftest.d/023-next-per-wave.sh` pins that this stays an index.
