# PR B: #357 and #349 (`357-raw-inputs-osa-include`)

Issue texts: `orchestration/opal-milestone-1/posting-2026-12-20/issue-D36-wcpo-bet-raw-inputs.md`, `orchestration/opal-milestone-1/issue-draft-33-osa-include-flag.md`. One commit per issue (they are cherry-picked to 0.2.4 on main).

## #357
* Documentation as the issue proposes: `get_data()`, `wcpo_bet_data`, `wcpo_bet_parameters`. Run what the text tells users to do.
* A data list without `len_lower` / `len_upper` / `len_mid`: fill them from `len_bin_start`, `len_bin_width` and `n_len` where the object is constructed, with the same code the legacy adapter uses (`R/opal-legacy.R:1520`; share it, do not copy it). If those are missing too, a classed error naming the missing fields and `prep_lf_data()`. Decide and test what happens when only some of the three grid vectors are there. Cover `opal_obj()`, `opal_update(data = )`, `opal_from_legacy()` -> `opal_setup()` and a stored object read back.
* No objective changes for any list that builds today. `R/opal-object.R` is also changed by #353 and #354: keep the edit to a line or two there and put the helper elsewhere.

## #349
* `include = FALSE` for a composition bin that has no residual; `reason` stays. Then sweep every reader of `include` (SDNR summary and its `excluded` count, `plot_osa_residuals()`, `plot_osa_sdnr()`, tests, vignettes): counts and plots must not change except where they were wrong. Say in the notes which did.
* `?opal_osa` says what `include` and `reason` mean and which to filter on.
* Test: `include` implies a finite residual, for LF and WF, multinomial and Dirichlet-multinomial, and for index rows including a numerical failure.
