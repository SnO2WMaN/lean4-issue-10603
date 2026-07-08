#!/usr/bin/env bash
# Benchmark script for https://github.com/leanprover/lean4/issues/10603 and
# https://github.com/leanprover/lean4/pull/12513 ("lake: Shallow git cloning").
#
# Compares the old `git clone <url>` behavior against the new
# init + fetch --depth=1 + checkout approach used by the fixed
# `Lake.GitRepo.clone` in src/lake/Lake/Util/Git.lean.
set -euo pipefail

URL="${1:-https://github.com/leanprover-community/batteries}"
REV="${2:-$(git ls-remote "$URL" HEAD | cut -f1)}"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

echo "Target: $URL @ $REV"
echo

echo "== OLD: full git clone =="
{ time git clone -q "$URL" "$work/full"; } 2>"$work/full_time.log"
cat "$work/full_time.log"
du -sh "$work/full/.git"
echo "commits: $(git -C "$work/full" rev-list --count HEAD)"
echo

echo "== NEW: init + remote add + fetch --depth=1 + checkout =="
mkdir -p "$work/shallow"
{ time (
    git -C "$work/shallow" init -q
    git -C "$work/shallow" remote add origin "$URL"
    git -C "$work/shallow" fetch --depth=1 origin "$REV"
    git -C "$work/shallow" checkout --detach FETCH_HEAD --
  ); } 2>"$work/shallow_time.log"
cat "$work/shallow_time.log"
du -sh "$work/shallow/.git"
echo "commits: $(git -C "$work/shallow" rev-list --count HEAD)"
echo "is shallow: $(git -C "$work/shallow" rev-parse --is-shallow-repository)"
echo

echo "== Fallback: fetch of a nonexistent revision fails cleanly =="
mkdir -p "$work/fallback"
git -C "$work/fallback" init -q
git -C "$work/fallback" remote add origin "$URL"
if git -C "$work/fallback" fetch --depth=1 origin "0000000000000000000000000000000000dead" 2>"$work/fallback_err.log"; then
  echo "unexpected success"
else
  echo "fetch failed as expected, Lake falls back to a full clone:"
  cat "$work/fallback_err.log"
fi
