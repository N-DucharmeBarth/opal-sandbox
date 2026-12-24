# Design: the engine core and the cap (#299, #351)

Base: `299-engine-core`, 9d7311a5. Sections 1 to 11 were brought in line with section 12 (answers to the review) before the build. "Tried" marks what I ran with a rough version outside the package. Rules (R..) are those of `dev/ENGINE-SPEC.md`; the equations are repeated here so that this file can be read alone.

Units: ages in steps, rates per step, catch in biomass or numbers. `n` = number of age classes. `N` and `N0` (unfished) are matrices `[age, partition]`. A curve at age is a vector of length `n`, which applies to every partition, or a matrix `[age, partition]`; the same lines work for both. The input tables give vectors only until stage 11a.

## 1. Equations

**Start values.** `B0 = exp(log_B0)`, `h = exp(log_h)`, `sigma = exp(log_sigma_r)`.

**Survivorship** of a recruit, given survival over one step `S[a]` and `e[p]`, the part of the recruits that enters partition p (`share / m` summed over the settlement rows of step 1, by the function that settlement uses):

```
L[1] = e;  L[a+1] = L[a] * S[a];  L[n] = L[n] / (1 - S[n])      # last line after the recursion
```

**Initial state** (R23), at the start of step 1, with M and spawning potential `f[a]` of step 1:

```
S0 = exp(-M);  L0 = survivorship(S0);  phi0 = sum(L0 * f)
R0 = B0 / phi0;  alpha = 4 h R0 / (5h - 1);  beta = B0 (1 - h) / (5h - 1)
x[a] = 1 - sum over fleets r of (1 - exp(-F_r / n_pulse)) * sel_r[a]    # n_pulse = options$initial_f_pulses; F_r = exp(log_init_F_f)
SF = S0 * smooth_floor(x)^n_pulse;  LF = survivorship(SF);  phi = sum(LF * f)
R1 = R0 * smooth_floor((alpha - beta / phi) / R0)
d[a] = exp(z[a] - b[a] * sigma^2 / 2)                               # 1 for a class without an initial deviation
N = R1 * LF * d;  N0 = R0 * L0 * d
smooth_floor(x) = x for x >= eps, eps / (2 - x / eps) below;  penalty sum((eps - x)^2) / eps over x < eps;  eps = 0.001
```

Both floors add to `initial_penalty`. `smooth_floor()` is written without a branch, as in 0.2.0.

**The step.** The walk runs the rows of `events` from first to last and never sorts. Setup's order in a step: at each fraction below 1 `index`, `snapshot`, `removal`, then `survival` to the next fraction; at fraction 1 `ageing`, `spawning`, `settlement`. Before step 1 there is one `spawning` record (step 0); after the last step, `terminal`.

| `kind` | What it does |
|---|---|
| `spawning` | `SB[ref] = sum(N * f)`; `SB0[ref] = sum(N0 * f)` |
| `index` | `V[ref] = sum(N * sel * w) + 1e-6`; `w` left out for an index in numbers |
| `snapshot` | `A[[ref]] = N * sel` |
| `removal` | below; changes `N` only |
| `survival` | `s = exp(-M * (fraction_end - fraction))`, made once per biology row and distinct interval; `N = N * s` if `fished`; `N0 = N0 * s` always |
| `ageing` | new `N[1] = 0`, `N[a+1]` = old `N[a]`, `N[n]` = old `N[n-1] + N[n]`; the same for `N0` |
| `settlement` | `R = alpha * SB / (beta + SB) * exp(rdev - b * sigma^2 / 2)`, `SB` of the row's `spawning_record`; `N[1, p] += share * R / m` for the m partitions p of the row's set, for every `settlement` row of the event; the same for `N0` with `SB0` |
| `terminal` | nothing to compute: `N` and `N0` are returned |

`rdev[i] = r0[i] + sum of weight * rdev_y[column]` over the entries of `deviation_map` for row i.

**Removal, `"harvest_rate"`** (R26 to R29), all fleets r of the event from the same `N`:

