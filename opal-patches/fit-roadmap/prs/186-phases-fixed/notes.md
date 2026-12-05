# 186-phases-fixed: notes

* Issue: #186 (part of #184). Issue text from the sandbox drafts
  (`opal-patches/phased-estimation/issue-draft-P2-fixed-effect-phases.md`,
  `issue-draft-phased-estimation.md`); upstream `gh api` is refused here.
* Fork branch: `186-phases-fixed`
* Upstream PR: #206 (opened at `8d21d72`; rebased 2026-12-05 after #194 merged)
* Base: `3ce4743bd652df759a51843ac82f90e6e5f35a39` = upstream `dev` tip (merge of #203, #194);
  originally `cb21045` (containing #185, #195, #193, #200, #181, #183, #182).
* Head: `b5b00a91da177d612b336d9b39e9cbc2199f9e02` (one commit; previously `8d21d72`)

## Commit

`b5b00a9` Fit fixed-effect models in phases (#186)

* `R/opal-phases.R`: `.opal_phase_map()` (object's map, held elements NA,
  levels kept), `.opal_phase_active()` (which of the object's active
  elements are free), `.opal_phase_runtime()` (fixed-effect tape for a
  phase; priors resolved with the object's map), `.opal_optimise_phases()`
  (phases 1..K-1, using #195's `.opal_optimise_passes()`), records
  (`.opal_phase_last_record()` for phase K).
* `R/opal-lifecycle.R`: `.opal_optimise()` computes the phase sets; with
  K > 1 runs the earlier phases from `start$par` and starts the existing
  passes/polish/attach from where they ended; `.opal_optimise_attach()`
  gains `phases`; `.opal_optimise_check_args()` errors for random effects
  with K > 1.
* `R/opal-fit.R` (`opal_fit()` Details), `R/opal-object.R` (`phases`
  docs), `man/`, NEWS.
* `tests/testthat/test-opal-phases.R`: 6 new test blocks.

## Design (choices 1-7 reported to the orchestrator early; the user saw
## them and kept them, adding `par` and `active`)

1. `n_passes` and `control` apply to every phase.
2. Phases 1..K-1: own fixed-effect tape, active elements an in-order subset
   of the object's (checked: names and starting values must match, else an
   error); bounds subset. Phase K: the object's tape via the existing steps;
   Newton polish once, after the last phase.
3. Phase objective = full objective with held elements fixed (priors
   resolved with the object's map). Tested: `object$fn(par)` at the end of
   phase 1 equals the phase's objective.
4. `start` is phase 1's start; `optimisation$start` unchanged.
5. Records `optimisation$phases[[k]]`: `phase`, `free`, `n_free`, `par`
   (full vector named like `opt$par`, held elements at held values, end of
   the phase's passes, before any polish), `active` (same names, TRUE where
   free), `passes`, `objective`, `max_gradient`, `max_gradient_kkt`,
   `kkt_masked`, `elapsed` (`build`, `passes`, `total`). Last phase
   included (its `passes` identical to the top-level ones). Top-level
   fields unchanged in meaning; `elapsed$total` covers all phases.
   (`par`/`active` added at the user's request, 2026-12-05.)
6. `verbose >= 1`: "phase k/K: n of N parameters free (names)" per phase.
7. Random effects with K > 1: error ("not yet supported"; #187).

## Local verification (R 4.6.2, RTMB 2.0)

* `devtools::document()`: man committed, then `git diff --quiet -- man NAMESPACE` clean.
* `test-opal-phases.R`: 171 passed, 0 warnings.
* Full `devtools::test()`: 515 test blocks, 4437 passed, 0 failed,
  0 errors, 4 skipped.
* `R CMD check --no-manual --ignore-vignettes --no-tests`: only the 2
  pre-existing NOTEs (`.renvignore`; `head`/`tail` imports).
* Default path vs base `cb21045` (separate libraries, Opakapaka quickstart,
  `opal_fit(check = FALSE)`): objective 1832.4121283907098 both;
  `identical()` TRUE for `opt`, the optimisation record (without
  `elapsed`) and the identity; fn/gr per pass 179/114 and 32/23 on both.
* Tested combinations: one phase (NULL, `list()`, all ones) identical to
  unphased, incl. record; two-phase Opakapaka (`par_sel`, `rdev_y` in
  phase 2) reaches the one-phase optimum (1e-8) with `newton_steps = 5`
  and passes `opal_check()`; cumulative and equivalent explicit forms give
  identical fits; held elements unchanged through a phase; `start` +
  phases; a three-phase explicit fit holding `log_B0` again in phase 2;
  `verbose` lines per phase and pass; records' `par`/`active` invariants
  per phase; random effects with two phases error, one phase identical.
* No vignette touched. Tree clean at push.

## Rebase onto 3ce4743 (#194 merged)

* Only conflict: NEWS.md (all entries kept, #186 first). `man/`
  regenerated: no change.
* Full `devtools::test()`: 524 test blocks, 4504 passed, 0 failed,
  0 errors, 4 skipped.
* `R CMD check --no-manual --ignore-vignettes --no-tests`: same 2
  pre-existing NOTEs.
* Default path vs base `3ce4743`: identical `opt`, record (minus elapsed)
  and identity; fn/gr 179/114 and 32/23 on both.
* `opal_multistart()` with phases (Opakapaka, `par_sel`/`rdev_y` in
  phase 2, `opal_jitter(n = 2, seed = 1)`, `newton_steps = 5`,
  `check = FALSE`, `keep = "all"`): all three starts fit in two phases,
  start labels recorded, all reach 1832.412 (one minimum). Nothing needed
  in `opal_multistart()`; its table's `max_gradient` is NA there only
  because it comes from the check metrics and `check = FALSE`.
* Force-pushed with lease (expected `8d21d72`).

## Hosted results

(pending: upstream CI on the PR)
