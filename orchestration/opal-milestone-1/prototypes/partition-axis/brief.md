# Prototype: partition axis, flat versus separate dimensions (evidence for D1)

Sandbox-only research; no opal PR. Worker: `Worker: opal milestone 1; partition-axis prototype` (large model).

## Question

In the stage 1b engine (dev/DESIGN.md §5), should N be `N[age, p]`
(one flat partition axis over the rows of a partition table) or
`N[age, sex, area]` (one array dimension per partition)? And what does
either cost against an age-only engine for a one-partition model?

## Build (RTMB, standalone R scripts, no opal package changes)

A minimal event-walk engine (§5.2-5.4), the same model in three forms:

* A: age only, `N[age]` (today's shape without year/season dims; the baseline);
* F: flat axis, `N[age, p]`, partition table (sex, area) built in R;
* D: separate dimensions, `N[age, sex, area]`;
* H: SS3's layout, `N[age, g, area]` (biological groups flat, area separate). Added 2026-12-10; the user's preference is F and H is adopted only for a clear computational benefit.

Time is the loop over steps, not a dimension of the state; history is
stored as `[step, age, ...]` and reported only when asked (§5.8).

Processes, each step: settlement (L: recruits split across partitions by
sex ratio and area share), M over gaps between events, Pope catch pulses
at a fraction per fleet (catch solved with a fixed iteration count),
spawning output from mature females (W), movement between areas (a
matrix per sex, applied at an event), ageing with plus group, one index
and one length composition per fleet (age-length key, summed over
partitions; sex-by-length for one fleet). Sex-specific growth and M;
female selectivity as an offset from the male curve. Fixed tape
structure: no parameter-dependent branching (§6 invariants 1-2).

## Second question: time in the state, and stored history (user request 2026-12-10)

How does performance change when time is not a dimension of the
population state? For the F form (and A with one partition), compare:

* S0: state only. `N[age, p]` carried from step to step; observations and
  spawning recorded as events happen; no history kept.
* S1: state plus stored history. As S0, and each step's N copied into a
  history array `[step, age, p]` (what reporting would need).
* S2: time in the state, as today (`number_ysa`). One array
  `N[step, age, p]` read and written in place.

Same equality checks (S0, S1 and S2 give identical objective and
gradient) and the same timings (build, fn, gr, tape size and memory).
Also report the cost of S1 versus S0 if the history is only built on
request after the fit (e.g. from `obj$report()`), since §5.8 says large
arrays are reported only when asked.

## Configurations

| Name | Ages | Steps | Fleets | Partitions |
|---|---|---|---|---|
| shark-like | 31 annual | 50 | 6 | 1, 2 (sex) |
| tuna-like | 41 quarterly | 280 | 15 | 1, 2 (sex), 4 (sex x 2 areas), 8 (sex x 4 areas) |

A runs only with 1 partition.

## Checks and measurements

* Equality: F and D give identical objective and gradient (to 1e-12
  relative) on every configuration; F/D with 1 partition equal A.
* Timing (median of repeated runs, same machine, one process at a time):
  `MakeADFun` build, `obj$fn`, `obj$gr`; tape size / memory if available;
  use the approach in opal's `tests/testthat/helper-performance.R`.
* Overhead of the axis: F and D with 1 partition versus A.
* Readability: lines of code per operator in F and D; a short side-by-side
  of the movement and spawning code.
* Extensibility: what adding a third partition dimension (growth morph)
  needs in F versus D (describe; implement only if cheap).

## Deliverables (push to the orchestrator's sandbox branch)

`orchestration/opal-milestone-1/prototypes/partition-axis/`: the R scripts,
`results.csv`, `report.md` (setup, equality checks, timing table, overhead,
readability, recommendation with caveats, ~1-2 pages). One message to the
orchestrator when done or blocked. Install R in the background first
(CLAUDE.md); work autonomously, all approvals through the orchestrator.
