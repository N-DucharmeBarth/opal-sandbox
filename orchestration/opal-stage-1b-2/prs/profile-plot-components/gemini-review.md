# Independent Code Review: `opal` Profile Component & Fleet Plots (`0464cfb6..98267f20`)

**Environment:** R 4.6.2 on Windows (`NOT_CRAN = "true"`). Full filtered test suite (`devtools::test(filter = "profile|parameter-names|data-weights")`) passed (`1119 PASS, 0 FAIL, 0 WARN, 0 SKIP`), and 13 diagnostic PNG plots were rendered and inspected across normal and edge-case configurations.

---

## Blocking Findings

### B1. `scales::label_comma()` rounds small parameter values on the x-axis to repeated `"0"`s
* **Location:** `opal-profile-plots.R:215`
* **Status:** Verified (rendered plot inspected)
* **Failing input & behaviour:** Profile any small-magnitude parameter in `type = "components"` or `type = "fleets"`—for example `initial_f` (whose default lower bound in `config-parameters.R:37` is `1e-12`) or `catchability` / `log_cpue_q` at `c(1.1e-8, 1.2e-8, 1.3e-8)`. `scales::label_comma()` formats with fixed-point decimal notation whose default precision rounds every break at `~1e-8` or smaller to `"0"`, so the x-axis ticks read `0`, `0`, `0` across the panel (and at `1e-7` read 10-character `"0.00000010"`, `"0.00000015"`, `"0.00000020"`). `type = "total"` uses `ggplot2`'s default formatter and renders `1.1e-08`, `1.2e-08`, `1.3e-08`.
* **Suggested fix:** Use comma formatting only when values are large enough to benefit from thousands separators and will not underflow fixed-point display, e.g.:
  ```r
  labels = function(x) {
    span <- diff(range(x, na.rm = TRUE))
    if (is.finite(span) && span > 0 && span < 1e-4) format(x, trim = TRUE, digits = 4)
    else if (max(abs(x), na.rm = TRUE) >= 1000) scales::label_comma()(x)
    else format(x, trim = TRUE)
  }
  ```

### B2. `.opal_profile_shown()` turns `NULL` `components` / `fleets` into `list(value = numeric(0))` when `names = "internal"`
* **Location:** `opal-sensitivity.R:295-297`
* **Status:** Verified
* **Failing input & behaviour:**
  1. Any new-engine profile where every value fails to fit (`result$components` and `result$fleets` are stored as `NULL`), read with `opal_derived(none, "profile", names = "internal")` or created with `opal_profile(..., names = "internal")`.
  2. Any new-engine profile on a model with no index, composition, or prior (`cfg$likelihood$use[cfg$likelihood$component == "index"] <- FALSE`, no compositions, no priors, so `result$fleets` is `NULL`), read with `opal_derived(x, "profile", names = "internal")` or created with `opal_profile(fit, "log_B0", ..., names = "internal")`.
  Because `"fleets"` (and `"components"`) is present in `names(result)` with value `NULL`, executing `result[[terms]]$value <- numeric(0)` mutates `NULL` into `list(value = numeric(0))`—neither `NULL` nor a `data.frame`—whereas `names = "readable"` returns `NULL` (as `0464cfb6` did via `if (length(fitted))`).
* **Suggested fix:** Guard non-null tables before rewriting `value`:
  ```r
  for (terms in intersect(c("components", "fleets"), names(result))) {
    if (!is.null(result[[terms]])) {
      result[[terms]]$value <- internal$values[.opal_profile_point(result$table, result[[terms]])]
    }
  }
  ```

### B3. `.opal_profile_fleets()` crashes with an unclassed `data.frame` error on earlier stored profiles when `.opal_profile_terms()$fleets` is `NULL`
* **Location:** `opal-profile-plots.R:69-71`
* **Status:** Verified
* **Failing input & behaviour:** Take a `v7` profile stored before this branch (`"fleets"` absent from `names(result)`) on a model with no index, composition, or prior that counts, and call `plot_opal_profile(before, type = "fleets")`. `.opal_profile_terms(result$fits[[i]])$fleets` returns `NULL`, and `data.frame(value = result$table$value[i], NULL)` aborts with unclassed `simpleError: arguments imply differing number of rows: 1, 0` instead of returning `NULL` so `.opal_profile_panels()` raises the `opal_profile_plot` condition (`"this model has no index, composition or prior that counts..."`).
* **Suggested fix:** Guard `NULL` just as `opal-sensitivity.R:155` does:
  ```r
  do.call(rbind, lapply(which(is.na(result$table$error)), function(i) {
    by <- .opal_profile_terms(result$fits[[i]])$fleets
    if (!is.null(by)) data.frame(value = result$table$value[i], by)
  }))
  ```

