# #316 setup hardening: notes

Branch `316-setup-hardening` (worktree `/home/user/opal-316`) on `dev` ca85ff29. Not pushed.

## Design

* `.opal_config_check()`, `.opal_check_structure()`, `.opal_check_keys()`, `.opal_composition_mapping()` and their helpers take `problem(id, text)`, default `.opal_abort`: other callers stop at the first problem as before. Setup passes its collector.
* Skipped when something is broken: lookups after duplicated partitions rows or an NA `timing$process` (the missing-timing check);  "missing" next to an unknown name; the calendar on wrong settings; share sums over duplicated or misnamed rows; version lookups for a quantity with a broken map row, and all of them with an unknown quantity or group. Independent missing versions can so appear only on the next run.
* A renamed spawning pool gives three problems, one for each row (recruitment, timing, version map) that names it; nothing about what the new name lacks.
* Also removed follow-ons that existed before: a target on a setting (2 -> 1); one NA or wrong `tails`, `add_to_comp` or `distribution` also reported "differ between fleets"; a row with index NA also reported a missing element.
* `merge-tree` with `origin/tmp-300-dev`: clean. The CONFIG-SPEC note on index terms sits below the table so as not to touch the rows #300 edits.

## New or moved refusals (index terms)

| Case | Before | Now |
| --- | --- | --- |
| built model, one index without `index_extra_sd`, `index_hyperstability` or `index_creep` (others have it) | refused in phase "inputs" by the adapter, first one only: "Parameter 'x' (target 'index_2', element 1) is missing from the parameters table." | refused in phase "counts", every term and index: "Parameter 'x' has no row for index 'index_2'; ..." |
| new-engine-only model, same, index in use | setup passed; engine inputs had NA as the row's position; `opal_obj()` refused the model (not buildable) | setup refuses |
| new-engine-only model, index `use = FALSE` | setup passed | unchanged (review point 5) |

No configuration that builds today is newly refused.

## Point 2: every row dropped (measured on ca85ff29; unchanged)

| Parameter | What the model does | Example |
| --- | --- | --- |
| `length_comp_theta` | theta held at 1, not estimated, no message about it | default preset, `io_yft_obs` (Dirichlet-multinomial): 308 -> 292 free parameters, objective 18218.64 -> 18192.85; one row dropped: 307, 18217.03. Legacy opakapaka, Dirichlet-multinomial with theta 20: 67654.19 -> 68871.60. Multinomial: only the prior's constant changes |
| `initial_f` | unfished equilibrium | opakapaka (fleet_1 initial F 0.0119): 67665.47 -> 67724.21 |
| `index_creep` | no creep | opakapaka with creep 0.02: 68481.73 -> 67665.47. The default 0 gives no change |
| `initial_deviation` | no initial-age deviations | opakapaka: 127 -> 83 free parameters, 67665.47 -> 67670.79 |

Theta is the one where the model uses a value the user did not write. One dropped row is refused for `index_creep` and `initial_deviation`, and for `initial_f` of a fleet with catch; for `length_comp_theta` it is filled with 1.

## Open

* The rule for unused data covers the dispersions only, as before: an estimated `index_extra_sd` of an index left out with `use = FALSE` is still estimated (only its prior holds it).
* [x] R CMD check passed at 66853854 (2 notes that `dev` has or that come from the checkout); it is run again after the review fixes.
* An unknown `timing$process` (e.g. "zz") is still not named: an extra such row is accepted on `dev` and here, so refusing it would refuse a configuration that runs today.
* Invalid text in fleet, index or pool names was not examined beyond the group and partition names of review point 10.

## Review fixes (points 1-10)

* 1-4: fixed, with tests. The same search found `spawning$group` and `partition_groups$group` both "" reaching the safety net (share sum of the group ""); fixed.
* 6: 8 of the reviewer-type mutations that survived are now killed. The ninth, no `broken` for a wrong step, changed nothing: a lookup stops at the same step with the same text, which is listed once. The line is removed.
* 8: each missing grid setting is its own problem. 9: `moved` removed; `stale_steps` recomputes the calendar.
* 10: `origin` NA now passes setup (`.opal_spawning_is_biomass()`); unreadable names are `setup_partition_group` (the engine sorts them by method "radix").

## Tests

Every test file, one per process, two at a time, after the last commit: 167 files, 44945 checks, 0 failed, 0 errors, 32 skipped. The new tests of the refused and collected cases in `test-opal-setup.R` fail on `dev`. The fuzz test has 0 known failures and 709 checks, about 100 s (94 s on `dev`).
