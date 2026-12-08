# #191 IO yellowfin multi-start generator: notes

* Fork branch: `N-DucharmeBarth/opal@191-io-yft-multistart`
* Upstream PR: N-DucharmeBarth-NOAA/opal#210 (opened at `bd4eecd`);
  merged into `dev` as `c10b81e` (head `bf48be9`), 2026-12-05.
* Base: `daa1723` (upstream `dev`, merge of PR #208 = #187); earlier
  `a01ff39`, first built on `3ce4743`.
* Head: `bf48be935df09f3adbd8be84c11fde96ee948af9` (two commits: `f562cbb`
  the generator, `bf48be9` the regenerated files, NEWS, test, article
  wording). Earlier heads: `b73c2fb` (on `3ce4743`), `bd4eecd` (on
  `a01ff39`; PR #210 opened at it).
* Issue text from the drafts in this repository
  (`opal-patches/io-yft-multiple-minima/issue-draft-Y1-generator.md`, parent
  `issue-draft-io-yft-multiple-minima.md` = #171); upstream `gh api` is
  refused in this session.
* Hosted run: fork branch `tmp-191-io-yft-run` (PR commit + temporary
  workflow `.github/workflows/tmp-191-io-yft-run.yaml`, never in the PR).

## Design (for review)

* Every model (LEN, AGE, AGE-SF, AGE-SF-NP's free fit) goes through
  `opal_multistart()`. Starts, all in the canonical object's `obj$par`:
  `ss3` (SS3's solution), `age` (AGE's estimates; AGE-SF and AGE-SF-NP),
  `stored` (the AGE-SF optimum in `io_yft_age_sf_fit.rds` before the run;
  AGE, AGE-SF, AGE-SF-NP share its parameter vector), and
  `opal_jitter(n = 8, scale = c(log_B0 = 0.25, par_sel = 0.5), seed = 191)`
  around the canonical start. LEN is included so that "LEN keeps a single
  start unless it shows a second minimum" is checked, not assumed.
* Each fit: `n_passes = 2L, newton_steps = 5L`,
  `check_args = list(gradient_tolerance = 1e-4)`. Selection is
  `opal_multistart()`'s: lowest objective passing the check, else lowest
  converged. The next model's canonical start is that fit.
* `io_yft_fit_polished()` is removed: its polish (unguarded, or guarded for
  AGE-SF-NP) is replaced by `opal_fit(newton_steps =)`, which line-searches
  and stops when the Hessian is not positive definite (the guarded case).
* AGE-SF-NP: the multi-start is of the free fit; the hold-and-refit rounds
  are unchanged, from the selected free optimum; the final fit uses the same
  `opal_fit()` settings.
* `summarise`: `B0`, `terminal_depletion`, weighted likelihood components
  `nll_index`, `nll_length`, `nll_sizefreq`, `nll_recruitment` (incl.
  initial recruitment), `nll_prior`, `nll_penalty`.
* New file `inst/extdata/io_yft_multistart.rds`: per model `table`,
  `minima`, `settings`, and `optima` (per minimum: representative start,
  objective, `par`, full `parameters` list), plus R/opal versions, commit,
  run time and the multi-start settings. Input for #192.
* `OPAL_IO_YFT_CHECKPOINTS` / `OPAL_IO_YFT_MODELS` split the run into jobs
  (LEN ∥ AGE, then AGE-SF ∥ AGE-SF-NP, then the rest); also lets a rerun
  reuse finished multi-starts.

* Comparison arm ("arm-b", user's request): LEN and AGE fitted once from
  SS3's solution, AGE-SF multi-started (same starts) from that AGE fit,
  AGE-SF-NP fitted once from it, then hold-and-refit. Recorded as
  `arm_b` in `io_yft_multistart.rds` with `hours` per arm; not stored as
  fits.
* AGE-SF-NP's final fit takes no Newton steps: its Hessian is positive
  definite but near singular (eigenvalues 2e-4 to 1.3e8); `opal_fit()`'s
  steps lowered the objective by 1e-4 while raising the max gradient from
  0.005 to 4.7 (hosted) / 45 (local). Without them the result equals the
  old guarded polish (which rejected every step).

## Hosted runs

* Run 47490980915 (`64b154b`): cancelled during set-up (CPU recording
  added).
* Run 47491069844 (`tmp-191-io-yft-run` @ `3742c78`, PR commit `a49c56e`):
  arm (a), stages 1-3, all success. LEN on AMD EPYC 9V45, AGE and AGE-SF on
  EPYC 7763, AGE-SF-NP on Xeon 8370C. Wall 44 min.
* Run 47500842141 (`8ccd91a`, PR commit `4a3fab8`): arm-b job (EPYC 7763),
  then stage 3 with run 47491069844's checkpoints (Xeon 6973P-C, the
  OpenBLAS "Cooperlake" CPU: fine after #200). Results artifact
  `io-yft-results`.

## Results (run 47500842141; `arm-comparison.txt`, `arm-comparison.R`)

* Stored AGE-SF reproduced: 15601.9871525636, diff -5.5e-12 to the
  committed fit, max |par diff| 2.4e-12. Bridge LEN/AGE/AGE-SF identical
  to the committed values; AGE-SF-NP B0 4232582 (committed 4232521), max
  gradient 4.6e-3 (committed 0.117), check fails in both.
* LEN: one minimum from all 9 starts. AGE: two minima, 14625.286 (9 starts,
  B0 3.90 Mt) and 14650.045 (jitter_7, +24.76, B0 4.38 Mt: the AGE end point
  of #170). AGE-SF: one minimum from all 11 starts. AGE-SF-NP free fit:
  14912.41 (10 starts, 9 with nlminb code 1, so grouped n = 1) and 14933.81
  (ss3, the documented worse optimum).
* Arms (a) and (b) select the same optima for LEN, AGE, AGE-SF (AGE's ss3
  start reaches AGE's best minimum). Fit time: (a) 0.66 h, (b) 0.32 h.
* Local smoke test (OPAL_IO_YFT_JITTERS=1, both arms, end to end): found
  and fixed `runs$AGE$fit$fit$opt$par` and arm-b's non-converged single
  AGE-SF-NP free fit (kept as the fit, as before multi-starts).

## Changes after the first results (user's decisions via the orchestrator)

* Q1: AGE-SF and AGE-SF-NP also start from AGE's other minima
  (`age_minimum_2`). Arm (b)'s AGE has one minimum, so its starts are
  unchanged. Result: AGE-SF from AGE's second minimum reaches 15625.359148
  (B0 4.62 Mt, dep 0.398), #170's second AGE-SF optimum.
* Q2: `opal_multistart()`'s rule kept (only code-0 fits form minima); the
  per-start table is reported as is; #192 explains the code-1 end points.
* Rerun 47504125290 (AGE-SF, AGE-SF-NP on EPYC 9V74): every AGE-SF-NP free
  fit but `ss3` ended with code 1, so the only "minimum" was ss3's worse
  optimum (14933.35) and the refit followed it (297 parameters). Fixed: the
  generator refits AGE-SF-NP's lowest-objective free fit whatever its code
  (`np_free`, as the single free fit was used before), keeping every
  AGE-SF-NP fit (`keep = "all"`). Rerun 47506004473: refitted from
  `jitter_7` (14912.409072); final 299 parameters (38 selectivity, as
  committed), max gradient 0.022, Hessian positive definite, check fails.
* AGE-SF-NP final fit without Newton steps: see Design.
* Held-parameter count is CPU-dependent: 38 free selectivity parameters on
  the hosted runners (AMD EPYC 7763, 9V74; Xeon 8370C, 6973P-C) as
  committed; 39 in this container (local smoke test). The stored bridge is
  the hosted one.
* Article: one sentence changed ("its Hessian is still not positive
  definite" -> "still nearly singular and its fit fails `opal_check()`"),
  because the regenerated AGE-SF-NP row has a positive definite Hessian;
  the bridge table shows "failed" instead of "failed (Hessian)". The rest
  of the text is #192's.

## Final files (run 47506004473; `arm-comparison.txt`)

* `io_yft_age_sf_fit.rds`: objective 15601.9871525636, identical to the
  committed fit (difference 0, par identical).
* `io_yft_bridge.rds`: LEN/AGE/AGE-SF as committed; AGE-SF-NP B0 4232549,
  dep 0.374334, max gradient 0.0216, positive Hessian, check fails.
* `io_yft_vignette_cache.rds`: `models` and `inputs_fingerprint`
  `all.equal()` to the committed cache.
* `io_yft_multistart.rds`: new; minima LEN 1; AGE 2 (14625.286, 14650.045);
  AGE-SF 2 (15601.987, 15625.359); AGE-SF-NP 1 code-0 (ss3, 14933.35) plus
  10 code-1 end points at 14912.41 and one at 14917.07 (age_minimum_2).
  Fitting hours: chain 0.68, arm b 0.32.

## Local verification

* `devtools::document()`: no-op. Full `devtools::test()` on `a01ff39`:
  0 failed, 0 errors, 4 skipped, 4718 passed (4445 on `3ce4743`).
  New `test-io-yft-multistart.R` passes; `test-atomic-matmul.R` and
  `test-opal-object.R` (read the stored fit) pass.
* `vignettes/io-yft-ss3-comparison.qmd` renders with the branch installed
  (reads the new cache).
* Rebase onto `a01ff39`: NEWS conflict only, both entries kept.
* `data/io_yft_*.rda` unchanged: no benchmark baseline refresh.
* `tmp-191-io-yft-run` (fork) can be deleted: the files are committed and
  the run artifacts stay with the runs.

## Rebase onto `daa1723` (after #207, #208 = #187)

* `dev` changed no IO yellowfin file, generator, article or stored-fit test
  (`git diff` of `data-raw`, `inst/extdata`, `data`, the article,
  `test-atomic-matmul.R`, `test-opal-object.R`: empty). Conflict in
  `NEWS.md` only; all entries kept, #191 on top. No regeneration.
* `document()` no-op; full `devtools::test()` 0 failed, 0 errors,
  4 skipped, 4774 passed; `io-yft-ss3-comparison.qmd` renders with the
  branch installed.
