# #285 format reservations in merged code: worker brief (wave 3 orchestrator, 2026-12-15)

Issue: upstream #285 = `../../issue-draft-19-format-reservations.md`. Decisions: `../../gap-routing.md` (reservation section; user accepted 2026-12-14) and the review `../../prototypes/reservations/report.md` (R1, R2, R4, R8; D5; D1/D6 context).
Base: upstream `dev` 11d5520 or later (#239-#242, #244 merged). Fork branch `285-format-reservations`; sandbox branch `claude/opal-milestone-1-285-format-reservations`.

## Scope (only these)
* R1 `config_format` setting (int, global, 1; read-only in `setting()`); written by `opal_config()` and `opal_from_legacy()`; accepted by `.opal_check_config()`; spec §5.2 bump rule. Setup's check (`setup_config_format`) is #243's.
* R2 `move()`: `target` = destination area name, `index` = age class (1 for all ages); test that reordering `partitions` changes nothing; form `matrix_at_age` reserved in §7.2 (stage 11b).
* R4 `version_map$month` (int, NA = every event of the step), written NA by every writer (`opal_config()`, verbs, `opal_from_legacy()`); `.opal_version_lookup()` ignores NA.
* R8 `outputs$target` (chr), `age_lower`, `age_upper` (dbl, years), NA by default; quantity names reserved in spec text.
* D5 stored catchability = uncentred q: the default rows (#246 writes a start in the centred unit: coordinate, see below), the legacy adapter centres q for the 0.2.0 engine, `opal_from_legacy()` stores uncentred q; spec §5.12 drops the planned unit change; #246's documented uncentred start rule applies.

## Acceptance
* Default configurations unchanged apart from the new NA columns and the setting; verbs-versus-direct-edit `identical()` tests pass.
* The legacy round trips (`identical()` data, parameters, map for the four bundled models) and golden Opakapaka unchanged; D5 tested by importing, editing nothing, and adapting back exactly.
* `config_structure` names the new columns.

## Coordination
* #246 (data-driven defaults) is in review on `tmp-246-rebase` and will merge first or in parallel; it writes catchability starts in today's centred unit and documents the uncentred rule for this PR. Whichever lands second adapts; keep D5's catchability change in one helper so the rebase is small. Avoid R/config-defaults.R and R/opal-data-weights.R unless D5 requires a line there (list it in notes).
* 0.2.2 maintenance (#270, #288) touches R/opal-object.R, opal-fit.R, opal-lifecycle.R, opal-cache.R: avoid.
* Fix commits after any review go to a tmp-* fork branch first and reach the PR branch only after an independent review (user rule).
