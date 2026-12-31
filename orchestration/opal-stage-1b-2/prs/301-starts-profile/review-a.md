# #301 C1: review A, right and complete

Head 81f33004 against ec643924, R 4.6.2. Report only. "Verified" means that I ran it; the snippets use the helpers of `tests/testthat/`.

**Result: no blocking finding, 5 should fix, 5 nits, 1 question of design.** The numbers of the profile are right. The findings are about messages, names, a point with nothing free, stored points in a migration, and gaps in the tests.

## Should fix

**A1. A profile of a fit from another version of the engine runs through, fails at every point, and says the wrong thing.** Verified.
`R/opal-sensitivity.R:52-60`. When the signature differs and the inputs too (mocked: `M` times 1.1), `opal_profile(fit, "log_B0", 7)` gives no error. It returns an object with a stored profile, all `NA`. The `error` of each row says "It is a point of a profile, so fit the model again and run opal_profile() again", but the user has a fit, not a point.
Fix: `if (v7) .opal_check_engine_inputs(x)` before the loop, as the 0.2.0 branch does for the catch ("once, before any point").

**A2. `rdev_est[3]` means two things, and the wrong element can be profiled without a message.** Verified.
`element`, `pinned$at$position`, the line "Held by a profile" and the axis of the plot count the elements of the vector. `opal_estimates()$engine_name`, `opal_compare()` and the labels of the optimiser count the estimated ones. With the deviation of 2001 fixed:

| Estimate | `engine_name` | `element` |
|---|---|---|
| `recruitment_deviation[2003]` | `rdev_est[2]` | 3 |
| `recruitment_deviation[2004]` | `rdev_est[3]` | 4 |

Who reads `rdev_est[3]` for 2004 and gives `element = 3` profiles 2003, and the output says `rdev_est[3]` too. On 0.2.0's engine `opal_par_index()` translates; on the new one it is refused (#311).
The element also differs between the engines. In a model with a logistic and a double normal selectivity, `b:peak` is element 2 of `par_sel` on 0.2.0's engine and 7 on the new one. A script with `element = 2` then profiles `a:l95_minus_l50`, silently. Neither the help nor the draft says so.
Fix: name what is held, and the axis, by the label of `opal_estimates()` (the object has the configuration); say in the help of `element` how to find it and that it is another one on 0.2.0's engine.

**A3. A point with nothing left to estimate is not usable by `opal_check()` and `opal_compare(parameters = TRUE)`.** Verified (model with B0 alone, `opal_profile(fit, "log_B0", 6.6)`).
* The table says `passes = TRUE`, and `opal_check(point)` says "The fit check failed; results are retained. Wrong range component." The error is that of the tape's `gr()` with no parameter. 0.2.0's engine does the same, but decision 2 promises a point that `opal_check()` can read.
* `opal_compare(fit, point, parameters = TRUE)` stops with "non-character argument": `strsplit()` of an empty `ifelse()` in `.opal_of_every_index()`, `R/opal-compare-engines.R:173`. The path of 0.2.0 has a line for this case ("e.g. from opal_profile()").

The report, estimates, diagnosis, phase records, weights, `init_from()`, save and read of such a point work.

**A4. The migration of identities does not reach stored points.** Verified with a simulated former form (`names_former()`); no file of today is concerned.
`.opal_obj_migrate_nested()` (`R/opal-object.R:150`) migrates what has the class `opal_obj`; an `opal_point` has another class and no configuration, so its names are changed and its identity is not. After the next rename of a vector, `opal_derived()` of a file saved with this version gives a point that every function refuses with "Model state was modified directly". The comment at line 136 promises the contrary.
Fix: make the points whole before the migration and store them again after it, with a test through `names_former()`.

**A5. "The same objective at each value as 0.2.0's engine" is too strong.** Verified. Small model of `helper-spec-301.R`, B0 free down to 100, `newton_steps = 5`:

| B0 | New engine | 0.2.0's engine |
|---|---|---|
| 120 | 39.6886, passes | stops at the start |
| 200 | **13.3810, passes** | **43.5550, fails** (negative numbers, harvest above 1) |
| 300 | 3.6760, passes | stops at the start |

The new engine is right: 0.2.0's own objective at the new optima is 39.6886, 13.3810 and 3.6760, so it had missed them. The draft should say that the two agree where 0.2.0's engine finds the optimum, and that low values of B0 can now be fitted.

## Nits

* **N1.** A stored point given to a function stops with "Invalid or unsupported opal_obj schema." (`opal_report()`, `opal_check()`), and `print()` of one writes 494 lines. One sentence that names `opal_derived()`, and a short print method, would do. The draft names this as the main risk.
* **N2.** `opal_profile(fit, "rdev_y", 0)`, and `opal_jitter(fit, 1, parameters = "rdev_y")` or `scale = c(rdev_y = 0.1)`, stop without the hint that `opal_phases()` gives ("On the new engine `rdev_y` is `rdev_est`"): `.opal_former_name_text()` is there.
* **N3.** Advice that does not fit a point: `opal_update(point, map = )` and an edited point say to change the configuration and run `opal_setup()`; `opal_fit()` of a point with nothing free says `parameter_values(cfg, "B0", estimate = TRUE)`. Followed, each gives the model without what is held.
* **N4.** The line "Held by a profile" lists every member of a shared element: 30 entries for one deviation shared by 30 steps.
* **N5.** `opal_multistart()` of a point with nothing free gives a table with one error per start and "No start converged"; `opal_fit()` says at once that there is nothing to estimate.

