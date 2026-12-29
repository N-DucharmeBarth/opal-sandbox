# #301, curves by partition: notes of the worker

Base `upstream/dev` 96d9bf53, branch `301-curves-by-partition`.

## How events name the curves of each partition (chosen before building)

An event or record goes on naming **one number** of biology and one of selectivity. The number
stands for all partitions at once; the table behind it says who has what, with one row per set
of partitions that share it:

`biology` (exists; the column `biology` is no longer the row number but the number of a biology)

| biology | partition_set | growth | natural_mortality | ... |
|---|---|---|---|---|
| 1 | female | 3 | 9 | |
| 1 | male | 4 | 10 | |

`selectivity` (new, the same shape)

| selectivity | partition_set | at_length | at_age |
|---|---|---|---|
| 1 | all | 12 | NA |
| 2 | female | 13 | NA |
| 2 | male | 14 | NA |

* One partition, or partitions that share everything: one row per number, as today.
* The default (one curve per fishery) is one row with the set "all". A curve that differs shows
  as a second row, for any grouping that `by_partitions()` takes.
* `at_length` and `at_age` are versions; one of them is NA today. Both filled is the place for
  selectivity = curve at length x curve at age (stage 5); until then the engine stops there.
* Partitions that share a row share its curve and, with the same growth, one key.

Rejected:

* **Sets as in prototype 01** (`biology_sets`, `selectivity_sets`, one column per partition):
  two more tables, a number that leads to a number that leads to a row, and tables as wide as
  the model has partitions (12 for sexes x areas x morphs).
* **One column per partition in events, removals and records**: repeats the same fact in each
  event, in five tables.
* **A version where partitions share, a set where they do not**: one column with two meanings.
* **The engine looks versions up itself** by fleet, step and partition in `version_index`:
  nothing to name, but the engine would then decide what setup decides (R4, R10, R12).

## What was built

* Commits on `301-curves-by-partition`: curves by partition; the partitions a sample covers;
  weight samples with a length-weight relationship by partition; tests; specifications; a fix of
  the time to make a tape.
* The coordinator's three conditions: (1) numbers of `biology` are not used as row numbers any
  more, with a test where the two differ; (2) sets of one number do not overlap, those of
  `biology` cover every partition, a partition without a row of `selectivity` has selectivity 0;
  (3) two rows of one number with the same versions are an internal error, so what is shared is
  read from the table.
* `inputs$not_run` and `R/engine-checks.R`: the builder lists what a configuration asks for and
  the tables do not carry; the engine stops with an internal error naming it. This replaces
  `.opal_engine_one_biology()`.
* Joint samples of females and males (R9) and a sex that no partition has are on that list.
* Bins of a weight sample when the relationships differ: the bins, their pooling, the size
  range and the observed counts are one thing for all partitions; only the share of each length
  bin that falls into them differs.

## What setup does and does not do

`stage_sex`, `stage_area` and `stage_morph` still stop such models first. So the message on
different curves at length, `setup_selectivity_length_partitions`, has its text in CONFIG-SPEC
(sections 5.6 and 9.4) and is raised from stage 11a on. So is the error for a sex that no partition has.

## Existing tests that changed

Hand-made inputs got the new layout. Expected results of models did not change. Expected values
that are numbers of table rows did, in `test-engine-inputs.R` and `test-spec-298-*.R`: for example,
`initial_removals$selectivity` is now the number in the `selectivity` table (1, 2) and not the version (11, 10), and
the two biologies of partitions that part have one number. The two checks that the engine refuses
biologies that differ by partition went, because it now runs them. `later_stage_ids` in
`test-opal-setup-catalogue.R` has the new message, as for the other messages of later stages.

## Time

First version: tapes of `io_yft` took about 5% longer (3.51, 3.58, 3.83 s against 3.27, 3.30,
3.61), with the same number of operations. Cause: zeros added in the batched compositions,
which cost time while the tape is made. Fixed. The final code, medians in alternation:

| Model | Operations, both | Tape, s: base / mine | Gradient, ms: base / mine |
|---|---:|---:|---:|
| Opakapaka | 76,265 | 0.305 / 0.306 | 0.61 / 0.64 |
| `io_yft` | 987,624 | 3.06 / 3.10 | 8.7 / 8.7 |
| `opal_baseline` | 3,886,243 | 7.47 / 7.51 | 60.1 / 57.8 |
| `wcpo_bet` | 845,389 | 1.82 / 1.91 | 6.3 / 6.9 |

