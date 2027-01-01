# #361 with #373: review

Reviewer's session, 2026-12-31. Part 1 is `tmp-361-deviation-map` 7cc164fc on f45de1b1; part 2 is `tmp-361-bias-adjustment` e12cd39d.
Report only. "Verified" means that I ran it on the installed head. Scripts are described, not kept.

My test model: plain R and RTMB, no function of opal. Six ages, 20 quarters, one catch, one centred index, Beverton-Holt.

# Part 1: map and density

**Verdict: the map, the density and simulate() are right. No blocking finding. Three should-fix, one of them only if part 1 is merged without part 2, and one trap in the merge with `tmp-301-parameter-names`.**

## Should fix

**1. `opal_compare()` does not know that the density has changed.** Verified, new with this branch.
`R/objective-terms.R:89-92` describes the density by the number of rows of the deviations, but it now counts `deviation_terms`.

* *Missed.* A fit, and the same fit with the deviations of steps 2 to 4 fixed at their estimates: one model, one stock.
  `opal_compare(free = f0, fixed = f1)` gives `delta` 2.89, `comparable` TRUE, `differs` NA and no message, so the second looks better by 2.89.
  On the base a fit with three deviations fixed in this way has `delta` 0. The 2.89 is the density of the three fixed deviations, by hand 2.891572.
* *False alarm.* One deviation per year, and 20 steps that share by year: the same model, `delta` 0.
  The message says that "a difference in the objective is not only a difference in fit" (`differs` "recruitment").

It is the same on part 2. Fix: describe the density by `deviation_terms` (number of rows and `sum(count)`), also for the initial ages; for 0.2.0 fits every element counts.

**2. `opal_mcmc()` and Laplace fits give advice that is wrong for shared deviations.** Verified, part 1 alone; part 2 removes it.
Default preset, steps 17 to 20 share: "Bias adjustment above 1/m for sampled deviations that m steps ... share ... Their mean recruitment ... too low", and the user is told to set 1/m.
The density counts them once now, so 1 is right. With 1/4 recruitment would be 14% too high at `sigma_r` 0.6 (exp(0.75 x 0.18)).
Fix: merge the two parts together, or silence this for the default preset in part 1.

**3. Merge with `tmp-301-parameter-names` (93e6e44e, holds 189eafda).** Verified on a trial merge.
Git reports two conflicts in `R/opal-sensitivity.R`. Taking the other branch's side of both looks right, installs, and gives:

* `opal_profile(fit, "log_B0", 7.5, names = "internal")` says "'log_B0' has the deviation of the whole year, 'B0', so all steps of the year are held". Every profile by internal name does, because the block `if (!label %in% e$label)` merges without a conflict. It needs `readable &&`.
* `"recruitment_deviation[2003, step 2]"` is no longer a name in `opal_profile()`.

What that branch needs beside the merge, whatever is chosen there:

* `opal_jitter()` and `opal_phases()` do not read `also`, so the name of a step is an error there: `.opal_rows_named()`.
* `.opal_phase_calls_text()` prints `years = 2003, step_in_year = NA`, and `step_in_year` is an error for a year.

One function for "the row with this name", used by all three, solves these.

## Nits

4. Help of `parameter_values()` and `priors()`: "a deviation map other than `"per_step"` ... are errors". `"per_year"` works now (`R/opal-verbs.R`, `@param years`).
5. ENGINE-SPEC R33 still says "`r0` is 0 except for a deviation fixed at another value", and three paragraphs later that it is 0 in every map. DESIGN 5.4 (line 337) has "a fixed deviation is a zero row with its value in r0". The second needs a line in OPEN-ITEMS.
6. Two years that share an estimate: the column `shared` has the other year and the steps of the first year, but not the steps of the second. `opal_profile()` finds those all the same.
7. `init_from()` from a fit whose steps share by year into a model per year carries nothing over, although every year has one value. It says so.
8. Two branches of the message on a bound have no test: see the mistakes.

## What was checked and is right

**1. Objective by hand.** Fixed at 0.7 and at 0, three steps shared at the end; per year with one year fixed and two shared; initial ages with one fixed and three shared; weights 1 / 1, 0.25 / 2 and 0 / 1; `sigma_r` estimated; a ramp in b.

