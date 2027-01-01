# #444, averaging over uncentred catchability: review of 8a8f9d67 (base 1c0b6fcf)

**One finding to settle before the pull request (S1, bounds in joint MCMC), two messages to correct. What opal calculates when it averages is right.**

## Should fix

**S1. In a model that averages, joint MCMC drops the bounds of q, and the user is not told where they look.** Joint sampling does not average: q is sampled like B0. But the
setting takes q out of the object's fixed effects, and with it its bounds. Small model with random recruitment, 12 years, no prior on q, bounds 5% either side of 0.00295,
`opal_mcmc(fit)` (2 chains, 300 draws each after warm-up):

| `average_catchability` | q: smallest, median, largest | B0: 5%, 50%, 95% |
|---|---|---|
| `"no"` | 0.00280, 0.00295, 0.00310 | 871, 992, 1141 |
| `"auto"` | 0.0000038, 0.00226, 0.00437 | 808, 1275, 27350 |

So a setting about the *fit* changes the posterior. It follows from how it is built, and with `laplace = TRUE` and in the fit it is right (an integral has no bounds). In joint sampling
nothing requires it. Where it is said: in the help of `opal_config()`, one half-sentence. Where it is not:
* `?opal_mcmc` says the opposite for every user: "fixed effects retain the object's bounds"; q is not named.
* `setup_average_catchability_bounds`: "have no effect, because opal averages over it". For joint sampling the reason is not true. Default bounds are dropped without any message.
* the draft has "Joint sampling samples q as before", and further down that it has no bounds. Only the second is so.

*I would keep the bounds of q in joint sampling* (the inputs can carry them beside `averaged`, and the sampler needs bounds for each element). If that is too much here: a message of `opal_mcmc()` with
`laplace = FALSE` when a model averages and q has bounds, its own or default ones, and a sentence in `?opal_mcmc`. Which of the two is a question for the project lead, since it decides a posterior.

**S2. The bounds message stays after its advice was followed.** With `priors(cfg, "catchability", ..., prior = "lognormal")` as it says, `opal_setup()` again says "To keep it in a range, give it a prior". Leave
that half out where q has a prior, or also give the call that removes the bounds (`lower = 0, upper = Inf`).

**S3. With several versions the call in that message names only the first one.** The sentence names 'early' and 'late', the call `version = "early"` with its start. Following it leaves the other without a prior. One call for each.

## Right, with what I ran

* **By hand.** A bare RTMB model of the same stock (its own walk, no function of opal), log q and deviations integrated out: three data sets, objective, B0 and SE equal to opal's in both units to 9
  digits (for example 1.50160655, 1015.554127, 344.1194). q also has an SE in both.
* **Both units.** Centred `"yes"` and uncentred `"auto"`: the same objective, B0 and SE. Centred without averaging is close (B0 1926.77 against 1926.83), uncentred `"no"` is not (1905.95).
* **Which q.** One of two indices, mirrored, with a label (the same fit as one version): averaged once. One fixed of two: stays at its value, the other is averaged. All fixed: nothing happens. A block without years, an index not in use or with a
  weight of 0: held, with a message; with a prior it is averaged, and its estimate is the median of the prior. Nothing informs any q: held, and the model is fitted without averaging.
* **Priors** count (SD 5: 1919.3 against 1926.8). `random = TRUE` with `"no"` is integrated too, as the help says.
* **Phases.** Four orders of B0, q and deviations: the same fit as without phases to 1e-6. Bounds of the user on q make no difference in them, as said.
* **`laplace = TRUE`** (`metric = "unit"`): runs, samples B0 only, and q is no column. 60 draws in each chain: no check of the posterior.
* **Outputs.** `opal_estimates()` and `opal_catchability()` give q; `opal_compare()` says that the objective is not comparable; `opal_profile()` over q stops with advice that works, over B0 runs; `opal_jitter()` has B0 only;
  `init_from()` goes both ways, also into the centred unit; save and read give the same estimates; a grid of `"auto"` and `"no"` runs; `simulate()` keeps q, with a prior too. `opal_data_weights()` refuses fits with random effects, as before.
* **Stored before.** An object and a configuration saved by a build of 1c0b6fcf (uncentred, random recruitment): the same objective and estimates, set up again without averaging. One of format 2 that is changed to `"uncentred"` averages, one of format 3
  without the setting does not. A user can hardly guess that, but the message of setup tells in the first case. Format 3 was in no release, so it concerns few.
* **Unchanged,** against a build of 1c0b6fcf, objective, gradient at two points and bounds to the last bit: Opakapaka and `io_yft` centred on both engines and uncentred without random effects; Opakapaka with random recruitment, centred and uncentred with `"no"`.
* **12 breaks**, each in a copy, with `test-average-catchability.R` (185 checks): all noticed.

## The study

His numbers agree with mine for #302, in size and order: with an index of every year no form stands out (his RMSE 0.317, 0.326, 0.316; mine 0.338, 0.349, 0.337, another model); with the last 15 years uncentred outside the integral is worse
(0.360, 0.518, 0.360; mine 0.311, 0.665, 0.310). The tables of the draft follow from `summary.txt`.

**`sigma_r` estimated.** I added that to my simulation (`review-sigma/`; 30 years, one index of every year, true value 0.6). Most data sets have no estimate then: 68 of 136 averaged, 71 centred, 96 uncentred outside the integral. In the 37 with one in every form the errors
of uncentred outside are slightly smaller (RMSE 0.805 against 0.888), but the mean difference, 0.05, is no larger than its standard error (0.06). That is what he found too. So "little difference" is fair, and the larger number without an estimate (his 6 against 2) deserves its
place in the help: it is the one clear difference.

## Text

Plain, and right but for S1. "Held at one value for all of them ... it gives weight to the deviations that suit that value" explains it well. The section has become long: seven points on what happens. The two that a user has to act on,
bounds and MCMC, could come first. An example that is more than `"no"` is missing from the help of `opal_config()` (the one of `setting()` is fine).

## Not checked

The whole suite, extended tests, `R CMD check`; the fits of the study and Opakapaka with averaging (not run again); `opal_baseline`, `wcpo_bet` and npo-swo; random initial deviations; two parameters averaged with hyperstability estimated; tuning of `sigma_r`; the merge with #361.
