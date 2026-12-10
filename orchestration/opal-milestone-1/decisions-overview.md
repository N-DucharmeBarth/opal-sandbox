# Milestone 1 decisions: fit with the design, and SS3 comparison (2026-12-10)

SS3 statements marked (verify) are from memory and to be checked against
the SS3 3.30 manual before they go into DESIGN.md.

## The frame

opal's design (§5): a state N over age and partitions; time as steps of
constant dt walked by a loop; within each step an event list at fractions;
four operator types; mappings and versions-plus-map built in R; data in
calendar time, everything else configuration (tables, verbs as wrappers).
SS3: N indexed by time (year x season), area, "morph" g (sex x growth
pattern x birth season x platoon, flattened) and age in years; seasons of
stated month lengths; continuous mortality within a season, catch at
mid-season (Pope) or continuous (hybrid F).

| Decision | opal (decided / proposed) | SS3 3.30 | opal 0.2.0 | Design fit |
|---|---|---|---|---|
| D1 partition axis | open; proposal flat `N[age, p]`; prototype running | flat morph axis g (sex, growth pattern, birth season, platoon) plus a separate area dimension: a hybrid | no partitions | §7 population structure; §5.1 |
| Time in the state | loop over steps; state has no time dimension; history stored on request (prototype measures) | natage(t, area, g, age) stored for all t | `number_ysa[year, season, age]` | §5.2, §5.8 |
| D2 v7 reservations | partitions only (sex, areas, morph, natal origin) | one data file format with slots for CAAL, tagging, generalised size, morph comps, env data | - | §7 data types left to later bumps; invariant 5 |
| D3.1 resolution | fractions of dt, month midpoints, exact | real-valued month in data; timing fraction within the season, exact | season starts only | §5.2, invariant 8 |
| D3.2 model year | `year_start_month`; year named by its end | none; users relabel (EPO bigeye uses SS3 years as quarters) | none (MFCL converter handles month_1) | invariant 8 |
| D3.3 season-only data | default equal seasons from January, with message | seasons defined by month durations (always stated) | seasons are indices | principle 3 |
| D3.4 coarser data | equal split across steps, message, editable | catch must be given by season (user splits) (verify) | user splits | principle 3, invariant 10 |
| D3.5 finer data | one pulse per fishery and step at catch-weighted month; monthly pulses optional | catch summed to one value per fleet and season | one value per season | §5.6 catch, §7 time |
| D3.6 compositions | snapshot sel x N at observation time, lengths then; catch-weighted default where several pulses or continuous F | fishery comps from the season's catch (Baranov average) with mid-season size; surveys at their timing | start-of-season numbers and lengths | §5.6 observations (refined) |
| D3.7 ties | pulses at one fraction simultaneous; records before catch | under continuous Z no ties; Pope: all fleets at mid-season together (verify) | all fleets simultaneous at season start; indices before catch | invariant 2, 7 |
| D4 Baranov | continuous-F prototype by April; full at stage 10 | F_method 1 Pope, 2 F parameters, 3/4 hybrid (most assessments, blue shark) | harvest rate at season start | invariant 7, §9 |

## Notes per decision

D1. SS3 is itself a hybrid: biological groups on one flat axis, area as its
own dimension (movement acts along it). A third prototype form (flat groups
x separate area) would test that layout.

Time. SS3 stores the full time history; opal's §5.2/§5.8 design carries
only the current state and reports history when asked. The prototype's
S0/S1/S2 variants measure what that buys.

D2. SS3's single data format with optional sections is the model for
opal_data()'s optional tables; deferring the data reservations means each
new table is a contract bump (rebuild of saved fits), accepted.

D3. Closest to SS3 3.30 (real months, exact fractions, timing within the
step). Differences: opal's dt is constant and ages are in steps (§9), while
SS3 ages are annual within seasonal years; opal adds defaults with
messages where SS3 requires input; opal's Pope pulses can sit at each
fishery's own time, SS3's at mid-season for all.

D3.6. Equal to SS3 when the catch method is continuous (catch-weighted
default) and the observation is mid-step; the snapshot default is the
natural rule for a single pulse, where the two coincide.

D4. SS3 hybrid is the industry default and the blue shark model uses it,
so the April comparison will run opal with Pope pulses (or the prototype)
against SS3 hybrid; the stage 6 key test (pulses track Baranov) measures
that gap.

## Computational implications (proposed further prototyping, not started)

