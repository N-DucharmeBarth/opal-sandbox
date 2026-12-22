# Triage of the Gemini review (PR A, #356 #358), 2026-12-22

Review: `gemini-review.md`, at bc545787. Fixes go on `tmp-356-gemini-fixes`, rebased on dev 0163d856 (the `opal_multistart()` fix touches the handler that #355 changed); the PR branch moves after the fix check.

| Finding | Ruling | Action |
| --- | --- | --- |
| S1 `opal_fit_object(fit)$simulate()` redraws fixed deviations while the caller's object is cached | accept | a model with fixed random deviations is not cached with the caller's object, so the first use rebuilds it. The result no longer depends on the cache |
| S2 a vector `sigma_r` is paired with the wrong deviations in `get_recruitment_prior(fixed = )` | accept | subset it with the free elements; test. `opal_model()` passes one value, so no opal model was affected |
| S3 the message names a setting that the verbs cannot set at that point | accept | a sequence that works, tested as written |
| N1 `init_rdev_a` twice in the result of `simulate()` | accept | no `REPORT()` while it is being simulated; `report()` unchanged |
| N2 empty `fixed_deviations` in every runtime | accept | `NULL` when there is none |
| N3 `@importFrom RTMB ADoverload` | accept | add |
| N4 `_test-times.csv` | not now | CONTRIBUTING takes the rows from the PR's own `test-times` artifact, which exists only after its first CI run. Raised with the parent, for all three PRs |
| N5 NEWS | as planned | the entries are in `pr-draft.md`; NEWS.md is written in the 0.2.4 release commit |
| Question 1, MCMC of an unfitted object | covered by #359 | `opal_mcmc()` in PR C warns at the start of sampling, fitted or not, also when the vector is absent (read in the code; to be tested on the combined tree) |
| Question 1, `opal_multistart()` repeats the message | accept | once per call |
| Question 1, the check at setup time | #361 | belongs to the rule by estimation mode |
| Question 2, catalogue of the check conditions | accept as a gap | an entry in the gap list of CONFIG-SPEC, if there is one, else sent to the parent |
| Question 3, conditional draws for correlated deviations | passed on | sent to the parent for stage 5 |
| Question 4, bias adjustment in the "Simulation" section | accept | one sentence with the size: with b below 1, simulated mean recruitment is above the stock-recruitment curve by exp((1 - b) sigma_R^2 / 2) |
