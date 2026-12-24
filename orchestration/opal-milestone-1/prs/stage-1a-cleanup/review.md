# Review: stage 1a clean-up

Branch `stage-1a-cleanup` at `0fe438aa`, base `upstream/dev` 59bd47ab. Report only; nothing was changed on the branch.

**Verdict: no-go until finding 1 is fixed** (a few lines, about 1 s of test time). The rest is sound. Finding 2 should go in with it; the others are nits.

## Findings

### 1. Should fix before opening: the composition-n test lost a check (verified)

`tests/testthat/test-setup-start-messages.R:215`, set-up at lines 20-41.

The rule under test is that the **median** sample size of a fleet is compared with 1000. If the code uses the **sum** over the fleet's samples instead (`R/opal-setup.R`, `.opal_setup_message_composition_n()`, `stats::median(n) >` changed to `sum(n) >`), the old test fails and the new one passes:

| | default | `var_adjust = 1` | `var_adjust = 1e6` | `n_cap = 50` | Failed expectations |
| --- | --- | --- | --- | --- | --- |
| Expected | no message | message | no message | no message | |
| Sum, whole tables | no | yes | no | **yes** | 1 (old test) |
| Sum, three or four samples a fleet | no | yes | no | no | **0 (new test)** |

With `n_cap = 50`, more than 20 samples are needed before the sum passes 1000; the shortened set-up has at most 4 a fleet. So `notes.md` is wrong where it says of "many samples per fleet" that "nothing in the two tests depends on it".

Suggested fix: keep the four `opal_setup()` calls on the small set-up, and add the same four cases on the whole tables by calling `.opal_setup_message_composition_n()` directly on `setup_legacy_config("opal_baseline")`. I ran this: the four calls take about 1 s together, give the expected answers, and catch the sum. (Taking more than 20 samples a fleet would also work, but is slower.)

Reproduce: `study/review/composition-n-whole-table.R` (row `m6`), or `run-break.R` with break `m6` on the old and the new file.

### 2. Should fix: two header lines of the time table are now false

`tests/testthat/_test-times.csv:3-4`. All rows now come from hosted run 51455329780, so these are no longer true:

