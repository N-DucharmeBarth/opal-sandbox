# #221 pooled composition bins: worker notes

Fork branch `221-pooled-composition-bins`, head e351723 (938dbfa fix + tests,
d35f1a1 docs, 260652d `tail()` -> indexing in the new helper, 1f80f58
review round, e351723 Copilot doc fix), base upstream `dev` a856731. PR text: `pr-draft.md`.

## Where the edges were lost

* `.opal_composition_rows()` (R/opal-residuals.R) is the only builder of
  composition plot/diagnostic rows; its only users are `plot_composition()`
  (R/opal-posterior.R) and `.opal_residual_result()` (`opal_osa()`). No other
  plot or report reads composition bin edges (grep of `bin_lower`, `_mid`,
  `obs_flat`, `_pred`).
* Scheme path: `.opal_composition_registry()` stores native rows' edges as
  `edges[minbin:(maxbin + 1)]`, i.e. unpooled (docs and tests in
  test-composition-schemes-prep.R pin this, e.g. `list(c(2, 4, 6))`).
  Legacy path: `c(lower[bins], upper[last bin])`, also unpooled.
* Observed native counts are always pooled (`.opal_pool_composition()`;
  "Prediction tail policy does not change observed native min/max count
  pooling"); predictions are pooled under `"accumulate"` and the legacy
  likelihood. So the observed bins are [grid start, edge minbin+1] and
  [edge maxbin, grid end].

## Decision (default; no early message sent)

Fix in `.opal_composition_rows()` only, not in the registry
(`*_scheme_edges`). Reasons: data/likelihood untouched by construction, no
contract change, stored fits and data plot correctly without re-preparing,
and the registry deduplicates a native pooled row with a custom row of the
same displayed edges (same LF operator), so the pooled edges must come from
the row-level `*_native_i`, not from the scheme. Not touched:
`plot.opal_data()`/R/plot-opal-data.R, config files, R/opal-object.R,
`rebin_matrix()`.

Open point (not changed): under `*_tails = "truncate"`, native predictions
are not pooled while observations are, so the pooled observed end bin is
compared with an unpooled prediction. Pre-existing, documented behaviour
("Prediction tail policy does not change observed native min/max count
pooling"); the plot now shows the observed bin's true extent.

## Likelihood unaffected

`compare.R` here (run with the base worktree and the branch): Opakapaka
quickstart inputs, LF re-prepared from `opaka_lf` with `lf_minbin = 5`,
`lf_maxbin = 12` (82 native rows), fitted with each tree. Identical:
objective (1223.427), `lf_nll`, `lf_scheme_edges`, all OSA residual columns
except `bin_lower`/`bin_upper`, and the plot data of the two
`assessment-tools` article examples. Fishery 1, first row: bin 5 was
25-30, now 5-30; bin 12 was 60-65, now 60-90; densities divided by 25 and
30 instead of 5.

PNGs: `before.png`, `after.png` (fishery 1, first six years, density).

## Articles

No bundled data set pools tails (`minbin = 1`, `maxbin = n` for io_yft,
opal_baseline; opaka and the example have no pooling), so no article's
composition plot changes; checked by identical plot data for the
`assessment-tools.qmd` examples (the only `plot_composition()` calls in
articles besides `opakapaka-fit-review.qmd`, whose data also do not pool).
Not rendered for that reason.

## Verification

* Tests: new test fails 14/28 expectations with the R change reverted; two
  updated tests fail 6 and 4 (they had encoded the unpooled edges).
* Full suite on 938dbfa: 0 failures, 0 errors, 8649 passes (d35f1a1 adds only
  roxygen text).
* `R CMD check --no-manual --ignore-vignettes` on d35f1a1: Status 2 NOTEs
  (`.renvignore`; undeclared `head`/`tail`), both pre-existing; the new
  helper added one `tail` entry, removed in 260652d (findGlobals clean;
  reporting tests 170/170).
* Cherry-pick of all three commits onto upstream `main` 34e7515: clean; reporting tests 170/170.
* Timing: no tape or model change.
* EPO bigeye: its generalised size compositions are custom schemes (not
  pooled by minbin/maxbin) and its config sets no minbin/maxbin:
  unaffected.

## Review round (review.md on claude/opal-0.2.1-maintenance-221-review)

1f80f58: S1 `"auto"` switches to density with pooled tails: stated in PR
text and NEWS, test expectations (Proportion for equal pooled widths,
Density for [0,4],[4,6],[6,8]). D1: kept; one sentence in
`?plot_composition` on `"truncate"` end bins. N1: legacy fallback now calls
`.opal_composition_native_edges(data, type, n = last bin)` (no duplicated
prefix/start/width, no `tail()` there). N2: `opal_osa` roxygen re-wrapped,
man regenerated. Reporting tests 176/176; OSA/composition test files 444
expectations, 0 failures; full suite 0 failures (8655 passes). All four
commits cherry-pick onto main 34e7515, reporting tests 176/176 there.

## Copilot round (PR #269)

e351723: roxygen of `plot_composition()` corrected. (1) `"auto"` depends on
whether a row's bin widths differ, not on pooling as such: reworded. (2)
Copilot was right: under `"truncate"`, `get_length_like()`/`get_weight_like()`
compute `pred <- rebin %*% pred; pred <- pred + addtocomp; pred / sum(pred)`
(R/likelihoods.R:213-214, 358-359), so fitted probabilities are renormalised
over the kept bins; the native truncate matrix keeps rows `lo:hi` without
accumulating the tails (R/composition-schemes.R:183-190). Our sentence ("the
kept bin's mass only ... understates") was wrong in its claim of
understatement: now says fitted probabilities exclude the tail mass and are
renormalised over the kept bins, while observed end bins include the tail
counts, so they cover different extents. (3) man/plot_composition.Rd
regenerated. Reporting tests 176/176 (docs-only change; full suite not
rerun).
