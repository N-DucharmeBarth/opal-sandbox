# Triage of Gemini's second look at #393 (parent, 2026-12-24 21:32Z)

Report: `gemini-review-393b.md`; head reviewed 58750fe7. No blocking finding, no change to `R/`.

| Finding | Ruling |
| --- | --- |
| Should-fix 1: tests pass with `ystep` set back | Accept, tests only: add 18 (or 22) on the right and y = -0.21034 (exact -12) on the left to the curved-mean test. Run here on 58750fe7: the left point gives -12.00013. Confirm that the new points fail with `ystep = ytol / 300`. |
| Nit 1: no test of `row$lambda * gap` | Accept, tests only: `lambda` argument in `toy_osa()`, applied both to the likelihood and in `rows`; the `c(3, 0, 30)`, lambda 4 case. Confirm that it fails with `25 + gap`. |
| Nit 2: shift of 100, log index near -100 | Leave: not reachable with real units, and the result is blank, not wrong. |
| Nit 3: NEWS, "the Dirichlet at least up to 7" | Accept, words only: the Dirichlet beyond 7 where the integration succeeds; see the bullet on blanks. |
| Question 1: cut-off 1e-3 for the "almost zero" reason, integration fails below 1e-4 | Leave. Checked here (one sample, three bins, concentration 20 and 100): with a bin concentration of 1.2e-4 to 2e-3, all 32 residuals, exact 2.8 to 14.2, are calculated correctly; at 2e-5 all 8 are blank. Outliers in between are thus not mislabelled in these cases, and the margin allows for random effects that move the share. |
| Question 2: `exp(0.3 u)` blank beyond 20 | Leave, as decided before: blank, never a wrong value, and not seen in opal's models. |

Because only tests and NEWS change: run the changed test files with the extended tests, then the normal
CI of the release PR. No third review.
