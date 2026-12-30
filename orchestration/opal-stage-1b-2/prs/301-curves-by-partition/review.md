# Usual review: curves by partition (part of #301)

Frozen head 5d734b1c against `upstream/dev` 96d9bf53. Own builds of both in a scratch folder; nothing
changed, committed or pushed. The other review was not read. "Ran" means I ran it myself.

**Verdict: nothing blocks. No wrong number, and no change to today's models.** One text to settle
before merging (S1); the rest are notes.

## (a) Is any number wrong when partitions differ? None found (ran)

I wrote a separate calculation in plain loops. It takes each partition's versions from
`version_index`, never from the new tables or the branch's test helper, and follows the walk, the
initial state, the index, the removals and the samples.

* 95 random models: 2, 4 or 6 partitions (sexes, by up to 3 morphs). Growth, its SD, M, maturity,
  length-weight, selectivity at length and at age each differed between random partitions; versions
  could change at a random step for some partitions. Samples of a sex, of all, or both in
  alternate years; weight samples (default preset only); initial F; both presets; in the last 65
  models also catch in numbers. The last 25 all had weight samples and several length-weight
  relationships.
* Numbers, spawning output, index quantity and harvest rates: largest relative difference 3e-12.
  Expected proportions: 6e-14 (default), 6e-9 (legacy, where my key leaves out a small constant).
* In the last 65, the gradient against finite differences: largest relative difference 8e-6.
* In the first 30 all partitions had the same length-weight values, so the 65 others test that part.
* A partition without a row in `selectivity`: same results as a curve moved off the fish, for a
  curve at length and one at age.

Not covered by my route: a catch taken in several pulses, growth forms other than von Bertalanffy,
an index in weight, M by length,
weight samples under the legacy preset.

## (b) Is any result of today's models changed? No (ran)

* Opakapaka, `opal_baseline`, `io_yft`, `wcpo_bet`, both presets: objective and gradient at three
  points, numbers, spawning output, index quantity, catch at age, harvest rates, penalty, B0, R0,
  recruits and expected compositions are `identical()` to the base.
* Twelve models (these four and eight small ones), both presets: the messages and errors of
  `opal_setup()` are identical in all 24 cases. The engine's result is identical in 20. In the
  other 4 the engine now stops: samples of a sex in a model without sexes, and weight samples with
  a length-weight relationship that changes over time. `opal_setup()` refuses both on either commit.

## (c) Is anything left out in silence?

The builder or the engine stopped on: several areas, catchability by partition, values of a version
for a group, spawning within the step, joint samples, a sex that no partition has (ran). Three
gaps, none reachable through `opal_setup()` today: N1, N2, N3.

## (d) Decisions and additions

All four decisions and both additions are built, or written down for stage 11a, as decided. Curves
may differ for any grouping; a mirror of a fleet with curves by sex takes both curves (ran). The
message `setup_selectivity_length_partitions` is text only, which the draft says.

## Findings

### Should fix

**S1. The rule on partition columns contradicts R44.** `dev/ENGINE-SPEC.md` 10.1, new paragraph
before R44. It says every public table has "the columns of the partition", without naming them. R44,
right below, names the common columns `sex` and `area`. In a model with two morphs, `get_numbers()`
would then give two rows with the same key. Name the columns in one place and make R44 agree (see
the ruling). Read, not run.

### Notes

**N1. Non-default `outputs` are not in `not_run`.** `R/engine-checks.R`, `.opal_engine_not_run()`.
Input: two sexes, `cfg$outputs$by_partition <- TRUE`. The engine runs and `not_run` is empty (ran).
Setup refuses it (`stage_outputs`). R59 says that nothing asked for is left out behind setup, so
list it until #303, or say in R59 that outputs are not covered.

**N2. A sample that covers only partitions the fleet does not fish gives equal proportions.** Input:
the male row of fleet a removed from `selectivity`, samples of males of fleet a. Every bin is
expected at 1/9, from the added constant alone; objective and gradient are finite (ran). The builder
gives every partition a row today, so only stage 11b can reach it. An entry in the engine's check, or a
line for stage 11b in ENGINE-SPEC 13.2, would keep it from being forgotten.

