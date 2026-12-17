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

## Review fixes (2026-12-17), fork branch `tmp-248-review-fixes`

Head `de8cc80` (two commits on b36da9d). `248-io-yft-vignette` untouched.

| Finding | Done |
| --- | --- |
| B1 | Reference model = 0.2.0 with `log_init_F_f[18:20] = -Inf` (the mirrored index fisheries' initial F); the test asserts new + tau priors - reference < 1e-8 absolute (article: 3.6e-12), terms < 1e-8 absolute. Article text and Summary corrected; the "every digit" claim removed. Deviation section replaced by "Acceptance: objective identity" |
| S1 | Reworded: priors count per row; `lambda = 4` reproduces 0.2.0's per-series counting (artefact); a new model leaves `lambda = 1` |
| S2 | Test split into `-part1.R` (46 s) and `-part2.R` (38 s), from 107 s in one file; duplicate `io_yft_obs` build removed from `test-opal-setup.R` (29 s; assertions moved to Part 1; `setup_bins_rebinned` added to the catalogue test's `setup_catalogue_elsewhere`); multinomial optimum, fresh Part 1 fit, unchanged-data build and fresh refits under `skip_unless_extended()` (pass: part1 146 s, part2 214 s with `OPAL_EXTENDED_TESTS=true`) |
| S3 | Tested against the cache: Part 1 depletions, `at_c2_estimates` lp_lf and objective, refit B0/objective/depletion; `refit_unchanged` and the fresh builds in the extended tests |
| S4 | Multinomial fit now from the defaults (one call, passes the check; same optimum as before: objective 12245.95) |
| S5 | `opal_data_weights(fit1, cfg1)` |
| S6 | Sentence on the 3 cm 195-198 bin and the engine warning |
| N1-N7, N10 | text fixes; N5 table rebuilt from CONFIG-SPEC 9.5 |
| N8, N9, N11 | script comments; Part 1 config read from the article's chunks (`biology`, `config`, `weights-tails`); cache records the md5 of the source and the sandbox commit |
| N12 | cache read inside a test with a skip |
| D4 | not done: global `warning: false` kept (the setup warning is explained in text); skipped to leave the article's output unchanged |

### Verification
* Cache regenerated by the script (about 8 min).
* Article render: 3 min 12 s (before the last one-line print tweak).
* Full suite (NOT_CRAN, OPAL_SOURCE_ROOT): 12052 passed, 1 failure (the catalogue test, `setup_bins_rebinned` no longer asserted by class after moving its test), fixed in the second commit and re-run alone: 12 passed.
* `R CMD check` with CI arguments on the final head: Status 2 NOTEs (also on dev), 0 errors, 0 warnings.

### Fix check (FC1, FN1-FN4), `tmp-248-review-fixes` head see below
* FC1: `io_yft_article_path()` resolves through `OPAL_SOURCE_ROOT`. Proven with `test_dir(load_package = "installed")`: part1 7 passed / 2 skipped (extended), part2 17 / 1, catalogue 12 / 0; the source layout gives the same counts.
* The moved test (class, ids, default-preset build and a finite objective) now builds the configuration directly, needing no article source; a separate test checks it is identical to the article's chunks.
* FN1: generator stores `c2$objective_reference`; test compares to it (1e-8). FN2: source record is the md5 only. FN3: wording exact. FN4: the default-start finiteness check is in the non-extended test.

## Gemini review fixes (PR 332), fork branch `tmp-248-gemini-fixes` (on e426763)

### Claims verified by running (B1, S1)
| Claim | Result |
| --- | --- |
| `opal_obj(setup, random = "rdev_y")` | error class `opal_setup_argument` (random come from the configuration) |
| `random = TRUE` on all `recruitment_deviation` rows | `opal_setup()` ok; the object's `random` is `rdev_y` |
| `random = TRUE` on a subset of one parameter's elements | setup error, "not scheduled" |
| `versions$effect = "random"` (process_error on M) | setup errors: deviations stage 5, random effects on versions not scheduled |
| random effects freed before the last phase | stage 1b (existing test `test-opal-setup.R`, "until stage 1b") |
| catchability `by_blocks()`, `by_seasons()` | setup ok |
| catchability `form = "analytic"` | stage 8 |
| catchability deviations | stage 5 |
| index_creep estimated with several catchability versions | stage 8 |
| natural mortality, growth, stock_recruit versions over time | stage 8 ("varying quantities") |
| selectivity `"fixed"` form; selectivity `by_blocks()` | stage 5 |
| `biology_timing = "interpolated"` alone | setup ok: the row "interpolated biology" was removed from the article's table |

### Findings and fixes
* B1, S1: rows rewritten from the table above. B2: the article now describes `"dirichlet_multinomial"` as the saturating form (concentration theta x predicted proportions; effective n = n(1 + theta)/(n + theta), at most 1 + theta; SS3 CompError 2), and says the linear form (CompError 1) is not offered. The reserved name `dirichlet_multinomial_saturating` is not touched (routed separately).
* S2: helper fails (not skips) when the article or cache is missing where a source tree is meant to exist.
* S3, S4, N1-N6 (article text, generator comment, test message leak, link).
* S5: `switch-multinomial` chunk evaluated by the helper and generator; the chunk's `obs2` kept for relabelled data; non-extended check of the stored multinomial fit (new file `-multinomial.R`); fresh multinomial fit from the defaults and fresh Part 2 refits (passes and objective asserted) under `skip_unless_extended()`; generator `stopifnot`s the refits. Mutation checks: changing the `switch-multinomial` chunk to `"dirichlet"` fails 2 expectations; changing `obs2 <- prepare(io_yft_obs)` to `relabel = FALSE` fails 6.
* S6: generator reads LEN from the bundled `inst/extdata/io_yft_multistart.rds` (stored objective 14406.5847983, md5 of the file recorded); no outside file. The 1e-8 identity holds with these estimates.

### Design questions (notes only)
1. `weights(use = FALSE)` under the Dirichlet-multinomial default leaves an unidentified theta row, and `.opal_adapter_compositions()` does not filter n_cap, add_to_comp and tails by `use`, while the setup check does; that is why the article passes `add_to_comp = 1e-10` for the disabled index fleet. Issue draft candidate.
2. Cloning `growth_k`'s row for `growth_k_multiplier` is fragile (different scale); a `biology()` argument or a helper would remove the hand edit.
3. DQ3 is answered in the article (one sentence: a new model writes `vary(..., by = by_mirror())`; the `share` loop reproduces 0.2.0's per-slot prior counting).
4. What stage 1b changes for the article: `init_from()`'s list form (the 20-to-17 fisheries cut), the `initial_bias_adjustment` rows and the initial-F verb, the component-wide `tails`/`add_to_comp`/`n_cap` restriction, and the 0.2.0 artefacts (tau priors, mirrored initial F, `lambda = 4`).

## Restructure (usability review adopted), `tmp-248-gemini-fixes`

### Articles
* `vignettes/io-yft-new-interface.qmd` (user article): first model from the defaults, then a refined C2-like model one verb at a time (the review's idiomatic Part 2: 61 code lines in that section, 1 loop, 1 table edit; comments in fishery terms, SS3 setting and default named in the prose and comments), fit compared with C2, "What stage 1a runs" moved to the end, links to the cross-model and developer articles.
* `vignettes/io-yft-matches-0.2.0.qmd` (developer article): today's Part 2 unchanged (with an added sentence on `share` against `by_mirror()`), listed in `_pkgdown.yml`.
* Code lines (R chunks, comments and blanks excluded): before 189 in one article (672 lines in all); after 115 in the user article (533 lines in all) and 139 in the developer article (399 lines).
* Refined fit from the defaults, one `opal_fit(newton_steps = 5L)` call: objective 14125.0, B0 4,096,941, terminal depletion 0.301, passes `opal_check()`, 310 free parameters; C2: B0 4,095,647, depletion 0.307 (as the review).

### Gemini items in the new layout
Applied to the user article: B1 (random-effects rows), B2, S1 (table, now at the end), S4, N4, N5, DQ3 (the by_mirror paragraph). Moved with their text to the developer article: N1 (198 cm wording where it concerns relabelling), N2, N3, S3's wording (the three 0.2.0 artefacts). Tests: S2, S5, S6 as before. Dropped: Gemini S5.3's non-extended check of the stored multinomial fit, because the orchestrator's time budget keeps only the setup checks and the refined model's identity in the default tier; it is in the extended tier.

### Tests
* Default tier: `-part1.R` (setup message, 308 free parameters, config identical to the article's chunks; no tape) and `-refined.R` (the article's r-* chunks, setup, one tape, the stored refined fit is the optimum). Added time in the default tier: 19 s + 45 s = 64 s in the source layout (this container; 16 s + 25 s = 41 s installed).
* Extended tier: Part 1 optima (Dirichlet-multinomial and multinomial) and fresh fits; fresh refined fit; the replication identity (`test-io-yft-matches-0.2.0.R`, renamed from `-part2.R`: new + tau priors = reference to 1e-8, refits, unchanged data); passes in both layouts: 26 / 15 / 37 expectations, 245-283 s, 107-112 s, 210-220 s.
* The replication identity is now extended-only: with the legacy tape it costs about 60 s in the default tier. The alternative, a default check against the stored `objective_reference` without the legacy tape, still needs the replication build (about 46 s). Orchestrator's call.
