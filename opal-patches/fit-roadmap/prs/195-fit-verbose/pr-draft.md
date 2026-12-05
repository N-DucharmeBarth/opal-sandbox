Issue: #195

## What this changes

`opal_fit()` gains `verbose` (object path only), default
`getOption("opal.verbose", 0L)`, so a long fit can be followed:

* `0`: silent, as now.
* `1`: one line per `nlminb()` pass (objective, convergence code, maximum
  absolute gradient, iterations, elapsed time), one for the Newton polish
  when `newton_steps > 0` (steps, max gradient before and after, why it
  stopped), and a final line with the total time and the `opal_check()`
  result.
* `2`: level 1 plus `nlminb()`'s iteration trace (`trace = 1` for this
  call only, unless `control` already sets `trace`) and, for random-effect
  models, RTMB's inner-optimisation output (on the transient fitting
  object only).

Output goes through `message()`, so `suppressMessages()` silences it.
`TRUE`/`FALSE` are accepted as `1`/`0`; anything else errors. The level is
not stored on the object (not in `x$control`, nor in any hash).

Example at `verbose = 1` (Opakapaka quickstart, `newton_steps = 5L`):

```
opal_fit: pass 1/2: objective 1832.412128, convergence 0, max gradient 1.77e-02, 113 iterations, 0.1 s
opal_fit: pass 2/2: objective 1832.412128, convergence 0, max gradient 5.77e-03, 22 iterations, 0.0 s
opal_fit: Newton polish: 2 steps, max gradient 5.77e-03 -> 9.03e-12, stopped: gradient below target
opal_fit: done in 3.2 s; check passed (max gradient 9.03e-12)
```

Two commits:

1. **Split `.opal_optimise()` into named steps**, with no change in
   behaviour: argument checks, start, `nlminb()` passes, Newton polish,
   attach and check are separate helpers (`.opal_optimise_check_args()`,
   `.opal_optimise_start()`, `.opal_optimise_passes()`,
   `.opal_optimise_polish()`, `.opal_optimise_attach()`). The next
   `opal_fit()` changes (#193 `start`, #183/#182 per-pass records, #194,
   #186 phases) then each touch one step rather than the same lines.
2. **`verbose`.** Each pass's elapsed time is measured (returned by
   `.opal_optimise_passes()` for #182 to store; not stored here). The
   per-pass max gradient is the one `nlminb()` last evaluated when that was
   at the returned point (it was, for every pass checked), so the line costs
   no extra evaluation; otherwise it is evaluated for fixed-effect models
   (path-neutral there) and shown as `n/a` for random-effect models, where
   an extra evaluation would move the next inner optimisation's start.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

The optimiser's path does not depend on the level. Opakapaka quickstart,
default and `newton_steps = 5L`: `fit$opt` (including `evaluations`), all
passes, the Newton record, `x$control` and the check result are
`identical()` on `dev` (`f5698b4`), after commit 1, and after commit 2 at
`verbose = 0`, `1` and `2`. The smoke timing A/B should show no change in
counts.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check --no-manual --ignore-vignettes`)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (new argument at the end, default silent)
- [x] Roxygen documentation regenerated if signatures changed

Tests (`tests/testthat/test-fit-verbose.R`): level 0 silent; identical
fits at every level for fixed- and random-effect models; one line per
pass, the polish and the final line at level 1, `suppressMessages()`
silences it; level 2 prints the traces and leaves `x$control` unchanged; a
stored `trace` keeps working; `options(opal.verbose =)` sets the default;
invalid levels error.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2GwCfJfEvxbGPotqZV
