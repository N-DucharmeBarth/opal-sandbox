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
  `n_free`, `passes`, `objective`, `max_gradient`, `max_gradient_kkt` and
  `kkt_masked` at the end of its passes, and `elapsed` (`build`, `passes`,
  `total`). Absent for one-phase fits.
* **`verbose >= 1`:** a line per phase naming its free parameters, before
  its pass lines.
* Models with random effects and more than one phase stop with an error
  ("not yet supported"; #187).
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

VERIFICATION

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Fg3Z2qPj3xqMaxDfn
