# Walk-through for the merge of mcmc-check-standards (head 146b3512)

- **What:** `opal_check(scope = "mcmc")` asks for an effective sample size of 400 (before 100), also for spawning biomass and both depletions, as it does for R-hat; `summary()` shows the smallest effective sample size, the largest R-hat and the divergences; a failed check gives every reason and what to do next. Both engines.
- **Also:** `opal_mcmc(adapt_delta = 0.95)` works; before, the sampler dropped it without a word. A setting that the sampler does not have is an error.
- **Why:** decided by the project lead on 2026-12-31: the check in line with good practice (Monnahan 2024), models judged on their statistical performance first. So no value of biomass or depletion is shown; that is in DESIGN.md now.
- **Not:** no estimate changes, and no draws but those of a script that gave `adapt_delta` or `max_treedepth` directly.
- **Checked:** reviewer on the first version (numbers identical to a model by hand) and again on ebfb6da6 (the reviewer's points done since), Gemini (all points fixed but one of style), 56,079 checks, none failed.
- **Could go wrong:** a run that passed before can fail now. After a failed run the object keeps the earlier draws only if they pass the new limits too; a warning says which draws it has, the others are in `mcmc_history`. `opal_grid_draws()` stops for a grid that an earlier version checked, with the line to run.
- **Not known:** how many iterations a large model such as IO yellowfin needs for 400.
- **Docs:** help with a part "When the check of the draws fails", two articles, README, NEWS.
- Closes nothing; part of #301. Open after 450.
