# Refit of a fitted random-effect object attaches with the old fit's random effects as inner start

Follow-up to #232.

`opal_fit(x, start = ...)` on an already-fitted object (and so
`opal_multistart()` around a fit, and `opal_attach_fit()` on a fitted
object) builds the attach runtime through the stored-fit branch of
`.opal_obj_make_runtime()` (`R/opal-object.R`). For a model with random
effects, the inner (Laplace) optimisation at the new optimum then starts from
the **old** fit's random effects.

This is deterministic (it depends on the object, not on evaluation history,
so it is not the #232 bug), and it is the same inner start that
`opal_check()` and `opal_read(rebuild = TRUE)` use. But when a start
converges to a different mode whose random effects are far from the old
fit's, the attach evaluation can fail in the same way as #232 (non-finite
inner gradient, NaN objective). Since #232 this is reported as a failed
inner optimisation, and `opal_multistart()` records that start as an error,
so no wrong fit is kept; the start is lost, though. Not reproduced: it needs
a multimodal random-effect model.

**Proposed fix:** in `.opal_optimise_attach()` (`R/opal-lifecycle.R`), pass
the optimiser runtime's `env$last.par.best[env$random]` (already the inner
solution at the new optimum) as the attach runtime's inner start, or attach
on an unfitted copy of the object as `.opal_jitter_centre()` does
(`R/opal-multistart.R`). Test: a refit from a start that converges to a
different optimum attaches and reproduces its objective.

Found by the pre-PR review of the #232 fix.