**N3. A number of `selectivity` that is not in the table means "fished by nobody".** Input:
`removals$selectivity` of fleet b set to 9, or `inputs$selectivity` removed. The engine runs with a
harvest rate of 1e8 and a penalty of 9e6 or more, without an error (ran). R59 allows a missing partition, not
a missing number. `.opal_engine_check_sets()` could compare the numbers in use with the table.
Hand-made or damaged inputs only.

**N4. "Joint" is judged by step and fraction, not by date.** `.opal_engine_samples_not_run()`.
Input: annual step, samples of females in month 2 and of males in month 5. The engine stops with
"female and male samples of one fleet, time and type" (ran). Stopping is the safe side, but stage 11a
has to decide whether these are one joint sample; R60 says only "time".

**N5. Order of operations in `notes.md`.** It says that the tapes of all models but `wcpo_bet` have
their operations in another order. For `io_yft` (default preset) the operation names are the same,
in the same order (ran). To correct only if the sentence stays.

**N6. Comments that go stale.** `R/engine-walk.R` lines 6 and 359 and ENGINE-SPEC R58 say "from
#301 on". `notes.md` covers R58 at the merge with part B1; the two comments should go with it.

## Existing tests

No check lost strength. The changes are layout (`c()`, `[[1]]$value`, version looked up from the
number) and row numbers. The two removed checks that the engine refuses biologies that differ by
partition are rightly gone: the engine now runs them. Their tests now check the table and the number
at each step, and my random models include partitions that part at a step. The five patterns
`engine|spec-29|spec-300|length-within|setup-catalogue`: 26,602 checks, 0 failures, 6 skipped (ran). I
did not repeat the whole suite, `R CMD check` or the 29 deliberate mistakes.

## Time

Six alternating pairs, each value a median within one process. The other reviewer's R process was
running on this 4-core machine, so small differences mean little.

| Model | Tape, s: base / head | Gradient, ms: base / head |
|---|---:|---:|
| `io_yft` | 2.19 / 2.27 | 6.7 / 7.8 |
| `wcpo_bet` | 1.39 / 1.37 | 5.8 / 5.6 |

`io_yft`'s gradient was slower in all six pairs, so I looked further. The tape has the same 915,591
operations in the same order, and five more pairs (shortest of 12 runs, processor time) gave
6.7-8.3 ms for the base and 6.4-7.4 for the head. I read the first result as noise. Making its tape may take
about 4% longer (slower in all six pairs), which is small. `opal_baseline`, five pairs: gradient
51.1 / 51.8 ms.

## Rulings

* **R59, and a partition without a row is not fished: right.** One number per event with rows by set
  keeps events small and makes sharing visible in the table. A missing row is the plain way to say
  "this fleet does not fish there", and `biology` must cover every partition. Add N2 and N3, so that a
  missing row cannot be mistaken for a missing number.
* **R60: right.** Refusing joint samples is better than two separate samples, which would lose
  the sex ratio. State "same step and fraction" (N4).
* **One set of weight bins for all partitions of a sample: right.** The sample does not say whose
  weights they are, so bins, pooling, size range and counts belong to the sample and only the map
  from length differs. My calculation agrees.
* **Partition columns in public tables from the first version: right, once S1 is settled.** Proposal:
  `partition` (the name) with `sex`, `area` and `morph`, NA where the model is not split. `partition`
  alone is a unique key; the others are for filtering. A table summed over partitions has one value for
  "all" in `partition`. `natal_origin` is also a column of `partitions`: name it in R59 or
  leave it out on purpose.

## `pr-draft.md`

Its claims that I checked hold: identical results on the four models, same number of operations
(`io_yft`), times the same within noise apart from the possible 4% above, no NEWS entry needed.

# Check of the fixes

Head 12973921 against 5d734b1c, own builds; everything below was run unless it says "read". The
other review's own findings (F1, F2, F8) are not judged here.

**One new "should fix" (V1), which my first review missed. Nothing blocks this pull request.**

**V1, should fix (at the latest before the new engine becomes the default). `not_run` refuses a
model that `opal_setup()` makes today.** `R/engine-checks.R`, `quantities` in
`.opal_engine_not_run()`. Input: Opakapaka with a `retention` version of the form `"none"`, which
test C10 in `test-opal-setup.R` calls a no-op. Setup makes the model and the base's engine runs it.
This engine stops with "does not run the quantity 'retention'", under both presets. The code was the
same at 5d734b1c. No user sees it while models run on 0.2.0's engine; after the switch it would be
an internal error. A quantity whose versions all have the form `"none"` asks for nothing: leave it out of
the list, with a test. `retention` is the only later quantity for which setup takes this form.

