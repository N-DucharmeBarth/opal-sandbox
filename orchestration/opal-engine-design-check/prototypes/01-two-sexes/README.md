# Prototype 01: two sexes on the new engine

**A sketch, not code for opal.** For the author of stage 11a (sex partition; DESIGN 8.1, 8.2:
selectivity of one sex as an offset from the other, joint sex-by-length compositions). opal
`001a894f` (`dev` with #417 and part B1 of #301). Run: `Rscript --no-init-file run.R`, 15 s.

## Question

How much of the new engine has to change for a model with growth and natural mortality by
sex, spawning output from females, a female selectivity given as an offset from the male
one, and length compositions by sex in one sample?

## What it shows

Little, and none of it in the walk. The configuration is written with opal's verbs, the
inputs are made by opal's builder, and the initial state, the walk, the removal with its cap,
the index and the composition densities run **unchanged** on two columns of numbers.
Two functions of the engine change, setup adds two small tables, and one input is missing.

| Layer | State at 001a894f |
|---|---|
| Verbs and tables | **Ready.** `partition(cfg, sex = )` and `vary(cfg, quantity, by = by_partitions())` write partitions, groups, versions and parameter rows for growth, natural mortality and a fleet's selectivity. Only `cfg$spawning$group <- "female"` was a direct edit |
| Inputs (`.opal_engine_inputs()`) | **Half.** `partitions`, `partition_sets`, `version_index` (by partition) and `biology` (one row per set of partitions) are right. But events and records name *one* biology row and *one* selectivity version, those of partition 1, and the `spawning` table (W) is not in the inputs at all |
| Curves | **Change:** every curve becomes `[age, partition]` (patch 1) |
| Walk, initial state, removal, cap, index | **Unchanged** (they already take a curve as a vector or as `[age, partition]`) |
| Composition prediction | **Change** in two places of one function (patch 2) |
| Densities, objective, records, schemes | **Unchanged** |

## What of opal it uses unchanged

`opal_data()`, `biology()`, `opal_config()`, `partition()`, `vary()`, `by_partitions()`,
`.opal_engine_inputs()`, `.opal_engine()`, `.opal_initial_state()`, `.opal_walk()`,
`.opal_harvest_rate_removal()`, `.opal_engine_objective()` and everything they call except
the two functions below.

## What it had to copy or change

1. **Two tables that setup would add** (`add_sets()` in `run.R`): `biology_sets` and
   `selectivity_sets`, one row per distinct combination, one column per partition, each cell
   a row of `biology` or a selectivity version. `events$biology`,
   `composition_records$biology`, and `selectivity` of `removals`, `index_records`,
   `accumulators` and `initial_removals` then name a set. In opal:
   `.opal_engine_biology_at()` (`R/engine-inputs.R:262`, "that of partition 1") and
   `.opal_engine_selectivity_at()` (`R/engine-inputs.R:211`, no partition argument, so it reads
   partition 1 by the default of `.opal_engine_version_at()`, line 194).
2. **The spawning shares** (W): `cfg$spawning` (group, pool, share) is read by no function of
   the engine's inputs; `settlement$pool` is the only trace (`R/engine-records.R:623`). The
   prototype adds `inputs$spawning_share`, one value per partition.
3. **Patch 1, `.opal_engine_curves()`** (`R/engine-curves.R:343-385`): opal's function is
   called as it is, once for every pair of a biology row and a selectivity version that any
   partition uses, and its vectors are put side by side as `[age, partition]`; the keys and the
   curves at length (R58) become lists by partition. In opal this is the last third of the
   function and `.opal_engine_selectivity_pairs()` (`:321`).
4. **Patch 2, `.opal_composition_binned()`** (`R/engine-likelihood.R:55-96`): (a) the curve at
   length multiplies inside the sum over partitions (line 77-79 multiplies after it; ENGINE-SPEC
   section 6 already defines it inside); (b) a scheme may ask for bins by sex (`blocks`), and
   the expected vector is then the females' bins followed by the males'. Written in the plain
   form, one product per sample; the batched form changes in the same two places (line 71
   sums over partitions when there is one key, `RTMB::rowSums(A)`).
5. **No patch for the offset.** Female slot = male slot + offset is a linear map applied to
   `parameters` in front of the engine (`apply_offset()`): the smallest case of the linear
   predictor of DESIGN 5.5. Setup would write it as a table like `deviation_map`.
6. **Not used:** `.opal_engine_object()` (`R/engine-walk.R:355`), because its guards
   `.opal_engine_one_biology()` and `.opal_engine_youngest_spawning()` stop such a model or
   read a curve as a vector (`output[-1L, ]` is right, `biology[[first]]` is a set here).
   `RTMB::MakeADFun()` is called directly.

## Checks and their numbers (`results.csv`)

| Check | Result |
|---|---|
| Two identical sexes against one partition with a sex ratio of 0.5: objective without priors, spawning output, index quantity, numbers at age; at the start and at a perturbed point | difference 0 |
| Sexes that differ (male M 0.3, male L2 70 cm, female selectivity offset): unfished numbers by sex against `R0 / 2 x exp(-M age)`; spawning output against the females alone | 4e-16; 0 |
| Index quantity and catch in weight of step 1 against a sum by sex, age and length made from opal's key and curve functions called apart | 0; 2e-16 |
| Numbers of year 2 = (numbers of year 1 - catch) x exp(-M by sex), one year older | 2e-16 |
| Gradient on the tape against central differences, 22 parameters | 7e-9 |
| Joint sex-by-length multinomial, identical sexes: change of the objective against the constant worked by hand (`n log 2` and the change of the multinomial constant) | 3e-14 |
| Joint sample, sexes that differ: expected proportions by sex and length against the sum by hand (share of females 0.593) | 0 |
| Operations on the tape, every parameter free: one partition 13,448, two sexes 18,436 | 1.37 times |

## Advice to the author of stage 11a

* Keep the walk and the removal as they are. Change where a curve is *named*: give events and
  records a set of biology rows and of selectivity versions (one per partition) instead of
  one row; then `.opal_engine_curves()` returns matrices and nothing downstream changes.
  Doing this in the inputs **now**, with sets of one column, costs a column rename and makes
  11a an addition (report, section 2).
* Put W in the inputs (a `spawning` table: pool, partition set, share) and let the curves
  multiply it in; a zero column for males is all that "spawning from females" needs.
* Decide what happens to `sex_ratio` when sex is a partition. With one partition its default
  is 1 (all fish spawn), so a model split into two sexes with spawning from females has half
  the spawning output per recruit and twice the R0 at the same B0. Setup should refuse a
  `sex_ratio` version beside a sex partition, or say what it means.
* `by_partitions()` copies the priors with the rows: the two-sex model has more prior terms
  (29.2 against 21.9 here). Right, but worth a line in the help.
* An evaluation outside the tape builder is not guarded: `.opal_engine_objective()` on
  two-sex inputs returns a number (887.5 here) computed with the female biology for both
  sexes. The guard is in `.opal_engine_object()` only. Until 11a, put it in `.opal_engine()`.
* Joint samples need a rule in the data: two rows of `compositions` with `sex` female and
  male of one fleet and time are today two samples (each normalised on its own). The record
  needs to say which rows form one sample; the density needs nothing.

## What it does not show

* The batched composition product with several partitions, and its speed.
* Likelihood rows, thetas and bias adjustments by partition group (ENGINE-SPEC 13.2: the
  builder reads the first row only).
* A sex ratio at birth other than one half (a `recruitment` row per sex does it: tested in
  opal's `test-engine-walk.R`), initial F by sex, selectivity by sex that also changes in time.
* Outputs: `get_*()` tables by sex, reference points and projections for two sexes.
* A real two-sex case study. The data here are made up.

Methods: the offset as parameters added to those of the other sex follows Stock Synthesis
(male or female selectivity offsets, Methot and Wetzel 2013); joint sex-by-length samples as
one multinomial follow Stock Synthesis (sex code 3).