```
u[r]    = catch[r] / (sum(N * sel[r] * w) + 1e-6)          # no w for catch in numbers
H[a,p]  = sum_r u[r] * sel[r][a];  hmax = max(H)
demand  = hmax ("largest_rate", default preset) or sum(u) ("sum_of_rates", legacy)
penalty = v^2 / eps,  v = eps * log(1 + exp((eps - (1 - demand)) / eps))       # posfun()
hlim    = 1 - eps * log(2);  cap = 1 / (1 + eps * log(1 + exp((hmax / hlim - 1) / eps)))
u[r]    = u[r] * cap;  catch at age[r] = u[r] * sel[r] * N;  N = N * (1 - H * cap)
A[[accumulator[r]]] += catch at age[r];  catch not taken[r] = catch[r] * (1 - cap)
```

`log(1 + exp())` is `logspace_add(., 0)`. The two `eps` are `options$cap_eps` and `options$catch_penalty_eps`, both 0.001: #351 varies them separately. In a removal that owns its interval the function applies `mortality_in_interval` itself.

**Curves.** With length bins: mean length and SD at age, then `key[l, a] = (Phi((upper_l - mu_a) / sd_a) - Phi((lower_l - mu_a) / sd_a)) / (column sum + 1e-12)`. A vector at length becomes one at age by `t(key) %*% x`, decided by `versions$basis`, never by its length. Weight at age is the vector `weight`, else `t(key) %*% (a * mid^b)`. Spawning potential is the vector `spawning_potential`, else sex ratio x maturity x fecundity. Selectivity at length is the form's curve at the bin midpoints, then `t(key) %*%`; at age, the curve at ages `first_age, first_age + 1, ...`. Growth uses ages from `first_growth_age` (1). Without length bins, no length, SD or key is made.

## 2. Functions

New files `R/engine-walk.R` and `R/engine-removal.R` (first table: the removal, the cap, its penalty and the catch not taken are in the second file) and `R/engine-curves.R` (second table). All internal.

| Signature | Makes |
|---|---|
| `.opal_engine(parameters, inputs, keep_history = FALSE, removal = .opal_removal_method(inputs$options$catch_method))` | curves, initial state, walk; returns section 3. `keep_history = TRUE` is the numeric pass |
| `.opal_survivorship(survival, entry)` | `L[age, partition]`; `survival` is a vector or `[age, partition]`, `entry` one value per partition |
| `.opal_smooth_floor(x, eps = 0.001)` | `list(value, penalty)` |
| `.opal_settling_share(settlement, partition_sets, n_partition)` | the share of the recruits that enters each partition, for the given `settlement` rows |
| `.opal_initial_state(parameters, inputs, curves)` | `list(state, stock_recruit, penalty)` |
| `.opal_recruitment_multiplier(parameters, inputs)` | `exp(rdev - b sigma^2 / 2)`, one per `settlement` row |
| `.opal_walk(state, events, inputs, curves, stock_recruit, recruitment_multiplier, removal, keep_history = FALSE)` | walks `events` (all, or those of some steps) from `state`; returns `state` at the end and the records |
| `.opal_walk_survival(N, survival)`, `.opal_walk_ageing(N)`, `.opal_walk_settlement(N, recruits)` | `N` after it; `survival` is `exp(-M x interval)`, `recruits` one value per partition |
| `.opal_harvest_rate_removal(N, catch, in_weight, selectivity, weight, mortality_in_interval, options)` | `list(numbers, catch_at_age, harvest_rate, cap, penalty)`. `selectivity` and `catch_at_age` are lists, one element per fleet; `mortality_in_interval` is `NULL` for an instant; `options` is `inputs$options` (it reads `penalty_reads`, `cap_eps`, `catch_penalty_eps`) |
| `.opal_harvest_cap(hmax, eps)` | the factor |
| `.opal_catch_penalty(harvest_rate, hmax, options)` | the penalty, from the rates before the cap |
| `.opal_removal_method(name)` | the function of a catch method; only `"harvest_rate"` |
| `.opal_engine_object(inputs, objective, parameters = inputs$parameters, map = inputs$map, random = inputs$random, ...)` | the tests' tape builder: `MakeADFun(function(p) objective(p, inputs), ...)`. The objective calls `.opal_engine()` itself, so it can evaluate the density of random deviations first (4.2) |
| `.opal_catch_not_taken(walk, inputs, tolerance = 1e-6)` | rows `step`, `fleet`, `catch`, `not_taken` where more than that share is not taken (R53); #301 makes the message |

