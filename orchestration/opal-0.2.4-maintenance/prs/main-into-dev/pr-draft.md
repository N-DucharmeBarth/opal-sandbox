# Merge main (0.2.4) into dev

Brings 0.2.4 back to `dev`, with what its reviews found and `dev` did not have yet. The merge commit has the release (9e5a9587) as its second parent, so `main` is an ancestor of `dev` again. `dev` gets the version 0.2.9000.

Fixes #393 on `dev`. Refs #338, #347, #349, #356, #357, #358, #359, #369, #380.

**Merge with a merge commit, not squash**: otherwise `main` is not recorded as merged.

## How it is made

1. The merge commit keeps `dev`'s code and tests: the code of 0.2.4 came from `dev` and was adapted to `main`. From `main` come `NEWS.md` and the version in the README.
2. DESIGN and CONTRIBUTING: the version scheme, roadmap rows, open questions, and the choice made for the residuals of #393.
3. What 0.2.4 has and `dev` had not, one commit for each point.

## What changes on dev

| Content | Issue |
| --- | --- |
| `opal_osa()` with random effects: right residuals for length and weight compositions (all three likelihoods) and for index outliers, reasons for blank ones, the size of the Laplace error in the help. Also for fits from `opal_setup()` | #393 |
| Checks that only inform never stop a preparation, a setup or a fit; one rule for which fleets are fitted | #368, #369, #380 |
| Bias adjustment: a warning for shared random deviations above 1/m; a prior without weight is no reason to refuse; adjustments that are all 0 are written; a legacy fit just outside a bound can be refitted | #359 |
| Fits stored by 0.1.5 to 0.2.3 read without a warning about the model code; a legacy fit that cannot be rebuilt keeps the caller's object, with a warning | #356 |
| Messages: what `-Inf` catch does, `makeadfun_args` named twice, rounding of the Dirichlet-multinomial, wider weight bins | #338, #369 |
| A profile or grid gives each warning of the start of a fit once, and holds none back with `options(warn = 2)` | #359 |
| Help: 1/m for shared deviations, `sigma_R`, sample sizes in `simulate()`, the penalty for infeasible catch | #377, #351 |

**Where `dev` stays stricter than `main` on purpose.** `dev` refuses, with an error that says what to change: a data list that defines no length grid, also when its vectors are variables in the workspace (#357), and `-Inf` observed catch in a stored object (#338). Where 0.2.4 uses length vectors from the workspace with a warning, `dev` uses the grid of the data list. The heading of `NEWS.md` says so.

**Conflicts with recent work on `dev`**, resolved so that both sides stay: #379 in `opal_build()`; #298 in the advice of `opal_setup()` on the bias adjustment; the message tables of CONFIG-SPEC. In one place the texts merged without a conflict but the advice of `opal_setup()` would have disappeared: our check of priors needed the data list of the 0.2.0 engine, and #298 gives it the inputs of the new one. A test of `dev` found it; it is fixed and has a test case of its own.

## Numerical impact

- [x] No change to model output (objective, gradient, report of the bundled models are those of `dev`)
- [x] Changes a diagnostic: `opal_osa()` with random effects (#393; the numbers are in PR 392 and NEWS)

## Verification

R 4.6.2, Linux.

- Full suite with `NOT_CRAN=true` and the extended tests: 153 files, 42,361 expectations passed, 0 failed, 13 skipped (at 132939a5; the head differs from it only in `dev/DESIGN.md` and the heading of `NEWS.md`).
- R CMD check, with tests, without manual and vignettes: 0 errors, 0 warnings, and the 2 NOTEs of `main` (hidden files; `head` and `tail` not imported); 41,611 expectations passed, 0 failed (at 9a2262a4; the head adds three lines to `NEWS.md`).
- One independent review of the merge: go. Every line of `dev`'s code that the merge changes has its reason in 0.2.4, and the tests of #379, #388 and #298 are unchanged and pass. In 700 random configurations `opal_setup()` says the same as `dev`, except that it now gives the advice on the bias adjustment in 36 where a prior has no weight. Residuals of `opal_osa()` are identical to those of 0.2.4 in six fits. No check hides an error that the tests do not cause on purpose.
- Known, not new here: a data list with a damaged `n_len` and no `len_mid` can still read `len_mid` from the workspace without a message; it gets an issue of its own.
- Not run: vignettes, benchmark (this pull request runs its smoke comparison), Windows, macOS.

## Checklist

- [x] `devtools::check()` passes locally (as `R CMD check`, without manual and vignettes)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no model output changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
