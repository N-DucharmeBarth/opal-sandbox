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
