## What this changes

Fixes for issues found in the Copilot review of #218 (`dev` -> `main`, opal
0.2.0), each with a regression test that fails on `dev` and passes here:

- **Saved profiles across R versions** (`R/opal-object.R`): `opal_save()`
  now also migrates the identifiers of `opal_obj`s nested in stored analyses,
  such as `opal_profile()`'s conditional fits (`derived[[name]]$result$fits`).
  Before this, a profile computed by opal < 0.1.5 and re-saved under
  R <= 4.5 kept legacy identities on those fits, which then failed on
  R >= 4.6 with "Model state was modified directly". Test: a saved-profile
  portability test in `test-opal-object.R`.
- **`opal_globals()`** (`R/model.R`): registers `.opal_matmul()`, plus
  `do_dynamics()`, `log1pexp()` and `log_2pow_m1()`, which a closure check
  also found missing. The new test checks that every package function
  reachable from `opal_model()` is in `opal_globals()`. A real
  `opal_mcmc(cores = 2)` run samples correctly with this change. (With an
  installed package it also does on `dev`, because workers resolve namespace
  functions; this makes the list complete.)
- **Zero-length parameter blocks** (`R/opal-par-index.R`): `opal_par_index()`
  and `opal_compare(parameters = TRUE)` no longer error on a block such as
  `numeric(0)`; it contributes no rows.
- **`opal_grid()` checkpoints** (`R/opal-sensitivity.R`): the checkpoint key
  includes the phase plan when one is set. Scenarios that differ only in
  `phases` no longer reuse each other's fit, and unphased scenarios keep
  their existing keys.
- **timing-ab** (`tests/testthat/helper-benchmark.R`,
  `dev/run-benchmark-ab.R`): cases whose data sets a library lacks are
  skipped. They are listed in the A/B summary ("Skipped cases") and in
  `metadata$skipped_cases`, instead of erroring. On #218, BASE was opal 0.1.1,
  which has no `io_yft_*` data. The measured code is unchanged.

`NEWS.md`: a "Bug fixes" list at the end of the `# opal 0.2.0` section. No
version change.

Not included (to be filed as issues): the `render-rmarkdown.yaml` force-push
diff, the pooled-tail edges in `opal-posterior.R`, and the cessation +
SD-linear default reference lengths.

## Numerical impact

None for any fit: model code, likelihoods, reported quantities and the
scientific contract (v6) are unchanged. What changes:

- `opal_save()` of an object whose derived results contain `opal_obj`s with
  pre-0.1.5 identities rewrites those identities and the record's
  `payload_id` to portable hashes. Objects written by opal >= 0.1.5 are
  unaffected.
- `opal_grid(directory = )`: a scenario with `phases` set gets a new
  checkpoint key, so an existing checkpoint for it is refitted once.
  Unphased scenarios are unaffected.
- `opal_globals()` has four more entries.

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check --no-manual --ignore-vignettes`: 2 NOTEs, both already on `dev`; full `devtools::test()`: 0 failures)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (n/a, no output change; one new regression test per fix)
- [x] Backward compatibility considered, and any breaking change documented (no breaking change; phased grid checkpoints are refitted once)
- [x] Roxygen documentation regenerated if signatures changed (`man/opal_grid.Rd`: `@return` text)

The timing A/B harness was also run locally in smoke form, with BASE opal
0.1.1 (`ad6ba77`) and HEAD this branch. It exits 0, skips and lists
`io_yft_fn`/`io_yft_gr`, and passes all enforced gates.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2J3JJSXxuCkoVufets
