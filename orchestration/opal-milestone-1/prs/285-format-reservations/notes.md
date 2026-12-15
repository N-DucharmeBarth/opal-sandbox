# #285 format reservations: worker notes

Branch `285-format-reservations` (fork), base upstream `dev` 11d5520.

## Early design questions (sent to the orchestrator; proceeding with the defaults)

### Q1. D5: converting between uncentred and centred q needs a model evaluation

0.2.0's index prediction (`get_cpue_like()`) is
`log pred_i = log(adjust_i) + omega * log(sum_n_i) - centre + log_cpue_q`,
with `centre = log(mean_i(exp(log(adjust_i) + omega * log(sum_n_i))))` over
the index's rows. So `log q_centred = log q_uncentred + centre`, and `centre`
depends on every parameter except q (numbers at age, selectivity, weight,
creep, omega). No constant factor exists: the conversion is defined only at
a parameter vector.

Default (proceeding): one internal helper, `.opal_catchability_centre(data,
parameters)` (R/opal-legacy.R), that tapes the 0.2.0 model once with every
element fixed, reads `number_ysa`, `sel_fya`, `weight_fya_mod` from its
report and returns the centre per 0.2.0 index. Used at three places:

* `opal_from_legacy()`: table `init` = `exp(log_cpue_q - centre)` at the
  source's parameters; the q bounds and the lognormal prior median shifted
  by the same centre (so init, bounds and prior stay in one unit).
* the adapter, when catchability values come from the tables (an edit, or
  no record): `log_cpue_q = log(init) + centre` at the adapter's own
  parameter list, bounds and prior shifted alike. With the record and an
  unchanged hash the record's values are used as today, so the identity
  round trips stay `identical()`; the recompute path is `all.equal()`.
* `init_from()`: an estimated `log_cpue_q` is uncentred at the fit's
  parameters.

On the 0.2.0 engine a fixed q therefore fixes the centred q at its start
conversion (documented; stage 1b removes centring). Defaults of
`opal_config()` stay `init` 1, bounds 0.001-10 (acceptance: defaults
unchanged); #246's data-driven uncentred start replaces them (whichever
lands second adapts; its formula is the one in #246's spec text).

Cost: one extra tape per `opal_from_legacy()` and per adapter call that
recomputes catchability (seconds for wcpo_bet; to be measured).

### Q2. Spec text

The issue says #243 adds the spec text. Default: this PR updates only the
spec tables and sentences describing what it changes (settings row
`config_format` and the §5.2 bump rule, `version_map.month`, `outputs`
columns, §5.9/§6.2 movement keying, §7.2 `matrix_at_age`, §5.12
catchability unit); stage ids and setup checks stay #243's.

## Implementation (f5374f0 on 11d5520)

As in `pr-draft.md`. Decisions beyond the brief:

* `config_format` is refused by `setting()` even when its row is absent
  (other read-only settings may be set once); a configuration without it
  fails the structure check (`setup_setting`, "is missing").
* `version_map$month` sits after `step`; `.opal_row_key()` shows the first
  four columns, so a `version_map` row key in messages is now
  (quantity, target, step, month) instead of (..., group): one test
  expectation changed. Months must be 1-12 (calendar month), checked in
  `.opal_check_structure()` as `setup_reference`.
* `outputs` key is (quantity, target, age_lower, age_upper); target must be
  a fleet or index; ages >= 0, lower <= upper, as `setup_option`.
* `"matrix_at_age"` is reserved in spec §7.2 only, not added to
  `.opal_quantities$movement$forms` (stage 11b adds the option and what
  `form()` writes for it).
* D5 is in one file, `R/opal-catchability-unit.R` (two helpers), plus call
  sites in `opal-legacy.R` (import, adapter, `init_from()`) and the
  adapter's default-bounds check (relative 1e-12 for `log_cpue_q`).
  R/config-defaults.R and R/opal-data-weights.R are not touched.
* Rows sharing one estimated q element across indices (a 0.2.0 q recycled
  over its indices) take the first row's centred value in the adapter, so
  the recycled-value collapse still writes one element.