* line 3 (#337): `test-opal-setup.R`, `test-opal-legacy.R` and `test-selectivity-units.R` "are measured locally";
* line 4 (#307): `test-reference-0.2.1.R` and `test-reference-harness.R` "are measured locally". The notes mention only the #337 line.

Remove both. Line 2 already gives the source. CONTRIBUTING's "keep those lines" is about the header; these two describe values that have been replaced.

### 3. Nits

* `test-setup-start-messages.R:95`: `config()` now also muffles warnings of the whole-period `opal_config()` call. The old test let them show. There are none today, and only the `last_year = 1988` call needs it (`opal_config_outside_calendar`). Muffle only that one.
* `test-setup-start-messages.R:97-99`: "so it is the same model up to 1988" is slightly too strong. Only `init` is copied; 34 rows (B0, selectivity, catchability) keep another `prior_par1`, and one catchability row other bounds. It does not matter for this test. "It starts from the whole period's values" is enough.
* `pr-draft.md`: "same message" for the io_yft start. Step, model year, rates, fleets and B0 are the same, but the counts of non-finite values are not (`lp_cpue` 68 of 68 against 176 of 176, `lp_lf` 80 of 491 against 792 of 1241). Say "same step, rates and fleets".
* `notes.md` gives 406 and 407 expectations for the start-message file, the time table 403. Both are right: one test needs `dev/` and is skipped outside the source tree. A half-sentence would save the question.

## Own deliberate breaks

34 breaks of the package code, each run on the old and the new file. The scripts are in `study/review/`.

| Result | Number | Breaks |
| --- | --- | --- |
| Both versions fail | 26 | listed below |
| Neither fails | 4 | `m1`, `m2`: smallest or largest n in place of the median; `m7`: limit 5000; `i4`: a term is named only when all its values are not finite |
| **Only the old fails** | **2** | **`m6`** (finding 1); `s8` (below) |
| Part 3, new tests only | 2 | `c1`, `c2`: the new classes removed; the new tests fail |

The four that neither catches are gaps from before this PR.

**`s8`, no action needed.** `opal_attach_fit()` no longer builds an unbuilt object. The old age-selectivity tests attached an unbuilt object; the shared fixture builds it first. Nothing in the new file catches the break, but `test-projection-workflows.R` does (it stops with this error at line 84).

Both fail (number of failed expectations, old / new; E = the test stops with an error):

| Changed test | Break | Old / new |
| --- | --- | --- |
| Age-selectivity record path | `s1` age grid one step too old | 4 / 4 |
| | `s2` recorded versions reversed | 1+E / 1+E |
| | `s5` versions not recorded | 6 / 6 |
| | `s7` age slots labelled cm | 2 / 2 |
| `opal_estimates(fit, cfg)` (B1) | `s3` age classes not compared | E / E |
| | `s4` "does not record dt" always said | 1 / 1 |
| Fallback row (S2) | `s6` unnamed element still formatted | 1 / 1 |
| `setup_composition_n` | `m3` n multiplied by `var_adjust` | 2 / 2 |
| | `m4` cap used as a minimum | 1 / 1 |
| | `m5` bins counted, not fish | 1 / 1 |
| No option left (G1) | `g1` one of the two options not restored | 2 / 2 |
| | `g2`, `g3` option left after weights, after lengths | 2 / 2 each |
| io_yft start | `i1` last step named, not the first | 1 / 1 |
| | `i2` step off by one | 1 / 1 |
| | `i3` threshold 2, not 1 | 1 / 1 |
| | `i5` B0 line missing | 1 / 1 |
| | `i6` largest fleet rate, not the sum | 1 / 1 |
| Import checked, truncate | `t1` stored samples in reverse order | 2 / 2 |
| | `t2` unfitted fleets still named | 1 / 1 |
| | `t3` only the first sample a fishery counted | 3 / 2 |
| | `t4` "truncate" lost at import | 3 / 3 |
| | `t5` stored n replaced by its square root | 2 / 2 |
| | `t9` fleet names reversed | 2 / 2 (whole file) |
| Truncate, unchanged tests | `t7` lower limit off by one bin | 22 / 22 (whole file) |
| | `t8` mean of shares, not share of the sum | 2 / 2 (whole file) |

## Test integrity, by reading and running

* **Expectations.** None removed, loosened or made conditional; no tolerance changed; no `skip` added. Counts here (test files copied out of the source tree):

| File | Old | New | New, tests in reverse order |
| --- | --- | --- | --- |
| `test-selectivity-units.R` | 142 (run in four parts) | 142 | 142, all pass |
| `test-setup-start-messages.R` | 403 (1 skipped) | 404 (1 skipped) | 404, all pass |
| `test-truncate-tails.R` | 67 | 68 | 68, all pass |

* **Alone.** Each of the seven changed tests passes when it is the only one run.
* **Shared state.** The tests that use the shared age-selectivity fit copy it before changing it, and call `opal_estimates()` without an sdreport. The small baseline is copied by assignment, and the cached whole baseline still has its 1762 samples after it is made.
* **True by construction.** Nothing new. The `all(is.na())` and `all(... == "yr")` lines are as they were, and fail under `s5`, `s7` or the worker's breaks. The added check that the omitted fleet was named makes the following `expect_no_match()` stronger.
* **Smaller set-ups.** The large-n message is identical to the whole tables' (text and medians). The truncate warning names the same 4 length and 7 weight fisheries. The io_yft start names the same step (137, model year 1986), rate (1.4) and fleets. The parameter keys used to copy the starts are unique in both tables.

## The two conditions

* Text: the at-bounds warning is identical in old and new for one, two and eight parameters, both contexts, passed or not, listed or not. The attach error's text is unchanged by reading, and a new test fixes it.
* When they are raised: unchanged. Both warnings still have no call.
* Callers: nothing in `R/`, `tests/` or `vignettes/` uses `simpleError`. The handlers for `opal_condition` are in the import, setup and `opal_estimates()`; none is around a fit check or `opal_mcmc()`, so none now catches the warnings. The retry catches only `opal_attach_eval_error`.
* CONFIG-SPEC section 9 and the help match the code. The statement that all ids in that table carry `opal_condition` is true: no `warningCondition()`, `errorCondition()` or `messageCondition()` call is left in `R/`. The catalogue tests pass (6 tests, 15 expectations).
* `test-attach-random-start.R`: 60 pass. `test-converged-at-bounds.R`: 106 pass, 3 warnings (not compared with the base).

## Time table, PR text, CONTRIBUTING

* `_test-times.csv` below its five header lines is identical to `test-times-dev.csv`: 126 files, one row for each test file.
* The PR text is true and plain apart from the nit above; its first claim ("Every expectation and tolerance is kept") holds, but finding 1 shows that one of them now checks less. The NEWS entry is right.
* The CONTRIBUTING sentence is clear and matches the user's rule.

## Not checked

The full suite, R CMD check and part 4 (residuals). Times were not measured alone on the machine; in parallel runs the new files took 70 to 72, 77 to 81 and 16 to 18 s, in line with the PR text's 65, 75 and 14.

# Fix check: `d186f4ab` (from `0fe438aa`)

**Verdict: go.** Only two test files and the time table's header changed; no package code. Package code for these runs is therefore that of `0fe438aa`.

| Point | Result |
| --- | --- |
| Finding 1 (`m6`, sum for median) | Fixed: fails 2 expectations, one in the whole-table cases and one in the new median test |
| Truncate gap (`t10`, stored sum drops samples after a fishery's fifth) | Old 2 failed, new 2 failed |
| `m1`, `m2`, `m7`, `i4` | Each now fails 1 expectation |
| Finding 2 | Both header lines gone; the rows equal `test-times-dev.csv` |
| Nits 3 to 5, PR text | Done; the text is true. It gives 134, about 80 s and 68, 18 s; not re-timed alone here |
| Counts | Start messages 411 here (414 in the source tree), truncate 72; both files pass in reverse order, start messages also in file order |

**"Nothing lost" in the notes, two claims tested** (failed expectations, old / new):

| Test | Break | Old / new |
| --- | --- | --- |
| No option left (G1) | `n2` only options that had a value are restored | 2 / 2 |
| | `n1` `opal.setup_fleets` not restored | 0 / 0 |
| io_yft start | `n4` only the first eight fleets summed | 1 / 1 |
| | `n3` mean harvest rate over ages, not the largest | 0 / 0 |

Old and new agree on all four, so both claims hold. A fifth break, `n5`, changes nothing in this model (one season a step) and is not evidence. `n1` and `n3` are gaps from before this PR in these two tests; I did not look for them elsewhere in the suite. They need not hold it up.
