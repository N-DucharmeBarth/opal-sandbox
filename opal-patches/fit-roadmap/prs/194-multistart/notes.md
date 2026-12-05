# #194 `opal_multistart()`: notes

* Fork branch: `N-DucharmeBarth/opal@194-multistart`
* Upstream PR: N-DucharmeBarth-NOAA/opal#203, merged into `dev` as `3ce4743`
  (merge commit; includes `45ee5bc` and `9a27849`). Completes #190.
* Base: `cb21045` (upstream `dev`, merge of #205 = #182; contains #204 = #183,
  #197 = #181, #202 = #193, #195, #200, #185)
* Head: `9a27849b3c7fed54be9bf335c5f175f78a080488` (two commits: `45ee5bc` the change, `9a27849`
  the review fix). Earlier heads: `a17dfbc` (on `ca00631`), `59502d4` (backup on old
  #193), `c520116` (on `f47eb4b`; PR #203 opened at it), `6792746` (on `7e6b5cf`).
* Issue text from `opal-patches/multistart-jitter/issue-draft-J2-multistart.md`
  and `issue-draft-multistart-jitter.md` (upstream issue API refused in this
  session).

## For track Y (IO yellowfin, #191/#192)

Observations from the Opakapaka quickstart, this container (R 4.6.2,
OpenBLAS 0.3.34). They are not IO yellowfin results.

* **Use Newton steps.** Two `nlminb()` passes leave a max gradient of
  1e-3 to 1e-2, which fails `opal_check()`. With `newton_steps = 5L` every
  start passed, with gradient 3e-12 to 2e-11. Without them, most starts
  fail the check, so `fit` falls back to the lowest converged fit and
  `check_passed` says little.
* **Grouping tolerance.** The two Opakapaka minima are 0.743 apart. End
  points within a minimum differed by about 1e-8 in objective even without
  Newton steps (two passes: 1832.4121283811, ...3875, ...3907 across CPUs
  and starts), and less with them. So the default `tolerance = 1e-4`
  separates them with a wide margin. IO yellowfin's minima may be much
  closer; look at the `delta` column before trusting the grouping. A `summarise()` column (e.g. `log_B0`) with `summarise_tolerance`
  helps tell apart minima with near-equal objectives.
* **What the minima differ in.** The Opakapaka minima differ mostly in one
  selectivity parameter (`par_sel[1]` -2.76 vs -2.18). A summary of the
  selectivity parameters, not only B0 or depletion, may show IO yellowfin
  minima more clearly.
* **Timing.** About 2 s per start (2 passes plus Newton) here; the
  multi-start adds no overhead beyond the fits. `table$elapsed` records it.
  On hosted runners, where `nlminb()` stops depends on the CPU (see the
  CPU-diagnostic notes in `opal-patches/openblas-cooperlake-chol/`), so the
  start-to-minimum assignment, and counts per minimum, can differ between
  runners for borderline starts. Record the CPU with the results.
* **Hosted-runner Hessian fault.** OpenBLAS 0.3.20 with "Cooperlake" kernels
  (Xeon 6973P-C on ubuntu-22.04) made `chol()` reject positive-definite
  Hessians. #200 (`chol()` confirmed by `eigen()`) is merged, so
  `opal_check()` and the Newton polish should now be robust to it.
  `OPENBLAS_CORETYPE=Haswell` gave a correct `chol()` on every runner CPU
  tested, if a runner still misbehaves.
* **Warnings are recorded, not shown.** `nlminb()`'s "NA/NaN function
  evaluation" appears in `table$warning` for most Opakapaka starts and is
  harmless there. A failed `opal_check()` warning also lands in
  `table$warning`, so look at `check_passed`.
* **`summarise()` names** must not clash with output columns (`objective`,
  `delta`, `n_starts`, etc.; see `?opal_multistart`).
* **Seeds.** `opal_jitter(seed = )` restores the caller's `.Random.seed`;
  under `RNGkind(normal.kind = "Box-Muller")` it warns, because the cached
  normal is not restored.
* **`keep = "all"`** holds every fit in memory. For many IO yellowfin starts,
  `keep = "minima"` keeps one fit per minimum.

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

## Rebase onto `cb21045` (after #182 merged)

* Both commits rebased and kept separate (`14c9025` → `45ee5bc`,
  `a17dfbc` → `9a27849`). Conflict in `NEWS.md` only; kept all entries,
  #194 above #182. `document()` is a no-op.
* Opakapaka example unchanged (2 minima, selected `jitter_2`). Full
  `devtools::test()`: 0 failed, 0 errors, 4 skipped, 4408 passed.
  `R CMD check` skipped for this NEWS-only rebase; the last one, on
  `a17dfbc`, showed only the 2 NOTEs already on `dev`.

## Review fix `a17dfbc` (Copilot on PR #203; user's decision: fix both)

* (1) A `summarise()` name equal to an output column (e.g. `objective`)
  replaced that column in `table` and could change grouping and selection.
  Now `.opal_multistart_reserved_names` lists every column of `table` and
  `minima`, defined once; `.opal_multistart_check_summary()` errors with the
  clashing names on each summary as soon as it is returned (before any
  grouping or selection). Duplicate summary names are also an error. The
  reserved names are listed in `@param summarise`.
* (2) The zero-row `minima`, when no fit converges, dropped the summary
  columns. It now keeps them (numeric, zero rows, same order).
* Tests: summaries named `objective`, `delta` (with another name) or
  `n_starts`, or with duplicate names, error. With no converged fit,
  `minima` has zero rows and the same names and column types as the
  non-empty case.
* Verification: `document()` updates only `man/opal_multistart.Rd`
  (committed). Opakapaka example: same 2 minima, selected `jitter_2`.
  Full `devtools::test()`: 0 failed, 0 errors, 4 skipped, 4395 passed.
  `R CMD check`: only the 2 NOTEs already on `dev`, none about the new
  code.

## Rebase onto `ca00631` (after #183 merged)

* Conflict in `NEWS.md` only; kept all entries, #194 above #183.
  `document()` is a no-op.
* #183 adds `max_gradient_kkt` and `kkt_masked` to `opal_check()`'s metrics.
  `max_gradient` and `positive_hessian`, the metrics the table reads, are
  still scalars, so the table is unchanged: same columns, numeric and
  logical types.
* Opakapaka example: same 2 minima (1831.6690 × 2, 1832.4121 × 6), selected
  `jitter_2`, every start label recorded.
* Full `devtools::test()`: 0 failed, 0 errors, 4 skipped, 4384 passed.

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
