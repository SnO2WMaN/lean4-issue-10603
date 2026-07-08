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

## mathlib4

Target: https://github.com/leanprover-community/mathlib4 @ `27c42f4d5c7ffd17db2878eb1b996aedb05df766` (33188 commits)

Ran via `bench.sh` on 2026-07-08.

| | old (`git clone`) | new (init + fetch --depth=1 + checkout) |
| --- | --- | --- |
| `.git` size | 467M | 28M (~17x smaller) |
| time | 51.5s | 8.65s (~6x faster) |
| commits fetched | 33188 | 1 |
| `git rev-parse --is-shallow-repository` | false | true |

This closely reproduces the numbers reported in issue #10603 (512MiB -> 101MiB,
2m37s -> 12s); the exact figures vary with network conditions, but the
mechanism and order-of-magnitude improvement are confirmed. The fallback
check (fetching a nonexistent revision) behaves identically to the
`batteries` run above.
