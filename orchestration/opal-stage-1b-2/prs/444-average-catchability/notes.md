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
2. Bounds of the user: `.opal_default_averaged()` asks `.opal_default_catchability()`. The level of the index (two walks) is calculated only where the start and the prior do not explain the bounds. Known gap: after `init_from()` into a configuration without a prior on an uncentred q, the rule for the start has another B0, so default bounds are taken for the user's and the message comes without need (tried on the small model; with the default prior it does not come).
3. Phased refit with a start: the phases before the last begin from the object without its fit, on the new engine. Older than this branch, the deviations had it too; named in the draft and in NEWS. Without `start`, and on the 0.2.0 engine, as before.
4. Waits for #361.
5. Advice: `.opal_fix_calls()` for a held value; one call of `priors()` for all versions that share a value; `weights()` where priors have no weight, with the warning that this is for all of them.
6. `.opal_average_acts()` decides for the 0.2.0 engine.
7. Chains: moved only for `init` "auto" and "last.par.best"; "starting" without a fit; equal bounds are left to the sampler, which stops at them as without averaging.
8. OPEN-ITEMS (orchestrator).
9, 10. Done. An `average_catchability` in a configuration of format 2 is kept.
Questions 1 and 2: done; the rule in `opal_compare()` is `average_catchability`, "yes" or "no" as the fit did.

The tests are now in two files with a helper file, because one took 61 s.

## Trial merges (2027-01-01, thrown away)

With `361-bias-adjustment` (6ca2df7c) eight files conflict. From #444: `R/opal-mcmc.R` (bounds and start of joint sampling beside `target$x`), `R/opal-phases.R` (`summary()` has to ask `.opal_phase_random()`), `R/opal-sensitivity.R` (the sentence about `"no"` in the error of a profile), `R/opal-compare-engines.R` (the new rule beside `.opal_curve_forms()`). From #302: `R/init-from-names.R`, `R/opal-legacy.R` (`init_from()`, conversion beside the bias adjustment), `R/opal-setup.R` (list of messages). Both: `dev/ENGINE-SPEC.md` (table of decisions). With `dev` 09672bb7 alone only the phases and sensitivity files.

Not a conflict in the text, but to do then: `.opal_phases_named()` and `.opal_phases_check_random()`, which came with #301's readable names, take every random effect for one that has to wait for the last phase. They need `.opal_phase_random()`, else `opal_phases()` refuses an averaged q in an early phase.

## To do after the merge with #361 (`tmp-361-bias-adjustment`)

* A test that a q that the user made random is drawn from its prior, and one that an averaged q is not, with a prior (the second is here already). Today `simulate()` stops for a random q with a prior of the user.
* Both branches change `.opal_engine_terms()`; the line of this one (`.opal_keep_averaged()`) has to stay before the priors.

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
