Run the random-effect start check once per fit; jitter and read without it (#279)

## What this changes

Closes #279.

1. **A first random-effect fit ran the start check three times.** `opal_fit()`
   built three runtimes (`opal_build()`, the optimiser's and the attach
   runtime in `opal_attach_fit()`), and each ran the #267 start check: a
   Laplace evaluation, a gradient and a Hessian tape. Both later runtimes
   come from `.opal_refit_runtime()`, called after `opal_build()` has checked
   the start, so for random-effect objects it now always builds the runtime
   without evaluating the start (the `check = FALSE` mode refits use since
   #261), fitted or not. Start checks per call, small random-effect fixture:

   | Call | before | after |
   | --- | --- | --- |
   | `opal_fit()` of an unbuilt object | 3 | 1 |
   | two-phase `opal_fit()` | 3 | 1 |
   | `opal_profile()`, 2 values | 4 | 2 |
   | `opal_jitter(fit, 2)` | 1 | 0 |

   The fits are identical (objective and `last_par_best`, tested with
   `identical()`). A check that would fail at the attach step can no longer
   discard a finished optimisation, and a retried check's message appears
   once per fit. Fixed-effect objects are unchanged (their check is one
   evaluation).
2. **`opal_jitter()` on a fitted random-effect object** derives the
   fixed-effect start without evaluating it. A configured start that fails
   the start check no longer stops `opal_jitter(fit, n)`.
3. **The read-time `makeadfun_args` error (#265) names a way out.** For a
   file saved with an unsupported value (`intern = TRUE`, or `integrate`,
   `profile`, `ADreport` set), `opal_read()` now says to recover the
   configuration with `readRDS()`, drop the entry and rebuild with
   `opal_obj()`, with an example naming the file's entries (it keeps the
   stored model configuration and metadata; the test runs it verbatim). Elsewhere the
   message is unchanged.

Stacked on #274's branch (both edit the start check's file); rebased onto
`dev` once #274 merges.

**NEWS** (for the 0.2.2 section):

```
* A random-effect fit runs the start check once: `opal_fit()` no longer
  repeats it on the optimiser and attach runtimes (3 checks per fit before,
  `opal_profile()` with two values 4 before, now 2), and `opal_jitter()` on
  a fitted random-effect object no longer evaluates the start (#279). Fits
  are unchanged.
* `opal_read()` of a file with an unsupported `makeadfun_args` value names
  how to recover its configuration (#279).
```

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

Identical fits (objective and `last_par_best`); fewer evaluations.

## Checklist

- [x] `devtools::check()` passes locally (R CMD check, tests OK; see below)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output change)
- [x] Backward compatibility considered, and any breaking change documented (no API change; one error message extended)
- [x] Roxygen documentation regenerated if signatures changed (no signature changes)

Verification: both changed test files pass, and the four new tests fail on
the base; full suite 0 failures, 0 errors, 3 skips, 9187 passes; R CMD check:
tests OK, the 2 NOTEs already on `dev`; `phased-estimation.qmd` renders with
the same values as before (`random` chunk 2168.93 / 1863.91, sigma_R
0.3037869).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JHudn1DakJg5uocLi
