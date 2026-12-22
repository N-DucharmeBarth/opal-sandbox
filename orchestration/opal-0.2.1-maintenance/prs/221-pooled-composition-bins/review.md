# Review: #221 pooled composition bins (`221-pooled-composition-bins`)

Pre-PR review of fork branch `221-pooled-composition-bins` at 260652d
(938dbfa, d35f1a1, 260652d) against `upstream/dev` a856731. Reviewer did not
write the code. R 4.6.2 from `shared/setup/install-r-opal.sh`; branch, base
(branch with `R/opal-residuals.R` reverted to a856731) and the cherry-pick onto
`upstream/main` 34e7515 each installed into their own library.

Counts: **0 blocking, 1 should-fix, 3 nits, 3 design questions.**

## Blocking

None.

## Should-fix

### S1. `plot_composition(scale = "auto")` now switches to density for fits with pooled tails; not stated or tested

`R/opal-posterior.R:116-126` (unchanged code, changed input). `auto` picks
`"density"` when bin widths in a row are unequal. Before, pooled native end
bins on a uniform grid had the same width as the inner bins, so `auto` gave
proportions. Now the end bins are wider, so `auto` gives densities.

Verified, reproduced. Native edges 0, 2, 4, 6, 8, `lf_minbin = 2`, `lf_maxbin = 4`,
`plot_composition(fit, "lf")` with the default scale:

* base: y label `Proportion`; bins [2,4], [4,6], [6,8]; values .3, .3, .4
* branch: y label `Density`; bins [0,4], [4,6], [6,8]; values .075, .15, .2

This is arguably the right behaviour, since the bins really are unequal. But
it changes the default plot of every fit with pooled tails, for example the
PR's own Opakapaka `lf_minbin = 5`, `lf_maxbin = 12` example, which the
worker plotted only with `scale = "density"`. The PR text's "Numerical
impact" and the NEWS entry describe only the changed edges. No test pins the
new `auto` choice: the existing legacy test (`test-composition-schemes-reporting.R:94`)
still expects `Proportion` only because both of its pooled bins happen to be
4 wide.

Fix: add one sentence to the NEWS entry and the PR text, e.g. "With
`scale = "auto"`, such plots now show densities, because the pooled end bins
are wider than the others." Add one expectation that `auto` gives `"Density"`
for unequal pooled widths, e.g. in the new test with `minbin = 2`,
`maxbin = 4`, or with the probe above.

## Nits

* N1. `R/opal-residuals.R:125-130`: the legacy fallback still recomputes the
  native prefix (`if (type == "lf") "len" else "wt"`, twice) and the
  start/width defaults that `.opal_composition_native_edges()` already holds.
  That fallback only runs when `n_len`/`n_wt` is missing, so the helper could
  take `bins` and return the slice, or the fallback could reuse a local
  `native`. Cosmetic only.
* N2. `R/opal-residuals.R:196-197` (roxygen of `opal_osa`): the edited line
  is much wider than the surrounding text (the sentence was appended without
  re-wrapping), and so is `man/opal_osa.Rd`. Re-wrap.
* N3. The PR text says "`head`/`tail` in the composition code" is a
  pre-existing NOTE. The legacy branch still calls `tail(bins, 1L)`
  (`R/opal-residuals.R:125,130`), as it did on base, so the claim is right
  and 260652d only avoided adding a new one. No change needed; noted so the
  CI reader doesn't blame the PR for the NOTE.

## Design questions (non-blocking; DESIGN.md §2, 6, 7, 8)

### D1. Worker's open question: `*_tails = "truncate"` (native predictions not pooled, observations pooled)

Verdict: **accept the PR as it is; no code change for 0.2.1.** The pooled
observation is the data the residual and the plot describe, so the plot
should show the observed bin's true extent, which the PR now does. The
mismatch with the unpooled prediction is designed and documented behaviour:
`?prep_wf_data` and CONFIG-SPEC's `tails` row both say "observations are
pooled either way". Under `"truncate"`, the fitted end-bin value is the mass
of the kept bin only, so after division by the pooled width its density
understates the prediction for that extent. Suggest one sentence in
`?plot_composition` (or the NEWS entry) saying so. Whether `"truncate"`
should also drop observed counts outside the kept range is a numerical
change: it needs a contract bump and is a stage 1a decision (the
CONFIG-SPEC `tails` row), not 0.2.1 material. A follow-up issue draft is
optional.

### D2. Custom schemes under `"accumulate"` are the mirror image of D1

`R/composition-schemes.R:181-185`: for custom (non-native) schemes under
`"accumulate"`, the prediction matrix's outer edges extend to the source grid
ends. The predicted end bins are open-ended, while the observed counts, and
now the plot, keep the user's edges. So the PR's "custom schemes unchanged"
claim is correct: they are not pooled by `minbin`/`maxbin`, and the EPO bigeye
generalised schemes (no `minbin`/`maxbin`, default tails) are displayed as
before. But their end-bin densities have the same observed-versus-predicted
extent mismatch as D1, the other way round. This is out of scope here; worth
one line in the follow-up of D1 if one is filed.

### D3. Where pooled extents live (§6 invariant 3 "mappings are data"; §7)

