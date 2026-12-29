# Design and breaking review: part B2 of #301 (fitting on the new engine)

Head a857378b against 103bd2cf. Report only; nothing changed in opal, nothing committed
or pushed. I did not read `review.md`. Library of the head: `/opt/lib301f`; of the base:
my own install of 103bd2cf
(`/tmp/claude-0/s/001378285473/scratchpad/design-check/libfb`). Scripts and outputs:
`/tmp/claude-0/s/001378285473/scratchpad/design-check/fits/` (list at the end).
Everything below was run unless it says "read".

## Verdict

**Blocking: none.** A fit on the new engine is right by my own calculation, the default
engine is unchanged, and I could not make a damaged object, a wrong attachment or an
interrupted fit give a result. Three things should be fixed; none changes a number of a
sound fit.

## Should fix

1. **The advice for another start changes the model.** `R/opal-lifecycle.R`,
   `opal_update(x, parameters = )` on an object of the new engine stops with "Instead,
   set starting values with parameter_values(init = ). Then run opal_setup() again ...".
   Under the default preset the default priors are centred on the starting values
   (documented, stage 1a), so that call moves the prior of B0 too.
   Reproduce: the small model of `cases.R`, `parameter_values(cfg, "B0", init = 50)` and
   `init = 2000`, fit each with `newton_steps = 5`. Objectives 584.7737 and 586.4991
   against 584.8210 from the default start, all three converged and passing every check;
   the prior term is 26.31, 28.01 and 26.35. In the first model's objective the other two
   end points have gradients 2.8 and 0.9: they are optima of other models.
   `opal_fit(x, start = )` gives another start without this: from log_B0 + 0.5 it ends
   at 584.821035674, the same fit. Fix: the message names `opal_fit(x, start = )` for a
   start, and `parameter_values()` for a change of the model.

2. **Nothing free to estimate stops with an R error.** `R/opal-fit.R`,
   `.opal_optimise()`. Reproduce: `cfg$parameters$estimate <- FALSE`, set up with
   `engine = "event_walk"`, `opal_fit(opal_obj(...))`: "'d' must be a nonempty numeric
   (double) vector" (from `nlminb()`). The default engine stops earlier and no better
   (`opal_obj()`: a `dplyr` error on `index = 1:n()`), so this is not new, but on the new
   engine the object is built and only the fit fails. Part C needs the case: a grid or a
   profile point with every other parameter fixed is a model with nothing free. Fix:
   evaluate once and return a fit with no estimates, or stop with a message that says so.

3. **`opal_attach_fit()` on the default engine still goes through the old
   `opal_fit(data, obj, opt)`, on the new engine through the two shared check functions**
   (`R/opal-lifecycle.R`; `notes.md` gives the reason: an existing test replaces the old
   function). Two paths for one thing, kept apart by a test. The checks are the same
   today (I ran the same five wrong attachments on both and got the same refusals), so
   no result differs; the next change to one of them will. Fix: both engines call
   `.opal_check_opt()` and `.opal_check_fit_point()`, and the test replaces those.

## Nits

4. An attachment whose `opt$objective` is off by less than 1e-6 relative is taken, and
   the wrong objective is stored: 584.8213281 for a fit at 584.8210357. Same rule on
   both engines. Store the objective that the runtime gives at `opt$par`.
5. The opt of a model whose data differ slightly attaches (one index value 1e-7 larger:
   attached, gradient 4e-6, check passes). That is the design (an `opt` is checked by its
   values); one 5% larger is refused.
6. The error for random effects with phases names the rule but not the call: "Random-
   effect parameter `rdev_y` can be free only in the last phase (2) ... it is free in
   phase 1" after `opal_update(x, phases = list(log_B0 = 1, log_cpue_q = 2))`. What
   works is `phases = list(rdev_y = rep(2, 12))`; the message could say that a parameter
   without a phase is in phase 1.
