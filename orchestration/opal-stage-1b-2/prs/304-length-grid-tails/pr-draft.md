# New setting `length_grid_tails`: fish beyond the length bins (#304)

## What this changes

Lengths at age are normally distributed, so some fish of an age are shorter than the first length bin or longer than the last. opal 0.2.0 cuts the lengths of each age at the bins and rescales the rest to 1. Stock Synthesis counts these fish in the first and last bin. The new setting `length_grid_tails` offers both:

* `"renormalise"`: the rule of 0.2.0. **Both presets have it for now, so no result changes with this pull request.**
* `"accumulate"`: the rule of Stock Synthesis, on the new engine only. `setting(cfg, "length_grid_tails", "accumulate")`, then `opal_setup(cfg, engine = "event_walk")`.

The setting acts on everything that uses length at age: selectivity, the weight of the fish taken, weight, maturity, fecundity and natural mortality at length, length and weight compositions, and the start of B0. It works with estimated growth and by partition. Under `"accumulate"` the shares of an age sum to 1 without a division, so nothing goes missing or jumps when an age leaves the grid.

A fish counted in an end bin has the weight, maturity and selectivity of the middle of that bin, as in Stock Synthesis. When an end bin holds much of an age, the remedy is a longer grid.

**Messages.** `opal_setup()` says when the setting is not the preset's (`setup_length_grid_tails`, new). The message on a grid that ends too low says what becomes of longer fish under each value. Natural mortality by length with an age off the bins stops setup under `"renormalise"`, as before; under `"accumulate"` the age has the mortality of the end bin, and a message names it, unless mortality is the same in every bin. The 0.2.0 engine does not run `"accumulate"`: `opal_setup()` names the setting and the new engine, and `opal_obj()` stops.

### What could go wrong

* **A grid that is too short goes unnoticed.** `"accumulate"` hides the problem better than `"renormalise"`, because the fit looks reasonable. With `io_yft` cut at 150 cm, spawning biomass of the last year is 33% too high (76% with `"renormalise"`). The message on the grid's upper end comes under both values; there is none for the lower end. At the lower end the two values hardly differ: with `io_yft` cut at 35 cm the last year's spawning biomass is about 6% too low with both.
* **Fecundity made with the other rule.** In a model with as many length bins as ages, `opal_config()` writes the default fecundity at age with the rule of that moment. `setting()` now calculates it again, unless growth or the length-weight relationship was changed since (then it matches neither rule; mostly older than this change, and it gets an issue of its own), and `opal_setup()` says when a direct edit of `cfg$settings` has left the old one. A fecundity that was imported with `opal_from_legacy()`, or that the user gave or edited, stays. The starting value of B0 stays too; it is only a start.
* **An object of the new engine saved before this change** has to be set up again: building it stops with an error that says how. Only objects of the development version are concerned.

### Decided, and when it takes effect

You decided on 2026-12-30: the default preset uses `"accumulate"`, the legacy preset `"renormalise"`. The default preset changes with the pull request that makes the new engine the default, because the 0.2.0 engine cannot run `"accumulate"`. It is one word in `R/opal-config.R` (`.opal_preset_length_grid_tails`). The decision is in `dev/DESIGN.md` section 9; `dev/ENGINE-SPEC.md`, `dev/CONFIG-SPEC.md` and the help of `opal_config()` say when it comes. Still *(proposed)* are the details in ENGINE-SPEC 9.1 and the messages `setup_length_grid_tails` and `setup_fecundity_length_grid_tails`.

This pull request changes no vignette. The later change moves the article `io-yft-new-interface` (by about 0.001%, judged from `io_yft`; not rerun) and no other vignette.

### NEWS entry

```
- New setting `length_grid_tails` for fish that are shorter than the first
  length bin or longer than the last. `"renormalise"`, the present default, rescales the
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
- [x] Backward compatibility considered, and any breaking change documented (a configuration without the setting means `"renormalise"`; saved objects of the new engine have to be set up again)
- [x] Roxygen documentation regenerated if signatures changed (help of `opal_config()` and `setting()`)

## Tests

Whole suite with `NOT_CRAN=true`: 51,294 checks in 190 files, 0 failures, 39 skipped. The extended tests of the files concerned pass too. The comparison with stored values of opal 0.2.1 passes; the one with opal 0.2.1 itself needs its library and runs in CI.

`test-length-grid-tails.R` (about 6 s) compares the shares with those that Stock Synthesis printed for North Pacific blue shark and swordfish. A separate calculation with the approximation of the normal curve that Stock Synthesis uses gives all 6 printed digits; opal, with the exact curve, is within 1e-6. Whole models on bins that are too short at both ends are compared with a count of every class of fish by plain loops. Of 47 mistakes made on purpose all are noticed; three were not at first, and the tests were extended for them. An independent review found no wrong number under `"renormalise"` and a second calculation of its own agrees with `"accumulate"`; its points are in, as are those of a second review by another tool.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2EqU55x8KrSZkyhjLS
