Stage 1a format reservations in merged code (#285)

Closes #285. Part of milestone "Configuration contract and stage 1a"
(dev/DESIGN.md §6 invariants 4 and 5, §7; dev/CONFIG-SPEC.md §1, §5.2,
§5.6, §5.9, §5.11, §5.12, §6.2, §7.2). Branch `285-format-reservations`
on `dev` 11d5520 (#239-#242, #244 merged). Implements the reservations of
the stage 1a reservation review that touch merged code (R1, R2, R4, R8,
D5); #243 adds the remaining spec text and the setup stage checks.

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
  `vulnerable_biomass`.
* **Catchability unit (D5).** The `catchability` row holds the uncentred
  q (the index's prediction is q times its vulnerable quantity); spec §5.12
  no longer plans a unit change. opal 0.2.0 centres each index's
  predictions, and the centre depends on every parameter but q, so the
  conversion is made at a parameter vector, in one place
  (`R/opal-catchability-unit.R`, removed with the adapter in stage 1b):
  * `.opal_catchability_centre(data, parameters)` reports the 0.2.0 model
    once with every element fixed and returns each index's centre;
    `.opal_catchability_rescale()` scales `init`, bounds and a lognormal
    prior's median of the catchability rows;
  * `opal_from_legacy()` stores the uncentred q (source `log_cpue_q`,
    bounds, prior median shifted by the centre at the source's parameters;
    so `parameters` must be the model's full list, else `legacy_argument`);
  * the adapter centres q at its own start values when the record's values
    do not apply (the identity round trips use the record, so they stay
    `identical()`); rows sharing one estimated element take the first
    row's centred value; the centred q's default bounds are recognised
    within a relative 1e-12;
  * `init_from()` uncentres a fit's `log_cpue_q` at the fit's parameters;
  * where the model is not evaluable at those values (`wcpo_bet`'s bundled
    start values give negative numbers at age and a NaN objective), q is
    not converted.
  `opal_config()`'s default catchability rows are unchanged (start 1,
  bounds 0.001-10), now placeholders in the uncentred unit until #246's
  data-derived start.
* `dev/CONFIG-SPEC.md`: §5.2 (setting, format rule), §5.6 (`month`), §5.9
  (movement keying), §5.11 (columns, reserved names), §5.12 (catchability
  unit and its 0.2.0 conversion), §6.2 (`move()`, `setting()`), §7.2
  (`matrix_at_age`), §8.2 and §8.5 (import of q; the recompute path's one
  parameter exception, `log_cpue_q` to `all.equal()`), §9.3
  (`verb_setting_read_only` on `config_format`).

No numerical change on the legacy path and no contract bump: the engine is
untouched; the adapter's output for the four bundled models is
`identical()` to the source lists and the golden Opakapaka objective and
gradient are unchanged. Default configurations change only by the new NA
columns and the setting. A default-preset model's start for q on the
0.2.0 engine is now 1 in the uncentred unit, converted at the start
values, instead of 1 in the centred unit.

## Tests

* Legacy round trips: `identical()` data, parameter list and map for
  `opal_baseline`, `opakapaka`, `wcpo_bet` and `io_yft`; the recompute path
  equal to the source with `log_cpue_q` to `all.equal()` (1e-12); golden
  Opakapaka identical objective and gradient.
* D5: the imported q is the source's centred q over each index's centre,
  and `q * vulnerable^omega` reproduces 0.2.0's reported `cpue_pred`
  (opakapaka, opal_baseline); import, no edit, adapt back is exact; an
  edited q is centred at the adapter's start values (values and prior);
  `init_from()` uncentres at the fit's values; an incomplete parameter list
  is `legacy_argument`; the converted bounds and prior median at the
  conversion vector; from the golden reference MLE, `init_from()` stores q
  uncentred at the fit and the adapter gives the fitted `log_cpue_q` back;
  the record path does not run the conversion (helper mocked to fail).
* `move()`: rows keyed by name, the same rows with the areas reordered,
  a repeated pair replaced; seasonal movement versions carry the target.
* `version_map$month`: valid content, ignored by the lookup, range and key
  checks; `outputs` target and age checks and keys; `config_structure`
  names `month` and `age_lower`; a missing `config_format` is
  `setup_setting`; `setting()` refuses `config_format`.
* Existing verbs-versus-direct-edit `identical()` tests updated for the new
  column (`month = NA_integer_` in hand-written rows).

Verification on f5374f0 (e500e67 adds tests and docs only; test-opal-legacy.R passes): `R CMD check --no-manual --ignore-vignettes` (NOT_CRAN): 2 NOTEs, as on `dev`; tests 0 failures (10335 passed). No vignette touched.

## NEWS entry

```
* Configuration format reservations (#285): `opal_config()` records the
  configuration's format in the read-only setting `config_format` (1);
  `version_map` has a `month` column and `outputs` has `target`,
  `age_lower` and `age_upper` (all `NA` for now); `move()` keys movement
  rows by the destination area's name (`target`) and the age class
  (`index`), so reordering areas changes nothing. The stored catchability
  is the uncentred q: `opal_from_legacy()` and `init_from()` convert opal
  0.2.0's centred q at the model's parameters, and the adapter converts
  back at the starting values.
```

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JBJkPRpFuNacDmByv
