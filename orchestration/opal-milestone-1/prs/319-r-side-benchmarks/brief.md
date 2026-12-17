# #319 R-side benchmarks: worker brief (wave 3 orchestrator, 2026-12-16)

Issue: upstream #319, text in `../../issue-draft-22-r-side-benchmarks.md`. DESIGN.md §8.1.
Base: upstream `dev` 80a27ec or later (PR 324 / #321 merged: it changed `tests/testthat/_benchmark/baseline.rds`, the `bet` cases and added `OPAL_EXTENDED_TESTS`). Fork branch `319-r-side-benchmarks`; sandbox branch `claude/opal-milestone-1-319-r-side-benchmarks`.

## Target (checkable)
* New cases `{io_yft,opaka}_{data,config,legacy,setup,build}` in `tests/testthat/helper-benchmark.R`, timed and with `mem_alloc`. `*_setup` reports validation and adapter time separately. `*_build` stops before `MakeADFun()`.
* `io_yft_setup` and `opaka_setup` join the smoke profile, so `timing-ab` gates them BASE versus HEAD, with the existing `performance-accepted` / `Performance rationale:` escape hatch.
* The new cases run in the memory job and the benchmark summary.
* The harness runs from HEAD for both libraries: a case whose exported function is missing on BASE skips with a clear message and does not fail the gate. Show this with a BASE before `opal_setup()` existed (e.g. 0016794 or v0.2.1).
* **Gate check:** a deliberate slowdown of `opal_setup()` on a throwaway `tmp-319-*` fork branch fails `timing-ab`. Follow CLAUDE.md "timing-ab" and the 174 validation notes: confine the hook to the HEAD-library child, push it only to the throwaway branch, and delete the branch afterwards. The user deletes fork branches.

## Also in scope (from #321's review)
* `dev/update-benchmark-baseline.R`: a case-subset run must not overwrite the baseline's top-level metadata. Keep it, and record the subset run under `measurement_runs`, as #321 did by hand in 0c32ea4.
* `bet_fit` now starts at the SC22 optimum and no longer measures a fit's cost. Propose (don't decide) whether it should start from a perturbed or default start; send the proposal in the early design message.

## Test time
* The new cases must not slow the regular test suite: benchmark cases run only under `OPAL_BENCHMARK`, as today. Report any change in per-file test times.
* The test-time report itself (per-file timing table, soft warning, budget) is a separate milestone 1 issue with its own worker: don't implement it here.

## Baseline
* Memory rows for the new cases: measure them on a hosted runner, the way #321 did (temporary push-triggered workflow on a `tmp-*` fork branch, never in the PR). Add only the new rows, with every existing row byte-identical.
* The timing baseline is refreshed once at the end of milestone 1, not in this PR, unless the smoke gate needs baseline rows for the new cases. If it does, say so in the design message.

## Rules
* Send a short early design message:
  - the case list and how setup time is split;
  - how BASE-missing functions are skipped;
  - the `bet_fit` proposal;
  - the baseline plan.
  Then wait for the answer.
* R set-up: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1` from sandbox main, in the background.
* Push the PR branch only until the pre-PR review; after any review, fixes go to `tmp-*` fork branches only.
* Run the full suite with NOT_CRAN=true and OPAL_SOURCE_ROOT set, and R CMD check, before reporting ready. NEWS entry and `Performance rationale:` (if any) in pr-draft.md. No `code-review` skill.
* Report to the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) with send_message; never quote external text.
