# #302, `catchability_unit`: review of 2e08abaf (base 4baf5353)

**No blocking finding. Six to fix, three questions of design, eight nits.** The conversion itself is right: with code of my own
both units give the same objective to rounding, also at moved parameters. The findings are about what goes along with
q: its prior, its bounds, a `share` label, and an estimated hyperstability.

`s301_*`, `cu_*` below are helpers of the branch's tests ("the small model").

## Should fix

**S1. A configuration that came from a fit keeps the SD of 1.5 under `"uncentred"`, and nothing says so.**
A prior counts as the default one only when its centre equals `init` (`.opal_has_default_prior()`). `init_from()` moves
`init` and not the centre, so after *fit, `init_from()`, `setting(cfg, "catchability_unit", "uncentred")`* the
prior stays at 1.5: the value rejected on 2026-12-31. The upper bound stays at 10 times as well. The message only says
that bounds and centres are converted. Small model, index of years 3 to 5, start of B0 3 times too high:

| | B0 | SE of log(B0) |
|---|---|---|
| no prior on q | 611.6 | 0.451 |
| uncentred, default prior (SD 5) | 625.7 | 0.496 |
| uncentred after `init_from()` (SD 1.5 kept) | 612.2 | 0.407 |
| uncentred after `init` was edited in the table by 5% (SD 1.5 kept) | **1110.6** | 1.514 |

(`parameter_values(init = )` moves a default prior, so that route is right.)
*Suggestion:* the message names each version whose lognormal prior keeps its SD, with the `priors()` call for 5. Or a prior
with SD 1.5, centred on the default start of the old unit, also counts as the default one.

**S2. An estimated hyperstability is biased by the default prior and bounds of the uncentred q; nothing says so.**
q is the index over V^omega, so the q that fits moves with omega by log(V) for each unit of omega. Small model with numbers
of about 200,000, true B0 fixed, index without error (SD 0.05), default rows:

| True omega | centred | uncentred | fitted q over its start |
|---|---|---|---|
| 1 | 1.000 | 1.002 | 1.4 |
| 0.7 | 0.700 | 0.726 | 40 |
| 0.4 | 0.400 | **0.462** | 1000, at the bound; "Fit check: passed (at bounds)" |
| 1.6 | 1.600 | 1.555 | 0.0016 |

Without the prior and the bound both units agree. With data that say less, omega also depends on the unit of numbers:
0.865 centred; uncentred 0.877 with a stock of hundreds and 0.906 with the same stock times 1000. So "With one
estimated value for each index, both give the same fit but for the prior on it" (help of `opal_config()`, draft) is
true only with bounds that are not active, and the prior is not harmless here. The study has no such model.
*At least:* say it in the help, the specification and a setup message (`index_hyperstability` estimated and
`"uncentred"`). For a real solution see D1.

**S3. A shared q with a part without observations: `setting()` writes a configuration that no longer sets up.**
Versions `cpue_2001` and `cpue_2004` with the `share` label "one", index in 2001 to 2003 only. Before: sets up. After
`setting(cfg, "catchability_unit", "uncentred")`: 0.00398 and 1, "Not converted, because no observation uses it", then
`opal_setup()`: "Parameter 'catchability' elements sharing 'one' differ in bounds" (`setup_share_conflict`). The
unobserved row has to take the shift of its label (`.opal_version_centres()` knows only versions with records).

**S4. The advice of `setup_catchability_start` can change the model.** `form(cfg, "catchability", index, "estimated")`
resets the rows. Two blocks tied by `share = "one"`: after the call `share` is NA, and there are two q. A user's prior and bounds
go too. "Calculate all three again" does not say so. Name it in the message, or keep `share`.

**S5. The draft leaves out an acceptance point that is not met.** The issue asks for a start within a factor of 3 of the
fitted q on the bundled models, "or the PR states the factor reached and why". `wcpo_bet` has 4.4. The study says so;
the pull request does not. (npo-swo, not bundled, reaches 3.9.)

