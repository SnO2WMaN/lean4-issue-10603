# lean4-issue-10603

Benchmark workspace for https://github.com/leanprover/lean4/issues/10603 and
https://github.com/leanprover/lean4/pull/12513 (lake: shallow git cloning).

- `bench.sh` — compares the old `git clone <url>` behavior against the new
  init + fetch --depth=1 + checkout approach used by
  `Lake.GitRepo.clone` (src/lake/Lake/Util/Git.lean) in the PR.
- `results.md` — recorded results from running `bench.sh`.

Usage:

```bash
./bench.sh [url] [revision]
```
