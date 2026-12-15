Data-driven defaults and biological inputs (#246)

Closes #246.

`opal_config()` now builds a complete starting configuration for a new stock from its observations plus a small set of biological inputs given with the new `biology()`. Every default is written as table rows (invariant 10), and a message names the rule that produced it (principle 3). Spec: `dev/CONFIG-SPEC.md` sections 5.2, 5.5, 5.9, 5.10, 6.1, 6.2 (`form()`, `weights()`), 9.2, 9.3 and 11. No engine change: the scientific contract and every bundled fit are unchanged.

## What changes

* **`biology()`** (new, exported; `R/config-biology.R`) collects growth (`c(L1, L2, k, A1, A2)` or `c(Linf, k, t0)`, plus `b` for Richards), growth CVs, natural mortality, maturity, length-weight, steepness and sigma_R. Fecundity, weight, spawning potential, sex ratio and `n_age` are optional. Vector inputs take one number, a vector at age, a data frame of values at `age` or `length` (interpolated to the age classes or to the model bins' midpoints), or, for maturity, a logistic `c(length_50, length_95)` or `c(age_50, age_95)` (gap A2). Growth forms are `"von_bertalanffy"`, `"richards"` and `"cessation"`; growth variability is `"cv"` or `"sd"`.
* **`opal_config(data, biology = biology(...))`** writes the inputs as rows: versions `"base"`, `version_map` rows with target NA, `parameters` rows, and the setting `n_age`. Rules fill what the inputs leave out, and `config_biology_default` lists them:
  * `n_age`: from a vector at age, else the ages up to 1% unfished survival;
  * fecundity: weight at length, so spawning output is mature biomass;
  * sex ratio: 1;
  * growth SDs (variability `"sd"`): the CVs times the curve's lengths at A1 and A2, per growth version (M1);
  * cessation growth: starts at the cessation curve closest to the von Bertalanffy curve of the inputs, passing within 0.5% of L1 and L2 (M2);
  * length grid without length compositions: from growth (#241 hand-off).
* **Values derived from the data** (`R/config-defaults.R`; `config_default_derived`):
  * B0 of each pool: the spawning output of an unfished population whose total biomass is 20 times the largest annual catch (A15). The multiple is calibrated on the bundled models, and catch in numbers is weighed at the unfished mean weight. Without positive catch, B0 starts at 1 with no prior, and `config_b0_not_derived` says so;
  * each selectivity version, per form, from the pooled compositions of the fleets using it: the mode and the half-mode lengths, with weight compositions read as lengths through length-weight;
  * each index's catchability: the geometric mean of the index (q is relative to the centred prediction), with 0.2.0's bounds scaled by it.
* **Dirichlet-multinomial compositions by default (default preset)**: every length and weight composition uses opal 0.2.0's Dirichlet-multinomial, with its dispersion theta estimated per fleet from 1. The data then weigh themselves: a sample of size n counts as n (1 + theta) / (n + theta). `config_default_likelihood` says so; `weights(distribution = "multinomial")` restores the multinomial. The legacy preset keeps the multinomial.
* **`weights(distribution = )` changes #244's behaviour per preset.** Under the default preset, a dispersion row it adds, Dirichlet or Dirichlet-multinomial, is estimated with the default prior, the same row `opal_config()` writes. Under the legacy preset it is fixed at 1 with no prior, as before (opal 0.2.0's `get_map()`). An existing dispersion row is left as it is.
* **B0 start and growth SDs follow the engine** (PR 289 Copilot round): with SD-linear growth variability, or reference ages outside the age classes, B0's start and the default growth SDs now use the engine's variability rule and reference lengths (L1 and L2), so they change from earlier drafts; CV-linear growth with reference ages on the age classes is unchanged.
* **`opal_data_weights(fit)`** (new, exported; `R/opal-data-weights.R`): after a fit, each likelihood component's and each fleet's or index's negative log-likelihood and share of the objective, the input and effective sample sizes, theta (flagged at a bound), and the index SD. It returns a data frame.
* **Default priors (default preset; gap U5)**: 0.2.0's `get_priors()` prior types and SDs, centred on the starting values (0.2.0 centres selectivity on 0): B0 lognormal SD 1, catchability 1.5, selectivity normal SD 2, growth as in 0.2.0, and composition dispersion lognormal 2 (0.2.0's normal(0, 2) on log theta). Densities apply on the estimation scale with no Jacobian (R11). `config_default_priors` lists them; `priors()` changes them. `form()` and `weights()` give the rows they create the same priors. The legacy preset writes no default priors, and its default rows have origin `"preset"`.
* **Selectivity rows by default**: every fleet's active selectivity version gets its slots, with or without `biology` (previously only `form()` wrote them).
* **`form()`** uses the same rules through `.opal_form_defaults()`, so each form's defaults live in one place, ready for the form registry: selectivity and catchability starts from the data, the M1 rule for growth SDs under cessation, and (default preset) the M2 cessation start and the default priors.

## Acceptance (bundled models from observations and biological inputs)

Fits through #242's adapter on a local merge with `242-legacy-preset` (ae6861b). `opal_fit()` is run as in the quickstart (no hand-tuning), from the defaults (A), with the bundled selectivity forms set by `form()` (B), and for IO yellowfin also with seasonal catchability (C). Full tables and the earlier multinomial runs are in opal-sandbox `orchestration/opal-milestone-1/prs/246-data-driven-defaults/notes.md` and `dm-experiment.md`.

| model | run | passes `opal_fit()` checks | objective | B0 | final depletion |
|---|---|---|---|---|---|
| Opakapaka | A | yes | 1782.22 | 4119 | 0.773 |
| Opakapaka | B | yes | 1755.75 | 4197 | 0.717 |
| IO yellowfin | A | yes | 12379.86 | 1.88e6 | 0.126 |
| IO yellowfin | B | yes | 12181.72 | 2.73e6 | 0.287 |
| IO yellowfin | C | yes | 12176.85 | 2.79e6 | 0.292 |
| WCPO bigeye (`opal_baseline_data`) | A | yes | 108968.28 | 4.05e5 | 0.076 |
| WCPO bigeye (`opal_baseline_data`) | B | no: harvest-penalty check (0.41) | 105244.88 | 4.94e5 | 0.122 |

* Every model has a finite objective and gradient at the start.
* WCPO bigeye B converges (KKT gradient 4e-10, positive Hessian, valid population), but catch is constrained in some step. This is a genuine fit problem of the bundled selectivity forms under these weights, not a numerical one.
* Under the multinomial (before this PR's Dirichlet-multinomial default), IO yellowfin B and C failed only on a double-normal width at its bound (the at-bounds case of #288), and WCPO bigeye did not converge. Its composition sample sizes (2210, 252 and 19,300 per sample) dominated the fit. Under the Dirichlet-multinomial they weigh as 24-58 and about 290.
* Cessation growth from the defaults passes for Opakapaka and IO yellowfin (M2).
* For Opakapaka, the bundled fit has objective 1832.4, B0 4499 and depletion 0.68. For IO yellowfin, C2 has B0 4.10e6 and depletion 0.33. Neither is like for like: they use other priors, min_age and fleet sets.

## Tests

`tests/testthat/test-config-biology.R` (new) triggers each message and checks each rule (rows, values, origins, priors, errors), the Dirichlet-multinomial default and `opal_data_weights()`. Existing tests are updated where the defaults now write selectivity rows, a catchability start from the index, dispersion rows and default priors.

Three expectations in #242's `test-opal-legacy.R` change with the intended new defaults: the origins of rows derived from the data, and `form()`'s start from the compositions.

## NEWS

* `opal_config()` writes starting values derived from the data and, with the new `biology()`, the biological inputs of a new stock (#246). Each fleet's selectivity starts from its compositions and each index's catchability from its scale. With `biology()`, B0 starts from the catch, and the growth, natural mortality, maturity, length-weight and stock-recruitment rows are written. Under the default preset, compositions use the Dirichlet-multinomial with the dispersion estimated per fleet, and B0, catchability, selectivity, growth and dispersion get opal 0.2.0's prior types and SDs centred on their starts. Under the default preset, `weights(distribution = )` adds dispersion rows estimated with that prior; under the legacy preset they stay fixed, as in opal 0.2.0. The new `opal_data_weights()` shows what each data set weighs in a fit (fits without random effects). B0's start and the default growth SDs use the engine's growth-variability rule and reference lengths. Messages list every default and its rule. Cessation growth now starts near the von Bertalanffy curve of the inputs, in `biology()` and in `form()`.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2FMzc66pE9m6qAXE8X
