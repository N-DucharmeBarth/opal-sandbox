Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §8.1, stage 1a).

## Goal

A written specification of the stage 1a interface, agreed before code, so the 1a pull requests implement one design: `dev/CONFIG-SPEC.md` (docs only, into `dev`).

## Scope

* **`opal_data()` tables** (§5.7): catch, indices, compositions (length and weight, including generalised size compositions on their own bins, i.e. today's second composition bin scheme), fleets; reserved tables per #{{D2}}. Columns, types, keys, allowed NA, units.
* **Calendar and configuration tables** (§5.7): calendar, timing, versions, version_map, recruitment, spawning, likelihood, parameters. Columns, keys and defaults; the partition-group column per #{{D1}}; calendar and timing conventions per #{{D3}}.
* **Function signatures**: `opal_data()`, `opal_config(data, dt, catch_method, preset, ...)`, `opal_setup(cfg)`, `opal_from_legacy(data, calendar)`, the verbs (`timing()`, `recruitment()`, `vary()` with `blocks()`/`seasons()`/`devs()`/`mirror()`/`partitions()`, `process_error()`, `initial_state()`, `partition()`, `move()`, `spawning()`, `weights()`, `priors()`), and which table rows each verb writes.
* **Adapter mapping**: for every field of today's data list, parameter list and map (all bundled models: `opal_baseline`, `opakapaka`, `wcpo_bet`, `io_yft`), the table and column it comes from.
* **String option names** for every existing integer code (`sel_type_f`, `sel_basis_f`, `removal_switch_f`, `cpue_switch`, `lf_switch`, `growth_model`, `growth_sd_model`, and any others found).
* **Setup-message catalogue**: id, condition, message text in the user's terms; includes "not available on this engine until stage N" for options 1a accepts but today's engine cannot run.

* **Decisions to carry into the schemas** (decision issues and `dev/DESIGN.md` once updated): partition table and partition-group columns (#{{D1}}); exact fractions with the interpolated-biology switch (monthly grid at month midpoints plus step start and end, switch when exact versions exceed 12·dt + 2; grid spacing and the switch user-settable); catch intervals in the `timing` table (one per fishery and step by default; monthly pulses under Pope, piecewise-constant F under continuous F); composition form per fishery (snapshot or catch-weighted) and its length option (observation time, or each pulse's time) (#{{D3}}); `catch_method` default for the new engine `"continuous"` with Newton steps as a setting (#{{D4}}); a configuration entry for ADREPORTed quantities (default: opal 0.2.0's spawning biomass, unfished spawning biomass, static and dynamic depletion; per-partition recruitment and numbers opt-in).
* **Engine notes for stage 1b** (an appendix, not 1a code): atomic age-length-key and Newton-Jacobian products; movement per group as atomic products, scalar sums for age-varying movement; state without a time dimension, history built on request.

## Acceptance

* `dev/CONFIG-SPEC.md` merged into `dev`; every adapter-mapped field accounted for; reviewed against §2 (principles 1 and 3), §6 and §7.

## Dependencies

#{{D1}}, #{{D2}}, #{{D3}} (a draft can start from the design document's proposals and be updated when they close).

## Design note

The contract every later 1a issue is checked against. Principle 1: every wrapper documented with the rows it writes. Invariant 9: string names only.
