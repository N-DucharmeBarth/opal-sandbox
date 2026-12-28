# Triage of Gemini's review of #300 (`gemini-review.md`), by the milestone 1 orchestrator, 2026-12-27

Head reviewed: 3db7469e. Nothing blocking. Both should-fix findings reproduced here; all accepted. The nits were read, not run here.

## Should fix

**SF-1, accepted.** With random effects, `p` is taken at the smoothed random effects, so data that come later decide on a bin.
* Reproduced (`sf1-smoothed-p.R`), blank: a Dirichlet bin with the residual 0.89 is blanked ("concentration below 1e-4") when only a *later* sample changes (concentration 0.051 -> 3.7e-5).
* Reproduced, count: Gemini's second case. P(X = 0) is 1 at the smoothed `p`, and 0.5 with `p` at the random effects given the earlier data; 0.5 is exact by integration. So a finite wrong residual. As Gemini says, the present dynamics hardly reach this (a shift of 25 on the log scale), but the function is wrong and #363/later random effects may.
* Fix: `p` at the inner mode given the observations before. Gemini proposes one mode per record. In its own second case the earlier *bins* of the sample count too, so take the mode per bin (all bins before it, the held series as now), for all four uses: the 1e-4 rule, `ytol`, the scale `by`, the reason. One inner optimisation per bin beside the dozens of a walk; please measure. If the scale `by` has to stay per record because of the tape, say so: the second scale checks it.
* No finite residual may come from a mode that failed: blank with a reason.
* Tests by hand/integration: both cases above, the converse of the first (a later sample lets a bin pass that should be blank), and unchanged results without random effects.
* Residuals of the bundled models may change where the rule was near its limit: report how many.
* 0.2.4 uses the fitted values too. Only say whether it can give a wrong finite number there; no 0.2.5.

**SF-2, accepted.** `setup_dirichlet_zero` stops a model that runs today on the 0.2.0 engine.
* Reproduced (`sf2-dirichlet-zero.R`): default preset, `tails = "truncate"`, no fish in the first bin inside `min_size`: 38afc87e gives objective 372.41 and finite gradients, 3db7469e stops.
* Ruling: until #301, a model that the 0.2.0 engine runs gets this error only when the data of the 0.2.0 engine have an empty bin too. Otherwise it is held back like `setup_share_conflict`. Add it to the tasks of #301. Test: this model runs, with its objective; the same model with `"accumulate"` and an empty bin in the middle still stops.
* The three messages for models that only the new engine can run are intended (there is no 0.2.0 engine to speak for itself). One sentence in the PR text.

## Nits: all taken

* **N-1**: the six hand-worked tests, each shown to fail on its mutation. Also the two guards in `.opal_predict_index()` that no test notices: a test that needs them, or remove them.
* **N-2**: exact reference in log space, no warnings in the suite.
* **N-3**: assert the reasons directly; one comparison of composition residuals with random effects through `.opal_engine()` with integration.
* **N-4**: Kristensen et al. (2016) into section 14 of ENGINE-SPEC; a source for the Gamma identity and Dunn and Smyth (1996) for randomised quantile residuals (check each reference before citing it); the double `unique()`.

## Design questions

1. `parameters` of the residual functions: #312 passes the fitted values, fixed and random. After SF-1 the random part is only a start value; say so in the comment, and test that another start gives the same residuals.
2. One-line comment at `.opal_composition_theta()`: `log_lf_tau` and `log_wf_tau` hold log theta (R19). Yes.
3. `tra = 2`: no change; it fails safely.

## Then

Fixes on `tmp-*` from `tmp-300-dev` (08210012); check by the reviewer; suite, R CMD check, captures; head and PR text to me. No second Gemini review unless the fix of SF-1 grows beyond the residual functions. The freeze of `300-likelihoods` and `299-engine-core` ends.

# Addition by the stage 1b session, 2026-12-27

Both should-fix findings reproduced here as well, and the triage is accepted whole. Who does what:

* **Worker**, branch `tmp-300-gemini` from `tmp-300-dev` 08210012: SF-1, SF-2, the two guards in `.opal_predict_index()`, N-4, the comments of design questions 1 and 2.
* **Test author**, branch `tmp-300-spec-tests-4` from the same commit, without reading the worker's code: hand-worked tests of SF-1 and SF-2, the six of N-1, N-2, N-3, and design question 1 (another start, same residuals).
* The author's tests go in unchanged; every edit of them is listed. Then the reviewer, the suite, R CMD check and the captures.
