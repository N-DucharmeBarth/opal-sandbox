# #248 Indian Ocean yellowfin article on the configuration interface (PR draft)

Closes #248 (milestone 1, stage 1a; DESIGN §2 principle 1, invariant 12).

## What

A new article, `vignettes/io-yft-new-interface.qmd`, that builds the simulated Indian Ocean yellowfin model with the stage 1a interface only:

* **Part 1, from the defaults:** `opal_data(io_yft_obs)`, `opal_config()` with `biology()`, the tables and setup messages shown, `opal_setup()`, a fit and diagnostics, composition weighting (Dirichlet-multinomial default against multinomial, `opal_data_weights()`, `weights()`). One documented call, `opal_fit(newton_steps = 5L)`, converges and passes `opal_check()`; no hand-tuning.
* **Part 2, matching fit C2 ("LEN") of `io_yft_data`:** the same data with verbs and direct table edits (not `opal_from_legacy()`), `init_from()` with C2's stored estimates, the objective compared with the 0.2.0 inputs' at those estimates.
* A table of what stage 1a does not run, with the stage that adds each; the setup message for `catch_method = "pope"` shown live.
* Wave-2 carry-overs: the last length bins relabelled in one visible line and a section with the data unchanged; `tails = "accumulate"` and why; observations at f = 0.
* Gap items U1 (`vary("catchability", "llcpue", by = by_seasons())`), A12 (per-quarter index scaling, one line), A16 (`get_bias_adj_vector()` with a logical).

Also: `inst/extdata/io_yft_new_interface_cache.rds` (stored fits and C2's estimates) with `data-raw/generate-io-yft-new-interface-cache.R`; `tests/testthat/test-io-yft-new-interface.R`; `_pkgdown.yml` (article listed); one-paragraph pointers in `quickstart.qmd` and `io-yft-ss3-comparison.qmd`, both kept.

## Result for the milestone's acceptance

* Part 2's objective plus one constant equals the 0.2.0 objective at C2's estimates to < 1e-6 (the length, index, recruitment and initial-recruitment terms equal to report precision). The constant, 45.4965, is the prior 0.2.0 puts on `log_lf_tau` of 20 fisheries, which multinomial compositions do not use: the interface has no row for it. The 0.2.0 model counts the index selectivity prior four times (its four quarterly index fisheries); `priors(..., lambda = 4)` on `llcpue` writes that. The remaining < 1e-6 is the 1e-8 initial F that 0.2.0 fixes and the default configuration does not write.
* A refit from C2's estimates stays at them (B0 4095646, terminal depletion 0.307).
* Strict identity is not reached because of the `log_lf_tau` constant; see the gap report to the orchestrator.

## Deviation from acceptance

The issue asked for an objective identical to the stored C2 fit. Part 2's likelihood components are identical, but the total differs by 45.4965 (constant priors on the 20 unused `log_lf_tau` that 0.2.0 carries) plus a residual of 7e-7 (the 1e-8 initial F 0.2.0 fixes). The cause is 0.2.0's counting, not a missing feature in the population or likelihood: the interface counts a shared parameter's prior once, while 0.2.0 counts a mirrored index selectivity once per mirroring series (four times; written with `lambda = 4`), and selectivity varying in time arrives in stage 5. The test computes the constant from the legacy priors and asserts to a relative 1e-9 (about 1e-5 absolute), not 1e-8 absolute, because of the 7e-7 initial-F residual.

## Render time and CI

Rendered locally with Quarto in 3 min 4 s (one core). R CMD check builds with `--no-build-vignettes` and checks with `--ignore-vignettes`, so the article costs only the pkgdown job (and `render-rmarkdown.yaml`, which renders changed `vignettes/*.qmd` on push). Fits are cached; the render runs the setup, objectives and one fit check.

## Findings for issue drafts (not fixed here)

1. `initial_state(initial_f = )` writes rows for the 16 fisheries only; `opal_setup()` then fails on the survey fleet.
2. `initial_state(deviations = TRUE)` writes `initial_bias_adjustment` rows that change the initial population against 0.2.0's inputs.
3. `init_from()` drops `log_init_F_f` silently when the configuration has no `initial_f` rows.

## NEWS entry (for the release-prep PR)

* New article "Indian Ocean yellowfin tuna with the configuration interface" (`vignette("io-yft-new-interface")`): the stage 1a interface from the defaults, and a configuration that reproduces fit C2 of `io_yft_data`.

## Test plan

* `test-io-yft-new-interface.R` (about 95 s, `skip_on_cran()`): Part 2's configuration against the 0.2.0 inputs at C2's estimates; Part 1's stored estimates are the optimum of the article's models (gradient < 1e-3).
* Full suite (11900 passed, 0 failed), R CMD check with the CI arguments (0 errors, 0 warnings, 2 NOTEs present on dev), article render; `check_pkgdown()` passes. The pkgdown article build and `dev/check-site-links.py` need network hosts blocked here: CI.