**S6. The study says that with an index of the last three years "every fit goes to a flat optimum at a large B0, in either unit,
from any start and with any bound". That is not so.** From a start at the true B0 (660) the centred model finds 660
(objective -2.8), and so does the uncentred one with q converted at the starting stock. With the *default* uncentred start
it goes to 70,181 (objective 53.9). From 3% above the truth all fail, so the default start loses little, but the sentence
should go. At 41 to 69% of the unfished stock both units find 660 from every start up to 3 times too high.

## Questions of design

**D1. V^omega with an uncentred q.** With V over a fixed reference (the unfished V, say) to the power omega, q would
hardly move with omega, and prior and bounds would mean the same for every omega and unit of numbers. It is another
definition of q where omega is not 1, so a decision for the project lead. The alternative is a message (S2).

**D2. One q for an index in weight and one in numbers.** `"uncentred"` accepts it, and `opal_estimates()` gives the unit
"per 1000s or t". Under `"centred"` that was harmless; now it ties two different quantities to one number. I would stop in
`setting()` and `opal_setup()`, or at least say it.

**D3. A stored configuration always stays `"centred"` (proposed; R41 said otherwise). I agree:** nothing moves without the
user. With the constant changed to `"uncentred"` I tried: a format 2 configuration in both engines, after `form()`, a
format 3 one, the import, objects saved by the base. All stay centred. After the change of default each of them says at every setup
"the default preset has "uncentred""; is that wanted for every old model?

## Nits

1. `.opal_same_number()` compares with an *absolute* 1e-12 for numbers below 1: `.opal_same_number(2e-13, 1e-13)` is TRUE.
   For a q that small (a large stock, or omega above 1) a user's prior is taken for the default one. A relative one is needed now that q can be small.
2. Default start, then B0 doubled, then back to `"centred"`: q 1.81 instead of 1.006, and an upper bound of 1000 times it. It is not
   "by rule" any more. The help says that a start that opal calculated becomes that of the new unit; add "unless B0 or
   another start was changed since".
3. Draft and help write `setting(cfg, "catchability_unit", "uncentred")`, then `opal_setup(cfg, engine = "event_walk")`:
   copied like that, the change is lost. Write `cfg <- setting(...)`. The messages have it right.
4. ENGINE-SPEC R37's table still gives `"uncentred"` as the value of the default preset; 9.1 says "once the new engine is the default".
5. The SE of log q grows about four- to ten-fold (`io_yft` 0.011 to 0.106, `opal_baseline` 0.023 to 0.090), because it now holds
   that of the stock. A line in the help of `opal_catchability()` would save questions.
6. `opal_grid(fit_args = list(start = ))` gives one start to scenarios of both units, without a word. Only a start; the
   fits were right.
7. `opal_check()` says "passed (at bounds: cpue:catchability ...)" when q wants to go beyond a bound. For an uncentred q this
   means a wrong B0 more often than for the centred one; a word in the help is enough.
8. The stored `study/summary.csv` lacks the six rows of `opal_baseline` with a start of B0 of a third (96 rows; `02-table.R` on
   the stored results gives 102). The other 96 are identical, and the README is right.

## Tests

22 breaks, each in a copy, with `test-catchability-unit.R`: 20 noticed. Not noticed:
* `left < 0.01` made `0.0001` in `.opal_refuse_collapsed()`: the limit of 1% has no test near it.
* `low` without `pmax()` in `.opal_setup_message_catchability_start()`: no test has a starting stock above the unfished one
  (positive recruitment deviations).

No test covers S1 to S4.

## Simpler: three cuts

1. `.opal_place_setting()` (14 lines): `.opal_set_settings()` and then `order(match(setting, names(.opal_settings_spec)))`, as
   `.opal_legacy_settings()` does. About 10 lines.
2. `.opal_shorter_number()` (9 lines with its comment) only makes typed numbers come back to the last digit. Without it they
   come back to about 1e-15 of their value.
3. The argument `start` of `.opal_shift_catchability()`, with `known` in both functions (about 7 lines), is for the same
   exactness of default starts.

With 2 and 3 "there and back gives the first numbers" holds to rounding, not to the bit. That is a choice; I would make it.

## What I ran and found right

