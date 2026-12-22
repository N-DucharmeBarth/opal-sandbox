Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §7 "room for new named forms"; invariant 9; CONFIG-SPEC §5.12, §7.2).

## Goal

One form registry (`.opal_forms`, `R/opal-forms.R`, added by #243 for setup's checks) as the single source of each functional form's facts, read by the verbs, setup, the data-driven defaults, the documentation and the stage 1b engine. Slot counts come from the registry, never a fixed six.

## Context

The same facts live today in `.opal_quantities`, `.opal_selectivity_forms`, `.opal_form_parameters` (`R/opal-verbs-form.R`), the data-driven defaults (#246), the adapter's form-to-code map (`.opal_legacy_sel_forms`) and CONFIG-SPEC §5.12/§7.2; #243 keeps them in step with a test and names moving them onto the registry "the first task of stage 1b". Proposal recorded at the end of milestone 1's wave 3 (form registry; selectivity not limited to six parameters, proposals 1-4).

## Scope

* Each entry: quantity, form name, parameter names and slot count (fixed, per grid, or set by option rows such as spline knots), option rows, default estimated slots, bounds and default values, engine function, the stage it runs from, the options it needs.
* `form()` and the other verbs, `opal_config()`'s defaults and `biology()` read the registry; the duplicate lists are removed.
* Per-version parameter vectors of any length: setup checks counts against the registry; the engine takes the vector as given (#{{E2}}, #{{E3}}).
* The reference documentation of forms is generated from, or tested against, the registry.

## Acceptance

* No list of forms or slot counts outside the registry (a test greps the package).
* Verbs, defaults and setup give identical tables and messages before and after on every bundled model and the test configurations.
* A form registered in a test (a toy two-slot selectivity, and a toy form whose slot count is set by option rows) is accepted by `form()`, defaults and setup without other code changes.

## Dependencies

#243, #245 and the milestone 1 cleanup PR merged (they edit `R/opal-verbs-form.R` and `R/config-defaults.R`). Not the specification: the registry does not depend on the engine, so this runs alongside #{{S0}}. Dates assume milestone 1 finishes by mid-January; the issue starts when its dependencies merge.

## Design note

§7 (new named forms without integer codes); invariant 9; principle 3 (messages name the form). The selectivity engine slots stay the 0.2.0 parameterisation in 1b (fishery-term selectivity is stage 5).
