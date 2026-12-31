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

**Mistakes on purpose**: 18, on copies of the head. Two were noticed by no test that I ran.

| Mistake | Noticed by |
|---|---|
| legacy leaves fixed ones out; count left out of the density; initial ages use the map of recruitment | `deviation-map`, 3, 3 and 6 tests |
| weight inverted in the simulated SD; fixed one redrawn as 0; initial ages read their own element; b of a year by step number | `deviation-map`, 1 each |
| `years =` gives steps; `step_in_year` accepted; step of a year held without a message; year named twice in `opal_compare()`; annual year not matched; 0.2.0 engine not named | `deviation-map`, 1 each |
| rename not applied to `deviation_terms`; weight 0 simulated without a warning | `rdev-est`, 3; `engine-objective`, 1 |
| **bound of a year: `years =` missing in the advice; "shared with" its own steps added** (`R/opal-estimates.R:523-532`) | **none** (`deviation-map`, `spec-301-estimates`, `spec-348-estimates`, `converged-at-bounds`); the text itself is right |

The last mistake, `init_from()` naming a year's steps twice, was still running when this was sent.

**Other branches.** With `tmp-360-min-age` one conflict in `R/opal-legacy.R`, two reasons side by side: keep both. With `tmp-302-catchability-unit` `R/init-from-names.R` (both functions have to run, one after the other) and `R/opal-gate.R`. Read, not run.

**Numbers in the draft.** 11.427, the 0.32 for quarters (0.3206) and "None on the bundled models with the legacy preset" are right.

**Not checked.** The whole suite and `R CMD check` (taken from `notes.md`); several settlements per step; real chains only once, short (600 iterations, 18 divergences on a model with little data), so not the posterior itself; plots, which the new engine does not have yet.