| | Default preset | Legacy preset |
|---|---|---|
| Penalised, 6 models: objective, gradient | 6e-15, 6e-14 | 8e-7, 3e-6 |
| Laplace, 4 models | 6e-14, 2e-13 | 7e-7, 7e-7 |

The legacy differences do not depend on the weights, so they are not in the density. The base has the same ones for the models per step. I did not look for their cause in the walk.

**2. simulate()**, 1,500 draws of 8 models (default and legacy, per step and per year, two sets of weights). SD 0.58 to 0.63 for `sigma_r` 0.6; 0.35 for three shared under the legacy preset (0.6 / sqrt(3) = 0.346); 0.86 at weight 0.5 (0.849). Shared values are identical, other correlations below 0.08, fixed ones keep 0.7 and -0.3. Mean recruitment is on the curve where b is 1. With a ramp it is not until part 2, as before.

**3. The estimates.** Each shared value is there once: `opal_estimates()`, the Laplace fit and its Hessian (test), the sampler, `opal_jitter()`, `opal_multistart()` (3 starts, one minimum), a profile of a year and of a shared step (all three steps move), save and read (objective identical, estimates equal). Values of years go to steps with `init_from()` and back from an annual model.

**4. Existing models.** Four bundled models, both presets, start and moved point: value and gradient identical to f45de1b1 to the last bit, except `io_yft` on the default preset, lower by 11.42716 = 28 x (log(0.6) + log(2 pi) / 2), with the gradient identical. That is right: 28 deviations fixed at 0 leave the density.

**Entry paths.** Verbs; direct edits (a wrong number of rows and a missing year are errors with good advice; a label shared by rows of which one is fixed too); legacy preset; `init_from()`; stored fits of the base (read, printed and named; fitting, profiles, MCMC and the report stop with advice that works when copied); the 0.2.0 engine (says which engine is needed). A `share` label on a recruitment and an initial deviation ties nothing, as CONFIG-SPEC says.

**Mistakes on purpose**: 18, on copies of the head. Three were noticed by no test that I ran.

| Mistake | Noticed by |
|---|---|
| legacy leaves fixed ones out; count left out of the density; initial ages use the map of recruitment | `deviation-map`, 3, 3 and 6 tests |
| weight inverted in the simulated SD; fixed one redrawn as 0; initial ages read their own element; b of a year by step number | `deviation-map`, 1 each |
| `years =` gives steps; `step_in_year` accepted; step of a year held without a message; year named twice in `opal_compare()`; annual year not matched; 0.2.0 engine not named | `deviation-map`, 1 each |
| rename not applied to `deviation_terms`; weight 0 simulated without a warning | `rdev-est`, 3; `engine-objective`, 1 |
| **bound of a year: `years =` missing in the advice; "shared with" its own steps added** (`R/opal-estimates.R:523-532`) | **none** (`deviation-map`, `spec-301-estimates`, `spec-348-estimates`, `converged-at-bounds`); the text itself is right |
| **`init_from()` from a year model to a year model: "not carried over" said of all its steps** (`R/init-from-names.R`, `.opal_years_for()`) | **none** (`deviation-map`) |


**Other branches.** With `tmp-360-min-age` one conflict in `R/opal-legacy.R`, two reasons side by side: keep both. With `tmp-302-catchability-unit` `R/init-from-names.R` (both functions have to run, one after the other) and `R/opal-gate.R`. Read, not run.

**Numbers in the draft.** 11.427, the 0.32 for quarters (0.3206) and "None on the bundled models with the legacy preset" are right.

**Not checked.** The whole suite and `R CMD check` (taken from `notes.md`); several settlements per step; real chains only once, short (600 iterations, 18 divergences on a model with little data), so not the posterior itself; plots, which the new engine does not have yet.

# Part 2: bias adjustment, the three functions, `init_from()`

**Verdict: the rule, the formula, MCMC with its own b, and both options of `init_from()` do what they say. No blocking finding, four should-fix, one of them that of part 1.**

## Should fix

