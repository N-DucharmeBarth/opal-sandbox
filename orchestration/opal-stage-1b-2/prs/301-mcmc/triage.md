# Rulings on the reviews of #301 C3 (91f34d61), 2026-12-31

## Review B (design, breaking): nothing blocking

| Finding | Ruling |
| --- | --- |
| S1 a chain process that fails gives a misleading text, and draws of the others are lost late | Own error with an id that says a process failed and what to try (`cores = 1`, `.Rprofile`, memory); draws of whole chains are kept if SparseNUTS returns them, else said |
| S2 names and columns of `opal_posterior()` against those of #303 | The names of the `outputs` table and the columns of R44, with depletion, through #303's `.opal_output_value()`: one form for estimates and draws. So C3 takes #303 in before its pull request; `.opal_report_times()` goes |
| S3 odd `cores` | Fix |
| S4 `num_samples = 1e5` fails after sampling, `seed = 1e5` is read as 1 (both engines, older) | Fix, `as.integer()`; NEWS |
| S5 grid functions do not name the scenario | As in C2: one line for each |
| Nit: help and code for Laplace with other metrics that SparseNUTS always refuses | Out, with a clear error before sampling |
| Nit: unknown quantity | List the names |
| Laplace draws always "failed" | A text that says why the deviations cannot be checked; status "not checked" for that part, not "failed", if the structure of the checks has it |
| #406 | Not here. Chains are back within 150 warm-up iterations and the posterior is the same; the repair rests on a fault of StanEstimators 0.4.0. Numbers to `OPEN-ITEMS.md` |

## Review A (are the draws right?): yes, nothing blocking

| Finding | Ruling |
| --- | --- |
| A1 a finite bound on one side only: sampling fails with an unclear text, both engines, older; cause as #406 | A clear error before sampling, on both engines, that names the parameters and the way out (both bounds, or none with a proper prior). No change of the starts here: that is #406, with the result of A's trial in the notes |
| A2 help and draft on Laplace with other metrics | With B's nit: refused before sampling when a bound is finite |
| A3 five breaks no test notices | A test each |
| A4 failed check without number and reason | Say how many draws, and the first reason |
| A5 owner and b lost through `opal_as_tmbfit()`; draws of the new engine accepted by the 0.2.0 engine | Refuse draws of the other engine; what `opal_as_tmbfit()` drops is said in its help (it goes with #309) |
| A6 failing draws judged twice | Stays: the second judgement is the exact one |

Before the fixes: merge `36caeebe` (profiles), `e74f125d` (grid) and `a2588be9` (#303, `303-outputs`), all frozen heads, so that `opal_posterior()` takes the names and columns of #303.

## Check of the fixes at fe397bf9, review A (2026-12-31)

All right but F1: `mcmc_one_bound`, which I had ruled, refuses models that sampled correctly before, on both engines. **Changed:** no refusal; the warning after a failed run names the parameter with one bound and the way out.

## Check of the fixes at fe397bf9, review B (2026-12-31)

All repaired; the merged whole (profiles, grid, #303, MCMC) holds in four orders and after save and read. W1, sampling empties the stored profiles and outputs of the fit: fix, keep the records of scope "fit". The matrix of draws gets a function of its own for #311.

## Gemini's review of ea1e15b6 (2026-12-31, `gemini-review.md`)

Run again by me: 1 and 2, as reported. The rest read.

| Finding | Ruling |
| --- | --- |
| 1 deviations that are random but all fixed: the check says "not checked", `opal_posterior()` stops, Laplace gives an error of R; the first is worse than before on today's engine | **Fix, required** |
| 2 a posterior quantity that is not finite in the first draw becomes NA without a word | **Fix, required:** only 0 / 0 of a partition that does not spawn is NA; anything else stops, at any draw |
| 3 draws of a 0.2.0 fit are accepted by a model of the new engine | **Fix, required**, as proposed |
| 4 `chains = 1` still starts processes | Fix: `cores` follows `chains` when it is not given; same draws |
| 5 Laplace in three odd cases | Fix, as proposed |
| 6 warning on weights before the checks | Fix |
| 7, 8, 9 | Yes |
| Design 1 a draw that passes on the tape just below the limit | Yes: judged again in plain numbers when it is within 1% of the limit |
| Design 2 `.Rprofile` of renv | The message names the file already; add the case of a library that it changes |

## One pull request for profiles, grid and MCMC (orchestrator, 2026-12-31)

The three are merged and tested together on `tmp-301-mcmc`, and the project lead has many pull requests waiting. All fixes of the three reviews are made there, and it becomes **one** pull request, after the rename and #303. The text has a part for each.

## Last look at 8f3582cd, review B (2026-12-31)

Nothing to fix before the pull request; five nits: the reason for a failed check of the draws (divergences) in the warning, the draft says that older saved objects still read and on what it stands, a start of wrong length in `fit_args`, the member named in the error of a grid with former names. With what review A brings.

## Last look at 8f3582cd, review A (2026-12-31)

The code is right. The list of what changes on the 0.2.0 engine in the draft was not complete: corrected by the worker.
