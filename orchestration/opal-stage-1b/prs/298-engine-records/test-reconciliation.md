# Test reconciliation: #298 part 2, records

Branch `298-engine-records` at 16e32a2c (with part 1 and `dev` 59bd47ab). Spec tests:
`test-spec-298-records.R` from `tmp-298-spec-tests` (0b5e99f3), copied unchanged into a
detached worktree of that commit; nothing committed or pushed to the code. No call needed
adapting and no expectation was changed. Linux, R 4.6.2, `NOT_CRAN=true`.

**Result.** 43 of 46 tests pass, 0 skip. Each of the three others has one failing
expectation. The worker's `test-engine-records.R` (18 tests) and `test-engine-inputs.R`
(20) pass. All #380 tests, brief items 2 and 4 and design section 12 pass. The worker
found the weight grid to be an adapter limit, as the section 12 test assumes.
`test-spec-298-state.R` (the full file of the tmp branch): 25 of 26, S26 `wcpo_bet
len_mid` as in part 1 (a mistake in the test).

## The failing tests

### R12, "unedited catch rows follow the catch method" and "a split row keeps its step and share; its fraction follows the method"

`catch_method = "pope"`: expected fraction 7/12 (first test) and 0.5, 0.5 (second); the
builder gives 0. The `harvest_rate` and `continuous` expectations pass.

* **Rule.** `ENGINE-SPEC.md` R12: setup derives `fraction` and `fraction_end` from
  `catch_method` for an unedited row; of a split row "only its fractions follow the
  method". `CONFIG-SPEC.md` 5.13 and 4.3: `"pope"` is one pulse at the catch-weighted
  month. The branch's own sentence in 5.4 says the new engine takes `fraction` "from
  `catch_method`". By hand: (10 x 2.5 + 30 x 8.5) / (40 x 12) = 7/12.
* **Code** (`.opal_engine_catch()`): takes `"pope"` at 0, "the times of "pope" come with
  that method (stage 6)". `notes.md` says the same.
* **Verdict: the code and the specification disagree; the test follows the
  specification.** No model can reach it: setup stops `"pope"` (`stage_catch_method`).
* **To decide.** Either amend R12 and 5.4 ("until stage 6, `"pope"` takes the fraction
  as written"), after which these two expectations are wrong and are to be changed, or
  write the pope times now. I recommend the amendment: stage 6 can then define and test
  the times with the method. Without it the sentence in 5.4 is not true.

### R18, "asking for catch_weighted in a step without catch gives a message"

Expected "1 length composition samples of 'longline'"; the message says "1 length
composition sample of 'longline' asks ...".

* **Rule.** `CONFIG-SPEC.md` 9 (`setup_composition_snapshot`), template "{n} {type}
  composition samples of '{fleet}' ask ...".
* **Verdict: the test is too strict.** The code writes the singular for one sample, which
  says the same and is correct English. The specification gives only the plural.
* Proposed change, not made: match "1 length composition sample". The other expectations
  of the test (one message, "first: step 2", the two forms) pass.

## Breaking the code on purpose

One error at a time in a copy of 16e32a2c, then my records file and
`test-engine-records.R`. "Caught" means a failure beyond the three above.

| | Error put in | Spec tests | `test-engine-records.R` |
|---|---|---|---|
| b01 | `creep_step` by the order of the data rows | caught (3.4 creep, invariant 8) | **missed** (`test-engine-inputs.R` catches it) |
| b02 | removal before index and snapshot | caught | caught |
| b03 | settlement before spawning at the end of a step | caught | caught |
| b04 | snapshot before index | caught | caught |
| b05 | `"truncate"`: n from all fish | caught | caught |
| b06 | `n_cap` before the share inside | caught | caught |
| b07 | `"truncate"`: predicted fish accumulated in `rebin` | caught | caught |
| b08 | `"truncate_predicted"`: predicted fish accumulated | caught | caught |
| b09 | midpoint on a model-year start goes to the earlier year | caught | caught |
| b10 | `log_norm` without `lgamma(n + 1)` | **missed** | caught |
| b11 | `cells` has every bin | caught | caught |
| b12 | length and weight samples get separate accumulators | caught (R17) | **missed** |
| b13 | catch units not converted | caught | caught |
| b14 | count units treated as weight | **missed** | caught |
| b15 | `fished = TRUE` on every survival row | caught | caught |
| b16 | no error for an event inside an owned interval | caught (R12) | **missed** |

* **Only the spec tests catch:** b12 and b16 (also not caught by `test-engine-inputs.R`,
  `test-opal-setup.R`, `test-length-grid.R` or `test-opal-setup-catalogue.R`), and b01
  as far as the records file goes. `pr-draft.md` ("the new tests found each one") is
  about the worker's 18 errors and stays true of those.
* **My tests miss** b10 and b14: the worker's tests cover both.
* A further error (schemes shared whatever their `tails`) was caught by neither; it can
  hardly arise, as a component has one `tails`, so it is not counted.

## Recommendation for the PR

Add to `test-spec-298-records.R` in the branch (or move into `test-engine-records.R`):

1. "R17: length and weight samples of one fleet and time share an accumulator" (b12).
2. "R12: an event inside an owned interval is an error" (b16).
3. "3.4: creep_step follows time, not the order of the rows" (b01).
4. "invariant 8: shuffled rows give the same events and records".

Not needed: the #380 tests, the October tests, brief item 2 and the section 12 test,
which `test-engine-records.R` covers in substance. The two R12 method tests only after
the decision above.

## Decision (orchestrator, 2026-12-24)

**Replaced later the same day:** all tests of the separate author are in, except for the expectations that `pr-draft.md` lists.

* **`"pope"` at fraction 0 (two R12 failures):** the rule stays, catch at the catch-weighted month. It belongs to stage 6, and setup refuses `"pope"` until then. ENGINE-SPEC R12 gets a sentence that the builder follows it from stage 6. The two expectations stay out of the pull request; they are kept on `tmp-298-spec-tests` for stage 6.
* **R18 failure:** the test is too strict; the message is right in the singular. Accept both forms if the test goes in.
* **Into the pull request**, as their own commit, `tests/testthat/test-spec-298-records.R`: shared accumulator (R17), an event inside an owned interval (R12), creep order (3.4), shuffled rows (invariant 8). The creep test gets the reviewer's two examples with several rows in one step.
