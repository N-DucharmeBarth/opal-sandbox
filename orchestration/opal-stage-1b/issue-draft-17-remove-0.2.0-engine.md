Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §8.1 stage 4 brought forward, invariant 5; decision #{{B1}}).

## Goal

Remove the 0.2.0 engine (`opal_model()`, `do_dynamics()` and the 0.2.0 likelihood paths) and the stage 1a adapter, bump the scientific contract to `opal_model_contract_v7`, and rebuild v6 saved fits on reading.

## Scope

* `opal_obj(data, parameters, map)` (0.2.0 call form): converted through `opal_from_legacy()` to a configuration and built on the new engine, with a message (deprecated; removal later).
* `opal_read()` of a v6 fit: detected, rebuilt from its stored data list through `opal_from_legacy()`, refit or re-evaluated at the stored estimates, with a report of the differences (stage 4's key test: "saved v6 fits are detected and rebuilt, with changes reported"). `check_opal_contract()`-style errors for v5 and older stay.
* Contract v7 constant, NEWS, `CONTRIBUTING.md` numerical-change record.
* Regenerate the package's stored fits and data that hold 0.2.0 objects (bundled data, `data-raw/`, vignette caches).
* Remove `.opal_adapter()`, `opal_globals()` entries for the 0.2.0 engine, dead helpers.

## Acceptance

* Each bundled v6 stored fit reads, rebuilds and reports its differences (identical objective under the legacy preset, or the known CONFIG-SPEC §8.5 exceptions).
* No reference to `opal_model()` or the adapter in the package; R CMD check and pkgdown clean.
* Equality tests still pass through the reference harness (#{{N1}}).

## Dependencies

#{{E5}}, #{{N1}}, #{{N2}}, #{{N4}}, #{{N6}} (nothing may still need the 0.2.0 data list or report).

## Design note

Invariant 5 (detect and rebuild, never reinterpret); DESIGN §8.1 stage 4's contract and migration items, done here; stage 4 keeps the converters.
