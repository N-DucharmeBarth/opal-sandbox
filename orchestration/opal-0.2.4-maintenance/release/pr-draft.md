# opal 0.2.4

Maintenance release (bug fixes) on top of 0.2.3. The model contract stays `opal_model_contract_v6`. No fitted value, estimate or standard error changes, and nothing that 0.2.3 built, fitted or read is refused. **Residuals change:** the composition residuals and the index outliers that `opal_osa()` gives for fits with random effects were wrong, and are corrected (#393).

Fixes #338, #349, #356, #357, #358, #359, #368, #369 and #393 on `main`. All but #393 are already merged on `dev`; #393 follows there with the merge of `main` into `dev`. It also adds the warning for the current engine from #380, which stays open.

## What this changes

| Content | Issues | From |
| --- | --- | --- |
| `simulate()` works with random recruitment and initial deviations; `opal_check()` says when `init_bias_adj_a` is missing | #356, #358 | PR 370 |
| Data lists without the length grid can be built; `include` in the `opal_osa()` table | #357, #349 | PR 372 |
| New `methot_taylor_ramp()` and `opal_bias_adjust()`; warnings on the bias adjustment and on compositions without catch | #359, #368 | PR 374 |
| Which fisheries Dirichlet-multinomial rounding affects, for direct `prep_lf_data()` / `prep_wf_data()` calls | #369 | PR 382 |
| A warning when `tails = "truncate"` meets fish outside the size range, for direct `prep_lf_data()` / `prep_wf_data()` calls | #380 (stays open) | branch `380-truncate-warning` |
| Messages on invalid catch, and recovery advice for stored objects | #338 | three points of PR 346, by hand |
| Help sentences: shared deviations (1/m), `sigma_R` in penalised fits, sample sizes in `simulate()` | #377 | this branch |
| `opal_osa()` with random effects: right residuals for length and weight compositions (all three likelihoods) and for index outliers, reasons for blank ones, and the error of the Laplace approximation in the help | #393 | this branch |
| `opal_profile()` and `opal_grid()` hold back no repeated warning with `options(warn = 2)`, so that every fit stops at it | #359 | this branch |
| Fixes from the Gemini review of this branch: the new checks only inform and never stop a fit; a warning for shared random deviations with an adjustment above 1/m; help on the penalty for infeasible catch in `opal_profile()` and `opal_mcmc()` | #359, #368, #369, #380, #351 | this branch |

The first three are cherry-picks (`-m 1 -x`) with a release-only commit that adapts them to `main`: `main` has no `opal_setup()` or `opal_config()`, so their messages and tests are left out.

**Where `main` differs from `dev` on purpose.** `dev` stops with an error in these cases; `main` keeps what 0.2.3 did:

- A list that defines no length grid is accepted. The error comes when the model is built, where 0.2.3 failed too.
- Length vectors that are missing from the list but are variables in the workspace are still used, now with a warning.
- A stored object with `-Inf` catch still builds and fits, now with a warning. The refusal comes with 0.3.0.

**Stored fits.** #356 changed the text of `opal_model()`, and so its checksum, but not its results. `main` accepts the earlier checksum, so fits stored by earlier versions read without a warning about it. The checksum depends on the line ends of the system; both forms are accepted. The Gemini review confirmed this on Windows 11.

**The residuals of #393.** RTMB's `oneStepPredict()` was called with settings that are wrong for these distributions: counts were compared with a range that did not stop at the fish left in the sample, the Dirichlet shares were not taken one after the other, and probabilities were interpolated. Most wrong values looked normal. Index outliers beyond about 3.5 were shown near 3 to 4. The new code compares every count, integrates the density of the logit of each share, and calculates large index residuals with longer and longer sums until two agree. It is slower: in a small model, 25 s instead of 12 for Dirichlet-multinomial compositions, 122 s instead of 20 for the Dirichlet, and 42 s instead of 7 with one index outlier of 20. Large models need hours. RTMB's faster `method = "cdf"` is not used, because it is wrong for ordinary index residuals when the index error is small next to the random effects (1.34 where 0.5 is exact).

**Known limits of these residuals**, all in `?opal_osa` except the last. Counts are blank beyond about 36, the index beyond about 31, the Dirichlet at times from about 7. Dirichlet residuals are often blank where the model expects almost nothing, and at concentrations of thousands some ordinary ones are blank too. The Laplace approximation, which the fit uses too, puts an index residual off by up to about 0.1 at a `sigma_R` of 0.6 (0.4 after an outlier in one model) and about 1 at a `sigma_R` of 1. If the inner optimisation fails inside a sum, a finite wrong value is possible; this was reached only in a small test model, never in an opal model.

**Known limits, unchanged from 0.2.3.** The Dirichlet-multinomial still rounds to whole counts; the new engine will not by default (#300). `tails = "truncate"` still drops predicted but not observed fish outside the bin limits; it now warns (#380). A penalised fit still underestimates `sigma_R` when it is estimated; the help says so (#377).

## Numerical impact

Of the model: none. Against installed 0.2.3, objective, gradient and report of the bundled models, the stored fits, default fits, profile, multistart, grid and projection, and 1,665 random or odd inputs to `prep_lf_data()` and `prep_wf_data()` are identical (at 3cd56619; the later commits up to a582724a change the text and the conditions of one warning, and help; those after a582724a are #393 and the `warn = 2` change). Of 2,679 altered models and inputs, 1,616 give identical short fits, 1,057 fail in both versions, 6 failed and now run, and none stops that ran before. The only differences: new warnings, data lists without a length grid now build, and `include` in the `opal_osa()` table (#349).

Of #393: objective, gradient, report, simulated data and the residuals of fits without random effects are identical to those before the fix (a582724a), and fits stored by 0.2.3 read without a warning. With random effects, composition residuals change, index residuals below 2 do not, those between 2 and 3 change by up to about 0.04, and larger ones are corrected. Checked against exact values: 86,254 Dirichlet-multinomial and 14,208 multinomial residuals, every composition of small samples, a grid of Dirichlet shares, and index residuals from -40 to 40; the reviewer repeated this with other cases (9,984 and 529 residuals), and none was wrong.

- [x] No change to model output (objective, estimates, standard errors)
- [x] Changes a diagnostic: `opal_osa()` with random effects (described above)

## Verification

R 4.6.2, Linux.

- Full suite at 1fe78a25, with `NOT_CRAN=true` and the extended tests: 11,047 expectations passed, 0 failed, 4 skipped (two self-tests, a benchmark, and one that needs an installed package).
- R CMD check at 1fe78a25, with tests, without manual and vignettes: 0 errors, 0 warnings, and the 2 NOTEs of `main` (hidden files; `head` and `tail` not imported).
- One independent Claude review of the whole branch, with follow-up checks of every later change; every finding is fixed or answered. A Gemini review of the whole release at 8012cb8d, on Windows 11: no number differs; one blocking finding (a new check could stop `opal_fit()` on a time step that is not a whole number), three to fix and six small ones, all fixed with tests and checked by the first reviewer.
- #393 has tests by a separate author, written from the specification, and its own review: one independent Claude reviewer, who also checked every later change, and two Gemini reviews. The first Gemini review found two blocking faults (the bin that holds as many fish as the largest sample, and a stop when no residual can be calculated), the Claude reviewer two more in the follow-up (empty bins with fish left; blank index residuals with a curved mean). All are fixed, with tests that sweep the whole range. The second Gemini review (at 58750fe7, Windows 11, RTMB 2.0) found nothing blocking: about 84,000 residual checks of small samples and 15,435 of nearly empty bins agree with exact values, and model output is bit-for-bit that of a582724a. It asked for two more tests and a word in NEWS; both tests fail when the fault they are for is put back.
- Not run: the self-tests, the benchmark (this pull request runs its smoke comparison), vignettes, macOS. On Windows only the runs of the Gemini review.

## Checklist

- [x] `devtools::check()` passes locally (as `R CMD check`, without manual and vignettes)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no model output changed; new tests for the residuals of #393)
- [x] Backward compatibility considered, and any breaking change documented (NEWS, "Scripts that stop at warnings" and #393)
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
