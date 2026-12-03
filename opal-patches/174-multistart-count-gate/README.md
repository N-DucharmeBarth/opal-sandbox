# opal patches: review fixes for the multi-start fit-count gate (#174)

Follow-up commits for
[N-DucharmeBarth-NOAA/opal#176](https://github.com/N-DucharmeBarth-NOAA/opal/pull/176)
(Copilot's implementation of issue #174: gate the Opakapaka fit counts on
eight paired starts instead of one fit). The PR's design matches the issue;
`0001` fixes the problems found in review and documents the gate, and `0002`
refreshes the benchmark baseline from a hosted run. A validation-only patch
injects regressions for the hosted checks and must never be merged.

**Status:** both applied to the PR branch (`0001` as `eee199a`, `0002` as
`410dc75`); all PR checks pass on `410dc75`. Claude sessions can read opal
but not push to it, so the commits were delivered here and applied from a
Codespace.

## Base

`N-DucharmeBarth-NOAA/opal` `copilot/make-opakapaka-fit-count-gate-robust`
at `9736351` ("Refresh fit count baseline and cover outcome gates"), the PR
head before these patches. With `0001` applied the branch is at `eee199a`.

## Commits

`0001` Harden the Opakapaka multi-start comparison and document it:

* **Start 0 must converge again.** The PR let every `opaka_fit` fit, the
  timed start-0 fit included, end without converging, so in the plain
  baseline benchmark such a fit passed silently. Now only the seven jittered
  starts may fail (`benchmark_fit_starts()` passes
  `allow_nonconvergence = TRUE`); `benchmark_operation()` and
  `benchmark_child()` are back to their `dev` signatures.
* **A failed jittered fit is gated, not an error.** `benchmark_fit()` with
  `allow_nonconvergence` returns a fit that errors, does not converge or ends
  non-finite as failed (convergence 1, objective `NaN`) with the calls
  counted so far. Before, a non-finite objective made
  `benchmark_compare_fit_starts()` stop with "Invalid paired fit results",
  failing the job without a gate message. Note that `nlminb()` reports
  convergence 0 with objective `Inf` when every evaluation is `NaN`, so the
  final non-finite check is what catches that case.
* **Failed fits in the outcome gate** count as ending at +Inf: worse than any
  converged fit, equal to another failed fit.
* **Different starting values do not crash the job.** If HEAD changes the
  Opakapaka parameters, BASE and HEAD starts differ and cannot be paired. The
  PR stopped the job; now counts gate on the ratio of the median counts, the
  convergence gate on the number of failed fits (HEAD may not fail more often
  than BASE), and the objective outcome is reported but not gated. The
  summary says which mode was used.
* **Failure messages name the statistic they gate.** Count rows gate the
  median of the per-start HEAD/BASE ratios, which need not equal the ratio
  of the median counts that the old message showed next to the percentage.
  New `benchmark_failure_details()` (`helper-performance.R`), e.g.
  `opaka_fit fn_evals: median per-start HEAD/BASE ratio 1.681 (limit 1.100);
  median counts 368 vs base 216.5`.
* `exists("paired")` in `dev/run-benchmark-ab.R` (which would also find a
  `paired` object elsewhere on the search path) becomes an explicit `NULL`
  default.
* **`mem_alloc_bytes` of `opaka_fit` stays reported, not gated** (as in the
  PR), now with the reason in a comment and in `CONTRIBUTING.md`: it is the
  allocation of the start-0 fit, which scales with that fit's fn/gr calls
  and so moves with the optimizer path like the counts. Allocation per
  evaluation is still gated through `opaka_fn` and `opaka_gr`.
* `.github/CONTRIBUTING.md` describes the eight-start, outcome and
  convergence gates and that `performance-accepted` waives none of them;
  `NEWS.md` has a #174 entry.
* Tests (`test-benchmark-models.R`): failed fits in the outcome and
  convergence gates, a failed BASE start counting as HEAD better, the
  unpaired fallback, the failure messages, and `benchmark_fit()` stopping on
  a failed fit unless `allow_nonconvergence`.

`0002` Refresh the benchmark baseline from hosted run 47075265259 (binary
patch, `--binary`): `tests/testthat/_benchmark/baseline.rds` and the
calibration note at the top of `test-benchmark-models.R`. The PR's baseline
held Opakapaka count rows measured locally (EPYC 7763) and the rest from the
#172 hosted run (EPYC 9V45); the issue asks for a refresh "as for #172".
Source: `update_baseline` dispatch at `eee199a` (smoke timing profile), memory
artifact 15704765874 and instruction artifact 15703763299 (AMD EPYC 9V74,
R 4.6.2, RTMB 2.0, TMB 1.9.25, Valgrind 3.18.1), combined with
`dev/combine-benchmark-baseline.R`. Against the #172 baseline (same 136
rows): instructions, tape and structural sizes unchanged; allocations
0.99-1.07; peak RSS 0.90-1.08 (`io_yft_gr` 176.7 → 199.5 MiB, 1.08);
Opakapaka count medians unchanged (215 / 146.5 / 144.5), other fit counts
0.95-1.00; timing 1.2-2.5× slower on this runner (recorded, not gated
against the baseline).

