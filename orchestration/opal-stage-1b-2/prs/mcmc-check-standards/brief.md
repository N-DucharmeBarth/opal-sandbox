# The MCMC check in line with good practice for Bayesian assessments

**Decided by the project lead, 2026-12-31 (Hawaii, late):** a small pull request of its own, separate from 441, both engines. Reference: Monnahan, C.C., "Toward good practices for Bayesian data-rich fisheries stock assessments using a modern statistical workflow" (R-hat below 1.01, effective sample size above 400 for all parameters and quantities of interest, no divergences; report the three numbers; looser limits while exploring). Find the published reference and DOI before citing it in help (Crossref), and Vehtari et al. 2021 is cited already.

1. **`min_ess` of `opal_check()` is 400 by default**, 100 before. A looser one stays possible: `min_ess =`, and `check_args` of `opal_mcmc()`. The help says when that is fine (exploring) and when not (results for advice).
2. **R-hat and effective sample size also for quantities of interest:** spawning biomass and both depletions, as `opal_posterior()` gives them by default. They go through the same limits. This is about the sampling of these quantities, not about their values.
   * From the same pass over the draws that the biological check makes, so that it costs next to nothing; measure it on Opakapaka and IO yellowfin.
   * A quantity that is the same in every draw (static depletion in a first year without fishing) has no R-hat: left out, and not a failure. One that is constant within chains but differs between them is a failure.
   * `laplace = TRUE`: these need the random effects; the check says already that it cannot judge the draws.
   * `metrics$parameters` stays as it is; the quantities in a table of their own beside it. The warning names the worst one, parameter or quantity.
3. **`summary()` and its print show, for a sampled model: the smallest effective sample size, the largest R-hat (each with its name) and the number of divergences** (and iterations at the largest tree depth, which the check judges). Also when the check passed.
   * **Not: the range of depletion, or any other management quantity.** The project lead: "Models should principally be judged on their statistical performance first." No such value in the check, its warning or its print.
4. The rule on tree depth stays.

**Also:** a stored check keeps the limits it was made with, and a stored record without the new numbers prints without an error. Check what else uses `min_ess` or its default (grids, `opal_bias_adjust()`, vignettes, stored example fits: does one that passed now fail? say so). The biological checks stay as they are.

**Principle for DESIGN.md section 2, in the project lead's words, marked "decided 2026-12-31":** models are judged on their statistical performance first; checks and their summaries do not show management quantities.

**Base:** 0d78cec3 (`301-profiles-grid-mcmc`, pull request 441). Branch `tmp-mcmc-check-standards`. Draft and notes in this folder; NEWS; "Changes model output": no draws change, the outcome of a check can. Mistakes on purpose, whole suite counted from the results, R CMD check.
