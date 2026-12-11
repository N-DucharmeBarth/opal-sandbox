# Prototype 2: event fractions, catch pulses, movement and atomic products

Sandbox-only research (evidence for D3 and D4; no opal PR). Worker:
`Worker: opal milestone 1; timing and catch prototype` (large model).
Start from the partition-axis prototype (`../partition-axis/`: `engine.R`,
`timing-one.R`, `run-timings.sh`, `report.md`), flat form F, state-only S0.
Reuse its configurations (shark-like 31 annual ages, 50 steps, 6 fleets;
tuna-like 41 quarterly ages, 280 steps, 15 fleets) and its timing method.

Decisions this informs (`../../issue-draft-03-calendar-defaults.md`,
`../../decisions-overview.md`): exact event fractions (D3 point 1), one
catch pulse per fishery and step at the catch-weighted month with monthly
pulses optional (point 5), composition rule (point 6), continuous-F
prototype by April (D4).

## Part M: movement (tuna-like, 2 sexes x 2 and 4 areas)

1. scalar per sex (as now: `N[, sex_cols] %*% Mov[[s]]`);
2. atomic per sex (opal's `.opal_matmul()`, `R/utils.R` in opal; copy it);
3. atomic dense: one P x P block-diagonal matrix, `.opal_matmul(N, M_big)`;
4. age-varying movement (one area x area matrix per age and sex), in its
   cheapest correct form (scalar sums, and atomic if a formulation exists).

## Part K: age-length-key products

Numbers at age to length (compositions, length selectivity at age):
scalar `%*%` versus `.opal_matmul()`, at 1, 4 and 12 distinct event
fractions per step (one biology version per fraction).

## Part P2: biology versions by fraction

* Distinct fractions per step: 1, 4, 12.
* Catch-weighted catch months that vary by year and fishery (draw them,
  e.g. jittered around each fishery's season), so distinct fractions grow
  with years x fisheries (hundreds).
* Alternatives: exact fractions; snapping to a grid of 1/24 year; linear
  interpolation of the age-length key between grid points.
* Report cost (build, fn, gr, tape, memory) and, for the grid and
  interpolation, the error in predicted compositions and objective versus
  exact.
* Each case with scalar and atomic K products.

## Part P3: catch

* Pope: 1, 4, 12 pulses per fishery per step (equal split of the step's
  catch), cost and agreement with exact Baranov catch (the stage 6 key
  test in small: does the Pope solution approach Baranov as pulses grow?).
* Continuous F (Baranov), solved to the observed catch with a fixed
  number of Newton steps k = 2, 3, 4, 6, coupled across fleets in a step,
  as SS3's hybrid method; cost, and catch error after k steps (max
  relative), against a converged solution.
* Compositions under each method: snapshot at observation time versus
  catch-weighted over several pulses / under Baranov (D3 point 6); cost.

## Part U: sdreport cost (added by the orchestrator at the user's request)

On the tuna-like configuration (flat F, state-only S0, P = 1, 2, 4, 8) time
`RTMB::sdreport()` (after fixing parameters at the start values or a short
fit; same Hessian for all cases) with these ADREPORT sets: (a) today's opal
set: spawning biomass, unfished SSB, static and dynamic depletion by step;
(b) (a) plus recruitment by partition; (c) (b) plus numbers by partition
summed over age, by step; (d) full N[step, age, p] (as a stress case; stop
it if it exceeds ~10 min and report that). Report sdreport time, number of
ADREPORTed values, and peak memory; check that SEs in (a) are identical
across (a)-(c). Also time rebuilding the full history in plain R for 100
multivariate-normal draws from the same Hessian. Include part U in
report.md and in the final message.

## Checks

Equality where forms should agree (scalar vs atomic objective and gradient
to 1e-10 relative; snapping with an on-grid fraction equals exact). All
fixed tape structure (no parameter-dependent branching, fixed iteration
counts).

## Deliverables

In `orchestration/opal-milestone-1/prototypes/timing-catch/`: scripts,
`results.csv`, `report.md` (setup, checks, tables per part, conclusions
for each decision: keep exact fractions or grid default; atomic products
where; movement form; Pope pulses vs Baranov accuracy; Newton steps needed;
1-2 pages plus tables). Push to branch
`claude/opal-milestone-1-timing-prototype`. One message to the orchestrator
when done or blocked.
