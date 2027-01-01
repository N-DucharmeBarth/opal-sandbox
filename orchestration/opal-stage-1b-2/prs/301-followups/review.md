# Review of the follow-ups of #440 and #441: c1c0c861 against 864ed2ce (2027-01-01)

R 4.6.2, opal installed. Nothing in opal was changed.

**Result: all five fixes are right; nothing blocking and nothing that has to change.** Three nits.

## Nits

* **N1. The text for a summary from before says something that may not be true.** `opal_derived()` on a summary stored before this change says that it "summarises the draws for another table of outputs than the model has now". It is not known with which. "..., or does not say for which" would be right for both. The draft says it correctly.
* **N2. The comparison of the tables is strict.** The same rows in another order, or only another `origin`, and the summary has to be made again, although its numbers are the same. On the safe side; for the draft at most.
* **N3. A way round the checksum stays, on both engines:** `unclass(x$mcmc)`, changed, is taken as draws of one's own, and on 0.2.0's engine also changed draws whose `payload_id` was taken away. Draws of one's own carry no claim, so I would leave it.

## What was run

**1. Changed draws**, both engines, real chains, stored in one R session and attached in another:

| | |
|---|---|
| Taken | the record as `saveRDS()` wrote it, to its own object and to a new one of the same model; after `opal_save()` and `opal_read()`; a second round; the bundled example of an older version, read and raw; a checksum in the old form; draws of one's own as a list (also with the sampler's diagnostics), as an array, through `opal_as_tmbfit()` |
| Refused | one sample, the warm-up, a divergence or the seed in the settings changed; on the new engine also a missing checksum |
| The advice | `list(samples = , warmup = )` works as written |

**2. `opal_read(strict = FALSE)`**, a made-up contract v8, 19 functions. Stop with the text on the contract: posterior, both checks' evaluation, diagnose, report, profile, attach (stored and own), mcmc, fit, update, data weights, multistart, grid, compare. `opal_check(scope = "fit")` keeps its form, a failed check with that text. Still work: print, save, `opal_estimates()` and `init_from()`. The last two read stored values only and were not changed here.

**3. Names of the user.** An index called `rdev_y`, a fit with its outputs stored under the former names, read by the real reader: 864ed2ce turns the target into `rdev_est`, c1c0c861 gives the table back identical, and the parameter is `rdev_est` in both.
Is `c("parameter", "variable")` complete? I searched an object with phases, a parameter at its bound, two profiles, outputs, a summary and two MCMC runs: every table column that holds the name of a vector is one of these two. Outside tables (names, dimensions, vectors of names) it is renamed as before.

**4. Summary after other outputs.** Refused after another table, given again after the former one; kept after `opal_save()` and `opal_read()` and after other phases; a profile is not touched by another table; 0.2.0's engine as before.

**5. Folder that cannot be written.** Really mounted read-only, not mocked, so that root cannot write either; both engines:

| Checkpoints | |
|---|---|
| all | reused, the same fits |
| all, and one scenario whose set-up fails | the others reused, the error in its row |
| some, the missing one first or last; none; `resume = FALSE`; a new folder inside it | the error `opal_grid_directory` |
| one damaged | the error in its row, which advises to delete the file; the other reused |
| `directory` is a file | the error |

**Mistakes on purpose: 12, all noticed.** 10 by `test-followups-v7`: no comparison of the checksum; a missing one accepted; no check of the contract; all columns renamed; `variable` left out; no comparison of the outputs; a summary without them accepted; fitted although nothing can be written; the error put into a row; stopped at once as before. One by `test-grid-v7` (no folder taken for one that cannot be written), one by `test-mcmc-draws-v7` and `test-opal-object` (draws of a 0.2.0 fit refused).

**Draft and NEWS:** true where I tried them.

Not checked: the whole suite, `R CMD check`, Windows, the two branches together (`tmp-mcmc-check-standards`), a file of an older development version that really has the former name (mine was made by the tests' helper).
