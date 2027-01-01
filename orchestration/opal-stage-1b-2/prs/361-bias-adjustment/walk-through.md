# Walk-through for the merge of 361-bias-adjustment (head 6ca2df7c)

- **What:** one recruitment deviation per year (or shared, or fixed), counted once; random and sampled deviations always with the full bias adjustment; `opal_bias_adjust()`, `methot_taylor_ramp()`, `opal_tune_sigma_r()` on the new engine; `init_from()` keeps fixed values by default.
- **Why:** quarterly models with one deviation a year; a ramp is for penalised fits only.
- **Decided by the user:** the adjustment follows a weight (lambda), no extra option; `init_from(fixed = "keep" / "replace")`.
- **Changes results:** Laplace fits and MCMC of models with a ramp: B0 +2.6% to +4.4% on Opakapaka, +7.8% on io_yft. Scripts that relied on `init_from()` taking fixed values.
- **Not:** phases of random effects (#281), projections (#310).
- **Checked:** reviewer three times, Gemini (10 points, all fixed), 55,875 checks; penalised fits identical to the last bit (default preset with fixed deviations: a constant).
- **Could go wrong:** `sigma_r` of a year is not that of a quarter; models that share deviations the truth does not share overstate B0 by about 9%.
- **Docs:** help, both specifications, DESIGN 5.4, NEWS; one developer article.
- **Closes** #361 and #373. Opens after the names and the import; conflicts with 302 and 442.
