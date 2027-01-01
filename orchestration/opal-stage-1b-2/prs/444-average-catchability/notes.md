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
6. In a model that averages, joint sampling (`opal_mcmc()` without `laplace = TRUE`) has no bounds on q, because the object does not have them. Without bounds that matter the density is that of `"no"`.

## To do after the merge with #361 (`tmp-361-bias-adjustment`)

* A test that a q that the user made random is drawn from its prior, and one that an averaged q is not, with a prior (the second is here already). Today `simulate()` stops for a random q with a prior of the user.
* Both branches change `.opal_engine_terms()`; the line of this one (`.opal_keep_averaged()`) has to stay before the priors.

