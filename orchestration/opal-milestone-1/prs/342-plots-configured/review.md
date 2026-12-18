# Pre-PR review (v2) of #342 `342-plots-configured`

Reviewer: fresh session, report only. Head `b681e07` (fork), base `upstream/dev` `64258db`.
Template: `opal-patches/ORCHESTRATION.md`, "Reviewer prompt (v2)".
Probes ran against the branch installed in a scratch library (R 4.6.2), and against
`dev` installed separately for the before/after comparisons.

**Counts:** blocking 1, should-fix 3, nit 7, design questions 3. All are new: there
is no earlier review of this PR.

## Blocking

### B1. Several models in `plot_cpue()`: rows are matched across models by step and rank, not by index, so one model's predictions are drawn in another index's panel or silently dropped (verified)

`R/plots.R:214` keys each row as `paste(ts, rank within ts)`. `R/plots.R:224-229` then
moves every later model's rows into the panel of the first model's row with the same
key. The index name plays no part in the match. A later model's row with no matching
key gets `panel = NA` and is dropped from the plot without a message.

Snippet: io_yft_obs with a second index `second` (the llcpue values × 3). Model A
has both indices; model B has only `second`; model C has llcpue before 1990 only.

```r
A <- mk(indices = rbind(o$indices, i2)); B <- mk(indices = i2)
p <- plot_cpue(list(A, B), labels = c("A", "B"), relative = FALSE)
d3 <- ggplot_build(p)$data[[3]]   # predicted lines; panel from layout
aggregate(y ~ colour + panel, d3, mean)
#     colour                       panel         y
# 1  #013282 llcpue | Season 1 (Jan-Mar) 126903.26   <- B's "second" predictions (≈3x)
# 2  #27A7BE llcpue | Season 1 (Jan-Mar)  42301.09
# ...
# 9  #27A7BE second | Season 1 (Jan-Mar) 126903.26   <- no B line in B's own panel
p2 <- plot_cpue(list(C, A), labels = c("C", "A")); sum(is.na(p2$data$panel))
# [1] 280                                            <- A's rows after 1990 and all of
#                                                       its "second" rows are not drawn
```

The article's case (one llcpue observation per step, against C2's four quarterly
indices) works because each step has only one row. Any model with two indices
observed in the same step, or a first model with fewer observations than the others,
gives a wrong or incomplete plot and no warning.

Would an existing test catch it? No. Every multi-model test uses copies of one
model. Mutations M2 (no panel sharing) and M4 (key by step only) both pass all 10
tests (see the mutation table below).

Suggested fix: match on (step, index label) when the models share the index name.
Fall back to (step, rank) only when the index sets differ in name but agree in
number per step (the C2 case). Warn, or stop, on rows that cannot be matched, and do
not drop them silently. Add a test with two models whose indices differ (one with an
extra index, one with fewer years), plus a C2-like split (one index against
per-quarter indices).

## Should-fix

### S1. A mixed list of configured and 0.2.0 models in `plot_biomass_spawning()` / `plot_recruitment()` silently draws on two time axes (verified)

`plot_cpue()` stops on a mixed list (`R/plots.R:190-193`). Its two siblings do not
(`R/plots.R:312-318`, `R/plots.R:497`).