| Fix | Result |
|---|---|
| F3 | Done. A missing number and a missing table now stop, naming both tables. |
| F4 | Done (read): the builder checks that every number covers every partition; the branch tests it with a mock. The engine still takes gaps (run). |
| F5 | Done (read). R61 names the columns; R44 and DESIGN section 7 agree. See V2. |
| F6 | Done: R60, the error, a test and 13.2 say "step and fraction". |
| F7 | Done: `by_partition = TRUE` is now in `not_run`. Setup and the engine share one rule. |
| F9, F10 | Done (read). |

**V2, note. R61 has no name for a sum over some partitions**, such as females over all morphs. A
sum has `partition` "all" and `sex` NA, so a table by sex would have two rows with one key. It can
wait for #311, which makes the first such table.

## Does a check refuse what `opal_setup()` makes today?

I built a copy whose `opal_setup()` also makes the engine's tables and runs the check, under the
model's own preset and the other one, and ran the 62 test files that use setup with it: 923 calls
that made a model. The check refuses only V1's model. Ten more calls stop in the builder, not in the
check: empty Dirichlet bins, and unequal priors on shared rows, which setup holds back on purpose
until #301. The four bundled models pass under both presets.

## Changed test inputs

* `walk_model()` gets the `biology` and `selectivity` tables that its events already named. Its
  curves are mocked, so no expected value depends on them.
* `test-engine-length-within-age.R`: the test made fleet a's accumulators catch-weighted without
  saying so in `form`. Now it does; no expected value changed.

Both are right, and nothing is checked less.

## Whole suite and results

* All 175 files, each in its own process: 48,970 checks, 0 failures, 0 errors, 37 skipped, no crash.
  The worker counted 48,966; I did not look for the four extra.
* Identical to the base again: the four bundled models under both presets, and the `opal_setup()`
  messages of twelve models.
* 33 new random models with partitions against my own calculation: differences as in section (a).
* Not repeated: extended tests, `R CMD check`, the deliberate mistakes, timing.

## Last check, head 3f263d40 (V1 and V2)

* **V1 is fixed.** The same run as above at this head (62 test files, 34,256 checks, 0 failures): 958
  calls of `opal_setup()` that made a model, each under both presets. The engine's check refuses none.
  There are more calls than before because the branch has new tests. The same ten calls stop in the
  builder, on errors that setup holds back on purpose until #301.
* **Diff 12973921 to e677d8d9, read: nothing wrong found.** The new entries (forms of a later stage,
  reserved components, `initial_depletion`) follow the lists that setup itself uses. Tried in
  addition: recruitment deviations of a group that has every partition are refused by setup and by
  the engine.
