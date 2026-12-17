# #248 notes (worker)

Base: upstream/dev b264781. Fork branch `248-io-yft-vignette` (not pushed yet). Sandbox branch `claude/opal-milestone-1-248-io-yft-vignette`.

## 2026-12-17 findings before the design message
* R set-up: run the fast install from a checkout of sandbox `main` and keep that checkout (a worktree at /home/user/sandbox-main): the script calls `shared/setup/check-r-env.sh` after the download, which the milestone branch lacks (it fell back to the 40 min build once).
* Part 1 prototype (biology: M 0.6, Schnute growth L1 22, L2 144, k 0.5, A1 0.25, A2 7, CV 0.1, maturity 75/100 cm, steepness 0.8): `opal_setup()` ~12 s, `opal_fit()` ~1.3 min, max gradient 0.0079 (fit check fails); a second `opal_fit()` on the fit gives 0.0008 and passes.
* No stored C2 (LEN) fit exists: `inst/extdata/io_yft_bridge.rds` has one summary row (B0 4095647, terminal depletion 0.307); only AGE-SF's fit is stored (`io_yft_age_sf_fit.rds`).
* C2 has no index size compositions (those are AGE-SF).

## Result (2026-12-17)

Fork branch `248-io-yft-vignette` at b36da9d, one commit on upstream/dev 80a27ec (PR 324 merged; rebased, no conflicts).

### Decisions
* File `vignettes/io-yft-new-interface.qmd`; fits cached in `inst/extdata/io_yft_new_interface_cache.rds`, made by `data-raw/generate-io-yft-new-interface-cache.R` (about 20 min). The script runs the article's own chunks (read from the .qmd) for the Part 2 refits.
* C2's estimates: sandbox `case-studies/io-yft/vignettes/data/io-yft-workflow-fit.rds` (contract v6; `fit$fit$parameters`); legacy objective 14406.5848092 with the package's `io_yft_data`.
* Part 1 convergence: one `opal_fit(newton_steps = 5L)` call (max gradient 1.5e-10; 8e-3 without Newton steps). Fit takes ~80 s even from the optimum (about 30 s fixed cost), so the article attaches the stored optimiser result with `opal_attach_fit()` (checks run again).
* Part 2 objective: new + 45.4965 (priors on `log_lf_tau` of 20 fisheries, unused under multinomial) = legacy to 7e-7 (the 1e-8 initial F of 0.2.0, not written by the default configuration). The 4x-counted index selectivity prior of 0.2.0 (four mirrored index fisheries) is `priors(..., version = "llcpue", lambda = 4)`. A refit stays at C2 (B0 4095646, depletion 0.307).
* Depletion in the article: `static_depletion_y` at the start of the last step (the report has n_year + 1 elements, so `tail(, 1)` is one step too far).

### Tables of claims checked
| Claim | How checked |
| --- | --- |
| Setup message for `catch_method = "pope"` | shown live from `opal_config()` and `opal_setup()` |
| Stage numbers in the "not run" table | CONFIG-SPEC §9.5 |
| `tails = "accumulate"` pools predicted proportions outside the observed bins | `R/config-likelihood.R` docs, `R/composition-schemes.R` |
| Verb equals direct edit (`identical()`) | run: needs `origin` set to "user" too |
| Rebinning 2/7 of the plus bin to 195-200 | `rebin_counts()` run in the article |
| DM effective n formula, theta rows removed by `weights(distribution = "multinomial")` | setup message; article chunk prints 16 vs 0 rows |
| Part 2 terms equal | article prints `lp_cpue`, `lp_lf`, `lp_rec`, `lp_init_rec`, `lp_penalty` for both models |

### Verification
* Article render (Quarto, this container, 1 core): 3 min 4 s. Fits cached; the render runs setups, one RTMB build for each of Part 2 and the 0.2.0 reference, and `opal_attach_fit()`'s checks.
* New test file `test-io-yft-new-interface.R`: 16 expectations, about 107 s, `skip_on_cran()`.
* Full suite NOT_CRAN=true OPAL_SOURCE_ROOT (before the rebase, base b264781): 11900 passed, 0 failed, 0 errors, 5 skipped, 853 s.
* `R CMD build --no-build-vignettes` and `R CMD check --no-manual --ignore-vignettes`: 0 errors, 0 warnings, 2 NOTEs (hidden `.renvignore`; `head`/`tail` global functions), both present on dev.
* pkgdown: `check_pkgdown()` passes with the article listed. The article build and `dev/check-site-links.py` could not run here (pkgdown fetches fonts and scripts from cdnjs, blocked); run in CI.
* CI facts: R-CMD-check builds with `--no-build-vignettes` and checks with `--ignore-vignettes`; `render-rmarkdown.yaml` renders changed `vignettes/*.qmd` on push (also on the fork).

### Findings for issue drafts
1. `initial_state(initial_f = )` writes rows for the 16 fisheries only; `opal_setup()` then fails on the survey fleet.
2. `initial_state(deviations = TRUE)` adds `initial_bias_adjustment` rows that change the initial population against 0.2.0's inputs.
3. `init_from()` silently drops `log_init_F_f` when the configuration has no `initial_f` rows.
4. 0.2.0's objective carries priors for parameters multinomial compositions do not use (`log_lf_tau`): a constant the interface cannot write.
