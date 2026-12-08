## What this changes

Issue: #186 (part of #184)

Phased estimation 2/4: `opal_fit()` fits an `opal_obj` whose `phases`
(#185) has more than one phase, phase by phase. Fixed-effect models only;
random effects in the last phase follow in #187.

* **Phases before the last** (`.opal_optimise_phases()`, `R/opal-phases.R`):
  each gets its own fixed-effect tape, built like the object's but with the
  object's map with the held elements set to `NA` (map levels kept, so the
  phase's active elements are an in-order subset of the object's and the
  bounds are subset accordingly). It runs `n_passes` `nlminb()` passes,
  with the same `control`, from the current values: the starting values (or
  `start`, #193) in phase 1, then the previous phase's estimates. Priors are
  resolved with the object's map, so a phase's objective is the full
  objective with the held elements fixed.
* **The last phase** is the object's own tape, run through the existing
  steps of `.opal_optimise()` (#195) from where the previous phase ended:
  passes, the Newton polish (#178, once, after the last phase), attachment
  and `opal_check()`. `passes`, `newton`, the gradient fields (#183) and
  `elapsed` (#182) keep their meaning (last phase, final point;
  `elapsed$total` covers every phase).
* **Record:** `fit$diagnostics$optimisation$phases`, one entry per phase
  including the last: `phase`, `free` (parameters with any free element),
  `n_free`, `par` (the full parameter vector at the end of the phase's
  passes, named like `opt$par`, held elements at their held values),
  `active` (same names, `TRUE` where free in the phase), `passes`, `objective`, `max_gradient`, `max_gradient_kkt` and
  `kkt_masked` at the end of its passes, and `elapsed` (`build`, `passes`,
  `total`). Absent for one-phase fits.
* **`verbose >= 1`:** a line per phase naming its free parameters, before
  its pass lines.
* Models with random effects and more than one phase stop with an error
  ("not yet supported"; #187).
* Review (Copilot): a phase's map keeps the map's own level order (RTMB
  orders a parameter's active elements by level, not position; Opakapaka's
  `par_sel` map is out of element order), and each phase checks element by
  element that its free elements sit at the same active positions as in
  the model; a phase's `kkt_masked` uses the full layout's names
  (`rdev_y[2]`), through a new `labels` argument of the internal KKT
  helper. Tests cover reordered and shared-level maps with unequal and
  equal starts against a one-phase fit of the phase's model.
* With one phase (`phases` `NULL`, `list()` or all ones) only the phase
  sets are computed: same `opt`, evaluation counts and record.
* Documented in `opal_fit()`'s Details and `opal_obj()`'s `phases`; NEWS.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

The default (one phase) is unchanged; the smoke timing A/B is expected to
show no change in counts.

## Checklist

- [x] `devtools::check()` passes locally (see below; no new NOTEs)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (none: phases only act when set)
- [x] Roxygen documentation regenerated if signatures changed

### Verified locally (R 4.6.2, RTMB 2.0)

* Default path against `dev` (`cb21045`) in separate libraries, Opakapaka
  quickstart: identical `opt`, optimisation record (apart from elapsed
  times) and identity; same `fn`/`gr` counts.
* New tests (`tests/testthat/test-opal-phases.R`): one phase identical to
  unphased; a two-phase Opakapaka fit reaching the one-phase optimum and
  passing `opal_check()` with `newton_steps`; cumulative and explicit forms
  identical; held elements unchanged; `start` with phases; three explicit
  phases holding a parameter again in the middle; `verbose`; the `par` /
  `active` invariants of every phase; random effects refused with two
  phases.
* Full `devtools::test()`: 0 failures, 0 errors.
* `R CMD check --no-manual --ignore-vignettes`: no new NOTEs.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Fg3Z2qPj3xqMaxDfn
