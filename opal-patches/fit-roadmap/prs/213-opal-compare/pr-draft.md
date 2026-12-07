## What this changes

Issue: #213

New functions for comparing fitted objects. Nothing in fitting changes.

* **`opal_compare(..., what = c("fit", "diagnostics"), parameters = FALSE, reference = 1L)`**
  takes fitted `opal_obj`s, named or as one list (e.g.
  `opal_multistart(keep = "all")$fits`), and returns one row per fit. The
  result is a data frame of class `opal_comparison` with a compact
  `print()`.
  * `"fit"`: `objective`, `delta` (above the lowest), `n_par`,
    `convergence`, `max_gradient`, `positive_hessian`, `check_passed`.
    `max_gradient` comes from the stored `opal_check()`, or from the
    optimisation record for an unchecked fit. The other two check columns
    are `NA` without a check.
  * `"diagnostics"`: `n_passes`, `n_phases`, `newton_steps`,
    `newton_stopped`, `max_gradient_opt`, `max_gradient_kkt`,
    `n_kkt_masked`, `elapsed_build`, `elapsed_total`, `fn_evals`,
    `gr_evals`. The evaluation counts are summed over every pass of every
    phase. Any value a fit lacks is `NA`.
  * `parameters = TRUE` adds `max_abs_par_diff` and `largest_diff` against
    the `reference` fit. `largest_diff` is named in `opt$par` order, and
    fits with different layouts error.
  * `what = "phases"` (on its own) stacks the fits' phase records.
* **`opal_phase_records(x)`** returns one row per phase: `phase`, `free`,
  `n_free`, `objective`, `max_gradient`, `max_gradient_kkt`, `n_passes`,
  `elapsed`, and `par` and `active` as list columns. An unphased fit gives
  one row describing the whole fit.
* **`opal_par_index(x, names, to = c("array", "par"))`** converts between
  names in `opt$par` order (`par_sel[2]`, the second *estimated*
  selectivity parameter) and array notation (`par_sel[1, 2]`), in both
  directions. A shared map level lists every element it stands for, and an
  element the map fixes gives `NA`. It checks its layout against the
  build. This is the confusion behind #199's `par_sel[1]`.
* `opal_multistart()` builds its table with the same extractor. Its output
  is unchanged, including `NA` `max_gradient` for unchecked fits.
* The Phased Estimation article now uses `opal_compare()` and
  `opal_phase_records()` instead of its local `compare()` helper and
  hand-built tables. It also compares the two Opakapaka minima with
  `parameters = TRUE` and converts their most different parameter with
  `opal_par_index()`.
* All three functions are in the assessment workflow family and the
  pkgdown reference. NEWS updated.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

Fitting is unchanged, and the smoke timing A/B is expected to show no
change.

## Checklist

- [x] `devtools::check()` passes locally (no new NOTEs; examples run)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (new exports only; `opal_multistart()` output identical)
- [x] Roxygen documentation regenerated if signatures changed

VERIFICATION

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Fg3Z2qPj3xqMaxDfn
