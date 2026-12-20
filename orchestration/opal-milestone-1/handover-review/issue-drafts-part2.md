# Issue texts from the handover review, part 2

Short texts for the gaps `report-part2.md` finds: four new issues (N1,
N1b, N2, N3) and comments that extend existing stage 1b issues. The user
posts them; issue numbers are upstream opal. Evidence is in the engine
report (`engine-study-plan.md`, sandbox branch
`claude/opal-engine-study-plan`), `report-part1.md` and `report-part2.md`.

---

## N1. Recruitment deviation map: per step, per year, fixed and tied deviations

Milestone "Stage 1b: new engine" (dev/DESIGN.md §5.4; brought forward from
stage 7; engine study item 14).

### Goal

The engine takes recruitment deviations as `rdev = M z`: M built by
`opal_setup()` from the configuration, a density on z, and the bias
adjustment computed from M.

### Scope

* M from tables that exist: `recruitment.deviations` (`"per_step"`: the
  identity; `"per_year"`: one column per model year; `"per_event"`), and
  the `recruitment_deviation` rows of `parameters` (`estimate = FALSE` at 0:
  a zero row; a `share` label: tied deviations, one column). No new column.
* `recruitment(deviations = "per_year")` runs (lifts that part of
  `stage_recruitment`).
* Bias adjustment per settlement event from the map,
  `sigma_R^2 diag(M M')`, 0 for a deviation fixed at 0; by estimation mode
  (b = 1 when z is a random effect or sampled; the ramp only for penalised
  fits). The initial-age deviations follow the same rule. This is where the
  reset to b = 1 lands, with contract v7 (decided 2026-12-20); 0.2.x gets
  the Methot-Taylor helper, the aligned `init_bias_adj_a` default and a
  warning only.
