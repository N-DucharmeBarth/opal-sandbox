# New setting `length_grid_tails`: fish beyond the length bins (#304)

## What this changes

Lengths at age are normally distributed, so some fish of an age are shorter than the first length bin or longer than the last. opal 0.2.0 cuts the lengths of each age at the bins and rescales the rest to 1. Stock Synthesis counts these fish in the first and last bin. The new setting `length_grid_tails` offers both:

* `"renormalise"`: the rule of 0.2.0. **Both presets have it, so no result changes with this pull request.**
* `"accumulate"`: the rule of Stock Synthesis, on the new engine only. `setting(cfg, "length_grid_tails", "accumulate")`, then `opal_setup(cfg, engine = "event_walk")`.

The setting acts on everything that uses length at age: selectivity, the weight of the fish taken, weight, maturity, fecundity and natural mortality at length, length and weight compositions, and the start of B0. It works with estimated growth and by partition. Under `"accumulate"` the shares of an age sum to 1 without a division, so nothing goes missing or jumps when an age leaves the grid.

A fish counted in an end bin has the weight, maturity and selectivity of the middle of that bin, as in Stock Synthesis. When an end bin holds much of an age, the remedy is a longer grid.

**Messages.** `opal_setup()` says when the setting is not the preset's (`setup_length_grid_tails`, new). The message on a grid that ends too low says what becomes of longer fish under each value. Natural mortality by length with an age off the bins stops setup under `"renormalise"`, as before; under `"accumulate"` the age has the mortality of the end bin, and a message names it. The 0.2.0 engine does not run `"accumulate"`: `opal_setup()` names the setting and the new engine, and `opal_obj()` stops.

### What could go wrong

* **A grid that is too short goes unnoticed.** `"accumulate"` hides the problem better than `"renormalise"`, because the fit looks reasonable. With `io_yft` cut at 150 cm, spawning biomass of the last year is 33% too high (76% with `"renormalise"`). The message on the grid's upper end comes under both values; there is none for the lower end, where the study finds little effect.
* **Starting values that `opal_config()` has written stay** when the setting is changed afterwards: B0 and, in a model with as many bins as ages, fecundity at age.

### To decide

Which value the default preset gets. The choice is one word in `R/opal-config.R` (`.opal_preset_length_grid_tails`) and is not made here. The study (`study/README.md` in the sandbox) recommends `"accumulate"` for the default preset, from the pull request on that makes the new engine the default: before that, `opal_setup()` with the default engine would refuse every configuration of the default preset. The bundled models change by at most 0.08% in spawning biomass.

With `"accumulate"` the article `io-yft-new-interface` changes (by about 0.001%, judged from `io_yft`; not rerun). No other vignette does. With `"renormalise"` nothing changes.

### NEWS entry

```
- New setting `length_grid_tails` for fish that are shorter than the first
  length bin or longer than the last. `"renormalise"`, the default, rescales the
  lengths of each age to the bins, as before. `"accumulate"` counts these fish in
  the first and last bin, as Stock Synthesis does. It needs the new engine:
  `opal_setup(cfg, engine = "event_walk")` (#304).
```

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

On Opakapaka, `io_yft`, `opal_baseline` and `wcpo_bet`, on the new engine under both presets and on the 0.2.0 engine, the objective, its gradient, all results and all messages are identical to `dev` to the last bit. `"accumulate"` makes the calculation slightly shorter (3 to 8% fewer operations for the curves).

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output changed)
- [x] Backward compatibility considered, and any breaking change documented (a configuration or saved model without the setting means `"renormalise"`)
- [x] Roxygen documentation regenerated if signatures changed (help of `opal_config()`)

## Tests

SUITE

`test-length-grid-tails.R` (about 6 s) compares the shares with those that Stock Synthesis printed for North Pacific blue shark and swordfish. A separate calculation with the approximation of the normal curve that Stock Synthesis uses gives all 6 printed digits; opal, with the exact curve, is within 1e-6. Whole models on bins that are too short at both ends are compared with a count of every class of fish by plain loops. Of 27 mistakes made on purpose all are noticed; two were not at first, and the tests were extended for them.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2EqU55x8KrSZkyhjLS
