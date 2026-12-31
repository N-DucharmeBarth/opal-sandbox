The bias adjustment follows the way of estimating; adjustment and sigma_r tuning on the new engine (#361, #373)

## What this changes

Closes #361 and #373. For models set up with `opal_setup(cfg, engine = "event_walk")`:

* **Random or sampled deviations always have the bias adjustment that they need**: 1, whatever the configuration has.
  A ramp is used by penalised fits only, and setup says when it is set aside. `opal_mcmc()` on a penalised fit samples
  with 1 and says that the fit is then only the start of the chains.
* **A weight (lambda) on the deviations** is the same as another `sigma_r`, and the adjustment follows it. A message
  names the `sigma_r` that it means. A weight of 0 is refused for random and sampled deviations, unless they have a
  normal prior of their own: that is then their density, and the adjustment follows its standard deviation.
* **`opal_bias_adjust()`, `methot_taylor_ramp()` and `opal_tune_sigma_r()` work on the new engine**, also with shared
  deviations, one deviation per year and weights. They write their values into the configuration of the result, so
  `opal_setup(x$config, engine = "event_walk")` builds the adjusted model. `methot_taylor_ramp()` returns a table per
  block with the names of the deviations.
* **A deviation at its bound** has the standard error that it would have without the bound. With an adjustment of 0,
  as on the engine of 0.2.0, refits can go to and fro for ever: in 240 simulated fits 180 settled, and all 240 now.
* **`init_from()` keeps fixed values.** Values that the configuration holds fixed now stay, on both engines;
  `fixed = "replace"` takes those of the fit, as before. A message names those that differ, with both numbers and the
  other option. The help has an example of each. It also takes the bias adjustment that a fit of the new engine used
  for the estimated deviations, and says so.
* The scale on which MCMC draws the deviations is one switch in one place, for the test in #351. It is not changed.

The formula for shared and weighted deviations is Methot and Taylor's (2011, doi:10.1139/f2011-092) with the variance
that the penalty gives the deviation in place of 1. It was derived and tested for this change: exact in linear
models, and mean recruitment within 0.5% of the curve in simulations of an annual and a quarterly model.
`dev/ENGINE-SPEC.md` R35 has the assumptions and the size of the error where they do not hold.

## Numerical impact

`init_from()` gives other starting tables when the fixed values of the configuration and of the fit differ (above).

Penalised fits: none. `opal_bias_adjust()` and `opal_tune_sigma_r()` give the same Opakapaka fits on both engines, to
10 digits.

Fits with random deviations and MCMC of models with a ramp change, as decided. Bundled models with a ramp:

| Model | Mean of the ramp | B0, Laplace fit with the ramp | B0, Laplace fit now | Change |
|---|---|---|---|---|
| Opakapaka | 0.77 | 4,292 | 4,480 | +4.4% |
| `io_yft` | 0.51 | 3,844,391 | 4,144,865 | +7.8% |

Both are set up as penalised fits, so only a user who makes the deviations random, or samples them, sees this.
`opal_baseline` and `wcpo_bet` have an adjustment of 1 and do not change.

- [ ] No change to model output
- [x] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (run without tests and vignettes: no error or warning, 2 notes, neither
      from this change; the test suite was run separately, file by file: 218 files, 55,295 checks, no failure, 42 skipped)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (golden values unchanged)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

## NEWS entry

- With the new engine (`opal_setup(cfg, engine = "event_walk")`) recruitment deviations that are random effects or
  sampled by MCMC always have the full bias adjustment; a ramp is for penalised fits only. Laplace fits and MCMC of
  models with a ramp change (with random deviations B0 is 4.4% higher on Opakapaka and 7.8% on `io_yft`). With a weight (lambda) on the deviations
  the adjustment follows the weight (#361).
- `opal_bias_adjust()`, `methot_taylor_ramp()` and `opal_tune_sigma_r()` work on the new engine, also when several
  steps or ages share a deviation, and write their result into the configuration of the fit. `init_from()` takes the
  bias adjustment of such a fit (#361, #373).
- `init_from()` now keeps the values that the configuration holds fixed. A script that relied on taking those of the
  fit, for example a `sigma_r` found by `opal_tune_sigma_r()`, needs `init_from(cfg, fit, fixed = "replace")` (#373).

## What could go wrong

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
- A fit of the 0.2.0 engine gives `init_from()` no adjustment, as before; the message stays.

Vignettes: none shows the new engine yet. The one on recruitment should show `opal_bias_adjust()` with a
configuration when the new engine becomes the default.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Fa87rBtKGY4VUdVru
