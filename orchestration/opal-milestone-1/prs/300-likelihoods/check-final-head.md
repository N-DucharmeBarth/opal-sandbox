# Check of the final head of #300 (d8becfe0), milestone 1 orchestrator, 2026-12-27

* Diff since 08210012 read (R/ and DESCRIPTION), PR text read.
* SF-1: `sf1-check-after-fix.R`. The later sample no longer changes the residual (0.8916 with both). The count case is -0.2122 at Gemini's seed, the exact value, and never above 0 (it was 0.96 there).
* SF-2: `sf2-dirichlet-zero.R` runs again, objective 372.41149 as on 38afc87e.
* No conflict with PRs 416, 418 or the branches of #409, #301 part A, #316.
* S9 (two solutions of the random effects): accepted as a documented limit. None of 1,341 residuals with the effect of one recruitment deviation was off by more than 0.3. For #312: look at several deviations, and try a second start of the inner optimisation as a check where a residual is large; say the limit in the help of `opal_osa()`.
