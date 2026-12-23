# Brief: say what Dirichlet-multinomial rounding does to small samples

Issue text: `../../issue-draft-dm-rounding-message.md` (number to follow). Background and measurements: `background.md`. This brief adds the orchestrator's rulings; where it differs from the issue text, the brief holds.

## Base
`347-setup-start-messages` ad91297e (PR 354), which already limits the present message to the Dirichlet-multinomial and to fitted fleets.

## Behaviour
1. **Condition.** The Dirichlet-multinomial (`*_switch` 3) is used, and for a fleet that is fitted either
   * the median over its samples of "share lost" is above 5% (strictly), or
   * at least one of its samples is left out because its size rounds to 0.

   *Share lost* of a sample: the observations in bins that hold fish before rounding and 0 after it, divided by the sample's total, on the model's bins after tail pooling (what `obs_flat` and `obs_ints` hold), before `addtocomp`. Samples left out are not in the median.
2. **Which samples.** Only those the likelihood reads: fitted fleets, model steps.
3. **Message.** One per component (length, weight), class `opal_setup_dm_integerization` (the present id, as this message replaces the present one). It gives for each affected fleet, and only for those: its name (in `opal_setup()`; its number in a direct call), its median sample size, the median share lost in percent if above 5%, and the number of samples left out of its total if any. It says that the fitted distribution is then too narrow, and gives the three ways out of the issue text.
4. **Where.** `opal_setup()`, for configurations whose compositions are prepared there and for unchanged imports whose stored fields are used; and direct calls of `prep_lf_data()` / `prep_wf_data()` with the Dirichlet-multinomial. Reason: 0.2.4 is released from `main`, which has no `opal_setup()`; there the direct calls are the only place where a user can see it. Once per component and call.
5. **Silent** for the multinomial and the Dirichlet, fleets not fitted, and samples of whole fish on the model's bins.
6. **Nothing else changes:** no objective, data list (no new field either), stored result or default.

7. **Clarified after the spec tests were written.** "The model's bins" are the bins the likelihood reads (`obs_flat`), also where the data's bins are finer than the model's length grid. "Hold fish" means before the `addtocomp` constant. The median sample size is the effective size (after `var_adjust` and the cap) before rounding, over all the fleet's samples that the likelihood reads, including those left out.

## Also
* Help: a sentence in `weights()`, `prep_lf_data()` and `prep_wf_data()`.
* `dev/CONFIG-SPEC.md` section 9: the row of `setup_dm_integerization`.
* NEWS entry in `pr-draft.md`. The likelihood that needs no rounding is #300 (stage 1b); do not start on it.

## Measured by the orchestrator (`by-fleet.R`, input sizes, raw bins)
| Data | Fleets above 5% | Others |
| --- | --- | --- |
| `io_yft_obs` | 10 of 16 (6% to 40%) | 0% |
| `opaka_lf` | none (0.1%, 0.9%) | |
| `wcpo_bet_wf` | none (at most 0.8%) | |
| `wcpo_bet_lf` | none (at most 0.2%) | fishery 9 has one sample of 0.23 fish, which is left out: the message is right there |
| NP swordfish O1 | fisheries 4, 6, 7, 20 (9% to 58%; median sizes 10 to 29) | 2.0% to 3.1% |

These are on the bins of the data. Repeat them through the package's own preparation, on the model's bins, and report the differences.

## Change of the rule (user, 2026-12-23)
A fleet is named when (samples that lose more than 5% of their fish) / (fitted samples that are not left out) >= 0.25. This replaces the median rule above. The message shows the median sample size, that share, and the median loss of those samples.
