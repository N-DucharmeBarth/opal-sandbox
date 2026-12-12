Composition plots and OSA tables keep pooled minbin/maxbin tail boundaries (#221)

Closes #221.

## Problem

Native composition rows can pool their tails with `minbin`/`maxbin`: the
observed counts of bins `1..minbin` go into bin `minbin` and those of
`maxbin..n` into bin `maxbin`, and the predictions are pooled the same way.
`.opal_composition_rows()`, which builds the rows behind `plot_composition()`
and the `opal_osa()` residual table, gave those end bins their unpooled
edges. Plotted midpoints and segments were wrong, densities divided the
pooled proportion by the unpooled width, and the residual table's
`bin_lower`/`bin_upper` were wrong. In the issue's example (edges 0, 2, 4,
6, 8, bins 2-3 kept) the bins are [0, 4] and [4, 8] but were shown as
[2, 4] and [4, 6].

## Change

* `.opal_composition_rows()` (R/opal-residuals.R): for rows on the native
  grid with pooled tails, the first bin's lower edge and the last bin's
  upper edge become the ends of the native grid (length grid for LF, native
  weight grid for WF). This covers both bin schemes:
  * the composition-scheme path: rows with `*_native_i` TRUE (or, for data
    prepared before `*_native_i` existed, rows that match the native grid
    as before);
  * the legacy row metadata (no schemes): every row.

  Bin indices are unchanged (`minbin..maxbin`). Custom-scheme rows (any
  observed edges other than the full native grid, e.g. the generalised size
  compositions of the EPO bigeye case study) are not pooled by
  `minbin`/`maxbin` and are unchanged, even when their displayed edges
  equal a native pooled row's (the test covers this).
* New internal helper `.opal_composition_native_edges()`.
* `?plot_composition` and `?opal_osa` say that pooled end bins extend to the
  ends of the native grid.

Prepared data (`*_scheme_edges`, `*_rebin_s`, observations) are unchanged,
so stored fits and data objects plot correctly without re-preparation, and
there is no contract change.

## Numerical impact

None on any fit. `.opal_composition_rows()` is used only by
`plot_composition()` and `opal_osa()`; the model and likelihoods do not read
it. On the Opakapaka quickstart model with LF tails pooled (`lf_minbin = 5`,
`lf_maxbin = 12`), base and branch give identical objective, `lf_nll`,
`lf_scheme_edges` and OSA residuals; only the end bins' `bin_lower`/
`bin_upper` in the plot and residual tables change (25-30 -> 5-30 and
60-65 -> 60-90).

No bundled data set pools tails (all have `minbin = 1`, `maxbin = n`), so
no article plot changes: the plot data of the `assessment-tools` examples
are identical on base and branch.

## Verification

* New test in `test-composition-schemes-reporting.R`, the issue's 0-2-4-6-8
  example, for LF and WF: prepared with `prep_lf_data()`/`prep_wf_data()`
  (one native pooled row and one custom row with the same displayed edges),
  checked through `.opal_composition_rows()`, `plot_composition()` (density
  midpoints and widths) and the same rows as legacy row metadata. Two
  existing tests that encoded the unpooled edges were updated.
  With the change reverted, 24 expectations in 3 tests fail (14 of 28 in
  the new test).
* Full test suite: 0 failures, 8649 passes.
* `R CMD check --no-manual --ignore-vignettes`: 0 errors, 0 warnings, 2 notes,
  both there before this change (`.renvignore`; `head`/`tail` in the
  composition code).
* All three commits cherry-pick cleanly onto `main` (34e7515);
  `test-composition-schemes-reporting.R` passes there (170 expectations).

Timing: no tape change; plotting and OSA only.

## NEWS

```
## Bug fixes

* `plot_composition()` and the `opal_osa()` residual table now show
  composition end bins that pool native tails with `minbin`/`maxbin` with
  their pooled boundaries, out to the ends of the native grid. Before,
  they used the unpooled bin edges, so midpoints, bin extents and
  densities of those bins were wrong. Fits and likelihoods are unchanged
  (#221).
```

This fix is self-contained and cherry-picks cleanly onto `main` (v0.2.0)
for 0.2.1.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2GBeXszpCnDgwyduJs