```r
x0 <- opal_obj(io_yft_data, io_yft_parameters, io_yft_map)   # 0.2.0
pb <- plot_biomass_spawning(list(x, x0), labels = c("cfg", "0.2.0"))
tapply(ggplot_build(pb)$data[[1]]$x, ggplot_build(pb)$data[[1]]$colour, range)
# $`#013282`  1  257        (0.2.0, steps as years)
# $`#27A7BE`  1952 2016     (configured, calendar)
plot_cpue(list(x, x0))
# Error: Plot configured and 0.2.0 models in separate calls.
```

The article avoids this by converting C2 with `opal_from_legacy()`. A user who
overlays `opal_obj(io_yft_data, ...)` directly gets a plot squashed against the
left edge. Fix: apply the same check (or the same message pointing at
`opal_from_legacy()`) in both functions. No test covers it.

### S2. The fleets table's `label` column is ignored; strips show fleet ids (verified)

CONFIG-SPEC §5 fleets table: "`label` | chr | | yes | `fleet` | Long description for
plots and tables". `.opal_setup_plot_tables()` (`R/plot-meta.R:20`) stores
`ctx$fleets` (the ids), and `plot_catch()` (`R/plots.R:82`) uses them.

```r
fl <- o$fleets; fl$label[1] <- "Gillnet, area 1"; D <- mk(fleets = fl)
levels(plot_catch(D)$data$fishery)[1]
# [1] "fishing_gi_1 (numbers)"
```

Fix: store `label` (falling back to `fleet`) next to the ids and use it in strips and
legends. Decision 1 asks for "fleet and index names", and the spec says which
column holds the display name. If the lead prefers ids, update CONFIG-SPEC's
description of `label` instead.

### S3. Coverage gaps for the multi-model paths (verified by mutation)

Three mutations pass all tests in `test-plots-configured.R`: M2, M4 and M3 (the
`plot_hrate()` first-catch filter, `R/plots.R:446-447`). The article's new chunks
(`r-plot`, `r-recruitment`, `r-cpue`, with C2 via `opal_from_legacy()`) are not run
by any test (`grep r-plot tests/` finds nothing). So the C2 overlay, the case the PR
was built for, is checked only by a manual render. Add a test for B1's cases and,
if affordable, one C2-like split model. The notes say the io-yft legacy model takes
several seconds; a small `opal_from_legacy()` model with four quarterly indices
would do.

## Nits

* **N1.** `plot_hrate()` `@param years` (`R/plots.R:414`) still says "years". For a
  configured model they are step start times, so `years = 2000:2002` shows only the
  January quarters (verified: `unique(plot_hrate(x, years = 2000:2002)$data$year)` is
  `2000 2001 2002`). Document this, or match on `floor(year)`.
* **N2.** `.opal_plot_labels()` (`R/plots.R:20-24`) does not check for duplicates or NA.
  `labels = c("A", "A")` gives `factor level [2] is duplicated` in all three
  overlays, and `labels = c("A", NA)` is accepted (verified).
* **N3.** A model labelled `"Observed"` in `plot_cpue()` takes the observations' grey
  (`R/plots.R:260`), and the legend merges the two (verified: line colours
  `#4D4D4D`, `#013282`). Reject the label or rename the observation key.
* **N4.** `.opal_plot_fleets()` (`R/plots.R:36-38`) is defined and never called.
* **N5.** pr-draft says objects without the tables "plot exactly as before". 0.2.0
  CPUE strips are now one text strip `1 / 15 / 1` instead of three stacked strips
  (same panels and order, verified against `dev`), and recruitment is solid instead
  of dashed. The NEWS bullet says "apart from the style"; say strips and line types
  too. NEWS does not mention the new `colours =` and `relative =` arguments.
* **N6.** pr-draft and notes describe the `min_age`/`max_age` fix as affecting only
  setup-built objects. In `dev`, `plot_hrate()` and `plot_initial_numbers()` also fail
  on the 0.2.0 opakapaka quickstart and `opal_baseline_data` objects
  (`Error in data$min_age:data$max_age : argument of length 0`, verified), and the
  PR fixes those too. Worth a NEWS mention. The notes are stale in two places:
  "`plot_recruitment()` takes one model" and "matches rows across models by fleet
  and step" (it matches by step and rank).
* **N7 (plausible).** `opal_update(x, data = ...)` on a configured object keeps
  `configuration$setup` (verified for `metadata` and `lambdas`), so a data change
  that alters the steps or the index count would leave stale plot tables.
  `meta$indices$label[cpue$index]` would then give NA strips. This is an expert path
  (the supported route is editing the configuration and running setup again).
  Dropping `configuration$setup` when `data` changes would be cheap.

## Design questions (not blocking)

* **Q1 (§7 partitions, seasons).** `plot_recruitment()` takes `number_ysa[, 1, 1]` and
  `plot_initial_numbers()` `number_ysa[1, 1, ]`: the first engine season and the
  single partition, as before. That is fine for stage 1a (n_season = 1 always). The
  stage 3 rebuild on `get_*()` should replace these index picks.
* **Q2 (§8 stage 3: "annual outputs from a quarterly model").** Biomass,
  recruitment and harvest rate are plotted per step (256 quarterly ridges in
  `plot_hrate()`). Is per-step the intended display until stage 3, or should
  recruitment be summed per year?
* **Q3 (decision 7).** The setup tables are derived at `opal_obj()` time and kept
  outside the identity, as asked. They are a copy of configuration content, so the
  object can disagree with a later configuration (N7). Should stage 1b's "saved model
  is its configuration tables" replace this copy?

