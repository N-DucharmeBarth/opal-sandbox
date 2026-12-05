# #194 `opal_multistart()`: notes

* Fork branch: `N-DucharmeBarth/opal@194-multistart`
* Upstream PR: N-DucharmeBarth-NOAA/opal#203
* Base: `7e6b5cf` (upstream `dev`, merge of #197 = #181; contains #202 = #193,
  #195, #200, #185)
* Head: `6792746508a458e061c24d4f008881952a551aea` (one commit). Earlier heads: `59502d4` (backup on old
  #193), `c520116` (on `f47eb4b`; PR #203 opened at it).
* Issue text from `opal-patches/multistart-jitter/issue-draft-J2-multistart.md`
  and `issue-draft-multistart-jitter.md` (upstream issue API refused in this
  session).

## Design choices (for review)

* `verbose`: one line per start at `>= 1`; each fit runs at `verbose - 1`, so
  `opal_fit()`'s per-pass lines appear only at `2`.
* Only converged fits (`nlminb()` code 0) are grouped into minima; errored
  and non-converged fits have `minimum = NA` and are never selected.
* Grouping is greedy from the lowest objective against each minimum's
  representative (lowest objective in it); `tolerance` is absolute;
  `summarise_tolerance` (relative) is an extra argument, the issue's "within
  a relative tolerance, if given".
* `fit`: lowest objective passing `opal_check()`, else lowest converged, else
  `NULL` with a warning. `settings$selected` names its start.
* Warnings from each fit (e.g. a failed check, `nlminb()` NA/NaN) are muffled
  and recorded in `table$warning`.
* `...` cannot set `start`, `verbose` or `data`. Note that R partially
  matches `start =` to the `starts` argument, so the check tests `data`.

## Draft test changed: the two-minimum finding (#199)

The issue draft said the jittered Opakapaka starts reach one minimum. They
reach two (jitters 1-2 at 1831.669, the rest at 1832.412; both pass
`opal_check()` with Newton steps). The test checks grouping consistency
instead. The finding is issue #199.

## Rebase onto `7e6b5cf` (after #181 merged)

* Conflict in `NEWS.md` only; kept all entries, #194 above #181.
  `document()` is a no-op.
* #181 passes the optimisation record through
  `opal_attach_fit(diagnostics =)` instead of writing it after attaching.
  The record is stored in the same place, so `opal_multistart()` needs no
  change: its table reads `fit$opt` and `validation$fit`, and the start
  label is still at `fit$diagnostics$optimisation$start$label`.
* Opakapaka example (8 starts, seed 174, `newton_steps = 5L`, `keep =
  "all"`): same 2 minima (1831.6690 × 2, 1832.4121 × 6), selected
  `jitter_2`. Every fit's start label equals its name. The selected fit's
  record has `n_passes`, `passes`, `newton` and `start`.
* Full `devtools::test()`: 0 failed, 0 errors, 4 skipped, 4354 passed. `R CMD check
  --no-manual --ignore-vignettes`: 2 NOTEs, both already on `dev`.

## Local verification on `f47eb4b` (R 4.6.2, roxygen2 8.1.1)

* Rebase from `1351b12` (old #193) onto `f47eb4b`: no conflicts.
  `document()` is a no-op. `git diff upstream/dev` holds only #194's
  changes: NAMESPACE, NEWS, `R/opal-multistart.R`, `_pkgdown.yml`, `man/`
  (`opal_multistart.Rd` plus one family link per page), and
  `tests/testthat/test-multistart.R`.
* Default path: the Opakapaka quickstart (`opal_fit(x)` and
  `newton_steps = 5L`) at `verbose` 0, 1 and 2 is `identical()` to
  `f47eb4b` (each installed in its own library).
* `opal_multistart(x, opal_jitter(x, n = 7L, seed = 174L), newton_steps = 5L,
  summarise = log_B0)`: 8 starts, 2 minima (1831.6690 × 2,
  1832.4121 × 6, delta 0.743), all converged and passing the check, max
  gradient 3e-12 to 1.7e-11, about 2 s per start. Selected: `jitter_2`
  (output in the PR draft).
* `opal_check()` after #200 still reports `max_gradient` and
  `positive_hessian`, the metrics the table reads.
* Full `devtools::test()`: 0 failed, 0 errors, 4 skipped, 4336 passed.
* `R CMD check --no-manual --ignore-vignettes`: 2 NOTEs, both already on
  `dev`; none mention the new code.

## Hosted results

(to fill once the PR is open)
