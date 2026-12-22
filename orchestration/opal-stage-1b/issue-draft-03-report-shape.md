Decision for milestone "Stage 1b: new engine" (dev/DESIGN.md §5.1, §5.7 outputs, §8.1 stages 2-3; §7 "return shapes and table layouts are a public interface"; CONFIG-SPEC Appendix A "Time").

## Decision (project lead, 2026-12-15)

**Option 3**: port the downstream functions to the new engine in stage 1b, with no 0.2.0 view: projections (#{{N4}}), the `get_*()` long outputs and the plots rebuilt on them (#{{N5}}), and sensitivity, validation, catchability, MSY, residuals and compare (#{{N6}}). The output table shapes are specified in #{{S0}} with the partition columns, so stages 11a/11b add rows, not a breaking change (DESIGN §7). The options below are kept for the record.

## Question

When the stage 1a adapter stops feeding the engine, where do the functions downstream of a fit get the 0.2.0 data list and report they read, until stages 2 and 3 replace them?

## Context

* The consumers read both the 0.2.0 **data list** (`data$n_season`, `data$n_fishery`, ...: about 50 uses in `R/plots.R`, 22 in `R/projections.R`, more in validation and `opal_catchability()`) and the 0.2.0 **report** (`number_ysa`, `sel_fya`, `weight_fya`, harvest rates).
* Stage 2 rebuilds projections on the new engine; stage 3 adds `get_*()` long outputs and rebuilds the plots on them.
* The new engine's state has no time dimension (D1, DESIGN §5.1); App. A: history is rebuilt after the fit in plain R, on request.

## Options

| Option | For | Against |
|---|---|---|
| 1. **Proposed:** an internal **0.2.0 view** for one-partition models: the 0.2.0 data list built from the engine inputs (the adapter's builders, renamed and no longer on the engine's path), and the 0.2.0 report fields built by one plain-R replay of the state at the fitted (or given) parameters, off the tape. Deleted in stages 2-3 | Every exported function works on new-engine objects, testable against 0.2.0; the tape stays history-free (App. A) | Temporary code kept for a few months; plotting a fit costs one replay (sub-second on the bundled models) |
| 2. As 1, but the report fields come from a year-season history stored on the tape | No replay | Tape and build cost for every model (milestone 1 prototype: in-place history adds 7-38% build) |
| 3. Port each consumer to new outputs in 1b | No temporary layer | Pulls stage 2-3 work onto the critical path of 1b |

Projections (`project_dynamics()`) keep working through the view, unchanged, until stage 2.

## Acceptance

* Answer recorded in the stage 1b specification (#{{S0}}) with the list of data-list and report fields the view provides; this issue closes with it.

## Design note

§7 return shapes; App. A (history off the tape); principle 2 (sandbox prototype P1 measures the replay). Stages 2-3 retire the view.