`state` is a list: `numbers`, `numbers_unfished` (`[age, partition]`), and `spawning_output`, `spawning_output_unfished`, lists of the spawning records so far. #310 can walk from any state, a step at a time. R22: a walk and its operators take numbers and return numbers, so a random effect per step is one more element of `state`; there is no empty field now.

An event's `kind` picks its line in one `switch()`. A removal of any method has the same arguments and return value, so a test gives its own through `removal =`; it returns the numbers at the end of the interval it owns.

**Process functions.** One signature, `f(x, par, options)`: `x` is what the curve is evaluated at; `par` the version's values on the estimation scale; `options` fixed choices. The engine gets the function by `.opal_form_function(quantity, form, "engine")` and names no form.

| Quantity | `x` | `par` | `options` | Returns |
|---|---|---|---|---|
| selectivity (as today) | bin midpoints or ages | vector, by slot | only for a form with options | value at `x` |
| growth | ages | list named as in `version_values$parameter` | `first_age`, `plus_group`, `index` (list like `par`: the index of each value) | `list(length, reference_age, reference_length)` |
| growth variability | mean length at age | list | `age`, `reference_age`, `reference_length` | SD at age |
| M, maturity, fecundity, weight, sex ratio, spawning potential | ages, or midpoints with basis `"length"` | list | `length`: mean length at age, or `NULL` | value at `x` |
| length-weight | midpoints | list | none | weight |
| stock-recruit | `NULL` | list (`log_B0`, `log_h`) | `spawning_per_recruit` (`phi0`) | `list(R0, alpha, beta, recruits = function(SB), equilibrium = function(phi))` |

Built: `.opal_growth_von_bertalanffy()`, `_richards()`, `_cessation()`, `.opal_growth_sd_cv()`, `_sd()`, `.opal_vector_at()`, `.opal_length_weight()`, `.opal_beverton_holt()`; the registry's `engine` field of each form names it (`R/opal-forms.R`). `.opal_engine_curves(parameters, inputs)` calls them: one entry per biology row, and one selectivity per pair of version and biology that an event, or an initial F, uses. Lorenzen M or Ricker recruitment then need an entry and a function only.

**Reused as they are:** `.growth_vb()`, `.growth_richards()`, `.growth_cessation()`, `get_sd_at_age()`, `get_pla()`, `sel_*()`, `get_weight_at_length()`, `posfun()`. **Written again:** the walk (0.2.0's is bound to year and season arrays); the initial state (0.2.0's has two survivorship loops and no partitions). `get_initial_numbers()` and the rest of `dynamics.R` stay untouched until #309.

## 3. What `.opal_engine()` returns

| Name | Dimensions | Taping mode |
|---|---|---|
| `spawning_output`, `spawning_output_unfished` | steps + 1; element k is the start of step k | yes |
| `vulnerable` | rows of `index_records` (`V`, with the 1e-6) | yes |
| `compositions` | list, one `[age, partition]` in numbers per accumulator; 0 where nothing is added | yes |
| `penalty`, `initial_penalty` | scalars; `penalty` is the total and includes `initial_penalty` | yes |
| `numbers_end`, `numbers_unfished_end` | `[age, partition]` after the last step | yes |
| `biology` | list by biology row: `length`, `sd`, `key`, `weight`, `natural_mortality`, `spawning_potential` | yes |
| `selectivity` | `selectivity[[biology]][[version]]`, at age; `NULL` where unused | yes |
| `B0`, `R0`, `alpha`, `beta`, `sigma_r` | scalars | yes |
| `numbers`, `numbers_unfished` | `[age, partition, steps + 1]`: start of each step, recruits included | numeric pass |
| `recruits`, `recruits_unfished` | rows of `settlement` (`R` before `share`) | numeric pass |
| `catch_at_age` | list by row of `removals`, `[age, partition]` | numeric pass |
| `harvest_rate`, `catch`, `catch_not_taken` | rows of `removals`; rate after the cap, catch in the row's unit | numeric pass |
| `cap`, `removal_penalty` | removal events, in order | numeric pass |