* **Conversion.** Objective at the start and after `setting()`: equal to 1e-11 on Opakapaka, `io_yft`, `opal_baseline`, `wcpo_bet` and
  a half-year model; at moved parameters with q converted by hand equal to 2e-12 (`wcpo_bet`, half-year). Small model:
  one observation, creep with hyperstability, extra SD, two indices, blocks, shared q. After refits without prior and
  bounds the objectives agree to 1e-7 or better, standard errors of the others to 2e-4 (`opal_baseline`).
  * `io_yft`: estimates differ by up to 0.02 and SEs by 4%, in a flat direction: the Hessian is not positive definite in either unit.
  * Opakapaka: from its start the two units stop at different optima (1.17 apart; one selectivity parameter cannot be
    estimated). Started from the other's estimates, the centred one stays there, with the same objective.
  * Extra SD at its lower limit (0) and hyperstability at its limit: same predictions, estimates on a flat tail.
* **There and back:** identical on `io_yft`; equal to 1e-13 on Opakapaka and `opal_baseline`.
* **`opal_catchability()`**: the two units and both engines agree (two indices of the small model, `io_yft`, Opakapaka).
* **Nothing changes:** Opakapaka and `io_yft`, both engines, both presets, against a build of the base: objective and gradient at two
  points and bounds are identical. Objects saved by the base read, evaluate, refit and compare the same.
* **`config_format` 3:** the base stops with "written by a newer version of opal ... Update opal". Its verbs still edit such a
  configuration; the stop comes at `opal_setup()`.
* **`init_from()`** from the 0.2.0 engine, from the new one, both ways, two indices, a shared q: the start has the fit's objective.
* **With `tmp-301-mcmc` (f45de1b1) merged:** conflicts in `R/opal-gate.R` (one line: both parts are wanted) and `dev/CONFIG-SPEC.md` (a table row
  each). Grid with scenarios of both units, jitter (also a scale of 10), multistart, a profile of q in both units and a short
  MCMC run (2 chains; largest R-hat 1.004, one divergence) work. A profile of q is another question in each unit: at 0.6 times the estimate the
  uncentred one costs 1.0, the centred one 33, because B0 can follow the uncentred q. Worth a line in the help of `opal_profile()`.
  `opal_update()` refuses data and parameters on the new engine, with the way to go.
* **0.2.0 engine:** `setup_new_engine_only` names the setting, and the call it gives works. Advice for fixed q, also for two versions, works when run.
* **The upper bound of 1000 times:** no harm seen in jitter or MCMC. See S2 for where it is still too near.
* **Study:** `02-table.R` on the stored results gives the README's table (compared by eye); the stored `summary.csv` is six rows short (nit 8).
  The conclusion, SD 5 and not 1.5, is fair for models with omega fixed at 1. S1 makes it matter that 1.5 does not stay behind.
* `test-catchability-unit.R`, `test-opal-gate.R`, `test-opal-structure.R`, `test-opal-setup-catalogue.R`: all pass (801 checks).
* **Clear to an assessment scientist?** The help of `opal_config()` is. What is missing is when to switch: when q is known or shared,
  or a prior on it is meant; else the fit is the same.

## Not checked

The whole suite, extended tests and `R CMD check`; the fits of the study (not run again); `opal_baseline` and `wcpo_bet` against the base; a model
with partitions (`opal_setup()` refuses those of the tests until stage 11a); random effects; MCMC on a real model; the rule of thumb
of the study; a merge with `tmp-360-min-age` or `tmp-361-*`.

# Check of the fixes and of the unfished reference: ddce3b13

**No blocking finding. Hyperstability relative to the unfished stock is right, and the condition holds. S3, S5, S6 are fixed. S1, S4
and D2 are fixed on my inputs, but each has a case one step beside it that is not: F1 to F3 below. Three texts to correct.**

## Should fix