### B4. When all fitted points fail checks (`all(!passes)`), `line = FALSE` (or 1 fitted point) emits a `ggplot2` warning and collapses all legend shapes to circles
* **Location:** `opal-profile-plots.R:205-214`
* **Status:** Verified (rendered plots inspected)
* **Failing input & behaviour:** Profile a multi-parameter model where every fitted point has `passes = FALSE` (common without `newton_steps` when `max_gradient_kkt > 1e-3`), and call `plot_opal_profile(x, type = "components", line = FALSE)` or `plot_opal_profile(x, type = "fleets", line = FALSE)` (or `line = TRUE` when only 1 point was fitted, where line 204 sets `line <- FALSE`). Because `d[fitted & d$passes, ]` has 0 rows and `geom_point(data = d[failed, ], shape = 4, show.legend = FALSE)` overrides `shape`, `scale_shape_manual` sees no mapped levels and emits:
  `Warning: No shared levels found between names(values) of the manual scale and the data's shape values.`
  Every legend entry renders as a solid circle while every plotted point is a cross (`shape = 4`) with no connecting lines, making similar colours (such as navy `Priors` `#013282` vs midblue `Length compositions` `#066AA7`, or nearby turbo colours) difficult to distinguish.
* **Suggested fix:** Pass `limits = shown` to the manual scales (or omit the mapped `shape` aesthetic / scale when `all(!d$passes[fitted])`) so `ggplot2` does not warn when `d[fitted & d$passes, ]` is empty.

---

## Should-Fix Findings

### S1. Zero-weight (`lambda = 0`) indices and compositions remain in `result$fleets` and draw flat `y = 0` panels in `type = "fleets"`
* **Location:** `opal-profile-plots.R:13-24`, `opal-profile-plots.R:268-274`
* **Status:** Verified (rendered plot inspected)
* **Failing input & behaviour:** Fit and profile `cfg <- weights(s301_config(estimate = c("B0", "recruitment_deviation"), rec_lambda = 1), "index", lambda = 0)` over `B0 = c(500, 700, 900)` and call `plot_opal_profile(prof, type = "fleets")`. Whereas `.opal_prior_terms()` removes zero-weight priors (`opal-profile-plots.R:30`; tested as `"One that counts for nothing has no row"` in `test-profile-plots.R:82-87`), `.opal_weigh_v7()` keeps `lambda = 0` index and composition records with `nll = 0`. As a result:
  1. `result$fleets` contains rows for `lambda = 0` indices and compositions (`objective = 0`) while omitting `lambda = 0` priors.
  2. `.opal_profile_panels()` does not raise `"this model has no index, composition or prior that counts"`; instead `plot_opal_profile(..., type = "fleets")` draws an `"Indices"` panel with a flat `cpue` line at `0` and caption `"Nothing changes between the values that were fitted."`, misleadingly implying the index likelihood is flat across `B0 = 500..900` rather than switched off.
* **Suggested fix:** Drop zero-weight index and composition records in `.opal_profile_terms()` (using `inputs$index_records$lambda != 0` and `inputs$composition_records$lambda != 0`, matching `.opal_prior_terms()` and `.opal_counted()` in `objective-terms.R:47`).

