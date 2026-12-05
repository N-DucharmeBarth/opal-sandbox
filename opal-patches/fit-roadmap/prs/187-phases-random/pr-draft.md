## What this changes

Issue: #187 (part of #184)

Phased estimation 3/4: phased fits (#186) of models with random effects.
The random effects are estimated in the last phase only.

* Lifts #186's "not yet supported" error.
* **Earlier phases** are fixed-effect fits, as in #186. The random-effect
  parameters are mapped `NA` on the phase's tape (which has no `random`)
  and held at the object's values: the starting values (e.g. zero
  deviations), or a fitted object's. They are not held at the runtime's
  `last.par`, because building the runtime runs a Laplace evaluation that
  moves them to the inner optimum. The object's active layout leaves the
  random-effect parameters out (RTMB integrates them out), so `par` and
  `active` in the phase records cover the fixed effects, like `opt$par`.
  An earlier phase's `objective` is the joint objective at the held random
  effects, not the Laplace marginal.
* **The last phase** runs on the object's own tape with its full `random`,
  through the existing passes, Newton polish (#178: with random effects a
  warning and no steps), attachment and `opal_check()`. Its gradient
  fields (`max_gradient`, `max_gradient_kkt`, `kkt_masked`) are taken from
  the final-point gradient that attachment already computes. The polish
  never moves a random-effect fit, so this is the same point. It avoids a
  second Laplace gradient, which is costly and would shift the next inner
  optimisation's starting point.
* `verbose`: the last phase's line names the random effects that are
  integrated out.
* Docs (`opal_fit()` Details, `opal_obj()`'s `phases`): put parameters
  that the random effects' distribution depends on (such as `log_sigma_r`
  for `rdev_y`) in the last phase too. If they are estimated against held
  zero deviations, they are pulled towards their bounds.
* One-phase fits and fixed-effect phasing are unchanged.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

The default (one phase) and fixed-effect phasing are unchanged. The smoke
timing A/B is expected to show no change in counts.

## Checklist

- [x] `devtools::check()` passes locally (see below; no new NOTEs)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (none: removes an error)
- [x] Roxygen documentation regenerated if signatures changed

VERIFICATION

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Fg3Z2qPj3xqMaxDfn
