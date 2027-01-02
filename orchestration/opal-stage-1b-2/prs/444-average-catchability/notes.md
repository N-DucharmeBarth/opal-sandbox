# #444, averaging over uncentred catchability: notes of the worker

Branch `tmp-444-average-catchability` (fork), on `b5ec33b9` (#302) with `0d78cec3` (`301-profiles-grid-mcmc`) merged in (98fd6590; conflicts in `R/opal-gate.R` and `dev/CONFIG-SPEC.md`, both sides kept).

## How it is built

* `R/average-catchability.R` has all of it. `.opal_engine_average_catchability()` is the last step of `.opal_engine_inputs()`: it adds `log_cpue_q` to `random`, fixes in the map what nothing informs, and writes `averaged = "log_cpue_q"` into the inputs. The walk and the objective know nothing of it, and the inputs of every other model have no new element.
* `averaged` tells a q that the setting averages over from one that the user made random. Two places use it: phases (`.opal_phase_random()`, `.opal_phase_model()`, `.opal_phase_last_start()`) and `simulate()` (`.opal_keep_averaged()`).
* Phases worked the small way: the earlier phases run on a layout with q as a fixed effect, which costs one more tape, and only in a phased model that averages. The inner optimisation of the last phase starts from their q (test).

## *(proposed)*, for the project lead

1. The name and values of the setting: `average_catchability`, `"auto"`, `"yes"`, `"no"`. `"auto"` in both presets; a stored configuration without it is `"no"`; one of format 2 gets `"auto"`, which does nothing in its unit. No new format.
2. `random = TRUE` in the rows of q wins over the setting, without its messages.
3. Bounds have no effect, also in the phases before the last. A message only for bounds that are not the default ones (known by their ratio) and not 0 and Inf.
4. An estimated q without an observation that counts and without a prior is held at its start, with a message. Blocks and seasons the same.
5. `simulate()` keeps an averaged q, with a prior or without.
6. Joint sampling keeps the bounds of q (ruled after the review): `averaged_bounds` in the inputs. A fitted q outside them starts the chains 1% of the range inside (0.01 with a bound on one side), with `mcmc_averaged_start`.

## Gemini's review of 10afa7fa: what was done

1. A held q: `.opal_phases_of_map()` (R/opal-phases.R) makes the phases again for the new map, in both forms: NA for what is held, no phase that it leaves empty or equal to the one before, numbers from 1.
2. Bounds of the user: `.opal_default_averaged()` asks `.opal_default_catchability()`. The level of the index (two walks) is calculated only where the start and the prior do not explain the bounds. Known gap: after `init_from()` into a configuration without a prior on an uncentred q, the rule for the start has another B0, so default bounds are taken for the user's and the message comes (C1 of the check; the text now says that those that `init_from()` kept from opal's defaults need nothing, with a test, 3f30c1b4) (tried on the small model; with the default prior it does not come).
3. Phased refit with a start: the phases before the last begin from the object without its fit, on the new engine. Older than this branch, the deviations had it too; named in the draft and in NEWS. Without `start`, and on the 0.2.0 engine, as before.
4. Waits for #361.
5. Advice: `.opal_fix_calls()` for a held value; one call of `priors()` for all versions that share a value; `weights()` where priors have no weight, with the warning that this is for all of them.
6. `.opal_average_acts()` decides for the 0.2.0 engine.
7. Chains: moved only for `init` "auto" and "last.par.best"; "starting" without a fit; equal bounds are left to the sampler, which stops at them as without averaging.
8. OPEN-ITEMS (orchestrator).
9, 10. Done. An `average_catchability` in a configuration of format 2 is kept.
Questions 1 and 2: done; the rule in `opal_compare()` is `average_catchability`, "yes" or "no" as the fit did.

The tests are now in two files with a helper file, because one took 61 s.

## The merge with #361: `tmp-444-on-361` (ebaf8259)

Made on a throwaway branch of the fork, to be repeated when #361 is in `dev`. It has `dev` 09672bb7, `361-bias-adjustment` d59695dd, #302 (1c0b6fcf) and this branch (b6490c87), in two merges, so that the first one is what #302 and #361 need whoever is merged second.

