# #300 likelihoods: design note (final, 2026-12-24)

**All four questions are decided (section 10).** The code starts when #298 part 1 (PR 402) is merged and Gemini's findings on part 2 are in.

No package code exists for this yet. "Spec" is `dev/ENGINE-SPEC.md` at `299-engine-core` (6985d453); R numbers are its rules. A claim is marked **[ran: name]** (checked by me on 2026-12-24 with R 4.6.2, RTMB 2.0, TMB 1.9.25, RTMBdist 1.2.1; the script is `checks/name.R` beside this note, its output `checks/name.txt`, and `checks/run.R` reruns all), **[recorded]** (measured by others, in the job folders) or **[proposed]**; everything else was read in the spec or the code. Sections 1, 2 and 10 need no R.

Words used: *n* is the sample size the likelihood uses, after `n_cap` and `var_adjust`; it is rarely a whole number. *a* is `add_to_comp`. *theta* is the overdispersion parameter of the Dirichlet and the Dirichlet-multinomial (DM). A *residual* is a one-step-ahead residual: where an observation falls in the distribution that the model gives it, given the observations before it, on the scale of a standard normal.

## 1. Decisions

| Subject | Decision (all by the user) | Date | Where | What the code must do |
|---|---|---|---|---|
| One function per likelihood | The same function fits, simulates and gives residuals | 2026-12-22 | R7, R52 | Three branches in one function; no second build "for a purpose" |
| Unrounded DM | Default preset: counts as given, as Stock Synthesis (SS3). Legacy preset: rounded by largest remainders | 2026-12-22 | R56 | Own density, valid for fractions |
| DM form | Saturating form (SS3 `CompError` 2) | 2026-12-15 to 17 | section 6 | Concentration theta x p |
| `add_to_comp`, scale | Added to proportions, not numbers (default preset) | 2026-12-18 | R32, #352 | Prediction: `(y / sum(y) + a) / (1 + n_bin a)`; legacy `(y + a) / sum(y + a)` |
| `add_to_comp`, side | Multinomial and Dirichlet: data and prediction. DM, default preset: prediction only | 2026-12-22 | R54 | Data side is in the tables already; the help and the converter notes state the difference from SS3 |
| `tails` | `"accumulate"` is the default; `"truncate"` drops fish outside the range on both sides; legacy keeps the 0.2.0 rule, with a warning | 2026-12-23 | #380; CONFIG-SPEC 5.10 | Data and `schemes` do it (#298); #300 tests it with 5, 15 and 30% of the fish outside |
| Order of the sample size | Fish inside the range, then the cap, then the divisor: `n = min(fish, n_cap) / var_adjust` | 2026-12-23 | CONFIG-SPEC 5.10 | Done in `composition_records$n`; no likelihood repeats it |
| Prior of a shared value | Default: once. Legacy: once per element for an imported model, once when the user's own verb shares it | 2026-12-22, -23 | R57 | Section 7, gap 1 |
| Fixed deviations | They leave the penalty; tied ones count once. A deviation fixed at 0 has bias adjustment b = 0; fixed at another value it keeps its b; a profile does not change b | 2026-12-22 | R33, R35 (#361, after #300) | #300 has 0.2.0's density over all deviations until #361; b comes from the tables |
| Weight of `log(sigma_r)` | The objective does not change; one optional function beside `opal_bias_adjust()` | 2026-12-23 | #377 | Nothing in the engine |
| Residuals: whole fish | New rule under both presets: `floor(n + 0.5)` fish, largest remainders | 2026-12-22 | R7, R56 | No branch on the preset |
| Simulated data: whole fish | Under both presets every fractional n is rounded up or down at random, with its fraction as the probability; reproducible with the seed. Replaces `floor(n + 0.5)` for simulation only (Q2, option D) | 2026-12-24 | here and STATUS; to R7, R54, R56, 13.1 and 13.2 in the documentation commit | `size = floor(n + runif(1))` in the simulation branch only; the fit draws no random number |
| Residual tests | Every count of small samples against its exact range; `method = "cdf"` is not used | 2026-12-24 | STATUS only | Sections 4 and 8 |
| Statistics before speed | An optimised form equals the plain form | 2026-12-22 | R30, R55 | Plain forms first, kept in the tests |
| Dirichlet with empty bins | Likelihood, default constant and `add_to_comp` unchanged; setup message; pooling is left to the user. Residuals of bins with a concentration below 1e-4 blank, with the reason | 2026-12-24 | here and STATUS; to 13.2 and CONFIG-SPEC's messages in the documentation commit | Q1 |
| Residual of a sample with n below 1 | None, and the user is told. From 1 up: the nearest whole number | 2026-12-24 | here and STATUS; to R7 and 13.2 | Section 4.3; count samples, not cells |
| Residuals of fits with random effects | All, exact, by default; expected time before the start, progress, arguments for fleets or years with the same numbers for the residuals calculated. No fast approximation; no parallel running for now | 2026-12-24 | here and STATUS; to R7 in the documentation commit | Section 4.5 |
| Weights (lambda) in simulation and residuals | Followed: SD / sqrt(lambda) for normal terms, n x lambda fish for the multinomial. Dirichlet and DM unweighted, with a warning that names them. Lambda 0: no residual, simulated unweighted with a warning | 2026-12-24 | here and STATUS; to 13.2 in the documentation commit, and #363 | Section 5, "Weights" |

**Where the spec and the records differ, or something is missing.** These five are corrected in ENGINE-SPEC in #300's documentation commit and listed one by one in its PR text.

1. R7 says `oneStepPredict()` runs once for the whole-count cells and once for the Dirichlet cells, which get "proportions". The work on #393 shows more is needed: logits for the Dirichlet, a separate call for the index, and repeated longer calculations for outliers (section 4).
2. The #300 row of section 12 lacks the decision of 2026-12-24 (exact ranges, no `cdf`). It names the help texts for `add_to_comp`, but not the converter notes, which R54 also gives to #300.
3. R7 says the observations are marked "at the top of `engine()`". In #299 `.opal_engine()` marks nothing; the objective around it must, and it must evaluate the density of the deviations before it calls the walk (4.2).
4. The review text behind Q1 wrote `tails = "pool"`. There is no such value. Pooling is `min_size` and `max_size` with `tails = "accumulate"`. It removes empty bins at the ends, but not in the middle.
5. Section 13.2 asks what happens to n below 0.5 "with #363", and to weights "before #363". Both also decide what residuals are, which is #300. They are needed earlier than the spec says.

One decided rule is not in the code yet: the prior of a shared value (R57; section 7, gap 1). It comes in #300's first commit and is named in the PR text, because #298 was reviewed without it.

## 2. Each term of the objective

The objective is the sum of seven reported terms, each already multiplied by its lambda: recruitment, initial recruitment, prior, penalty, index, length composition, weight composition. Each is a negative log-likelihood. A lambda of 0 makes the term exactly 0, also where the term itself is infinite.

### 2.1 Index

One distribution: normal on the log scale.

    log pred = log(1 + c * creep_step) + omega * log(V) + log q
    sigma    = sqrt(sd_log^2 + tau^2)
    term     = log(sigma) + 0.5 * log(2 pi) + 0.5 * ((log value - log pred) / sigma)^2

* *Observation:* the log of the index value, unscaled.
* *Constants:* all kept. It is the density of the *log* index: the density of the index itself has a further `log(value)`, which depends on data only and does not matter for estimates or AIC on the same data. `log(sigma)` must stay, because tau can be estimated.
* *Presets:* under the legacy preset the predictions of one q version are centred: `log(mean(exp(log pred)))` is subtracted before `log q` is added (R37). #300 has this form only; the uncentred one comes with #302.
* *0.2.0:* `get_cpue_like()`, same value. V already contains 0.2.0's 1e-6, so nothing is added here.
* *Source:* inherited from `sbt` (Darcy Webber, Quantifish, for CCSBT), as the credit inventory has it.

### 2.2 Length and weight compositions

Prediction, the same for all three distributions: numbers at age of the accumulator, times the age-length key, summed to the sample's bins, divided by the sum, plus the constant (R32). It sums to 1. Weight compositions differ only in the bins.

With p the prediction, x the counts used (sum n), o the observed proportions:

| | Multinomial | Dirichlet-multinomial | Dirichlet |
|---|---|---|---|
| Log density | `lgamma(n+1) - sum(lgamma(x+1)) + sum(x log p)` | `lgamma(n+1) - sum(lgamma(x+1)) + lgamma(theta) - lgamma(n+theta) + sum(lgamma(x + theta p) - lgamma(theta p))` | `lgamma(A) - sum(lgamma(A p)) + sum((A p - 1) log o)`, `A = n theta` |
| Observation | n times proportions, constant included; not rounded | default: n times proportions, no constant, not rounded. Legacy: constant added, then whole fish; n is then whole, and a sample that rounds to 0 fish is left out | proportions, constant added once (default) or twice (legacy) |
| Effective sample size | n | `n (1 + theta) / (n + theta)`: at most 1 + theta | about `n theta + 1` |
| 0.2.0 function | `get_length_like()`, `get_weight_like()` with `.opal_dmultinom()` | the same with `.opal_ddirmult()`; always rounded | the same with `RTMBdist::ddirichlet()` |
| Differs from 0.2.0 (default preset) | constant on proportions | constant on proportions and prediction only; unrounded | constant on proportions, once in the data |
| Source | as in 0.2.0 (`sbt`); SS3 | Thorson et al. (2017); SS3 `Comp_logL_Dirichlet`; the form goes back to Candy (2008), as cited by later papers (not read) | 0.2.0; the plain Dirichlet density |

* *theta* is estimated as `log theta`, bounds -9 to 9, prior lognormal with median 1 and SD 2 by default. The prior is evaluated on the log scale, as a normal, so no Jacobian belongs there.
* *Constants* are all kept. **[ran: densities]** On whole counts the DM equals `RTMBdist::ddirmult()` to 2e-12 for theta from 0.01 to e^9, both discrete forms sum to 1 over all samples of 3 fish in 3 bins, and the DM tends to the multinomial, constants included, as theta grows.
* *When values can be compared.* The multinomial and the DM are comparable (AIC) when they see the same counts: whole fish, same n, same bins. With fractional n neither is a probability: over all real counts that sum to n, the two-bin multinomial formula integrates to 0.36 at n = 0.5, 0.81 at 2.5 and 0.99 at 10.5 **[ran: densities]**. The value then serves for estimation, and the comparison is approximate, worst at small n. The Dirichlet is a density of proportions and is **not** comparable with the other two. Nor are two fits that differ in `n_cap`, `var_adjust`, `tails`, bins or `use`: the constants and the data change. Under the legacy preset the DM's data are rounded and the multinomial's are not. The help of `weights()` should say this in two sentences.

### 2.3 Recruitment and initial-age deviations

    term = sum over deviations of [ log(sigma_r) + 0.5 log(2 pi) + 0.5 (z / sigma_r)^2 ]

* `z` is on the log scale of recruitment. `sigma_r` is estimated as its log; `log(sigma_r)` must stay in the term. The bias adjustment b does not enter here: it shifts recruitment in the walk (`exp(z - 0.5 b sigma_r^2)`).
* For #300 the sum runs over all of `rdev_y` and `init_rdev_a`, fixed ones too, as `get_recruitment_prior()` in 0.2.0. #361 replaces it by R33. This order is right, but until #361 a default-preset fit with fixed deviations and an estimated `sigma_r` still pulls `sigma_r` down. The notes of #300 must say so.
* Source: Methot and Taylor (2011) for b; the density as in 0.2.0.

### 2.4 Priors

| Prior | Term (negative log of) | On what scale |
|---|---|---|
| `normal` | normal density | the engine's parameter; natural-scale mean and SD are converted once, in setup |
| `student` | t with 3 degrees of freedom, divided by the scale | as normal |
| `lognormal` | for a parameter estimated as its log: normal density of the log. For one estimated as itself: lognormal density | so the first has no `1/x`, the second has it |
| `beta` | beta with mean and precision (`dbeta2`) | parameters estimated as themselves only |

* No Jacobian is added anywhere, as in 0.2.0. This is consistent: a prior is a density of the quantity that is estimated. Moving a parameter from its log to its natural scale would change what "lognormal" keeps.
* All constants are kept, so a prior on a fixed parameter shifts the objective but not the fit (`prior_mapped_only` removes it).
* Shared values: R57. Worked effect **[recorded]**: a prior SD of 2 counted for 3 or 4 fleets acts as 1.15 or 1.0.
* 0.2.0: `evaluate_priors()`, from `sbt`.

### 2.5 Penalties

The walk returns one total: the catch that cannot be taken, one term per removal event, and that of the initial state (R26 to R29). #300 multiplies it by its lambda and adds nothing. It reads the largest harvest rate at age under the default preset, the sum of fleet rates under legacy. Source: `posfun` of AD Model Builder; smooth form from the TMB discussion kaskr/adcomp#7. Its scale is open (#351), so no test may store a value of it as final.

## 3. One function in three uses

**[proposed]** One density per distribution, of one sample. All have the same arguments:

    density(x, p, record, theta, constants, p_draw)      # log density, one number

| Argument | Content |
|---|---|
| `x` | the sample's part of the flat observation vector; its class says which use this is |
| `p` | prediction, constant included, sums to 1 |
| `record` | n, the cells to use and `log_norm`; the whole number of fish (`size`) |
| `theta` | on its natural scale; not used by the multinomial |
| `constants` | the scale of `x`, see "logit" in section 4 |
| `p_draw` | prediction before the constant, for simulation only (section 5) |

| Class of `x` | Use | What the function does |
|---|---|---|
| ordinary numbers | fit, profile, MCMC, standard errors | formula of section 2 on the cells above 0 |
| `simref` | `simulate()` | draws `size` whole fish, or proportions |
| `osa` | residuals | product of the distributions of each bin given the bins before it |

* **Marking.** `index_obs` and `comp_obs` are copied to local names and marked once each with `OBS()`, after the density of the deviations and before the walk. `OBS()` finds a vector by the name it is called with, so the call needs the bare name. Records then take their positions. **[ran: simulation-mixed]** One flat vector with multinomial and DM samples simulates correctly (whole fish, totals right, the simulated data follow the simulated deviations) and gives right residuals.
* **Names.** `simulate()` finds a marked vector by its name in *every* function that is running, and evaluates an unused argument of that name. In a function with an unused argument `y`, a model whose observations are called `y` gave other draws for the same seed **[ran: simulation-size]**. So the names `index_obs`, `comp_obs`, `rdev_y` and `init_rdev_a` are not used for arguments of functions that call `simulate()`.
* **The bin-by-bin form** is written once, for whole counts (binomial, beta-binomial) and once for shares (beta). Fits without random effects use the same functions for their exact residuals, instead of 0.2.x's separate `.opal_composition_pit()`.
* **Not taken from packages.** RTMB's multinomial takes the size of a residual sample from the sum of the counts. That sum moves while a count is varied, so the size is wrong; ours is fixed data. `RTMBdist::ddirmult()` has no residual form and refuses fractions.
* **A user's own form (#384).** A likelihood entry in the form registry names one function with the arguments above, and states: the kind of data (whole counts, proportions, a continuous value), whether it has a theta, and whether empty cells contribute 0. The engine calls what the entry names. If the form has no residual branch, `opal_osa()` leaves those residuals blank and says why; if it has no simulation branch, `simulate()` stops and names it. #300 writes its three distributions as such entries. The way for users to register one comes later.

## 4. Residuals from the start

### 4.1 The unit

A residual needs a distribution with a list of possible outcomes. For counts these are whole fish: 0, 1, ..., up to the fish that the earlier bins left over. So a composition with fractional n has no exact residual of its own. By decision its residual is that of a *rounded copy*: `floor(n + 0.5)` fish, divided over the bins by largest remainders, evaluated at the fitted parameters. For n of 20 or more the copy is close to the data. For n of a few fish it is coarse, and the residual mostly shows the random draw within the range. `opal_osa()` should state the number of samples with fewer than 5 fish. **[proposed]**

A count has a *range* of residuals, from the probability of fewer fish to that of this many or fewer. The residual is a random point in it (fixed seed). Tests check the range, not the point. No density over the real numbers is used for counts.

### 4.2 Method by distribution

| | Without random effects | With random effects (Laplace) |
|---|---|---|
| Index | `(log value - log pred) / sigma`: exact, no cost | `oneStepGeneric`, integration over the value; a residual beyond 2 is repeated with longer reach until two agree to 1e-3 |
| Multinomial, DM | exact sums of the binomial or beta-binomial over 0 to the fish left; seconds | `oneStepGeneric` with `discrete = TRUE`: a sum over whole fish, never a spline; at least one step beyond the largest count of any sample |
| Dirichlet | `pbeta()` of the bin's share of what is left; exact | `oneStepGeneric` on the logit of that share, `splineApprox = FALSE` |

Reasons:

* **Not `cdf`.** With one random effect of SD 1, an exact residual of 0.5 comes out as **[ran: residuals-index]**:

| Index SD | `oneStepGeneric` | `cdf` | same, effect enters by a curve: `oneStepGeneric` | `oneStepGaussianOffMode` | `cdf` |
|---|---|---|---|---|---|
| 0.02 | 0.50 | 1.34 | 0.48 | 0.83 | 1.32 |
| 0.2 | 0.50 | 0.70 | 0.45 | 0.83 | 0.70 |
| 0.5 | 0.50 | 0.52 | 0.51 | 0.80 | 0.61 |
| 2 | 0.50 | 0.50 | 0.51 | 0.51 | 0.49 |

  `oneStepGaussianOffMode` is fast and exact only while everything is normal. What remains in `oneStepGeneric` (0.45 for 0.50) is the Laplace approximation, which the fit itself uses.
* **Counts are right to the Laplace error.** All 19 samples of 1, 2 and 3 fish in 3 bins, after a first sample of 3, one random effect of SD 1: the ends of the range differ from numerical integration by at most 8e-4 (multinomial) and 1.5e-3 (DM) in probability **[ran: residuals-counts]**. The same for the full sum and for the walk outward from the observed count. #393 found at most 4.7e-3 in a stress case **[recorded]**.
* **Dirichlet on the logit** because the density of a share can be infinite at 0 and 1. A residual is the same on any increasing scale.

### 4.3 Special cases

| Case | Rule **[proposed]** |
|---|---|
| Order of bins; last bin | From small to large; the last bin is what is left and has no residual |
| Bins after the last fish | Only 0 is possible: no information, blank, not counted |
| Bin with 0 fish while fish are left | Ordinary residual, range starting at probability 0 |
| Largest count of a sample; all fish in one bin | The upper end is probability 1. The sum must run past the largest count, or this bin is wrong (the fault found last in #393) |
| Impossible counts (more than the fish left) | Log density -1e6, computed at count 0. Not `-Inf`: the search for the random effects then fails |
| `tails` | Nothing special: the bins are those of the record, after pooling or dropping |
| Multinomial or DM sample with n below 1 (after `n_cap` and `var_adjust`) | No residual (user, 2026-12-24). A share of a bin has variance `p (1 - p) / n` under the multinomial and `p (1 - p) (n + theta) / (n (1 + theta))` under the DM: both exceed `p (1 - p)`, the most that any proportions can have, exactly when n < 1. Such an n is a weight and not a distribution. An n within 1e-9 of 1 counts as 1 |
| The same, what the user sees **[proposed]** | One message per call of `opal_osa()`: "{a} of {b} length samples and {c} of {d} weight samples count as less than one fish (after n_cap and var_adjust), so they have no residual; together they hold {x}% of the sample size. The fit still uses them." In the table `include = FALSE` with the reason "sample size below 1"; the count by fleet in the printed summary; the same in the caption of `plot_osa_residuals()` and `plot_osa_sdnr()`. Counts and percentage are of the multinomial and DM samples, with the sizes that the residuals use (weight of a multinomial included; the message then says "after n_cap, var_adjust and the weight"). When no sample is left, the table has rows with `include = FALSE` only, with this message, and there is no error |
| Dirichlet with n below 1 (settled 2026-12-24) | Has residuals. It does not count fish: a share has variance `p (1 - p) / (n theta + 1)`, below `p (1 - p)` at every n, so the reason above does not hold |
| Far outliers | Computed from the smaller tail, so 8 is reported as 8; beyond the reach of the calculation, blank with a reason |
| Failure of the inner search within a sum | Blank with a reason. A failed point must never be skipped silently: #393 saw a finite wrong value |
| Dirichlet bin with expected concentration below 1e-4 | Blank with a reason, also without random effects, see Q1 |
| Other data | Observations of other series are held at their values, as in 0.2.x. A composition residual is therefore "given all indices" |

### 4.4 What comes from #393, and what follows by itself

* Taken over: the bin-by-bin functions, -1e6 for the impossible, the logit, the outlier rule for the index, the smaller-tail calculation, and handling of RTMB's stop when every residual fails.
* Follows from the design: the sample size is data; no full build for residuals; no global switch for the scale, since the residual build states it.
* Trap **[ran: residuals-trap]**: `RTMB::oneStepPredict()` must not be given a `data.term.indicator`, which TMB's version asks for. With one, index residuals of 0.56 and 0.78 came out as 0 and the ranges of counts were wrong (upper ends 0.75 and 0.50 for 0.85 and 1), without an error.

### 4.5 Cost **[recorded]**

Without random effects: seconds. With them, one residual is about 25 evaluations of the Laplace objective: Opakapaka with 1,197 composition residuals took about 2 h before the fixes and an estimated 3.3 h after; the Dirichlet about 9 h, scaled up from a small model. Summing over every possible count for every bin would be about 24 times more, so the sum walks outward from the observed count and stops when the rest cannot matter (`ytol` 25).

Decided on 2026-12-24 (Q4): `opal_osa()` calculates all residuals by default and exactly. **[proposed]** It times the first few residuals of each kind to give the expected time before the rest starts, shows progress, and takes `fleets` and `years`; a residual that is left out has no row value and the reason "not calculated". Each residual is still given all observations before it, so the choice does not change a number, the random point within the range of a count included: it is drawn for all bins, also for those not calculated.

## 5. Simulation

* **Drawn from the density as fitted** (R54 table). Multinomial and legacy DM: from the prediction *before* the constant, because setup adds it to the simulated data again. Default DM and Dirichlet: constant included, and setup adds none (`constant_added` marks Dirichlet samples). So the simulation branch needs both `y / sum(y)` and p.
* **Whole fish, n rounded at random** (Q2, option D; decided by the user on 2026-12-24, replaces `floor(n + 0.5)` here). The simulation branch, and only it, draws the size: `size = floor(n + runif(1))`. A sample of 7.4 has 7 fish in 6 of 10 simulations and 8 in 4; a whole n stays as it is. The mean is n for every sample. **[ran: simulation-size]** With the size drawn inside the branch: the same seed gives the same data twice; taping, value and gradient of the fit draw no random number and are identical before and after 50 simulations; in 40,000 draws the frequencies of all outcomes agree with the exact mixture of the two sizes (n = 2.4, multinomial and DM; n = 0.3).
* **What follows from a random size.** The n of a simulated sample is the sum of its fish, not the n of the fit, and changes between simulations. #363 writes that sum as the sample's n, and `n_cap` NA and `var_adjust` 1 in the simulated configuration, or setup would apply both a second time. A refit then weighs the sample by the fish it has. A Dirichlet sample has no fish to round: it keeps the n of the fit. Under the legacy preset the DM's n is whole already, so nothing changes for it.
* **A sample with 0 fish in one simulation** gives no term in that refit. **[proposed]** #363 keeps its rows with counts of 0, so that every simulated data set has the same rows; setup makes no record for it, as for any sample without fish. Refits of one model can then differ in their number of records. When all samples of a fleet are empty, its selectivity rests on priors only: `opal_simulate()` says so.
* **Dirichlet:** a gamma draw of 0 becomes the smallest positive number; a message when a concentration is below 0.01.
* **Weights** (decided on 2026-12-24; the same in residuals).
  * *Order for a multinomial sample:* `n_cap`, then `var_adjust`, then lambda; only then the rounding: at random in simulation, to the nearest whole number in residuals, where a size n x lambda below 1 has no residual. A sample of 3 with lambda 0.3 is 0.9 fish and has none; one of 0.5 with lambda 4 is 2 fish and has them. Lambdas above 1 need no other rule.
  * *Normal terms:* index, recruitment and initial deviations, with SD / sqrt(lambda). As a function of the data, lambda times the log density of a normal is that of a normal with this SD, plus a constant. The fit itself keeps lambda times the term: with an *estimated* SD the two differ in the weight of `log(SD)`, so only simulation and residuals, where the SD is at its estimate, use the replaced SD.
  * *Dirichlet and DM:* unweighted. In a fit with random effects their residuals then come from a build in which the random effects see the unweighted samples; the warning covers this.
  * *A simulated configuration* (#363) keeps its lambda, SD, `n_cap` and `var_adjust` rules so that the weight counts once (13.2 of the spec): index values and deviations are drawn with SD / sqrt(lambda) and the SD of the configuration stays as it is; a multinomial sample is drawn with n x lambda fish and its n is written as those fish divided by lambda. A refit then has the weight of the original fit. In a test at lambda 0.25 refits had the SD that the fit reports (0.29 and 0.28) **[recorded]**.
* **Random effects:** drawn first, where their density is evaluated, then used by the walk. In a small model their SD was 0.60 to 0.61 for 0.6 **[ran: simulation-mixed]**. A fixed element of a random vector must keep its value; #300 reads that from the map (section 7, gap 4). A prior on a random deviation: setup refuses (default); under legacy the fit stays and simulation stops with an error.

## 6. Numerics on the tape

| Matter | Rule | Checked |
|---|---|---|
| Log of a small p | The guard of R32 (t = 1e-30) keeps `log p` finite also at a = 0: about -75 for a total of 1, -90 for one of millions. No other floor | **[ran: densities]** DM value and gradient are finite down to `log p` = -300; at -700 the gradient is NaN when theta is small |
| Empty accumulator, all bins 0 | The guard gives a uniform prediction, finite objective and gradient. No branch on a value | test in section 8 |
| Fleet without catch in the step | Default: snapshot (R18). Legacy: accumulator stays 0, so uniform (69 samples of `io_yft_data`) | |
| `lgamma` at large n or theta | Differences of large numbers lose digits: about 1e-12 at n = 1,000, 2e-10 at 1e5, 3e-8 at 1e7 (absolute, estimated as `lgamma(n + 1)` times machine precision). At the bound of theta (8,100) this does not matter | |
| p sums to 1 | Needed for leaving out empty cells. A sum of 1 + 1e-8 already gave a difference of up to 1e-7 from `ddirmult()` **[ran: densities]**. Divide after the last operation on p | test |
| Leaving a term out | Allowed only when it is exactly 0 for every parameter value (empty cells of the multinomial and DM), when fitting only. Never for the Dirichlet, in simulation or in residuals | R31 |
| Weight 0 | A constant 0, not `0 * term`, which is NaN when the term is infinite | as 0.2.0 |

`log_norm` depends on the data. When the data are swapped (rounded copy, simulated data), n, `cells` and `log_norm` are made again with them, by one function, not patched.

## 7. What the tables and the engine lack

| # | Where | What is missing for #300 | Proposal |
|---|---|---|---|
| 1 | `R/engine-inputs.R`, `.opal_engine_priors()`, table `priors` | R57 is not applied: rows of one `share` label each get a row, under both presets, and different priors on one label do not stop. The engine may not read the preset (R4), so it cannot correct this | Under the default preset, write one row per estimated value and stop if priors differ, `prior_lambda` included. **First commit of #300, named in its PR text.** `io_yft` shows the size of the matter: 14 of its `par_sel` elements repeat another **[ran: bundled-models]** |
| 2 | `R/engine-records.R`, `composition_records` and `comp_obs` | Only the data of the fit. Residuals need the whole-fish copy, and logits for the Dirichlet | No new column: one function in #300 makes `comp_obs`, `n`, `cells`, `log_norm` of the copy, and an entry in `options` for the scale of the Dirichlet cells |
| 3 | `.opal_engine_observed()` | No `constant_added` (R54) | With #363; no change now |
| 4 | `options` or `map` | Nothing says which elements of a random deviation vector are fixed | Derived from `map` in #300; replaced by `r0` and M in #361 |
| 5 | `composition_records` | Samples left out (`use = FALSE`, outside the calendar, rounded to 0 fish) have no row and no reason, which the 0.2.x residual table gives | `opal_osa()` compares with `data$compositions` by the sample key; no change needed if the key stays complete |
| 6 | `R/engine-walk.R` | `penalty` includes `initial_penalty`; both are returned | Enough. The objective must not add the second |

Not missing, but to be known: the multinomial's `comp_obs` contains the constant, so `n * proportions` as given is not in the tables; `creep`, `hyperstability` and `extra_sd` of `index_records` may be NA and then mean 0, 1 and no extra variance; `vulnerable` contains the 1e-6. Neither #298 part 2 nor #299 has to wait for #300: only gap 1 is a fault against a decided rule, and #300 repairs it.

## 8. Tests

Expected values come from arithmetic by the separate author, not from 0.2.0 or our helpers. Cases:

1. *Index:* one value, by hand; with extra SD; with creep and hyperstability; centred over two q versions; one index row alone in its version.
2. *Compositions:* each distribution with 3 bins; both presets; a = 0, 1e-8, 1e-3; count and biomass units; theta 0.01, 1, 8,100; an empty bin; all fish in one bin; all predictions 0.
3. *DM:* equals SS3's formula on fractions, and `ddirmult()` on whole counts; gradient against differences; rounded against unrounded on a real model.
4. *All outcomes* of 1, 2 and 3 fish in 3 bins sum to 1, with the right mean and variance.
5. *n:* cap only, divisor only, both, with `"truncate"`; n = 0.3, 0.5, 1.5.
6. *Several samples* of one fleet and step with different distribution, cap, constant and tails; import of two samples in one step.
7. *Priors:* each form, scale and lambda; shared under default, legacy import and legacy with a verb; two priors on one label stop.
8. *Objective* = sum of the seven terms; each alone; lambda 0, 0.5 and 1; lambda 0 with an infinite term. Golden Opakapaka.
9. *Residuals, no random effects:* every sample of 1 to 3 fish against its exact range to 1e-10. *With them:* the same, tolerance 0.005 in probability for the Laplace error; mixed distributions in one vector; an index with SD 0.02, 0.2, 0.5 and 2 beside an SD of 1 against the exact normal answer to 0.01; an outlier of 6 and of 12; a bin with the largest count; samples of one fish; equal sizes with one bin holding all.
10. *Simulation:* frequencies of all outcomes against exact probabilities; totals, with the mean size equal to n (D); the same seed twice; the fit draws no random number; no constant added twice; random recruitment and initial deviations; R options without effect.
11. *#380:* recovery with 5, 15 and 30% of the fish outside the range.
12. *Messages:* theta at its bound; empty Dirichlet bins; blank residuals counted with their reasons; samples below one fish.
13. *Weights:* index with SD 0.2 and lambda 0.25 equals SD 0.4, in simulated data (same seed) and residuals; multinomial of 100 fish with 0.25 equals 25; the limit of one fish on n x lambda; lambda 4; lambda 0; Dirichlet and DM unweighted with the warning.
14. *A sample or fleet left out* (#403): the others keep their simulated data, in their own cells.
15. *Choice of fleets or years* in `opal_osa()`: the same numbers as in the full calculation.

*Mutations*, each of which a test must notice: drop `log(sigma)`; drop `log_norm`; theta x n in the DM; n x p in the Dirichlet; constant on the wrong side, or before dividing; `var_adjust` before the cap; skip an empty cell of the Dirichlet; `size` from the sum of the counts; end the sum at the largest count; `-Inf` for the impossible; add the constant to simulated multinomial data twice; draw `floor(n)` or `floor(n + 0.5)` fish; count a shared prior twice; add `initial_penalty` twice; mark observations before the deviations are drawn; `method = "cdf"`.

## 9. Cost: what the timing compares

On `opakapaka`, `io_yft`, `opal_baseline` and `wcpo_bet`: time of objective and gradient, tape length and memory, for (a) plain forms, (b) the forms of R30, (c) one density over all samples in place of one per sample. Each with the multinomial and with the DM, the first two models also with random recruitment. The equality to 1e-10 is checked on the same objects.

* The bundled models have 1,394, 43,446, 292,760 and 19,950 composition cells (length only for `wcpo_bet`, as in #299's test set-up), all multinomial, and none is empty after the constant **[ran: bundled-models]**. Skipping empty cells can therefore only be judged with the DM.
* In the synthetic test (600 samples, 60 bins) one function per sample cost no more than a common density: gradient 18 against 20 ms, and 29 ms without skipping **[recorded]**.
* If (c) is clearly faster on `opal_baseline` or `io_yft`, that is reported to the user; the design does not change by itself (R55).
* Residual time is recorded for one model with random effects. It is no gate.

## 10. Questions for the user (all decided on 2026-12-24)

**Q1. The Dirichlet with empty bins** (known; before #300).
A Dirichlet cannot have a proportion of 0, so an empty bin is given the constant instead, and that tiny number then counts as a measurement.
*Example [ran: worked-numbers]:* five bins, expected shares .10 .33 .41 .155 .005, observed .10 .35 .40 .15 and **0**. The weight that this one sample supports (the best `n theta`) is 315 with a = 1e-3, 81 with 1e-5 and 37 with 1e-8. With the last two bins pooled it is 1,454. So the answer depends on a number that nobody measured. In simulated data with many empty tail bins theta came out 2 to 3 times too high, or the fit failed; pooled tails gave 0.99 to 1.09 times the truth **[recorded]**.
The residual of such a bin is misleading too: with 1e-8 expected, 1e-8 put in and `n theta` = 100, it is **+4.2** [ran: worked-numbers], an "outlier" where data and model agree.

* A (**default**): the likelihood stays; setup gives a message that names the fleets and the number of empty bins, and advises `min_size` and `max_size` (tails pooled), wider bins or the DM when bins in the middle are empty. Residuals of bins with a concentration below 1e-4 are blank, with the reason.
* **Decided on 2026-12-24: A.** The message names the fleets and the number of empty bins and gives both ways out: pool the tails (`min_size`, `max_size` with `tails = "accumulate"`; wider bins when bins in the middle are empty), or keep the constant (`add_to_comp`) and choose it knowingly, since the supported sample size depends on it. The example above goes into the help, not into the message.
* B (not chosen): the default preset pools the tails for the Dirichlet by itself. Results of default-preset Dirichlet fits change; empty bins in the middle remain.

**Q2. Sample sizes that are not whole: how many fish does a simulated sample have, and what residual has a sample below half a fish?** (new: residuals make it due with #300).
Data sets and residuals consist of whole fish. Rounded to the nearest number, a sample with n below 0.5 has none. In `opal_baseline` these are 375 of 568 length samples and 676 of 1,194 weight samples; they hold 15% and 12% of the total n **[ran: bundled-models]**. The fit is not affected by any choice here.

*Simulation.* Your decision of 2026-12-22 is the nearest whole number (A). The rules, with a sample of 0.3 and one of 7.4, and the mean total of `opal_baseline` **[ran: bundled-models]**:

| Rule | 0.3 gives | 7.4 gives | Lengths, n = 367 | Weights, n = 882 |
|---|---|---|---|---|
| A: nearest (decided) | never a fish | always 7 | 327 (-11%) | 824 (-7%) |
| B: as A, but below 0.5 one fish with probability n | one fish in 3 of 10 | always 7 | 383 (+4%) | 933 (+6%) |
| C: as A, but at least one fish | always one fish | always 7 | 702 (+91%) | 1,500 (+70%) |
| **D (default):** up or down at random, the fraction as the probability | one fish in 3 of 10 | 7 in 6 of 10, 8 in 4 | **367** | **882** |

D is right on average for every sample and is one rule, without a limit at 0.5. With A, simulated data hold less information than the model gives the real data, so a self-test overstates the uncertainty; the samples with less than half a fish never appear. The price of D: the size of a sample differs between simulations, and the total a little (SD 9 for lengths, 13 for weights). For large samples nothing changes: Opakapaka has 11,397 under every rule. D comes from the study of rounding (`release/simulate-sample-sizes.md` of the 0.2.4 job; the #300/#363 row of OPEN-ITEMS, milestone 1 branch). **Decided on 2026-12-24: D. It replaces `floor(n + 0.5)` for simulation only.**

*Residuals.* **Decided on 2026-12-24: no residual below n = 1, and the user is told; from 1 up the nearest whole number.** Reason and message in section 4.3. Counted as one fish, such samples had residuals with a spread near 1 whatever the data (0.99, 0.91 and 0.90 for 5, 50 and 500 real fish) **[recorded]**. In the bundled models **[ran: bundled-models]**:

| | Samples | n below 1 | Their part of the total n | n from 1 to 5 (coarse residuals) |
|---|---|---|---|---|
| Opakapaka, length | 82 | 0 | 0% | 0 |
| IO YFT, length | 1,114 | 0 | 0% | 464 |
| `opal_baseline`, length | 568 | 444 | 28.4% | 120 |
| `opal_baseline`, weight | 1,194 | 885 | 29.5% | 304 |
| WCPO BET, length | 210 | 1 | 0% | 0 |

The help of `opal_osa()` says why, and that residuals of a few fish are coarse; `weights()` has a sentence where `var_adjust` and `n_cap` are described; CONFIG-SPEC's list of messages a row. The message names the plot of observed against expected mean size by year (#312, with the Francis TA1.8 variance; decided by the user on 2026-12-24) once it exists.

**Q3. Weights (lambda) in simulated data and in residuals** (the spec asks this for simulation only, before #363).
*Example:* an index with SD 0.2 and lambda 0.25 is fitted exactly as one with SD 0.4. A deviation of 0.4 is then a residual of 2 if lambda is ignored, and of 1 if it is followed. A multinomial sample of 100 fish, 30 in a first bin where 20 are expected: 2.5 ignored, 1.25 followed (25 fish, 7.5 and 5; normal approximation) **[ran: worked-numbers]**.
In 0.2.x fits without random effects ignore it and fits with them half follow it, both with a warning.

* A (**default**, the spec's proposal, extended to residuals): follow the weight where the weighted term is a known distribution: SD / `sqrt(lambda)` for normal terms, n x lambda fish for the multinomial (rounded by the rule of Q2). Dirichlet and DM: unweighted, with a warning. A weight of 0: no residual, and simulated unweighted with a warning.
* **Decided on 2026-12-24: A.**
* B: ignore it everywhere, with a warning. A test found refits of such data to have half the SD that the fit reports (0.14 against 0.28) **[recorded]**.

**Q4. Residuals of fits with random effects take hours: what is the default?**
*Example [recorded]:* Opakapaka with random recruitment, 1,197 composition residuals, about 3.3 h on one core.

* A (**default**): all residuals, exact, with the expected time said at the start, a progress line, and arguments to choose fleets or years. The numbers do not depend on that choice: each residual is still given all observations before it.
* B: a fast approximation by default (fixing the random effects at their estimates: seconds). It uses each observation to predict itself, so residuals look too small. Not advised.
* **Decided on 2026-12-24: A.** No parallel running for now.

No question: shared priors, rounding, `tails`, sides of the constant and bias adjustment are decided; the recruitment density of #300 waits for #361 as planned.

## 11. Changes to the specification (#300's documentation commit)

Each is named in the PR text. Texts marked *(proposed, #300)* become decided when the PR is merged.

| Where | Change |
|---|---|
| ENGINE-SPEC R7 | Observations are marked by the objective, after the density of the deviations and before the walk, not "at the top of `engine()`". `opal_osa()`: a call for the index, one for whole counts and one for the Dirichlet, on the logit; repeats for outliers. Row "simulation": n rounded at random. All residuals by default, exact; expected time, progress, choice of fleets or years |
| R54 | Simulation: the size of a sample is random; the help and converter notes on `add_to_comp` as written |
| R56 | `floor(n + 0.5)` stays for residuals; simulation rounds every fractional n up or down at random; no residual below one fish for the multinomial and the DM, with the reason |
| R57 | The rule for different priors on one label is no longer proposed |
| Section 11 (what changes in `simulate()` and residuals) | The sentence "a sample has `floor(n + 0.5)` fish" and its counts of changed samples hold for residuals only |
| Section 12, row #300 | Exact ranges of residuals, no `cdf`; converter notes; tests 13 to 15 above |
| 13.1 | The row of 2026-12-22 on `floor(n + 0.5)`: "replaced for simulation on 2026-12-24". New rows of 2026-12-24: simulated size; residuals below one fish; empty Dirichlet bins; weights; residuals with random effects; exact ranges |
| 13.2 | The rows on empty Dirichlet bins, on weights and on n below 0.5 are removed (decided) |
| CONFIG-SPEC, message catalogue | New: empty Dirichlet bins (setup); samples below one fish (`opal_osa()`); weighted Dirichlet or DM and weight 0 (simulation and residuals); theta at its bound |
| Help | `weights()`: the sizes used by simulation and residuals, the example of the Dirichlet's constant, comparable likelihood values, `add_to_comp` and SS3. `opal_osa()`: why no residual below one fish, coarse residuals of a few fish |
| #363 | `constant_added`; n of a simulated sample; weights once |