**For #300:** `vulnerable`, `compositions`, `biology[[b]]$key`, the penalties, `sigma_r`. It adds the density of the deviations before the call and the likelihoods after it. **For #310:** `.opal_walk()` from the last state (`numbers_end`, `numbers_unfished_end`, the spawning records).

## 4. Changes to the input tables (own commit)

1. **`accumulators$selectivity`** (new, int, NA for catch-weighted). A `snapshot` event has no selectivity version anywhere, so `N * sel` cannot be formed. A gap of #298.
2. **`options`**: `catch_method`, `penalty_reads` (`"largest_rate"`; `"sum_of_rates"` under the legacy preset), `cap_eps` and `catch_penalty_eps` (0.001 each).
3. **Initial F, legacy preset.** 0.2.0 gives a fleet without `log_init_F_f` an initial F of 1e-8, the tables 0. On `opal_baseline` spawning output then differs by up to 9.5e-7 relative (tried); with 1e-8 by 1e-14. So under the legacy preset `initial_removals` has a row for every fleet, `constants$log_init_F_f` holds `log(1e-8)` for those without a parameter, and a new column `source` (chr) says where row `initial_f` stands: `"parameters"` or `"constants"`. The default preset keeps 0.
4. **`settlement$spawning_record`** (new, int): the spawning record that the recruits come from (step s: record s + 1).
5. **Checks** in the builder, below setup: fewer than two age classes is an error, and so is an event or record that asks for the biology of a step at which partitions differ (one biology per event until stage 11a). The table `biology` itself may have several rows at a step, one per set of partitions that shares a biology; a set that is no group of the configuration is added to `partition_sets`, after the groups. The engine takes the row from the event and does not assume one row per step.

## 5. Known answers

Each is worked out in the test. **Model T:** 3 ages, one partition, `exp(-M)` = 0.5 at every age, w = (1, 2, 3), f = (0, 1, 2), h = 0.6, B0 = 150, no deviations, b = 0. The 1e-6 in the denominators moves these answers by up to 1e-8 relative, so tests use 1e-7 or put it in.

