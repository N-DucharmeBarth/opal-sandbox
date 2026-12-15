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

## Review fixes

Pushed: fork branch `tmp-285-review-fixes` = 47c4e71 on e500e67, S5 and S6
only (the orchestrator paused D5 work, S1-S4, N1 and DQ1, while the project
lead reconsiders D5). test-opal-structure.R and test-opal-verbs.R pass.

Held, not pushed: bbfe3e9 (on e500e67) did all the items below before the
pause. It is saved as `held-d5-review-fixes.patch` in this folder
(`git am` onto e500e67). Its R CMD check (`--no-manual
--ignore-vignettes`, NOT_CRAN): 2 NOTEs as on dev, tests
`[ FAIL 0 | WARN 32 | SKIP 6 | PASS 10364 ]`. Its N3 change (finite
`age_upper`) is not D5 but is held with it, since only S5 and S6 were
cleared.

What bbfe3e9 does, item by item:

Review: `review.md` on sandbox branch `claude/opal-milestone-1-285-review`
(c68654b), at f5374f0.

* S1: the `init_from()` test now also moves q (+0.3 on the log scale);
  the adapter gives it back to 1e-12. The real-fit round trip (golden
  reference MLE) is e500e67's test.
* S2: the docs on exactness are e500e67's (§5.12, `?opal_config_parameters`,
  `?opal_from_legacy`). The edited-q test now sets bounds 0.01-5 and checks
  `out$bounds` for `log_cpue_q` = log(bound) + centre at the adapter's
  vector (positions from the objective's `par` names).
* S3: new message `legacy_catchability_unconverted` (helper
  `.opal_catchability_unconverted()`), from the import, the adapter and
  `init_from()`, naming the versions and where the model is not finite;
  spec §5.12 and §9.6; roxygen of `opal_from_legacy()`. Tested on
  `wcpo_bet` (import, silent record path, recompute).
* S4 (first option): the record's values entry also holds `centre_hash`
  (`.opal_legacy_hash_centre()`: the catch hash's rows, the index rows'
  placing columns and timing; not value, SD or CV). A change there
  recomputes the values like a parameter edit, with
  `setup_legacy_recomputed` "Catch and index rows (catchability) changed
  since import". Identity round trips unchanged (`identical()`). Test:
  catch x 1.2 recomputes q at the new centre, everything else identical to
  the source; an index value edit keeps the record. Spec §5.12, §8.4.
* S5: `.opal_row_key()` leaves out `version_map`'s `month` when NA and puts
  it after the step otherwise: keys are (quantity, target, step, group)
  again; the test expectation is restored.
* S6: the month row now has step 2, so a lookup that read it would give
  `ll_march` at step 2; the test asserts it does not. Mutation (filter
  removed): 2 failures in test-opal-structure.R.
* N1: `.opal_catchability_centre()` evaluates `opal_model()` once in plain
  R and reads RTMB's report store (`environment(RTMB::REPORT)$ans`,
  cleared before and after), falling back to the taped report if the store
  is not there. Identical centres (difference 0) on all four bundled
  models. Times per call, tape -> plain: opakapaka 1.05 -> 0.05 s,
  opal_baseline 13.2 -> 0.12 s, io_yft 14.7 -> 0.10 s, wcpo_bet 14.5 ->
  0.09 s. test-opal-legacy.R + test-opal-structure.R: 137 s together (the
  reviewer: test-opal-legacy.R 375 s at f5374f0, 135 s on dev). Test:
  plain equals tape, and the store is left empty.
* N2: the prediction test uses year and season from `ts`.
* N3: `age_upper` must be finite too (NA = no limit); tested.
* N4: for #243's issue: movement `target` (area name) and `outputs` targets
  on population quantities are not checked yet.
* N5: the helper counts indices as `get_cpue_like()` (lengths of q, tau,
  omega, creep).

## Design questions (views; no code)

* DQ1: design note below; waiting for the orchestrator.
* DQ2: routed to #243 (a message when q is fixed or shared across indices).
* DQ3: agreed; the PR text says the default-preset start changes meaning.
  It does not run through the adapter yet.
* DQ4: agreed; stage 5's validator should check that a row's month lies in
  its step (and that `month` with `step` NA means that month in every
  step). Spec text for #243 or stage 5, not this PR.
* DQ5: answered by N1 (plain evaluation, no tape).

## DQ1 design note (paused with D5): the uncentred data-derived q start

Rule: for each estimated catchability version with a default row,

  q = exp(mean(log index)) / V,

