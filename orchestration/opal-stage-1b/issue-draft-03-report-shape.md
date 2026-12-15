Decision for milestone "Stage 1b: new engine" (dev/DESIGN.md §5.7 outputs, §8.1 stages 2-3; §7 "return shapes and table layouts are a public interface").

## Question

What does the stage 1b engine report, so that the functions downstream of the report keep working until stages 2 and 3 replace them?

## Context

* About nine files outside the engine read the 0.2.0 report fields (`number_ysa`, `sel_fya`, `weight_fya`, harvest rates, ...): projections (`project_dynamics()`), plots, `opal_sensitivity()`, validation, `opal_catchability()`, the lifecycle and object code, natural mortality helpers.
* Stage 2 rebuilds projections on the new engine; stage 3 adds `get_*()` long outputs and rebuilds the plots on them.
* The new engine's state has no time dimension (D1, §5.1): history is built on request.

## Options

| Option | For | Against |
|---|---|---|
| 1. **Proposed:** for one-partition models the new engine also reports the 0.2.0 fields with their names and dimensions (built from the event records); stages 2-3 retire them | Every exported function works on new-engine objects in 1b, testable against 0.2.0 | Temporary code that stores a year-season history on the tape for the report |
| 2. Port each consumer to new outputs in 1b | No temporary layer | Pulls stage 2-3 work into the critical path of 1b |

With option 1, which projections run on the new engine in 1b is part of the question: proposed, `project_dynamics()` keeps working through the 0.2.0-shaped report and data, unchanged, until stage 2.

## Acceptance

* Answer recorded in the stage 1b specification (#{{S0}}) with the list of fields; this issue closes with it.

## Design note

§7 return shapes; principle 2 (P1 measures the history's tape cost); stage 3 replaces the layer.