| # | Case (rule) | Working | Answer |
|---|---|---|---|
| 1 | T unfished (R23, R24) | L0 = (1, .5, .25/.5); phi0 = .5 + 1 = 1.5 | R0 100, alpha 120, beta 30, N0 (100, 50, 50); unchanged for ever |
| 2 | T, step 1: fleet A, sel (0, 1, 1), 50 in weight | V = 50x2 + 50x3 = 250; u = .2; N = (100, 40, 40); survive (50, 20, 20); age (0, 50, 40); SB = 50 + 80; R = 120x130/160 | u .2, catch at age (0, 10, 10), SB 130, R 97.5, N (97.5, 50, 40); SB0 150. Balance: 200 - 20 - 90 + 97.5 = 187.5 |
| 3 | T, step 2 after it: A takes 44 in weight, B, sel (1, .5, 0), 24.5 in numbers | A: 50x2 + 40x3 = 220; B: 97.5 + 25 = 122.5; H = (.2, .3, .2); N = (78, 35, 32), then (39, 17.5, 16), then (0, 39, 33.5) | u .2 and .2, hmax .3, sum(u) .4, SB 106, R = 120x106/136 = 93.529412, N (93.529412, 39, 33.5) |
| 4 | Order: 20 in numbers by A in T, at fraction 0 or 0.5 (R10, R11) | at 0: u = .2. At .5: N x sqrt(.5) = (70.7107, 35.3553, 35.3553), u = 20/70.7107 = .282843 | end of step before ageing: (50, 20, 20) or (50, 17.928932, 17.928932) |
| 5 | Both pulses, 20 each, and an index of A in numbers at 0.5 | second u = 20/56.5685 = .353553; the index sees the state after the survival to 0.5 and before the removal there | (50, 12.928932, 12.928932); V 56.568542 |
| 6 | Owned interval 0 to 1, Baranov F = log 2 on ages 2, 3 (R12) | Z = log 4; catch = (F/Z)(1 - 1/4) x 50 | N (50, 12.5, 12.5), catch at age (0, 18.75, 18.75); N0 (50, 25, 25) |
| 7 | Ageing (10, 20, 30) | | (0, 10, 50) |
| 8 | Initial F, exp(-F) = .8, sel (0, 1, 1), `n_pulse` = 1 | S = (.5, .4, .4); L = (1, .5, 1/3); phi = 7/6; R1 = 120 - 30x6/7. One step with u = .2: (94.2857, 37.7143, 25.1429), then (47.1429, 18.8571, 12.5714), then age | N (94.285714, 47.142857, 31.428571), SB 110; after one step the same N and SB, also with two pulses of u = 1 - sqrt(.8) and `n_pulse` = 2 |
| 9 | The same F, sel .5 at every age, `n_pulse` = 1 and 2 | x = .9, or (1 - .5(1 - sqrt(.8)))^2 = .897214 | N (94.712644, 42.620690, 34.871473), or (94.545399, 42.413709, 34.507277) |
| 10 | Smooth floor at -.1, 0, .001, .5 | eps / (2 - x/eps); (eps - x)^2 / eps | values 9.803922e-6, .0005, .001, .5; penalties 10.201, .001, 0, 0 |
| 11 | Deviation .3, b = 1, sigma .6, T unfished | 100 exp(.3 - .18) | first class 112.749685, both states |
| 12 | T with two equal partitions | half of each | each half of cases 1 to 3; SB, V, u, R the same. With two settlement rows of share .3 and .7, one per partition: each partition is that share |
| 13 | Cap: N = 100 in 4 ages; two fleets, sel (1,1,0,0) and (0,0,1,1), 110 each in numbers (R27) | u = .55 each, hmax .55; legacy v = .001 log(1 + e^101) = .101 | cap exactly 1, N 45; penalty 0 (default), 10.201 (legacy) |
| 14 | Many small rates: N = 100 in 10 ages; 10 fleets, fleet i has sel .12 at age i, .02 elsewhere, 3 fish each | u = 3/30 = .1; H = .1(.12 + 9x.02) = .03; legacy v = .001 log(1 + e) | cap exactly 1, N 97; sum(u) = 1, penalty 0, or .0017247 (legacy) |
| 15 | Cannot be taken: N = 100 in 4 ages, sel 1, 800 in numbers | hmax 2; hlim = .99930685; cap = hlim/2 | cap .49965343, u .99930685, N .0693147, not taken 400.27726; penalty 1.001^2/.001 = 1002.001 |
| 16 | Cap alone | above hlim cap -> hlim/hmax | exactly 1 at 0, 1e-13, .5, .9, .95; at 1e13 9.9930685e-14; at 1e200 9.9930685e-201; sharpness 20 (eps .05, hlim .96534264) at 1e13 9.6534264e-14 |
| 17 | Growth, L1 20 at age 1, L2 80 at age 3, k = log 2; CVs .1, .2; or SDs 2, 8 | fractions 0, .5/.75, 1 | length (20, 60, 80); SD (2, 10, 16); or (2, 6, 8) |
| 18 | The same with a K multiplier of 2 at index 2 | Linf = 20 + 60/(1 - 1/16) = 84; `first_age` 1: K doubles from age 2; `first_age` 0: from age 1 | (20, 52, 76); (20, 68, 80) |
| 19 | Key: bins 0-20-40-60, mean (20, 40), SD 10; M at length (.4, .2, .1) | Phi(2) - .5 = .477250; Phi(4) - Phi(2) = .022718; column sum .977218 | key (.488376, .488376, .023248), (.023248, .488376, .488376); M at age (.295350, .155812) |
| 20 | Cap on two fleets: N (100, 50, 50), w (1, 2, 3); A, sel (0, 1, 1), 200 in weight; B, sel (1, .5, 0), 75 in numbers | u = 200/250 and 75/125; H = (.6, 1.1, .8); cap = hlim/1.1 | u before the cap .8, .6; cap .90846078; N (45.492354, .034657, 13.661569); catch at age A (0, 36.338431, 36.338431), B (54.507646, 13.626912, 0), these in the accumulators; not taken 18.307844 (weight), 6.865442 (fish); penalty 10.201 (default), 160.801 (legacy); 200 = 72.676862 + 68.134558 + 59.188580 |
| 21 | A curve that differs between partitions: N 100 in both classes of two partitions, sel (1, 1) in the first, 0 in the second, 50 fish | u = 50/200 | N (75, 75) and (100, 100) |

