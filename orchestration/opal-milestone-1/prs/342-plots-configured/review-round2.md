# #342 round 2 review (Opus stand-in for Gemini)

Branch: fork `342-plots-configured` at `dc67867` (PR 344), against `origin/dev`.
Prompt: `gemini-review-prompt.md` as changed by `review-round2-supplement.md`.
No other review or notes file for this PR was read.

Environment: R 4.6.2 from `install-r-opal-fast.sh`, `--no-init-file`,
`NOT_CRAN=true`, `OPAL_SOURCE_ROOT` set to the checkout.

Counts: blocking 0, should-fix 1, nits 6, design questions 3.

## Blocking

None.

## Should-fix

### S1. `relative = TRUE` with partly overlapping models: the drawn observation series mixes two scalings (verified)

`R/plots.R:216` (`is_obs`) with `R/plots.R:364` (per-model `ave()`).

Observations are drawn from the first model that has each (series, time)
cell, and each model's values are divided by that model's own mean over its
own years. When the models cover different years, one panel's "Observed"
points come from two models scaled by two different means, so the one
observed series jumps where the source changes.

Input (test helper `plots_model()`, the trending `ll_cpue` series):
`early <- plots_model(two_series["ll_cpue"], years = 2001:2004)`,
`late <- plots_model(two_series["ll_cpue"], years = 2003:2006)`,
`plot_cpue(list(early, late), labels = c("early", "late"))` (default
`relative = NULL`, so TRUE). Season 1 panel, drawn observations:

| time | from | drawn value | raw value |
| --- | --- | --- | --- |
| 2001 | early | 0.939 | 1.15 |
| 2002 | early | 0.980 | 1.20 |
| 2003 | early | 1.020 | 1.25 |
| 2004 | early | 1.061 | 1.30 |
| 2005 | late | 1.019 | 1.35 |
| 2006 | late | 1.057 | 1.40 |

On early's scale 2005 and 2006 would be 1.102 and 1.143: the observed series
steps down by about 8 % at 2005 although the data rise steadily. The same
data drawn by `late` in 2003-04 (not drawn) are 0.943 and 0.981, so the two
models' lines are also offset in the overlap although the models are the same.
The existing overlap test (R2) uses `relative = FALSE` and does not see it.

Per-(model, index, season) scaling is the lead's decision; what does not
implement it cleanly is drawing one observed series out of several
scalings. Suggested fix (one of):

* scale each later model by its mean over the times it shares with the panel's
  reference (the first model that has the panel), so the reference's
  observations and the later model's observations are on one scale; a model
  that shares no times keeps its own mean and the message says so; or
* when `relative` is TRUE, draw the observations of each model in its own
  scaling only where they are not overlapped, and stop or warn when models in
  one panel cover different years (`opal_plot_partial_overlap`), pointing to
  `relative = FALSE`.

Add the case to the R2 test with the default `relative`.

## Nits

### N1. Split-year mapping with a multi-series first model is by calendar time, not month of the year (verified)

`R/plots.R:203`. With one series in the first model (`length(known) == 1`)
a split-year model is always mapped. With several, it is mapped only when
every one of its calendar times is among the first model's
(`all(f$month %in% first$month)` on absolute months), and then through
`match(f$month, first$month)` on absolute months. The roxygen of `labels`
and the supplement say "by month of the year".

Input: `sa <- plots_model(list(spring = list(quarters = 2), autumn = list(quarters = 4)))`
(2001-04), `sb <-` the same quarters named `s2`, `s4` over 2003-06:
`plot_cpue(list(sa, sb))` maps nothing, gives no message and has 4 panels
(`spring`, `autumn`, `s2`, `s4`); the same model over 2001-04 is mapped onto
`spring` and `autumn` with the message. Fix: build the first model's
month-of-year to series map (`first$month %% 12`, required unique) and match
`f$month %% 12` against it.

### N2. Mapping depends on which model is first (verified)

