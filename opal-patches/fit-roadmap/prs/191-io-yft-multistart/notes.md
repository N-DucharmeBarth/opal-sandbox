# #191 IO yellowfin multi-start generator: notes

* Fork branch: `N-DucharmeBarth/opal@191-io-yft-multistart`
* Base: `3ce4743` (upstream `dev`, merge of PR #203 = #194)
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
