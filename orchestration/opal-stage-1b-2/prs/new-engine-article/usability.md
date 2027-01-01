# Usability of the new engine: part (a) of the review

2027-01-01. Brief: `review-brief.md`. Code: upstream `dev` 09672bb7 merged locally with
`301-import` (1d217a07), `tmp-mcmc-check-standards` (a9cd67b6) and
`tmp-profile-plot-components` (dcfa1df7); one conflict, in `dev/CONFIG-SPEC.md`, resolved
by keeping `dev`'s side (the file is not installed). Installed as 0.2.9002 with R 4.6.2.
Nothing was changed in opal and nothing pushed to its repositories.

I used the published articles (quickstart, `io-yft-new-interface`), `?help`, messages and
printed output only, until the log below was complete. The source was read afterwards, for
the places named in the fixes. The article's draft and the specifications were not read.
The scripts are in `review-scripts/` (`sim.R` makes the small stock, `s1.R` to `s12.R` are
the steps; they expect a library with the merged opal and write to the working directory).

Two models were used: the bundled Opakapaka model (75 years, 3 fleets, 127 estimates),
brought in with `opal_from_legacy()`, and a stock of my own (30 years, a trawl fishery and a
survey, 38 estimates) simulated in base R and given as three plain tables.

## Log

"Time to find" is my time from the first try to a call that worked, help reading included.

| Step | Tried first | Expected | Happened | Time to find |
| --- | --- | --- | --- | --- |
| 1 Opakapaka | the example of `?opal_setup` with `engine = "event_walk"` | a model | works, 0.6 s. Fleets are `fleet_1` to `fleet_3`, indices `index_1`, `index_2`; B0 has no unit | 5 min |
| 1 own tables | `opal_data()`, `biology()`, `opal_config()`, `opal_setup()`, `opal_obj()` | a model | works at the first try; the messages of `opal_config()` say what was derived | 15 min, most of it reading `?opal_data` |
| 2 fit, check | `opal_fit(obj)`; `opal_check(fit)`; `summary(fit)` | estimates and a table of checks | fit in 1 s (own) and 2.5 s (Opakapaka). `print()`, `summary()` and `opal_check()` print the same six lines. Opakapaka fails the check ("gradient above 0.001") until `newton_steps = 5` | 10 min for `newton_steps` (from the quickstart) |
| 2 estimates | `opal_estimates(fit)` | names, units, standard errors | very good: `label`, `unit`, `se`, `at_bound`, `origin`. `opal_parameter_names(cfg)` shows what is fixed | 2 min |
| 2 fix, free | `parameter_values(cfg, "steepness", estimate = TRUE)` | works | works; at the bound the message says what to do. `"h"`, `"log_B0"` and `target = "trawl"` for selectivity fail without a hint | 5 min |
| 3 mistakes | see the table below | | | |
| 4 changes | `parameter_values()` for growth and steepness, `weights()`, `form()` | a refit and a comparison | all work, 1 s each. `form(cfg, "selectivity", ...)` needs `"selectivity_length"` (the error lists the names). `opal_compare()` prints 21 columns and no estimate | 10 min |
| 5 profiles | `opal_profile(fit, "log_B0", ...)` | a profile | the error says that the name is `"B0"`, in tonnes. Then 6 points in 11 s, all with `passes = FALSE` until `fit_args = list(newton_steps = 5)`. The three plot types work and read well | 5 min |
| 6 grid, starts | a list of arguments, as for 0.2.0's engine | a grid | the error gives the call to use (a list of configurations). 4 scenarios in 10 s. 6 starts in 16 s; two reach a lower minimum of the Opakapaka model (1831.669 against 1832.412) | 5 min |
| 7 random effects | `recruitment(cfg, deviations = "random")`, `process_error(cfg, "recruitment")`, `parameter_values(..., random = TRUE)` | one of them works | none does. The way is `cfg$parameters$random[rows] <- TRUE`, found in `?opal_config_parameters`. Then the fit takes 7 s, and 9 s with `sigma_r` estimated | 20 min, the longest search |
| 7 MCMC | `opal_mcmc(fit, chains = 2, num_warmup = 150, num_samples = 150)` | a failed check that says why | 26 s; the warning and `summary()` name the worst R-hat and effective sample size with their limits. 4 chains of 400 + 500 pass in 64 s | 5 min |
| 8 biomass | `opal_derived(fit, "outputs")` | a table | the error gives the call: `opal_update(fit, outputs = fit$config$outputs)`, 1 s. Then a good long table with `value` and `se`; after MCMC `opal_posterior()` gives quantiles. The figure is four lines of ggplot2 of my own: no plot works | 10 min |
| 9 save, read | `opal_save()`, a new R process, `opal_read()` | go on | profiles, grid, starts, posterior and a longer MCMC run all continue from the file (0.3 MB). To change the model: `fit$config`, a verb, `opal_setup()`, `opal_obj()` | 5 min |

