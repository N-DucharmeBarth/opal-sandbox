# #444: average over uncentred catchability with random effects

**Decided by the project lead, 2026-12-31: with random effects (Laplace) opal averages over uncentred q by default, with a setting to switch it off. Centred and uncentred both stay options.** Issue text: `../../issue-draft-07-integrate-catchability.md`; numbers and reasoning: `../302-catchability-unit/decisions.md`, `review.md`, `review-laplace/`.

**Base:** the head of #302 (`tmp-302-catchability-unit`, b5ec33b9; fixes of its last check may follow) with `301-profiles-grid-mcmc` (0d78cec3) merged in. Branch `tmp-444-average-catchability`.

## First a short design, at most 20 lines, to the orchestrator; then go on without waiting

* **The setting:** name in plain words, for both forms; default on for uncentred, off for centred (whose results stay to the last bit). Where it is stored and that it is part of the model's identity, since the objective changes. What an older stored configuration means.
* **When it acts:** only when another random effect is estimated in this fit. Penalised fits never; phases in which the deviations are not random yet; `opal_mcmc()` with `laplace = TRUE` as the fit, joint sampling not at all.
* **What the engine gets:** `log_cpue_q` in `random`, without a flag in the walk if possible.
* **Bounds** have no effect on an integrated q: default bounds silently, bounds of the user with an error or a message that says what to do. **Priors** stay in the density: default prior with SD 5 in uncentred; what it does to "the same in both forms".
* **Fixed, shared, mirrored q; blocks and seasons; some q estimated and some fixed; an index not in use; no q left to estimate outside:** each says what happens. TMB takes whole vectors in `random`; fixed elements through the map.
* **What the user sees:** estimates with SE, tables, `opal_catchability()`, `opal_parameter_names()`, jitter and starts (an integrated q is no starting value), a profile over q (not possible: say how), `init_from()`, `opal_compare()` (objectives with and without are not comparable: a note), save and read, `opal_check()`.
* **`simulate()`** with a prior on q: #361 draws such random effects; see its branch `tmp-361-bias-adjustment`.

## Done when

* B0 and its SE are the same in both forms, integrated, without a prior on q: small model and Opakapaka.
* The simulations of the study are repeated with opal (25 years, last 15 years, two indices), also with an estimated `sigma_r`; medians beside the RMSE, sets without an estimate counted for each form.
* Centred models and all penalised fits identical to the last bit; time and memory on Opakapaka.
* Help in plain words with an example; CONFIG-SPEC, ENGINE-SPEC, NEWS, draft; details *(proposed)*.
* Mistakes on purpose, whole suite counted from the results, R CMD check.