Also by rule: `N0` equals `N` with no catch; no events of a kind; shuffled `removals` rows of one event; a form registered in the test is called; a model without a length grid equals the same model with one; numeric pass equals `REPORT` from the tape.

## 6. Equality with 0.2.0

* **Models:** Opakapaka, `io_yft`, `opal_baseline`, `wcpo_bet` (inputs of `helper-reference.R`), legacy preset, at the start values and at 0.2.0's `par + 0.05 sin(1, 2, ...)`, matched element by element.
* **Quantities:** numbers and unfished numbers at age, spawning output of both, R0, alpha, beta, recruitment, harvest rate at age, catch by fleet, `V`, `A`, both penalties; for `V` and `A` also the predictions that 0.2.0's own likelihood code makes from them.
* **Tolerance:** 1e-10 relative; identical on Opakapaka. **Tried**, spawning output and numbers at the start values: Opakapaka identical, `io_yft` 4e-14, `opal_baseline` 3e-14 (with change 3), `wcpo_bet` 6e-16. The rest is rounding: fleets are summed by name, not by number. The cap is exactly 1 in all four, at the start values and at a similarly perturbed vector. Not yet compared with 0.2.0: the perturbed vector, catch, `A`.
* **Default preset:** equal except the penalty (R29), snapshots in steps without catch (R18), and initial F without rows (0, not 1e-8).
* **Other time steps:** a model with `dt = 1/4` against 0.2.0 with quarters as years; two seasons (pulses at 0 and 0.5, `initial_f_pulses` 1 and 2) against 0.2.0 with `n_season = 2`. The two-season tables are made below setup.

**Gradient scalar**, for every model, with `sin` and `cos` of the element number as fixed weights so that nothing cancels:

`G = sum(sin(k) log SB_k) + sum(cos(k) log SB0_k) + sum(sin(i) log V_i) + 1e-3 sum(sin(j + a) A_j[a]) + penalty`

0.2.0's side is a copy of `opal_model()` in the test whose `REPORT()` keeps the values on the tape, so its code is not changed. Tolerance by element: 1e-8 relative, with a floor of 1e-8 of the largest element; the worst element is reported. Once per model also with every parameter free, so that growth, M where it is a parameter, and steepness are compared. Tried without the A term: value within 4e-14, gradient within 2e-14. Central differences (relative 1e-6) on Opakapaka, and on cases 15 and 20, where the cap acts. A Laplace test (#232) uses G plus the normal density of `rdev_y`.

## 7. Tape and time (tried)

G without the A term, one thread, medians of 15:

| | Tape: 0.2.0 / engine without cap / with cap | Cap | Gradient, ms, same order | Build, s: 0.2.0 / engine |
|---|---|---|---|---|
| Opakapaka | 65,424 / 65,424 / 72,475 | +10.8% | 0.48 / 0.50 / 0.58 | 0.9 / 0.3 |
| `io_yft` | 504,179 / 504,141 / 520,204 | +3.2% | 4.6 / 5.1 / 5.1 | 36 / 1.2 |
| `opal_baseline` | 813,395 / 813,395 / 836,444 | +2.8% | 6.4 / 5.9 / 6.6 | 33 / 1.4 |
| `wcpo_bet` | 661,035 / 661,034 / 684,083 | +3.5% | 4.9 / 4.8 / 5.3 | 35 / 1.5 |

Without likelihoods, so not R28's percentages; times are noisy at this size. 0.2.0's side here was the test's copy, with values kept on the tape. Phase 2 measures again like for like, interleaved, with 0.2.0 as users run it, peak memory and build time; no statement on speed holds before that: its numbers are in `notes.md` and replace this table.

## 8. Specification and 0.2.0

