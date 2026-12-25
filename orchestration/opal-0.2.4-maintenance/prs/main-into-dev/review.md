# Review: `tmp-main-into-dev` at 14c63730 (0.2.4 back into `dev`, on 59bd47ab)

**Verdict: good, with one fix of 0.2.4 missing (M1).** No result changes and no informing check stops anything. The refusals that dev decided on purpose still refuse. M1 should come in before the merge, because NEWS says dev "has everything in 0.2.4". M2 is text and can go in with it. M3 to M5 are nits.

## Findings

**M1 (should fix). `opal_profile()`, `opal_grid()` and `opal_grid_mcmc()` repeat each warning for every point, scenario or model.** 0.2.4 gives each once per call (`.opal_say_once()` in `R/bias-adjustment.R` and `R/opal-sensitivity.R`). `-s ours` left that out, no later commit adds it, and `notes.md` does not name it as a wanted difference. dev already did this before the merge. NEWS, 0.2.4, "New warnings and messages": "given once per call, also by `opal_multistart()`, `opal_profile()` and `opal_grid()`" is not true on dev.

| Warnings of one call | 0.2.4 | trial |
| --- | --- | --- |
| `opal_profile()`, 3 points | 1 of each class | 3 of each class |
| `opal_grid()`, 3 scenarios | 1 of each class | 3 of each class |
| `opal_grid_mcmc()`, 3 models | 1 | 3 |

Missing with it: the test "a profile and a grid give each warning of the start of a fit once" (`test-fit-start-warnings.R` of 0.2.4). dev's `.opal_fit_start_classes` has two classes, which is right here, because the other two are errors on dev. `opal_bias_adjust()` with three refits already warns once.
Reproduce: `r5/m5/r.R` (`opal_example_inputs()`, no catch of fleet 1 in step 3, `bias_adj_y` 0.5, random `rdev_y`).

**M2 (small, text). ENGINE-SPEC does not know the decisions of 2026-12-23 that DESIGN section 9 now has.**
* #377: ENGINE-SPEC 13 (line 1338) still asks whether a penalised fit weights `log(sigma_r)` by the sum of b, "Proposed; to be checked on a full model first". DESIGN has decided: `opal_tune_sigma_r()`, by default an update between refits, the weighting as the second method, and an unchanged objective.
* #380: DESIGN says that the new engine's `"truncate"` drops the fish outside from the data too, and that the legacy preset keeps 0.2.0's behaviour. ENGINE-SPEC has no rule for it, no row in the table of what differs between the presets (section 11), and no row in its list of decisions. It is a difference in results between the presets, so an implementer of #300 needs it.
* #384 needs a row at most.

If ENGINE-SPEC is not to change in this merge, note it for the next change there.

**M3 (nit). DESIGN, line 3:** "Last revised 2026-12-22, against opal 0.2.3". The new rows are of 2026-12-23, and 0.2.4 is in.

**M4 (nit). NEWS, development heading.** "A data list without a length grid" can be read as a list without `len_lower`, `len_upper` and `len_mid`. Such a list is filled from `len_bin_start`, `len_bin_width` and `n_len`, on dev too. Better: "a data list that does not define a length grid, also when ...". It could also say that a fit stored by 0.2.4 with the grid in the workspace still reads, but `opal_build()`, `opal_report()` and the plots refuse it until `opal_update(data = )` adds the grid.

**M5 (nit). A comment in `R/opal-fit.R`** (`.opal_fit_object_keeping_fixed()`) says "The report at the caller's parameters is the same either way". It is the same to 1e-8, not identical (seen with catch times 1 + 1e-10).

## The questions

1. **The merge commit.** I listed every line that 0.2.4 added in `R/`, the tests, the vignettes and the workflows and that is nowhere in the trial tree, and read those in `R/`. Besides M1 they are dev's own wording, or the two decided differences (workspace grid, stored `-Inf` catch). `test-dm-rounding-message.R` is absent. dev tests the same message in `test-setup-start-messages.R`, `test-spec-369-dm-rounding.R` and `test-informing-checks.R`; I compared the topics, not every assertion.
2. **Informing checks.**
   * *Nothing is stopped.* 7,868 edited configurations went through `opal_setup()`: every column of every table and data table, of a native configuration and of an import, with up to 32 changes a column (missing, text, 0, negative, fraction, Inf, NaN, empty, logical, factor, character, names, column removed) and rows removed, repeated or reversed. Each ran on dev, on the trial, and on the trial with all informing checks switched off. 1,465 run in all three with the same engine inputs, 6,403 fail in all three with the same error, and **0 are stopped by a check**. The checks let through no warning of R's own.
   * *No silence on good data.* 300 random configurations (three distributions, both tails, size ranges, lambda 0, `use = FALSE`, missing catch). The no-catch warning named the right number of samples and the truncate warning the right fleets in all 300; 238 should warn. In the sweep, the messages are missing only where the edit removes their cause.
   * *Data lists.* 2,540 altered data lists: 1,537 run and 1,003 fail in 0.2.4 and in the trial alike, with identical objective and optimum and the same warnings.
   * *Refusals.* A grid only in the workspace (`opal_data_length_grid`) and a stored `-Inf` catch (`opal_data_catch_invalid`) are still errors with their own class and text. Reading such objects still works.
