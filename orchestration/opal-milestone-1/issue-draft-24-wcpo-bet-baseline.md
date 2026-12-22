Replace the bundled WCPO bigeye fixture with the SC22 retained model

Part of milestone "Configuration contract and stage 1a". It lands before #319 (R-side benchmarks) and #320 (case-study replication), so neither has to be rebaselined twice.

## Problem

`opal_baseline_data`, `opal_baseline_parameters` and `opal_baseline_map` are a profiling fixture, not an assessment. Selectivities are fixed at their start values and the compositions are unweighted. Fitted with the quickstart settings (on 0.2.1 and `dev` alike):

* the objective is 1622411.97, with `log_B0` on its upper bound (22; B0 about 3.6e9 t against SC22's 8.7e5 t). Only the N(0, 1.5) prior on `log_B0` stops the stock from becoming effectively unfished;
* `opal_check()` fails the biology check with `max_relative_catch_error = Inf`. The cause is MFCL's missing-catch code `-1` at fleet 12, step 265 (2018 Q1), which is still in the data. The engine fishes it as zero.

Under #246's Dirichlet-multinomial default it was also the one bundled model to fail a harvest-penalty check.

## Proposed

Replace the fixture with the retained 15-fishery diagnostic model presented to WCPFC SC22 ("directional_moderate", from opal-documentation's cache):

* It uses the same data and the same 15 fleets as `wcpo_bet_*`.
* On opal 0.2.1 and `dev` it rebuilds exactly: objective 4087.164083, data, parameters and map identical through the #242 adapter, contract v6.
* With its SC22 bounds, and with the `-1` set to 0, a quickstart refit returns the stored optimum and passes `opal_check()`. Three selectivity slots sit on their bounds, which #288 accepts. Under opal's default bounds it moves one slot past SC22's bound and fails the harvest penalty, so it ships with its bounds.

Work:

* A new `data-raw/generate-wcpo-bet-baseline.R` that builds the model from `wcpo_bet_*` with the SC22 settings: the LF/WF selection, `var_adjust`, the four-index CPUE, the selectivity map and the bounds, ported from the SC22 cache, since the original scripts are not in opal. It sets the `-1` to 0.
* New contents for `data/opal_baseline_{data,parameters,map}.rda`, plus a new `opal_baseline_bounds`. Regenerate `opal_baseline.rda`.
* Update:
  * `R/data.R` and the Rd files;
  * `get_data("opal_baseline")`, which returns or documents the bounds;
  * `_pkgdown.yml` and NEWS;
  * CONFIG-SPEC §8 (the `-1` note and the legacy model table);
  * the dev articles `baseline.qmd`, `bet.qmd`, `profile.qmd` and `lf_benchmark.qmd`.
* Tests:
  * re-derive `legacy_recompute_exceptions$opal_baseline` and the configurations built from it in `test-opal-legacy.R`, #243's setup and fuzz tests and #246's acceptance tests. Legacy identity must still hold;
  * add a test that the bundled model reproduces the stored objective and passes `opal_check()` with its bounds.
* Benchmarks: the `bet_*` cases become about 4-6x slower (fn/gr 21/62 ms against 5.7/10.8 ms). The per-PR smoke profile is unaffected. Refresh the full baseline once at the end of milestone 1, after #319.
* `wcpo_bet_*` stay the raw MFCL inputs, because `wcpo_bet_lf` and `wcpo_bet_wf` feed the prep and `opal_data()` tests. Decide whether to fix the `-1` in `wcpo_bet_data` too. Either way, #242's `-1` restore stays tested.

Investigation, with scripts and numbers: opal-sandbox `orchestration/opal-milestone-1/prototypes/wcpo-bet-model/report.md`.

## Acceptance

* `opal_fit(opal_baseline_*, bounds = opal_baseline_bounds)` with the quickstart settings reaches objective 4087.164083 and passes `opal_check()`.
* The legacy identity and every existing test pass, with expectations re-derived where the fixture changed.
* NEWS says the fixture changed and why.
