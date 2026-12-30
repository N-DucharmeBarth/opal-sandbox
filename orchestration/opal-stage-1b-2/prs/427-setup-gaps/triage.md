# #427: rulings on `review.md` (head f90e2b12)

| Finding | Ruling |
| --- | --- |
| 1 narrow bins, `use = FALSE` | Fix. The message names fitted fleets only; when the narrow bins belong to fleets that are not fitted, neither engine says anything (0.2.0's own warning is muffled there too). It still comes for direct callers of `prep_lf_data()` and `prep_wf_data()`. Compare both engines in a test |
| 2 timing rows without a target | Fix as proposed: leave them out of the key check, one problem as on `dev` |
| 3 `lambda = 0` without a theta row | Accept it, on both engines: theta cannot matter. Then look at every way in which the weight can become positive later without a new setup (`opal_update()`, `opal_grid()`, lambdas in the data): theta = 1 must not come in silently there. If one is open and the fix is small, stop with the same error; if not, tell me |
| 3, after the worker looked | Open on 0.2.0 only: `opal_update(lambdas = )` raises the weight and theta stays 1. Weight 0 is accepted, with a message from `opal_setup()` on 0.2.0 that says so; no change in the lifecycle code |
| 4 imports | Error stays. Correct PR text and notes (only unedited imports did not build; edited ones ran on 0.2.0 with theta = 1); add imports to NEWS |
| 5 `length_weight_a` of 0 where weight is not used | Stays refused: the approved issue says so, and reports use the weights. List it in the PR text under "What could go wrong" |
| 6 names not valid in the session | Stay refused: whether such a model works depends on the number of fleets. The message says what to do (read the file with its encoding, e.g. `fileEncoding = "Windows-1252"`, or use a UTF-8 session). List it in the PR text |
| 7 theta estimated without a prior under the legacy preset | Say so in the text, half a sentence |
| 8 tests | A test for each of the nine unnoticed mistakes with an effect, after a run of the fuzz file on them |
| nits | Fix those that are right; say which not |

Then: whole suite on the final head, extended tests of the touched files, comparison of base and branch and the mistakes on purpose repeated (all three predate f90e2b12), `R CMD check`. If pull request 431 is merged by then, merge `upstream/dev` in first. The reviewer looks at the difference only; then Gemini.

# Second round (head 2650f012)

**Ruling 3 is withdrawn: my mistake.** Weight 0 was looked at for the fit only. Data with weight 0 are still simulated (ENGINE-SPEC R52), and the engines then need theta.

| Point | Ruling |
| --- | --- |
| A, B | A fleet in the calendar with `use = TRUE` needs its theta row at every weight, 0 too, on both engines. `setup_dispersion_weight_zero` goes out again (code, tests, CONFIG-SPEC, catalogue, PR text) |
| Advice at weight 0 | The row is added **fixed** (`estimate = FALSE`), so that nothing uninformed is estimated; the text says that it can be estimated once the fleet has a weight, and that `use = FALSE` leaves the data out altogether. The weight stays 0 after the printed calls. Run them on both presets: setup, build and `simulate()` work, no warning on an unidentified parameter |
| C | One test each for the mistakes that still make sense; above all one fleet of weight 0 beside one of weight 1, each and both without a row |
| Nits | Text: "removes the theta rows of these compositions"; test for a catch timing row without a target; NEWS follows |

# Third look (head 946fb70c)

Ready for Gemini. With the fixes after Gemini: a test for the weight-0 fleets of weight compositions alone; plural in the weight-0 sentence; the "that of 'a' estimated" form in CONFIG-SPEC; the draft says `opal_build()` where the import failed.

# Gemini's review (head 946fb70c)

Report: `gemini-review.md`. Run again by me on Linux: 1.2, 1.3, 2, 3, 4, 5, 6: all as reported. 1.1 needs Windows. No finding changes the inputs of a sound model.

| Finding | Ruling |
| --- | --- |
| 1 names and encodings | **Fix all three.** Our CI is Linux only, but the project lead and many users work on Windows. Judge a session with ASCII only by `l10n_info()`, not by what `iconv()` returns; show bad bytes from `charToRaw()`; `.opal_mark_utf8()` leaves text marked "bytes" alone; text marked UTF-8 that is not valid is reported. Tests that do not depend on the platform's `iconv()` |
| 2 narrow bins at weight 0 | **Fix**: weight 0 is not fitted; add the id to the loop of `test-informing-checks.R` |
| 3 orphan theta row after the printed multinomial call | **Fix** in `weights()`: for the whole component (no `target`) the multinomial also removes the theta rows of fleets without a likelihood row. Say what `dev` does with an estimated theta of a fleet without compositions in an import; do not change that here |
| 4 edges off by rounding | **Fix in the check of the message only**: an overlap within the edge tolerance does not count. The mapping and its numbers stay. Test both directions |
| 5 one mistake reported twice | **Fix** as proposed |
| 6 bins pooled by `min_size` and `max_size` | **Fix** if it takes about 15 lines or fewer, with the edges that the engine uses. Else tell me |
| 7 rows by partition group | First part: **fix** (`use` rows only). Second part, `group` in the printed call: **not now**, setup refuses such models until stage 11a; OPEN-ITEMS |
| 8 the printed `weights()` call makes an import recompute its data | **Not followed.** The model says so (`setup_legacy_recomputed`), and the tables are the right source once the configuration is edited. Without `origin` in the hash every stored import would be recomputed |
| 9 timing rows | **Fix** both: a movement is one row per step whatever its target; an observation or catch row without a target is reported once, and not a second time as missing |
| 10 fuzz test | **Fix**: ids by model and edit; `narrow_bins` checks its message |
| 11 order of fleets | **Fix** |
| 12 stale text, hint | **Fix** |
| Design 1, estimated theta at weight 0 | No change: the fit names such an estimate, and corrected so in #301 |
| Design 2, several length-weight versions | With stages 8 and 11a; OPEN-ITEMS |
| Design 3, key of timing rows | In the same edit as 9 if it takes a few lines |

Together with the nits of the third look. Then `dev` e0d3c1b2 merged in, and the same checks as in the second round.

## Check of the fixes at a8783979 (2026-12-30, "Fourth look" in review.md)

Nothing blocking; 666 sound configurations: none newly refused, data equal but for F3.

| Finding | Ruling |
| --- | --- |
| F1 fitted narrow bins not said on 0.2.0 with the default preset and `min_size`/`max_size` | Fix: what the engine does decides, not the preset; the test that expects the wrong result is corrected, with the objective as its reason |
| F2 "C" locale: a name marked Latin-1 in one table and UTF-8 in another is refused | Fix: only unmarked text is left alone there |
| F3 `weights(<component>, distribution = "multinomial")` on an import changes the objective by the constants of the removed theta priors | Behaviour stays; pull request text and NEWS say it |
| F4 `max_size` at or beyond the end of the grid reported twice | Fix: no check of narrow bins when the options are invalid; the filter for `tails` goes |
| Nit: end bin short of the grid under "accumulate" | Fix, if the engine extends it as said |
| Nit: timing row of an unknown fleet or index passes | Fix if it is one line in the check that is there; else open items |
| Nit: comment in the fuzz test; two fixes no test notices | Comment; a test each |
| Nit: text marked "bytes" in option columns | Stays, as on `dev` |
| Simpler: `validEnc()`, a shared function for the first and last bin kept, two clean-ups | Yes, where the result is the same |
