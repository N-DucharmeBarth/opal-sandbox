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

**Where `dev` stays stricter than `main` on purpose.** `dev` refuses, with an error that says what to change: a data list that defines no length grid, also when its vectors are variables in the workspace (#357), and `-Inf` observed catch in a stored object (#338). The heading of `NEWS.md` says so.

**Conflicts with recent work on `dev`**, resolved so that both sides stay: #379 in `opal_build()`; #298 in the advice of `opal_setup()` on the bias adjustment; the message tables of CONFIG-SPEC. In one place the texts merged without a conflict but the advice of `opal_setup()` would have disappeared: our check of priors needed the data list of the 0.2.0 engine, and #298 gives it the inputs of the new one. A test of `dev` found it; it is fixed and has a test case of its own.

## Numerical impact

- [x] No change to model output (objective, gradient, report of the bundled models are those of `dev`)
- [x] Changes a diagnostic: `opal_osa()` with random effects (#393; the numbers are in PR 392 and NEWS)

## Verification

@VERIFICATION@

## Checklist

- [x] `devtools::check()` passes locally (as `R CMD check`, without manual and vignettes)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no model output changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
