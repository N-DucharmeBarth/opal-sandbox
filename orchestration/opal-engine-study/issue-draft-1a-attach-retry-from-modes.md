opal_fit(): retry the final attach from the fitted random effects when the attach from the configured start fails

Bug fix, milestone 1. Found by the engine study for #340 Part A.

## Problem

After optimising, `opal_fit()` attaches the result with `opal_attach_fit()` (`R/opal-lifecycle.R:432`, `.opal_optimise_attach()`). That builds a new runtime with `.opal_refit_runtime()` (`:131`, `:176`), whose random effects start at their configured values (0), and evaluates the objective at `opt$par`. The independence from the earlier fit is deliberate and tested (#261). But at the optimum of a large random-effect model, a start at 0 can make the inner solve begin where the objective is not finite. When that happens the whole fit is lost at its last step.

Measured on io-yft (Indian Ocean yellowfin, 256 recruitment deviations as random effects, sandbox, opal 361e3e9 and dev 8ee5dd9):

| evaluation at the Laplace optimum | result | time |
| --- | --- | --- |
| inner start at deviations 0 | NaN | 47 s |
| inner start at the fitted conditional modes | 12429.26447272 | 4.5 s |
| `opal_attach_fit(x, list(par = theta*, ...))` | error "`obj` returned a non-finite objective at `opt$par` ... inner optimisation failed" | 188 s |

This is how a 3.8 h random-effect fit of io-yft failed. From deviations of 0, the dynamics at the optimum remove more fish than exist. The harvest-rate cap adds a penalty but does not cap (`R/dynamics.R:281`, `:397`; tracked separately as a stage 1b design item). The result is harvest rates up to 6.66, 701 negative numbers at age, and a NaN objective.

On bundled opakapaka the attach from 0 succeeds and costs 0.6 s. The bundled random-effect examples (`phased-estimation.qmd`, `io-yft-new-interface.qmd`) succeed today.

## Proposal

* An internal `.opal_attach_fit(..., random_start = NULL)`. The public `opal_attach_fit()` calls it with no start, so its behaviour and documentation do not change.
* `.opal_optimise_attach()` first attaches from the configured start, as now. Only if that errors does it retry once, with the optimised runtime's modes (`last.par.best[random]`) as the inner start.
* A successful attach is unchanged. `last_par_best` stays bit-identical and the #261 test holds.
* Starting from the modes every time would be faster. It is not proposed: the attached state would then depend on the fit's path (`last_par_best` differs in the 13th digit), which goes against #261.

Patch: sandbox branch `claude/opal-engine-study-engine-bugs`, `orchestration/opal-engine-study/b-engine-bugs/patches/0002-*.patch` (`git format-patch` against 8ee5dd9). It includes the test file `test-attach-random-start.R`, with 9 expectations:
* fresh start first, then the modes only on failure;
* the public function never retries;
* a successful attach does not depend on the offered start.

Patch 0001 in the same folder (the harvest cap) is not part of this issue.

## Cost

* An attach that succeeds costs nothing extra.
* A failing first attempt costs its own time before the retry (188 s on io-yft), then the retry itself (4.5 s).

## Acceptance

* On io-yft (or a bundled model made to fail the fresh-start attach), a random-effect `opal_fit()` that today errors at the attach completes. It reaches the objective found by the optimiser (12429.26447 on io-yft) through the retry from the fitted modes. The sandbox measured the retry's objective on the current code (row 2 above), and ran the patch's tests together with patch 0001. The PR must run them on patch 0002 alone.
* `test-random-effect-validation.R` (#261) passes unchanged. Every successful attach is bit-identical to the current code.
* The full test suite is green.
* NEWS: "`opal_fit()` retries its final attach from the fitted random effects if the attach from the configured start fails."

Sources: sandbox branch `claude/opal-engine-study-engine-bugs`, `orchestration/opal-engine-study/b-engine-bugs/` (`results.md`; scripts `02-repro-attach-opaka.R`, `03-repro-io-yft-attach.R`; outputs `02-attach-opaka-lib-dev.log`, `03-io-yft-attach-lib-dev.log`). The same failure is analysed in `claude/opal-milestone-1-engine-validation`, `orchestration/opal-milestone-1/prototypes/engine-validation/results.md` (Task 2).