## Entry-path table

| Entry path | Reaches the change? | Tested here | Result |
| --- | --- | --- | --- |
| `opal_obj(opal_setup(cfg))`, io_yft part 1 config (dt = 0.25, 4 seasons) | yes | all six plots | calendar 1952-2016; 4 CPUE panels `llcpue \| Season k (Jan-Mar)`; ages 0.25-7.75 years |
| its fit (`opal_fit()`, PR test model) | yes | fit, plot | setup kept; biomass 2001-2007 |
| `opal_save()` / `opal_read()` of a configured fit | yes | round trip | `.opal_plot_meta()` identical; plots unchanged |
| `opal_update()` (metadata, lambdas), `opal_build()` | yes | | setup kept (see N7 for data changes) |
| 0.2.0 objects (`opal_obj(io_yft_data, ...)`, opakapaka quickstart, `opal_baseline`) | old path | compared ggplot builds with `dev` | same panels, x ranges and labels; strip format and line type differ (N5); hrate/initial numbers now work (N6) |
| `opal_from_legacy()` → setup: opal_baseline (dt 0.25), opakapaka (dt 1, empty seasons table) | yes | cpue, hrate, catch | `index_1 \| Jan-Mar` ...; annual model one panel per index; calendar 1949-2023 |
| `opal_from_fit()` (legacy `opal_fit`) | old path (`meta = NULL`) | code read | no configuration, plots as before |
| MCMC fits | no | code read | plots read `report(last.par.best)`, not draws; unaffected |
| sub-annual (dt = 0.25) and one-season (dt = 1) models | yes | above | correct slots; `Jan-Dec` for annual |
| mixed list (configured + 0.2.0) | yes | biomass, cpue | S1 |
| list of configured models with different indices | yes | cpue | B1 |
| `init_from()` | via `opal_setup()` | not separately | same path as a new config |
| sandbox case-study converters | write configs → same path | not run | |

## Caller sweep

| Changed item | Readers/writers | Verdict |
| --- | --- | --- |
| `.opal_model_input()` (adds `meta`) | `R/plots.R`, `R/projections.R:245` (`project_selectivity`), `R/opal-projections.R:7,30` | Projections ignore `meta` (accessed by name); not affected. Projection years stay step numbers for configured models, outside this PR's plot scope. |
| `x$configuration` (new `setup`) | `R/opal-lifecycle.R` (`origins` only), `validate_opal_obj()` (named-list check), identity (does not hash it) | not affected; tested |
| `plot_cpue()` signature/strips | `vignettes/io-yft-new-interface.qmd`, `opakapaka-fit-review.qmd:49`, `dev/opal-object-workflow.R:9`, tests | single-object calls unchanged |
| `plot_recruitment()` (new `labels`, `colours`) | article, tests | `plot_recruitment(data, obj)` for data lists still works (a data list is not a model list) |
| `plot_biomass_spawning()` (`colours`) | quickstart.qmd:137 (`labels = "Fixed effects"`), article | unchanged |
| `plot_catch()`, `plot_hrate()`, `plot_initial_numbers()` | `dev/vignettes/bet.qmd` (plot_catch, legacy) | legacy path unchanged |
| `theme_bw()` → `.opal_theme()` | `plot_composition`, `plot_prior_posterior`, `plot_osa_sdnr`, `plot_osa_residuals`, `plot_opal_profile`, `plot_natural_mortality` | style only; all have `.opal_theme()` (decision 3) |
| `plot_natural_mortality`, `plot_composition`, `plot_osa_residuals` | left for 1b | reasons given in notes (decision 8) |

## Mutation checks (pass 2)

| Mutation | Tests failing (of 10) |
| --- | --- |
| M1 `opal_obj()` does not store `configuration$setup` | 5 |
| M2 later models keep their own panels (no sharing) | **0** |
| M3 `plot_hrate()` first-catch filter as in `dev` | **0** |
| M4 row key = step only | **0** |
| M5 `relative` defaults to FALSE | 1 |

## Run like a contributor

From a fresh clone at `b681e07`, plain `devtools::test()` without `NOT_CRAN` or
`OPAL_SOURCE_ROOT`, the touched files: plots-configured 70, plots 15,
assessment-tools 76, composition-schemes-reporting 176, diagnostic-utilities 29,
osa-residuals 101 expectations. All passed, with no skips. No file paths, encodings
or shell quoting in the change. `month.abb` is locale-independent.