The fix infers pooled display edges in the reporter from `*_native_i` plus
the native grid. That is the right minimal fix for 0.2.1: no contract change,
and stored fits plot correctly. CONFIG-SPEC's `min_size`/`max_size` pool
observed counts for any composition, not only native-grid rows. On the
calendar-time data path (`opal_data()` with explicit `bin_lower`/`bin_upper`),
the native/custom distinction may disappear. The reporter's inference would
then not carry over. Suggest that the stage 1a composition mapping record
each scheme's observed extent (pooled edges) as data next to `*_scheme_edges`,
so that plots, OSA and any future posterior predictive check read the extent
instead of re-deriving it. Nothing in this PR blocks that.

## What I checked and found clean

* **Edge cases (verified with a probe on branch and base, LF and WF, both
  `tails` settings):** lower only (`minbin = 2`, `maxbin = 4`): [0,4], [4,6],
  [6,8]. Upper only (`minbin = 1`, `maxbin = 3`): [0,2], [2,4], [4,8]. One
  bin with everything pooled (`minbin = maxbin = 2`): [0,8]. Neither
  (`minbin = 1`, `maxbin = n`): unchanged, since `full[1]`/`full[n+1]` equal
  the existing edges. Different `minbin`/`maxbin` across three fisheries in
  one call: correct per fishery. Base gave the unpooled edges in every pooled
  case.
* **Scheme path versus legacy row metadata:** `native_i` follows the same
  fishery-grouped flat order as `row_id` (the registry is built on
  `rows[flat_order]`). For data prepared before `native_i` existed, the
  `legacy_native` grid match is kept. The legacy (no-scheme) path marks every
  row pooled, matching `R/likelihoods.R:196-210` and `:334-345`, which pool
  predictions unconditionally there. Legacy edges are now
  `full[c(bins, last + 1)]` instead of `c(lower[bins], upper[last])`. These
  are identical for contiguous grids, which `get_pla()` requires.
* **LF versus WF:** the WF native grid is `wt_lower`/`wt_upper`
  (`R/composition-schemes.R:337-338`). Native WF predictions use the
  legacy wt-grid matrix and are pooled within it, so `full` (the wt grid ends)
  is the right extent.
* **Custom row with the same displayed edges as a native pooled row:** for LF
  the registry deduplicates the two into one scheme, so the row-level
  `native_i` is the right switch, and the new test covers it. For WF the two
  are kept distinct.
* **Likelihood and data untouched:** only `.opal_composition_rows()` changed.
  Its two callers are `plot_composition()` and `opal_osa()`
  (`R/opal-residuals.R:289`). OSA PIT residuals use `observed`/`predicted`
  only, and `bin_lower`/`bin_upper` are passed through to the table. The diff
  touches no likelihood code, prep code, `rebin_matrix()` (#268 safe),
  `R/globals.R`, data, contract or checksums. No tape change, so the
  timing-ab harness is not affected.
* **Density scaling and midpoints:** follow from the new edges (probe above,
  and the new test's density assertions).
* **NA observations:** the change touches no observation values, and the
  per-row handling is the same as before.
* **Other consumers:** in opal, the articles that call
  `plot_composition()`/`opal_osa()` (`assessment-tools.qmd`,
  `opakapaka-fit-review.qmd`) and `dev/vignettes/bet.qmd` use data without
  pooling (`bet.qmd` calls prep with default `minbin`/`maxbin`, and its own
  `len_mid[minbin:maxbin]` plots are therefore unaffected).
  `plot.opal_data()`/`R/plot-opal-data.R` use raw `opal_data` edges, not
  these rows. In the sandbox, no case study, extractor or test calls
  `plot_composition()`, `opal_osa()` or the composition rows. Albacore
  scripts 07/08 pool tails but fit and tabulate only (no composition plots or
  OSA), so they are unaffected.
* **Test integrity (verified):** with `R/opal-residuals.R` reverted to base,
  the reporting file fails in 3 tests with 24 expectations (new test 14/28,
  legacy test 6, native-prepared test 4), as the worker reported. The two
  updated tests changed from unpooled edges to pooled edges and add
  expectations, including the custom rows in the native-prepared test
  staying [12,14], [14,16]. None were weakened. The mocks
  (`local_mocked_bindings`) are test-scoped and nothing leaks.
* **Tests run:** branch: `test-composition-schemes-reporting.R` passes;
  `test-osa-residuals.R` 101/101; `test-composition-schemes-prep.R`
  167/167. `test-assessment-tools.R` had 73 passes and 1 error. The error was
  identical on base: `get_unfished_init` was not found because I attached
  the package with `library()` instead of `load_all()`. It is an artefact of
  my harness, not the PR. I did not rerun the full suite or `R CMD check`
  (the worker's numbers stand).
* **Cherry-pick onto `upstream/main` 34e7515:** all three commits apply
  cleanly. There, `test-composition-schemes-reporting.R` passes 170/170,
  `test-osa-residuals.R` 101/101 and `test-composition-schemes-prep.R`
  167/167.
* **Docs:** `?plot_composition` and `?opal_osa` match the behaviour (but see
  S1 and N2).