`validation/0001` (**never merge**): a HEAD-only regression hook for the
deliberate-regression checks. If `tests/testthat/_benchmark/inject` exists in
the harness checkout, the benchmark child that loads
`OPAL_BENCHMARK_HEAD_LIBRARY` applies the regression it names:

* `extracall`: one extra counted objective call per gradient call;
* `reltol`: `nlminb(control = list(rel.tol = 1e-12))`.

The harness comes from the HEAD checkout for both libraries, so a harness
change alone would affect BASE too; the hook confines it to HEAD.

## Apply

In a clone of opal (e.g. the Codespace):

```bash
sandbox=/tmp/opal-sandbox
[ -d "$sandbox/opal-patches/174-multistart-count-gate" ] || git clone -b claude/happy-wozniak-deyo8c https://github.com/N-DucharmeBarth/opal-sandbox "$sandbox"
git -C "$sandbox" pull --ff-only
git fetch origin copilot/make-opakapaka-fit-count-gate-robust
git checkout copilot/make-opakapaka-fit-count-gate-robust
git pull --ff-only origin copilot/make-opakapaka-fit-count-gate-robust
git am "$sandbox"/opal-patches/174-multistart-count-gate/0002-*.patch
git push origin copilot/make-opakapaka-fit-count-gate-robust
```

(On a clean checkout of `9736351`, apply `0001-*.patch` first.) Afterwards
delete the throwaway regression branches (done 2026-12-03):

```bash
git push origin --delete bench-174-inject-extracall bench-174-inject-reltol
```

## Hosted checks (run 2026-12-03)

Results are under "Verified (hosted)" below; the commands are kept as a
record.

`benchmark.yaml` is not on `main`, but `gh workflow run` dispatches it on a
branch (as for #172, run 46862279595). Use the smoke profile, as on PRs.

1. **Acceptance, #173 against its parent** (issue #174's first acceptance
   criterion), twice. HEAD is the patched PR branch; BASE is `dev` just
   before #173 (`f9a7edd`). The only package change in between is #173: #175
   changed only `DESCRIPTION`.

   ```bash
   gh workflow run benchmark.yaml --repo N-DucharmeBarth-NOAA/opal --ref copilot/make-opakapaka-fit-count-gate-robust -f timing_profile=smoke -f base_ref=f9a7edd6d8e845acce6c06baf9459359468987a4
   ```

   Run it twice (the CPU model is GitHub's choice; the job log's metadata
   and `provenance.rds` record it). Expected: `timing-ab` passes.

2. **Deliberate regressions**, one throwaway branch each, BASE = the patched
   PR branch (the same package, so only the injection differs). Each branch
   needs both the hook (`validation/0001`) and the `inject` file; the loop
   stops at the first step that fails, so it never dispatches a branch
   without the hook:

   ```bash
   sandbox=/tmp/opal-sandbox
   [ -d "$sandbox/opal-patches/174-multistart-count-gate" ] || git clone -b claude/happy-wozniak-deyo8c https://github.com/N-DucharmeBarth/opal-sandbox "$sandbox"
   git fetch origin copilot/make-opakapaka-fit-count-gate-robust
   pr=$(git rev-parse origin/copilot/make-opakapaka-fit-count-gate-robust)
   for inj in extracall reltol; do
     git checkout -b bench-174-inject-$inj "$pr" &&
     git am "$sandbox"/opal-patches/174-multistart-count-gate/validation/0001-*.patch &&
     grep -q opal.benchmark.inject tests/testthat/helper-benchmark.R &&
     echo $inj > tests/testthat/_benchmark/inject &&
     git add tests/testthat/_benchmark/inject &&
     git commit -m "VALIDATION ONLY (#174): inject $inj; never merge" &&
     git push origin bench-174-inject-$inj &&
     gh workflow run benchmark.yaml --repo N-DucharmeBarth-NOAA/opal --ref bench-174-inject-$inj -f timing_profile=smoke -f base_ref="$pr" ||
     { echo "Stopped at $inj"; break; }
   done
   ```

   Expected: `timing-ab` fails both, `extracall` on `fn_evals` and `reltol`
   on the convergence and outcome gates (see the local results below).
   Delete both branches afterwards.

3. **Baseline refresh** (the issue asks for one "as for #172"). The PR's
   Opakapaka count rows were measured locally (EPYC 7763), while the rest of
   the baseline comes from hosted artifacts (EPYC 9V45). Dispatch an update
   run on the patched PR branch:

   ```bash
   gh workflow run benchmark.yaml --repo N-DucharmeBarth-NOAA/opal --ref copilot/make-opakapaka-fit-count-gate-robust -f update_baseline=true -f timing_profile=smoke
   ```

   Then combine its `benchmark-memory` and `benchmark-instructions`
   artifacts with `dev/combine-benchmark-baseline.R` (see `CONTRIBUTING.md`)
   and refresh the calibration note in `test-benchmark-models.R`. The
   instruction job takes a few hours. A Claude session can read the run and
   its artifacts and prepare this as a further patch.

