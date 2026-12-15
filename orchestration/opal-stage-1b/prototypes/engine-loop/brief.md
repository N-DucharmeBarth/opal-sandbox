# P1 brief: event-walk engine prototype

Opal stage 1b planning, evidence for decision B1 (what `opal_setup()` hands
the stage-1b engine). Sandbox research only: no opal change, nothing pushed.

Question: can an event-walk engine (DESIGN.md §5.2-5.3, 5.8: a per-step event
list built in R, dispatched by operator type: inflow, survival, record,
transition) reproduce opal 0.2.0's `opal_model()` exactly on a bundled model,
and at what cost in tape size, gradient time and `MakeADFun` build time?
Secondary: per-observation-event composition likelihood records versus
batched (all compositions after the walk in one vectorised call).

Steps: `p1_events(data)` builds the event list in plain R from opal's legacy
data list; `p1_model(parameters, data)` keeps the state as `N[age, p]` (p = 1,
no time dimension) and walks the events, reusing opal's helpers. Equality of
objective and full gradient against `opal_model()` at the start values, a
perturbed point and the optimum; cost (fresh `Rscript` per case,
`OMP_NUM_THREADS=1`, >= 5 repeats): build time, tape size, `fn` and `gr`
time; per-event versus batched compositions. Optional second model with
several fleets (io_yft). Base: opal upstream `dev` 549945f.
