# #379 worker notes

Branch `379-silent-changes` (fork), base `upstream/dev` b2fa93c0, head 8c6d7bfc.
Design: `design-accepted.md` (the rulings are implemented).

## Where the code is

`R/opal-silent-changes.R` holds the rules and messages; small hooks in
`init_from()`, `parameter_values()`, `initial_state()`, `recruitment()`,
`opal_setup()` and `opal_build()`. No open PR's functions were touched;
`upstream/dev` had not moved at the last fetch.

## Verification

* New tests (`test-silent-changes.R`) fail on `dev` and pass on the branch.
* Spec tests (`tmp-379-spec-tests` 0276a62d), run unchanged against the
  branch: all 9 files pass. Their first run
  found two defects, both fixed in 8c6d7bfc (selectivity slots a logistic
  form does not read were reported; dispersion was not reported under a
  multinomial configuration, against the accepted design). These tests are not
  on the PR branch.
* `R CMD check --no-manual --ignore-vignettes` with `NOT_CRAN` and
  `OPAL_EXTENDED_TESTS=true`: see CHECK below (vignettes not built: the quarto
  R package is not in the container's R).
* Memory cases on 8c6d7bfc against `dev` b2fa93c0: 344 checks pass, none over
  its limit; over 26 cases allocation is 1.000-1.002 of `dev`, peak RSS
  0.93-1.08, tape values and structural bytes 1.000.
* Rendered `io-yft-new-interface.qmd` and `io-yft-matches-0.2.0.qmd` on `dev`
  and on the branch (at the first commit): the only difference is the
  corrected sentence.

CHECK (8c6d7bfc): 0 errors, 0 warnings, 2 NOTEs (hidden `.renvignore`; `head`/`tail` not imported in the composition code, neither touched here). Tests: 15182 pass, 0 fail, 17 skips, 48 warnings.

## Left open

* Once per call inside `opal_multistart()` and `opal_bias_adjust()`: for the
  reviewer (ruling 18). The setup messages are raised by `opal_setup()` only
  and the baseline message by `opal_build()` only.
* `init_from()` changes b only where ruling 14 says; a fixed deviation with no
  bias row is left alone (#373).
