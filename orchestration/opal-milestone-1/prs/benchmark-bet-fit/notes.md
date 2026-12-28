# benchmark-bet-fit

Fork branch `benchmark-bet-fit` (`d9d8a597`), from upstream `dev` `abd9c282`.
PR text: `pr-draft.md`.

## Checks (dev build installed to a scratch library)

- `test-benchmark-models.R`: 401 expectations, 0 failed, 1 skip (the opt-in
  measurement run). `test-performance-gates.R`: 46, 0 failed.
- No existing expectation changed; three new tests.
- Deliberate breaks, each failing a new test: no check of the iteration count;
  start at `obj$par`; `bet_fit` not wired to the bounded fit; no finiteness
  check; no `stop()` in the finiteness check.
- `run_benchmarks("bet_fit")` run three times each, old and new helper.
- Not run: the full suite, `R CMD check`, a hosted run. Fn/gr counts (60, 41)
  may differ by CPU model; the 40 iterations may not.

## Not changed

`_benchmark/trajectories/bet.rds` was recorded by `benchmark_fit()` from the
same parameters, so the `bet_trajectory`, `bet_sdreport` replays stay at the
estimates, which is what they need.

## Baseline refresh (user), after the PR is merged

It dispatches all three jobs on `dev`. `memory` runs all 26 cases, including
`io_yft_fit_evals` (about 15-20 min plus set-up); `timing-ab` smoke runs
BASE=HEAD (11-16 min), and `timing_profile=smoke` keeps it from taking hours;
`instructions` runs the four Opakapaka and IO YFT cases under Valgrind (a few
hours, limit 6 h). The jobs run side by side.

In an opal Codespace, once per terminal:

```bash
unset GITHUB_TOKEN && gh auth login
```

Dispatch:

```bash
gh workflow run benchmark.yaml --repo N-DucharmeBarth-NOAA/opal --ref dev -f update_baseline=true -f timing_profile=smoke
```

When the run has finished, combine. The memory artifact's `baseline.rds`
(memory, time, structure and fit counts of every case) and the instruction
artifact's `instructions.rds` become
`tests/testthat/_benchmark/baseline.rds`:

```bash
run=$(gh run list --repo N-DucharmeBarth-NOAA/opal --workflow benchmark.yaml --event workflow_dispatch --branch dev --limit 1 --json databaseId --jq '.[0].databaseId') \
  && git fetch origin && git switch -c benchmark-baseline-refresh origin/dev \
  && gh run download "$run" --repo N-DucharmeBarth-NOAA/opal -n benchmark-memory -D benchmark-out/memory \
  && gh run download "$run" --repo N-DucharmeBarth-NOAA/opal -n benchmark-instructions -D benchmark-out/instructions \
  && Rscript dev/combine-benchmark-baseline.R benchmark-out/memory/baseline.rds benchmark-out/instructions/instructions.rds --hosted "https://github.com/N-DucharmeBarth-NOAA/opal/actions/runs/$run/attempts/1" $(gh api "repos/N-DucharmeBarth-NOAA/opal/actions/runs/$run/artifacts" --jq ".artifacts[] | select(.name == \"benchmark-memory\" or .name == \"benchmark-instructions\") | \"https://github.com/N-DucharmeBarth-NOAA/opal/actions/runs/$run/artifacts/\(.id)\"")
```

Then review the diff of the numbers, rewrite the calibration note at the top of
`test-benchmark-models.R` (run, artifacts, CPU, commit) and open the PR.
`_test-times.csv` is refreshed at the same time (CONTRIBUTING, "Test-time
budget").
