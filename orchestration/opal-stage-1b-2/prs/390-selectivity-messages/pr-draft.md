# Selectivity: estimates off the length grid, and the slots that a form has (#390)

## What this changes

Closes #390.

* **`summary()` names estimated locations outside the bins of the model**, on both engines: `Selectivity off the grid: a:l50 150 cm (bin midpoints 15 to 95 cm)`. `opal_setup()` says it of the starting values; of the estimates nothing did. In the south Pacific albacore model an index's l50 was estimated at 178 cm on a grid to 129 cm. There the curve only rises or falls over all fish, so the data say little of the location. An estimate of several fleets names them all, and selectivity at age is compared with the ages. The names are in `summary(x)$off_grid`.
* **A wrong slot is answered with the slots that the form has.** `slot = "peak"` on a logistic curve listed `unused_3` to `unused_6`, names of empty places in the 0.2.0 engine. They are no longer listed and no longer accepted as `slot`, which CONFIG-SPEC allowed until now: a value there changed no curve. An import writes them without `slot`, and `index = 3` still reaches them. When forms are mixed the message also gives the versions that have the slot: `version = "b"`.
* **The start of a double normal with the largest count in the first length bin** lay on the edge of the grid, where its ascending limb is undefined, and `opal_setup()` refused opal's own start. It now lies half a bin above; at age, half a year above the first age for annual ages. Only a start on the edge moves.

No fit changes, except that models that stopped at setup for the last reason now run.

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`:

> - `summary()` of a fit names estimated selectivity locations (such as `l50` or `peak`) that lie outside the bins of the model. A wrong `slot` in `parameter_values()` and `priors()` is answered with the slots that the form has and, where forms are mixed, the versions that have it. The default start of a double normal no longer stops `opal_setup()` when the largest count is in the first length bin (#390).

## Numerical impact

- [ ] No change to model output
- [x] Changes model output (described above)

Only a model whose default double normal starts on the edge of the grid is concerned: it stopped at `opal_setup()` and now runs. Every model that ran before gives the same numbers.

## How it was checked

`test-selectivity-messages.R` (39 checks), 3 deliberate mistakes, all noticed. After the review the 22 test files on selectivity, slots, starts, names and imports passed again. Whole suite before it, at 3301e9dc: 222 files, 56,318 checks, no failure; one error in `test-mcmc-processes-v7.R`, which needs the installed package and comes on every branch when the tests run from source. `R CMD check` without tests, vignettes and manual: 2 NOTEs that were there before (`.renvignore`, `head()` and `tail()`).

## What could go wrong

* `slot = "unused_3"` worked until now and is refused. CONFIG-SPEC 5.12a says so, marked *(proposed, #390)*.
* `summary()` has one more element, `off_grid`, which code that compares whole summaries will see.

No vignette changes.

## Checklist

- [ ] `devtools::check()` passes locally (`R CMD check` without tests, vignettes and manual, the tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2GkGazF6ojDRRQzUqS