Three runs each; single runs differ by up to 40%. `wcpo_bet` was slower in all three pairs, but its tape is
the same as the base's, operation by operation and value by value (checksum), so its gradient cannot differ.
The other three have the same number of each operation; the checksum of their tapes, which also
covers the values, differs. (For `io_yft` a reviewer found the names of the operations in the same order.) Four more pairs of
the time to make the tape of `io_yft`: 3.20 s against 3.23 s on average, slower in two and faster in two.

## Checks of the final code

* Objective, gradient, terms and every table of the walk are identical to the base to the last bit,
  at the start and at a second point: seven small models, and Opakapaka, `io_yft`,
  `opal_baseline` and `wcpo_bet` under both presets.
* Whole suite: 175 files, 48,801 checks, 0 failures, 37 skipped. The 18 files with extended tests,
  with `OPAL_EXTENDED_TESTS=true`: 0 failures. `R CMD check` without tests, vignettes and
  manual: 0 errors, 0 warnings, 2 notes (`.renvignore`; `head`/`tail` in two functions that
  this branch does not touch). The new tests read no stored file, so not run on R 4.5.3.

## With part B1 (643c1c17), in a throwaway worktree

* Conflicts in `R/engine-inputs.R`, `R/engine-records.R`, `R/engine-walk.R` and `dev/ENGINE-SPEC.md`. In
  the first, third and the specification this branch's side is right: `.opal_engine_one_biology()` goes, and
  `.opal_engine_object()` calls `.opal_engine_check()`. (In the specification keep B1's words "when the new
  engine is the default (#301, part D)" for the message of R58.) In `engine-records.R` both functions stay.
* 41 test files (engine, B1's, setup) on the merged code: 29,693 checks, 0 failures. One file failed
  at first because the worktree lacked this branch's last change of the catalogue test; with it, it passes.
* An object that B1 stored before this change: `opal_read()` gives it, with the warning that the checksum
  differs. Building it, or reading it with `rebuild = TRUE`, stops with `opal_engine_inputs_changed`,
  which says how to set it up again from `x$config`; that works. Nothing is computed from the old tables.
  No released version stores such objects.

## Mistakes made on purpose

29 before the reviews, each noticed by `test-engine-partitions.R` alone, and 21 after (below). One (keys shared by growth without its SD)
passed at first, because in the test model growth and its SD differed between the same partitions;
the model was changed. The others: partition 1's biology, selectivity, selected weight, mortality
in survival, initial F or version for all; partitions swapped; one key for all; the last key only;
the curve after the sum over all partitions; the first curve for every part, at length and in the
builder; selected weight kept without the growth; a sample that covers everything; samples or records of two sets
sharing one sum; males' samples with the females; joint samples not noticed; the first length-weight
relationship for all; its matrix over all partitions; its end bins for all; a relationship that
changes not noticed; a biology number read as a row; one biology at every step; a partition that is
not fished, fished; an index with the curve of partition 1; the check not called; sets that overlap.

## Open, for others

* `.opal_setup_length_weight()` returns NULL with several relationships, so the check of
  weight bins in `opal_setup()` is not made then: stage 11a.
* The deviations of the initial numbers at age are one per age class for all partitions: open
  question for 11b in ENGINE-SPEC 13.2.
* A length-weight relationship that changes over the steps, with weight samples: stage 8.

## After the two reviews (triage.md, F1 to F10)

* F1. The engine stops on a sample none of whose partitions its fleet fishes, by the table, and names
  the fleet and the set. A catch-weighted accumulator that no catch adds to is left alone (R18).
* F2, F3. It stops on a `partition_set` that is NA, unknown, empty or outside the model (`biology`,
  `selectivity`, and also composition records and settlement), and on a number of `biology` or
  `selectivity` that has no row, a missing table included.
* F4. The builder stops when a number of `selectivity` leaves a partition out.
* F5. R61 names the partition columns; R44 and DESIGN section 7 agree.
* F6. R60, the text of the error and a test say "same fleet, type, step and fraction".
* F7. Outputs other than the default are in `not_run`. The rule for "default" is now one function, which
  the stage check of setup uses too. In `not_run` the order of the rows does not count; setup still
  refuses default rows in another order, as before.
* F8. Tests of versions that change for partitions other than 1 only (mortality, selectivity), and of recruits
  that enter partitions in unequal parts, which was the third mistake that the partition tests missed.
* F9, F10. Comments, these notes, and three lines in ENGINE-SPEC 13.2.
* Hand-made inputs of tests that changed: `walk_model()` got the tables `biology` and `selectivity`, which its
  events already named, and one test of `test-engine-length-within-age.R` sets the `form` of the accumulators
  that it makes catch-weighted. No expected value changed.
* 21 more mistakes made on purpose, one or more for each fix; with the earlier 29 all 50 are noticed. One was
  not at first (a catch-weighted sample read as a snapshot in F1's check); a test was added.
* The checks take 1.4 to 1.8 ms on the bundled models, each time the engine is called, so when the tape is made (2 to
  8 s) and not in its evaluations.

Checks of the final code, 12973921:

* Identical to the base to the last bit, as before: four bundled models under both presets, seven small ones.
* Whole suite: 175 files, 48,966 checks, 0 failures, 37 skipped. The 18 files with extended tests: 0
  failures. `R CMD check` as before: the same 2 notes.
* Time, six alternating pairs, medians, base / mine: tape of `io_yft` 3.48 / 3.53 s, of `wcpo_bet` 1.92 / 1.95 s;
  gradient 9.7 / 10.4 and 6.7 / 7.3 ms. The gradient of `wcpo_bet` was slower in four of six, so it was looked at
  further: its printed tape (every operation with its value and inputs) is the same as the base's, line by line. Six
  more pairs in processor time, mean of the shortest: `wcpo_bet` 5.87 / 5.92 ms, `io_yft` 7.87 / 7.28 ms.
* With B1 again: conflicts in the same four files, with one more in `R/engine-walk.R` (the comment on line 6: take
  B1's). 41 test files on the merged code: 29,858 checks, 0 failures. A stored object behaves as above.

## After the check of the fixes (V1, V2 and small things)

* V1. A version of form `"none"` asks for nothing, so its quantity is not in `not_run`. Tests: the model of test
  C10 (Opakapaka, retention "keep_all") and the small model under both presets give the same terms as without it.
* Every entry of `.opal_engine_not_run()`, tried on the small model by writing out a default or something that does
  nothing. The measure is `opal_setup()`: the engine may not refuse what setup makes.

| Entry | Written out, without effect | Setup | Engine |
|---|---|---|---|
| other quantities | form "none" used by a fleet; a version that no row uses | makes it | refused the first: **fixed** |
| spawning shares or pools | a group that has every partition | makes it | refused: **fixed** |
| several versions (fleet, stock, biology) | the same version again for one step, or by such a group; one not used | makes it | ran already |
| outputs | the default rows in another order | refuses | runs |
| recruitment | group with every partition | refuses | runs |
| likelihood and parameter rows of a group | group with every partition | refuses | refuses |
| versions within a step, of the initial cycle | the same version again | refuses | refuses |
| deviations, random effects | on a version not used; random without deviations | refuses | refuses |
| initial catch | `use = FALSE` | refuses | refuses |
| fleets in areas | the one area of the stock | refuses | runs |

  Movement, spawning fraction and output, settlements, delays, deviation map, intervals and biology timing have no
  such case that setup makes. Where both refuse, the stage that opens setup must look at the entry again.
* The same trial found the opposite: the engine ran, without a word, with a reserved likelihood component (age data,
  discards, ...), catchability of form "analytic" and an `initial_depletion`. Setup refuses all three; the engine now
  names them too. Not asked for, but the rule is that nothing is wrong in silence.
* V2. R61: a sum over some partitions has the name of their group *(proposed)*.
* Small: a set without a name is named by its partitions' numbers; a table without `partition_set`, or with one
  that is text, stops with an internal error.
* 10 more mistakes made on purpose.

Checks of the final code, 3f263d40 (with `dev` 07db2d71 merged: documents and the test-time table only):

* Identical to the base 96d9bf53 to the last bit: four bundled models under both presets, seven small ones.
* Whole suite: 175 files, 49,095 checks, 0 failures, 37 skipped. All 60 mistakes made on purpose are noticed.
* Not run again since 12973921: the extended tests, `R CMD check`, timings, and the merge with part B1.

## After Gemini's review (triage-gemini.md)

Each was reproduced at 3f263d40 first, and each fix has a test that fails without it.

* 1. Female and male samples are joint when they use one accumulator: decided after the form is known. Tests: form
  "catch_weighted", the legacy preset, "auto" with two pulses; two snapshots at two fractions run. The text of the
  error and R60 say "compared with the same numbers".
* 2. A row of `parameters` in use whose group lacks a partition is on the list, for every quantity. Added: two rows that
  differ in the group only ("all" and a group with every partition), of which the engine would read the first.
* 3. Versions of catchability and of the stock-recruit curve are compared at every step at which one changes.
* 4. Selectivity "none" is 1 at every age, for all partitions, or for some beside others with a curve at length or at
  age. **Not a fault in `dev`:** `opal_setup()` refuses a fleet without both ("Fleet 'a' has neither length nor age
  selectivity"), tried with one partition, both presets, and on part B1 (680575d5) for `engine = "0.2.0"` and
  `"event_walk"`. So 0.2.0 never runs such a model and there are no numbers to agree with.
* 5. The builder returns with its list for several settlements and reserved parameters. The same fault was there for the
  options of the splines; all parameters of later stages are now left out of the tables and named.
* 6. NA is the only area; the order of the fleets says nothing.
* 7. The matrices of a scheme have every partition once, and a scheme number has an entry.
* 8. `.opal_engine_number_of()` finds a number with a gap. 9: not now, as ruled.
* 10. Weight samples with powers 2.8 and 3.2, against a calculation by plain loops; selectivity that changes at step 4
  for the males, run and compared; every entry of the list goes through the builder and the engine.
* D1. Setup refuses an estimate of a length-weight parameter ("a fixed input on this engine"). The engine held it at
  its value without a word, and so every other parameter that it keeps as a constant (maturity, M, bias adjustments):
  all are on the list now.
* D2. The check on the removals of an accumulator is in `.opal_engine_check()`, by the tables. Its test asks the new
  function, with the same message. `dirichlet_multinomial_linear` is named too.

### Every place where a partition can be named, or one is read for all

| Place | Outcome |
|---|---|
| `version_map$group` | by partition for the biology and selectivity; catchability and stock-recruit: stops (3) |
| `parameters$group` | stops unless the group has every partition (2) |
| `likelihood$group` | stops for every group but "all" |
| `spawning$group`, `share` | stops unless every partition with share 1 |
| `recruitment$group` | read: the recruits enter its partitions in equal parts; several rows stop |
| `phases$group` | matched with the group of the parameter row. A row that matches none has no effect in the builder; setup refuses it. Not by partition, and it cannot change the objective |
| `outputs$by_partition` | stops |
| `partitions$area`, `fleets$area` | several areas stop; fleets as in 6 |
| `partitions$sex` with `compositions$sex` | by partition (R60); joint samples (1) and an unknown sex stop |
| `partitions$morph`, `natal_origin` | kept for outputs, read by nothing |
| `.opal_engine_index_records()`, `partition = 1L` | catchability: stops when they differ (3) |
| `.opal_engine_bin_grid()`, step 1 | every partition; a change over the steps stops |
| `.opal_initial_state()`, the stock-recruit version | one; several stop |
| `.opal_engine_first_biology()`, `.opal_first_entry()` | step 1, all partitions |
| `initial_ages`, `init_rdev_a` | one per age class for all partitions, on purpose: open question for 11b (13.2) |
| `recruitment_deviation`, bias adjustments | by step; a group stops (2) |
| `initial_f`, dispersions, index parameters | by fleet or index; a group stops (2) |
| `.opal_accumulator_curves()`, first removal | one number, or none with a curve: checked (D2) |
| `.opal_composition_binned()`, `[[1L]]` | the first of a batch with one biology; sizes only elsewhere |
| `.opal_setup_message_grid_short()`, first biology | a message only: nit 9, OPEN-ITEMS |
| `index_records$catchability` | one version for all partitions: stops when they differ (3), and now also when it is no version of catchability (F1) |
| the cap and its penalty, `max(H)` | one factor for each removal event, over all partitions, on purpose: open question for 11b (13.2) |
| index records and the catch | no partition set: an index sees, and the catch takes, every partition that the fleet fishes. The data cannot name a sex for either |
| the store of curves in `R/engine-curves.R` | partitions with the same versions share a curve; the key has every version that the value depends on, but not the fraction (13.2, stage 5) |
| age range, plus group, length bins, `spawning_classes` | settings, one for all partitions; no table can say otherwise |

* 27 more mistakes made on purpose, 87 in all.
* Merging with part B1 at cc06414a gives conflicts in the same four files as before (`git merge-tree`, not resolved).

Checks of the final code, 77e01aec:

* Identical to the base 96d9bf53 to the last bit: four bundled models under both presets, seven small ones. The tapes
  have the same operations.
* Whole suite: 175 files, 49,468 checks, 0 failures, 37 skipped. The 18 files with extended tests: 7,715 checks, 0
  failures. `R CMD check` (without tests, vignettes and manual): the same 2 notes.
* Time, six alternating pairs, medians, base / mine: tape of `io_yft` 2.67 / 2.62 s, of `wcpo_bet` 1.59 / 1.57 s;
  gradient 6.29 / 6.23 and 4.87 / 4.89 ms. Making the inputs takes 0.01 to 0.02 s more (0.18 / 0.20 s for `io_yft`).
* All 87 mistakes made on purpose are noticed (two older ones were rewritten for the changed code).

## Fifth round: the last points, and the merge with part B1

### F1 to F4 and Y1 (head 3701e618)

* F1. The catchability of an index record has to be a version of that quantity. F2. The entry is now "several settlements in
  a step, by time or by partition group". F3 was built and taken out again (below). Y1. A partition without a version of catchability or of the stock-recruit curve counts as a
  difference. F4. The rows above.
* **F3 is not in.** The check in `biology` refused models of `test-spec-length-within-age.R` that are right: their
  relationship changes with the step, and their weight bins are given with the tables, not made from the relationship of
  step 1. The tables do not say how the bins were made, so the engine cannot tell. The builder, which makes them, goes on
  naming the case. The whole suite found this only after 5adbda24 was pushed; 3701e618 takes the check out.
* 4 mistakes made on purpose for F1, F2 and Y1, all noticed; 91 in the list now.

### The merge (5c66e26c: 5adbda24 and e7564735; final head 859bef68)

* Conflicts in the four files that were expected, resolved as planned.
* Decided: B1's warning on samples in steps without catch stood where the form of the samples was decided. This branch
  asks for the form in two places (accumulators, joint samples), so the warning is given for the accumulators only, once.
* `.opal_engine_functions` is the table of exported functions; this branch adds none. The identity of the engine is the
  checksum of the code that `.opal_reached_code()` finds from its roots, and it finds the new functions by itself: of
  the functions in `R/engine-*.R` it leaves out the same ones as at e7564735.
* ENGINE-SPEC: section 3 said that tables refer to each other by row number, and 3.1 had "biology version used". Both
  name the number of `biology` and `selectivity` now.
* Models with several partitions: `opal_setup()` stops, on both engines (`stage_sex`, `stage_morph`, `stage_versions`). With a setup
  written by hand, `opal_obj()`, `opal_build()`, `opal_save()` and `opal_read(rebuild = TRUE)` work for four partitions, with
  the numbers of the engine to the last bit. Something on the list `not_run` stops when the tape is built. Tests in
  `test-engine-partitions.R`.
* `_test-times.csv`: the eleven rows of CI run 52437277608. `test-engine-partitions.R` has none yet: no hosted run of it.

Checks of the final head, 859bef68:

* Four bundled models under both presets, against e7564735, at two points, as objects of both engines: objective,
  gradient and report identical to the last bit. For the new engine also the terms and all numbers of the walk, and on
  seven small models. Only the layout of the kept curves differs: one per distinct selectivity, not one per version.
* Whole suite: 184 files, 50,451 checks, 0 failures, 38 skipped. The 18 files with extended tests: 7,715 checks, 0
  failures. `R CMD check` (without tests, vignettes and manual): the same 2 notes.
* An object saved by the code of e7564735: `opal_read()` gives it with the warning on the checksum; building it, or
  `rebuild = TRUE`, stops with `opal_engine_inputs_changed`; set up again from `x$config` it runs.
* Mistakes made on purpose: the 91 of this branch, and 13 for the merged pieces (messages lost or given for the wrong
  samples, samples whose n rounds to 0, checks not called, `not_run` or the sets lost by the object, a stored object of
  other inputs built, the form of the legacy preset). All are noticed. One test of `test-object-v7.R` fails under any
  such change of a function, also one that changes nothing, and was not counted.
* Not repeated: timings.
