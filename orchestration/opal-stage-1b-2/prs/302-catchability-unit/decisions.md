# Decisions for #302

**User, 2026-12-31: the default prior on the uncentred catchability keeps SD 5** (lognormal, centred on the start), final after the trial on five real models (`study/README.md`): with the full data B0 moves by at most 0.36% (0.04 SE), with SD 1.5 by up to 4%. First decided on 2026-12-22, to be tried before it is final.

ENGINE-SPEC section 8 ("#302 tests SD 5 on real models ... before it is final") and CONFIG-SPEC 5.12 get "final, 2026-12-31" with the pull request.

To be told to the user with the pull request, *(proposed)*: a stored configuration always stays `"centred"` (R41 would have converted some); the start comes from the unfished stock; the upper bound for strongly depleted stocks.

**User, 2026-12-31: under `"uncentred"` hyperstability works relative to the unfished stock, on the condition that it does not change the estimated results.**

`log pred = log q + log(V0) + omega * log(V / V0)`, with one constant V0 for each index: the unfished equilibrium with the selectivity and weight of its first record in use.

The condition, to be shown in the pull request with numbers: with one estimated q for each index, the fit relative to unfished, relative to the average and centred gives the same stock, omega and predictions (apart from the prior on q), also with blocks of selectivity; with omega 1 nothing changes to the last bit. Where the choice does matter: a q that is fixed, or shared by several indices, with omega other than 1. If the condition does not hold somewhere else, tell the user before the pull request.

**The condition, checked by the worker (2026-12-31):** the three forms are the same model: at the same estimates the same objective, and from there the same optimum, stock, omega and predictions to 1e-14 (io_yft, Opakapaka, npo-swo; also blocks of selectivity, 1e-6). A fit from the default start can still end in another optimum, in any form: Opakapaka with omega estimated 1774.4 centred, 1719.4 relative to unfished and to the mean; npo-swo 2442.3, 2458.5, 2459.3; the stock differs by up to 1.7% and 21% between these optima. To be told to the user when they are back.

## Random effects: centred and uncentred are two models (Gemini, finding 3), 2027-01-01 (UTC)

Worker's numbers (being checked by the reviewer before they go to the user): Laplace fits, no prior on q. Opakapaka B0 4,756.8 centred, 4,754.4 uncentred, last depletion 0.691 and 0.696; npo-swo 80,397 and 79,325 (not a clean optimum). Joint MCMC with a flat prior on log q: the same. Simulation, 150 sets of a small model: RMSE of log B0 centred / uncentred / q integrated: 0.304 / 0.313 / 0.304 (index of 25 years), 0.327 / 0.461 / 0.327 (last 15 years only). So Gemini's advice (uncentred with random effects) is not supported.

Ways for uncentred with random effects: (a) help, and perhaps a message; (b) opal integrates q with the random effects (worker's recommendation, an issue of its own before the change of default); (c) keep centred there. Question to the user after the check.

**Checked by the reviewer on their own (2027-01-01, UTC; `review.md`, `review-laplace/`): the reading holds.** The 0.461 rests on few sets (without 3 of 108: 0.241 centred, 0.315 uncentred); median absolute error 0.070 / 0.104 / 0.070. Own simulations, RMSE of log B0 centred / uncentred / integrated: two indices 0.333 / 0.347 / 0.333; one index of 30 years 0.338 / 0.349 / 0.337; last 15 years only 0.311 / 0.665 / 0.310. Like ML against REML. Opakapaka: under 0.01 SE of B0. Integrating q works today (`random = TRUE` in the rows of the table, no verb), no extra cost; no prior: same B0 in both units. Not shown to the user: npo-swo (no clean optimum). Not checked: estimated sigma_R.

To ask: (b) under uncentred with random effects opal integrates q by default, with a setting to hold it outside (recommended; an issue of its own, before the change of default); or (a) help only; or (c) uncentred refused or advised against with random effects.

**DECIDED by the user, 2026-12-31 (Hawaii): with random effects opal averages over uncentred q by default, with a setting to switch it off. Both forms stay options.** An issue of its own (`../../issue-draft-07-integrate-catchability.md`), after #302, before the change of default. My detail *(proposed)*: the setting holds for both forms, off for centred.
