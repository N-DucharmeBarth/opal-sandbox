# Before merging #301 B3 (opal pull 438): walk-through

**What:** four more functions work for models on the new engine: `opal_estimates()` (estimates by name), `opal_data_weights()`, `opal_compare()` (also between the two engines) and `init_from()` (start values from a fit).

**Why:** without them a fit on the new engine cannot be read, weighted, compared or used as a start.

**Decided by the project lead:** `delta` in `opal_compare()` is a number with a note when weights, priors, catches or fixed inputs differ, and blank for other observations, another distribution or other random effects.

**What changes with today's engine:** only `init_from()`. Values go by name when fleets, years or length bins differ (before: by position, so to the wrong row); it names fixed values that it replaces; it stops when the two models have different units. Everything else is identical to the last bit.

**What it does not do:** no conversion of units; the bias adjustment is not taken along (#361, #373). No vignette changes.

**How checked:** two independent reviewers (one trying to break it), Gemini, four more looks at the fixes, 53,274 checks, 0 failures; both engines agree on the four bundled models (standard errors within 1e-9).

**What could go wrong:** scripts that call `vary()` or `form()` before `init_from()` now keep the start values of the configuration: call `init_from()` first. Known gap: legacy preset, weight compositions with a size range: `opal_compare()` can judge the tails wrongly.

**Docs:** help, CONFIG-SPEC, NEWS.