7. Under the default preset a sound fit with a harvest rate between about 0.992 and 1
   fails `harvest_penalty`, because the cap's penalty is smooth and the tolerance is
   1e-10 (read, from the corrected spec test: 3.3e-7 at 0.995). The help of
   `opal_diagnose()` says what the check reads; it could say this too.
8. `.opal_weighted_uses()` (`R/lambdas.R`) and `.opal_bias_engine_inputs()`
   (`R/bias-adjustment.R`) turn the engine's tables back into names of 0.2.0's data
   (`log_cpue_tau`, `log_lf_tau`, `bias_adj_y`) so that old message code can read them.
   It works; it is the place where a parameter of a later stage will be missed first.
9. With no catch at all the estimability table (`Param`, `MLE`, `Param_check`) is
   printed to the console, twice (fit and check). I did not check whether 0.2.0 does
   the same.

## What I confirmed

**A fit is right** (small model: two fleets, 12 years, 8 ages, 20 parameters; default
preset):

| | The fit | My calculation |
|---|---|---|
| Objective at the estimates | 584.82103567402 | the same, from the engine in plain numbers, no tape |
| Gradient | 6.9e-9 | 1.1e-5 by differences (their noise) |
| Minimum | | BFGS with difference gradients from the start: 584.821056, estimates within 7e-4 |
| Standard errors (`sdreport` on the runtime) | | within 0.16% of those of my difference Hessian |
| Laplace objective, 12 random deviations | 594.158116162 | 594.158111979: my own inner minimisation, difference Hessian, log determinant |
| Values at the modes | stored `rdev_y` | within 6.6e-6 of my inner modes |
| The outer optimum | | my Laplace is 0.095 and 0.059 higher with log_B0 or log q moved by 0.02 either way |

**Default engine unchanged**: base 103bd2cf against the head on four models (the small
one under both presets, Opakapaka, the small one with random deviations): fit, metrics
of the check, report, diagnosis, save, read with rebuild, the fit's own `opt` attached,
three wrong attachments, a start changed by hand, a start that is not finite. All
results `identical()`, and all 46 conditions (class and text) the same. Seen on both:
the own `opt` of the random-effects fit does not attach to a fresh build on 0.2.0 ("does
not reproduce `opt$objective`"); on the new engine it does, with the same modes.

**Breaking**:

| Input | Result |
|---|---|
| Two sexes with growth of their own | setup refuses (`stage` errors). By the internal functions, with 4 and 12 partitions: the report is `[step, age, partition]` with the right cells, the checks pass, and a negative M of one partition group fails `mortality`, `population` and `recruitment` |
| One step; two steps | fit, converge, pass |
| One age class | `biology()` refuses; two classes fit, 0.2% of the catch not taken, warned and failed |
| No catch (no rows, or all 0) | fits; log_B0 at its lower bound, warned, check fails. Right: nothing says how large the stock is |
| Catch in the last year only; no compositions; no index and no compositions | fit and pass |
| No index | fits; 0.17% of the last catch not taken, warned, three checks fail. Right: B0 falls until the cap bites |
| One catch of 1e5 t | fits with a larger B0, largest rate 0.84, passes |
| Three shared deviations and one fixed at 0.4 | the three are equal and the fixed one is 0.4 at the fit; the check fails on the gradient alone (0.0015, no Newton steps) |
| Everything fixed | finding 2 |
| Random deviations in a second phase | same objective as without phases (594.1581162) |
| Wrong `opt`: reversed, deviations swapped, one short, no names, objective NA or off by 0.01, outside the bounds, of the random-effects model, of a 0.2.0 fit | each refused with a clear reason |
| The start called a converged fit | attached; the check fails (gradient 74, Hessian) |
| Changed by hand after the build: catch or index in the inputs, catch in the configuration, start, map, bound; after a fit: its estimates, its parameter list | each refused: "Model state was modified directly ..." |
| A saved file with a catch, an index value or the fit changed | `opal_read()` refuses: "Invalid or modified Opal file payload" |
| Saved and read: fit identical, check passes, report after rebuild identical, refit the same, random-effects fit with identical modes | yes |
| Interrupted fits (time limits of 0.05, 0.7 and 1 s, with my own tape setting on) | settings of TMB and RTMB as before each time; the next fit is the same |
| A start that asks for more catch than fish (B0 = 50) | the diagnosis of the start names `harvest_penalty`, `harvest`, `catch_reconstruction`; the fit from there converges and passes |

**Checks**: I found no bad fit that passes and no sound one that fails, beyond nit 7.

## The two minima of EPO bigeye and the `wcpo_bet` end points

I did not rerun EPO bigeye. On `wcpo_bet` with the tests' inputs (270 parameters, new
engine, one tape) I ran `nlminb()` five times, changing nothing but the order in which it
gets the parameters. The ends: 303219.0, 303113.7, 303128.6, 304492.0 and 302043.1, none
converged, up to 3.9 apart in a parameter. So order alone is enough to explain different
end points on this model. With the bundled inputs, where the fit converges, the same five
orders end at the same point (92426.928411, within 1e-7, the same 49 iterations).