## Verified (hosted)

All on `eee199a` (`0001` applied), smoke profile, dispatched from a
Codespace.

| Check | Run | CPU | Result |
| --- | --- | --- | --- |
| Acceptance, BASE `f9a7edd` (before #173) | 47074947377 | AMD EPYC 9V74 | `timing-ab` passes |
| Acceptance, same | 47074982878 | AMD EPYC 7763 | `timing-ab` passes |
| `extracall` regression, BASE `eee199a` | 47076336670 | AMD EPYC 7763 | fails: `fn_evals` median per-start ratio 1.689 (every start 1.61-1.73); gr and iterations 1.00 |
| `reltol` regression, BASE `eee199a` | 47076351949 | AMD EPYC 9V45 | fails: 3 HEAD fits unconverged and 3 starts worse, 0 better; counts 1.02-1.03 would pass |
| Baseline update | 47075265259 | AMD EPYC 9V74 | memory, timing-ab, instructions succeed; source of `0002` |

Both acceptance runs gave the same counts on the two CPU models: median
per-start ratios fn 0.993, gr 0.986, iterations 0.983; single-start fn
ratios 0.93-1.18; all 16 fits converged and the objectives agree within
4e-12 relative. Start 0 alone went from 205/130/128 to 241/146/144
fn/gr/iterations (fn 1.18), exactly the single fit that failed the old gate
in the issue: the eight-start gate passes the change that the one-fit gate
failed. The two runs gave issue #174's first acceptance criterion on
different CPU models; the regression runs give its second.

The PR push of `0001` (run 47070887874) passed everything except `memory`,
twice (attempts 1 and 2): `io_yft_gr` `peak_rss_bytes` 1.100 and 1.116 × the
#172 baseline, against a limit of 1.10. The patch does not touch that case;
see the notes below. Against the `0002` baseline those values are 1.02 and
1.04. With `0002` applied (`410dc75`) every PR
check passes: memory, timing-ab, R-CMD-check (renv, release, oldrel),
test-coverage, pkgdown and selftest (`instructions` is skipped on PRs).

## Verified (locally)

R 4.6.2 with the package versions of opal's `renv.lock` (RTMB 2.0,
TMB 1.9.25; `shared/setup/install-r-opal.sh`), one thread, on an
Intel Xeon @ 2.30 GHz. These are local runs only: none of this replaces the
hosted checks above.

* `0001` and `validation/0001` apply with `git am` to a clean checkout of
  `9736351`, and `0002` to `eee199a`, giving trees identical to those they
  were exported from.
* `test-benchmark-models.R` (with and without `0002`): 152 expectations pass, 1 skip (the live
  benchmark, without `OPAL_BENCHMARK=true`); `test-performance-gates.R`: 42
  pass.
* **Acceptance**, `dev/run-benchmark-ab.R` with the smoke profile (5 rounds),
  BASE `f9a7edd` (before #173), HEAD this patch (with #173): passes. Median
  per-start ratios fn 1.003, gr 0.993, iterations 0.993; single-start ratios
  0.92-1.29 (start 2 alone would have failed the old gate). Start 0 is 228 →
  213 objective calls, as in the issue's local row. All 16 fits converged;
  objectives agree within 4e-12 relative (both optima, 1831.67 and 1832.41,
  are reached from the same starts on both sides). The counts took 11.6 s for
  both revisions, of which 2.4 s were the seven extra starts.
* **`extracall` regression**, BASE and HEAD the same package: fails,
  `fn_evals` median per-start ratio 1.681 (every start 1.63-1.73); gr and
  iterations 1.00.
* **`reltol` regression**: fails on the outcome gate (3 worse, 0 better)
  and the convergence gate (3 HEAD fits fail). The counts alone rise only
  4% and would pass. The three fits end at the same optimum as BASE, but
  `nlminb` cannot meet `rel.tol = 1e-12` and reports them unconverged, so
  this regression is caught as a convergence failure, not a count increase.

## Notes

* **Memory gate (not part of #174; opal#177, drafted in
  `issue-draft-memory-gate.md`):** the
  committed-baseline peak-RSS gate has little headroom for the IO yellowfin
  cases. Against the #172 baseline, `io_yft_gr` measured 1.011 (`09d7447`,
  run 47030428129, EPYC 9V45), 1.057 (`9736351`, run 47034915599, EPYC 9V74),
  and 1.100 and 1.116 (`eee199a`, run 47070887874 attempts 1-2, EPYC 9V45).
  Locally, with one package and the harness of `dev` (`0f66098`) and of
  `eee199a` alternated four times each, `io_yft_gr` peak RSS was 169.2
  (165.3-171.8) and 169.4 (162.9-172.6) MiB: the harness change does not
  move it.
* With unpaired starts (HEAD changed the Opakapaka parameters), the gate is
  coarser: a PR that changes the model deliberately may still fail the count
  gate, and `performance-accepted` cannot waive it. That matches the issue,
  which keeps count gates unwaivable; such a PR needs the counts to be
  reviewed.
