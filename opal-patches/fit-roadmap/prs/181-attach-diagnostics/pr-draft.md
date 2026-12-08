## What this changes

Issue: #181 (part of #180)

`opal_attach_fit()` gains `diagnostics = list()`: a named list, validated
with `.opal_validate_named_list()` and checked for portability, stored as
`x$fit$diagnostics` (replacing any the object held; the default stores none,
as before). Custom-optimiser workflows (multi-start, other optimisers,
case-study scripts) can now record timings, gradients or multi-start results
there instead of in `provenance$metadata`.

`.opal_optimise()` passes its optimisation record (`n_passes`, `passes` and,
with `newton_steps`, `newton`) through the argument instead of writing
`x$fit$diagnostics$optimisation` after attaching. The stored object is the
same as before.

* `R/opal-lifecycle.R`: the argument, its roxygen, and `.opal_optimise()`.
* `tests/testthat/test-attach-diagnostics.R`: storage and round trip through
  `opal_save()` / `opal_read()`, diagnostics not part of the fit identity,
  reattaching replaces rather than merges, invalid input (not a list,
  unnamed, duplicated names, a function) errors, and `opal_fit()`'s record
  keeps its fields.
* `man/opal_attach_fit.Rd`, NEWS.

## Numerical impact

Numerically inert: the optimiser's path and the stored fit are unchanged.
The smoke timing A/B is expected to be unchanged.

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (new argument last, default unchanged; stored fits need no regeneration)
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KaQqDeR9EsZZgFC6D