**F1 (S1). A default prior is still not recognised when the lower bound was changed and `init` has moved.** It is known by the lower
bound, 0.001 times its start. Default rows, `parameter_values(cfg, "catchability", lower = 1e-5)`, then `init` moved by 5% (or
`init_from()` first): SD 1.5 stays, without a word. The same with `lower = 0, upper = Inf`, which users of MCMC and of the study have.
*Suggestion:* also compare `prior_par1` with the start by the rule, as `is_start` does already for the bounds
(`.opal_start_by_rule(cfg, p$prior_par1, centres)`), and let the message name a lognormal prior that keeps 1.5.

**F2 (D2). The advice of `setup_catchability_mixed` does not work.** "Give each its own with vary()": `vary(cfg, "catchability",
"late", by_blocks(2005))` stops with "'late' uses version 'early', shared with 'early' (edit `version_map` directly ...)", because
vary() refuses a shared version, which is what one has here. `form()` changes both. Say what works, or point to `version_map`.

**F3 (S4). The calls of `setup_catchability_start` can give a configuration that does not set up.** Two blocks tied by
`share = "one"`, one far from its level and the other not (index 1.3, 1.1, 0.9, 0.1, 0.1; start 3 times too high): the message has a call for
`cpue_2004` only. After it the two rows have other starts and bounds, and `opal_setup()` stops: `setup_share_conflict`. Before the
advice it set up. The calls have to take in every row with the label. (With both far it works.)

## Text

* `setup_catchability_start` says "A default prior moves with it". After `init_from()` it does not: q goes to 0.00012, the centre of the
  default prior stays at 0.0036 (SD 5, so it matters little).
* NEWS does not mention hyperstability. A user of `"uncentred"` with an exponent has another q than V^omega gives, and another than
  Stock Synthesis; one sentence.