`R/plots.R:197-207`. `plot_cpue(list(one, quarterly))` (one `ll_cpue`
series; four series `q1`..`q4`) gives 4 panels and the mapped message;
`plot_cpue(list(quarterly, one))` gives 8 panels (`q1`..`q4` and `ll_cpue`)
and no message, because the reverse direction (a single series onto a
split-year first model) is never tried. This is consistent with "mapped onto
the first model's index", but the `labels` roxygen says the union panels work
"in any order" and does not say the mapping is the exception. Either document
it ("the first model's names are kept; put the model whose names you want
first") or also map a one-series later model onto a split-year first model.
The article puts C2 last, so it is unaffected.

### N3. Models with `dt = 1` and different `year_start_month` share one strip but not one key (verified)

`R/plots.R:223`. With one step a year the strip is the series alone
(`slot` is NA), while the panel key is series and month. Two annual models
whose years start in January and July (`plots_model(list(ll_cpue = list()), per_year = 1L)`
and the same with `year_start_month = 7L`) get two keys with the strip
`ll_cpue`, which ggplot merges into one panel: both models' observations are
drawn (no cell is shared), at 2001, 2001.5, 2002, 2002.5, ..., a zig-zag of
two observation sets in one panel. Fix: include the months in the strip when
a series has more than one key (`"ll_cpue | Jul-Jun"`), or keep `slot`
non-NA for annual models when the first model's year does not start in
January.

### N4. Vacuous assertion in the B3 test (verified)

`tests/testthat/test-plots-configured.R:444`:
`grepl("\\(", levels(...)[...] == FALSE)` greps the logical result of a
string-to-FALSE comparison, which never contains "(": it passes whatever the
strips are. The last line of the test covers the intent; delete line 444 or
write the check on the strings. Similarly the comment at line 306
("Observations coincide after scaling") has no assertion behind it (only the
y label is checked). The extended overlay test
(`test-io-yft-new-interface-refined.R`) wraps its `plot_cpue()` call in
`suppressWarnings()` only, so the `opal_plot_series_mapped` message prints in
the test output; expect it (`expect_message(class = )`) instead.

### N5. Article CPUE overlay: the refined model's line is not visible (seen in the rendered figure)

`vignettes/io-yft-new-interface.qmd`, chunk `r-cpue`. The text says "each
model is a coloured line"; in the figure the navy refined line is hidden under
C2's red line in all four panels (it is in the legend only). The biomass
paragraph says the refined model and C2 "show as two lines"; the CPUE
paragraph should say the same, or draw C2 dashed. Also, the biomass and
recruitment legends are titled "Model" and the CPUE legend has no title
(`R/plots.R:389`, `colour = NULL`); one or the other in all three.

### N6. Boilerplate `@details` where it does not apply

`R/plots.R:505-511` (`plot_initial_numbers`) carries the shared paragraph on
"the time axis is calendar time ... fleets and indices are named" although
the plot has no time axis, fleets or indices, followed by a second `@details`;
`plot_recruitment` and `plot_biomass_spawning` say the same about fleets and
indices. Trim the shared paragraph to what each plot draws.

## Design questions (never blocking)

* D1 (DESIGN §6, stage 1b): the record duplicates nothing today, but stage
  1b's engine output is expected to carry its own step calendar and series
  names. Should `.opal_plot_meta()` read those first and keep the
  `configuration$setup` record only for engine output that lacks them, so
  there is one source of names?
* D2 (several areas, partitions): the CPUE panel key is series and month; the
  fleet labels are per fleet. A multi-area model whose index is defined per
  area, or a partitioned (sex, platoon) model with an index per partition,
  would need the area or partition in the key and the strip. Is the series
  name expected to carry it (index names unique across areas), or should the
  record keep `area`/`partition` per engine index now (one short vector, like
  `index_names`)?
* D3: the split-year mapping (N1, N2) exists because `opal_from_legacy()`
  writes a 0.2.0 model's quarterly-scaled index as four indices. Could the
  import record that they are one index (a `label` or group column in the
  indices table, which `.opal_plot_tables()` would read), so that plots match
  by name and the heuristic and its message can go?

## Checked and found clean

* Tests: `devtools::test(filter = "plots|opal-object|io-yft")`: no failures
  (7 skips: extended tests and the installed-package load). With
  `OPAL_EXTENDED_TESTS=true`, `test-io-yft-new-interface-refined.R`
  (including the article overlay test) passes.
* Article rendered (quarto, HTML, opal installed from `dc67867`); all six
  figures viewed: the data plot, the first model's biomass and CPUE, the
  three-model biomass, recruitment and CPUE. Axes start in 1952 (CPUE in
  1972), quarters are named in the strips (`llcpue | Season 1 (Jan-Mar)`),
  CPUE observations are grey with the predicted line per quarter, each model
  has the same colour in the three overlays, recruitment is solid with a
  dotted mean in the model's colour, the refined model and C2 coincide in
  biomass and recruitment as the text says, and relative CPUE is near 1 per
  panel. The first model's recruitment is about a quarter of the refined
  model's (R0 about 24 versus 102 million a quarter); with its M of 0.6 and
  different B0 this reads as a model difference, not a units error (the
  refined model and C2, in different count paths, agree).
* Fitted objects report at the fit: `plot_recruitment(opal_fit(m))` equals
  `opal_report(fit)`'s `number_ysa[, 1, 1]` in millions and differs from the
  unfitted plot. `opal_from_fit()`, `opal_save()`/`opal_read()` of a fitted
  object, and `opal_mcmc()` output keep the record and plot.
* Index names with catchability blocks on the first or the second of two
  indices: each engine index is named by its own fleet's series (cross-checked
  against `cpue_data$fishery`).
* `opal_update()` drops the record only when the data change; the other path
  that rewrites data (`R/opal-sensitivity.R:61`) goes through `opal_update()`.
  The record is not in `.opal_obj_identity()` (`validate_opal_obj()` passes).
* Labels: duplicates, NA, empty, wrong length and "Observed" stop; `colours`
  naming labels that are not drawn are ignored; missing ones stop with the
  label named.
* `plot_hrate()` (quarterly ridges from the first catch step, `years` as
  calendar years), `plot_catch()` (fleet labels with t, 1000s of fish or kg),
  `plot_initial_numbers()` (age in years) on small models: drawn as
  documented; `.opal_theme()` applied to every `plot_*()`.
* `_test-times.csv` row for `test-plots-configured.R` (29 s) is within the
  default tier's range of other files.
