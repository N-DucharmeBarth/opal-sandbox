# Before merging #377: walk-through

**What:** a new function, `opal_tune_sigma_r(fit, method = "update" or "ss3")`. It finds `sigma_r` for penalised fits by refitting with fixed values and returns an ordinary fit with `sigma_r` fixed and its bias adjustment.

**Why:** a penalised fit that estimates `sigma_r` itself gives a value far too low, or its lower bound.

**The two methods:** `"update"` (default) is the relation of Methot and Taylor that r4ss reports; `"ss3"` finds the value Stock Synthesis would, except that opal recalculates the bias adjustment at each value tried.

**How well:** 120 simulated Opakapaka data sets: 119 answers, `"update"` 1 to 6% low, `"ss3"` 1 to 11% low. Bigeye 0.786 and 0.784.

**What it does not do:** no change for a fit that does not call it, but one new message from `opal_fit()` when it estimates `sigma_r` with penalised deviations. Two points of the issue move to #361: shared deviations, `init_from()` with the bias adjustment.

**The project lead's decisions, built in:** error when there is no reliable value; limit 0.5 on the standard error; `"ss3"` without a warning, documented; fixed non-zero deviations count; range 0.05 to 3; both messages.

**How checked:** a separate reviewer (three passes), Gemini, own calculations on 14 models, 52,185 checks with 0 failures on the head before the last change of a message text; 42 files after it.

**What could go wrong:** the simulated data came from the fitted model, so real errors are larger. Slow: 10 to 20 refits. A bound within 0.01 of the largest deviation stops it, with the advice to widen it.

**Docs:** help, CONFIG-SPEC, ENGINE-SPEC, NEWS; no vignette yet.
