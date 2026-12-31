Recruitment deviations by step, by year, fixed and shared on the new engine (#361, part 1)

## What this changes

Part of #361 (the bias adjustment follows in part 2). For models set up with
`opal_setup(cfg, engine = "event_walk")`:

* **One deviation per year.** `recruitment(cfg, deviations = "per_year")` runs: all steps of a model year take one
  deviation, and `sigma_r` is then the standard deviation of a whole year. `"per_event"` runs too; with one
  settlement per step it is the same as `"per_step"`. The engine of 0.2.0 has neither, and setup says so.
* **Fixed and shared deviations.** Under the default preset the penalty counts what is estimated: a fixed deviation
  not at all, one that several steps or ages share once. The legacy preset counts every step, as 0.2.0.
* **Simulation.** `simulate()` draws a shared deviation once, with the standard deviation that the penalty gives it.
  Until now it stopped.
* **Names.** The deviation of a year is `recruitment_deviation[2003]` in `opal_estimates()`, profiles, comparisons and
  draws. The names of its steps lead to it. `years = 2003` selects it in `parameter_values()` and `priors()`.
  `init_from()` puts the value of a year on each of its steps, and that of an annual model on the year.
* Rows that share one estimate but have different starting values are an error. RTMB would start at their mean
  without a word.

`dev/ENGINE-SPEC.md` R33, R34 and R36 and `dev/CONFIG-SPEC.md` have the rules. One differs from the proposal there: a
fixed deviation keeps its place in the parameter vector, instead of a zero row and a constant, so that its value
stands in one place only.

## Numerical impact

None on the bundled models with the legacy preset. Objective and gradient of Opakapaka, `io_yft`, `opal_baseline`
and `wcpo_bet` are those of the base to the last bit, at the start and at a perturbed point.

With the default preset, deviations that are fixed leave the penalty. On `io_yft` (28 fixed initial-age deviations)
the objective is lower by a constant, 11.427; gradient and estimates are the same. The estimate of `sigma_r` does
change where a model estimates it and holds deviations fixed: it is no longer pulled down by these.

- [ ] No change to model output
- [x] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (run without tests and vignettes: no error or warning, 2 notes, neither
      from this change; the test suite was run separately, file by file: 216 files, 55,124 checks, no failure, 42 skipped)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (golden values unchanged;
      four tests of the new engine that said "until #361" have the new penalty, worked out by hand)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

## NEWS entry

- With the new engine (`opal_setup(cfg, engine = "event_walk")`) recruitment deviations can be one per model year
  (`recruitment(cfg, deviations = "per_year")`), whose `sigma_r` is the standard deviation of a whole year. Under the
  default preset the penalty counts a deviation that several steps or ages share once, and a fixed one not at all.
  `simulate()` draws shared deviations. Rows of `parameters` that share one estimate must have the same `init`
  (#361).

## What could go wrong

- A model of the new engine that was saved before this change, with fixed or shared deviations or not, has another
  form of the engine's tables. `opal_read()` still gives the object, but fitting it further stops and asks for a new
  object made from `x$config`.
- `sigma_r` for years is not that of quarters. Four independent quarters with 0.6 vary a year by about 0.32. The help
  of `recruitment()` says so.
- A configuration whose shared rows have different `init` stopped nowhere before and is an error now. The message
  names the values.
- The deviations of a fit per step have no place in a model per year. `init_from()` names them and leaves the start
  as it is.

Vignettes: none shows the new engine yet.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Fa87rBtKGY4VUdVru
