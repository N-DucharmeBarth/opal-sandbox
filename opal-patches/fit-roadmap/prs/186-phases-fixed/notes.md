# 186-phases-fixed: notes

* Issue: #186 (part of #184). Issue text from the sandbox drafts
  (`opal-patches/phased-estimation/issue-draft-P2-fixed-effect-phases.md`,
  `issue-draft-phased-estimation.md`); upstream `gh api` is refused here.
* Fork branch: `186-phases-fixed`
* Upstream PR: #206 (opened at `8d21d72`; rebased 2026-12-05 after #194 merged)
* **Merged** into upstream `dev` as `a01ff39` (merge commit, head `2647a77`), 2026-12-05; #186 closed by the user.
* Base: `3ce4743bd652df759a51843ac82f90e6e5f35a39` = upstream `dev` tip (merge of #203, #194);
  originally `cb21045` (containing #185, #195, #193, #200, #181, #183, #182).
* Head: `2647a770dbe592b30df270d0212d276409ca435a` (two commits: `b5b00a9` the feature, `2647a77` the review fixes; first pushed as `8d21d72`)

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

## Review fixes (Copilot on PR #206 at b5b00a9; the user chose to fix both)

Second commit `2647a77` (no squash):

1. **Phase map level order.** `.opal_phase_map()` kept the free map levels
   in element order (`unique()`), while RTMB and `.opal_phase_active()`
   order a parameter's active elements by level. For maps whose levels are
   out of element order (Opakapaka's own `par_sel`: elements 1, 3, 4, 12,
   18 have levels 1, 3, 2, 4, 5) the phase layout differed from the model's
   when such levels were freed in an earlier phase: unequal starts stopped
   with the layout error; equal starts silently applied bounds to, and
   copied estimates into, swapped elements. Now
   `factor(level, levels = intersect(levels(map), level))`, plus an
   element-by-element check in every phase (`.opal_phase_layout_matches()`:
   `parList()` of index vectors on both tapes; every free element must have
   phase index i and model index `which(active)[i]`), else the layout error.
2. **KKT names in phase records.** `.opal_kkt_gradient()` gains
   `labels = NULL`; phases pass the full layout's expanded names subset by
   `active`, so a masked element is `rdev_y[2]`, not `rdev_y[1]`. The
   final-point path does not pass `labels` (unchanged; default path record
   identical, see below).

Tests added (`test-opal-phases.R`):
* small fixture, `par_sel` levels `c(2, 1, 3)` (first two free first) and
  shared `c(3, 3, 1, 1, 2, 2)` (levels 3 and 1 free first), unequal and
  equal starts: the phase map's levels, `active`, the explicit equivalent
  giving an identical fit, phase 1 identical to a one-phase fit of the
  same model with the held elements fixed by the map. The small fixture's
  selectivity is external, so `par_sel` does not move there: these check
  layout and records only;
* Opakapaka, its own `par_sel` map (levels 3 and 2 free first) and a
  shared-level map (levels 3 and 1 free first), each with unequal and
  equal starts: phase 1's passes, `par`, `active` and bounds identical to
  the manual one-phase fit of the phase-1 model;
* KKT: `rdev_y[2]` free alone in phase 1, held in a bound interval at 0.3,
  recorded as `rdev_y[2]`; and the helper's `labels` directly.
* Against the old code (`b5b00a9`'s R files with the new tests): all four
  new test blocks fail; the Opakapaka equal-start cases fail on the
  identity of phase 1's `par` with the manual fit (2 of 49 elements
  swapped), the unequal-start ones with the layout error.

Verification at `2647a77` (base `3ce4743`):
* `devtools::document()`: no change.
* `test-opal-phases.R`: all pass, 0 warnings.
* Full `devtools::test()`: 528 test blocks, 4681 passed, 0 failed,
  0 errors, 4 skipped.
* `R CMD check --no-manual --ignore-vignettes --no-tests`: only the 2
  pre-existing NOTEs.
* Default path vs `3ce4743` (separate libraries): identical `opt`, record
  (minus elapsed) and identity; fn/gr 179/114 and 32/23 on both.
* Pushed after `git fetch` + `merge --ff-only` (fork branch was at
  `b5b00a9`, no outside commits); plain push (fast-forward).

## Hosted results

(pending: upstream CI on the PR)
