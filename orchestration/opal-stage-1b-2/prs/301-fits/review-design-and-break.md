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

## Check of the fixes

Head f85e1f80 against a857378b, in a library of my own built from the head. Everything
below was run unless marked "read". The worktree is unchanged.

**Result: nothing blocking. Two texts have to change (A, B), and there are three nits.**

### Still to change

**A. "With random effects and no fixed effect there is no runtime" is not true in
general.** It stands in ENGINE-SPEC (the new *(proposed)* sentence just before R29), in the
row `fit_nothing_estimated` of CONFIG-SPEC, in the comment above
`.opal_check_estimates_any()` and in `notes.md` ("For part C: a grid point with only
random effects free needs its own way"). It is what happens on the test's model, on both
engines: the inner optimisation fails at the start ("Newton failed to find minimum"). On
my small model (12 random deviations, everything else fixed) `opal_build()` works, the
runtime gives the Laplace objective (919.808755), `opal_report()` gives the values at the
configured random effects (objective terms 925.071362) and `opal_diagnose()` passes.
The error of `opal_fit()` is right either way. *Effect*: part C would be designed around
a limit that is a property of one model's start. *Fix*: say "may have no runtime, when
the inner optimisation fails at the start"; the message can then name `opal_report()` for
both cases, or keep leaving it out.

**B. EPO bigeye: the evidence does not carry "not minima of their own" for every end.**
What I ran (0.2.0 and new engine, the stored O2):
* The end at 6186.172630 (0.2.0 in the new engine's order) leaves in the sixth pass of
  eight and reaches 6169.817972. It lies 3.3 from the new engine's end in one selectivity
  parameter (1.5, 1.1, 1.0 in others), and the objective on the straight line between the
  two is 6169.818 at all 21 points. The free Hessian there has 9 eigenvalues below 1e-6.
  Jitter of 1e-4 to 1e-2 comes back to 6169.8180. So 6169.818 is a flat valley, not a
  point: confirmed.
* The end at 6176.949750 (0.2.0, reversed order) is another thing. Twelve more passes
  stay there, each with "false convergence" after 1 to 14 iterations; L-BFGS-B stays
  there too. Three selectivity parameters are at bounds. The gradient of the free
  parameters is 0.86, but a step of 1e-6 down it *raises* the objective by 2.5e-5 (1e-5:
  0.0017; 1e-3: 0.33). On the line to the valley the objective falls with bumps (6175.369,
  6175.381; 6172.449, 6172.485; 6170.525, 6170.721). So a gradient of 0.86 does not show
  that this end is no minimum: the surface is very sharply curved or not smooth there,
  and no optimiser I tried finds a way down. A jitter of 0.1 from the valley ends at
  6170.2099 and stays for 8 passes, a third such place.
The sentence in `notes.md` "the ends are not minima of their own: the gradient there is
0.02 to 0.9 ... `nlminb()` stops early on it" is therefore right for 8 of the 10 and not
shown for 6176.95 and 6186.17 by what the notes give (after their 6 more passes these two
have gradients of 0.005 and 0.013, like the ends in the valley). The sentence of
`pr-draft.md` is nearly right ("most such fits reach 6169.8"); "where the optimiser stops
on them" should not put every stop down to flat directions. Suggested: "The surface has
a flat valley at 6169.818 and sharp places with selectivity parameters at their bounds
where an optimiser can stall (for example 6176.95). Where a fit stops depends on
rounding, which the order of the parameters and the engine both change. Both engines
give the same objective at every such point." What matters for this PR, that the engines
agree, holds.

### `wcpo_bet` with the bundled inputs: the triage's number is right, mine was wrong

My 92426.928411 was one pass of `nlminb()`, which says "relative convergence" there with
a gradient of 10.8. I took its word and should have looked at the gradient. Rerun, five
orders of the parameters: pass 1 ends at 92426.928411 in all five; pass 2 at 92360.15199
to 92360.15200; passes 3 and 4 at 92360.151991 to 92360.151995, with gradients of 0.006
to 0.09 and ends up to 0.0035 apart in a parameter. The Hessian at the end is positive
definite (smallest eigenvalue 0.28). `opal_fit(x, newton_steps = 5)` from the bundled
start gives 92360.151990096 with a gradient of 1.6e-11 and passes, as in the table of
`notes.md`. Without Newton steps `opal_fit(x)` ends at 92360.151999 and fails only the
gradient (0.035): the table's header says `newton_steps = 5`, so the texts are right.
My sentence above ("with the bundled inputs ... the same five orders end at the same
point") holds for the first pass only.

### My points

| Point | Found |
|---|---|
| F1 | Fixed. The error names `opal_fit(x, start = )` and says that `parameter_values(init = )` moves the default prior; only when `parameters` is among the refused arguments. As copied, with `opal_rtmb(x)$par` and `log_B0` moved by 0.7: 584.821035674, the fit's own objective. Help of `opal_update()` and `opal_fit()` read. Without the advice the test fails (mistake on purpose) |
| F2 | Fixed, see A. All fixed: class `opal_fit_nothing_estimated`, also with `control`, `start = numeric(0)`, on a built object and with `check = FALSE`; `opal_report()` and `opal_diagnose()` work as the message says; the copied `parameter_values(cfg, "B0", estimate = TRUE)` gives a model that fits. Random effects only: the same class, the other text. One fixed effect beside random effects fits, with phases and without, to the same 899.175582066; a refit of it too. A first phase with nothing free is refused as before ("Phase numbers must be contiguous from 1"). Without the check the test fails |
| F3 | Fixed. 33 attachments and 2 fits on the default engine, base 103bd2cf against the head (right ones, wrong layout, names, objective off by 5e-7 and by 0.01, outside bounds, NA, Inf, not converged, no convergence, wrong types, functions and environments inside, on a fitted object, another model's `opt`, random effects each way): all 35 results `identical()`, with warnings, messages, error classes and texts. The cache at its limit of 2 holds the same after a reattachment and after an attachment in both |
| F6 | Fixed, one nit (N-b). Phases: the printed list, evaluated, is accepted and fits to 594.1581161619, the fit without phases; with two deviations fixed the list has `NA` in their places and works. Weight 0: on both engines the copied calls (index; length compositions of two fleets) remove the warning |
| F7 | Read: two sentences in the help of `opal_diagnose()` and one in the warning say it |

### The usual reviewer's points

* **S1**: with `.opal_numeric_pass(x$parameters, inputs)` in `.opal_model_diagnosis()` the
  new test "a check judges the fit, not the start" fails. Fixed.
* **N1**: no `scale = 1` left in the spec files; `expect_within()` compares the largest
  absolute difference and the names (read), 45 calls in the four files.
* **N2**: biology of the last version only, and of the first only; bias adjustment in
  reverse order, and by row; steepness from 0: each makes a test of `test-values-v7.R`
  fail. Without mistakes the file passes (39 s).

### Nits

* **N-a. An empty `opt` attaches to a model with nothing to estimate.**
  `opal_attach_fit(x, list(par = setNames(numeric(0), character(0)), objective = <the
  model's>, convergence = 0L))` gives a fitted object with no estimates and the warning
  "The fit check failed; results are retained. Wrong range component." It can be saved
  and read; `opal_fit()` of it stops with the new error. ENGINE-SPEC now says that such
  a model has no fit. Suggest the same classed error in `opal_attach_fit()`.
* **N-b. The copied phases do not always work.** `opal_update(x, phases = list(log_B0 =
  1, log_cpue_q = 3, rdev_y = rep(2, 12)))` (the random effect alone in the middle
  phase) advises `list(log_B0 = 1, log_cpue_q = 3, rdev_y = rep(3, 12))`, which is refused:
  "Phase numbers must be contiguous from 1; `phases` uses 1, 3". Leave the list out when
  moving the random effect empties a phase, or number the phases again.
* **N-c.** `R/opal-cache.R`: the long line of the changed comment (read).

### Not checked

`R CMD check`, the whole suite, R 4.5.3, times: the worker's numbers in `notes.md` are
taken as given. The second end of the notes' table that stays (6186.173 after their six
passes) left in my run after five more; I did not look at it further.

Scripts and outputs: `/tmp/claude-0/s/001378285473/scratchpad/design-check/fix2/`
(`c1.R`, `c1b.R`, `c2.R`, `c3.R`, `m1.R`, `w3.R`, `w4.R`, `e1.R`, `e2.R`; `.out` of `c1`, `c2`, `m1`, `e1`, `e2`; `.rds`
of `c2`).
