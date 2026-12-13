# Handoff: opal 0.2.1 maintenance -> milestone 1 (wave 2 orchestrator)

From the 0.2.1 maintenance orchestrator, 2026-12-13. This job is closed;
this file is the full handoff. STATUS.md beside it has the log.

## State of the repositories

- Upstream `main`: release merge `e02006d` (PR #278), tag and GitHub release
  `v0.2.1` on it. DESCRIPTION version 0.2.1.
- Upstream `dev`: `3efc6f8` (PR #280 merged `main` into `dev`); the fork's
  `dev` is fast-forwarded to it. `dev` contains everything on `main`, so the
  next release PR from `dev` will not conflict with the 0.2.1 commits.
- Model contract unchanged: `opal_model_contract_v6`.
- Milestone "0.2.1 maintenance": closed issues only (11/11).

## What 0.2.1 changed (files your workers may touch)

PRs into `dev`: #260 (#232), #266 (#222/#224), #269 (#221), #271 (#267),
#272 (#226/#265), #275 (#220/#225/#227), #276 (#261).

Files: `.github/workflows/render-rmarkdown.yaml`, `R/growth.R`,
`R/opal-compare.R`, `R/opal-fit.R`, `R/opal-lifecycle.R`,
`R/opal-multistart.R`, `R/opal-object.R`, `R/opal-phases.R`,
`R/opal-posterior.R`, `R/opal-residuals.R`, `R/parameters.R`,
`data-raw/generate-opaka-quickstart-fit.R`, the matching `man/` pages,
tests (`test-composition-schemes-reporting.R`, `test-growth.R`,
`test-makeadfun-args-reserved.R` (new), `test-opal-compare.R`,
`test-random-effect-validation.R`), `vignettes/opakapaka-fit-review.qmd`,
`vignettes/phased-estimation.qmd`, `NEWS.md`, `README.Rmd/.md`.

Behaviour that milestone 1 code must keep or build on:

- Random effects (#232, #261, #267): the runtime of an unfitted object runs
  a start check at the configured random effects (failure reported with its
  cause, retried once after `gc()`); rebuilds of stored fits and refit
  runtimes do not run it. A refit and `opal_attach_fit()` start the inner
  optimisation from the configured random effects, never the old fit's.
  `.opal_runtime_reset_random()` restores the runtime's construction state.
  Runtime constructor modes: stored fit (evaluate and compare), unfitted
  (start check), refit (no evaluation). `.opal_fit_empty()` (R/opal-object.R)
  is the empty fit list used by `opal_obj()`, `opal_update()` and
  `.opal_obj_unfitted()`.
- `makeadfun_args` (#265): `intern = TRUE`, `ADreport = TRUE`, non-NULL
  `integrate`/`profile` are rejected, also under abbreviated names, at
  `opal_obj()`/`opal_fit()` and on read, save and update. New configuration
  code that passes `makeadfun_args` through must keep this check.
- Cessation growth (#222/#224): default `log_SD1`/`log_SD2` come from the
  cessation curve at `A1`/`A2` via `log_CV1`/`log_CV2`; `A2 <= A1` or
  `L2 <= L1` errors. Per-partition SD defaults and a better default
  cessation start (D1/D3) were left to #246 (comment posted there); a docs
  note covers fixed SDs depending on the starting curve (D2).
- Compositions (#221): `.opal_composition_native_edges()` gives pooled
  `minbin`/`maxbin` end bins their pooled edges (to the native grid ends) in
  `plot_composition()` and `opal_osa()`; `scale = "auto"` picks density when
  a row's bin widths differ or a fishery-year has several schemes.
  `rebin_matrix()` (R/rebin.R) signature and behaviour unchanged (your #241
  uses it). #243's comment about observed extent was posted on #243.
- `opal_compare()`/`opal_phase_records()` accept a numeric `elapsed` (#226).
- Articles: `phased-estimation` starts its random-effect fit from the
  fixed-effect estimates with the deviations at 0; `opakapaka-fit-review`
  generates its jitter count and no longer assumes two passing minima.

## Open issues for you

- **#281, milestone "Stage 1b: new engine"**: phased fits with random
  effects. Option 1 is the user's choice: random effects estimated as
  penalised fixed effects in earlier phases (hyperparameters held), random
  effects (Laplace) in the last phase with the inner start at phase K-1's
  values; refits start from the configured random effects (a refit is a
  first fit from `start`). Option 2 (Laplace in every phase) is recorded as
  the alternative. Code: R/opal-phases.R (`.opal_phase_sets()` rule,
  `.opal_phase_parameters()`), article "Random effects" section.
  **For stage 1a:** if CONFIG-SPEC covers phases or which parameters are
  random, reserve what option 1 needs so #281 does not force a format change.
- **Milestone "0.2.2 maintenance"**: #270 (runtime cache eviction), #274
  (Newton dropout in the start check, runner dependent), #279 (redundant
  start evaluations; the read-time `makeadfun_args` error has no recovery
  helper). No worker started. Fix files overlap R/opal-object.R and
  R/opal-fit.R; sequence with milestone 1 work on those files.
- **#246**: the D1/D3 comment from #266 (cessation SD defaults per
  partition group; default cessation start).

## DESIGN.md notes to take in (§6/§7)

1. Refit definition: a refit is a first fit from `start` (with phases once
   #281 lands).
2. The random-effect start check runs only when an unfitted object is first
   built; stored-fit rebuilds and refits skip it.
3. (#261 review D3) No benchmark or case study refits a random-effect
   object; consider a smoke-timing case for `opal_multistart()` on a fitted
   random-effect object with stage 5.

## Process lessons

- Release by cherry-picking `dev` merges (`-m 1 -x`) onto a branch from
  `main`; tag the PR's merge commit SHA, not `main`'s tip; then merge `main`
  back into `dev` (one expected conflict: generated lines in an article).
- Two independent release reviews plus Copilot: Copilot still found a NEWS
  overstatement; check NEWS wording against the roxygen.
- Newton dropout in the start check depends on the CI runner's CPU type;
  pkgdown can fail on random-effect article chunks for that reason.
- Haiku monitors can stall on a send_message permission prompt; ask for
  the result in the final reply only and read it with list_events.
- The user reviews PRs with Copilot; replies are posted with
  `gh api .../pulls/<n>/comments/<id>/replies` and end with the footer.

## Optional user clean-up

Merged 0.2.1 branches still on the fork (220-225-227-ci-dev-article,
226-elapsed-makeadfun-args, 261-refit-inner-start, release-0.2.1,
main-into-dev-0.2.1; the others are already deleted) can be deleted with the
N-DucharmeBarth account; not yet done.
