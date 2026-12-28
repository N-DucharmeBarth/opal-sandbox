# Does the new engine fit the design plan, and does it block a later stage?

opal `001a894f` (`dev` with #417 and part B1 of #301), checked 2026-12-28. Words used below:
**ran** = a prototype or probe in this folder ran it; **read** = seen in the code or the
documents; **think** = my judgement, not tested. Prototypes are in `prototypes/`, each with a
one-page README.

## 1. The answer

The engine fits the plan, and nothing in it blocks a later stage. The walk, the removal, the
likelihoods and the objective ran unchanged for two sexes, two areas with movement, events
inside a step, a projection one step at a time and continuous F (ran, five prototypes, every
check to rounding error). What is missing sits in two places only: the *builder* of the
engine's tables, which still names one biology and one selectivity curve per event (those of
the first partition), and the function that makes the *curves*, which returns vectors at age
where later stages need one column per partition. Neither is a rebuild. One of them is
cheaper to settle before the rest of #301 is written on top (section 2).

## 2. What should change now, before #301 goes on

Ranked. None changes a result of today's models.

| # | Change | Size | What it saves | If it waits |
|---|---|---|---|---|
| 1 | **Curves and records by partition, always.** `.opal_engine_curves()` returns every curve as `[age, partition]` (one column today) and keys and curves at length as lists by partition; events and records name a *set* of biology rows and of selectivity versions (one per partition) instead of one row. The composition function applies the curve at length inside the sum over partitions, as ENGINE-SPEC section 6 already writes it | 2 to 3 days with tests; `R/engine-curves.R:343-385`, `R/engine-inputs.R:211, 262`, `R/engine-likelihood.R:55-96`; prototype 01 has it working | Parts B2 to D of #301, and #310 to #312, write the report, the `get_*()` tables, plots, projections and reference points on what the engine returns. Written on vectors at age, each of them changes again at stage 11a | Stage 11a becomes a change in every function that reads a curve (I count the report, 10 or more `get_*()` tables, residuals, projections) instead of an addition in three |
| 2 | **Move the guard.** `.opal_engine_one_biology()` is called by the tape builder only (`R/engine-walk.R:355`). `.opal_engine()` and `.opal_engine_objective()` on inputs whose partitions differ return a number computed with the biology of partition 1 for all (ran: 887.5 for a two-sex model, no message). Call the guard in `.opal_engine()` | An hour | A silent wrong answer in any numeric pass that part B2 adds outside the tape builder | Safe only as long as every path goes through `opal_setup()`'s refusal |
| 3 | **Public tables carry `partition` from their first version.** `opal_report()` and the `get_*()` tables of #301 B2 and #311 get a partition column (or dimension) now, with one value. The #301 design already says "numbers (step, age, partition)" (read); make it a rule for every table at age or at length | No extra work if done while they are written | A breaking change of return shapes at 11a (DESIGN section 7, last group) | Every user script that reads those tables changes at 11a |
| 4 | **Settle the parameter names before estimates are reported by name (B3).** The engine reads `rdev_y`, `init_rdev_a`, `log_lf_tau`, `log_wf_tau` by name (`R/engine-walk.R:123, 142`; `R/engine-objective.R:171-180`; `R/engine-likelihood.R:314`); ENGINE-SPEC R33 renames `rdev_y` to `rdev_est` with #361 | Order of work only: #361 before B3, or B3 reports by the configuration's names and not the engine's | A rename of public output names after users have them | A second breaking change in the same release line |

If only one is done, do 1 together with 2. Items 3 and 4 are rules for work not yet written.

## 3. What can wait, but the author of each stage must know

* **Stage 2, #310 (projections).** `.opal_walk()` already starts from a state and returns one;
  a year past the end is rows in `events`, `removals`, `settlement` and one value in
  `deviation_map$r0` (ran, exact against a longer model). Do not write a second loop. Each
  call of the walk prepares tables for the whole model: 2 to 6 ms a step (ran); move that out
  when closed-loop simulation needs speed. A state handed in is matched by position.
* **Stage 5 (versions as a linear predictor, biology by event fraction).** `biology$fraction`
  exists and is always 0. Reading growth at age + fraction is six expressions in
  `R/engine-curves.R`, four of them names under which a curve is stored for reuse: a name
  without the fraction silently reuses the wrong curve (ran). The female-from-male offset of
  11a is the smallest case of the linear predictor and needs nothing in the engine (ran).