where `mean(log index)` is #246's geometric mean of the values of the
indices that use the version (rows inside the calendar), and V is the
unfished equilibrium vulnerable quantity of the index's fleet at the start
values: V = R0 * sum_a n_a * s_a * (w_a for a weight index, else 1), with
n_a the unfished numbers per recruit at age, w_a weight at age (both from
#246's `.opal_per_recruit()`, which returns sums today and would return the
vectors too), R0 = B0 / spawning output per recruit (#246's B0 rule), s_a
the fleet's selectivity at age at its start slots (`sel_logistic()` etc. in
plain R; length selectivity through the PLA #246 already builds).
Hyperstability 1 and creep 0 are the defaults, so V needs no other term.
Bounds stay #246's: 0.001 to 10 times the start.

Cost: a few vector operations, no model evaluation and no tape inside
`opal_config()`. Taking the unfished level instead of the time series at
the start values biases the start low by the mean depletion (about a
factor of 2 for a stock at half of B0), well inside the bounds; the start
is only a start.

Rejected: the predicted vulnerable biomass over the series at the start
values, as #246's text has it. It needs the full 0.2.0 inputs (the
adapter) and one model evaluation inside `opal_config()`. With N1 the
evaluation is cheap (0.1 s), but the default preset does not run through
the adapter yet, and `opal_config()` would then depend on the adapter
that stage 1b removes.

Fallback: when B0 or the per-recruit quantities are not derived
(`config_b0_not_derived`) or the selectivity is not started, q stays 1
(a placeholder) and the message says so.