* A non-finite centre (model not evaluable at those values) leaves q
  unconverted. `wcpo_bet`'s bundled start values give negative numbers at
  age and a NaN 0.2.0 objective, so its imported q stays 1 (`log_cpue_q`
  0) in both directions.

## Coordination with #246

#246 writes the default catchability start in today's centred unit and its
spec text gives the uncentred formula for this PR. Whichever lands second:
the default rows (`R/config-parameters.R`, start 1, bounds 0.001-10) are
placeholders in the uncentred unit after this PR; #246's start
`exp(mean(log index) - mean(log predicted vulnerable biomass at the start
values))` is what replaces them, and #246's §5.9 paragraph ("When the
stored unit becomes uncentred q ...") becomes present tense. If #246 lands
first, the rebase is that paragraph plus its start rule; nothing in
`R/opal-catchability-unit.R` changes.

## Open questions (for the orchestrator / #243)

1. On the 0.2.0 engine a fixed q is fixed in the centred unit at the
   start-value conversion, and a catchability version shared by several
   indices (0.2.0 mirror, or a recycled q) is one centred q. Neither is
   the uncentred meaning; both go away with stage 1b. Should #243's setup
   say so (a message when q is fixed or shared across indices)?
2. The conversion needs one model report (one tape) per
   `opal_from_legacy()`, per adapter call that recomputes parameters, and
   per `init_from()` with `log_cpue_q`. Fine for the bundled models;
   `test-opal-legacy.R` took about 5 min here.
3. Configurations made before this PR (no `config_format`, no new columns)
   fail `opal_config(cfg)`'s structure check. None exist outside tests;
   stage 4's migration covers later bumps.

## Verification (f5374f0; the code checked was ada290e, which differs only by a spec line wrap)

* `R CMD check --no-manual --ignore-vignettes` (NOT_CRAN=true,
  `_R_CHECK_FORCE_SUGGESTS_=false` because the `quarto` R package is not
  installed here): Status 2 NOTEs (hidden `.renvignore`; `head`/`tail`
  global functions), the same two as on `dev` per #242's notes. Tests:
  `[ FAIL 0 | WARN 32 | SKIP 6 | PASS 10335 ]`; the 32 warnings come from
  test-prep-wf.R (27), test-likelihoods-schemes.R (3) and test-opal-fit.R
  (2), none from files this PR touches.
* Legacy identity round trips (`identical()` data, parameters, map for
  the four bundled models) and the golden Opakapaka test pass.
* `devtools::document()`: man pages regenerated (init_from, move,
  opal_config, opal_config_parameters, opal_from_legacy, setting).
* No vignette touched, so none rendered. `pkgdown::check_pkgdown()` could
  not run (needs the `quarto` R package); no topic was added or removed.

## Orchestrator conditions on D5 (e500e67)

* (a) Roxygen (`opal_config_parameters`, `opal_from_legacy`) and spec §5.12
  say the bounds and prior median are exact only at the conversion vector.
  Test: opakapaka's imported q bounds and lognormal median equal the
  source's shifted by the centre at the source parameters, and return to
  0.2.0's (default bounds, prior par1 within 1e-12) on the recompute path.
* (b) `init_from()` uncentres at the fitted vector. Test: from the golden
  reference MLE (`opaka-quickstart.rds`, `parList()`), table q =
  `exp(log_cpue_q - centre at the fit)`; the centre at the fit differs from
  the start's by more than 1e-3, so the test tells the two apart; the
  adapter then gives the fitted `log_cpue_q` (1e-10); a second
  `init_from()` of the same fit changes nothing. No other code reports q in
  table units yet (outputs are #243 and later).
* (c) The record path does not run the helper. Test: with
  `.opal_catchability_centre()` mocked to error, the unedited import still
  adapts back `identical()` to the source.
* Verification of e500e67: test-opal-legacy.R all pass. The change is tests
  and docs only, so the full R CMD check of f5374f0 stands for the code.
