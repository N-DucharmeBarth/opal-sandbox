## What this changes

Issue: #188 (part of #184)

Phased estimation 4/4: `opal_phases()` and the "Phased Estimation"
article.

* **`opal_phases(x, ...)`** builds the cumulative `phases` setting from
  parameter names, e.g. `opal_phases(x, par_sel = 2, rdev_y = 3)`. Each
  named parameter's estimated elements go into that phase, elements fixed
  by the map are `NA`, and other parameters are in phase 1. It returns the
  list for `opal_update(x, phases = )`, checked against `x`. It needs
  resolved parameters and map, and does not build. It errors on unknown
  names, on phases that are not whole numbers of at least 1, on a
  parameter fixed entirely by the map, and on anything the phase validation
  rejects (gaps, random effects not in the last phase). Its docs repeat
  #187's note: random-effect hyperparameters such as `log_sigma_r` go in
  the last phase. Exported, in the pkgdown reference next to
  `opal_multistart()`.
* **Article `vignettes/phased-estimation.qmd`** ("Assessment workflow"),
  fitted live on Opakapaka, renders in about 2 minutes. It covers:
  * `opal_phases()`, the summary, and `opal_fit(verbose = 1)` per phase;
  * the per-phase records, including `par` and `active`;
  * the explicit form, holding `log_B0` again in a middle phase;
  * random effects (`rdev_y` random, with `log_sigma_r` freed alongside in
    the last phase).

  It says plainly that Opakapaka fits well in one phase. It also shows,
  with `opal_multistart()`, that the phase plan, like the start, decides
  which of its two minima (#199) a fit reaches. From the benchmark's eight
  starts, one phase reaches the lower minimum twice. With selectivity held
  in phase 1, every start ends at the higher minimum. The counts in the
  text are computed from the fits. One paragraph adds a test on the IO
  yellowfin AGE model (SS3's solution plus 12 jittered starts): phasing
  selectivity reached the better minimum from 12 of 13 starts, against 11
  of 13 in one phase. It also found a third minimum once and took about
  20% longer per fit, so it showed no clear benefit. Those numbers are
  stated in the text, not refitted.

Builds on #187 (#208). Once that merges, this branch is rebased onto `dev`
and #187's commits drop out.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

A new function and an article only. Fitting is unchanged, and the smoke
timing A/B is expected to show no change.

## Checklist

- [x] `devtools::check()` passes locally (no new NOTEs; examples run)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (new export only)
- [x] Roxygen documentation regenerated if signatures changed

### Verified locally (R 4.6.2, RTMB 2.0)

* New tests for `opal_phases()`: output shape, `NA` where the map fixes,
  the same phase sets as the hand-written list, `opal_update()` keeping the
  identity, and every error.
* Full `devtools::test()`: 0 failures, 0 errors. `R CMD check
  --no-manual --ignore-vignettes`: no new NOTEs.
* Default and fixed-effect phased Opakapaka fits identical to `dev`.
* The article renders with quarto, and its text matches its output.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Fg3Z2qPj3xqMaxDfn