**1. A weight above 0 and a prior on the deviations: b ignores the prior, without a word.** Verified.
Random or sampled deviations, weight 1, `priors(cfg, "recruitment_deviation", prior = "normal", par1 = 0, par2 = 0.3)`, `sigma_r` 0.6. b is 1 (`.opal_deviation_bias_values()`; `opal_mcmc()` records 1).
The variance of the two densities together is 0.072, so b has to be 0.2, and mean recruitment is 13% below the curve: the very number for which proposal 10 gives b = 0.25 at weight 0.
R35 says "the rule is the same everywhere: `b sigma_r^2` is the variance that the density gives". It is not here. Three ways out: one formula for both, `b = 1 / (lambda count + (sigma_r / s)^2)`, which also covers weight 0; a message; or the refusal that penalised fits have.
A prior mean other than 0 moves mean recruitment too (0.2: 22%), which may be what the user wants. It deserves a sentence in the help.

**2. `init_from()` takes the b of a random fit into a penalised configuration.** Verified.
A configuration adjusted by `opal_bias_adjust()` (B0 1,469) that starts from a Laplace fit loses its adjustment: b = 1 and B0 1,608 after the refit, 9% higher. From a Laplace fit with weight 0.25 it gets **b = 4** and B0 4,251, and `opal_setup()` says nothing, because its message asks for b = 1.
"Values and adjustment belong together" holds when both estimate the deviations in the same way. b of a random fit is a rule of its mode, not a value that was worked out, so a penalised `cfg` should keep its own, with the message.
Fix: take b only where the fit penalised the vector. A random `cfg` does not read the rows at all.
*Question of design with it:* under `fixed = "keep"` a ramp that the user typed in is also replaced by the 1 of an unadjusted fit. The message says so ("mean 1, was 0.55"). I would leave a ramp alone when the fit has only 1s.

**3. Weight 0 with a prior: `sigma_r` can stay estimated.** Verified.
It then has no density to hold it: the fit runs to the lower bound (0.05), and b, worked out at 0.6, no longer fits. R35 says that `sigma_r` "should stay fixed"; nothing tells the user. A line in `.opal_setup_check_deviation_weight()`, or an error.
Related: `simulate()` of such a model stops with "two densities do not say which one to draw from", but there is only one, the prior.

**4. `opal_compare()`**: finding 1 of part 1 is the same here.

## Nits

6. Draft, "Penalised fits: none": a penalised deviation fixed at 0 that has b above 0 in the table (a direct edit, an imported ramp) has b = 0 now on the default preset. Setup says so; the draft should too.
7. `opal_bias_adjust()` "gives 0" at weight 0 (proposal 6) is hardly ever reached: the last deviation has no data, so the Hessian is singular and the error only says "Check the fit". It could name the weight.
8. Two printed calls cannot be copied: `priors(cfg, ..., prior = "none")` (the parameter is known: `"recruitment_deviation"`) and `parameter_values(cfg, "sigma_r", init = )`.
9. `methot_taylor_ramp()$ramp$bias_years` is in step numbers beside tables in years (Opakapaka: -32.6 to 74.7 for 1949 on). At least say it in the help.
10. Draft, table: 4,292 and 4,480 for Opakapaka are right (I get 4,292.4 and 4,480.5), but with the initial-age deviations random too. With random recruitment alone it is 4,378.7 and 4,494.1, +2.6%. NEWS says "with random deviations"; name both. `io_yft` was not run again.
11. Setup prints "have a bias adjustment of 0" just before it refuses random deviations of weight 0.
12. No test notices these: other parameters at a bound kept in the Hessian; the top of a ramp held at 1 when the variance is above 1; a deviation that a profile point holds at 0 adjusted as a fixed one; adjusted rows not marked as the user's (`origin`).

## Checks, by the numbers of the brief

**5. b.** *Linear case, my own code*, 20,000 data sets, three of twelve shared: mean multiplier 0.99 to 1.02 for weights 0.25, 1 and 4, counted once and three times. `1 - SE^2 / sigma_r^2` gives 0.85 to 1.74.
*In a fit*: b is that of my own Hessian for own, yearly, weighted and legacy shared deviations (to 2e-4; 0.013 with the weight, a finite-difference Hessian).
*Random and sampled*: 1; 1 / weight; 1/m under the legacy preset; 0 for one fixed at 0; its own for one fixed elsewhere. Simulated recruitment on the curve: means 0.94 to 1.04 per step, default preset.
*Limit.* 58 data sets from my index-only model of five years, B0 estimated: estimated recruits 12% (1%) above the curve with the formula, 4% with b = 1. With B0 and catchability fixed at the truth: 1.000 (0.032). So it is not the code: B0 is hardly known there. R35 names 1 to 6%; a sentence that a short series with an unknown B0 can be worse would be fair.