* **Stage 5/8.2 (selectivity at length and at age together).** A fleet has one component
  today: `.opal_engine_selectivity_at()` takes the one at length, or the one at age when that
  is "none" (read, `R/engine-inputs.R:211`). The product of both is a change in the curves
  function and in what removals and records name; do it with item 1 of section 2 or at
  stage 5, not later.
* **Stage 6 (pulses and observations at fractions).** Events at fractions, split catch and
  catch-weighted samples are already built (ran). A sample over several pulses sums catch at
  age and uses one key, that of its first pulse: wrong as soon as biology follows the
  fraction (ran). Fix when stage 5 lands.
* **Stage 7 (spawning inside the step, pools, delay).** The builder puts spawning and
  settlement at the end of the step whatever `timing` says, without a message at that level
  (ran). One stock-recruit curve: `which(versions$quantity == "stock_recruit")` assumes one
  version (read, `R/engine-walk.R:96`); `settlement$pool` is written and unused; the builder
  repeats one `recruitment` row (read, `R/engine-records.R:612`). The `spawning` table (which
  partitions spawn, with what share) is read by no function of the engine's inputs (ran).
* **Stage 9 (initial state).** `.opal_initial_state()` takes the biology of the first
  spawning event and one survivorship per partition (read). Fine until biology varies in the
  first cycle or partitions exchange fish (stage 11b).
* **Stage 10 (continuous F).** One function behind the existing interface and one line in
  the list of methods (ran). Three Newton steps gave the catch to 1e-14 at F near 0.05; each
  step costs about 640 tape operations per removal event; the whole tape was 3.4 times that
  of the harvest rate with three steps and 5.4 times with six, a gradient 1.5 to 2.2 times as
  slow (ran). The builder refuses an observation inside an owned interval: an index at
  mid-year needs the method to return numbers at given fractions of its interval. Decide that
  when the second method is added (stage 6), before three methods share the interface.
* **Stage 11a (sexes).** After item 1: W in the inputs, a rule for which rows of
  `compositions` form one joint sample, what `sex_ratio` means beside a sex partition
  (default 1 for one partition, so a split model has half the spawning output per recruit),
  and the `group` of likelihood rows (ENGINE-SPEC 13.2). Tape 1.37 times one partition (ran).
* **Stage 11b (areas).** One new event kind. The real work is the initial state: with
  movement the plus group needs a linear solve across areas; opal's present one is not an
  equilibrium (share by area off by up to 67% after 11 unfished years, ran). The cap per
  event cuts the catch of every area (ran: 92% lost in the other area); one removal event per
  area at the same time settles it in setup, with no change to the removal (ran). A fleet's
  area (`data$fleets$area`) is in no table of the engine. A configuration with `move()`
  builds inputs without any movement and without an error below `opal_setup()` (ran).

## 4. The table

Verdicts: *ready* = rows in tables; *addition* = new code beside the old; *change* = existing
functions or signatures change; *rebuild*; *cannot say*. "Breaks" covers stored objects
(contract v7), results of today's models and public return shapes; "nothing" means none of
the three. A v7 object stores its configuration and remakes the engine's tables from it when
the engine's signature differs (read, `R/opal-object-v7.R`), so a change in the layout of
the engine's tables does not by itself need a contract bump. I did not test that path.

### DESIGN section 7

