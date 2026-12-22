Stage 1a format reservations in merged code (#285)

Closes #285. Part of milestone "Configuration contract and stage 1a"
(dev/DESIGN.md §6 invariants 4 and 5, §7; dev/CONFIG-SPEC.md §1, §5.2,
§5.6, §5.9, §5.11, §5.12, §6.2, §7.2). Branch `285-format-reservations`
on `dev` 11d5520 (#239-#242, #244 merged). Implements the reservations of
the stage 1a reservation review that touch merged code (R1, R2, R4, R8,
D5 as spec text); #243 adds the remaining spec text and the setup stage checks.

## What changes

* **Configuration format (R1).** New setting `config_format` (int,
  global, 1 in this version; package constant `.opal_config_format`),
  written by `opal_config()` and so by `opal_from_legacy()`, required by
  the structure check like the other written settings, and never changed
  by `setting()` (`verb_setting_read_only`). Spec §5.2: a new table,
  column, or change of what a key or value means increments it; setup
  rejects a newer value (#243, `setup_config_format`) and stage 4 upgrades
  older ones.
* **Movement keyed by name (R2).** `move()` writes `target` = the name of
  the area moved to and `index` = the age class (1: the rate at every age,
  form `"matrix"`), replacing a pair's existing row by (`group`, `target`).
  Reordering the areas of `partitions` changes nothing (test). Spec §7.2
  reserves form `"matrix_at_age"` (stage 11b; spec text only, not yet an
  accepted option); §5.9's keying rule names movement's `target`.
* **Versions within a step (R4).** `version_map` gets the key column
  `month` (int, after `step`): NA = every event of the step, otherwise a
  calendar month 1-12 (checked, `setup_reference`). Every writer
  (`opal_config()`, `form()`, `vary()`, `recruitment()`, `move()`,
  `process_error()`, `opal_from_legacy()`) writes NA, and
  `.opal_version_lookup()` reads only rows with `month` NA; #243 rejects a
  non-NA month with `stage_versions`.
* **Outputs (R8).** `outputs` gets `target` (chr; NA = the population, else
  a fleet or index), `age_lower` and `age_upper` (dbl, years; NA = no
  limit), NA in the default rows; the structure check verifies the target
  and the age range, and the key is (`quantity`, `target`, `age_lower`,
  `age_upper`). Spec §5.11 reserves `fishing_mortality_*` and
  `vulnerable_biomass`. Ages must be finite and >= 0, with
  `age_lower <= age_upper`.
* **Catchability unit (D5, narrowed by the project lead).** Stage 1a keeps
  catchability in the engine's unit, relative to the index's centred
  prediction, as on `dev`: no code change. Spec §5.12 reserves the change:
  stage 1b, which removes centring from the engine, makes the stored unit
  the uncentred q, with a `config_format` bump and a migration that
  converts q at the starting values (`log q = log_cpue_q - centre`); the
  stage 1b start rule (unfished equilibrium vulnerable quantity, no model
  evaluation) is reserved there too.
* **Analytic catchability (reserved, spec only).** §5.12 specifies form
  `"analytic"` (already named in §7.2, engine stage 8): log q profiled out
  as the 1/sigma^2-weighted mean of log index minus log predicted
  vulnerable quantity (hyperstability in the prediction, a prior on log q
  as one more weighted term), for lognormal indices, time-invariant
  non-random q, and a shared q only in the joint weighted form; under MCMC
  q must be a parameter or integrated out.
* **`opal_catchability(x)`** (new, exported, `R/opal-catchability.R`): for a
  fitted model, one row per index with `log_q_centred` (the fitted
  `log_cpue_q`), `centre` (from the fit's report: numbers at age,
  selectivity and weight at the index rows, creep and hyperstability) and
  the uncentred `q = exp(log_q_centred - centre)`. No engine change; one
  report, as `opal_report()`. Classed errors `opal_catchability_argument`
  (not a fitted `opal_obj`) and `opal_catchability_no_index`.
* **Messages.** `version_map` row keys in messages read (quantity, target,
  step, group), with the month after the step when a row has one.
* `dev/CONFIG-SPEC.md`: §5.2 (setting, format rule), §5.6 (`month`), §5.9
  (movement keying), §5.11 (columns, reserved names), §5.12 (catchability
  unit reserved for stage 1b), §6.2 (`move()`, `setting()`), §7.2
  (`matrix_at_age`), §9.3
  (`verb_setting_read_only` on `config_format`).

No numerical change on the legacy path and no contract bump: the engine is
untouched; the adapter's output for the four bundled models is
`identical()` to the source lists and the golden Opakapaka objective and
gradient are unchanged. Default configurations change only by the new NA
columns and the setting.

## Tests

* Legacy round trips: `identical()` data, parameter list and map for
  `opal_baseline`, `opakapaka`, `wcpo_bet` and `io_yft`; the recompute path
  as on `dev`; golden Opakapaka identical objective and gradient.
* `opal_catchability()`: on the opakapaka quickstart fit, against a hand
  computation from `opal_report()` (centre and q to 1e-14; q times the
  vulnerable quantity equals the reported `cpue_pred`); classed errors on
  unfitted input and on a model without index rows.
* `move()`: rows keyed by name, the same rows with the areas reordered,
  a repeated pair replaced; seasonal movement versions carry the target.
* `version_map$month`: valid content, ignored by the lookup (a month row
  at step 2 would otherwise win there), range and key checks; row keys in
  messages show the group; `outputs` target and age checks and keys; `config_structure`
  names `month` and `age_lower`; a missing `config_format` is
  `setup_setting`; `setting()` refuses `config_format`.
* Existing verbs-versus-direct-edit `identical()` tests updated for the new
  column (`month = NA_integer_` in hand-written rows).

Verification on fdccbbe: `R CMD check --no-manual --ignore-vignettes` (NOT_CRAN): 2 NOTEs, as on `dev`; tests 0 failures (10333 passed); test-opal-legacy.R 91 s. No vignette touched.

## NEWS entry

```
* Configuration format reservations (#285): `opal_config()` records the
  configuration's format in the read-only setting `config_format` (1);
  `version_map` has a `month` column and `outputs` has `target`,
  `age_lower` and `age_upper` (all `NA` for now); `move()` keys movement
  rows by the destination area's name (`target`) and the age class
  (`index`), so reordering areas changes nothing. The specification
  reserves the uncentred catchability for stage 1b and an analytic
  (profiled) catchability.
* `opal_catchability()` returns each index's fitted catchability, both the
  engine's centred q and the uncentred q (the factor between vulnerable
  biomass or numbers and the predicted index), computed from the fit's
  report (#285).
```

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JBJkPRpFuNacDmByv
