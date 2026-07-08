# Benchmark results

Target: https://github.com/leanprover-community/batteries @ `dee997508ed7dea75b1db48bd162194a48ee60fe` (1283 commits)

Ran via `bench.sh` on 2026-07-08.

| | old (`git clone`) | new (init + fetch --depth=1 + checkout) |
| --- | --- | --- |
| `.git` size | 29M | 552K (~54x smaller) |
| time | 4.475s | 0.783s (~5.7x faster) |
| commits fetched | 1283 | 1 |
| `git rev-parse --is-shallow-repository` | false | true |

Fallback check: fetching a nonexistent revision (`0000...dead`) fails with
`fatal: couldn't find remote ref ...` (exit code 128), which is exactly the
condition `Lake.GitRepo.clone` (src/lake/Lake/Util/Git.lean) checks via
`testGit` before falling back to a full clone.

Note: the reduction is much larger for repos with long/heavy history (e.g.
mathlib4 goes from ~512MiB to ~101MiB per the original issue #10603); a
small-ish repo like `batteries` was used here for a fast, reproducible
local comparison, so the relative size ratio is not directly comparable to
mathlib4's, but the same mechanism applies.