| Item | Verdict | Evidence | Breaks | Now or later |
|---|---|---|---|---|
| No single sex, area, season or morph; state has a partition axis | **change**, small: 3 functions (curves, 2 lookups in the builder), 1 composition function in 2 places | State, walk, removal, cap, index: unchanged on 2 columns (ran, 01, 02). Events name the biology of partition 1 (`engine-inputs.R:262`), selectivity of partition 1 (`:211`); curves are vectors per biology row (`engine-curves.R:343`) | nothing (one column gives the same numbers: ran) | **Now**: section 2, item 1 |
| Any number of areas; movement by age, sex, season; at step end or at an event | **addition** (event kind, operator) plus **change** of the initial state | No `movement` branch in the walk (`engine-walk.R:227`); builder makes no event from the `movement` timing row (ran, 02). Operator is one matrix product on `[age, area]` (ran); by age it is one matrix per age (think) | nothing | Later (11b). Initial state: see below |
| Recruitment split across areas, varying in time | **ready** in the walk; **change** in the builder (1 function) | `settlement` has partition set and share per row and the walk reads them (ran, 02; opal's own tests). `.opal_engine_settlement()` repeats one `recruitment` row (`engine-records.R:612`) | nothing | Later |
| More than one spawning pool; natal origin | **change**: initial state, walk's settlement, stock-recruit lookup (3 places) | One stock-recruit version assumed (`engine-walk.R:96`); `settlement$pool` unused; ENGINE-SPEC 13.2 says so | nothing | Later (7). Natal origin is one more partition column (think) |
| dt is a setting | **ready** | Seasons and dt = 1/4 are in opal's tests (read); growth ages counted in steps (read, `engine-curves.R:188`). User forms with a yearly rate: open in ENGINE-SPEC 13.2 | nothing | - |
| Processes at any fraction of a step | events: **ready**; biology at the fraction: **change**, 6 expressions in 1 file + builder | 03 (ran). Spawning and settlement fixed at the step end in the builder (`engine-records.R:491`) | results of models that use fractions change by design (stage 5) | Later (5, 7) |
| Recruitment deviations per event or per year | **ready** (map) | `rdev = r0 + M z` with rows that may share a column (`engine-walk.R:137`); 04 used `r0` for projected years (ran). Blocks of z by pool: no column (ENGINE-SPEC 13.2) | nothing | Later |
| Nothing outside the catch calculation assumes a method | **ready**, one exception | Interface held for continuous F (ran, 05). `inputs$options$initial_f_pulses` and the initial F in `.opal_initial_state()` are harvest-rate arithmetic (`engine-walk.R:102-110`, read); the lost-catch report reads `harvest_rate` as a name only | nothing | Later (9, 10) |
| Catch need not be matched; F estimated directly | **change**: interface (catch becomes an output) and 1 rule | `removals$catch` is data; a catch on the tape must be above 0 (`engine-removal.R:15`, ENGINE-SPEC 13.2). F as parameters is a third method with a likelihood row for catch (think) | nothing | Later; say it when the interface is next touched (6) |
| Any varying quantity through versions plus a map | **ready** for fixed versions and blocks in the tables; the linear predictor itself is **addition** | `versions`, `version_index` by quantity, target, step, partition (ran, 01). Engine reads `parameters` only, so a map in front needs no engine change (ran, 01 offset) | nothing | Later (5) |
| Selectivity keeps a length and an age component | **change**: curves function and what removals/records name | One component per fleet (`engine-inputs.R:211`, "one component per fleet in stage 1b") | nothing | With item 1 or at 5 |
| New named forms, any number of parameters | **ready** (read) | Registry; values by `version_values` index; no fixed count seen. Two open points in ENGINE-SPEC 13.2 (scale by dt; one signature for all quantities) | nothing | Before users write forms (#384) |
| Deviation term pluggable; deviations of several processes addressable together | **change**, moderate: 2 functions | Density is a function call, not inline (good). But the vectors are found by fixed names `rdev_y`, `init_rdev_a` and both get one `sigma_r` (`engine-objective.R:171-180`); no table says "these deviations, that density". A joint density over processes needs that table | nothing | Later (5), but before a third deviation vector is added by name |
| Conditional age-at-length | **addition** | Needs numbers at age by length bin for an accumulator: the key times numbers before the sum over ages. Records and accumulators can carry it; one new density (think, not run) | data contract bump, planned | Later |
| Tag releases and recaptures | **cannot say** | Tags are extra partitions with their own inflow; the state allows it, the cost in columns is the question. A sketch with one release group would settle it | - | Later |
| Close-kin samples | **cannot say** | Needs numbers by cohort, sex and time kept from the walk and reproductive output per parent; `keep_history` returns numbers by step (read). A sketch would settle what else | - | Later |
| Environmental covariates | **addition** in front of the engine | A map on `parameters` (as the offset, ran 01) | nothing | Later |
| Generalised size compositions on their own bins | **ready** | Schemes per record with their own bins (read, `engine-records.R:175`); weight bins map through the length-weight curve of the first biology only (`:131`, ENGINE-SPEC 13.2) | nothing | Later (8) |
| Projection one step at a time from a supplied state | **ready**; a helper is an **addition** | 04 (ran): exact, inside and past the model's years | nothing | Later (#310) |
| Vulnerable biomass by fishery and index at observation time | index: **ready**; fishery: **addition** | `vulnerable` by index record; a removal does not return what it could take (`V` is local in `engine-removal.R:95`) | nothing; adds a value to the removal's return | When #311 writes the outputs |
| Likelihood a pure function of one parameter vector | **ready** | `.opal_engine_objective(parameters, inputs)`; no state between calls (read); gradients equal differences in all five prototypes (ran) | nothing | - |
| Return shapes and table layouts fit partitions | **cannot say** yet | The functions are not written (gate table, `R/opal-gate.R`). Walk history is `[age, partition, step]` (ran) | public shapes | **Now**: section 2, item 3 |
| Converters write tables | **ready** | Every prototype's model was written as tables; edits were to tables (ran) | nothing | - |

### DESIGN section 8.1, stages 2 to 11b

| Stage | Verdict | Evidence | Breaks | Now or later |
|---|---|---|---|---|
| 2 Projections | **addition** | 04 (ran). Future selectivity needs version rows for future steps (read) | nothing | Later; per-call cost of the walk when speed matters |
| 3 Outputs, summaries | **addition** | Not written yet; walk history has what the 0.2.0 report had (read, #301 design) | public shapes | Item 3 now |
| 4 Converters | **ready** on the engine's side | Tables only (read) | - | - |
| 5 Linear predictor; biology by fraction | **addition** in front of the engine; **change** of 6 expressions and 2 builder functions | 01 (offset), 03 (ran) | results of models with events off the step start | Later |
| 6 Pulses and observations at fractions | **ready** but for one **change** (sample over pulses of different biology) | 03 (ran) | nothing | Later, with 5 |
| 7 L, spawning in the step, survivorship output | **change**: builder (events), initial state, settlement (pool, delay) | Read; 13.2 lists the open rules | nothing | Later |
| 8 Catchability, growth, M through the helper | **addition**; `catchability_unit` fixed to "centred" (`engine-inputs.R:127`) until #302 | Read | nothing | Later |
| 9 Initial state over one cycle | **change** of `.opal_initial_state()` (1 function) | Read: first biology, one pulse | nothing under the legacy preset | Later |
| 10 Continuous F | **addition** (1 function, 1 line), and a **change** to the interface for observations inside an interval | 05 (ran) | nothing | Interface question at stage 6 |
| 11a Sexes | **change**, small, after item 1 an **addition** | 01 (ran) | public shapes unless item 3 | **Now**: items 1, 3 |
| 11b Areas and movement | **addition** (event) and **change** (initial state; builder: fleet area, removal event per area) | 02 (ran) | nothing | Later; the initial state first |

### DESIGN section 8.2, items that touch the engine, its inputs or the object

| Item | Verdict | Evidence | Now or later |
|---|---|---|---|
| Female selectivity as an offset from the male curve | **addition** in front of the engine | 01 (ran): no engine change | Later |
| Joint sex-by-length compositions | **change** in 1 function; data rule needed | 01 (ran): expected vector by sex, one density. Two rows with `sex` are two samples today | Later; the data rule with 11a |
| Initial-equilibrium catch as data | **change** of the initial state; catch on the tape above 0 | Read (13.2) | Later (9) |
| Weight compositions, sample-size adjustments | **ready** (read) | Schemes, `var_adjust` in records; not run | - |
| Extra SD on indices | **ready** (read) | `extra_sd` column in `index_records` | - |
| Conditional age-at-length | **addition** | See section 7 table | Later |
| Catch with a likelihood | **change** of the interface | See section 7 table | Later |
| Estimated F, effort | **change** (third method, catch as output) | Think | Later |
| Closed-loop projection step | **ready** | 04 (ran) | Later |
| Discards with retention | **change**: removal returns retained and discarded catch; samples of either | Think; the method's value has one catch per fleet | Later; name it when the interface is touched |
| Age compositions with ageing error | **addition** | A matrix on the accumulator before the density (think); `ageing_error` is a reserved quantity (ran, list of quantities) | Later |
| Composition likelihood options | **addition** | One function per density (read, R7) | Later |
| Initial population scaled apart from the stock-recruit curve | **change** of `.opal_initial_state()` | Read | Later (9) |
| Cubic-spline selectivity | **ready** (registry) | Read | Later |
| Analytic catchability | **addition** in the index term | Read (`engine-objective.R:38`) | Later (8) |
| Combined age and length selectivity | **change** | See section 7 table | With item 1 or stage 5 |
| User forms | **ready**, two open points (13.2) | Read | Before #384 |
| Tagging; close-kin | **cannot say** | See section 7 table | Later |
| Environmental linkage, DSEM on deviations | **change** (deviation table) | See "deviation term" above | Later |
| Uncertainty of reference points; MSY solver in the model | **cannot say** | Reference points are not written (#312). The walk run to equilibrium from a state is possible (04); a fixed-count solver on the tape as in 05 (think) | Later |
| A new year of data in an existing configuration | **ready** on the engine's side | Tables are rebuilt from the configuration (read) | - |
| Reference-point settings in the configuration | **addition** | Not engine | Later |
| Growth as mean length and SD at age | **ready** (a form) | Read | Later |
| Stock-recruit forms beyond Beverton-Holt | **ready** but the initial state asks the form for `R0`, `recruits()` and optional `B0, alpha, beta` (`engine-walk.R:96-99, 41`) | Read | Later |
| Recruitment by polynomials | **addition** in front of the engine (the deviation map's M) | Think | Later |

### Across items

* **Invariants (DESIGN 6).** Held where I could check: gradients finite and equal to
  differences (1); no branch on a parameter value seen, and the Newton solve of 05 uses a
  fixed count (2); mappings are tables (3); objective is the sum of its reported terms by
  construction (6, read); the catch method changed nothing else in the configuration (7, ran
  05). **Invariant 11 (one survivorship)** holds today, but reference points and projections
  are not written, and the area model needs a different survivorship (02): write it as one
  function of "what one step does" before #312 copies the present one. Invariant 4 (legacy
  preset) and 13 (simulation and residuals) I did not test.
* **Combinations.** Sexes and areas are both columns of the same state; nothing in 01 or 02
  depends on what a column means, so sexes x areas x seasons is the product of the tables
  (think; not run). Estimated movement ran with a gradient (02); with random effects it is a
  deviation vector the objective does not know by name (see "deviation term"). Continuous F
  with compositions and a cap ran (05). Projection from a supplied state with deviations ran
  (04); with future versions it needs rows.
* **Cost.** Tape operations against the same model with one partition or the harvest rate:
  two sexes 1.37, two areas 1.45, biology at three times in the step 1.21, at twelve 1.70,
  continuous F 3.4 (three Newton steps) to 5.4 (six) (all ran, on a model of 8 ages, 9 length
  bins, 2 fleets, 12 years). The share of the compositions grows with ages x bins, so on a
  real model these ratios will be nearer the number of partitions or times; I did not measure
  a large model, memory, or the sparsity of the Hessian.
* **Can an R-literate scientist add a process (R51)?** Yes for the two I added: movement was
  a one-line operator and one branch of the walk's `switch`; a catch method was one function
  with a documented list of arguments and values, and `.opal_check_removal()` told me what
  was wrong when I got it wrong. The walk (`R/engine-walk.R:187-300`) reads like the model.
  Harder to follow: the curves function with its stored-curve names, and the batched
  composition product.
* **More general than needed?** Little. Unused today: `settlement$pool`, `biology$fraction`,
  `options$initial_f_pulses`, the `fished` flag of survival events. Each is one column and
  each was used by a prototype, so I would keep them. The one thing I would simplify is the
  reuse of curves by text names (`.opal_once()`), which is fast but fails silently when a
  name leaves out something the curve depends on (03).

## 5. Decisions for the project lead

1. **Curves by partition now, or at stage 11a?** Now: 2 to 3 days, no change in results,
   a slightly larger tape object for one partition (a matrix of one column; I expect no
   measurable cost, not timed). At 11a: the same work plus every output function written
   until then. *Recommendation: now, before part B2.*
2. **What does `sex_ratio` mean when sex is a partition?** (a) Refuse it beside a sex
   partition; spawning comes from the `spawning` table. (b) Keep it as a multiplier. With (b)
   a user who splits a model by sex and leaves the default gets half the spawning output per
   recruit and twice R0 at the same B0 (ran). *Recommendation: (a).*
3. **The cap with areas.** (a) One removal event per area, written by setup: no engine
   change, the cap and the report act per area (ran). (b) A cap factor per area inside one
   event: changes the removal's interface and the penalty. Results are the same where the cap
   is idle. *Recommendation: (a); close the open question in ENGINE-SPEC 13.2 with it.*
4. **Observations inside an interval of continuous F.** (a) The method returns numbers at
   the fractions asked for (exact; a wider interface). (b) Setup splits the interval at the
   observation and shares the catch by time (two solves, a small error in F, twice the
   tape). (c) Keep refusing, observations at the ends only (biased index timing for
   mid-year surveys). *Recommendation: (a), decided when the second catch method is added.*
5. **Newton steps for continuous F.** Three gave 1e-14 at low F here; six cost 60% more
   tape. Accuracy at high F was not tested. *Recommendation: a setting, default to be fixed
   by a test at F near the cap on a real model (stage 10), and the catch error reported after
   each fit.*
6. **Initial state with movement.** Solve the equilibrium across areas (exact, a small
   linear solve per plus group; ran) or run the walk forward for many years (simple, slow,
   approximate). *Recommendation: the solve, written so that reference points use the same
   function (invariant 11).*

## 6. Where DESIGN or ENGINE-SPEC is wrong, silent, or disagrees with the code

* **Silent: which biology an event uses when partitions differ.** ENGINE-SPEC gives each
  event one `biology` row; the table `biology` has one row per set of partitions. Nothing
  says how an event names several rows. The code takes partition 1 (section 2, item 1).
* **Silent: W.** DESIGN 5.4 has the spawning mapping; the engine's inputs have no table for
  it (ran). ENGINE-SPEC should list it with the tables of stage 11a.
* **Code narrower than the comment.** `.opal_engine_one_biology()` says "the tape builder
  calls it; opal_setup() will". The engine itself does not, so the engine can return a wrong
  model (ran).
* **Code silent where setup speaks.** The builder accepts `move()` and a spawning fraction
  and drops them (ran). Only `opal_setup()`'s stage messages stop such a model. Fine while
  every path goes through setup; worth a line in ENGINE-SPEC that the builder is not safe
  alone.
* **ENGINE-SPEC R22 is true** (a walk starts from a state and returns one), and stronger
  than the document claims: a projection past the end needs no code (ran).
* **ENGINE-SPEC section 6, the curve at length "inside the sum over partitions":** the
  code multiplies after the sum, which the text allows for stage 1b. With fleets in one area
  or curves by sex it is wrong (ran, 01 and 02): mark it as a must for 11a.
* **ENGINE-SPEC 13.2, cap per area:** can be closed (decision 3).
* **ENGINE-SPEC 13.2, "splitting an owned interval":** the builder's refusal is the current
  answer; the document does not say that this rules out a mid-year index under continuous F.
* **DESIGN 8.1, stage 11b key test** ("one region reproduces single-region results") is not
  enough: a model with movement can pass it and still start from a state that is no
  equilibrium. Add: unfished numbers by area do not drift.
* **DESIGN 6, invariant 11** names one survivorship for four uses; two of the four are not
  written and the present function cannot serve coupled partitions. Say so in 5.6 or 11.
* **Unfished numbers are not constant in time** even with one area: the initial state is at
  R0 and the walk's recruits carry the bias adjustment (ran, 02). Not wrong, but DESIGN's
  "unfished trajectory" and both depletions should say which unfished they divide by.
* **Parameter names:** ENGINE-SPEC R33 has `rdev_est`; the code has `rdev_y` until #361
  (known to the document; listed because of the order with B3).

## 7. What I did not look at, or am unsure of

* Not read: `R/engine-predict.R` (one-step-ahead predictions), most of `R/opal-forms*.R`,
  `opal_setup()` beyond its stage messages, CONFIG-SPEC beyond the partition and timing
  tables, the last third of the #301 design note.
* Not run: the legacy preset against 0.2.0 (invariant 4), simulation and residuals with
  several partitions (invariant 13), the batched composition product with several keys, any
  model of realistic size, memory, Hessian sparsity, random effects, the path by which a
  stored v7 object remakes its engine tables.
* Unsure: the count of output functions that item 1 saves is from the gate table and the
  #301 note, not from code; the cost ratios will differ on large models; tagging and close-kin
  are "cannot say" without a sketch each.
* The prototypes replace functions of opal in memory and use made-up data. They show that
  a route exists and what it touches, not that it is the best route.
* The identity hash of a v7 object includes the engine's tables (read). If so, a change in
  their layout (item 1) changes the hash of every stored object even though the model is the
  same. I did not test what then happens on reading an older object; worth one test before
  item 1 is merged.