## Checked and clean

* The identity excludes `configuration`. `validate_opal_obj()` passes, and the tables
  survive `opal_update()`, `opal_build()`, `opal_fit()` and save/read.
* Calendar time: biomass and recruitment have n_step + 1 points, the last at the
  end of the final step. Catch and CPUE times are step starts.
* Slot labels: quarterly `Season k (Jan-Mar)` ... from the seasons table, `Jan-Dec`
  for dt = 1, and bare months without a seasons table (opal_baseline legacy).
* Ages in years: `min_age` (steps) × dt matches CONFIG-SPEC's "age class k is
  `min_age + (k-1) dt`" (io_yft: 0.25-7.75).
* `relative` validation, `colours` errors (unnamed, missing label), 7 models fall to
  turbo, `colours` keeps a subset's colours (decisions 3, 4, 6).
* Recruitment mean is dotted and the trend solid, in the model colour. CPUE
  observations are grey (decision 5).
* Worker claims checked: save/read round trip; 0.2.0 panels and order unchanged;
  no-fit C2 via `opal_from_legacy()` is the article's route (not rendered here).

---

# Fix check: `tmp-342-review-fixes` at `4cd3100` (from `b681e07`); notes at sandbox `68be3c1`

**Verdict: GO once F1 (one line) is fixed.** Every finding is fixed and checked. One new
should-fix comes from the N1 fix.

## Findings re-checked

| Finding | Status | Evidence |
| --- | --- | --- |
| B1 | fixed | B1 probe, A + B: B's rows are now only in the `second` panels; no panel is NA. `list(C, A)` stops with `opal_plot_series_unmatched` ("Model 'A' has 280 observations ..."), and `list(A, C)` draws all 72 of C's rows. C2 via `opal_from_legacy()` against a one-index model: 4 panels, no NA. C2 against a two-index model stops (the step alone is ambiguous). No row is dropped silently. |
| S1 | fixed | `plot_biomass_spawning()`, `plot_recruitment()` and `plot_cpue()` all stop with `opal_plot_model_mix`, and the message points to `opal_from_legacy()`. |
| S2 | fixed | `fleets$label` = "Gillnet, area 1" → strip "Gillnet, area 1 (numbers)". The id is used when there is no label, and the ids when labels are duplicated. |
| S3 | fixed | New tests in `test-plots-configured.R` (18 tests), plus an extended article test that runs the `r-plot` chunk and the three overlays. I ran it with `OPAL_EXTENDED_TESTS=true`: 10 expectations, all pass. |
| N1 | fixed, but see F1 | `years = 2000:2001` shows all 8 quarters; the roxygen says calendar years. |
| N2 | fixed | duplicate labels: "`labels` must be unique: 'A' is given twice."; NA labels stop too |
| N3 | fixed | the label "Observed" stops |
| N4 | fixed | `.opal_plot_fleets()` removed |
| N5 | fixed in NEWS | NEWS names the strip, line type and new arguments. The PR body's first bullet still says objects without the tables "plot exactly as before" (nit F3). |
| N6 | fixed | pr-draft and NEWS name the quickstart and baseline objects |
| N7 | fixed | `opal_update(data = <same>)` and `opal_update(metadata = )` keep the tables; changed `cpue_data` drops them, and the object then plots on the engine path |

## Mutations (`test-plots-configured.R`, 18 tests)

| Mutation | Failing |
| --- | --- |
| M2 no panel sharing | 1 |
| M3 hrate first-catch filter as in dev | 1 |
| M4 match on step only | 2 |
| M6 unmatched rows not an error | 2 |
| M7 N7 fix reverted | 1 |
| M8 mixed-model check off in biomass | 1 |
| M9 fleet labels off | 1 |

## Plain `devtools::test()` (fresh clone, no env vars)

| File | Expectations | Failed | Skipped |
| --- | --- | --- | --- |
| plots-configured | 109 | 0 | 0 |
| plots | 15 | 0 | 0 |
| assessment-tools | 76 | 0 | 0 |
| composition-schemes-reporting | 176 | 0 | 0 |
| diagnostic-utilities | 29 | 0 | 0 |
| osa-residuals | 101 | 0 | 0 |
| opal-object | 307 | 0 | 1 (fresh-process load, R CMD check only) |
| io-yft-new-interface-refined | 11 | 0 | 2 (extended tier; both pass with `OPAL_EXTENDED_TESTS=true`) |

