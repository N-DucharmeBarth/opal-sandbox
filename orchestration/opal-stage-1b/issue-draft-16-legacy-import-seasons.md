Part of milestone "Stage 1b: new engine" (CONFIG-SPEC §8.2, §9.6 `legacy_not_imported`; decision #{{B1}}).

## Goal

`opal_from_legacy()` imports every 0.2.0 model, so that removing the 0.2.0 engine (#{{N3}}) strands none: models with several seasons per year (`n_season > 1`) and fixed selectivity at age (`sel_fa_external`), which it refuses today.

## Scope

* Seasons within a year: calendar with `dt = 1 / n_season`, catch at the season starts (fraction `(s - 1) / n_season`, which CONFIG-SPEC §9.5 already lets the 0.2.0 engine and the new engine run), compositions and indices per season, biology as 0.2.0 evaluates it.
* `sel_fa_external`: `selectivity_at_age` rows (form `"fixed"`, age component); 3-D (by step) arrays as per-step versions, which the new engine runs (`stage_versions` lifted for this case only if #{{S0}} says so; otherwise a stage message naming stage 5).
* Remove the `legacy_not_imported` messages these cover; keep the prior-type one.

## Acceptance

* A two-season variant of Opakapaka (as in sandbox prototype P1) and a model with `sel_fa_external` import, run on the new engine and equal 0.2.1 (reference harness #{{N1}}).
* The sandbox NPO swordfish phase D models (four seasons) import and reproduce their stored objective (checked in opal-sandbox, linked here).

## Dependencies

#{{E4}} (to run the imported models), #{{N1}}.

## Design note

Invariant 5 (saved fits rebuilt, not reinterpreted); principle 3 (messages for what still cannot be imported).
