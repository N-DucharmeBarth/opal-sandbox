# Rulings on #444, 2027-01-01 (UTC)

* S1: joint MCMC keeps the bounds of q (its posterior does not depend on the setting); only the fit and `laplace = TRUE` have none *(proposed, to name to the user)*.
* S2, S3: fix. Help: fits without averaging fail more often with `sigma_r` estimated.

## Gemini's review of 10afa7fa (`gemini-review.md`), 2027-01-01

Run again by the orchestrator: 1, 2, 3 as reported.

| Finding | Ruling |
| --- | --- |
| 1 a held q and phases: `opal_obj()` stops | Fix, phases renumbered |
| 2 the user's bounds with the span of the default ones are dropped without a word | Fix; the same rule as `.opal_default_catchability()` |
| 3 a phased refit with `start =` takes q (and deviations) of the old fit | Fix on the new engine: with a start that is given, everything else comes from the object's own starting values, as without phases. Is it older than this branch (deviations)? Then name it in the draft; 0.2.0's engine stays as it is |
| 4 `simulate()` with `random = TRUE` on q | Comes with #361, which goes in first; then a test of both, with and without a prior |
| 5, 6, 7 | Fix |
| 8 index residuals with a flat q | Not reachable before #312: OPEN-ITEMS |
| 9, 10 | Fix |
| Question 1: name `priors()` also when the prior is the wide default one | Yes |
| Question 2: the setting in `opal_compare()`'s rules | Yes |