Mistakes of step 3 and of the later steps (E: the message is enough to go on; P: it is not):

| Mistake | Message | |
| --- | --- | --- |
| a fractional year in `catch` | rows named, "years that are not whole numbers" | E |
| an index without `cv` or `sd_log` | "needs one of `cv` or `sd_log`" | E |
| columns `Year`, `Catch` | "needs column(s) fleet, year and value" | E |
| catch without units | lists the units | E |
| an extra column `nsamp` | lists the allowed columns | E |
| `engine = "new"` | gives the two values | E |
| `biology()` without steepness | "a new stock needs 'steepness'" | E |
| `growth = c(Linf = , K = , t0 = )` | repeats the format, does not say that `K` is the wrong name | P |
| `opal_config()` without `biology`, then setup | five problems, each with the remedy | E |
| `opal_obj(cfg)` without `opal_setup()` | "The data list has no `len_lower` ..." | P |
| `opal_fit(setup)`, `opal_fit(cfg)` | `argument "obj" is missing, with no default` | P |
| `opal_estimates()` before a fit | "run opal_fit() first" | E |
| `parameter_values(cfg, "h")`, `"log_B0"` | "no parameter 'h' in the parameters table" | P |
| `parameter_values(cfg, "selectivity", target = "trawl")` | "no rows ... match target 'trawl'" (the key is `version`) | P |
| `opal_profile(fit, "fleet_1:L50", ...)` | "The nearest name is 'fleet_1:l50'" | E |
| `opal_profile(fit, "steepness", ...)`, fixed | "not estimated, so it has no profile" | P |
| `readRDS()` in place of `opal_read()` | "Invalid or unsupported opal_obj schema" | P |
| `opal_update(fit, parameters = )` | says what to do instead, in full | E |
| `opal_posterior()` without draws | "No posterior draws are stored" | E |
| `plot(fit)` | `'x' is a list, but does not have components 'x' and 'y'` | P |

## Findings, by what they cost a user

"Before" means before the pre-release 0.2.9003: small and without a change of any result.

1. **A default fit often stops short of its own check.** `opal_fit(obj)`: Opakapaka fails
   ("gradient above 0.001"), two of the five variants of the small model fail, and all
   6 points of `opal_profile(fit, "B0", ...)` have `passes = FALSE` (gradients 0.001 to
   0.012). With `newton_steps = 5` everything passes in the same time. The warning is only
   "The fit check failed; results are retained." *Fix, before:* the warning names the
   criterion and the remedy when the gradient is the only failure and the model has no
   random effects, e.g. "... the largest gradient is 0.0017, above 0.001. Try
   `opal_fit(x, newton_steps = 5)`." (`R/opal-lifecycle.R`, at line 1252; the profile's
   message likewise). *For the project lead, later:* `newton_steps = 5` as the default of
   `opal_fit()` for fixed-effect models on the new engine; `newton_steps = 0L` is not among
   the decisions in `STATUS.md`.
2. **The fit to the data cannot be seen.** On the new engine `opal_report()` has no expected
   index or composition, no plot of data works, `opal_osa()` refuses; `fitted(fit)` and
   `residuals(fit)` return `NULL` without a word and `plot(fit)` gives a base R error. A
   user can judge a fit only by the objective. *Later:* #311 and #312. *Fix, before:*
   `plot.opal_obj()` stops with the message of class `opal_engine_unsupported` that the
   other plots give, and the article says it plainly near the top.
3. **No verb makes the recruitment deviations random effects.** The three natural calls
   fail, and none of the errors points to the way, `cfg$parameters$random[...] <- TRUE`.
   `print(opal_setup())` then still says "38 estimated" without the split that
   `summary(cfg)` has. *Fix, before:* an argument `random = NULL` of `parameter_values()`
   that writes the column (the verb already writes `estimate` and `phase` of the same
   rows), and the number of random effects in the setup's print. *If not before:* the
   article shows the one line, and `?recruitment` names it.
4. **Biomass with standard errors needs `fit <- opal_update(fit, outputs = fit$config$outputs)`.**
   Giving an object its own table to start a calculation is hard to guess and to remember;
   only the error of `opal_derived(fit, "outputs")` tells. *Fix, before:*
   `opal_derived(fit, "outputs")` calculates them when they are missing (1 s for
   Opakapaka), with a message, or `opal_update(fit, outputs = TRUE)` means the table of the
   object. The reason for not doing it in every fit stays.
