# #301 C3, review A: are the draws right?

Head 91f34d61 against 4802247b, both installed, R 4.6.2, SparseNUTS 1.0.2. Nothing in opal was changed.

**Result: yes.** Nothing blocking. The density, the Jacobian of the bounds, the Laplace marginal, the bias adjustment
and the check of draws are right in every case tried, and 0.2.0's engine gives the same draws as before.
Three things should be fixed: one failure that is older than this branch, one sentence of the help, and gaps in the tests.

## Findings

### Should fix

*(Corrected at the check of the fixes, F1: this holds for B0, not for every parameter.)*
**A1. With a bound on one side only, sampling fails, and the message does not say why (both engines, older than this branch; #406).**
`parameter_values(cfg, "B0", lower = 4500, upper = Inf)`, or no lower bound, then `opal_mcmc(x)`:
"MCMC failed; previous results retained: Failed to run chains in serial. Investigate model correctness outside of this function."
The same with seven estimated parameters of which only B0 has one bound.
Cause: the start is read on the unbounded scale. For a lower bound the chain starts at `lower + exp(start)`, here log B0 of about 5,000.
The new help says that the warm-up brings the chains back; here it cannot.
With `init` given on the unbounded scale the same models sample, and the quantiles are right (table below).
*Possible repair:* opal gives the starts on that scale: `qlogis((x - l) / (u - l))`, `log(x - l)` or `log(u - x)`, with the share held just inside 0 and 1.
Tried from outside through `init` on Opakapaka (fit at log B0 = 8.41), one chain of 40 + 10:

| | log B0 at draws 1, 20, 50 | log density at draw 1 |
|---|---|---|
| as it is | 21.995, 21.996, 21.90 | -7270 |
| starts transformed | 8.414, 8.490, 8.419 | -1730 |

It is a few lines in `opal_mcmc()` and would cover most of #406. Before it is built: what `x$mcmc$inits` then holds, what a user's own `init` means,
a parameter that lies at its bound. If it stays out of this pull request, the help and an error of opal's own should name the one-sided case.

**A2. The help on `laplace = TRUE` with other metrics is wrong for any model with a finite bound.**
It says that SparseNUTS "then optimises first, without the bounds". `opal_mcmc(fit, laplace = TRUE, metric = "dense")`, and "diag" and "auto",
stop with "Bounds are only allowed for 'unit' or 'stan' metrics". They work only if no estimate has a finite bound. Say so in the help; the pull request text
("The other metrics optimise first") needs the same.

**A3. Five of my breaks are not noticed by the tests** (list below). The code is right in all five: seen by running it for the initial ages, the initial deviations and the penalty, by reading for the other two.
* the b of the **initial ages** stored with the draws is not used (`.opal_draw_inputs()`): only recruitment has a test with another b. On Opakapaka it moves the mean spawning output by up to 4.5%;
* no warning for a weight on compositions, on the initial deviations, or on the penalty (`.opal_tempered_terms()`), three breaks;
* a draw that gives an *error* on the tape is passed instead of judged in plain numbers (`.opal_draw_functions_v7()`).

### Nits

**A4.** "The mcmc check failed; results are retained." is all a user reads, with 1 bad draw of 600 as with 600 of 600, and `summary()` adds nothing.
The number of bad draws and the most frequent reason are in `x$validation$mcmc$metrics$biology$failures`. As on 0.2.0's engine; one more sentence would do.

**A5.** Draws that went through `opal_as_tmbfit(x$mcmc)`, which the refusal of the object recommends, lose their owner and their b. `opal_attach_mcmc()` then takes them for a model
with another b and records that model's b. The help excuses "a matrix or an array"; it should name this too. In the same way a stored record that somebody edited
(samples, or a b of length 1) is accepted, because `opal_attach_mcmc()` does not look at `payload_id`.
And the other way round, an object of 0.2.0's engine accepts draws stored on the new engine when the names are the same (B0 and q estimated).

**A6.** Every failing draw is judged twice, the second time in plain numbers. In 1,118 draws the reasons never differed, so this costs time only:
by the notes' 180 ms a draw, 2,000 failing draws of `io_yft` would take about 6 minutes. Judging again only after an error or a value that is not finite would do.

## What was checked

**1. Density.** What the sampler gets against the engine's terms in plain numbers, at 8 points each up to 0.4 from the start; the gradient against differences along random directions:

| Model | Largest relative difference, value | gradient |
|---|---|---|
| shared and fixed deviations (legacy); random; random with one fixed; several versions and partitions (2); Opakapaka (127) | 1.1e-14 | 2.6e-8 |
| bounds on neither, one or both sides, by element | 9.5e-15 | 1.2e-10 |
| weights 0.5 (priors), 0.3 (index), 2 (recruitment) | 1.6e-15 | 1.1e-10 |
| `prior_mapped_only = FALSE`, one point | 0 | - |

Against the model written by hand in the tests, away from the cap: 4e-13 at 38 points, and 4e-14 at 300 draws with b = 1, 0.3, 0, 0.6, 1.

**Jacobian.** The stored `lp__` is the log density plus the sum of `log((x - l)(u - x) / (u - l))`, to all digits printed. One parameter with a known truncated normal posterior,
standardised quantiles 5, 50, 95%; Monte Carlo error of the mean 0.010 to 0.024:

| Bounds | sampled | exact |
|---|---|---|
| both | -0.944, -0.242, 0.328 | -0.949, -0.255, 0.325 |
| lower only (`init` by hand) | -0.883, 0.179, 1.737 | -0.883, 0.184, 1.720 |
| upper only (`init` by hand) | -1.820, -0.440, 0.286 | -1.844, -0.450, 0.305 |

**Own sampler** (random-walk Metropolis in plain R on the hand-written model; B0, q, five random deviations, the b above). z = difference over its Monte Carlo error, over all seven parameters:

| | largest abs(z), means | SDs | 5, 50, 95% quantiles |
|---|---|---|---|
| small catches, 20,000 draws of opal, 400,000 of mine | 0.7 | 1.7 | 1.5 |
| catches near the limit, `adapt_delta` 0.99, 10,000 draws | 1.3 | 1.9 | 1.9 |

Shorter runs first gave values of z up to 3.0 for three deviations. The longer runs, with other seeds, do not repeat them.
Near the catch limit the default settings gave 147 divergences in 4,000 draws, and log B0 was slightly high (z = 2.2). `opal_check()` counts them and fails the chain. That is the wall of #351.

**2. Laplace.** B0, q and two random deviations. Minus the log marginal differs from an integration over the deviations by 0.005 to 0.013 at six points, so the approximation is good here. Posterior from 1,400 draws, against a grid over the marginal:

| | grid | sampled | MC error |
|---|---|---|---|
| log B0, mean and SD | 6.787, 0.346 | 6.786, 0.345 | 0.011, 0.011 |
| log q, mean and SD | -0.0098, 0.0651 | -0.0082, 0.0649 | 0.0023, 0.0019 |

The chains start at the fit when there are no bounds. The record has the fixed effects only (`parameter_scope` "active"), `settings$metric` "unit" and `metric` "stan". The check fails with a clear reason; `opal_posterior()` stops.

**3. Bias adjustment.** The b of the model is in the record; `opal_posterior()` uses the b of the draws, for recruitment (by hand, all digits printed) and for initial ages (9e-16).
A model whose b, steepness, sigma_r, natural mortality, prior, bound or data changed refuses stored draws. The warning for b below 1 comes once.

**4. Check of draws.** Tape against plain numbers for five models, 1,118 different draws with SDs of 0.02 to 4, of which 58 lie within 1e-15 to 1e-2 in log B0 of the point where the check changes. The tape was made
at the first draw, at a failing draw and at the last one: no draw judged otherwise, no reason different. Draws piled up at a bound: none beyond it, none refused.
A real chain near the limit: largest rate 0.78, no draw refused.

**5. What belongs to what.** Refused: draws of another point of a profile, of 0.2.0's engine, reordered columns, the user's labels as names. Kept: after a refit. With `thin = 5` and an odd warm-up the draws,
their numbers and their chains are right. Labels skip fixed and pinned deviations. Posterior means of seven reported quantities equal those of the plain engine to 7e-15.

**6. 0.2.0's engine.** 13 calls on both commits (joint, random, unit, Laplace, dense, diag, sparse, with and without bounds and optimisation; default check and posterior on a mock sampler).
Every call that worked before gives identical draws. The two that failed before and work now are Laplace with "unit" and with "dense", the latter without bounds.
"sparse" with `skip_optimization = FALSE` fails on both.

**7. Tests.** 25 breaks against `test-mcmc-draws-v7`, `test-spec-301-mcmc`, `test-mcmc-v7`, `test-lambdas`, and two of them also against the older files. 17 noticed there, 2 only by `test-assessment-tools`
(warm-up kept, order of chains), 1 changes nothing (start of the Laplace chains: the two values are the same), 5 not noticed (A3).
Unbroken code passes; the test with chains in processes of their own ran.

## Not checked

`io_yft` sampled or timed; a long posterior of Opakapaka; memory (#411); more than two processes; the whole suite and the extended tests; draws stored by another version of opal; Windows.

# Check of the fixes, fe397bf9

**One fix has to change (F1). All the rest is right.**

**F1, should fix: `mcmc_one_bound` refuses models that sampled correctly before, on both engines.** The mistake began with my A1: I had tried B0 only and wrote that sampling fails with a bound on one side.
It fails where the misread start is impossible (log B0 of 7 becomes `lower + exp(7)`). With a parameter near 0 the start is only shifted, and the chain works.
Seven parameters, legacy preset, one chain of 50 + 20:

| One bound missing | 91f34d61, both engines | fe397bf9, both engines |
|---|---|---|
| B0, no upper bound | fails | refused |
| catchability, no upper or no lower bound | samples | refused |
| recruitment deviations, no upper or no lower bound | samples | refused |

And the draws were right: log q with a lower bound only, 0.2.0's engine at 4802247b, standardised quantiles 5, 50, 95%: -0.208, 0.512, 1.859 against -0.220, 0.499, 1.868 exactly (error of the mean 0.022).
At fe397bf9 the same call stops. So the rule "same draws for every call that worked before" is broken here.
*Proposed:* do not refuse. Let it run, and when the sampler fails and some parameter has one bound, put this advice into the warning "MCMC failed", with the names. The help then says "can fail to start".
By reading, not tried: the error also ends `opal_grid_mcmc()`, which catches `mcmc_nothing_estimated` only, so the draws of the members before it are lost. A failure inside the sampler is a warning and the grid goes on.

| Asked | Result |
|---|---|
| A2 | Refused before sampling with a clear text, both engines; without bounds and with `skip_optimization = FALSE` "dense" gives the draws of `dev` |
| A3 | My five breaks are all noticed now |
| A4 | "1 of 60 draws fail ...; the first is draw 7: ...", also with 60 of 60, both engines. Laplace draws: "not checked", with the convergence table |
| A5 | Draws of the new engine are refused by 0.2.0's; its own still go between its objects; the help names `opal_as_tmbfit()` |
| Density | Seven kinds of model, 6 points each: value, gradient and bounds identical to the last bit to 91f34d61. Draws too: joint and Laplace, in one process and in two, and also when the table `outputs` asks for numbers and recruitment |
| `opal_posterior()`, small model with random deviations and b = 1, 0.5, 0, 1, 0.7 | All seven quantities against the walk by hand in plain R, draws 5, 2, 6 in that order: means, SDs and quantiles to 2e-16. Draw 4 of two chains of three is chain 2, iteration 1. The hand-written walk has no recruits after the last step: that row was not compared |
| By partition (4 partitions, two biologies) | Spawning output, unfished output and both depletions, static against the equilibrium of the same partition, from the numbers at age of a single draw: 1e-13. Parts add to the total; numbers of ages 2 to 4 and recruitment too |
| Columns and times | Those of R44, summary in place of value and se. Quarterly: 2001.00 to 2003.00, nine values for eight steps |
| Other table after sampling | `opal_update(y, outputs = )` keeps the draws unchanged |
| Counts and seeds | `seed = 1e5` equals `100000L` and not `1`; 42 as before; `num_samples = 1e5` with `thin = 100` stores 1,000; 0, 1.5, -1 and "10" are refused by name, both engines |
| 0.2.0's engine | The 13 calls again, against 4802247b: every one that worked there gives identical draws, check and summary. None of the 13 has a bound on one side only: see F1 |

Not checked: S1 (a chain process that dies), the grid, `opal_multistart()` and standard errors of #303, the whole suite, `io_yft`, `vulnerable_biomass` by partition.
