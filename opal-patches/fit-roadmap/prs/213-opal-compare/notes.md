# 213-opal-compare: notes

* Issue: #213 (`opal_compare()`; spec: `opal-patches/fit-compare/issue-draft-opal-compare.md`
  on the orchestrator's branch, posted unchanged).
* Fork branch: `213-opal-compare`
* Base: `2a41847` = upstream `dev` tip (merge of #211, #188)
* Head: `760e588075e5871ea1f2cc6574a0e224a71b5972`

## Commits

* `766974c` opal_compare() and opal_phase_records() (#213)
* `ec46eba` opal_compare() max_gradient fallback; opal_par_index() (#213)
* `75c4997` Phased Estimation article: opal_compare(), opal_phase_records(), opal_par_index() (#213)
* `760e588` Phased Estimation article: better and worse minima (#213)

## Decisions (user, via the orchestrator, 2026-12-07)

1. `what = "phases"` only on its own (combining errors).
2. "fit" `max_gradient`: from the stored check, else the optimisation
   record; `positive_hessian`, `check_passed` NA without a check;
   `opal_multistart()` keeps NA (shared extractor flag
   `gradient_fallback`), output identical.
3. `largest_diff` in `opt$par` order; plus `opal_par_index(x, names,
   to = c("array", "par"))` (interface proposed and used as proposed).
4-8. fn/gr sums over every pass of every phase; `opal_phase_records()` on
   an unphased fit = one row at the final point; print header + compact
   table (list columns dropped from the print); `delta` to the lowest
   objective, `reference` only for parameter differences.
* No `summarise` argument (scope).
* Article: minima described as better/worse by the objective (negative
  log-likelihood incl. priors and penalties; smaller is better), not
  lower/higher (user request).

## Found while testing (own code, fixed before pushing)

* `opal_par_index()`'s layout check first listed active elements in array
  order, not map-level order (the very distinction it handles), and gave
  `log_h[]` for parameters with no estimated element; fixed; the check now
  matches `x$build$active_names` on Opakapaka and the fixtures.
* `print.opal_comparison()` after `[` subsetting printed an empty
  "reference:"; the header now omits it when the attribute is gone.
* testthat's `_problems/` output from failing runs was deleted, not
  committed.

## Local verification (R 4.6.2, RTMB 2.0)

* `devtools::document()`: man committed, clean (new `opal_compare.Rd`,
  `opal_phase_records.Rd`, `opal_par_index.Rd`; family "See also" lists
  gain them).
* `test-opal-compare.R`: 92 passed, 0 warnings.
* Full `devtools::test()` at `75c4997`: 541 test blocks, 4887 passed,
  0 failed, 0 errors, 4 skipped (`760e588` changes the vignette only).
* `R CMD check --no-manual --ignore-vignettes --no-tests`: only the 2
  pre-existing NOTEs; examples run.
* vs `2a41847`: default Opakapaka fit and fixed-effect two-phase fit
  identical (opt, records minus elapsed, counts, identity).
* `opal_multistart()` before/after (`opal_jitter(n = 3, seed = 174)`, once
  with `newton_steps = 5` and a `summarise`, once with `check = FALSE`,
  `keep = "all"`; tables, minima and settings minus elapsed):
  `identical()` TRUE, run twice (after each extractor change).
* Article rendered with quarto against the installed branch (`760e588`):
  compare tables, phase records, `par_sel[2]` -> `par_sel[1, 2]`,
  better/worse wording with the 0.743 gap computed inline.

## Open questions for the user

None.

## Hosted results

(pending)
