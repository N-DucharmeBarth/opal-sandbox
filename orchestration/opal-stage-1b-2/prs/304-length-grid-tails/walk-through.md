# Before merging #304: walk-through

**What:** a new setting, `length_grid_tails`, for fish shorter than the first length bin or longer than the last. `"renormalise"` cuts them off and rescales the rest (opal's rule until now); `"accumulate"` counts them in the first and last bin, as Stock Synthesis does. `"accumulate"` needs the new engine.

**Why:** with a grid that is too short the two rules give different weights, maturity and selectivity, and models converted from Stock Synthesis did not match there.

**What it does not do:** no result changes now, both presets keep `"renormalise"`. The default preset changes to `"accumulate"` with the pull request that makes the new engine the default (decided 2026-12-30). No vignette changes.

**How checked:** against the shares Stock Synthesis printed for blue shark and swordfish (all printed digits), against a separate count of every class of fish, an independent review, Gemini, the whole suite. `"renormalise"` is identical to `dev` to the last bit.

**What could go wrong:** `"accumulate"` makes a grid that is too short look reasonable. `io_yft` cut at 150 cm: last year's spawning biomass 33% too high (76% with `"renormalise"`). A message says when the grid ends too low; there is none for the lower end. Objects of the new engine saved with an earlier development version must be set up again.

**Docs:** help of `opal_config()` and `setting()`, DESIGN, ENGINE-SPEC, CONFIG-SPEC, NEWS.