| Decision | Implication | Covered? |
|---|---|---|
| D1 partition axis | operator cost per partition layout | partition-axis prototype (F, D, H) |
| Time not in state | history copies vs in-place array | partition-axis prototype (S0-S2) |
| D2 | schema only | none needed |
| D3.1 exact fractions + D3.5 catch-weighted month per year | one biology version (length-at-age, age-length key, weight, length selectivity at age) per distinct fraction; a catch-weighted month that differs each year makes distinct fractions grow with years x fisheries | **no: P2** |
| D3.4/D3.5 pulses (equal split, monthly option) | catch solves and M gaps scale with pulses per step; tape length grows with events | **no: P3** |
| D3.6 compositions | snapshot needs N and a key at the observation time; catch-weighted needs removals at age per pulse (memory) | P2/P3 |
| D3.7 ties | none (simultaneous pulses as today) | - |
| D4 continuous-F prototype | fixed Newton iterations per step, coupled across fleets | **no: P3** |

P2, biology versions by fraction: 1, 4, 12 distinct fractions per step,
and per-year catch-weighted fractions (hundreds of distinct values),
against snapping to a grid (1/24) or interpolating between grid points.
Decides whether exact fractions stay the default.

P3, catch: Pope with 1, 4, 12 pulses per fishery per step; continuous F
with k = 2-6 Newton steps; cost and agreement with exact Baranov
(the stage 6/10 key test in small). Informs the monthly-pulse option and
the D4 prototype.

Both would extend the partition-axis prototype's engine, in one worker
after its report (cheaper than a cold start).

## Movement and the atomic matrix product (discussion 2026-12-10)

Prototype movement (flat F): per sex, `N[, sex_cols] %*% Mov[[s]]`
(age x area times area x area), taped as scalar operations.
"Index sets" = the partition columns of one sex, built in R. A single
dense P x P matrix (block-diagonal over sexes, zeros elsewhere) would tape
P^2 instead of nsex x narea^2 entries per age (2x at 2 sexes; more with
morphs). Age-varying movement (§7) is not one matrix product at all.

opal's `.opal_matmul()` (`R/utils.R`, #172) tapes a product as one atomic
node: tape 0.28-0.39 of scalar on the composition products. For movement:
helps tape size per sex product, removes the cost of structural zeros
(dense block-diagonal becomes cheap in tape terms), but products are small
(41 x 4 times 4 x 4) and called per step and sex, so call overhead may
dominate; does not apply to age-varying movement. Bigger expected gains:
age-length-key products per biology version (P2) and catch-weighted
compositions. Proposed: measure in P2/P3 (movement scalar vs atomic per
sex vs atomic dense; age-varying movement; ALK products atomic vs scalar).

## History on request and uncertainty (discussion 2026-12-10)

* Point estimates: history rebuilt after the fit in plain R (S0) is exact.
* Draws (MCMC via opal_mcmc(), or multivariate-normal draws from the
  Hessian): rebuild history per draw in plain R; full uncertainty for any
  derived quantity. Cost per draw ~ one plain-R pass (0.05-0.44 s in the
  prototype).
* Delta method (sdreport): needs the quantity on the tape and ADREPORTed.
  0.2.0 ADREPORTs spawning biomass, unfished SSB and both depletions
  (`R/dynamics.R:329-332`); number_ysa is REPORT only (no SE today).
  New engine: Record events accumulate the chosen derived series (by
  partition, aggregated over age) during the walk and ADREPORT them; the
  full N[step, age, p] stays off the tape. A configuration list of
  ADREPORTed quantities (default: today's four plus recruitment, by
  partition where partitions exist). sdreport cost grows with the number
  of ADREPORTed values.
* Proposed for the timing-catch prototype or the 1a specification:
  measure sdreport cost with by-partition series ADREPORTed.

## Baranov and MCMC (user note 2026-12-10)

Continuous F solved iteratively may not behave well under MCMC, so the
other catch methods stay (harvest rate, Pope pulses; later catch with error
and estimated F, §5.6). Reasons: a fixed Newton count can fail to converge
at the extreme parameter values NUTS visits in warm-up (catch then not
matched, surface less smooth, possible non-finite values); the gradient of
a truncated iteration is not the implicit-function gradient; cost per
gradient. Mitigations to keep in view: bounded/capped F (as posfun now),
convergence check reported after the fit, F as parameters with a catch
likelihood (SS3 F_method 2), which suits MCMC. Possible test: a short NUTS
run (shark-like) with Baranov k = 3 versus Pope, counting divergences and
Newton residuals at the visited points.
