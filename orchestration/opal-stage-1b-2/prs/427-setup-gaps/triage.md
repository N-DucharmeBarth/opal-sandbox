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
