Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §7, spec §1; reservation review accepted by the project lead 2026-12-14).

## Goal

Make the format reservations that touch already-merged code (#239-#241, #244, #242) before configurations are saved in the wild, so that later stages add no format or key change. #243 adds the matching spec text and setup stage checks.

## Scope

* **Configuration format version (R1).** Setting `config_format` (int, global, value 1), written by `opal_config()` and `opal_from_legacy()`, read-only in `setting()`, accepted by `.opal_check_config()`. Spec §5.2: any new table, column or change of key meaning bumps it.
* **Movement keyed by name (R2).** `move()` writes `target` = the destination area's name and `index` = the age class (1 for a rate at every age); reordering `partitions` changes nothing. Form `matrix_at_age` reserved (stage 11b).
* **Versions within a step (R4).** `version_map$month` (int, NA = every event of the step), written NA by every writer; `.opal_version_lookup()` ignores NA.
* **Outputs (R8).** `outputs$target` (chr), `age_lower`, `age_upper` (dbl, years), NA by default.
* **Catchability unit (D5).** The stored `catchability` value is the uncentred q; the legacy adapter centres it for the 0.2.0 engine. Spec §5.12 no longer plans a unit change.

## Acceptance

* Default configurations unchanged apart from the new NA columns and the setting.
* The verbs-versus-direct-edit `identical()` tests pass; `move()` test with reordered areas.
* The adapter output is `identical()` to the original data list, parameter list and map for the four bundled models; golden Opakapaka unchanged.
* `config_structure` names the new columns.

## Dependencies

#242 (legacy preset and adapter); before #243.

## Design note

§6 invariant 4 (legacy preset unchanged) and 5 (no numerical change); §7 (any number of areas; table layouts are a public interface); spec §1 (references by name, never by position).
