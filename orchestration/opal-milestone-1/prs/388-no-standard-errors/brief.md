# Brief: #388, say when a fit has no (valid) standard errors

Issue text: `replication/issue-draft-silent-na-se.md`. User, 2026-12-24: start now. Small PR, stage 1a; no change to fits. Read `CLAUDE.md`, `opal-patches/ORCHESTRATION.md`, opal's CONTRIBUTING, `CONFIG-SPEC.md` at `opal_estimates()` (lines ~1695 to 1780, 2734).

Fork `N-DucharmeBarth/opal`, branch `388-no-standard-errors` from `upstream/dev` 59bd47ab. Never write to upstream, open no PR.

**The problem is wider than the issue says.** `opal_estimates()` (`R/opal-estimates.R`) suppresses the warnings of `sdreport()`, turns an error into `NULL`, and does not look at `pdHess`. With a Hessian that is not positive definite but can be inverted, `sdreport()` returns ordinary-looking standard errors for some parameters and `NaN` for others (`nonpd-example.R` here: 0.52, 0.62, NaN with eigenvalues 4.4, 1.7, -0.4). None of them means anything, because the point is not a minimum. The issue's sentence "when only some are `NA` ... the existing behaviour is enough" does not hold in that case.

**Change**
1. One classed message (`opal_estimates_*`, listed in CONFIG-SPEC as its neighbours) when standard errors were asked for (computed or given `sdreport`) and
   * the Hessian is not positive definite, or
   * `sdreport()` failed, or gave no finite value.
   It says which, how many are missing, and points to `opal_check()`. Quiet with `sdreport = FALSE`, for a fit with nothing estimated, and for a good fit with a single `NA` (the swordfish width).
2. Parameters held at a bound: `opal_check()` tests the Hessian of the free parameters only. Do not call a fit that passes `opal_check()` "not positive definite"; reuse its rule and its test (`.opal_hessian_pd()`, which also handles a failing `chol()` on some BLAS builds) as far as possible without computing the Hessian twice. Say in the notes what happens to the standard errors of the free parameters when one is at a bound.
3. Random effects: the same rule for the fixed-effect Hessian; say in the notes what you found.
4. `summary()` has no standard errors today. Do not add a computation to it; if the stored check already says the Hessian is not positive definite, see whether it is shown, and report.
5. **Open, for the user: should opal blank all standard errors when the Hessian is not positive definite?** Leave the values as they are for now, write the code so that the choice is one line, and measure: for the bundled fits and models that can reach this state (unconverged fits, a flat or redundant parameter, a parameter at a bound, random effects), how often are some standard errors finite, and how do they compare with those at the proper optimum? A small table in `notes.md`. Send me this table as soon as you have it.

**Tests** (each must fail without the change): indefinite but invertible Hessian; singular; failing `sdreport()`; given `sdreport`; parameter at a bound with a good free Hessian (quiet); good fit (quiet); `sdreport = FALSE` (quiet). Small models; the file under 60 s. Test integrity comes before speed: change no existing expectation.

Other open branches: `stage-1a-cleanup` gives `*_at_bounds` warnings a class in `R/opal-lifecycle.R`; `tmp-379-on-dev` and `298-engine-inputs` also edit `CONFIG-SPEC.md`. Keep edits there small.

**Checks:** affected files, full suite once in two parallel parts, R CMD check, help built with roxygen. NEWS entry in the PR draft.

**Deliver** here on your sandbox branch: `notes.md`, `pr-draft.md` (first line `# <title>`, blank line, template headings, "Closes #388", attribution lines from your session, no model names). Final message to the parent: head, counts, the table of point 5, open points.

**Point 5, user's direction 2026-12-24:** no standard errors when they are not valid: all `NA` with the message, written in the help and CONFIG-SPEC. The table is still wanted. A parameter at a bound (free Hessian positive definite, full one not) is reported before it is settled.

**Bound case, decided by the user 2026-12-24: blank everything.** A parameter held at a bound (`opal_check()`'s rule) blanks all standard errors; the message names it and says to fix it at that value and refit. No recalculation by opal.
