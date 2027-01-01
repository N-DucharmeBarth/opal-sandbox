# Before merging the rename to `rdev_est`: walk-through

**What:** on the new engine the recruitment deviations are called `rdev_est` instead of `rdev_y`, in the parameter list, map, random effects, phases, bounds and estimates. Today's engine keeps `rdev_y`.

**Why (decided 2026-12-30):** with #361 the vector can hold one value for a whole year; under the old name a script could take it for one value for each step. It is cheapest before profiles, grids and MCMC store it.

**What else changes, on both engines:** `opal_from_legacy()` stops at a name in `map`, `random`, `phases` or `parameters` that it does not know. Before, it left the name out without a word: a map that fixed `rdev_est` gave 75 estimated deviations.

**What it does not do:** no result changes, to the last bit, on either engine. No vignette changes.

**How checked:** a reviewer who had tried it in a copy first, Gemini, fits saved before the change, the whole suite.

**What could go wrong:** a script for the new engine that reads `fit$fit$parameters$rdev_y` gets NULL. A saved fit has to be read with `opal_read()`; one read with `readRDS()` stops with a message that says how to mend it.

**Docs:** help, both specifications, NEWS.