1. **An unfished stock does not stay at B0 when age class 1 spawns.** B0 and the first spawning record count age class 1; later records are taken before settlement, when it is empty. T with f = (1, 1, 2): N0 (60, 30, 30) and SB 150, then SB 90 and 54 recruits. 0.2.0 does the same, and R23 keeps it. In the bundled models f[1] is at most 6e-7. Kept; see question 1.
2. **`posfun()` overflows** when the demand exceeds about 1e152: the penalty is then `Inf`, while cap and numbers stay finite. A model cannot get there (a catch of 1e7 over the 1e-6 gives 1e13). So "finite at 1e200" is tested on the cap and the numbers, and the penalty at 1e13.
3. **`share` for a set of several partitions** is not defined. Read as: split equally, which keeps the number of recruits.
4. **Initial F of 1e-8**: section 4.
5. **One biology per event.** The tables cannot name one per partition until stage 11a, so partitions can differ only in what enters them. The input builder stops if a biology row does not cover all partitions.

**0.2.0's growth errors in setup** (STATUS, 2026-12-23): the short length grid runs, renormalised as in 0.2.0 (tails: #304), and setup's message stays. Refused by setup, by name (#298), and not run by the engine: `"ss3_approximation"` with Richards or cessation; cessation with a reference age between classes; K multipliers with `growth_ref_age_1` between classes; K multipliers outside the growth ages. The engine catches no error.

**Starts of new growth and catchability forms** (comment of 2026-12-23), proposed rule: the entry's `init` may be a list named by parameter, in table units. `form()` writes those rows and asks by name for a parameter without one, as today; it never assumes 0. Not built here: it changes the verbs, where #379 is at work, and no form needs it before #384's growth part.

## 9. Credit

Named in the header of each new file and at the function; the same list goes in the PR text.

| Function | Source |
|---|---|
| walk, settlement, initial state, harvest rate from catch, `V` | opal 0.2.0 (`R/dynamics.R`, `R/likelihoods.R`), which Darcy Webber ported from their package `sbt` (Quantifish, for the CCSBT) |
| walk over an event table, state without time | opal's own (DESIGN 5.1 to 5.3; sandbox prototype P1) |
| `.opal_smooth_floor()` | opal 0.2.0, `get_initial_numbers()` |
| `.opal_beverton_holt()` | Beverton and Holt (1957); steepness: Mace and Doonan (1988); code from 0.2.0 |
| bias adjustment in `settlement` | Methot and Taylor (2011); as in Stock Synthesis |
| deviation by spawning step | Stock Synthesis, MULTIFAN-CL, opal 0.2.0 |
| `.opal_harvest_cap()` | the factor is opal's own; idea of a smooth hinge on the harvest rate: Kim (2026); `logspace_add()`: TMB |
| `.opal_catch_penalty()` | ADMB's `posfun`; smooth form from kaskr/adcomp issue 7 |
| growth curves | Schnute (1981); Richards (1959); Maunder et al. (2018); K at age and the plus-group length: Stock Synthesis (Methot and Wetzel 2013), `SS_biofxn.tpl` |
| SD at age | Stock Synthesis, `CV_Growth_Pattern` 0 and 2 |
| age-length key | standard normal key, as in Stock Synthesis and MULTIFAN-CL (Fournier et al. 1990); code from 0.2.0, its origin not recorded |
| selectivity | double normal: Stock Synthesis `SS_selex.tpl`, pattern 24; double Richards: Maunder (2025); not changed here |
| Baranov removal (test only) | Baranov (1918) |

## 10. One pull request

About 450 lines of R. Only the whole can be compared with 0.2.0, so a first part would be reviewed without its main proof. Commits to read in order: (1) input tables, (2) process functions and registry, (3) removal and cap, (4) initial state and walk, (5) builder and equality tests (3 before 4, so that each commit passes its tests alone).

## 11. Questions, with my default

1. **Spawning in age class 1** (section 8, item 1). Decided by the user on 2026-12-24: A of section 12. `options$spawning_classes` is `"from_second"`, or `"all"` under the legacy preset; class 1 of `biology[[b]]$spawning_potential` is then 0. `opal_msy()` already refuses such models.
2. **Initial F of 1e-8** under the legacy preset. Default: in the tables, as section 4 says.
3. **Partitions of one set.** Default: equal split. Stage 11a decides for sexes.
4. **Threshold of R53.** Default: 1e-6 as proposed. That is reached at an `hmax` of about .9924; the factor first leaves 1 at .9695.

## 12. Answers to the design review (`design-review.md`, 22cede3d)

One round, 2026-12-24, by the orchestrator. All findings are taken. Where an answer differs from sections 1 to 11, the answer holds; the worker brings those sections in line with it.

| Finding | Answer |
|---|---|
| M1 cap on several fleets | **Taken.** The review's case A becomes case 20, under both `penalty_reads`, with accumulators, catch not taken, and the balance of fish; central differences on it too. Recomputed by the orchestrator: u .8 and .6, cap .90846078, N (45.492354, .034657, 13.661569) |
| S1 walk from a state | **Taken.** `.opal_engine()` = curves, initial state, `.opal_walk(state, ...)`. `state` is a list with `numbers`, `numbers_unfished` and the spawning records so far. R22 is met by its form: an operator takes and returns a state, and a later random effect is one more element. No empty field now |
| S2 curves by partition | **Taken.** `selectivity` is a list, one element per fleet, each a vector or `[age, partition]`; weight and spawning potential likewise. One test with a curve that differs between two partitions, below setup |
| S3 the two `eps` | **Taken.** `inputs$options$cap_eps` and `inputs$options$catch_penalty_eps`, both 0.001, written by setup. No user setting. `.opal_catch_limits` goes |
| S4 `penalty_reads` | **Taken.** Removal signature: `(N, catch, in_weight, selectivity, weight, mortality_in_interval, options)`; `options` is `inputs$options` |
| S5 tests | **Taken**, all three: (a) the initial state is a fixed point of one step, one pulse and two; (b) case 12 again with entries .3 and .7; (c) index at .5 in case 5, V 56.568542 |
| S6 case 9 | **Taken.** Recomputed: (94.545399, 42.413709, 34.507277) |
| S7 entry share | **Taken.** From the settlement rows of step 1, by the function that settlement uses |
| S8 gradient | **Taken.** By element, relative 1e-8 with an absolute floor of 1e-8 of the largest element; tighter if the numbers allow it, and the worst element is reported. One gradient per model with every parameter free |
| S9 names | **Taken.** Returned: `spawning_output`, `spawning_output_unfished`, `vulnerable` (was `index_quantity`), `biology[[b]]$natural_mortality`, `biology[[b]]$spawning_potential`. Equations: `smooth_floor()`, `n_pulse`. Argument `keep_history` (was `history`). Stock-recruit: `f(x = NULL, par, options = list(spawning_per_recruit = ))` |
| Biology rows and partitions | **Taken.** The check goes to the input builder, with its message; the engine has none |
| Q1 latest spawning record | **Yes**: column `settlement$spawning_record`, in the commit of the input tables. The engine reads it and does not look for the latest one. ENGINE-SPEC 3.1 and 4.2 get the sentence. Later delays and pools then change setup only |
| Q2 survival | As ENGINE-SPEC 4.2: once per biology row and distinct interval |
| Q3 speed and memory | Phase 2 measures like for like, interleaved, with peak memory and build time, 0.2.0 as users run it. Any statement on build speed waits for that |
| Q4 age class 1 spawning | For the user, below. Built as 0.2.0 until then |
| Q5 | 1e-8 stays under the legacy preset; `initial_removals` says where its value stands. The factor first leaves 1 at .9695: the text says so. (ENGINE-SPEC's "about 0.96" is safe) |
| Q6 one age class | The worker checks whether setup refuses it. If not, the builder does |
| ENGINE-SPEC, R26 and areas | A row in 13.2: one factor per event would cut every area's catch; settled in stage 11b |

**For the user, not blocking.** *An unfished stock and B0, when the youngest age class spawns.* Recruits are made before the youngest class is filled, so its spawning output counts in B0 but never in the walk, and an unfished stock settles below B0: at 52% of it in the review's example, where the youngest class is as fecund as the next. In the bundled models the effect is at most 6e-7. A (recommended): under the default preset the youngest class is left out of B0 as well, so that an unfished stock stays at B0; the legacy preset keeps 0.2.0's rule. B: 0.2.0's rule under both presets, with a setup message when the stock moves by more than 0.1%. **Decided on 2026-12-24: A.**