### S2. Fixed-parameter priors and absent components appear when `flat = TRUE`, and fixed priors create a redundant `"Sum"` line identical to a single changing line
* **Location:** `opal-profile-plots.R:83-100`, `opal-profile-plots.R:120-127`, `opal-profile-plots.R:143-153`
* **Status:** Verified (rendered plots inspected)
* **Failing inputs & behaviour:**
  1. **One fitted value in `type = "components"`** (`one` in `test-profile-plots.R:231-249`): `.opal_component_lines()` includes all 7 `.opal_component_words`, and `.opal_profile_changes()` returns all of them when `all(largest <= 1e-8)`. On a model with no weight compositions, initial deviations, or catch penalty, the legend still lists `"Weight compositions"`, `"Initial deviations"`, and `"Penalty on catch not taken"`, and the caption says `"Nothing changes between the values that were fitted."` even when only one value was fitted.
  2. **Only fixed priors in a requested panel**: With `prior_mapped_only = FALSE` (e.g. `preset = "legacy"`) and priors only on fixed parameters (`selectivity`, `growth_*`, `length_comp_theta`), `plot_opal_profile(x, type = "fleets", component = "prior")` hits `all(largest <= 1e-8)` and plots all 7 fixed-parameter priors + `"Sum"` as flat lines at `0`, contradicting `?plot_opal_profile` (`opal-profile-plots.R:331-332`: *"What does not change at all, such as the prior of a fixed parameter, is left out without a word"*).
  3. **One changing prior + fixed priors**: With `prior_mapped_only = FALSE`, a prior on estimated `B0`, no prior on `catchability`, and a prior on fixed `selectivity`, `.opal_fleet_lines()` sees `length(unique(p$line)) == 2L` (`"B0"` and `"selectivity"`) and adds `"Sum"` before `.opal_profile_changes()` silently drops `"selectivity"`. `"Priors"` then draws both `"Sum"` and `"B0"` with identical `change` values at every point and nothing in `"Left out"`.
* **Suggested fix:**
  * In `.opal_component_lines()`, omit components that have no data/terms in the model (or are `0` at every fitted point) even when `flat = TRUE`.
  * Distinguish `length(unique(lines$point)) == 1L` (`"Only one value was fitted."`) from `>= 2` fitted values where `all(largest <= none)` (where non-changing fixed priors should still be excluded or reported accurately).
  * In `.opal_profile_changes()`, drop a panel's `"Sum"` row if only one non-sum line had `largest > none` in that panel (so `"Sum"` is not drawn on top of the sole active fleet/prior).

### S3. `.opal_line_looks()` gives adjacent turbo colours the same linetype and shape at `n = 27, 28, 38..42` (and same shape for `n >= 7` when `line = FALSE`), which the test misses
* **Location:** `opal-profile-plots.R:235-246`, `test-profile-plots.R:193-205`
* **Status:** Verified (rendered 27-line plot inspected)
* **Failing input & behaviour:** Call `.opal_line_looks(paste("line", 1:27))` (or plot `type = "fleets"` on an assessment with 27 combined indices, composition fleets, and priors). `order((seq_len(n) - 1L) %% 4L, seq_len(n))` groups indices into 4 blocks of length `~n/4`, while `(type, shape)` repeats every `lcm(4, 5) = 20` lines. Moving by one block shifts the turbo colour index `at` by only `1`, so at `n = 27` and `28`, 6 pairs of lines 20 positions apart (`2 & 22`, `3 & 23`, ..., `7 & 27`) receive adjacent turbo colours (`|at_i - at_j| == 1`) **and** identical linetype **and** identical shape; at `n = 38..42`, up to 20 pairs have `|at_i - at_j| == 2` with identical linetype and shape. With `line = FALSE` (where `linetype` is invisible), close-colour shape collisions begin at `n = 7` and reach 25 pairs at `n = 20, 21` (`20 / 4 = 5`, matching the 5-shape cycle). The test loop in `test-profile-plots.R:193` checks `c(1, 3, 6, 7, 12, 22, 30)`, skipping `27` and `28`.
* **Suggested fix:** Space turbo colours using a coprime/low-discrepancy stride (for example `colour[order(((seq_len(n) - 1L) * 0.61803398875) %% 1)]` or `order((seq_len(n) - 1L) %% 7L, seq_len(n))`, verified against both `(type, shape)` period 20 and `shape`-only period 5), and test all `n` in `7:50` in `test-profile-plots.R`.

### S4. Two tests in `test-profile-plots.R` pass even if the behaviour they target is broken or removed
* **Location:** `test-profile-plots.R:190-192`, `test-profile-plots.R:254-262`
* **Status:** Verified
* **Failing input & behaviour:**
  1. `test-profile-plots.R:254-262` tests `.opal_profile_at_fit()` on an element with `element > 1` using `"recruitment_deviation[2003]"`, which has `transform = "none"` and `scale = "none"`. Its readable and internal values are equal (`at`), so `expect_equal(line(), at)` and `expect_equal(line(names = "internal"), at)` would still pass if `.opal_profile_at_fit()` ignored `names = "internal"` or unit conversion for `element > 1`.
  2. `test-profile-plots.R:190-192` unit-tests `.opal_ordered_lines()` directly, but every `plot_opal_profile()` call in the file already receives fleets in configuration order from `.opal_weigh_v7()`. Replacing `thin <- .opal_ordered_lines(...)` at `opal-profile-plots.R:183` with `thin <- unique(d$line[!d$sum])` passes all tests.