"Order is all there is to it" is therefore plausible but says too little. `nlminb()`
does not depend on the order in exact arithmetic; what the order changes is rounding,
and on a surface with cliffs any rounding does the same, the 1e-12 between the two
engines included. What the notes show (the same objective at both ends on both engines)
is the part that matters: the models agree. A direct test of the claim is cheap: fit the
new engine's tape in 0.2.0's order and see whether it ends where 0.2.0 does. For users
it means that such fits are not reproducible to the end point, and the checks have to
say so, which they do (both fail).

## Design: does this block or make harder a later part?

Nothing blocks. What will cost something:

* **Part C (profiles, grids)**: finding 2.
* **Part C (MCMC)**: `.opal_numeric_pass(parameters, inputs)` takes inputs, not an
  object, so a check of draws can call it per draw. Good as it is.
* **B3 (estimates, compare)**: the report of the new engine has other names than
  0.2.0's (`opal_report()` branches at its top), and fixed effects at bounds carry the
  engine's names. The checks avoid this by one list of quantities for both engines;
  estimates and comparisons will need the same kind of list, or a second set of readers.
  `R/opal-object.R` has 16 branches on the engine already.
* **#303 (derived quantities)**: the tape reports the terms of the objective only, and
  everything else comes from the numeric pass. Standard errors of derived quantities
  then need those quantities on a tape, which changes what is taped and so the stored
  identity of an object. Not blocked; decide there whether it is a second tape.
* **Areas, sexes, tags**: the report, the check values, the catch not taken and the
  line on the first removal that asks too much all read every partition (ran with 4 and
  12). `.opal_check_values_v7()` reads one stock-recruit version (`log_h`); several
  pools will need the list there to grow.
* **#361 (shared deviations)**: `.opal_bias_engine_inputs()` takes the first settlement
  of each deviation; fine while rows that share a deviation share its bias adjustment.
* **Proposal 2 of the notes (row order and `identity$target`)**: the engine orders its
  parameters by name, so the row order of a configuration does not reach `nlminb()`;
  given the `wcpo_bet` result above that matters, and a test holds it.

Where a second path was made that should be one: finding 3 (attachment), and the texts
of the messages on bias adjustment and bounds, which now exist in two wordings chosen by
the engine (read; right today).

## Not checked

EPO bigeye and the other case studies; `io_yft` and `opal_baseline` fits; times and
memory; compression off; R 4.5; the spec tests corrected after the code (point 4 of
"Both") and mistakes on purpose in the tests, which I left to the usual review; the help
and NEWS texts.

## Files

In `/tmp/claude-0/s/001378285473/scratchpad/design-check/fits/`: `cases.R` (the small
model), `f1.R`, `f2.R` (the fit by my own calculation), `b1.R` to `b7.R` (breaking),
`d1.R` (default engine, base against head), `p1.R` (partitions, another start), `w1.R`,
`w2.R` (`wcpo_bet` in five orders).