## New

* **F1 (should-fix, verified): with the default `years`, `plot_hrate()` drops the
  first steps of a model whose year does not start in January.**
  `R/plots.R` filter `floor(.data$year + 1e-9) %in% years`, with
  `years <- model_years` (the step start times).
  With `opal_config(..., year_start_month = 10)` the first step starts at 1951.75.
  `floor()` gives 1951, which is not among the step times, so the step is
  filtered out.
  ```r
  Y <- mk(year_start_month = 10)            # io_yft_obs, dt = 0.25
  Y$configuration$setup$calendar$t_start[1] # 1951.75
  range(plot_hrate(Y)$data$year)            # 1952 2016.5  (1951.75 missing)
  ```
  Before the fix, the default matched exactly and showed every step. Suggested fix: apply
  the `floor()` filter only when the user gives `years`, and keep every step by
  default (the first-catch filter still applies). Add a case with
  `year_start_month = 10` to the hrate test.
* **F2 (nit).** The unmatched-series message says "series that the first model does not
  have ('llcpue' ...)" even when the first model has the series and lacks only some of its steps
  (`list(C, A)`). Say "series or steps".
* **F3 (nit).** The pr-draft body still says "plot exactly as before" in its first bullet,
  and its Tests paragraph does not list the new tests (B1, S1, S2, N2, N3, N7, hrate) or the
  extended article test.

---

# Fix check 3: Gemini items, `tmp-342-memory` at `857d74d` (from `b5ab164`), merged locally onto `dev` `361e3e9` (`b7670f3`)

**Ready.** No finding blocks. I found two should-fix items (R1, R2) and one test gap (R3).

## Gemini items

| Item | Status | Evidence |
| --- | --- | --- |
| B1 units | fixed | Recruitment and initial numbers use `count_factor`. A small model with R0 raw 846.4 plots 0.8464 million (`1000s`) and 0.0008464 million (`n`). The article's recruitment figure has the refined model and C2 at a dotted R0 of about 102 million, and the first model at about 24. Mutation `count_factor -> 1`: 1 test fails. |
| B2 calendar matching | fixed (see R2) | Matching is on (index, absolute month). Results: A vs a `year_start_month = 10` model, both orders: 8 panels, no NA, each panel one calendar month. A (2001-06) then L (2002-06): 48/40 rows. dt 0.5 vs 0.25: `opal_plot_dt_mismatch` naming 'H'. Mutation "match on step": 1 test fails; dt check off: 1 test fails. |
| B3 versions | fixed (see R3) | `vary(cfg, "catchability", "zeta", by_blocks(2004))`: the record has `zeta, zeta, alpha`, as the adapter has `zeta_2001, zeta_2004, alpha`. 8 panels (index × season), no version in the strips, and relative predictions identical in both model orders. Mutation "panels by version": 1 test fails. |
| S1-S7 | fixed | hrate first catch from `first_yr`; slot labels from all of a step's months (dt 1/3 `Jan-Apr`, year start 2 `Feb-Apr`, monthly `Season 1 (Jan)`); `opal_plot_no_cpue`; `.opal_plot_report()` used throughout; `colours` validation; order test uses `colours = expected`; `_test-times.csv` row; built objects cached |
| N1-N4 | fixed | prior colour from the palette; roxygen; recruitment x breaks; duplicate-label grammar; empty list error; article line 456 "overlap almost everywhere" |
| DQ1 record | fixed | `str(x$configuration$setup)`: 9 scalars and short vectors (first_year, dt, year_start_month, seasons as two vectors, fleets, fleet_labels, index_names, count_units, mass_units), 2.5 kB (opaka) and 4.6 kB (io_yft). No data.frame, no attribute on the object or the record, no adapter call. Index order and split agree with `.opal_adapter_context()` for the opaka, opal_baseline, io_yft and wcpo_bet legacy configs, and for a config whose indices are not in alphabetical order. The derived calendar equals `cfg$calendar$t_start` for all of these and for dt 1/12, 1/3, 0.5 and 1 and year starts 2 and 10. |

## Memory and time against `dev` 361e3e9

bench::mark mem_alloc, after warm-up; the second run gave the same allocations.

