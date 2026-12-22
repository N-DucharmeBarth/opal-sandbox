# Triage of the pre-PR review (PR A, #356 #358), 2026-12-22

Review: `review.md`, at ed97863a. Fixes go on `tmp-356-review-fixes`; the PR branch moves after the fix check.

| Finding | Ruling | Action |
| --- | --- | --- |
| S1 `.opal_inform()` is missing on `main` | accept, release only | `release/port-notes.md`; no change to this PR |
| S2 `rebuild_opal_object()` redraws map-fixed deviations | accept | pass `fixed_deviations` there, with a test; minimal edit (#355 and PR C also touch `R/opal-fit.R`) |
| S3 `simulate()` ignores lambdas | accept as documentation | state it with its size in "Simulation" of `?opal_build` and in the PR text; no change of behaviour. Whether it should warn or temper the draws is the user's decision, sent to the parent for the `opal_simulate()` issue |
| N1 prior in `data$priors` on a random deviation block makes `simulate()` fail | accept as documentation | documented limit |
| N2 penalties are not part of the simulation | accept | same sentence as S3 |
| N3 message names only the engine's field | accept | also name `initial_bias_adjustment` |
| N4 reconciliation out of date; all 75 `rdev_y` random through `opal_rtmb()` untested | accept | update the table; add the test if its peak memory stays near 1 GB, otherwise cite the reviewer's run |
| N5 objective and gradient compared as one vector | accept | two comparisons |

pr-draft: use the reviewer's counts, name the limits of S3, N1 and N2, extend the NEWS entry to `rebuild_opal_object()`.
