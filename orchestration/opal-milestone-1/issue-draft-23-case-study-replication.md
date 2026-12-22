Replicate the sandbox case studies through the new interface (closes the milestone)

Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §8.1 stage 1a; invariants 4 and 5). The milestone closes only when this passes.

## Goal

Show that the stage 1a interface reproduces every opal model built so far, not only the bundled examples. The models are the case studies in the opal-sandbox repository, fitted with opal 0.2.x. Each one must replicate its previous runs when rebuilt through:

* `opal_from_legacy()` and the legacy preset, from each stored fit's data, parameters and map;
* where practical, a configuration written from the observations with `opal_data()`, `opal_config()`, the verbs and table edits, as #248's part 2 does for IO yellowfin;
* `opal_setup()` and `opal_obj(setup)`, then a fit.

## Scope

Case studies (sandbox `case-studies/`), one per worker:

* `io-yft`: SS3 conversion; fits C2 and the age-based fits;
* `epo-bet`: quarterly; cessation growth; second composition bin scheme;
* `npo-swo`: four seasons; selectivity blocks as fleets; the phase D models;
* `swpo-alb`: MFCL conversion, two regions;
* the simulation studies that fit opal models (`simulations/`).

For each stored fit:

1. The legacy round trip gives identical inputs (`identical()` data, parameters and map) and an identical objective and gradient at the stored estimates.
2. The refit through `opal_setup()` reproduces:
   * the objective, max gradient and estimates;
   * the derived series (spawning biomass, depletion, recruitment, F);
   * the check status;
   either identically, or within a stated tolerance with the reason (e.g. the #279 start-check change, or the #288 status wording).
3. Where a verb-built configuration is practical, its objective at the stored estimates matches the legacy one.
4. Anything the interface cannot express yet is listed with the stage that adds it (invariant 12), not worked around.

## Out of scope

Changing the case studies' models or conclusions. Any opal bug found gets its own issue and fix PR before this closes.

## Acceptance

* A replication report per case study in the sandbox, with tables of the comparisons and scripts that rerun them.
* Every stored fit replicates as above, or has an accepted, documented reason.
* The milestone's closing devlog entry summarises the result.