* A deviation is indexed by its spawning step, as in stage 1a and as SS3
  and MFCL do (decided 2026-12-20). CONFIG-SPEC (the sentence #347 adds) and
  the verb documentation say so (the recruits of the deviation at step s enter at
  step s + 1 under the legacy timing), and `years =` in the verbs (#347)
  addresses the spawning year.
* Contract v7: the estimated vector is z; lands before #309.

### Acceptance

* Identity map: objective and gradient identical to the engine without a
  map on every bundled model (golden unchanged).
* Per year on a quarterly model: equals a hand-built indicator matrix;
  `sigma_R` documented as an annual SD.
* A deviation fixed at 0 has b = 0; tied deviations share one estimate;
  each tested with verbs and with direct edits.
* A Laplace fit with `"per_year"` runs on `opal_baseline`; OSA and
  simulation work with the map (full-likelihood build).

### Dependencies

#298 (builds M), #300 (penalty and bias adjustment), #301 (fits). Before
#309.

### Design note

§5.4; invariant 3 (the map is data); §7 "recruitment deviations can be per
event or per year"; "the deviation term stays pluggable: deviations are
passed to a density". Smooth bases are later maps, behind the report's
gate. Under a later state-space mode the map is not used.

---

## N1b. Recruitment deviations at the ends of the series: find the window and treat it

Milestone "Stage 1b: new engine", after N1; first to move out if the date
slips.

### Problem

The first and last recruitment deviations are informed mainly by the
prior. On WCPO bigeye and IO yellowfin the data curvature of a deviation is
below 1 only at the ends: the last 6 and 7 quarters by a count rule
(cohorts seen by 20 or fewer composition observations at selectivity above
0.1). Estimating them freely costs nothing in a penalised fit, but they are
where Laplace fits lose identifiability and where MCMC repeats the prior.
Today a user fixes them by step number.

### Scope

* A setup diagnostic that lists, per deviation, how many composition
  observations see its cohort, and names the window by the rule (a setting
  for the count; default from the study).
* `recruitment(cfg, window = )`: `"estimate"` (default: nothing changes),
  `"fix"` (window deviations fixed at 0, b = 0) or `"tie"` (tied to the
  nearest deviation outside the window). It writes `estimate` and `share`
  on the deviation rows, so a direct edit gives the same table.
* After a fit, the identifiability diagnostic of #340 Part A reports the
  data curvature of each deviation.

### Acceptance

* The rule reproduces the study's windows on the two bundled models.
* `"fix"` and `"tie"` equal the direct edits; bias adjustment follows N1.
* The PR compares the three treatments as refits on IO yellowfin and WCPO
  bigeye (B0, terminal depletion, terminal recruitment): the study fitted
  only "last 8 at 0".

### Dependencies

N1.

### Design note

Principle 1 (the wrapper writes rows); principle 3 (a default from the
data, a message in the user's terms). Which treatment is the default is an
open question for DESIGN §11.

---

## N2. Simulation at the interface: `opal_simulate()` and the full-likelihood build

Milestone "Stage 1b: new engine" (the project lead's requirement of
2026-12-18: simulation and OSA for every model). Follows the bug fix for
`simulate()` with random deviations (milestone 1 draft 35).

### Problem

A model can be simulated only from the tape: `opal_rtmb(fit)$simulate()`
returns engine vectors, and a refit replaces `fit$data` through
`opal_update()`, the internal level, using three internal composition
fields. The helper that does it lives in the tests. In stage 1b the
observation records of #298 give each simulated value its data row.

### Scope

* The runtime builder takes a purpose, `"estimation"` or `"full"`; OSA and
  simulation always build `"full"` (#296's rule; the tape builder of #300).
* `opal_simulate(fit, n = 1, seed = , what = c("observations", "process"))`
  returns `opal_data` objects with the fit's keys and simulated values;
  with random deviations, `what = "process"` also draws the deviations.
* A way to rebuild a configuration on new data of the same shape (same
  fleets, times and bins), so a simulated data set is refitted without
  touching internals.
* A self-test helper built on the two (fit, simulate, refit, relative
  error of B0 and depletion), replacing the test-only helper.

### Acceptance

* For each bundled model, the simulated `opal_data` equal the tape's
  simulated vectors placed by observation record.
* Works for multinomial, Dirichlet and Dirichlet-multinomial compositions,
  with zero-cell skipping and lean forms switched on for estimation.
* A random-deviation model simulates and refits.
* #309's acceptance: OSA and simulation give the 0.2.1 results on the new
  engine.

### Dependencies

#300, #301; with #312 (OSA). Before #309.

### Design note

Proposed invariant 13 (`design-amendments.md` 3); invariant 8 (simulated
data are observations in calendar time).

---

## N3. The first age class can be age 0 (`min_age`)

Milestone "Stage 1b: new engine", before #298 builds age-indexed inputs.

### Problem

`min_age` is `dt` and read-only, so the first age class is one step old.
Annual SS3 models recruit at age 0: the stage 1a swordfish build labels
every age a year high and shifts the growth reference ages by hand; the EPO
bigeye replication needed a `growth_age_offset` row and a +0.25-year shift;
blue shark (Task 4) will meet it. The engine already runs it: the swordfish
legacy round trip keeps `min_age = 0` with an unchanged objective.

### Scope

* `opal_config(min_age = )`: 0 or `dt` (default `dt`, today's behaviour).
* Used for age labels in tables and outputs, for `biology()`'s
  interpolation of vectors at age, and for the conversion of `A1`, `A2`
  and other ages in years.
* CONFIG-SPEC 5.2 and 5.12 state the rule once; `opal_from_legacy()` keeps
  writing the source's value.

### Acceptance

* A configuration with `min_age = 0` and one with `min_age = dt` and every
  age shifted by hand give identical engine inputs.
* The swordfish B7 build of the handover review needs no shifted ages.
* Default unchanged: every existing configuration gives identical tables.

### Dependencies

None; before #298.

### Design note

Principle 3 (ages in fishery terms); `design-amendments.md` 11. No
`config_format` change while the default stays `dt`.

---

## Comments that extend existing issues

**#296 (ENGINE-SPEC).** Add from the engine study's phase 3 and the handover
review: (1) a removal is instantaneous or owns the interval to its
`fraction_end`; an owning removal applies that interval's natural
mortality, and the unfished numbers always take the survival step; (2) the
terminal state is an explicit record; (3) tape-lean outputs are the walk's
taping mode; (4) each observation has a row-local reference form, batched
forms being tested optimisations for deterministic states; (5) the working
state is one step with a slot for a per-step random effect; (6) constants
derived from the parameter map are recomputed when the map changes; (7)
the build purpose; (8) reference tests compare reported quantities; (9)
the object stores its configuration; (10) 0.2.0's seasons map to `dt = 1`
with one pulse per season at `(s - 1) / n_season`, not to `dt = 1 /
n_season`; (11) the numerical changes that land together under v7
(deviation map, bias adjustment by mode, #352, #302, #304).

**#298 (setup builds the engine inputs).** Also builds: the interval flag of
each removal; the deviation map M (identity here; N1 extends it); the cap's
per-fishery bound from the data (#351). Tests add the two-season Opakapaka
variant and the two configurations of the handover review (NPO swordfish
B7, SWPO albacore M3), which are default-preset models with mirrors,
age-based selectivity and an October year.

**#299 (engine core).** Add: the scalar cap on fishing mortality (#351),
exact when slack; the terminal record; acceptance on the two-season variant
(`dt = 1`, pulses at 0 and 0.5) beside the `dt = 1/4` test; an
interval-owning removal exercised by a test-only Baranov operator, with the
unfished trajectory compared; selectivity taken per event, so per-step
versions need no change to the loop.

**#300 (likelihoods).** Add: the plain forms first, as the reference; then
the lean multinomial, the zero-cell skip (engine draft 5: build it here,
not in the 0.2.0 engine) and the batched length-to-age conversion, each
equal to the plain form to 1e-10 on objective, gradient and reported
quantities; the purpose argument of the tape builder; one record per
composition sample, which lifts the stage 1a limit of one sample per fleet
and step (#347). The scope's "Dirichlet-multinomial (linear)" names the
form opal runs, which is the saturating one (concentration theta times the
predicted proportions; SS3 CompError 2): use the corrected name from the
milestone 1 cleanup.

**#301 (object workflow).** Add: the object stores its configuration
tables, and the identity hash includes them (#293 and #309 assume a stored
configuration, and #303's post-fit reporting guards on "the configuration
hash excluding `outputs`"; no issue builds either); `opal_estimates()` and
`opal_data_weights()` read it; `opal_update()` of data, parameters, map or
bounds on a configured object is an error naming the verbs. The purpose and
Hessian compression are per-build settings.

**#305 (cubic-spline selectivity).** Moves out of stage 1b (decided
2026-12-20), to the stage DESIGN §8.2 gives it (after the April release).
Its reason for being in 1b was to exercise slot counts set by option rows;
#297's acceptance already registers a toy form that does. Remove it from
the dependencies of #306 ("#301-#305"), and from #296's scope items 1
(stage messages lifted in 1b) and 8 (new settings): `stage_selectivity_form`
keeps naming stage 5 for splines.

**#307 (reference harness).** The comparison covers reported quantities:
spawning biomass, the unfished trajectory, both depletions, recruitment,
predicted catch and the ADREPORT values, not only objective, gradient and
estimates. A phase 3 bug moved dynamic depletion by up to 96% with every
objective test passing.

**#308 (seasonal import).** Decided 2026-12-20. Reword the mapping: `dt = 1` with catch pulses
and season-dated observations at `(s - 1) / n_season`, annual ageing and
recruitment, start-of-year biology. `dt = 1 / n_season` would turn a
four-season model with annual ages into a quarterly-age model. Setup lifts
`stage_catch_timing` and `stage_observation_timing` for equal-season
fractions, so verb-built seasonal models run too.

**#309 (remove the 0.2.0 engine).** Dependencies add N1, N2, #352 and the
bias-adjustment issue, so stored fits are regenerated once. Acceptance adds
OSA and simulation parity on the new engine.

**#312 (ports).** OSA builds the full likelihood (purpose); tables and plots
take fleet and index names and calendar time from the stored configuration
(#348 does this for stage 1a objects).

**#314 (Newton steps with random effects).** Take the marginal Hessian from
the Schur complement of the joint Hessian with the two-gradient correction
for variance parameters (#340 Part A, fast standard errors), with finite
differences as fallback and check. A finite-difference Hessian is about
twice the number of fixed effects in Laplace gradients per step: 106 on IO
yellowfin, at 14-36 s each.

**#351 (harvest-rate cap).** The full comment is in
`proposed-refreshes.md` (B). In short: the scalar cap on fishing mortality
is the form; milestone "Stage 1b: new engine"; built in #299 with the bound
from #298. The scale of the penalty for infeasible catch is settled inside
this issue (decided 2026-12-20), with an MCMC test as acceptance: a run
without optimiser bounds whose draws reach infeasible catch stays finite,
and its divergences and the share of infeasible draws are reported. No
number is fixed in advance. MCMC without optimiser bounds (engine draft 4)
is scheduled after this issue.

**#352 (composition floor).** Milestone "Stage 1b: new engine", after #300,
before #309. Proportion units under the default preset; the legacy preset
keeps 0.2.0's number units for the golden test. It changes the
normalisation step the zero-cell skip relies on: keep the test that
predicted compositions sum to one.