5. **Two wrong first calls give messages of the old interface.** `opal_fit(setup)` and
   `opal_fit(cfg)`: `argument "obj" is missing, with no default`. `opal_obj(cfg)`: a text
   about `len_lower`, `len_bin_start` and `prep_lf_data()`. *Fix, before:* at the top of
   `opal_fit()` and `opal_obj()`, for an `opal_setup` or `opal_config`: "opal_fit() takes
   an opal_obj: `opal_fit(opal_obj(opal_setup(cfg)))`". An `opal_setup` given to
   `opal_fit()` could also simply be built.
6. **The setup recommends a function that refuses the model.** With
   `engine = "event_walk"` the message `setup_bias_adjustment` ends "After opal_fit(),
   opal_bias_adjust() refits with the Methot-Taylor adjustment", and `opal_bias_adjust()`
   then stops with `opal_engine_unsupported`. *Fix, before:* for this engine the text says
   that the adjustment after a fit is not there yet and names what is (random effects, or
   rows of `recruitment_bias_adjustment`). `R/bias-adjustment.R`,
   `.opal_setup_text_bias_adjustment()`.
7. **`opal_compare()` prints the optimiser, not the models.** The default print has 21
   columns in four wrapped blocks (`fn_evals`, `attach_retried`, `elapsed_build`, ...) and
   neither an estimate nor a stock quantity, so I wrote a function with `opal_report()` for
   B0 and depletion. `delta` is also measured from the lowest objective when that fit has
   other weights: the fit with half the composition weight had 0 and the base model 323.2,
   while fits with random effects get `NA`. *Fix, before:* `print()` shows `fit`,
   `objective`, `delta`, `n_par`, `check_passed`, `max_gradient` and `differs`; the rest
   stays in the data frame. `delta` is `NA` for a fit whose `differs` is set. *Later
   (#311):* B0 and depletion in the last year as columns.
8. **The bundled example shows less than a model from plain tables.** After
   `opal_from_legacy()` the fleets are `fleet_1` to `fleet_3`, and B0 and the outputs have
   unit `NA`; my own model has `trawl`, `survey` and tonnes. The article's first model is
   then the less readable one. *Later (#433):* Opakapaka as observation tables, like
   `io_yft_obs`, or names of fleets and indices as an argument of `opal_from_legacy()`.
   *Before:* nothing; the article can say it in one sentence.
9. **In the posterior's `parameters` table the label is readable and the value is not.**
   `opal_derived(m, "posterior")$parameters`: label `B0`, mean 8.42 (the logarithm). The
   help says so, yet the table reads as 8.4 t. *Fix, before if small:* columns in the unit
   of `opal_estimates()` for the quantiles, which transform exactly (not the mean and SD),
   or `names =` as in `opal_derived()` for a profile. Else later with #311.
10. **Lines that say nothing, and one that says NA.** Every fit gives the message "All
    parameters are estimable" and an empty line, so a grid of four or six starts prints it
    four or six times; an object that is not fitted prints "Active parameters: NA";
    `print()`, `summary()` and `opal_check()` of a fit print the same lines, and the
    gradient is nowhere. *Fix, before:* the message only with `verbose >= 1`
    (`R/functions.R` line 64; the other case already has its own text); the number of
    estimates of the configuration in place of `NA` (`R/opal-object.R` line 1538);
    `summary()` of a fit adds the largest gradient and the status of the check's metrics.
11. **`parameter_values()` does not help with a wrong name or key.** `"h"` and `"log_B0"`:
    "no parameter ... in the parameters table"; selectivity with `target = "trawl"`: "no
    rows ... match target 'trawl'", where the key is `version`. `opal_profile()` already
    does it well ("The nearest name is ..."). *Fix, before:* the same nearest name and
    "`opal_parameter_names(cfg)` has all" in `opal_verb_unknown_parameter`; for an internal
    name its readable one (the table has both); in `opal_verb_no_rows`, when a version has
    the name that was given as the target, "... use `version = "trawl"`".
12. **`biology()` repeats the format without naming the fault.** `K` for `k`: "`growth`
    must be c(L1 = , ...) or c(Linf = , k = , t0 = ), finite, with k > 0". *Fix, before:*
    "... `K` is not one of them (names are case-sensitive)", for `growth`, `maturity` and
    `length_weight`.
13. **A file read with `readRDS()` fails later with "Invalid or unsupported opal_obj schema".**
    *Fix, before:* add "A file written by opal_save() is read with opal_read()."
    (`R/opal-object.R` line 265).
14. **Profiles: a fixed parameter, and the axes.** `opal_profile(fit, "steepness", ...)`:
    "not estimated in this fit, so it has no profile", which is where a Stock Synthesis
    user starts. *Fix, before:* add "For a fixed value compare fits with `opal_grid()`:
    `parameter_values(x$config, "steepness", init = )`". The plot's x axis has no unit
    (`B0`, not `B0 (t)`), and the y axis says "negative log-likelihood" for an objective
    with priors and penalties, as the help itself notes. *Fix, before:* the unit from the
    stored profile; "Change in objective (negative log-likelihood, priors and penalties)".
15. **A failed MCMC check says what failed, not what to do; and one warning comes many times.**
    The text names R-hat and the effective sample size with their limits, which is good. It
    could end: "Run longer (`num_warmup`, `num_samples`); see ?opal_check." SparseNUTS's
    "The ESS has been capped to avoid unstable estimates" came 9 times in one call and hides
    opal's own warning. *Fix, before:* the closing sentence. *Later:* collect that warning
    and give it once.

Not a finding, for the orchestrator to check: `init_from(cfg, fit)` replaced the fixed
steepness of `cfg` by the fit's value (with a message and three lines to undo it), while
the decision of 2026-12-31 is that it keeps fixed values by default. That pull request may
not be in the branches I merged.

## What works well, so that it is not changed

* The errors of `opal_data()`, `opal_config()` and `opal_setup()`: the table, the rows and the remedy; five problems of a set-up in one message.
* `opal_estimates()` and `opal_parameter_names()`: readable labels, units, `at_bound`, `origin`; and the message when a parameter is at a bound.
* `opal_profile()` and `opal_grid()`: names and units of the estimates, the nearest name, an error that carries the call to use; the plots by component and by fleet need no explanation.
* Speed and continuity: fits in 1 to 3 s, profiles at 2 s a point, random effects in under 10 s; everything goes on from a saved file in a new session.
* The MCMC check: the worst parameter or quantity by name with its limit, in the warning and in `summary()`; the warning about the bias adjustment with the calls that set it.

## The findings again after the fixes (fork branch `tmp-usability-fixes`, c109e983)

2027-01-01. The same calls as in the log, as the same user, on the branch installed alone
(it does not have the branches of the import, the MCMC check and the profile plots, so 8,
14 and 15 were not looked at; the print of an object has no line "Forms:" here).

| Finding | Now |
| --- | --- |
| 1 default fit fails its check | **Gone** on the new engine. Opakapaka, the two variants that failed and all points of a profile pass without `newton_steps`; one message says what was done and how to switch it off, the print keeps the line ("Newton steps: 2, taken by opal; largest gradient 0.0014 before, 6.2e-12 after"), also after `opal_save()` and `opal_read()`. Profiles and several starts give one line for all fits. With a parameter at a bound the fit now passes "at bounds" where it failed on the gradient. On 0.2.0's engine and with `newton_steps = 0` the warning names the gradient and the call to try |
| 2 `plot()`, `fitted()`, `residuals()` | **Gone** as far as asked: all three refuse with the issue and say what there is instead |
| 3 random effects | **Gone**: `parameter_values(cfg, "recruitment_deviation", random = TRUE)`; the setup prints "9 fixed effects, 30 random effects" |
| 4 outputs | **Gone**: `opal_derived(fit, "outputs")` calculates them (1 s) and says how to keep them |
| 5 wrong first calls | **Gone**: each of the three names the chain of calls |
| 6 setup advises `opal_bias_adjust()` | Unchanged, as ruled (#361) |
| 7 print of `opal_compare()` | **Better**: seven columns, and the note on `delta` stands under the table |
| 9 posterior parameters | **Gone**: values in the unit of the label, with the internal name beside it |
| 10 empty lines, NA | **Gone**: no "All parameters are estimable", the number of parameters before the fit, the largest gradient in the print |
| 11, 12, 13 | **Gone**: "Use 'steepness'", "'log_B0' is the engine's name of 'B0'", "Use version = \"trawl\""; `K` and `L50` named; `readRDS()` answered with `opal_read(file)` |

New, from the fixes:

* **A fit with `newton_steps = 5` given by the user prints no line on its steps**, while one
  where opal took them does. `opal_compare()` has 2 steps for both. A user who asked for
  steps should see them too: "Newton steps: 2, as asked; ...".
* **`parameter_values(cfg, "B0", random = TRUE)` is taken without a word.** The setup passes
  and the fit integrates B0 out (37 active parameters, another objective). For a beginner
  who mistakes the argument this is another model in silence. A message, or a refusal, for
  anything that is not a deviation.
* **`opal_grid()` repeats the message of `opal_fit()` for each scenario**, where
  `opal_profile()` and `opal_multistart()` give one line for all. The same one line there.
* `opal_derived(fit, "outputs")` gives its message at every call, three times in a loop over
  a grid. Once in a session would do.
