# PR 292 (#288) Copilot review 6359641046 on d6496a9: 5 inline comments (paraphrased)

CI on d6496a9: all jobs succeeded (instructions skipped).

| # | id | file:line | point |
|---|---|---|---|
| C1 | 4936339514 | R/opal-lifecycle.R:519 | The at-bounds warning also fires when the check fails (large free gradient, free Hessian not PD), and then "converged ... constrained optimum" contradicts the failed check. Use neutral boundary wording, or keep the convergence claim for passing checks. |
| C2 | 4936339583 | R/opal-lifecycle.R:796 | Using `active` (|g| > tolerance) for at_bounds hides held parameters with small outward gradients (e.g. 5e-4 at a lower bound): no warning, though uncertainty/posterior is still truncated. Use `held` for at_bounds and status; keep `active` only for the Hessian reduction; align docs and tests. |
| C3 | 4936339653 | R/opal-mcmc.R:108 | opal_mcmc() skips the posterior-bound warning for fits made with check = FALSE and for older validation records without at_bounds. When the metadata is missing, derive it from the fitted point without changing the sampler's initial runtime state. |
| C4 | 4936339734 | R/opal-object.R:838 | The new status suffix makes opal_grid() report accepted boundary fits as failed and opal_grid_mcmc() skip them: both compare checks$fit with the exact string "passed" (R/opal-sensitivity.R:180, 201). Keep the structured status unchanged and add bound details only when printing, or change both consumers to read the validation result. |
| C5 | 4936339826 | R/opal-sensitivity.R:95 | An infinite outward gradient at a bound is masked: max_gradient_kkt can be 0 while max_gradient is Inf, so the profile point passes though opal_check() rejects it. Also require the raw maximum to be finite. |
