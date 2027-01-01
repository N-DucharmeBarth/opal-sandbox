# Decisions for #361 with #373

**User, 2026-12-31: `init_from()` keeps the fixed values of the configuration by default, and an option replaces them by those of the fit.** Both options are well documented in the help, with minimal examples.

* Argument `fixed = c("keep", "replace")` *(working name)*, on both engines, for a fit and for a parameter list.
* `"keep"`: a sensitivity run, "start from that fit with my settings". `"replace"`: today's behaviour, "land on the fitted model".
* In both cases a message names the fixed values that differ, with both numbers, and the other option.
* Help: a paragraph for each, when to use it, and one minimal example for each that runs: a base fit with steepness fixed at 0.8 and a copy fixed at 0.7, started with `"keep"` (0.7 stays) and with `"replace"` (0.8), the steepness shown after each.
* NEWS: the default changes; a script that relied on fixed values being taken over needs `fixed = "replace"`. The converter of the sandbox (`shared/ss3-to-opal`) and the vignettes are searched for such calls.
* The bias adjustment of the fit (R35, *(proposed)*) is said separately: it is no value that a user fixed.

* *(proposed)*, 2026-12-31: random or sampled deviations with lambda 0 are accepted when they have a normal prior of their own; b = (SD of the prior / sigma_r)^2, so that mean recruitment is on the curve (with b = 1, SD 0.3 and sigma_r 0.6 it would be 13% below). Without a normal prior they stay refused.
