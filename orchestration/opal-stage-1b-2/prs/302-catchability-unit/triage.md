# Rulings on the review of #302 (2e08abaf), 2026-12-31

No blocking finding; the conversion is right on four real models.

| Finding | Ruling |
| --- | --- |
| S1 the default prior keeps SD 1.5 after `init_from()` or an edit of `init` | Fix: a prior that the user did not set is the default prior of the new unit, SD 5 |
| S2, D1 estimated hyperstability: default prior and bounds of q bias omega (true 0.4 gives 0.46) and make it depend on the unit | **A question for the project lead, with numbers first.** Try: V relative to its mean over the rows of the index, `log pred = log q + log(Vbar) + omega * log(V / Vbar)`. For omega 1 nothing changes; q is then the index per unit of stock at the average stock of the index's years, for every omega and unit. The engine has the centre already. Compare the reviewer's table (omega 1, 0.7, 0.4, 1.6; two units of numbers) for: centred, uncentred as now, with Vbar; and with the unfished V as the reference if that is cheap. Stock Synthesis uses V to the power without a reference: say so in the notes |
| S3 a shared q with a part without observations | Fix: the row takes the shift of its label |
| S4 the advice of `setup_catchability_start` drops `share`, prior and bounds | Fix: advice that keeps them, or says what goes |
| S5, S6 draft and study | Correct |
| D2 one q for an index in weight and one in numbers under `"uncentred"` | An error in `setting()` and `opal_setup()` |
| D3 stored configurations stay centred | Agreed; the message at every setup as for `length_grid_tails` |
| Two breaks no test notices; nits; cuts | Yes |

## Check of the fixes at ddce3b13 (2026-12-31)

The unfished reference is right, the condition of the project lead holds. F1 to F3 and the texts: fix, then frozen for Gemini.

## Gemini's review of 9c4168d6 (`gemini-review.md`), 2027-01-01 (UTC)

Run again by the orchestrator: 3 and 4 as reported. 3: small model, random recruitment deviations: B0 1,692.35 centred and 1,709.06 uncentred (+1.0%); penalised 1,043.964 in both.

| Finding | Ruling |
| --- | --- |
| 1 versions with one `share` label are converted apart | Fix: one group, one start, bounds and prior |
| 2 advice for fits of 0.2.0 with hyperstability moves priors and bounds | Fix as proposed: `init_from()` converts the value itself, as the centred q of both engines is the same quantity; no advice needed |
| 3 **with random effects the two units are different models** | True and important: the mean of the predictions depends on the random effects, which are integrated out. Help, R41, draft and NEWS say so, at the front. Measure: B0, q and SEs of a Laplace fit in both units on Opakapaka (and npo-swo if it takes minutes), and why. Then the project lead is asked whether `opal_setup()` notes it (question 1). MCMC of the joint density is not affected with a flat prior on log q: check and say |
| 4 starts of blocks and seasons from the whole series | Fix |
| 5 to 17 | Fix; 12.1 is not reachable before the default changes, but small; 15: one test on a bundled model is enough |
| Question 2: rows of other groups | Filter, as proposed |
| Question 3: V0 at the start of step 1 | Stays: one constant, so it does not change estimates; a sentence in R37 |