* **Suggested fix:** Test `xintercept` under both `names = "readable"` and `names = "internal"` on `"survey:catchability"` (`log_cpue_q`, `element = 2`, log-transformed) or a `dt = 0.5` rate/selectivity slot, and test `plot_opal_profile(type = "fleets")` on a model with both length and weight compositions where fleet 1 is filtered out of `"Length compositions"` by `min_fraction` but kept in `"Weight compositions"`.

---

## Nits

### N1. `?opal_profile` points to `xtabs()` in "the examples", which only `?opal_derived` has
* **Location:** `opal-sensitivity.R:38-39`, `opal_profile.Rd:59-60`
* **Status:** Verified
* **Failing input & behaviour:** `?opal_profile` states *"`xtabs()` puts them side by side (see the examples)"*, but `opal_profile`'s `@examples` (`opal-sensitivity.R:77-91`) has no `xtabs()` call—the `xtabs()` example was added to `opal-posterior.R:30-33` (`?opal_derived`).
* **Suggested fix:** Change `(see the examples)` in `R/opal-sensitivity.R:38-39` to `(see the examples of [opal_derived()])`, or include a one-line `xtabs()` example in `?opal_profile`.

### N2. Single-panel `type = "fleets"` caption still says `"Each panel has its own axis."`, and `.opal_left_out_text()` writes `"indices of <index>"`
* **Location:** `opal-profile-plots.R:195-199`, `opal-profile-plots.R:249-257`
* **Status:** Verified (rendered plots inspected)
* **Failing inputs & behaviour:**
  1. `plot_opal_profile(fit, type = "fleets", component = "length_composition")` (from `?plot_opal_profile`'s `@examples`) renders a single panel, yet `panels <- any(nzchar(lines$panel))` is `TRUE`, so the caption still says `"Each panel has its own axis."`.
  2. When index `"cpue"` is left out of `"Indices"`, `paste0(tolower(names(text)), " of ", text)` produces `"indices of cpue"` (`"cpue"` is the index name itself, not a fleet owning indices, and is singular).
* **Suggested fix:** Include `"Each panel has its own axis."` only when `length(unique(d$panel)) > 1L`, and format panel prefixes in `.opal_left_out_text()` as e.g. `sprintf("%s (%s)", tolower(names(text)), text)` or `"index cpue"` / `"indices cpue and survey"`.

### N3. `component` is not validated when `type = "fleets"` and no profile value could be fitted
* **Location:** `opal-profile-plots.R:350-356`
* **Status:** Verified
* **Failing input & behaviour:** On a profile where all points failed (`nothing == TRUE`), `plot_opal_profile(none, type = "fleets", component = "invalid")` (or `component = 1`) bypasses `.opal_profile_panels()` and returns the empty plot instead of raising `opal_profile_plot`.
* **Suggested fix:** Check `!is.null(component)` membership in `.opal_fleet_components` alongside `min_fraction` and `line` before checking `nothing`.

### N4. Minor code simplifications without changing results
* **Location:** `opal-profile-plots.R:28-30`, `opal-profile-plots.R:131-137`, `opal-profile-plots.R:171-184`, `opal-profile-plots.R:355`
* **Status:** Verified
* **Details & suggested simplifications:**
  * In `.opal_prior_terms()`, `if (inputs$options$lambda_prior == 0) return(NULL)` followed by `p <- inputs$priors[inputs$priors$use & inputs$priors$lambda != 0, , drop = FALSE]` avoids `rep(inputs$options$lambda_prior != 0, nrow(p))` and a second data-frame subset.
  * `.opal_profile_fleet_labels(x)` is called twice for every `type = "fleets"` plot (`line 355` and `line 183`, rebuilding `.opal_plot_meta(x)`'s calendar twice) and once unnecessarily for `type = "components"`, while re-implementing part of `.opal_plot_fleet_labels()` (`plot-meta.R:45-52`). Computing `labels` once and passing it through (and delegating to `.opal_plot_fleet_labels()`) avoids duplicate work and keeps empty-string / second-collision handling consistent.
  * Guarding the `gaps` block (`lines 171-177`) with `if (length(gaps))` skips deduplicating `d` when every profile point succeeded and replaces the `for` loop `rbind` with a single replicated index.

---

## Design Questions (Non-Blocking)

1. **`result$fleets$target` for priors under `names = "internal"` (`opal-sensitivity.R:295-297` vs `opal-profile-plots.R:110-114`):**
   `opal_derived(x, "profile", names = "internal")$fleets` converts `value` to the internal scale (`log_B0`), while keeping `target` for `component == "prior"` as readable parameter names (`"B0"`, `"catchability"`, `"selectivity"`, explicitly asserted at `test-profile-plots.R:64`), whereas `plot_opal_profile(x, names = "internal", type = "fleets")` translates those prior targets to internal vector names (`"log_B0"`, `"log_cpue_q"`, `"par_sel"`). Is keeping readable `target` names in the `internal` table intentional, or should `opal_derived(..., names = "internal")$fleets` rename prior targets too?
2. **`min_fraction` denominator and y-axis scaling when many fleets reinforce `"Sum"` (`opal-profile-plots.R:147-151`):**
   `of_panel` is computed across all lines in the panel *including* `"Sum"`. When `m` fleets or indices agree in direction, `"Sum"` is `m` times larger than a typical fleet: (a) if `min_fraction > 1 / m` (e.g. 12 fleets at `min_fraction = 0.1`), every individual fleet is dropped and `"Sum"` appears alone in the panel; and (b) when kept, `"Sum"` stretches the panel's y-axis by `m`, compressing individual fleet curves into the bottom `1 / m` of the panel. Comparing `min_fraction` against `max(largest[!lines$sum])` when non-zero would guarantee at least the largest individual fleet remains visible for any `min_fraction < 1`.
3. **Single global colour/shape scale across all panels of `type = "fleets"` (`opal-profile-plots.R:183-214`):**
   Sharing one `colour`/`linetype`/`shape` scale across `"Indices"`, `"Length compositions"`, `"Weight compositions"`, and `"Priors"` keeps a fleet's colour consistent between length and weight compositions, at the cost that a model with e.g. 3 indices, 3 fleets, and 2 priors has 8 thin lines overall and switches every panel from the 6 brand colours onto the turbo palette.
4. **Vertical fit line on `type = "total"` (`opal-profile-plots.R:375-383`):**
   `type = "components"` and `"fleets"` mark the fit's estimate with a vertical dashed line, whereas `type = "total"` only draws `geom_hline(yintercept = 0)`. When `values` does not include the exact MLE (or lies entirely to one side of the MLE), `type = "total"` does not show where on the x-axis the fit's estimate lies.

---

## Checked and Found Clean

* **Profile fitting & numerical invariance (`opal-sensitivity.R:125-187`):** Conditional optimisation, bounds, maps, KKT gradient checks, biological checks, `table`, and `components` are unchanged; replacing `opal_report(candidate)` with `.opal_profile_terms(candidate)` on `event_walk` uses the identical `.opal_numeric_pass()` and avoids a duplicate pass per point.
* **Component & fleet additive invariants across features:** Verified in R 4.6.2 (to `< 1e-12`) across both `"default"` and `"legacy"` presets, non-unit data and prior `lambda` weights, `prior_mapped_only` (`TRUE` and `FALSE`, preserving the held parameter's prior), multiple indices on the same survey fleet, time-split catchability versions, shared catchability across indices (counting the shared prior once under `"default"` and per-element under `"legacy"`, matching the objective), and models combining `index`, `length_composition`, `weight_composition`, and `prior`.
* **Random-effects integration line (`opal-profile-plots.R:95-99`):** Verified on both `"event_walk"` and `"0.2.0"` Laplace models that `"Integration of random effects"` plus `sum(components)` equals `table$objective` to machine precision, and is omitted on fixed-effect models.
* **Unsorted values, failed fits (gaps), failed checks (crosses), and out-of-range estimates:** Verified that `geom_line(na.rm = TRUE)` breaks straight segments cleanly at unfitted points even when `values` was supplied out of order, draws lines through failed-check crosses, expands the x-axis cleanly to include `geom_vline` when the fit's estimate lies outside `values`, and handles fleets named `"Sum"` or sharing a display label without merging distinct fleets.
* **Engine gating, stored-point migration, and documentation examples:** `0.2.0` fits work for `type = "total"` and `"components"` and abort with `opal_profile_plot` for `type = "fleets"`; `opal_read()` migration (`opal-object.R:74-160`) remains compatible because `fleets$target` stores readable parameter names; and both the new `@examples` in `opal_derived.Rd` and the new chunk in `assessment-tools.qmd` execute cleanly.
