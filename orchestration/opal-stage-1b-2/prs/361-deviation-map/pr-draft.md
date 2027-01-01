Recruitment deviations by step, by year, fixed and shared, with the bias adjustment that suits the fit (#361, #373)

## What this changes

Closes #361 and #373. For models set up with `opal_setup(cfg, engine = "event_walk")`:

**Which deviation each step takes**

* **One deviation per year.** `recruitment(cfg, deviations = "per_year")` runs: all steps of a model year take one
  deviation, and `sigma_r` is then the standard deviation of a whole year. `"per_event"` runs too; with one
  settlement per step it is the same as `"per_step"`. The engine of 0.2.0 has neither, and setup says so.
* **Fixed and shared deviations.** Under the default preset the penalty counts what is estimated: a fixed deviation
  not at all, one that several steps or ages share once. The legacy preset counts every step, as 0.2.0.
* **Simulation.** `simulate()` draws a shared deviation once, with the standard deviation that the penalty gives it, and
  deviations with a normal prior from both densities together. Other random effects are drawn from their normal or
  lognormal prior. Until now it stopped in all three cases.
* **Names.** The deviation of a year is `recruitment_deviation[2003]` in `opal_estimates()`, profiles, comparisons and
  draws. The names of its steps lead to it. `years = 2003` selects it in `parameter_values()` and `priors()`.
  `init_from()` puts the value of a year on each of its steps, also between annual, half-yearly and quarterly models, and
  that of steps with one value on their year. Steps that differ have no place in a model per year: a message names them.
* Rows that share one estimate but have different starting values are an error. RTMB would start at their mean
  without a word.
* **`opal_compare()`** notes when the densities of two fits count other deviations, as when some are fixed in only one
  of them.

**The bias adjustment**

* **Random or sampled deviations always have the bias adjustment that they need**: 1, whatever the configuration has.
  A ramp is used by penalised fits only, and setup says when it is set aside. `opal_mcmc()` on a penalised fit samples
  with 1 and says that the fit is then only the start of the chains.
* **A weight (lambda) on the deviations** is the same as another `sigma_r`, and the adjustment follows it. A message
  names the `sigma_r` that it means. A weight of 0 is refused for random and sampled deviations, unless they have a normal prior of their own.
* **A normal prior on random or sampled deviations** is a second density, and the adjustment follows both. With an
  adjustment of 1, a prior with a standard deviation of 0.3 at `sigma_r` 0.6 put mean recruitment 13% too low. A prior of any
  form beside an estimated `sigma_r` is refused, on both presets: the message names both ways out.
* **`opal_bias_adjust()`, `methot_taylor_ramp()` and `opal_tune_sigma_r()` work on the new engine**, also with shared
  deviations, one deviation per year and weights. They write their values into the configuration of the result, so
  `opal_setup(x$config, engine = "event_walk")` builds the adjusted model, with its phases.
  Phases given with `opal_update(x, phases = )` are the object's own: a tuned object keeps them, without `sigma_r`, and its
  configuration, which never had them, still does not. `methot_taylor_ramp()` returns a table per
  block with the names of the deviations.
* **A deviation at its bound** has the standard error that it would have without the bound. With an adjustment of 0,
  as on the engine of 0.2.0, refits can go to and fro for ever: in 240 simulated fits 180 settled, and all 240 now.
* **`init_from()` keeps fixed values.** Values that the configuration holds fixed now stay, on both engines;
  `fixed = "replace"` takes those of the fit, as before. A message names those that differ, with both numbers and the
  other option. The help has an example of each. It also takes the bias adjustment that a penalised fit of the new
  engine used, and says so. A penalised configuration keeps its own when the fit has random deviations, and, unless
  `fixed = "replace"`, its whole adjustment when any value of it is other than 0 and 1, such as a ramp.


The formula for shared and weighted deviations is Methot and Taylor's (2011, doi:10.1139/f2011-092) with the variance
that the penalty gives the deviation in place of 1. It was derived and tested for this change: exact in linear
models, and mean recruitment within 0.5% of the curve in simulations of an annual and a quarterly model.
`dev/ENGINE-SPEC.md` R35 has the assumptions and the size of the error where they do not hold.

`dev/ENGINE-SPEC.md` R33, R34 and R36 and `dev/CONFIG-SPEC.md` have the rules. One differs from the proposal there: a
fixed deviation keeps its place in the parameter vector, instead of a zero row and a constant, so that its value
stands in one place only.

## Numerical impact

None on the bundled models with the legacy preset. Objective and gradient of Opakapaka, `io_yft`, `opal_baseline`
and `wcpo_bet` are those of the base to the last bit, at the start and at a perturbed point.

With the default preset, deviations that are fixed leave the penalty. On `io_yft` (28 fixed initial-age deviations)
the objective is lower by a constant, 11.427; gradient and estimates are the same. The estimate of `sigma_r` does
change where a model estimates it and holds deviations fixed: it is no longer pulled down by these.

`init_from()` gives other starting tables when the fixed values of the configuration and of the fit differ (above).

Under the default preset a deviation fixed at 0 has no bias adjustment, also where the configuration has a value for
it, for example from an imported ramp. Setup says so.

`opal_bias_adjust()` and `opal_tune_sigma_r()` give the same Opakapaka fits on both engines, to
10 digits.

Fits with random deviations and MCMC of models with a ramp change, as decided. Bundled models with a ramp:

| Model | Mean of the ramp | B0, Laplace fit with the ramp | B0, Laplace fit now | Change |
|---|---|---|---|---|
| Opakapaka, random recruitment deviations | 0.77 | 4,379 | 4,494 | +2.6% |
| Opakapaka, random initial-age deviations too | 0.77 | 4,292 | 4,480 | +4.4% |
| `io_yft` | 0.51 | 3,844,391 | 4,144,865 | +7.8% |

Both are set up as penalised fits, so only a user who makes the deviations random, or samples them, sees this.
`opal_baseline` and `wcpo_bet` have an adjustment of 1 and do not change.

- [ ] No change to model output
- [x] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (run without tests and vignettes: no error or warning, 2 notes, neither
      from this change; the test suite was run separately, file by file, with `NOT_CRAN=true`: 225 files,
      56,513 checks, no failure, 42 skipped)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (golden values unchanged;
      tests of the new engine that said "until #361" have the new penalty, worked out by hand)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

## NEWS entry

- With the new engine (`opal_setup(cfg, engine = "event_walk")`) recruitment deviations can be one per model year
  (`recruitment(cfg, deviations = "per_year")`), whose `sigma_r` is the standard deviation of a whole year. Under the
  default preset the penalty counts a deviation that several steps or ages share once, and a fixed one not at all.
  `simulate()` draws shared deviations,
  deviations with a normal prior from both densities, and other random effects from their normal or lognormal
  prior. Rows of `parameters` that share one estimate must have the same `init`
  (#361).
- With the new engine (`opal_setup(cfg, engine = "event_walk")`) recruitment deviations that are random effects or
  sampled by MCMC always have the full bias adjustment; a ramp is for penalised fits only. Laplace fits and MCMC of
  models with a ramp change (B0 is higher: on Opakapaka 2.6% with random recruitment deviations and 4.4% with random
  initial-age deviations too; on `io_yft` 7.8%). With a weight (lambda) on the deviations
  the adjustment follows the weight.
  A prior on such deviations beside an estimated `sigma_r` is an error now: fix `sigma_r` or take the prior off (#361).
- `opal_bias_adjust()`, `methot_taylor_ramp()` and `opal_tune_sigma_r()` work on the new engine, also when several
  steps or ages share a deviation, and write their result into the configuration of the fit. `init_from()` takes the
  bias adjustment of such a fit where both are penalised (#361, #373).
- `init_from()` now keeps the values that the configuration holds fixed. A script that relied on taking those of the
  fit, for example a `sigma_r` found by `opal_tune_sigma_r()`, needs `init_from(cfg, fit, fixed = "replace")` (#373).

## What could go wrong

- A model with random or sampled recruitment or initial-age deviations, a prior on them and an estimated `sigma_r` stops
  now, also with a prior on a single year, and `opal_mcmc()` after a penalised fit of such a model. The message
  has the calls that fix `sigma_r` or take the prior off.
- A model of the new engine that was saved before this change, with fixed or shared deviations or not, has another
  form of the engine's tables. `opal_read()` still gives the object, but fitting it further stops and asks for a new
  object made from `x$config`.
- `sigma_r` for years is not that of quarters. Four independent quarters with 0.6 vary a year by about 0.32. The help
  of `recruitment()` says so.
- A configuration whose shared rows have different `init` stopped nowhere before and is an error now. The message
  names the values.
- The deviations of a fit per step that differ within a year have no place in a model per year. `init_from()` names them and leaves the start
  as it is.
- A script that takes fixed values over with `init_from()` gets those of its configuration now. The message says so
  and gives the call. The developer article `dev/vignettes/io-yft-matches-0.2.0.qmd` and the recipe in the help of
  `opal_tune_sigma_r()` need the fixed values of the fit and have the new option. No other vignette and no script of the
  case studies uses `init_from()`.
- The formula takes the true deviations to be shared as in the fit. When four quarters share one deviation but are
  independent in truth, B0 comes out about 9% too high. The help says so.
- A penalised fit and the MCMC run that starts from it are two models when the fit has a ramp. The message says so.
- The legacy preset counts a shared deviation once per step, so its standard deviation is `sigma_r / sqrt(m)`. The
  functions accept such fits now and a message names that value.
- Under the legacy preset a weight does not change the adjustment, and the three functions refuse such fits.
- `methot_taylor_ramp()` returns another shape for the new engine. A script that reads `$b_y` gets `NULL` there.
- A short series can still be off the curve: with an index of five years alone and an unknown B0, estimated recruits
  were 12% above it, and on it with B0 and catchability known. The help says so.
- A fit of the 0.2.0 engine gives `init_from()` no adjustment, as before; the message stays.

Vignettes: none shows the new engine yet. The one on recruitment should show `opal_bias_adjust()` with a
configuration when the new engine becomes the default.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Fa87rBtKGY4VUdVru
