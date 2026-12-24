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
