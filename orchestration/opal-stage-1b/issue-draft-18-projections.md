Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §8.1 stage 2, §7 interfaces; decision #{{B3}}).

## Goal

Projections on the new engine at 0.2.0's scope: `project_dynamics()`, `project_selectivity()`, `project_rec_devs()` and `opal_project()` run on new-engine objects with results equal to 0.2.0's.

## Scope

* Projection steps run the engine's event loop (no separate R reimplementation of the dynamics), from the final state of the fit, with future catch or F, recruitment and selectivity as 0.2.0 takes them.
* MCMC draws and parameter draws as 0.2.0 does.
* The interface leaves room for stage 2 (future catch, recruitment and selectivity in calendar terms) and the closed-loop step interface (§7: advance one step or year from a supplied state with draws fixed across calls): no shapes that block them.

## Acceptance

* For each bundled model, projections from a new-engine fit equal those of the 0.2.0 fit (reference harness #{{N1}}) for deterministic and MCMC-draw projections.
* No call to the 0.2.0 engine or data list.

## Dependencies

#{{E5}}, #{{N1}}.

## Design note

§7 interfaces (step-wise projection for MSE); invariant 11 (one survivorship calculation for projections and equilibria). Stage 2 adds calendar-term inputs on top.
