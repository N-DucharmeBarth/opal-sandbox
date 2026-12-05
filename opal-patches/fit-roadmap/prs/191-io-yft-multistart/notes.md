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

## Hosted runs

* Run 47490980915 (`tmp-191-io-yft-run` @ `64b154b`, PR commit `3535925`).