3. **No result changes** against 59bd47ab. `identical()` objective, gradient and report, at the start and at a nearby point: opakapaka (penalised, random, and through `opal_from_legacy()` and `opal_setup()`), `io_yft`, `opal_baseline`, the three example models (one also with random deviations) and the three bundled fits. Also identical: two default fits with OSA residuals, and one fit with `opal_bias_adjust()`. `wcpo_bet_data` without compositions fails in both with the same error. The bundled 0.1.5 fit now reads without the two warnings.
4. **Legacy fit that cannot be rebuilt: right on dev too.** Three legacy fits (a fixed random deviation, free random ones, penalised), each with eight versions of the stored data, on dev, the trial and 0.2.4. The trial does exactly what 0.2.4 does. For a fixed random deviation the caller's report comes back with one warning, where 59bd47ab stopped or, for catch times (1 + 1e-7), gave another report in silence. `opal_from_fit()`, `opal_save()` and the plots still refuse data that give another objective, as in 0.2.4.
5. **The shortened import test catches what the long one did.** I broke the code in 15 ways. The short test fails for 8. For the other 7 (for example the share rounded to whole numbers, `<=` for `<`, the upper end ignored) I ran the long one as well, and it passes too. So nothing is lost: 13 s instead of about 75 s.
6. **Texts.** The NEWS heading is true, apart from M1 and the wording in M4. The version scheme agrees between DESIGN 8.3, DESIGN 9 and CONTRIBUTING, and `0.2.x < 0.2.9000 < 0.3.0` holds. The new CONFIG-SPEC rows agree with the code. The warning on b agrees between DESIGN, CONFIG-SPEC and ENGINE-SPEC. The figures for #380 (86, 11 and 606%) are those of its brief. I found no source in this repository for those of #377 (251, 317, 560, 554 of 600), so I could not check them.

## Not run

The full suite, R CMD check, `roxygenise()`, vignettes, Windows, and a real MCMC sampler (a mock was used). Checkout: `git archive` copies, installed in my own library. Scripts: `/tmp/claude-0/s/191430816612/scratchpad/r5/m5/` (`m.R` models, `s.R` and `sc.R` configurations, `or.R` oracle, `leg.R` legacy fits, `r.R` repeated warnings, `mu.R` broken code, `gcmp.R` data lists, `nh.R` refusals).

# Review of 132939a5 and of the final merge 6f2a74f9 (against dev 3a12ea7d)

**Verdict: go.** Nothing blocks. 6f2a74f9 is 132939a5 plus one row in DESIGN section 9; the tree of main 9e5a9587 is that of 1fe78a25; the merge commit is 75f6b5e0, with the parents 3a12ea7d and 9e5a9587, below the later commits. No R code of #379, #388 or #298 is lost. N1 and N2 can be fixed after the merge.

## Findings

**N1 (low to medium; on dev before this merge too): one case still reads `len_mid` from the workspace, on dev without a word.** If only `len_mid` is missing and the list cannot give it (`n_len` is text or a factor, or does not agree with the edges), `.opal_fill_length_grid()` returns the list as it is. The model then reads `len_mid` from the workspace. 0.2.4 warns here (`opal_data_length_grid_workspace`); dev and the merge do not.

```r
i <- opaka_quickstart_inputs(); d <- i$data
len_mid <- d$len_mid + 3; d$len_mid <- NULL; d$n_len <- as.character(d$n_len)
opal_build(opal_obj(d, i$parameters, i$map))$build$objective
# 67666.7322 (right: 67665.4722). 0.2.4: the same number with a warning. dev, merge: no warning
```

It is rare. But the merge drops the only warning about it. Best on dev: refuse it when `len_mid` is absent, cannot be filled and is a variable in the workspace. Without that variable, leave the list as it is.

**N2 (low; NEWS heading).** The heading is not complete about where dev differs from 0.2.4:
* A list that *does* define its grid, with other vectors in the workspace, is not refused on dev. It gets the grid of the list. The result can then differ from that of 0.2.4: 67665.4722 on dev, 67587.9596 in 0.2.4 with the vectors 3 cm higher. dev is right, but the heading speaks only of lists that define no grid.
* dev also refuses `parameters$log_cpue_q` longer than the number of indices (`opal_obj_index_q_length`), and one `makeadfun_args` argument named twice in `opal_obj()`. 0.2.4 accepts both in `opal_obj()`.
* `model = "baseline"` without a map estimates 294 parameters on dev and 270 in 0.2.4 (dev uses the bundled map). This is on purpose, but it changes results and stands nowhere in the heading.

## The questions