| Case | dev | head | Change |
| --- | --- | --- | --- |
| opaka `opal_obj(setup)` | 461,592 B | 463,040 B | +0.31% |
| io_yft `opal_obj(setup)` | 9,566,920 B | 9,571,152 B | +0.04% |
| opaka `opal_build()` | 213,602,528 B | 213,602,528 B | 0 |
| io_yft `opal_build()` | 28,451,790,848 B | 28,451,790,848 B | 0 |
| `opal_setup()` alloc, both | | | identical |
| `opal_setup()` time | opaka 172 ms, io_yft 5.57 s | 159-168 ms, 5.43-5.54 s | within noise |

The container was running the full suite at the same time, so the times are indicative only.

## Article

I rendered it against the head (html). The figures read correctly:
* `r-plot`: the three models in calendar time; refined and C2 coincide.
* `r-recruitment`: millions, R0 ≈ 102 for refined and C2.
* `r-cpue`: one panel per `llcpue | Season k`, mean-centred, grey observations; the legend colours match the other two figures.
* `fit1-plots-2`: CPUE in raw units, 4 season panels.
The article draws no catch plot.

## Suite and check (on the merge)

* `devtools::test()` with `NOT_CRAN=true` and `OPAL_SOURCE_ROOT`: 12,848 expectations, 0 failures, 0 errors, 12 skipped (the extended, benchmark and self-test tiers).
* `R CMD check --no-manual --ignore-vignettes`: Status 2 NOTEs, both on `dev` already (hidden files, and `head`/`tail` in the composition code). Tests pass.

## Findings

* **R1 (should-fix, verified): `plot_catch()` labels numbers fleets "(numbers)" whatever `count_units` is.**
  Masses follow the units: `mass_units` `kg` × `1000s` gives `longline (t)`; `t` × `1000s` gives `longline (t x 1000s)` with values ÷1000; `lb` gives `lb x 1000s`. But catch in numbers is in the count unit and is still labelled "numbers":
  ```r
  x <- opal_obj(opal_setup(cfg))   # io_yft part 1, count_units "1000s"
  head(levels(plot_catch(x)$data$fishery), 1)   # "fishing_gi_1 (numbers)"
  max(plot_catch(x)$data$obs)                    # 7531.97 (thousands of fish)
  ```
  Fix: label numbers fleets with `meta$count_units` (e.g. "1000s") for a configured model. A smaller related point: `plot_biomass_spawning(x, relative = FALSE)` still says "Spawning output (model units)"; for a configured model it could default to the biomass unit.
* **R2 (should-fix or a decision, verified): partially overlapping years still stop.**
  The first model defines which observations are drawn. A later model with steps the first lacks stops, which is the intended behaviour of the PR's own test:
  ```r
  plot_cpue(list(L, A), labels = c("L", "A"))   # L 2002-06, A 2001-06
  # opal_plot_series_unmatched: Model 'A' has 8 observations in series or steps that the first model does not have ...
  ```
  With two models covering 2001-04 and 2003-06, neither order plots. Gemini's B2 first bullet ("partially overlapping model years give a false unmatched error") is therefore fixed only when the first model covers the others. Panel membership needs only (index, season), so a later model's predictions in steps the first lacks could still be drawn in their panel. If the error is the intended behaviour, say so in the `plot_cpue()` docs; otherwise match panels on (index, month of year).
