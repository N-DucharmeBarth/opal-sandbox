# Case study: south-west Pacific albacore (MFCL, region 1)

Conversion of the [2024 south Pacific albacore stock assessment](https://meetings.wcpfc.int/node/23119) (WCPFC-SC20-2024/SA-WP-02; diagnostic model from [ofp-sam-alb-2024-diagnostic](https://github.com/PacificCommunity/ofp-sam-alb-2024-diagnostic)), a two-region MULTIFAN-CL (MFCL) model, to opal. An MFCL bridge first reduces the model to region 1 (the southern WCPFC Convention Area); opal itself is not changed, and the comparisons document what opal would need to represent the MFCL model.

The vignette [`vignettes/swpo-alb-mfcl-to-opal.qmd`](vignettes/swpo-alb-mfcl-to-opal.qmd) (rendered [HTML](vignettes/swpo-alb-mfcl-to-opal.html) and [PDF](vignettes/swpo-alb-mfcl-to-opal.pdf)) has the details and results.

Any model runs contained within this case study represent preliminary model explorations and should not be used '*as is*' for the consideration of management advice. Only models that have been presented and accepted to the Western and Central Pacific Fisheries Commission ([WCPFC](https://www.wcpfc.int/)) Scientific Committee should be used as the basis for management advice.

## Summary

* **MFCL bridge.** M0 the diagnostic model (reproduced with MFCL 2.2.7.0), M1 no movement, M1b movement weeks on fishing dates, M2 region 1 only (par transplanted from M1b), M3 growth fixed without the conditional age-at-length data. Region 1's spawning biomass roughly doubles at each step except M1b (1954: 0.87, 1.7, 1.7, 3.4, 6.6 Mt). MFCL adds periods at the movement dates only in multi-region models and shares M equally among a year's periods, so dropping region 2 also changes the within-year timing of M.
* **opal at MFCL's values (O0)** reproduces MFCL's initial numbers and recruitment exactly and its spawning biomass within 2.1%; replays put the gap on catch timing (start-of-quarter removal against MFCL's Baranov at each incident).
* **Fits.** With MFCL's selectivity fixed (O1), opal's scale is unbounded: opal predicts the length compositions from start-of-year length-at-age, MFCL at each sample's date with within-year growth. With opal's growth at MFCL's mid-year lengths (O1-mid) the fit is bounded, with B0 at MFCL's Beverton-Holt B0, but its stock is about half MFCL's in 2022: MFCL's initial population is scaled apart from its stock-recruitment relationship (1954 SB about five times its B0). Estimating the initial population, as MFCL does (O1i), brings the stock close to MFCL's (709 against 860 kt in 2022, depletion 0.72 against 0.75). With opal's own selectivity (O2, O2q; three double-normal parameters free) the curves still collapse to knife-edges: the longline compositions are narrower than the model's spread of length within an age (MFCL's SD at the oldest age 7.6 cm; the data want 4-5 cm). Estimating that SD with tail pooling and a Dirichlet-multinomial (O2-all) gives the best fits and a stock near MFCL's (986 against 860 kt in 2022), but the fits are not fully converged. Age-based double normals for the longline fisheries with length-based ones for troll and driftnet (O4) fit the compositions best; with the selectivity parameters left at bounds fixed there it converges (O4-fix), but with a stock well below MFCL's (487 against 860 kt in 2022, depletion 0.64 against 0.75). The quarterly version (O4q-fix) converges with a lower stock still (359 kt), for reasons not yet identified (see Next steps). The fits with opal's own selectivity have several local minima and are fitted from 25 starts (the default and 24 `opal_jitter()` starts, the lowest kept); from the default start alone O4 stops 24.7 units higher, at the earlier result with a stock near MFCL's (886 kt, depletion 0.76).
* **Seasonal set-ups** through opal's inputs only: one fishery per season for MFCL's seasonal selectivity (`mfcl_split_seasonal_fisheries()`), and quarterly age classes and time steps with annual recruitment (`mfcl_quarterly_ages()`), which profiles to MFCL's B0 and fits the indices best.

## Running

From any working directory (see `CLAUDE.md` for the R environment):

```bash
Rscript --no-init-file case-studies/swpo-alb/scripts/01-build-mfcl-bridge.r
Rscript --no-init-file case-studies/swpo-alb/scripts/02-compare-mfcl-bridge.r
Rscript --no-init-file case-studies/swpo-alb/scripts/03-convert-fit-swpo-alb-opal.r
Rscript --no-init-file case-studies/swpo-alb/scripts/04-length-comp-diagnostics.r
Rscript --no-init-file case-studies/swpo-alb/scripts/05-fit-opal-selectivity.r
Rscript --no-init-file case-studies/swpo-alb/scripts/06-diagnose-selectivity.r
Rscript --no-init-file case-studies/swpo-alb/scripts/07-test-lf-likelihood.r
Rscript --no-init-file case-studies/swpo-alb/scripts/08-fit-age-selectivity.r
Rscript --no-init-file case-studies/swpo-alb/scripts/09-fit-hybrid-selectivity.r
quarto render case-studies/swpo-alb/vignettes/swpo-alb-mfcl-to-opal.qmd
```

MFCL fits (15-20 min each), opal fits and profiles are cached and only repeated with `SWPO_ALB_REFIT=true`. Only script 01 runs MFCL: to refit the opal side alone, run 03-09 with the switch and leave 01 out. MFCL 2.2.7.0 (`executables/mfcl/2.2.7.0/mfclo64`, the build supplied with the diagnostic model) is required for 01.

The opal caches were built with R 4.6.2 and opal 0.2.0 (`02a0ad2`); each records its versions (`session`), and script 03 checks that stored opal fits it reuses are model contract v6 (`check_opal_contract()`). The fits with opal's own selectivity take about 1-20 s per start, 25 starts each; 03-09 run in about 50 minutes.

## Contents

| Path | What it is |
|---|---|
| `model-files/mfcl/00-diagnostic/` | the supplied diagnostic model inputs, `08.par`/`09.par` and the plot report |
| `model-files/mfcl/01-...03-.../` | the bridge steps: inputs, start and fitted par files and plot reports |
| `scripts/mfcl-edit-helpers.r` | `.frq`/`.ini`/`.par` edits for the bridge (one region, no movement) |
| `scripts/01-build-mfcl-bridge.r` | builds and fits M0-M3 |
| `scripts/02-compare-mfcl-bridge.r` | bridge comparison; cache `vignettes/data/swpo-alb-mfcl-bridge.rds` |
| `scripts/swpo-alb-opal-setup.r` | conversion, growth, O0 and replays, sourced by 03 and 04 |
| `scripts/03-convert-fit-swpo-alb-opal.r` | O1, O1-mid and the B0 profile; caches `vignettes/data/swpo-alb-opal-*.rds` |
| `scripts/05-fit-opal-selectivity.r` | O1i, O1q, O2, O2-split, O2q (initial population estimated); helpers (`fit_model()`, `fit_multistart()`) in `swpo-alb-fit-helpers.r` |
| `scripts/06-diagnose-selectivity.r` | O2 against O1i by fishery |
| `scripts/07-test-lf-likelihood.r` | tail pooling, Dirichlet-multinomial and SD of length tests |
| `scripts/08-fit-age-selectivity.r` | age-based (O3) and hybrid age/length (O4) selectivity |
| `scripts/09-fit-hybrid-selectivity.r` | O4 with bounded selectivity fixed (O4-fix) and on quarterly ages (O4q, O4q-fix) |
| `scripts/04-length-comp-diagnostics.r` | B0 profiles with mid-year growth, seasonal fisheries and quarterly ages; cache `vignettes/data/swpo-alb-lf-diagnostics.rds` |
| `vignettes/` | the vignette (`.qmd`, `.html`, `.pdf`), `references.bib` and the caches it reads (`data/`) |

The MFCL-to-opal converter and readers are in [`shared/mfcl-to-opal/`](../../shared/mfcl-to-opal).

## Next steps

* **Open issue: the quarterly hybrid's lower stock.** O4q-fix converges with about half of O1q's stock (and 26% below O4-fix's). The hypothesis that smooth age-based curves over quarterly ages cannot follow MFCL's seasonal selectivity (fisheries 1-7) is untested; the re-estimated troll and driftnet curves, the plus group's selectivity and the estimated group curves could also account for it. Seasonal fishery splits have been tried only with length-based curves (O2-split) and with MFCL's selectivity fixed (B0 profiles), not with age-based or hybrid curves. Isolating test: O4q with the longline selectivity fixed at MFCL's quarterly values and only troll and driftnet estimated; a seasonal split of the annual hybrid tests the same from the other side.