* **V2 is settled:** a sum over some partitions has the name of their group.
* **Note, no change needed.** The reserved distribution `"dirichlet_multinomial_linear"` is not in
  `not_run`. The engine stops on it, but with an unclear message ("'arg' must be NULL or a character
  vector"). Setup refuses it first.
* The merge commit 3f263d40 adds only `dev/DESIGN.md` and the table of test times to e677d8d9.

## Fix check after Gemini, head 77e01aec (3f263d40..77e01aec)

Nothing blocking, nothing that should be fixed first, one nit (Y1).

* **Each point is fixed at its cause.** 1 is decided on the accumulator's own key, 2 and D1 on the
  parameter rows in use, 3 at every step at which a version changes, 4 where the version is looked up,
  5 by a builder that finishes, 6 to 8 and D2 by the tables. R59, R60 and section 13.2 say what the code
  does.
* **The tests fail without the fix.** I undid 16 pieces, one at a time, and ran
  `test-engine-partitions.R` (1,254 checks): joint samples by fraction; group rows, rows that differ in the
  group only, rows of unused versions; versions at step 1 only; "none" at age, at length and in the lookup;
  settlement; reserved rows; order of areas; schemes; number with a gap; check of accumulators; estimated
  constants; the reserved distribution. All 16 are noticed. So is a power taken from the first version in
  the bins of weight samples.
* **Values, against my own calculation** (plain loops; versions looked up by partition; it does not read the
  engine's selectivity or biology tables). 72 random models with 2, 4 or 6 partitions, both presets:
  selectivity "none" for some or all partitions beside curves at length and at age, length-weight
  relationships that differ in both a and b, catch in weight and numbers, an index in numbers and in weight,
  one or two pulses of catch, compositions at four fractions and in all three forms. Numbers, spawning
  output, index quantity and harvest rates agree to 3.2e-12 (relative), proportions to 2.4e-13 (absolute),
  gradients with finite differences to 1.1e-5 at worst, mostly 1e-7 or better.
* **Two pulses.** A sample of one sex, or of both sexes together, is the sum over the pulses of rate, numbers
  and selectivity. Female and male samples of one step beside each other stop, as R60 says. Two snapshots at
  fractions 0 and 0.4 run, and equal those of two models with one snapshot each (6e-17).
* **Nothing that ran before stops.** The same 62 test files: 34,629 checks, 0 failures. 958 calls of
  `opal_setup()` that made a model, each under both presets: the engine's check refuses none. The same ten
  calls as before stop in the builder, on errors that setup holds back until #301. Four bundled models under
  both presets are identical to the base; the messages of twelve models too.
* **Affected tests** (`test-engine-*`, `test-spec-*`; 55 files, and `test-engine-partitions.R`): 28,903 checks,
  0 failures.
* "None" for both length and age: setup refuses it under both presets, as the worker says.
* **Y1, nit.** `.opal_engine_tables_not_run()`: `any(version != version[, 1L])` is NA when a partition has no
  version of catchability or of the stock-recruit curve and the others agree, and NA counts as "no
  difference". With its rows for partition 3 removed by hand the engine runs in silence. The builder stops on
  every such configuration ("No catchability version applies ..."), so only hand-made tables are affected.
* Not repeated: whole suite, extended tests, `R CMD check`, timing.

## Merge check, head 859bef68 (3701e618 merged with e7564735)

Nothing blocking, nothing that should be fixed first, two nits (Z1, Z2: texts).

* **F1, F2 and Y1 are fixed at the cause.** With each undone, `test-engine-partitions.R` fails (1,271 checks
  without a change). F3 is out, in the code, the tests and the text.
* **The merge loses nothing.** Compared by machine, line by line and against the merge base 07db2d71, in every
  file of code, tests, help and text: what a parent added is in the result, but for the two lines of the
  warning that moved into `.opal_engine_record_forms()`, comments that the other side replaced, and the rows on
  `.opal_engine_one_biology()`, which goes with its three lines in ENGINE-SPEC. Functions of `R/`: 1,088 and
  1,106 in the parents, 1,142 in the result; the two that only one parent still has
  (`.opal_engine_selectivity_pairs()`, `.opal_engine_one_biology()`) were removed on purpose. Of the tests, 2,678
  and 2,725 became 2,763: the three missing ones were removed or replaced by one side, two are new.
* **Warnings.** My case: four fleets, truncated tails, Dirichlet-multinomial, two fleets without catch in some
  years, one without catch and with lambda 0; both presets, forms "auto" and "catch_weighted", both engines.
  All messages are identical to those at e7564735, text and order. Under the legacy preset
  `composition_no_catch`, `setup_truncate_tails` and the rounding message come once each, and leave out the
  fleet with lambda 0; under the default preset none of the three comes, and the snapshot message once per
  fleet.
* **Objects.** The checksum of the engine is another than at e7564735. It changes with a change in any of eleven
  functions of this branch or its merge, `.opal_engine_check()` and `.opal_accumulator_curves()` among them. An object
  saved at e7564735 is read with the warning on the checksum; building it, or `rebuild = TRUE`, stops with
  `opal_engine_inputs_changed`, which gives the call to set it up again. That call gives an object with the same
  objective to the last bit.
* **Specifications.** No statement of one side that the other made untrue. Two places of ENGINE-SPEC still say
  "version" where the tables now have a number of `selectivity` (both older than the merge):
  * **Z1.** Section 3, `initial_removals`: "its selectivity version at step 1".
  * **Z2.** Section 3.4, `index_records`: "`selectivity`, `catchability` (versions)"; only the second is a version.
* **Affected tests:** 18 files, 23,247 checks, 0 failures.
* Not repeated: whole suite, extended tests, `R CMD check`, timing.
* The builder called directly also gives each of these messages once, so nothing is hidden by
  `opal_setup()`, which drops a repeated warning.