1. **Resolutions: right.**
   * `opal_build()`: #379's message comes first, then the bounds check, as on dev. The refit of `opal_bias_adjust()` cannot give the message again, because the fit has its map and bounds.
   * CONFIG-SPEC: every id of dev is there once. `bias_adjust_value` replaces `bias_adjust_below_one`; `fit_object_not_rebuilt` and `makeadfun_args_duplicate` are new. Every id raised in `R/` is in the file.
   * `test-truncate-tails.R` has the tests of both sides.
   * **Advice of `opal_setup()`**: 700 random configurations on dev and on the trial (four imports, two native ones, one that only the new engine runs; ramps, values 0 to 1, fixed, shared and random deviations, lambdas 0, 0.5, 1 and 2, priors on a block or on two rows, `prior` lambda 0, `prior_mapped_only`). 54 stop with the same error. Both advise in 85 cases, both are silent in 525. The trial alone advises in 36, all where a prior has no weight on an estimated deviation; dev alone in none. The texts are equal, and so are all other messages. An oracle from the 0.2.0 inputs agrees; its 3 differences are a `random` block without estimated elements, where the advice is right.
2. **Silent meetings: none found.** In a copy, `.opal_informing()` wrote every error that it hides to a file. 146 test files ran with it and passed (the ones left out are named below). It hid 178 errors, all in `test-informing-checks.R`, which damages data on purpose. None came from the engine's tables.
3. **OSA: equal to 0.2.4.** Six fits from data lists with random `rdev_y` (three pairs of likelihoods for lengths and weights, with and without an index outlier): optimum, residuals, reasons and summary are identical (tolerance 0). Three of them built through `opal_setup()`: difference 0, same blanks and reasons, names of the configuration. Leaving out `priors` in the `opal_globals()` test is right: `opal_model()` reads it only after `exists("priors", inherits = FALSE)`, so it never meets the function `priors()`.
4. **Messages on composition samples: nothing twice.** 16 set-ups. A model that 0.2.0 runs has `composition_no_catch` and `setup_truncate_tails`, once each, at setup and not again at the fit. A model that only the new engine runs has `setup_composition_snapshot` and `setup_composition_outside` instead. As on dev, a 0.2.0 model with `"accumulate"` whose samples are all outside the size range gets no message.
5. **DESIGN, README, CONTRIBUTING: consistent.** The new row on #393 agrees with the code and with the review of the OSA fix (1.34 where 0.5 is exact, at an observation error of 0.02). NEWS: see N2.

**A. Where main and dev differ in `R/`.** I read the differences in the shared files, and ran main's own versions of 33 changed or missing test files against the merge: 33 tests fail. The causes are those in the table, or in four cases dev's own check of the start (another error, and other arguments of the internal function that the tests replace). dev is right in each case, N1 apart.

| Difference | Right on dev |
|---|---|
| No grid in the list, also with the vectors in the workspace: error in `opal_obj()`, `opal_update()`, and at the build or the plot of a stored object | dev; tried on all of these |
| Stored `-Inf` catch: error at build, fit, profile, `opal_read(rebuild = TRUE)` and the conversion of a legacy fit; reports and plots still work | dev; main's warning and `.opal_say_once()` around the builds are not needed |
| `.opal_build(warn = )` in main, `catch = ` in dev | dev |
| The object's own data given again to `opal_update()`: dev fills the grid and clears the fit, main keeps it | dev, as its help says |
| `opal_from_fit()`: dev lets a legacy fit with a doubled `makeadfun_args` name through with a warning and refuses new ones | dev |
| Composition samples without catch: not repeated at the fit of a configured model | dev; setup has said it |
| Ways out in the messages: for a direct call and for a configuration, `"multinomial"` for `1` | dev |
| `.opal_bias_has_prior()` reads the priors directly, main through `.opal_runtime_data()` | dev; same answers in the sweep |
| Integer codes warn, default `log_cpue_tau`, the -1 catch cells of the bundled data, retry of the attach (`attach_retried` in `opal_compare()`), classed bounds errors | dev; its own work |

**B. dev's lines that the merge removes or changes in `R/`.** I read all of them. Each has its reason in 0.2.4: weightless priors (#359), values above 1/m, the new class name, informing checks that cannot stop a call, one rule for fitted fleets, equivalent model checksums, the rebuilt legacy fit (#356), the OSA port (#393), the text on `-Inf`. All tests of #379, #388 and #298 are dev's, unchanged, and pass on the merge. dev's old versions of the 14 changed test files fail only on the new class name, the new wording and the rounding message of `opal_osa()`, which is now also given with random effects.

## Not run

The full suite, R CMD check, `roxygenise()`, vignettes, Windows, a real MCMC sampler. Left out of the logging run: `test-osa-random-effects.R`, `test-spec-osa-random-effects.R`, `test-spec-349-osa-include.R`, `test-atomic-matmul.R`, `test-opal-phases.R`, `test-reference-harness.R`, the benchmark tests. The libraries were 3a12ea7d, 132939a5 and 9e5a9587; 6f2a74f9 has the `R/` of 132939a5. Scripts: `/tmp/claude-0/s/191430816612/scratchpad/r5/m7/` (`sw.R` and `an.R` advice, `rt.R` tests, `p4.R` messages, `osa.R`, `dv.R`, `nr.R`, `mid.R`).