* `init_from()` with a 0.2.0 fit and an exponent: "the fit has no value for ... late:catchability" is not the reason, and there is a way
  that is exact: `init_from()` into the `"centred"` configuration, then `setting()` (I ran it: the fit's objective to 3e-8). Say so.

## The questions

* **Can a user's prior be taken for the default one?** Yes, where it says the same: SD 1.5, weight 1, and the centre at `init` or at
  1000 times the lower bound. Example: centre 1, SD 1.5, bounds 0.001 to 10, `init` 0.8, all typed: becomes SD 5 and 1000. The
  message says "The default prior has an SD of 5", so it can be seen. Acceptable; no column says who wrote a prior. A weight of 0.5 or another SD stays.
* **`.opal_same_number()`** is used for default priors only (three places), of every parameter. Default centres are copies of `init`,
  so they stay equal; I found none that changes. 0 against 0 is equal; 0 against 1e-17 no longer is.

## The unfished reference

* **By hand:** predictions of the small model with creep 0.07 and omega 0.55 in numbers, and omega 1.6 in weight: within 5e-9 (the engine's
  1e-6 on the stock). V0 is 280 in every year, also with deviations, initial fishing and an index from year 3 on.
* **Partitions:** the model of four partitions of the tests, on the engine's inputs: V0 is what the index sees without fishing (1100.753),
  and both units give the same predictions for omega 1 and 0.6. (V0 itself I compared with the engine's own walk, not by hand.)
* **Omega estimated:** my table of S2 again: 1.000, 0.700, 0.400 and 1.600 uncentred with the default prior, as centred; q within 1.8 times its
  start; the same for both units of numbers (0.8647 and 0.8647; centred 0.8650, the prior).
* **Omega fixed, two indices with 1 and 1.4:** the same objective before and after `setting()`, for the fits of both units and of the 0.2.0 engine,
  and after `init_from()` both ways.
* **Omega 1, to the last bit:** Opakapaka and `io_yft` uncentred, against a build of 2e08abaf: objective and gradient at two points
  identical. `"centred"` too, on both engines.
* **Helper of #300:** a reference of 1 adds `(1 - omega) * log(1)`, exactly 0; no expected number was changed. The engine stops when the reference is missing
  and an index has an exponent, so a caller that forgets it cannot go unnoticed. All callers in `R/` pass it.
* One thing to know: V0 is that of the first record *in use*. Without the first year of an index whose selectivity changes, a fixed or
  shared q with omega other than 1 means something else. The specification says "first record"; the help could.

## Tests, study, draft

* The two breaks are noticed now, and so are four new ones (V0 of the last record, V0 without weight, the mean instead of V0, the default prior known by `init` only).
  F1 to F3 have no test.
* `test-catchability-unit.R` (283 checks) and `test-engine-objective.R` (208, 1 skipped) pass; `test-spec-300-likelihoods.R` passes too (1076, 3 skipped).
* Study: 47 of 62 and 50 of 62, and the best objectives, follow from `starts-npo_swo.csv`; the tables on hyperstability and the condition agree
  with their files and with my own runs. That swordfish ends higher in 47 of 62 starts is said plainly. It belongs in the decision on the default.
* **Does an assessment scientist understand q now?** Yes: "the index per tonne (or per 1000 fish) when the stock is unfished" is
  the best sentence of the help, and "change it when catchability is known, when indices share it or when a prior on it is meant" says when.
  In the draft the paragraph on searches is long; it could go to "What could go wrong", which has it already.

Not checked: the whole suite, extended tests, `R CMD check`, the fits of the study, blocks of selectivity with fits of my own.

# Random recruitment (Laplace): check of the numbers for the decision, 2027-01-01

Scripts 08 to 10 of 00163b7, opal 9c4168d6. My scripts and results: `review-laplace/` (they expect my local paths).

**The worker's reading holds.** With recruitment integrated out, an uncentred q held outside the integral gives worse estimates than the centred one,
clearly so where the index is short. Integrating q as well gives one model in both units, practically that of the centred q.

## 1. The reasoning

Let y be the log index, L(B0, u) the log of what it sees, u the deviations. Uncentred: y = q + L + e. Centred: y = q_c + L - c(u) + e, with c the log of the mean.
* q_c = q + c(u) depends on u. Inside the integral that is a shift with Jacobian 1, so integrating q with a flat prior gives the same number. Held outside, it is
  another likelihood. Both are proper likelihoods; the data above were made by the uncentred one (q fixed).
* Why does the "true" one do worse? Linear in u, both give: integrated = (best q held outside) + 1/2 log(information on q at this B0). Uncentred, the variance
  of q at a given B0 contains that of the level of the stock, which is larger for a small, depleted stock (SD 0.52 at B0 700, 0.17 at 5000, in one data set of
  15 years). Leaving this term out favours a large B0. It is the difference between ML and REML for a variance. Centred, that SD is small and nearly constant (0.06 to
  0.10), so the term hardly matters, and centred is close to integrated.
* `10-joint.R`, run again: integrated, the units agree to 4e-10; held outside, the difference changes with B0.

## 2. The worker's simulation

* Right: the truth is drawn as the model assumes (bias adjustment 1, the same sigma_R), no prior, no bound that is reached (B0 up to 1e6; q none), the same data in
  all forms. Every fit starts at the truth; I started six sets, among them the three worst, at 2.5 and 0.95 times the true B0 in both units: the same optima.
* Left out: 16 of 150 sets in which the catch cannot be taken, and those where any form has no estimate: 1 (25 years), 26 (15 years). Of these 26, six are
  sets where only the uncentred fit fails (20 and 25 fail), so the filter favours uncentred.
* The table is right. RMSE is carried by sets that say little of B0 (SE of log B0 2 to 8). 15 years, 108 sets: three sets make 62% of the gap in squared error.

| | centred | uncentred | integrated |
|---|---|---|---|
| RMSE | 0.327 | 0.461 | 0.327 |
| RMSE without the 3 (10) sets with the largest gap | 0.241 (0.172) | 0.315 (0.224) | 0.240 (0.172) |
| Median absolute error | 0.070 | 0.104 | 0.070 |
| Median error | +0.069 | +0.090 | +0.069 |

  Uncentred has the larger error in 86 of 108 sets. With 25 years: 0.103 and 0.105, larger in 97 of 133. So the direction does not rest on a few sets; its size in the RMSE does.
* Coverage is 100% in all forms: these SEs are wide. It does not separate them. Show the median error beside the RMSE.

## 3. A simulation of my own

Written in RTMB without opal: 10 ages, indices in weight with other selectivities, 30 years, catch up and down, three starts for each fit (1.6, 0.9, 4 times the truth), the best
one kept. Left out as above. Errors of log B0, and of log spawning output in the last year.

| Setting (sets kept of those drawn) | Form | No estimate | Bias | Median | RMSE | Median abs. | Coverage 95% | Last year: median, RMSE |
|---|---|---|---|---|---|---|---|---|
| Two indices, 30 and 15 years, sigma_R 0.6 (174 of 200) | centred | 2 | +0.167 | +0.088 | 0.333 | 0.124 | 99% | +0.05, 0.389 |
| | uncentred | 8 | +0.171 | +0.080 | 0.347 | 0.124 | 99% | +0.13, 0.426 |
| | integrated | 1 | +0.166 | +0.086 | 0.333 | 0.123 | 99% | +0.05, 0.389 |
| One index, 30 years, sigma_R 0.6 (165 of 200) | centred | 1 | +0.172 | +0.089 | 0.338 | 0.114 | 100% | +0.05, 0.408 |
| | uncentred | 5 | +0.175 | +0.088 | 0.349 | 0.113 | 100% | +0.13, 0.441 |
| | integrated | 1 | +0.171 | +0.088 | 0.337 | 0.113 | 100% | +0.05, 0.408 |
| One index, last 15 years, sigma_R 0.4 (136 of 210) | centred | 55 | +0.136 | +0.072 | 0.311 | 0.130 | 99% | -0.02, 0.541 |
| | uncentred | 73 | +0.335 | +0.132 | **0.665** | 0.191 | 99% | +0.25, 0.913 |
| | integrated | 55 | +0.134 | +0.070 | 0.310 | 0.128 | 99% | -0.03, 0.541 |

* With a long index the units differ little in B0; the uncentred fit puts the last year 8% higher (median). With a short one it is clearly worse, also without the five sets
  with the largest gap (0.532 against 0.264), and has no estimate more often. Centred and integrated differ by at most 0.007 in log B0 in any set kept.
* A fourth setting, 15 years with sigma_R 0.6 and more catch, is not usable: 61 of 200 stocks collapse, and in 27 or 28 fits of each form the starts end at different optima.
  RMSE goes the same way (0.526, 0.672, 0.501) but the median error the other way (0.41, 0.14, 0.22), and centred and integrated differ. I give it so that it is not hidden.

## 4. Integrating q in opal today

**It works, in both units and on both engines**, with `random = TRUE` in the `catchability` rows of `cfg$parameters` (no verb sets it). Small model, 8 years:

| | q outside: centred / uncentred | q integrated: centred / uncentred |
|---|---|---|
| B0, no prior on q | 1109.9 / 1138.4 | 1102.5 / 1102.5 (objective equal too; 0.2.0 engine: 1102.5) |
| B0, default priors (SD 1.5 / 5) | 1110.0 / 1134.9 | 1102.6 / 1100.2 |

* With the default priors the units are not quite the same model, as with penalised fits.
* `opal_fit()`, `opal_check()`, `opal_estimates()` (q with its SE), `opal_catchability()` and `init_from()` work.
* Cost: none to speak of. Opakapaka 26 s, against 36 (centred) and 39 (uncentred); 0.33 s a gradient in place of 0.37 and 0.31. In my simulation integrated is the fastest form.
* Opakapaka, mine: B0 4745.1 centred, 4742.7 uncentred, 4745.2 integrated. The same difference of 2.4 as the worker's (his level is 12 higher; my
  configuration is not quite his). That is less than 0.01 SE of B0, and 0.1 SE of depletion.
* What to know: all estimated q or none ("random effects on some elements only" is refused); bounds of q are not used, with a message whose name speaks of legacy
  (`setup_legacy_random_bounds`); `simulate()` stops for a random q with a prior, and without one q has no distribution to be drawn from; the objective is not comparable with that of a fit
  with q outside. A flat prior on q is fine for an estimate if the index has data.
* Penalised fits and MCMC are not touched: there the joint density counts, and the two units agree but for the prior.

## Not checked

Estimated sigma_R (there the same term may matter more); hyperstability; fixed or shared q; the error of the Laplace approximation itself; npo-swo (the worker's two fits there have gradients of 0.07 and
no positive definite Hessian: better not shown); MCMC; `simulate()` with a random q was read in the code, not run.

# Last check before the pull request: b5ec33b9 (against 9c4168d6, `dev` 23ffc0f1)

**The code is ready; I found no error in it. The draft is not: it says that no result changes, and point 4 changes some (L1).**

## To correct before the pull request

**L1. `form()` after `vary()` gives other fits in the centred unit, on both engines, and the draft says "no result changes" and "No change to
model output".** The start of a block or season is now the level of its own years. The default prior is centred on the start, so it moves too.
Small model, default prior, `vary(cfg, "catchability", "cpue", by_blocks(2004))` and then `form(cfg, "catchability", "cpue", "estimated")`:

| Index | `dev` 23ffc0f1 | b5ec33b9 |
|---|---|---|
| 1.3, 1.1, 0.9, 0.3, 0.35 | starts 0.670, 0.670; B0 561.9; objective -1.00 | 1.088, 0.324; B0 558.4; -1.21 |
| 100, 90, 80, 0.1, 0.12 | 6.13, 6.13; B0 488.6; 14.1 | 89.6, 0.110; B0 767.7; -1.33 |

(The same numbers with the 0.2.0 engine.) **The change is right:** before, the prior pulled two different q to one centre that fits neither.
Affected: only `form()` called after catchability was split by block or season. Not affected: `vary()` alone (it copies the start), `opal_config()`, imports,
stored configurations. The draft names it, under "Other functions", as a matter of starts. Needed:
* draft, "Numerical impact" and the sentence in bold on top: this exception, with the prior;
* NEWS: a line of its own, as it concerns users who never touch `catchability_unit`;
* help of `form()`: "the geometric mean of its values" should say "in the years or seasons of the block".

## The points

* **1 (labels):** two indices with one label and the rows of the first, of the second, or of their mean; bounds 0 and Inf with a moved `init`; `setup` accepts each, and
  the way back gives the first table.
* **2 (`init_from()`):** 0.2.0 fits with omega 0.6, 1 and 1.3, by name, as a bare list and without a configuration; two indices with other omegas; blocks; a fixed q; a target whose stock
  collapses at its old B0. Each start has the objective of the fit to 5e-8, and bounds, priors, labels and `estimate` are identical to those of `cfg`. Blocks with one label: a start at the mean, another
  objective, as the model is another one. A model that cannot be calculated: q stays, with the reason.
* **4:** right in both units; no message of a far start after `form()`. `vary()` and then `setting()` still has the start of the whole series, and setup says so where it is more than 10 times off. A block
  without observations now starts at 1 (before: at the level of the series), in the centred unit without a word; it has no effect on the fit.
* **7:** the same numbers in the prior of q in two units: `prior` is named as a difference. Two uncentred fits, or a centred one of each engine: nothing is named. Weight against numbers: named.
* **5, 6, 8, 10, 11, 12, 13, 17:** as ruled. 6 by its test and a break, 12 by its test, 17 read. 9 reads well now.
* **Random effects:** help, R41, draft and NEWS say the same, and what they say agrees with my numbers. "A later version of opal will do this by default" is a promise in the help: fine if #444 comes with the same release.

## Unchanged

Opakapaka, `io_yft`, `wcpo_bet` and `opal_baseline`, both presets, both engines, against a build of 23ffc0f1: starts, bounds, objective and gradient at two points are
identical to the last bit.

## Breaks

12, each in a copy, with `test-catchability-unit.R` (345 checks, all pass without a break): 10 noticed. The other two:
* `centres$value %in% centres$value[far]` made `far`: all rows of a label are compared with the same level, so the line does the same without it. Can go.
* the filter on `group`: `opal_setup()` refuses such a row here, so nothing can reach it yet.

Not checked: the whole suite, extended tests, `R CMD check`; fits with q by season (their starts are right: 9.90 and 0.990 for an index 10 times higher in season 1); the merge with other open branches.