## Question of design

* **D1.** `opal_compare(fit, point)` gives a `delta` with `comparable = TRUE` and no word on what is held; only `n_par` differs. Should `differs` or the message name it?

## 1. Equal to 0.2.0's engine (legacy preset)

Largest difference of the objective over the values at which both engines fit. Elements were matched by the labels of `opal_estimates()`.

| Model | Profiled | Difference |
|---|---|---|
| Opakapaka from `opal_from_legacy()`, 127 estimates, priors, `newton_steps = 5` | B0, both q, five selectivity parameters, deviation of 1968 also at 0 | 7e-12 |
| Two fleets, length compositions, double normal, steepness free with a prior; `prior_mapped_only` FALSE and TRUE | B0, steepness, two deviations, q, four selectivity parameters | 5e-7 |
| The same data, deviations random | B0, selectivity, q | 8e-10 |

* The largest differences, 5e-7, are at values of `a:l50`, and go both ways.
* The terms agree too: the largest difference of one term is 4e-5, where both fits have gradients above 1e-3.
* In the second model two parameters of the fit are at a bound and stay there in the profiles; values beyond a bound are refused.
* 0.2.0's engine stops at the lowest B0 of the Opakapaka and the random model; the new engine fits both.
* `opal_multistart()` on Opakapaka from the same five starts, matched by label: the same objectives to the six decimals printed (1832.412128 four times, 1831.669016 once), and all pass on both engines.

## 2. R9

Clean. With b of 0.2, 0.5, 0.8, 1 and 0 under both presets, for two deviations, at the estimate, 0, 1e-9 and 0.1 above:
* the difference is 0 at the estimate (1e-13), and the values at 0 and at 1e-9 are the same to 1e-8;
* `engine_inputs` of the point are those of the fit, and the objective of the point is that of the fit's model at the same values (1e-13);
* under the legacy preset it equals 0.2.0's engine (7e-11).

The prior of B0 and of steepness stays under `prior_mapped_only`.

## 3. A point given back

| Reader | Point with free parameters | Nothing free |
|---|---|---|
| report, estimates, weights, phase records, `init_from()` | right | right |
| `opal_check()` | right, also with random effects | A3 |
| `opal_compare()` | right (D1) | with `parameters = TRUE` A3 |
| `opal_update()`: control, metadata, phases, `makeadfun_args` | keeps what is held | the same (control and `makeadfun_args` tried) |
| `opal_update()`: map, parameters, bounds, data | refused (N3) | not tried |
| jitter and multistart | keep what is held | N5 |
| save, `opal_read(rebuild = TRUE)` | the same fit, also with random effects | the same fit |
| edited by hand | refused | not tried |

* **Fit changed after the profile:** a changed setting in `x$config` or a changed stored point is refused. Metadata and control leave the profile readable.
* **Files of ec643924:** an object of 0.2.0's engine with a profile is read, its points are whole and its plot works; a fit of the new engine is read and can be profiled, saved and read again. The bundled files that `opal_read()` accepts still give their stored analyses.

## 4. Tables, plot, texts

Names and terms are right; `value` and `delta` are on the scale that the help states. The call in the message of A1 runs when copied, for a point whose `x` is the point. The NEWS entry is right. The draft needs A5 and the change of `element` (A2).

## 5. Tests: 23 mistakes made on purpose

Run against `test-profile-v7.R` and `test-spec-301-phases-profile.R` (182 expectations, all pass without a mistake). 18 are noticed. Five are not:

| Mistake | Noticed by an older test? |
|---|---|
| `passes` without the convergence code | no |
| `passes` without `opal_diagnose()` | no |
| `delta` never below 0, though the help promises negative ones | no |
| label of the y axis | no |
| a point keeps the stored analyses and check of the object it was made from | not run; only the new engine reaches this line |

The first four were put into one copy and run against nine older test files that call `opal_profile()` (assessment-tools and converged-at-bounds with three of them one by one): none fails for them. One test on a help page (`test-spec-338-catch.R`, A5) stopped because my copies have no `man/`.
Suggested: one value at which `nlminb()` is stopped by `iter.max = 1`, one whose harvest penalty fails, a profile of a fit that is not at its optimum, and a point made from an object that has a profile and a check.

Noticed: `pinned` not in the identity; one member of a shared element; wrong place in the bounds; start from the configuration; phases kept; unused levels; `configured` from the point; map not held again after a change of the engine; order of the terms; b of 0 for what is held; prior lost; class of the stored point; exception for nothing free; text of the message; points not made whole; earlier rows of `at` lost; value in `components`; text of the error.

## Not checked

* `opal_baseline`, `io_yft` and `wcpo_bet`: too long for runs of a minute; memory and time are reviewer B's.
* Opakapaka with random deviations: the two fits agree (1878.667666; the new engine's ended with code 1, 0.2.0's with 0), the profile was stopped after 280 s without a result.
* Growth, natural mortality and initial deviations as profiled parameters; more than one season; partitions.
* The whole suite, `R CMD check` and the article pages. I ran `test-opal-gate.R` (406) and `test-object-v7.R` (278) without environment variables: no failure, nothing skipped.