**First merge, 04503490 (#302 into #361).** Four files:

| File | Resolution |
| --- | --- |
| `R/init-from-names.R` | `.opal_years_for()` first, then the conversion of catchability. The values that were `explained` are left out of the message, then `.opal_init_take_bias()`. Both blocks of new functions stay |
| `R/opal-legacy.R` | `init_from()` by position: deviations by year, then the q to convert is set aside. At the end: convert, `.opal_init_inform_fixed(before, cfg, fixed)`, then keep the fixed values. Converted before that, so that `fixed = "keep"` also holds for a fixed q of the other unit |
| `R/opal-setup.R` | the list of #361, with `.opal_setup_message_catchability_start()` before the bias messages |
| `dev/ENGINE-SPEC.md` | the rows of both in the table of decisions |

**Second merge, 45a94701 (#444).** Four files:

| File | Resolution |
| --- | --- |
| `R/opal-compare-engines.R` | the rule `average_catchability` beside `.opal_curve_forms()` |
| `R/opal-mcmc.R` | start and bounds of joint sampling of #444, tape of `target$x` of #361 |
| `R/opal-phases.R` | `summary()` in the form of #301, with `.opal_phase_random(x)` |
| `R/opal-sensitivity.R` | the sentence about `"no"` in the check that `dev` has moved down |

Changed although git shows no conflict:

* `.opal_phases_named()` and `.opal_phases_check_random()` ask `.opal_phase_random()`: an averaged q may be free in an early phase, and the advice for another random effect leaves it where it is.
* `dev/ENGINE-SPEC.md` section 4 says that averaged catchability is not drawn. The order in `.opal_engine_terms()` was right as merged: `.opal_keep_averaged()` stands before `.opal_draw_from_priors()`.
* Tests of #444 for what is new in `dev` and #361: `names = "internal"` in three calls of `opal_phases()`; a shared value with two starts is now refused by setup, so that test has one start.

New tests: a q that the user made random is drawn from its prior and stops without one (an averaged one is kept in both cases, tested before); `opal_phases()` by readable names; `init_from(fixed = )` with a fixed q of the other unit, by name, by position and from a parameter list.

## On the chain: `tmp-444-on-chain` (baf9b88e)

`tmp-444-on-361` (ebaf8259) merged onto `312-osa` 32078bb4, which has the content of `dev` 866a08ae (only the merge commit of #452 is missing), #453, #454, #459 and #460. Five files conflict:

| File | Resolution |
| --- | --- |
| `R/init-from-names.R` | No real one: #302 and #361 were merged twice, here and in `dev`, and the results differ only by what the chain adds. `git merge-file` with 04503490 as the base gives it without a conflict |
| `R/opal-compare-engines.R` | `average_catchability` beside `.opal_named_cv_rule()` |
| `R/opal-setup.R` | that of the chain: the message on old fecundity has gone |
| `dev/CONFIG-SPEC.md` | the three `setup_average_catchability*` rows beside the new text of `setup_defaults` |
| `dev/ENGINE-SPEC.md` | the table of decisions of the chain, with "done in #444" |

Check: the difference to 32078bb4 is line by line the difference of ebaf8259 to 04503490, but for the rule in `opal_compare()` and the test of joint sampling (f5a7e038), which is in `dev` by now.

Changed for the chain: one test reads `$biology$failures` of `.opal_check_draws()`. New, for #312 (`test-osa-v7.R`): the residuals of a q averaged by the setting are those of one random by the table; against a q estimated as a fixed effect the sum of squares of a normal index is the same (0.91285, by theory equal), and length residuals of a small model have a correlation above 0.999 and a median difference below 0.01. The first value of the averaged one is left out.

`opal_tune_sigma_r()`, `opal_bias_adjust()` and `opal_data_weights()` refuse fits with random effects, also these. Their phases therefore never meet an averaged q; a guard for it was written and taken out again.

## Merge with the likelihood per fleet (fa89db33, `tmp-likelihood-per-fleet` 3fbe208f)

Two files conflicted. `R/engine-objective.R`: both sides add a line at the head of `.opal_engine_terms()`, and the order matters. An averaged q gets its value back first; then the other random effects are drawn. The other way round `simulate()` stops on an averaged q without a prior. `dev/ENGINE-SPEC.md` R32: both sentences.

Without a conflict, but new together: `opal_data_weights()` takes fits with random effects, so also those that average. The index term is that at the fitted q, checked by hand.

Tests: new `test-average-catchability-fleets.R` (fit, weights, `opal_osa()` by both methods, `simulate()` with a random `sigma_r`, all with the Dirichlet-multinomial for one fleet and the multinomial for the other). Alone 53 s. `test-average-catchability-phases.R` is split: phases 30 s, the rest in `test-average-catchability-uses.R` 54 s. Four mistakes on purpose, all noticed: the two lines exchanged, no keeping, `sigma_r` drawn after the deviations, weights at the fixed effects only.

## A shared catchability in `init_from()` (a4efceec; comment on #449)

`.opal_converted_catchability()` (R/init-from-names.R) does the conversion for both ways, at the estimates of the fit and in `cfg`: each version with its own centre, then the mean by observation within a value of `cfg`. A version without observations in the fit gets the value of those that it shares one with. The orchestrator's script on Opakapaka: 0.000388 twice and 1.0027 twice. Five mistakes made on purpose, all noticed.

Not changed: with the *same* unit in fit and `cfg`, and another value for each index in the fit, `init_from()` still writes the different values into a shared one, as for any other shared parameter. With #361 setup refuses that and says to give one value.

In the merge the tests of both sides stand at one place of `test-catchability-unit.R`: keep both.

## Results on the merge (11842971)

Whole suite: 227 files, 0 failures (56,777 checks from source; `test-mcmc-processes-v7.R` installed: 48, no failure). Extended: 5,395 checks, 0 failures, 9 skipped. `R CMD check`: the same 2 NOTEs. The four bundled models identical to d59695dd in objective, gradient, report, parameters, map and bounds. Of 13 mistakes at the merged places 12 were noticed; the tape of joint sampling with the configured instead of the full bias adjustment was not (penalised deviations beside other random effects). It has a test now, f5a7e038, in `test-bias-adjustment-v7.R`: this belongs to #361.

## Verified on the chain (baf9b88e, base 32078bb4)

* Whole suite with `NOT_CRAN=true`: 243 files, 59,837 checks, 0 failures, 45 skipped. From source `test-mcmc-processes-v7.R` stops with one error (16 checks, 3 skipped), as before; installed, its 48 checks pass and are the ones counted.
* Extended tests: 12 files, 5,390 checks, 0 failures, 9 skipped (library of opal 0.2.1).
* `R CMD check`: the same 2 NOTEs.
* The four bundled models on both engines and under both presets, and Opakapaka Laplace centred and penalised uncentred (objective and gradient), are identical to 32078bb4 to the last bit.
* Opakapaka table of the draft run again: B0 and standard errors as before to two decimals. Times and memory in the draft are now those of this head, one run each on an idle machine; the machine was slower than for the older numbers, which are not comparable. The simulations were not run again.
* Time of the new test files with three processes side by side: `test-average-catchability.R` 78 s, `test-average-catchability-phases.R` 96 s; alone 54 s and 63 s. The second is 3 s over the limit of 60 s, on this slower machine; not split.
* Mistakes made on purpose: 79 before the merge and 15 at the merged places, all noticed; not run again on this head.

## Verified after Gemini's points (b6490c87)

* Whole suite with `NOT_CRAN=true`: 55,793 checks in 218 files, 0 failures, 44 skipped. From source `test-mcmc-processes-v7.R` stops with one error (16 checks, 3 skipped) because it needs the installed package; with this version installed its 48 checks pass, and these are the ones counted.
* Extended tests: 12 files, 5,402 checks, 0 failures, 9 skipped (they need the library of opal 0.2.1).
* `R CMD check`: 2 NOTEs, no warning or error.
* The four bundled models and the Laplace and penalised fits of Opakapaka are identical to the base.
* Mistakes made on purpose: 28 new ones and the 11 of the last round (4 of these adapted to the changed code), all noticed. The 35 older ones were run on 8a8f9d67 and not again.

## Verified after the review (10afa7fa, frozen)

* Whole suite 217 files, 55,726 checks, 0 failures, 44 skipped (`test-mcmc-processes-v7.R` with this version installed: 48 checks pass). Extended 5,402 checks, 0 failures, 9 skipped. `R CMD check`: the same 2 NOTEs.
* The four bundled models identical to 4baf5353, and Laplace centred and penalised uncentred Opakapaka identical to 98fd6590, to the last bit.
* 11 more deliberate mistakes in the code of the review points, all noticed. The 35 below were run on 8a8f9d67 and not again.
* Joint posterior with bounds on q, small model, B0 at 5/50/95%: 1433/1675/1990 with `"no"`, 1436/1671/1970 with `"auto"`.

## Verified before the review (8a8f9d67, which has #302 at 1c0b6fcf merged in)

* Whole suite 217 files, 55,698 checks, 0 failures, 44 skipped. From source `test-mcmc-processes-v7.R` has one error, because it needs the loaded version installed; installed, its 48 checks pass, and the count has those. Extended 5,402 checks, 0 failures, 9 skipped. `R CMD check`: 2 NOTEs not of this branch.
* The four bundled models identical to 4baf5353 to the last bit; Laplace centred and penalised uncentred Opakapaka identical to 98fd6590 (one BLAS thread; with several the gradient moves by 4e-12 from run to run).
* 35 deliberate mistakes, all noticed. Three were not at first: the limit of the 0.2.0 engine when q is the only random effect, the start of the phases from `opal_fit(start = )`, the value of the setting in the message.
* Simulations and Opakapaka: `study/`, tables in the draft. With `sigma_r` estimated too, q outside the integral has slightly smaller errors of B0 (RMSE 0.319 against 0.328, 174 sets); help, ENGINE-SPEC and DESIGN say that there is little difference.
* `npo_swo` was not run with averaging, nor `wcpo_bet` and the others with random effects. `opal_parameter_names()` of the brief does not exist on this base.