**6. MCMC.** The density that the sampler gets is that of my own model with the full b, to 1e-13 (legacy 1e-5); the chains start at the fit; `opal_posterior()` gives the median spawning output of my model with the full b, to 1e-13, also after save and read and after `opal_update(control = )`. `opal_grid_mcmc()` and a point of a profile sample and evaluate with b = 1. The object keeps the b of its fit.

**7. The functions.** Opakapaka, both engines: B0 4,463.13271056 (values), 4,459.15347481 (ramp), 4,382.8343843953 with `sigma_r` 0.4634978943 (`"update"`). The `"ss3"` numbers of the draft I saw for one engine only.
The configuration set up again gives identical engine inputs and the same B0 to 1e-7 or better in 4 adjusted and 2 tuned models (own, yearly, weighted, legacy shared deviations). For 3 more tuned ones (shared and initial deviations, `sigma_r` estimated before) I compared the inputs. `"update"` is that of the formula by hand; weight 4 gives twice the `sigma_r`.
A deviation 0.1 below its free estimate at a bound: settled after 3 refits, b 0.822 (0.857 without the bound); 0.2.0's engine did not settle in 10.

**8. `init_from()`.** Both options, both engines, fit and list: right values, message with both numbers and the other option. The examples of the help run and show 0.7 and 0.8. With `"replace"` the start has the objective of the fit. A year's b goes to its four steps. `fixed = "kep"`, `NULL` and `"rep"` are errors.
Who relied on the old default: the article `dev/vignettes/io-yft-matches-0.2.0.qmd` and the recipe of `opal_tune_sigma_r()`, both changed. The recipe of `opal_bias_adjust()` does not need it. No script in `shared/`, `case-studies/` or `simulations/` calls it.

**9. The *(proposed)* points.**

| | |
|---|---|
| 1 Fixed deviation keeps its place | Yes. One value in one place; DESIGN 5.4 has to follow |
| 2 Different `init` in one estimate: error | Yes. The message has a call that works |
| 3 One table per block | Yes; `ramp` in years too (nit 9) |
| 4 SE at a bound as if it were not there | Yes. It settles, and 0.2.0's rule does not |
| 5 Legacy shared: `1/m - SE^2 / sigma_r^2` | Yes |
| 6 Weight 0, penalised | Yes, with a better error (nit 7) |
| 7 `init_from()` takes b from new fits | Only from a fit that penalised the deviations (finding 2) |
| 8 Draws of another program keep the object's b | Yes, it is the density they come from |
| 9 `"keep"` by default | Decided; built as decided |
| 10 Weight 0 with a normal prior | Yes in itself, but then for every weight (finding 1), and with `sigma_r` fixed (finding 3) |

**10. What users see.** NEWS and the setup message say that the ramp is not used. Neither the message nor the help of `opal_fit()` says what follows: B0 is higher than with the ramp. Half a sentence in the message would do.

## Simpler: four cuts

1. `.opal_deviation_weight()` and `.opal_bias_prior_variance()` (`R/bias-adjustment-v7.R:31-48`): the variance is what `.opal_object_bias(x, sampled = TRUE)` gives. Compared for estimated deviations, equal in 4 models (weights 1, 0.25, 0; legacy shared). `opal_tune_sigma_r()` needs its inverse. About 15 lines, and one rule in one place.
2. With the formula of finding 1, `.opal_deviation_prior_sd()` serves every weight, and the branch `lambda != 0` in `.opal_deviation_bias_values()` goes.
3. `r0`: 0 in every map (`R/engine-deviations.R:42`, `R/engine-walk.R:156, 160`). Out of the inputs until something fills it.
4. The scale of #351 is more than a switch: some 60 lines (`R/engine-deviations.R:165-200`, `R/opal-mcmc.R:219-224, 275-279, 300-333`) that no user reaches. They are tested and right. They could wait in the branch of #351.

## Mistakes on purpose: 16, 12 noticed

