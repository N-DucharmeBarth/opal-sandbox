# Gemini review of PR 332 (#248) at e426763 (user-run, 2026-12-17)

Condensed by the orchestrator from the review the user pasted; the line numbers are Gemini's, at e426763.

## B1: the random-effects row in "What stage 1a runs" is wrong on both counts (qmd:82)
The row says "not scheduled (opal_obj(random = ) on deviations still works)".
1. `opal_obj(setup1, random = "rdev_y")` raises `opal_setup_argument`: `random` comes from the configuration when `data` is an opal_setup.
2. `random = TRUE` in `cfg$parameters` on a whole deviation vector (`recruitment_deviation`, or `initial_deviation` freed only in the final phase) does run in stage 1a: setup accepts it, and the built object has `random == "rdev_y"`.

What 1a rejects:
* `versions$effect = "random"` (not scheduled);
* `random = TRUE` on a subset of a parameter's elements (not scheduled);
* random effects freed before the last phase (1b).

Fix: rewrite the row to say exactly that.

## B2: "linear" and "saturating" Dirichlet-multinomial are swapped (qmd:264-266, 306-309)
* In `R/likelihoods.R` (lf_switch 3), `alpha = pred * exp(log_lf_tau)`. The concentration is theta, independent of n. Effective n = n(1+theta)/(n+theta), saturating at 1+theta.
* In Thorson et al. (2017) and SS3, that is the SATURATING parameterisation (CompError 2). The LINEAR one (CompError 1) has concentration n·theta·p, with effective n = (1+n·theta)/(1+theta).
* The article calls opal's form "linear" and says the "saturating" (CompError 2) form is not run yet. Both statements are backwards.
* Fix in this PR: describe `"dirichlet_multinomial"` correctly, as the saturating form (concentration theta·p, effective n = n(1+theta)/(n+theta), bounded by 1+theta, SS3 CompError 2). Remove or correct the "saturating is reserved" sentence.
* The reserved name `"dirichlet_multinomial_saturating"` (opal-forms.R:172, config-defaults.R:114, CONFIG-SPEC 1004/1040/1995) is the orchestrator's to route, not this PR's.

## S1: catchability varying in time (qmd:74)
* The article says only `by_seasons()` runs in 1a. In fact any step-level catchability versions run (`by_blocks()`, custom step rows), as long as they have no month rows and no index_creep across versions.
* Waiting for stage 8: `form = "analytic"`, month-level versions, and index_creep across catchability versions. Deviations on catchability wait for stage 5. Time-varying biology and stock_recruit, the fixed and cubic-spline selectivity forms, and length plus age selectivity together are rejected by setup.
* Fix: reword the row.

## S2: article tests skip silently if sources or the cache are missing
* helper :7-11 and :26-30. If OPAL_SOURCE_ROOT is set but the qmd is missing or renamed, part 2 and tests 2-4 of part 1 skip. `io_yft_article_cache()` skips if the rds is missing.
* Fix:
  * `expect_true(nzchar(file))` for the cache;
  * in `io_yft_article_path()`, `stop()` when OPAL_SOURCE_ROOT is set, or a vignettes/ dir exists, but the qmd is missing, as test-opal-setup-catalogue.R does. Skip only in an installed package with neither.

## S3: the intro says the objective equals the stored fit's "apart from one constant" (qmd:34)
There are two legacy terms (unused tau priors and the mirrored-fishery initial F), plus the lambda = 4 weight. Match the summary's wording.

## S4: "the 16 fisheries" have length compositions (qmd:106)
Only 15 do: fishing_trol_2 has none. Say "15 of the 16 fisheries".

## S5: drift between the qmd chunks and the tests
1. The `switch-multinomial` chunk is never evaluated. The test (part1:37) and the generator (:107) hard-code `weights(..., distribution = "multinomial")`, so mutating the chunk passes every test.
2. `io_yft_part2_config()` overwrites `env$obs2` after running chunk c2-data (helper :66), so mutating `obs2 <- prepare(..., relabel = FALSE)` in the qmd passes. Keep the chunk's obs2 when relabel = TRUE.
3. No test runs a fresh multinomial fit from the defaults (the "extended" test uses init_from the stored parameters). `cache$part1$multinomial` has no assertions outside the extended tests. Add a non-extended check (fn, gr, terminal_depletion), and run a fresh `opal_fit(newton_steps = 5L)` from the defaults under `skip_unless_extended()`.
4. Part 2's refit `passes` and `objective` are cached but not asserted. Assert `cache$c2$refit$passes` and `refit_unchanged$passes` in the fast test, and passes plus objective in the extended refit. Add `stopifnot` in the generator.

## S6: the cache generator depends on an external opal-sandbox file and doesn't verify its md5 (generator :31-37, 48, 111-113)
* `inst/extdata/io_yft_multistart.rds` (already bundled) holds the Newton-polished LEN optimum: objective 14406.5847983, against the sandbox C2's 14406.5848092.
* Fix: either read LEN from the bundled file (self-contained, and consistent with io-yft-ss3-comparison), or assert the recorded md5 of the sandbox file.

## Nits
* N1, qmd:223, 347, 641-642: only one edge (198 cm) is off the grid. It appears in 2 rows, and only on the 1,114 fishery samples. Fix the counts and wording.
* N2, qmd:321-345 and 607: `prepare()` also mean-scales the quarterly llcpue index. Say so, and say that `relabel = FALSE` keeps that scaling.
* N3, qmd:584-586: `abs_difference` prints as 0.000 in a mixed matrix. Print it separately.
* N4, qmd:211-218: `#| message: true` prints the setup messages twice. Drop it. Optionally print `setup1$messages[, c("phase","kind","id")]`, since print() omits the phase.
* N5: link the cross-model article as `[...](io-yft-ss3-comparison.html)` at qmd:314 and/or :24.
* N6: part1:14 leaks the `setup_defaults` message; wrap it or nest `expect_message`. Generator :9: "an opal_fit stored with save_opal_fit(), read as an opal_obj by opal_read()".

## Design questions (notes only)
1. `weights(use = FALSE)` under the DM default leaves an unidentified theta row. `.opal_adapter_compositions()` omits `[r$use]` on n_cap, add_to_comp and tails, while the setup check filters on use. That is why the article passes `add_to_comp = 1e-10` for a disabled fleet.
2. Cloning `growth_k`'s row for `growth_k_multiplier` is fragile (different scale); a `biology()` argument or a helper would avoid it.
3. Explain why the article uses a manual `share` loop rather than `by_mirror()` (0.2.0's prior counting), and what a new model should write.
4. What stage 1b changes: the `init_from()` list form, the `initial_bias_adjustment` rows, the component-wide restrictions, and the 0.2.0 prior artefacts.
