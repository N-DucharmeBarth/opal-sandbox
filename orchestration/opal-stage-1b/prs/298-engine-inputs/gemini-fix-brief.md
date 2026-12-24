# #298 part 1: fixes to the Gemini review (brief, 2026-12-24)

Read `gemini-review.md` (14 findings, 3 questions) and `gemini-triage-parent.md`. Base: `298-engine-inputs` = fb360819. All findings are accepted; reproduce each first. If one is wrong, or a fix changes a number of a model that ran before, stop on that point and report it.

Two people, so that the tests do not share the code they check:

* **Code (worker of #298):** branch `tmp-298-gemini-fixes` from fb360819, clone `/home/user/opal-298`. One commit per topic; a test with each fix. Does not write the hand-worked tests of finding 10.
* **Hand-worked tests (author of the #298 spec tests):** branch `tmp-298-gemini-tests` from fb360819, clone `/home/user/opal-298-spec`. Works from ENGINE-SPEC, CONFIG-SPEC and arithmetic only; does not read the builders or call their helpers for an expected value.

Push after every working step (a container can be reclaimed). Never move `298-engine-inputs`.

## Settled choices

| Finding | Choice |
| --- | --- |
| 1, 11 | Every table without rows is a valid data frame with the right column types. Fix the causes (length of a call without targets or steps; `ifelse()` on empty vectors), and look for other `ifelse()` calls that can be empty. Also make `.opal_data_frame()` stop on columns of unequal length if that costs nothing measurable |
| 2 | `.opal_whole_steps()` in `options$first_age`. Go through every other quotient by `dt` in `R/` that is compared, or used as an age, and list them in `notes.md` with the verdict |
| 3, Q2 | `biology` holds any set of partitions: a set that shares a biology but is no group is added to `partition_sets` (after the configured groups, name that cannot collide). No stop in the builder. The engine's limit of one biology per event is an error of #299, where events get their biology |
| 4, Q1 | A biology vector with more than one row must say its basis; one row may stay without. An error at setup, in the same class as related errors, in CONFIG-SPEC 9.4 and the catalogue. `opal_from_legacy()` must write the basis whenever 0.2.0's rule gives one, so that an import never meets the error; check all reference models and a legacy vector at length |
| 5, Q3 | Only what the model uses counts: compositions inside the calendar and with `use = TRUE`, versions in use, `form = "fixed"` at length in use. Same in the count checks and in the bounds check |
| 6 | Order by names, not by input rows; `group` in the keys. `partitions` and `partition_groups` into the shuffle test |
| 7 | Equal reference ages refused for every form that has both |
| 8 | Phases only from estimated rows; `NULL` without any |
| 9 | The message comes from the engine's tables, also without 0.2.0 inputs; same text and number as before where both exist |
| 12, 13 | As suggested |
| 14 | A key helper; "Replaced by #299" on `.opal_engine_growth_at_start()`; a line on what `version_index` is for after setup. Leftover rows of parameters that the form does not use: find out what happens today, also when such a row is estimated. If one can reach the optimizer, that is a bug (a parameter without information) and needs a message or an error; else say in ENGINE-SPEC what happens to them |

## Finding 10: hand-worked tests

Every table and field that part 1 builds gets at least one check whose expected value is a literal, or arithmetic written in the test: `steps` (every column, for dt = 1 and a seasonal model with a model year that does not start in January), `length_bins`, `partitions` and `partition_sets`, `versions`, `version_index`, `biology`, `parameters`, `constants`, `map` (fixed; shared within and across versions; mirrored), `random` (non-empty, and `bounds` keeping those elements), `bounds`, `phases` (both forms, and none), `priors` (also on selectivity), `initial_state`, `initial_removals` (empty and not; class and column lengths), `initial_ages` (also empty, with types), every field of `options` (`first_age` identical to the whole number; `lambda_*` with `use = FALSE` and with a value), K multiplier ages, and mean length and SD at age at the start values.

**Acceptance:** a list of mutations, one at a time, at least one for each table and each column that the engine reads, plus Gemini's (step years, `t_start`, `dt`; `random` always `FALSE`; empty `initial_removals`). Each must fail a hand-worked check (not only the comparison with the adapter). The worker runs them after merging the tests; the table goes to `notes.md`, with a further check for each that survives.

## Checks before review

Touched test files, `test-engine-inputs.R`, the spec tests; four reference models and the captures against `dev`; memory cases. The extended suite and R CMD check come after the reviewer's check, on the rebased head (`dev` waits for PR 394, #379 and the credit PR).
