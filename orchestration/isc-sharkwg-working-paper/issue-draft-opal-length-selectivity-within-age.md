# Issue draft for opal (for the user to post if wanted)

**Title:** Length compositions: apply length-based selectivity within each age (and handle fleet-years without catch)

## Observation

In the NPO blue shark case study (opal-sandbox `case-studies/npo-bsh/`),
opal O1-mid (SS3 B2e's selectivity-at-age fixed, SS3's mid-year
length-at-age used for the length compositions) predicts length
compositions that are much wider than SS3 B2e's and the data's. Aggregated
over years per fleet (14 fleets; weights = likelihood sample sizes;
fleet-years without catch left out):

| | SD / observed SD | mean - observed mean (cm) |
|---|---|---|
| SS3 B2e | 0.88 to 1.09 | within 3.6 |
| opal O1-mid | 1.18 to 2.07 | -10.3 to -1.5 (below in all 14 fleets) |
| O1-mid with SS3 B2e's length selectivity applied within each age (post hoc, no refit) | 0.84 to 1.07 | -5.2 to +2.6 (13 of 14 within 2.6; F18 -5.2) |

The post-hoc check takes O1-mid's fitted catch-at-age, multiplies each
age's mid-year length distribution by the fleet's SS3 length selectivity
(`sizeselex`, 2020), renormalises each age's row and sums over ages, as SS3
forms a fishery's length composition. It accounts for most of the width
difference. Its effect on the fitted scale is not known (not refitted).
Script and per-fleet results: opal-documentation
`assets/isc-sharkwg-wp-2027/scripts/05-isc-sharkwg-wp-fits.r` and
`wp-fits-lensel-check.csv` (PR branch `isc-sharkwg-wp-2027`).

A second, smaller behaviour: for a fleet that has catch in some years, the
predicted composition in a year without catch is formed from zero
catch-at-age, so after `lf_addtocomp` and normalisation it is uniform over
the bins (F3 1993-2000, F14 1994, F15 2019 in the blue shark data). It is
constant in the parameters, so it does not change the fit, but such
observations carry no information and look odd in aggregated plots.

## Where in opal (0.2.0, `02a0ad2`)

* `R/selectivity.R:346` (`get_selectivity()`): length selectivity is
  converted to selectivity-at-age, `sel_at_age <- c(t(pla) %*% sel_at_length)`.
* `R/model.R:256-263`: `comp_pred_fya` is the predicted catch-at-age; only a
  fleet with no catch in any year falls back to `number_ysa[y, 1, ] * sel_fya[f, y, ]`.
* `R/likelihoods.R:188-189` (`get_length_like()`): the predicted
  composition is `catch_pred_fya[f, ys, ] %*% t(pla)`, so within an age the
  lengths follow the unselected length-at-age distribution;
  lines 213-214 add `lf_addtocomp` and normalise (uniform when the catch is 0).

## What the design document says (opal `dev/DESIGN.md` at `1295532`)

* §5.5: selectivity has a length and an age component; when both are
  active they multiply, as in SS3, and predicted catch is computed on the
  age-by-length grid. §5.6 (Biology): length-based selectivity is bundled
  into the biology versions; catch weight is derived from each fishery's
  catch on the age-by-length grid. §9 records the decision "Length and age
  selectivity can both be active, multiplicatively" (predicted catch on the
  age-by-length grid).
* §3 (blue shark row) names the timing of compositions (mid-year,
  observation-time lengths, catch-weighted form) but not within-age length
  selectivity. §4 describes 0.2.0's selectivity as length-based, chosen by
  integer code. §8 (stages, §8.2, schedule) has no item for it; §8.2 lists
  "Age-based and combined age and length selectivity" with stage 5 for
  albacore, IOTC yellowfin and EPO bigeye.
* Nothing found on composition observations in fleet-years without catch.

## Suggested design question

Should predicted length compositions (and catch weight) be computed on the
age-by-length grid with length selectivity applied within each age from the
new engine (stage 1b) onward, for every fleet with length-based selectivity,
rather than only when a combined age-and-length selectivity arrives with
stage 5? If so, should §3's blue shark row, §8.1 (stage 1b's key tests, e.g.
"length compositions match SS3's for a fixed-selectivity single-sex model")
and §8.3 say so, given that the blue shark comparison depends on it? And
should composition observations in a fleet-year without catch be predicted
from selected numbers (as SS3 does), or be reported by `opal_setup()` and
excluded?