Spec: #246's §5.9 sentence ("When the stored unit becomes uncentred q ...
the start becomes exp(mean(log index) - mean(log predicted vulnerable
biomass at the start values)), written by the change that moves the unit")
is replaced by the rule above, in present tense; this PR's §5.9 sentence
("The catchability start 1 and its bounds are structural placeholders ...;
#246 derives the start from the data") goes. §5.12 stays.

## D5 narrowed by the project lead (65ec7b0 on 47c4e71; fork branch tmp-285-review-fixes)

* Stage 1a keeps q in the engine's centred unit, as on dev. Removed:
  `R/opal-catchability-unit.R` and every call site. `R/opal-legacy.R`,
  `R/config-parameters.R` and `tests/testthat/test-opal-legacy.R` are dev's
  again, except `month` NA in `.opal_legacy_version_map()` and in one
  hand-written row of the legacy test. The man pages of
  `opal_from_legacy`, `init_from` and `opal_config_parameters` match dev.
  This cancels S1-S4, N1 and the DQ1 note. `held-d5-review-fixes.patch` is
  superseded and kept only for the record.
* Spec §5.12: a "Catchability unit" paragraph. In stage 1a q is relative
  to the centred prediction. Stage 1b, which removes centring, makes the
  stored unit the uncentred q, with a `config_format` bump and a migration
  that converts q at the starting values. After a fit the uncentred q is
  `log_cpue_q - centre`. The parameter table row says "stage 1a: centred;
  from stage 1b, uncentred". In §5.9 the default bounds are "in the
  centred unit of stage 1a". Removed: the sentence saying #246 derives an
  uncentred start, the §8.2 import rule and the §8.5 `log_cpue_q`
  exception.
* S5 and S6 are kept (47c4e71). N3 (finite `age_upper`) is not applied; it
  is in the superseded patch only.
* Item 3, the post-fit uncentred q: not built, proposed (below).
* Verification of 65ec7b0: test-opal-legacy.R 0 failures, 870 passed, in
  96 s (the reviewer measured 135 s on dev and 375 s at f5374f0).
  test-opal-structure.R (355), test-opal-verbs.R (217), test-opal-config.R
  (218) and test-config-parameters.R (670) all pass. Full R CMD check
  (`--no-manual --ignore-vignettes`, NOT_CRAN): 2 NOTEs as on dev,
  `[ FAIL 0 | WARN 32 | SKIP 6 | PASS 10313 ]`.

### Proposal: where the post-fit uncentred q goes

No existing post-fit place fits without scope creep:
* `opal_report()` and `summary.opal_obj()` are in `R/opal-object.R`, and
  `summary.opal_fit()` is in `R/opal-fit.R`. Both files belong to the 0.2.2
  maintenance work and are off limits.
* The residual table (`R/opal-residuals.R`) has one row per observation
  and a fixed set of columns. A per-index constant does not belong there,
  and adding a column changes the table's schema.
* `opal_data_weights()` belongs to #246.

Proposed: a small exported accessor, `opal_catchability(x)`, in a new file.
For a fitted `opal_obj` it returns one row per index: `index`,
`log_q_centred` (the fit's `log_cpue_q`), `centre` and `q` (uncentred,
`exp(log_q_centred - centre)`). The centre is computed from
`opal_report(x)`: `number_ysa`, `sel_fya` and `weight_fya_mod` give the
vulnerable quantity at each index row, and creep and omega come from the
fit's parameters, exactly as `get_cpue_like()` does. That is one report
evaluation, as `opal_report()` already makes. There is no engine change
and no tape beyond the runtime the report uses. Size: about 40 lines and
one test, a hand computation on the opakapaka quickstart fit.

Checked by hand on `opaka_quickstart_fit.rds` (report 0.75 s):
* `log_q_centred` is 0.00177 and -0.00426;
* the centre is 7.943 and 6.905;
* the uncentred q is 3.56e-4 and 9.98e-4;
* `q * V^omega` reproduces the reported `cpue_pred` exactly.

## opal_catchability(), reservations, N3 (fdccbbe on 65ec7b0; tmp-285-review-fixes)

* `opal_catchability(x)` is a new exported function in a new file,
  `R/opal-catchability.R`; no edit to opal-object.R or opal-fit.R. For each
  index it gives `index`, `fishery`, `rows`, `log_q_centred`, `centre` and
  `q`. The centre is computed from `opal_report(x)`, replicating
  `get_cpue_like()`: the creep is added row by row, year and season come
  from `ts`, weight is used for an index in weight, plus `1e-6`, the omega
  exponent applies, and the number of indices is counted as the engine
  counts it. Classed errors: `opal_catchability_argument` (not an opal_obj,
  or no fit) and `opal_catchability_no_index`. It has roxygen, an example
  on the quickstart fit, and a pkgdown entry under "Assessment workflow"
  (the roxygen `@family assessment workflow` regenerates those man pages'
  See-also lists).
* Test (test-opal-catchability.R, 19 expectations): on the opakapaka
  quickstart fit, the centre and q match a hand computation from the
  report to 1e-14 (omega 0 and creep 0 asserted), and q times the
  vulnerable quantity equals `cpue_pred` to 1e-12. It also checks the
  three errors.
* Spec §5.12 now also holds:
  * the stage 1b start and migration rule for the uncentred q (DQ1: the
    unfished equilibrium vulnerable quantity, with no model evaluation);
  * the statement that in stage 1a no rule writes an uncentred start
    (#246's geometric-mean start is in the centred unit);
  * `opal_catchability()`;
  * the reserved analytic catchability, under the existing form name
    `"analytic"` (§7.2 already reserved it with `stage_catchability_form`
    at stage 8; I kept that stage and wrote "not before 1b"). The text
    covers the closed-form weighted mean, how hyperstability enters, the
    prior as one more weighted term, the conditions (lognormal; not time
    varying or random; a shared q only through the joint weighted mean),
    the MCMC caveat and that the reported q is uncentred. §7.2's row
    points to §5.12.
* N3: `age_upper` must be finite too, and it is tested. No other non-D5
  nit applied: N2 and N5 concerned the removed D5 tests and helper, and
  N4 is for #243.
* Verification of fdccbbe: test-opal-catchability.R (19),
  test-opal-structure.R (356) and test-opal-legacy.R (870, 91 s) pass. Full
  R CMD check: 2 NOTEs as on dev, `[ FAIL 0 | WARN 32 | SKIP 6 | PASS
  10333 ]`; examples OK.

## Review F1 (scoped check of fdccbbe)

The new test calls `.opal_catchability_table()` with omega 1.3 and creep
0.01 on the opakapaka fit's report and checks the centre and q against a
hand computation, `log(mean((1 + 0.01 (j - 1)) V^1.3))`, to 1e-12.
Mutations: with omega ignored, 4 failures; with creep ignored, 4 failures;
both mutations reverted. test-opal-catchability.R: 23 passed.

## Copilot review of PR 291 (a39ab7a on 4433165; fork branch tmp-285-copilot-fixes)

C1: the analytic-q formula in spec §5.12 now weights each index term by
`lambda_i / sigma_i^2` (0 for `use = FALSE`) and the prior term by
`prior_lambda`, so it minimises the same objective as an estimated q.
Copilot's example checks out (log q = 1.5) and is in the text. With no
weight and no prior, setup rejects it; I named no new message id. Spec
text only. The reply is in `copilot-replies-291.md`.
