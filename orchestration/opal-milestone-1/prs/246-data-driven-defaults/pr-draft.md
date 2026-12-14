Data-driven defaults and biological inputs (#246)

Closes #246.

`opal_config()` now builds a complete starting configuration for a new stock from its observations plus a small set of biological inputs given with the new `biology()`. Every default is written as table rows (invariant 10), and a message names the rule that produced it (principle 3). Spec: `dev/CONFIG-SPEC.md` sections 5.2, 5.5, 5.9, 6.1, 6.2 (`form()`), 9.2, 9.3 and 11. No engine change: the scientific contract and every bundled fit are unchanged.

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
  * B0 of each pool: the spawning output of an unfished population whose total biomass is 20 times the largest annual catch (A15);
  * each selectivity version, per form, from the pooled compositions of the fleets using it: the mode and the half-mode lengths, with weight compositions read as lengths through length-weight;
  * each index's catchability: the geometric mean of the index (q is relative to the centred prediction), with 0.2.0's bounds scaled by it.
* **Default priors (default preset; gap U5)**: 0.2.0's `get_priors()` rules centred on the starting values: B0 lognormal SD 1, catchability 1.5, selectivity normal SD 2, and growth as in 0.2.0. Densities apply on the estimation scale with no Jacobian (R11). `config_default_priors` lists them; `priors()` changes them. The legacy preset writes no default priors.
* **Selectivity rows by default**: every fleet's active selectivity version gets its slots, with or without `biology` (previously only `form()` wrote them).
* **`form()`** uses the same rules through `.opal_form_defaults()`, so each form's defaults live in one place, ready for the form registry: selectivity and catchability starts from the data, the M1 rule for growth SDs under cessation, and (default preset) the M2 cessation start and the default priors.

## Acceptance (bundled models from observations and biological inputs)

Fits through #242's adapter on a local merge with `tmp-242-rebase`, with `opal_fit()` as in the quickstart (no hand-tuning). Full table in the notes (opal-sandbox `orchestration/opal-milestone-1/prs/246-data-driven-defaults/notes.md`).

* Every model: finite objective and gradient at the start.
* Opakapaka: every variant passes the fit checks from the defaults: defaults alone, the bundled selectivity forms, and cessation growth under `"cv"` and `"sd"` (M2). Objective 1839.6 against the bundled fit's 1832.4, B0 4062 against 4499.
* IO yellowfin: the defaults pass (and cessation growth). With C2's double-normal forms the fit converges by KKT (gradient 6e-9) with one width slot at its bound, which the raw-gradient check rejects.
* WCPO bigeye (`opal_baseline_data`): the start is finite, but no variant passes, and neither do the bundled lists. With effective sample sizes capped at 50 and the bundled forms it converges by KKT; the cap is left as an open question.

## Tests

`tests/testthat/test-config-biology.R` (new) triggers each message and checks each rule (rows, values, origins, priors, errors). Existing tests are updated where the defaults now write selectivity rows, a catchability start from the index and default priors.

## NEWS

* `opal_config()` writes starting values derived from the data and, with the new `biology()`, the biological inputs of a new stock (#246). Each fleet's selectivity starts from its compositions and each index's catchability from its scale. With `biology()`, B0 starts from the catch, and the growth, natural mortality, maturity, length-weight and stock-recruitment rows are written. Under the default preset, B0, catchability, selectivity and growth get opal 0.2.0's priors centred on their starts. Messages list every default and its rule. Cessation growth now starts near the von Bertalanffy curve of the inputs, in `biology()` and in `form()`.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2FMzc66pE9m6qAXE8X
