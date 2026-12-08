# 213-opal-compare: notes

* Issue: #213 (`opal_compare()`; spec: `opal-patches/fit-compare/issue-draft-opal-compare.md`
  on the orchestrator's branch, posted unchanged).
* Fork branch: `213-opal-compare`
* Upstream PR: #214 (opened at `760e588`)
* Base: `92f7ce184a97e84de73be51e3ab3189e235faeb7` = upstream `dev` tip (merge of #212, #192); previously `2a41847`
* Head: `054bb6478eed8479017573d6a5373a2a7ff508b2` (five commits; previously `760e588` on `2a41847`)

## Commits

* `aa1d000` opal_compare() and opal_phase_records() (#213) (was `766974c`)
* `4d56c2f` opal_compare() max_gradient fallback; opal_par_index() (#213) (was `ec46eba`)
* `af38767` Phased Estimation article: opal_compare(), opal_phase_records(), opal_par_index() (#213) (was `75c4997`)
* `d7bdb44` Phased Estimation article: better and worse minima (#213) (was `760e588`)
* `054bb64` opal_compare(): layout, empty-parameter and print fixes (#214 review)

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

## Copilot review of PR #214 (054bb64, 2026-12-08)

All three points real; each reproduced by a test that fails on `760e588`'s
`R/opal-compare.R` and passes on the fix:
1. *Layout check by names only*: small fixture, `par_sel` map on elements
   1-2 vs 3-4 (and levels swapped): identical `opt$par` names, compared
   silently (difference 41, `largest_diff` `par_sel[2]`). Now also compares
   `.opal_par_elements()` (array element <-> opt name) and errors.
2. *Empty parameter vector*: `opal_profile()` on the small fixture's only
   free parameter attaches fits with no estimated fixed effects;
   `max_abs_par_diff` was `-Inf` with warnings. Now 0 (n_par 0,
   `largest_diff` NA).
3. *Print options*: `print(cmp, digits = 3)` and
   `print(records, row.names = TRUE)` errored ("matched by multiple actual
   arguments"). The compact defaults now apply only when the caller does
   not supply them (also positional `print(cmp, 3)`).

Rebased onto `92f7ce1` (#212 merged) in the same push: NEWS.md conflicts
only, all entries kept. Verification at `054bb64`: `devtools::document()`
clean; `test-opal-compare.R` 106 passed; full `devtools::test()` 545 test
blocks, 4937 passed, 0 failed, 0 errors, 4 skipped; `R CMD check` only the
2 pre-existing NOTEs; vs `92f7ce1` default and fixed-effect phased
Opakapaka fits identical; `opal_multistart()` identical to the baseline;
article rendered (better/worse table, `par_sel[1, 2]`). Force-pushed with
lease (remote was `760e588`).

## Open questions for the user

None.

## Hosted results

(pending)
