# 187-phases-random: notes

* Issue: #187 (part of #184), from the sandbox drafts
  (`opal-patches/phased-estimation/issue-draft-P3-random-effects-last-phase.md`,
  `issue-draft-phased-estimation.md`); upstream `gh api` is refused here.
* Fork branch: `187-phases-random`
* Upstream PR: #208 (opened at `14745d7`)
* Base: `a01ff39f0ca6a7faad3d0582b29e296cacbc265e` = upstream `dev` tip (merge of #206, #186)
* Head: `f206f36338ceb29cb2363159895cb27ace4ba78a` (three commits: `a0a1d37` feature, `14745d7` doc correction, `f206f36` review fix; first pushed as `a0a1d37`)

## Commit

`a0a1d37` Phases: random effects in the last phase only (#187)

* `R/opal-lifecycle.R`: removes #186's error for phased random-effect
  models; `.opal_optimise_attach()` fills the last phase's gradient fields
  from the final-point gradient when they are NULL (random effects), after
  checking the last phase's `par` is the final `opt$par`; verbose names the
  integrated random effects on the last phase's line.
* `R/opal-phases.R`: `.opal_phase_active()` gains `random` and leaves the
  random-effect parameters out of the active layout (RTMB's `object$par`
  does not contain them); `.opal_phase_parameters()` starts each earlier
  phase from the fixed effects at the running point and the random effects
  at the object's values (`.opal_fit_or(x$fit$parameters, x$parameters)`);
  `.opal_phase_last_record()` skips the second (Laplace) gradient for
  random-effect fits.
* `R/opal-fit.R`, `R/opal-object.R` docs; `man/`; NEWS.
* `tests/testthat/test-opal-phases.R`: the "refused" test replaced by two
  test blocks.

## Design (reported early; the user accepted 1-6 and chose documentation
## only for the hyperparameter point, 2026-12-05)

1. Earlier phases: random effects mapped NA on a fixed-effect tape, held at
   the object's values (starting values, or a fitted object's). Found while
   testing: the runtime's `last.par` is not the starting values (building
   the runtime runs a Laplace evaluation, moving the random effects to
   their inner optimum), so the phase start is built explicitly. The
   earlier phases' objectives are joint objectives at the held random
   effects, not comparable with the last phase's Laplace objective
   (documented).
2. Hyperparameters (e.g. `log_sigma_r`): documentation only. Put them in
   the last phase with their random effects; #188's vignette will repeat
   it.
3. Last phase: the object's tape with its random effects; existing passes,
   polish (#178: warning, `random_effects`, no steps), attach, check.
4. Records: `par`/`active` cover the fixed effects (like `opt$par`);
   `free` names include the random parameters in the last phase; `n_free`
   counts fixed effects.
5. Last phase's gradient fields from the final-point gradient (same point;
   avoids a second Laplace gradient). Fixed-effect fits unchanged.
6. verbose: "phase K/K: all N parameters free (random effects rdev_y
   integrated out)".

## Local verification (R 4.6.2, RTMB 2.0)

* `devtools::document()`: man committed, then clean.
* `test-opal-phases.R`: all pass, 0 warnings. New: small random fixture
  (`rdev_y` random, `log_B0` fixed) two-phase fit equals the one-phase
  random-effects fit (objective 1e-6, `opt$par`, `rdev_y` modes 1e-4, same
  check result, same target identity); phase 1's passes and objective
  identical to a fit with `rdev_y` fixed at its starting values by the
  map; `par`/`active` invariants; last phase's gradient fields equal the
  final point's; verbose lines; early random effects still refused; one
  phase (`list()`) identical to unphased incl. record; `newton_steps` with
  phases (warning, `random_effects`, 0 steps, last phase recorded);
  `start` with phases.
* Opakapaka with `random = "rdev_y"` (manual run, not a test: ~45 s per
  fit): `par_sel` and `rdev_y` in phase 2, phased 1878.66766611 vs
  one-phase 1878.66766612.
* Full `devtools::test()`: 529 test blocks, 4731 passed, 0 failed,
  0 errors, 4 skipped.
* `R CMD check --no-manual --ignore-vignettes --no-tests`: only the 2
  pre-existing NOTEs.
* Against base `a01ff39` (separate libraries, Opakapaka): default fit
  identical `opt`, record (minus elapsed, so incl. evaluation counts) and
  identity; fixed-effect two-phase fit (`par_sel`, `rdev_y` in phase 2,
  `newton_steps = 5`) identical `opt` and record incl. every phase entry
  (minus elapsed), objective 1832.4121283811307 on both.
* No vignette touched. Tree clean at push.

## Doc correction (14745d7, 2026-12-05)

Found while timing #188's example: the hyperparameter note said that
`log_sigma_r`, estimated in an earlier phase against held zero deviations, is
"pulled towards its bounds". In opal it is also informed by the recruitment
bias correction (`exp(rdev - sigma_r^2 / 2)`) and the fixed-effect
`init_rdev_a` penalty: on Opakapaka (`rdev_y` random, `log_sigma_r` freed and
put in phase 1) sigma_r went 0.52 -> 0.42 in phase 1 (bound 0.1), and the
final fit was the same as with `log_sigma_r` in the last phase (1863.91,
sigma_r 0.3038; ~65 s per fit). The note now says what such a parameter is
estimated from, and that it goes to its lower bound only when nothing else
informs it. Doc only: `man/opal_fit.Rd` regenerated, no code change. Pushed
after fetch + ff-only (fast-forward).

## Copilot review of PR #208 (f206f36, 2026-12-05)

1. *Attachment re-solves the random effects on a fresh tape* — not a phase
   bug: every random-effect fit (one-phase too) attaches through
   `opal_attach_fit()`, which re-solves the inner problem at `opt$par`.
   Opakapaka (`rdev_y` random): attached vs optimiser-tape random effects
   max |diff| 1.7e-11 (one phase) and 1.71e-11 (phased), objectives
   identical. Regression test added (phased small fixture, within 1e-8).
2. *Laplace runtime checked before phase 1* — shared design:
   `opal_build()` / `.opal_obj_make_runtime()` checks the initial objective
   and gradient for every fit. Not changed.
3. *Tied random effects held at different values* — real: RTMB starts a
   shared level at the mean of its entries' starts; the earlier phases held
   each entry's own value. Fixed in `.opal_phase_parameters()` (level mean
   via `stats::ave()`; map-fixed entries unchanged). Test reproduces it on
   `14745d7` and passes on `f206f36`.

Verification at `f206f36`: full `devtools::test()` 4737 passed, 0 failed,
0 errors, 4 skipped; `R CMD check` only the 2 pre-existing NOTEs; vs
`a01ff39`: default and fixed-effect two-phase Opakapaka fits identical
(opt, records minus elapsed, counts, identity). Pushed after fetch +
ff-only (fast-forward).

## Hosted results

(pending: upstream CI on the PR)