* **R3 (test gap, verified by mutation):** scaling relative values by (panel, engine index), i.e. per catchability block instead of per index and season, passes all 26 tests in `test-plots-configured.R`. The code is right (B3's "relative scaling per block" is fixed), but no test asserts the relative values of a `by_blocks()` model. Add one: per-panel means of 1 in a blocked model whose blocks have different levels.

Checked and clean, beyond the tables above:
* An index that only a later model has stops with a classed error naming it ('omega'); a later model with a subset of the indices plots (48/24 rows).
* The panels of a model whose year starts in October run Season 4 first.
* `count_units = "numbers"` and `mass_units = "weight"` are rejected by `setting()`, so `.opal_unit_factor()` never sees a keyword.

---

# Fix check 4: `tmp-342-fixcheck3` at `bc1b30a` (one commit on `857d74d`), merged locally onto `dev` `361e3e9` (`f2996af`)

**Ready.** Nothing blocks. R1, R2 and R3 are fixed. I found one should-fix in the new
fallback rule (F1) and two nits.

## R1-R3

| Item | Status | Evidence |
| --- | --- | --- |
| R1 | fixed | io_yft part 1: `fishing_gi_1 (1000s of fish)`. `plot_biomass_spawning(relative = FALSE)`: "Spawning output (t)", also for the part 1 model with C2. `units = "x"` overrides it. Mutations "count label -> numbers" and "biomass unit off": 1 test fails each. |
| R2 | fixed as decided | Models over 2001-04 (E) and 2003-06 (L) plot in either order: 4 panels; each model drawn over its own years (2001-2004.75 and 2003-2006.75); 24 observation points (E's 16 plus L's 8 later quarters). Different `dt` still stops. Mutation "observations only from the first model": 1 test fails. The mutation "panels keyed on absolute month" passes all tests, but it is equivalent: panels are labelled by index and season, so the factor levels do not change. |
| R3 | fixed | Mutation "relative scaled per catchability block": 1 test fails. |

## The fallback rule for a model whose index names all differ

Small models, quarterly. A has `llcpue`; Q has `index_1..4`, one per quarter (C2-like); B has
`llcpue` and `second`; SA has `spring` (Q2) and `autumn` (Q4).

| Order | Result |
| --- | --- |
| A, Q | 4 panels `llcpue \| Season k`; Q's relative observations equal A's |
| Q, A | stops: Model 'A' ... ('llcpue') |
| B, Q | stops (B has two series in each month, so Q's months are ambiguous) |
| A, B | stops: 'second' |
| B, A | 8 panels |
| A, Q, B | stops: 'second' |
| B, A, Q | stops: 'index_1' ... 'index_4' |
| Q, B, A | stops: 'llcpue' and 'second' |
| E, L / L, E (partly overlapping years) | both plot |

With io_yft:
* part 1 then legacy C2 (`index_1..index_4`): 4 `llcpue` panels, 176/176 rows, 176 observations;
* A, C2, A: plots;
* C2, A: stops.

Every case either plots correctly or stops with a classed error, except F1.

## Findings

* **F1 (should-fix, verified): two genuinely different indices that split the year are silently drawn as the first model's index.**
  ```r
  SA <- model(indices: "spring" in Q2, "autumn" in Q4 x5)
  p <- plot_cpue(list(A, SA), labels = c("A", "SA"), relative = FALSE)
  unique(as.character(p$data$panel[p$data$Model == "SA"]))
  # "llcpue | Season 2 (Apr-Jun)" "llcpue | Season 4 (Oct-Dec)"
  ```
  The rule cannot tell a 0.2.0 index split by quarter from two surveys that happen to
  sample different quarters, and nothing tells the user that a mapping happened.
  Cheapest fix: a message whenever the fallback applies, naming it (e.g. "Model 'SA':
  series 'spring', 'autumn' drawn as 'llcpue' by month of the year"). Stricter options:
  require every month of the year that the first model observes to be covered, or make
  the fallback opt-in. With the message the article's C2 case stays as it is.
* **N1.** The unmatched message says "Put the model with the most series first". In the
  C2-first case (Q, A), Q has more series and the fix is to put A first. Suggest "Put a
  model with the shared index names first".
* **N2.** The rule is "an index no *earlier* model has": A, B stops on 'second', while
  B, A plots and draws 'second' with only B's line. That is consistent with the
  roxygen, but asymmetric; the decision text said "an index no model shares". Confirm
  this is the intended reading.
* Notes nit: the "Verification" section of `notes.md` still describes `b681e07`.

## Tests

* Full suite on the merge (`NOT_CRAN=true`, `OPAL_SOURCE_ROOT`): 12,870 expectations, 0 failures, 0 errors, 12 skipped (the opt-in tiers).
* Plain `devtools::test()` with no env vars: plots-configured 184 and plots 15, all pass; io-yft-new-interface-refined 11 pass, 2 skipped (extended).
* With `OPAL_EXTENDED_TESTS=true` the refined-article tests pass, including the C2 overlay test (10 expectations).

---

# Fix check 5: `tmp-342-fixcheck4` at `494e7c6` (one commit on `bc1b30a`), merged locally onto `dev` `361e3e9` (`b827999`)

**Ready.** Nothing blocks. F1, N1 and N2 are fixed. I found one should-fix in the changed
0.2.0 path (G1) and one test gap.

## F1, N1, N2

| Item | Status | Evidence |
| --- | --- | --- |
| F1 | fixed | A, SA (spring Q2, autumn Q4): still drawn in llcpue's panels, now with an `opal_plot_series_mapped` message: "Model 'SA': series 'spring' and 'autumn' are drawn as 'llcpue', by month of the year, because they split the year between them. If they are different indices, plot the model in a separate call." The same message appears for A, Q (C2-like) and for A, Q, B. Mutation "no message": 1 test fails. |
| N2 | fixed | Every order plots with no NA panels: A,Q 4 panels (mapped); Q,A 8; B,Q 12; A,B 8; B,A 8; A,Q,B 8 (mapped); B,A,Q 12; Q,B,A 12; SA,A 6; E,L and L,E 4. In A, B the `second` panels have B's line and B's 24 observations. Mutation "an unknown series next to a shared one stops": 1 test fails. |
| N1 | fixed | The message and `opal_plot_series_unmatched` are gone. `git grep plot_series_unmatched` at 494e7c6 finds nothing in R/, tests/, man/, vignettes/ or dev/ (including CONFIG-SPEC). No plot_* condition was ever in CONFIG-SPEC's catalogue, so there is no entry to remove. |

The mapping now depends on the order: Q, A and B, Q draw Q's quarterly series in panels of
their own instead of mapping them. Nothing is silent, so this is acceptable.

## Findings

* **G1 (should-fix, verified): in the 0.2.0 path, panels that only a later model has get its line but none of its observations.**
  `is_obs <- f$Model == labels[1]` (`R/plots.R`, 0.2.0 branch), while the panels are now
  the union of all models' panels:
  ```r
  p <- plot_cpue(list(x, xb), labels = c("opaka", "base"))   # two 0.2.0 objects
  # observation points per panel, from ggplot_build(p)$data[[1]]:
  #  1 / 1 / 1: 75   1 / 3 / 2: 7   1 / 15 / 1: 0   1 / 15 / 2: 0   1 / 15 / 3: 0   1 / 15 / 4: 0
  # rows (lines): base has 67 in each 1 / 15 / k panel
  ```
  The configured path draws a later model's observations in its own series (A, B: B's
  `second` observations are drawn). The 0.2.0 path should do the same: mark a row as an
  observation when no earlier model has its (panel, time).
* **Test gap:** replacing the 0.2.0 union with "panels from the first model only"
  passes all 30 tests in `test-plots-configured.R`. Add a two-model 0.2.0 test, which
  would also cover G1.

## Tests

* Plot tests, plain `devtools::test()` with no env vars: plots-configured 201 and plots 15, all pass.
* Full suite on the merge (`NOT_CRAN=true`, `OPAL_SOURCE_ROOT`): 12,887 expectations, 0 failures, 0 errors, 12 skipped (the opt-in tiers).
* `R CMD check --no-manual --ignore-vignettes` (built from `git archive` of the merge): Status 2 NOTEs, both on `dev` already (`.renvignore`; `head`/`tail` in the composition code). Tests OK.

---

# Fix check 6: `tmp-342-fixcheck5` at `dc67867` (one commit on `494e7c6`), merged locally onto `dev` `361e3e9` (`01446fb`)

**Ready.** No findings.

* **G1 fixed.** The 0.2.0 branch now marks a row as an observation when no earlier model
  has its (panel, time). On the fix-check-5 probe, `plot_cpue(list(opaka, opal_baseline))`,
  the baseline's four panels now show 67 observation points each (they showed 0 before).
  The opaka panels keep their 75 and 7.
* **Mutation:** reverting to `is_obs <- f$Model == labels[1]` fails the new test "0.2.0
  models draw the observations of their own panels too (G1)" (1 of 31).
* **Correction to fix check 5:** the "test gap" there (0.2.0 panels from the first model
  only) is an equivalent mutation. The factor levels are rebuilt from `df$panel`,
  ordered by `panel_order`, and a panel with no order sorts last, so the plot is the same.
  It still passes all 31 tests, as expected.
* **Plot tests**, plain `devtools::test()` with no env vars: plots-configured 207 and plots 15, all pass.
* **Full suite** on the merge (`NOT_CRAN=true`, `OPAL_SOURCE_ROOT`): 12,893 expectations, 0 failures, 0 errors, 12 skipped (the opt-in tiers).