| Mistake | Noticed by |
|---|---|
| weight of the prior left out of b; weight counts in b under the legacy preset; legacy penalised one fixed at 0 loses its ramp; weight 0 sampled without a check; b = 0 for a deviation with a prior | `bias-adjustment-v7`, 1, 1, 1, 1 and 5 tests |
| count, or weight, left out of the formula; message on the legacy SD silent | `bias-adjustment-v7-fits`, 2, 1 and 1 |
| a step without a deviation gets b = 1 | `engine-records`, 1 |
| `"keep"` does nothing by name; default is `"replace"`; a fixed deviation takes the b of the fit | `compare-v7`, 2, 2 and 1 |
| **the four of nit 12** | **none** of `bias-adjustment-v7`, `bias-adjustment-v7-fits` (and `profile-v7`, `profile-points-v7` for the profile point) |

I ran the files named and a few others for each mistake, not the whole suite.

## Other branches

`tmp-301-parameter-names`: as in part 1. `tmp-360-min-age`: `R/opal-legacy.R` and the list of messages in `R/opal-setup.R`; keep the lists of this branch. `tmp-302-catchability-unit`: `R/init-from-names.R`, `R/opal-legacy.R`, `R/opal-setup.R`, `R/opal-gate.R`. There catchability is converted before the values are placed, and `"keep"` has to leave a fixed catchability alone while a converted one is compared with it: a test of the two together is needed. Read, not run.

