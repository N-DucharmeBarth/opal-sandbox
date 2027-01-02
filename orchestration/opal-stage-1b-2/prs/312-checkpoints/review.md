# #312: going on after a stop (`directory` of `opal_osa()`), review

`tmp-312-checkpoints` 127902e2 against 494a7946, 2027-01-02. Report only; run on the installed head unless it says "read". Model: two random deviations, two fleets, 34 residuals of two years, about 35 s.

**Verdict: the numbers are those of an undisturbed run in every case I tried. Nothing blocking. Two should-fix.**

## Should fix

**1. Files of another version can be taken, when only the calculation of the residuals has changed.**
The key has the fit, the engine's signature, RTMB and TMB. The signature covers what the objective reaches (`.opal_engine_code_roots()`), not the code of the residuals: `R/engine-predict.R`, `.opal_residual_data()`, `.opal_logits()`, `.opal_time_residuals()`. That part hangs on `.opal_checkpoint_version`, which a person has to raise.
Shown: with another `.opal_predict_now()` and the same folder, `opal_osa()` returns the old numbers; without the folder, the new ones.
These functions are still being changed, and a folder can lie there for weeks. Fix: put the text of these functions in the key, as `.opal_reached_code()` does for the engine, from the roots `.opal_predict_now`, `.opal_given_before` and `.opal_residual_data`.

**2. A file that is damaged but can be read is not noticed.**
A file cut in half or empty is calculated again. But with one bit changed near the end of each file the call stops with "values must be length 1, but FUN(X[[1]]) result is length 0", and a file with the right `fit` and another `value` with "$ operator is invalid for atomic vectors". The user does not learn that a file is the reason. Worse, `readRDS()` did not notice the changed bit, so one inside a number would pass as a residual.
Fix: keep a hash of `value` in the file and calculate again when it does not fit. That answers both.

## Small

3. The file has `fit` but not its piece. A file under a wrong name (a copy, a sync program) would be taken for another piece. The hash of the piece beside `fit` costs nothing.
4. The printed call for the last step has `years = a:b`, which a survey with gaps refuses: finding 2 on the fast residuals. Still so here.
5. `directory = "osa_exact"` in that call makes a folder in the working directory. The help says to delete it; the message could say where it is.

## Your questions

* **Another fit, engine or version.** Another fit in the same folder takes none of the files and has its own numbers: identical to its run without a folder, 7 files beside the 7 of the first fit. Another engine, RTMB or TMB: in the key (read). Another calculation of residuals: finding 1. Another seed: the same files, as they do not depend on it, and other random points, as it should be.
* **A file cut off.** Calculated again, same numbers. Files are written under another name and then renamed, so a stop leaves no half file. After three `kill -9` at 12, 14 and 16 s no such file was taken, and the run that went on was identical. One `writing-` file can stay behind (read).
* **Two sessions in one folder**, started 3 s apart: both identical to the undisturbed run, no file lost, nothing left over. They do the same work twice: 46 and 50 s. The help could say that two sessions should take different `types` or `years`.
* **The same numbers.** `identical()`, not only close: Dirichlet-multinomial and Dirichlet (10 files, six residuals above 1, which are integrated twice), stopped, read again, and partly read.

Messages: `directory` with the fast residuals, a file given as the folder, and a folder that cannot be written say what to do. A model without random effects ignores it and makes no folder. The call in "To calculate all of them" has every argument that I gave, quotes included, and runs.

## Mistakes on purpose: 8, 3 noticed by `test-osa-checkpoints.R`

Noticed: key without the fit; time of read pieces counted as done; values before a bin taken from another bin.

Not noticed:

* **the scale of the logits left out of the key.** This one matters: the second, finer integration of a Dirichlet bin would then read the first one's file, always agree with it, and a wrong residual would pass;
* key without the version of RTMB;
* `fit` in the file not checked; the piece without `conditional` (neither can happen today with the key as it is);
* the file written in place instead of renamed.

**Not checked.** Windows, where `file.rename()` over an existing file can behave differently; network folders; a run of days; the whole suite.
