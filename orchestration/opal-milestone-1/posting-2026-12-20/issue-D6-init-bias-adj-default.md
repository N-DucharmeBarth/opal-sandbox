# Initial-state bias adjustment: absent `init_bias_adj_a` defaults to 0, `bias_adj_y` to 1

Small consistency fix (latent; no bundled or case-study model is affected today). Found by the engine study's independent review for #340 Part A.

## Problem

Recruitment and initial-state deviations use the same lognormal correction, `exp(dev - b * 0.5 * sigma_R^2)`, but their defaults differ when the bias-adjustment vector is absent from the data:

* `bias_adj_y` defaults to 1 (`R/model.R:113`), so recruitment is the mean of the stock-recruitment curve;
* `init_bias_adj_a` defaults to 0 (`get_initial_numbers()`, `R/dynamics.R:145`), so initial numbers are its median.

The configuration writes data rows for both (`R/config-parameters.R:34`, `:38`). A legacy-data model that estimates initial deviations without supplying `init_bias_adj_a` therefore mixes the mean and median parameterisations within one model. The estimation-mode rule of the bias-adjustment issue applies here too: b = 1 when the deviations are integrated or sampled; a Methot-Taylor value when they are penalised. That rule is split (decided 2026-12-20): the helper and a warning now, the reset to b = 1 with contract v7 ({{N1}}).

## Who is affected today (measured)

Sandbox script `orchestration/opal-engine-study/init-bias-adj-check/check-init-bias-adj.R` (log next to it), on branch `claude/opal-engine-study`, run with opal 0.2.0:

| model | initial deviations (free) | `init_bias_adj_a` |
| --- | --- | --- |
| opakapaka quickstart | 44 (44) | present, from SS3, mean 0.09 |
| EPO bigeye O1, O2 | 41 (25) | present, mean 0.01 |
| NPO swordfish (six fits) | 16 (11) | present, mean 0.06 |
| NPO blue shark O1, O2 | 25 (11) | present, mean 0.001 |
| SW Pacific albacore O1, O1-mid | 12 (0) | present, 0 |
| bundled `io_yft_data`, `wcpo_bet_data`, `opal_baseline`; io-yft workflow fit | none estimated | absent |

Every model that estimates initial deviations supplies the vector, so the default is never used. These models carry SS3's near-zero initial-age ramps, which is the separate mode question: for random-effect or MCMC fits they should be 1.

## Proposal

* Make the absent-vector default of `init_bias_adj_a` match `bias_adj_y`. Both should be 1, or both should follow the mode rule once the bias-adjustment option exists.
* Have `opal_check()` (or setup validation) say when initial deviations are estimated and `init_bias_adj_a` is absent.
* The bias-adjustment issue's warning for random or sampled deviations covers `init_bias_adj_a` as well; the reset to 1 comes with the deviation map under contract v7 ({{N1}}: the initial-age deviations follow the same rule).

## Acceptance

* With `init_bias_adj_a` absent, `get_initial_numbers()` uses the same default as recruitment. A test covers an opakapaka variant with the vector removed.
* No stored fit changes: every model that estimates initial deviations supplies the vector, as the table above shows.
* NEWS entry.