**Not checked.** The whole suite, `R CMD check` and the extended tests (from `notes.md`); `io_yft` as a Laplace fit; real chains with part 2; phases of random effects (#281); the sampling scale `"standard"` beyond its test.

# Second look: ceb56a25 (both parts, one draft), 2027-01-01

**Verdict: the findings of both parts are fixed, but the rule that spares a typed-in ramp cuts ramps in half. One should-fix; the rest are small.**

## Should fix

**1. `init_from(fixed = "keep")` spares a ramp value by value, so most ramps come out mixed.** Verified.
`.opal_init_take_bias()` (`R/init-from-names.R`) keeps a value when its origin is "user" and it is not 0 or 1. A ramp as in Stock Synthesis has both, at its ends and on its plateau. Typed in with `parameter_values()`, and started from an unadjusted fit (b = 1):

```
typed  0 0 0.2 0.4 0.6 0.8 1 1 1 1 1 1 1 1 0.8 0.6 0.4 0.2 0 0
now    1 1 0.2 0.4 0.6 0.8 1 1 1 1 1 1 1 1 0.8 0.6 0.4 0.2 1 1
```

B0 after the refit is 1,525 instead of 1,481. From a fit with b = 0.5 everywhere the plateau becomes 0.5 between shoulders of 0.8. The ramp is neither the user's nor the fit's, and two messages say "keeps" and "took". The same happens to the output of `opal_bias_adjust()`, whose last, uninformed step has 0 (it becomes 1).

Other cases where the rule is wrong, all run:

* **An imported ramp is lost.** `opal_from_legacy()` writes the origin "preset". Opakapaka: mean 0.77 becomes 1 from a fit with b = 1. This is the commonest way to get a ramp.
* **A ramp by direct edit is lost**: the origin stays "default". Direct edits are an official way to change the tables.
* **All 1 or all 0 typed in on purpose is replaced.** It cannot be told from what the verbs write. Acceptable, with the message.
* **Values that a function worked out count as typed in.** `opal_bias_adjust()` and `opal_tune_sigma_r()` write "user". A configuration adjusted for steepness 0.75, changed to 0.95 and started from a newer adjusted fit keeps the old b, up to 0.09 off. The message says so; the next `opal_bias_adjust()` corrects it.
* CONFIG-SPEC calls `origin` "informational" in every table. Here it decides a result.

Fix: decide for a whole block, not for a row. Keep the block of `cfg` when any of its values is other than 0 and 1, whatever the origin; else take the fit's. That covers typed, imported and edited ramps and needs no origin. What it costs: after one `init_from()` from an adjusted fit, the next one keeps these values, and the message names `"replace"`. If that matters, mark the values that come from a fit with an origin of their own and spare all others.

## Small

2. Draft, "What could go wrong": "12% above it (1% with both known)". My number with B0 and catchability known was 1.000 with a standard error of 0.032, so "on it". ENGINE-SPEC has it right.
3. Draft, help of `init_from()` and ENGINE-SPEC R35 say that a ramp the user typed in stays. Not true until 1 is fixed.
4. A weight above 0, a prior and an estimated `sigma_r` are accepted, with b worked out at the starting value: 0.2 at 0.6 with s = 0.3. At `sigma_r` 1.2 b should be 0.059, and mean recruitment is 10% low. The reason given for the refusal at weight 0 ("would be wrong at another value") holds here too. With `setup_prior_random` only the legacy preset is left: a sentence in the help is enough.
5. The refusal at weight 0 also stops a model whose initial ages have weight 0 and a prior while the recruitment deviations inform `sigma_r`. The message is right that the prior does not inform it, but only the second reason applies. Rare; I would leave it.
6. Legacy preset, weight 0, a prior and shared deviations: `simulate()` still stops with "two densities do not say which one to draw from". `.opal_prior_as_density()` sees the prior of each copy as a second one.
7. A refusal because of a prior on the *initial-age* deviations prints the call for `"recruitment_deviation"` ("for example").
8. A Student prior at weight 1 is still ignored by b without a word.

## Checked and right

* **b by hand**, `1 / (m lambda + m (sigma_r / s)^2)`: 18 models (both presets; weights 0, 0.25, 1; s none, 0.3, 1), each with three shared steps and three shared ages, random and sampled: equal to 1e-16, or refused where there is no density. Under the legacy preset m counts the prior too, and the weight is not followed unless it is 0. Penalised: a prior is refused; without one b is that of my own Hessian, as before.
* **`init_from()`** from a random fit, also with weight 0.25: `cfg` keeps its ramp exactly. With recruitment random and the initial ages penalised, only the b of the ages is taken. Steps of one value give it to their year; where a ramp differs within the year its b is not taken.
* **`sigma_r` at weight 0**: error at setup and in `opal_mcmc()`; its call works when copied. `simulate()` draws from the prior (SD 0.28 to 0.33, recruitment on the curve).
* **`opal_compare()`**: free against three fixed is noted; a year against steps shared by year is not; legacy free, shared and fixed are not; 0.2.0 against the default preset with fixed ones is. Two fixed against three shared (the same count) is not noted for recruitment, which is right: the constants are equal.
* **Bundled models**, both presets, two points: identical to e12cd39d to the last bit; against the base only `io_yft` on the default preset differs, as before.
* **DESIGN 5.4** and R33 say what the code does; `r0` is gone from code, tests and documents. The cuts are done. `bias_years` are years (2001 to 2006 in my model).
* **Your question on the count.** I ran the whole suite at ceb56a25, one process per file, `NOT_CRAN=true`: 218 files, **55,161 checks, no failure, 42 skipped**. I cannot reproduce 67,805. No loop grew: the eight test files that changed went from 19,053 to 18,831 checks (`engine-records` 15,352 to 15,067, because `r0` is gone; the four files with new tests from 912 to 976). So the 67,805 is a matter of counting, perhaps some files twice. The draft and `notes.md` should have the right number.

## Mistakes on purpose: 14, 11 noticed

Of the seven that nobody noticed before, six are noticed now (the two texts of a bound, the Hessian, the profile point, the top of the ramp, the origin). New and noticed: the prior without `sigma_r^2`; the legacy prior counted once; a random `cfg` that takes b; an estimated `sigma_r` at weight 0; years of the ramp off by a step. **Not noticed:**

* `init_from()` from a year model to a year model says that all its steps are "not carried over" (`.opal_years_for()`, the filter on `also`). Still no test; the message is false without the filter.
* `.opal_steps_as_years()` takes the first step's b where a ramp differs within the year.
* `simulate()` ignores the mean of the prior. The test is there but cannot fail: `expect_equal(mean(z), 0.1, tolerance = 0.1)` compares absolutely when the expected value is not above the tolerance, so a mean of 0 passes. Use `expect_lt(abs(mean(z) - 0.1), 0.03)`.

**Not checked.** `R CMD check`, the extended tests, real chains, the merges with the other branches again.

# Last check: 3fd2de2e against f7174240, 2027-01-01

**Verdict: every finding of Gemini's review is fixed as ruled. Nothing blocking. One should-fix, new with the fix of B2; four small points.**

## Should fix

**1. Phases given with `opal_update(x, phases = )` are dropped by `opal_tune_sigma_r()`, without a word.** Verified, a regression.
`opal_update(f, phases = list(log_B0 = 2L))`, fitted and tuned: f7174240 gives `phases` log_B0 2, 3fd2de2e gives NULL. `opal_bias_adjust()` still keeps them.
`.opal_sigma_fix_v7()` takes the phases from the configuration, which never had these. Fix: where the phases of the object are not those of its configuration, keep them through `.opal_sigma_phases()` as before, or write them into the configuration; at least say that they go.

## Small

2. NEWS does not say that random or sampled deviations with a prior and an estimated `sigma_r` stop now, nor that `simulate()` draws from priors. "What could go wrong" has the first. The draft's bullet says "such a prior", a normal one; priors of every form are refused.
3. The refusal also takes a prior on a single year (an informed cohort) and a penalised fit that is then sampled. Both ran before. That is the ruling, and the message has calls that work. It is the case that a user is most likely to meet.
4. A parameter list for a quarterly model of *one* year into one per year: the value is right, but the message says that steps 2 to 4 are "not carried over" and advises rows with `index` 2-4, which `opal_setup()` refuses. `.opal_list_deviations_by_year()` gives one value, which is then recycled to four.
5. Legacy preset, weight 0, a prior, and one fixed deviation: `simulate()` draws rightly but warns "simulated without their weight (lambda) of 0". The fixed one has count 1 and no precision.

## Checked and right

* **B1, S1.** Six models (annual, half-yearly, quarterly; per step and per year), every pair of them, fit of the new engine as source: 36 pairs, each year's value and bias adjustment in place, no message. The three that 0.2.0 can run as source, into all six: the same, without b, as intended. With one step that differs in 2002: that year stays at its start and is named, the other years arrive, also from half-years to quarters. Model years that do not overlap are named. A 0.2.0 list, a single value, and an object without names: right, but for point 4.
* **B2.** Nine phase plans (`phase` in `parameters`: seven; the table `phases`: two), `sigma_r` alone in the first, a middle or the last phase, or with others: set up again the same phases, engine inputs and target; B0 to 5e-9.
* **B3.** 250 draws each. Twelve models (both presets; weights 0, 0.25, 1, 4; prior SD 0.3 and 1, mean 0.2 and -0.1, prior weight 1 and 0.5), with three shared steps and one fixed: SD 0.96 to 1.05 of the product density worked out by hand, means within 2 standard errors, shared ones identical, the fixed one kept. A prior on one year only; a Student prior on a fixed one; random catchability with a lognormal prior, also with weight 0.5 and beside random deviations: right, and the data follow. A Student prior on an estimated one stops with the true reason.
* **B4.** Refused with an estimated `sigma_r`: weights 0 and 1, both presets, normal and Student, in setup and in `opal_mcmc()`. Not refused: a prior of weight 0, a prior on fixed deviations only, a fixed `sigma_r`, penalised fits, the 0.2.0 engine. Both ways out were copied from the message and work. Imports: no default prior of opal is on deviations, and no script of `shared/`, `case-studies/` or `simulations/` sets one.
* **N1, N2** seen: the configuration of a tuned object is that of a new one.
* **Bundled models**: both presets, two points, identical to e12cd39d to the last bit; against the base only `io_yft` on the default preset.
* **S2, S3, N1.** The message on b = 1 stays silent when the second of two shared steps, years or ages has 0.3, and comes when all have 1. The two assertions of S3 now use other values in the shared places. With one of two blocks weighted, the advice on `sigma_r` is left out. N3 read only.
* **Mistakes on purpose: 14, all noticed.** Starts (an annual year on its first step; quarters taken as halves; a list's first step taken where steps differ, for the value and for b), draws (weight of the prior, the power of a lognormal, the prior of a fixed element, lambda), the refusal (legacy setup, MCMC), phases (not closed up, one kept twice), and the two messages.
* **Tests.** The eight test files that the fixes changed, at this head: no failure. Draft: true but for point 2.

**Not checked.** The whole suite at this head (55,333 taken from `notes.md`), `R CMD check`, the extended tests, and the merge of #441 by itself.
