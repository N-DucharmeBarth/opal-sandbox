`lf_addtocomp` is added in number units, so the composition likelihood depends on the units of catch

Found in #320 (swpo-alb, annual variant), opal dev 12864ad3.

**Decision (2026-12-18):** document the current behaviour now (roxygen and CONFIG-SPEC, in the #347 PR); fix in stage 1b with the likelihood work, where objectives change anyway. Until then, a difference between a legacy import (numbers in individuals) and an `opal_setup()` build (numbers in thousands) in the composition terms of this size has this reason.

## Problem
`lf_addtocomp` (default 1e-8) is documented as "a small constant added to predicted proportions before
normalisation" (`R/likelihoods.R`, the `@param lf_addtocomp` text). The code adds it to the predicted catch
at length, which is in the model's number units, before normalising (`R/likelihoods.R:213`,
`pred <- pred + lf_addtocomp; pred <- pred / sum(pred)`; `pred` comes from `catch_pred_fya %*% t(pla)`).
The floor mass in each bin is therefore `lf_addtocomp / sum(catch at length)`, which changes with the units of
the numbers: a model with numbers in thousands (what `opal_data()`/`opal_setup()` use: "numbers 1000s") has a
floor 1000 times larger, relative to the prediction, than the same model with numbers in individuals (the legacy
converters). Bins far from the data (predicted 1e-14) get 7.6e-11 instead of 7.6e-14, and where fish were
observed in those bins the log likelihood changes.

## Evidence
Same model, same estimates (`opal_from_legacy()` import of a legacy annual albacore fit versus the
verb-built build of the same model with bias adjustments set equal; see
`orchestration/opal-milestone-1/replication/swpo-alb/report.md` section 5, `scripts/03e-composition-floor.R`):

| | `lf_addtocomp` | objective | compositions |
|---|---|---|---|
| legacy (individuals) | 1e-8 | 5785.065 | 5742.980 |
| verb build (thousands) | 1e-8 | 5783.734 | 5741.649 |
| verb build, floor / 1000 | 1e-11 | 5785.065 | 5742.980 |
| legacy, floor x 1000 | 1e-5 | 5783.734 | 5741.649 |

Observed counts, sample sizes, divisors, bin ranges and the predicted proportions (4e-8 absolute) are all equal;
the 1.33 units of difference are the floor alone (12 fleets, per-fleet table in `tables/03-composition-floor-by-fleet.csv`).

## Why it matters
* An objective that changes with a units choice is a hidden dependence; 1.3 units is small here, but the floor
  scales with catch (a stock with fewer or more fish, a different `units`) and with `n_cap`-style data choices.
* `opal_from_legacy()` and `opal_setup()` of the same model give different objectives only through units.

## Suggested fix (the owner decides)
Normalise first, then add the floor to proportions, as documented (`pred <- pred / sum(pred); pred <- (pred + add) / sum(pred + add)`),
which makes the floor unit-free. It changes objectives by at most a few units for existing fits, so it needs the
contract note and a `performance`/NEWS decision. Alternatively document the units and keep the code.
