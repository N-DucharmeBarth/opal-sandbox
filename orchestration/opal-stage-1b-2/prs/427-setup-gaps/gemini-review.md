# Code Review: `tmp-427-setup-gaps` (`537af4df...946fb70c`)

Reviewed on Windows with **R 4.6.2 (2026-10-29)** against commit `946fb70c`.

---

## Blocking

### 1. `.opal_check_names_text()` and `.opal_mark_utf8()` fail on `"C"` locale on Windows (breaking CI), crash on `"bytes"` encoding, and miss invalid `"UTF-8"` strings
* **Location:** [opal-structure.R:785-814], [opal-setup.R:95], [test-opal-setup-gaps.R:458-468]
* **Status:** **Verified** (the branch's own test suite fails with `FAIL 2` at `test-opal-setup-gaps.R:465-466` on Windows R 4.6.2).
* **Failing inputs & what happens:**
  1. **Unmarked UTF-8 in `"C"` locale on Windows:**
     ```r
     accented <- rawToChar(as.raw(c(0x63, 0x61, 0x66, 0xc3, 0xa9))) # "café", Encoding "unknown"
     Sys.setlocale("LC_CTYPE", "C")
     opal_setup(gaps_rename(engine_config(), "a", accented))
     opal_setup(gaps_rename(setup_legacy_config("opakapaka"), "fleet_1", accented))
     ```
     On Windows (`win_iconv`), when `LC_CTYPE = "C"` (`l10n_info()$codepage == 0`), `iconv(x, "", "UTF-8")` does not return `NA`: it strips the 8th bit and returns `"cafC)"`. `.opal_check_names_text()` therefore lets `accented` pass. On the 2-fleet `engine_config()`, `opal_setup()` succeeds with raw bytes (causing `test-opal-setup-gaps.R:465-466` to fail); on 3-fleet `opakapaka`, `.opal_engine_inputs()` crashes with an unclassed `simpleError`: `Character encoding must be UTF-8, Latin-1 or bytes`. Moreover, `iconv(value, "", "UTF-8", sub = "byte")` at [opal-structure.R:793] also produces `"cafC)"` instead of `"caf<c3><a9>"` on Windows.
  2. **`Encoding(x) == "bytes"`:**
     ```r
     b <- rawToChar(as.raw(c(0x63, 0x61, 0x66, 0xe9))); Encoding(b) <- "bytes"
     opal_setup(gaps_rename(engine_config(), "a", b))
     ```
     `.opal_mark_utf8(cfg)` at [opal-setup.R:95] calls `enc2utf8(x)` before phase `"format"` and aborts with an unclassed `simpleError`: `translating strings with "bytes" encoding is not allowed`.
  3. **Invalid bytes marked `"UTF-8"`:**
     ```r
     u <- rawToChar(as.raw(c(0x63, 0x61, 0x66, 0xe9))); Encoding(u) <- "UTF-8"
     opal_setup(gaps_rename(setup_legacy_config("opakapaka"), "fleet_1", u))
     ```
     Because `.opal_check_names_text()` gates on `Encoding(x) == "unknown"`, `!validUTF8(u)` passes `opal_setup()` silently and later triggers R warnings/errors on string/regex operations (`grepl()`).
* **Suggested fix:**
  * In `.opal_mark_utf8()`, skip strings with `Encoding(x) == "bytes"` and skip conversion when in an ASCII/`"C"` locale (`!l10n_info()$"UTF-8" && !l10n_info()$"Latin-1" && !l10n_info()$MBCS`).
  * In `.opal_check_names_text()`, flag `!is.na(x)` when `Encoding(x) == "bytes" | !validEnc(x) | (Encoding(x) == "unknown" & (is.na(iconv(x, "", "UTF-8")) | (!l10n_info()$"UTF-8" & !l10n_info()$"Latin-1" & !l10n_info()$MBCS & grepl("[^\x01-\x7f]", x, useBytes = TRUE))))`.
  * Format invalid bytes directly from `charToRaw(value)` (replacing bytes `< 0x20` or `> 0x7e` with `<%02x>`) or `iconv(..., "UTF-8", "ASCII", sub = "byte")` so Windows `"C"` locale prints `'caf<c3><a9>'`.

---

### 2. `setup_bins_narrow` still names fleets with `lambda = 0` (even when all fleets have `lambda = 0`)
* **Location:** [opal-setup.R:2059-2065], [test-informing-checks.R:250], [test-informing-checks.R:290-309]
* **Status:** **Verified**.
* **Failing input & what happens:**
  ```r
  cfg <- engine_config(length_bins = c(start = 0, width = 20, count = 6))
  cfg <- weights(cfg, "length_composition", "b", lambda = 0)
  opal_setup(cfg)$messages
  ```
  Both `"0.2.0"` and `"event_walk"` emit `setup_bins_narrow` naming `'a' and 'b'` (`"... so the data cannot resolve the fit within a model bin"`), and still emit `setup_bins_narrow` when *every* fleet has `lambda = 0`. The same happens on `off` in `test-informing-checks.R:297` (`fleet_1` at `lambda = 0` is still named in `opal_setup_bins_narrow`). This contradicts Intended #4 (*"for fitted fleets only"*), [CONFIG-SPEC.md:2782] (*"observed composition bins the model fits"*), `.opal_setup_unweighted()` (*"of weight 0: not used in the fit"*), and the invariant in `test-informing-checks.R:290` (`"a fleet with lambda 0 is not named by any check of opal_setup()"`), where `"opal_setup_bins_narrow"` was added to `setup_ids` at line 250 without being added to the `lambda = 0` assertion loop at line 300.
* **Suggested fix:** In `.opal_setup_message_bins_narrow()`, filter `used` with `lik$use %in% TRUE & !(lik$lambda %in% 0)`. Add `"opal_setup_bins_narrow"` to the `lambda = 0` check in `test-informing-checks.R:290-309` (updating `named()`'s regex to match `'fleet_[0-9]'`).

---

### 3. `setup_dispersion_missing`'s multinomial command fails to remove theta rows of fleets without a `likelihood` row, leaving an unidentifiable free parameter on imports
* **Location:** [opal-setup.R:971-979], [opal-verbs.R:918-926], [opal-verbs.R:1106-1108]
* **Status:** **Verified**.
* **Failing input & what happens:**
  ```r
  src <- setup_legacy_sources()$opakapaka
  src$data$lf_switch <- 3L
  src$parameters$log_lf_tau <- rep(0, src$data$n_fishery)
  src$map$log_lf_tau <- factor(seq_len(src$data$n_fishery))
  cfg <- opal_from_legacy(src$data, src$calendar, src$parameters, src$map)
  # opakapaka has 3 fleets, length compositions only on fleet_1 and fleet_3.
  cfg$parameters <- subset(cfg$parameters, !(parameter == "length_comp_theta" & target == "fleet_1"))
  # Run the second command printed by setup_dispersion_missing:
  cfg <- weights(cfg, "length_composition", distribution = "multinomial")
  s <- opal_setup(cfg)
  ```
  `setup_dispersion_missing` states `"or use the multinomial for every fleet, which removes the theta rows of these compositions: cfg <- weights(cfg, \"length_composition\", distribution = \"multinomial\")"`. Because `weights(..., target = NULL)` only iterates over targets present in `cfg$likelihood` (`fleet_1`, `fleet_3`), `fleet_2`'s `length_comp_theta` row (`estimate = TRUE`, imported from `log_lf_tau[2]`) is **not** removed. Worse, `.opal_setup_unused_dispersion()` only checks fleets that have `use = FALSE` rows in `cfg$likelihood`, so `opal_setup(cfg)` succeeds without even `setup_dispersion_unused` and produces `s$inputs$map$log_lf_tau = factor(c(NA, 2, NA))` — an estimated `log_lf_tau` parameter on a multinomial model with identically zero gradient.
* **Suggested fix:** When `weights(cfg, component, target = NULL, distribution = "multinomial")` runs, also remove `parameter` rows for that component's dispersion parameter in `group` whose `target` has no `component` row in `cfg$likelihood` (or include an explicit removal call when such orphan rows exist).

---

## Should-fix

### 4. 1-ULP upward rounding on weight composition edges falsely triggers `setup_bins_narrow`
* **Location:** [opal-setup.R:2048-2054], [opal-structure.R:423-431], [test-opal-setup-gaps.R:557-558]
* **Status:** **Verified**.
* **Failing input & what happens:**
  ```r
  edges <- 1e-5 * seq(10, 100, by = 10)^3 * (1 + .Machine$double.eps) # or * (1 + 1e-11)
  opal_setup(gaps_weight_config(edges), engine = "event_walk")$messages
  ```
  `setup_bins_narrow` is emitted even though the observed edges equal the converted model length grid to 1 ULP (`2.2e-16`). `test-opal-setup-gaps.R:557` only tested `* (1 - 1e-11)`, which shifts interior edges *downward* into narrower lower weight bins (`a * L^b` has strictly increasing bin widths for `b > 1`). Shifting *upward* by even 1 ULP gives `rebin_matrix(model, obs)` a `~1e-16` entry in the next, wider model bin (`0.08-0.27` kg, width `0.19`, for observed bin `0.01-0.08` kg, width `0.07`). Because `.opal_composition_mapping()` sets `nz <- w > 0` without snapping weight edges within `weight_edge_tol` (unlike length edges, which are snapped at [opal-structure.R:386]), `model_bin_last[1]` becomes `2`, `widest[1]` jumps to `0.19`, and `0.07 < 0.19 * (1 - 1e-8)` triggers `setup_bins_narrow`.
* **Suggested fix:** Snap `obs` to `weight_edges` within `weight_edge_tol` (default `1e-8 * min(diff(weight_edges))`, matching `.opal_engine_bin_grid()` at [engine-records.R:153-158]) before calling `rebin_matrix(model, obs)`, or require non-trivial overlap (`overlap > tol`) when determining `model_bin_first` / `model_bin_last`. Test both `1 - 1e-11` and `1 + 1e-11`.

---

### 5. Untargeted `parameters` rows with an unknown parameter or wrong `quantity` are reported twice, with a false second message
* **Location:** [opal-setup.R:509-510], [opal-setup.R:533-550], [opal-setup.R:586-592]
* **Status:** **Verified**.
* **Failing input & what happens:**
  ```r
  cfg <- engine_config()
  cfg$parameters$quantity[cfg$parameters$parameter == "B0"] <- "index_observation"
  opal_setup(cfg)
  ```
  `opal_setup()` reports **two** `setup_reference` problems for the single row:
  1. `` `parameters` row (index_observation, B0, stock, NA) gives parameter 'B0' quantity 'index_observation'; it belongs to 'stock_recruit'. ``
  2. `` `parameters` has 1 row of 'B0' without a target (first: (index_observation, B0, stock, NA)); it takes one row for each index, named in `target`. `` *(false: `B0` takes no target).*

  Likewise, a row `(quantity = "index_observation", parameter = "zz_unknown", target = NA)` reports both that `'zz_unknown'` does not exist and that `'zz_unknown'` takes one row for each index; and `(quantity = "growth", parameter = "length_comp_theta", target = NA)` reports two errors for one row. `no_target <- which(untargeted)` is computed before the loop checks `spec` and `allowed`.
* **Suggested fix:** Collect `no_target` inside the loop only after `spec` is non-`NULL` and `pt$quantity[i] %in% allowed` (just as `with_version` already does), and restrict `untargeted` at line 509 to rows with a valid `(parameter, quantity)` pair.

---

### 6. `setup_bins_narrow` inspects raw bins before `min_size` / `max_size` tail pooling or truncation
* **Location:** [opal-setup.R:2033-2055], [opal-structure.R:315-316]
* **Status:** **Verified**.
* **Failing input & what happens:**
  ```r
  d <- engine_data()
  c1 <- d$compositions[d$compositions$fleet == "a" & d$compositions$year == 2001, ][1:7, ]
  c1$bin_lower <- c(0, 5, 10, 20, 30, 40, 50)
  c1$bin_upper <- c(5, 10, 20, 30, 40, 50, 60)
  c1$count <- 5
  d <- opal_data(fleets = d$fleets, catch = d$catch, indices = d$indices, compositions = c1)
  cfg <- engine_config(data = d, length_bins = c(start = 0, width = 10, count = 10))
  cfg <- weights(cfg, "length_composition", min_size = 10, tails = "truncate") # or "accumulate"
  s <- opal_setup(cfg, engine = "event_walk")
  ```
  `s$engine_inputs$schemes[[1]]$edges` is `c(10, 20, 30, 40, 50, 60)` — every bin entering the likelihood is 10 cm wide, matching the 10 cm model grid with zero splitting — yet `setup_bins_narrow` is still emitted because `.opal_composition_mapping()` maps unpooled sample edges before `min_size` / `max_size`.
* **Suggested fix:** Evaluate narrow bins on the kept bin edges after applying each `(fleet, type)`'s `min_size`, `max_size`, and `tails` rule (as `.opal_engine_scheme()` and `prep_*_data()` do).

---

### 7. Partition-grouped `likelihood` rows misfire `setup_dispersion_missing` and produce failing `weights()` calls
* **Location:** [opal-setup.R:959-966], [opal-setup.R:1018-1035]
* **Status:** **Verified**.
* **Failing inputs & what happens:**
  1. **False `setup_dispersion_missing` when a disabled group row is Dirichlet and the active group row is multinomial:**
     Partition `cfg <- partition(engine_config(), sex = TRUE)`, give fleet `"a"` `(group = "female", use = FALSE, distribution = "dirichlet_multinomial")` and `(group = "male", use = TRUE, distribution = "multinomial")`, and remove `length_comp_theta` rows. Because `r` at line 959 does not filter `lik$use %in% TRUE` while `.opal_setup_composition_fleets()` sees `"a"` as `use = TRUE` (from `"male"`), `opal_setup()` aborts in `"counts"` with `setup_dispersion_missing` for `"a"`. Swapping the two rows' `use` flags causes `match(fleets, lik$target)` in `.opal_setup_theta_calls()` to read `"multinomial"` first and print `Add the row with: cfg <- weights(cfg, "length_composition", target = "a", distribution = "multinomial")`.
  2. **Printed `weights()` call fails when `likelihood` rows are grouped (`group != "all"`):**
     When `length_composition` rows are in `group = "female"` and `group = "male"` (no `group = "all"` row) and theta rows are absent, the printed command `cfg <- weights(cfg, "length_composition", distribution = "dirichlet_multinomial")` omits `group` and errors with `opal_verb_no_rows: weights(): likelihood has no length_composition rows for group 'all'`.
* **Suggested fix:** Filter `r` to `lik$use %in% TRUE`, check dispersion rows by `(target, group)` (matching `.opal_setup_unused_dispersion()`), read `distribution` and `lambda` from the active `(target, group)` rows rather than `match(fleets, lik$target)`, and emit `group = ...` in `.opal_setup_theta_calls()` when `group != "all"`.

---

### 8. Printed `weights()` call on an import without `log_lf_tau` / `log_wf_tau` invalidates the legacy composition hash and recomputes `inputs$data`
* **Location:** [opal-setup.R:1018-1035], [opal-legacy.R:838-845]
* **Status:** **Verified**.
* **Failing input & what happens:**
  Import `opakapaka` with `src$data$lf_switch <- 3L`, pre-import `src$data$lf_n[] <- 25` (`lf_n_fi` likewise), and `src$parameters$log_lf_tau <- NULL`. Running the printed calls (`weights(...)` + `parameter_values(...)`) changes `cfg$likelihood$origin` from `"preset"` to `"user"` even though `distribution` was already `"dirichlet_multinomial"`. Because `.opal_legacy_hash_derived()` hashes `lik` including `origin`, `derived_ok` becomes `FALSE`: `opal_setup()` emits `Parameters and compositions changed since import` and recomputes `lf_obs_in`, `lf_n`, `lf_n_fi`, `lf_obs_data`, `lf_obs_flat`, and `lf_obs_prop` from the tables, diverging from the same import when `log_lf_tau` was supplied up front.
* **Suggested fix:** Drop the informational `origin` column before hashing `lik` in `.opal_legacy_hash_derived()` and `.opal_legacy_hash_weights()` (per [CONFIG-SPEC.md:572-575]), or keep `origin` unchanged in `weights()` when no likelihood value changes and only a missing dispersion row is added.

---

### 9. `timing` checks miss duplicate `movement` steps with differing `target`s and silently accept extra `index` / `composition` rows with `target = NA`
* **Location:** [opal-structure.R:597-605], [test-opal-setup-gaps.R:415-427]
* **Status:** **Verified**.
* **Failing inputs & what happens:**
  1. **`movement` key includes `target`:** [CONFIG-SPEC.md:588,599] and `timing()` ([opal-verbs.R:446-448]) specify `target = NA` for `movement` and at most one movement row per step. Because line 603 keys `movement` by `c("process", "target", "step")` and nothing checks `is.na(target)` for `movement`, `cfg <- move(partition(engine_config(), areas = c("north", "south")), from = c("north", "south"), to = c("south", "north"))` plus a second `movement` row at `step = NA` with `target = "north"` passes `"structure"` without `setup_duplicate` or `setup_reference` (note `test-opal-setup-gaps.R:417` itself wrote `rows$target <- "stock"` on `movement` rows).
  2. **Extra `target = NA` observation timing rows pass silently:** Appending two identical `(process = "index", target = NA, step = 1L, year = 2001L, ...)` rows alongside valid `timing` rows passes `opal_setup()` with `0` problems on both engines (`targeted` skips `is.na(target)` in `"structure"`, and `.opal_setup_check_observation_timing()` only checks that each *data* observation has a `timing` row).
* **Suggested fix:** Key `movement` by `c("process", "step")`, report `setup_reference` if a `movement` row has `!is.na(target)` (and set `rows$target <- NA_character_` in `test-opal-setup-gaps.R:417`), and ensure `index`, `composition`, and `catch` `timing` rows with `is.na(target)` cannot pass `opal_setup()` when valid rows already cover the data.

---

## Nit

### 10. `test-opal-setup-fuzz.R`'s `narrow_bins` targeted edit never checks `setup_bins_narrow`, and `fuzz_expected_ids` pools across models
* **Location:** [test-opal-setup-fuzz.R:355-361], [test-opal-setup-fuzz.R:543], [test-opal-setup-fuzz.R:859-862]
* **Status:** **Verified**.
* **Failing input & what happens:** `fuzz_expected_ids$narrow_bins` is `"setup_parameter_value"`, which comes only from `opakapaka`'s length-basis `fecundity` and `maturity` vectors having stale bin counts after `fuzz_recalendar_bins()`; on `verbs` and `weights`, `opal_setup()` runs under `suppressMessages()`, builds, and never checks `setup_bins_narrow`. Reverting `.opal_setup_message_bins_narrow()` leaves `test-opal-setup-fuzz.R` passing. Pooling `ids <- unlist(...)` across `opakapaka`, `verbs`, and `weights` at lines 859-862 also means a check that silently passes on two of the three models still satisfies `expect_setequal`.
* **Suggested fix:** Assert expected error IDs per applicable `(model, edit)` rather than pooling across models, and handle `narrow_bins` as a message/harmless edit (resizing length-basis vectors on `opakapaka`).

### 11. Fleet order in `setup_dispersion_missing` and `setup_bins_narrow` depends on `cfg$likelihood` row order
* **Location:** [opal-setup.R:965], [opal-setup.R:1097], [opal-setup.R:2061]
* **Status:** **Verified**.
* **Failing input & what happens:** Reversing the row order of `cfg$likelihood` changes the fleet order in `setup_dispersion_missing` (and its printed `target = c(...)`) and in `setup_bins_narrow`, because `intersect(x, y)` preserves the order of `x` (`r$target` / `used`), discarding the `method = "radix"` sort in `.opal_setup_composition_fleets()`.
* **Suggested fix:** Put the radix-sorted (or `cfg$data$fleets$fleet`-ordered) vector first in `intersect(...)`.

### 12. Minor stale text in `CONFIG-SPEC.md` (`setup_dm_integerization`) and first-row-only `""` check in `with_version`
* **Location:** [CONFIG-SPEC.md:2770], [opal-setup.R:583]
* **Status:** **Verified**.
* **Details:**
  * `CONFIG-SPEC.md:2770` still says `setup_dm_integerization` prints `weights()` `"where a named fleet has var_adjust other than 1 or no theta row"` and `parameter_values()` `"(no engine parameter, or fixed by the map)"`; `opal_setup()` now stops in `"counts"` on missing theta rows before reaching `"inputs"` (making `!all(fleets$theta_row[named])` at [composition-schemes.R:582] unreachable).
  * At [opal-setup.R:583], `if (pt$version[i] %in% "") ", not \"\""` checks only the first row `i` for that parameter; if row 1 has `"v2"` and row 2 has `""`, the `, not ""` hint is skipped (`any(pt$version[with_version][pt$parameter[with_version] == pt$parameter[i]] == "")` covers all rows of the parameter).

---

## Design Questions

1. **Existing `estimate = TRUE` theta rows when `lambda = 0`:** When a theta row is *missing* for a zero-weight fleet, `setup_dispersion_missing` adds it with `estimate = FALSE`. However, if a user starts from the default preset (where theta rows already exist with `estimate = TRUE`) and sets `weights(cfg, "length_composition", "b", lambda = 0)`, `"b"`'s theta stays `estimate = TRUE` (identified only by its prior, or singular without one) because `.opal_setup_unused_dispersion()` ([opal-setup.R:1915]) only maps off `use = FALSE`, not `lambda = 0`. Should `lambda = 0` also hold dispersion fixed (or emit `setup_dispersion_unused`)?
2. **Multiple `length_weight` versions with weight compositions:** `.opal_setup_length_weight()` ([opal-setup.R:2075-2083]) returns `NULL` when `length(v) != 1L`, skipping `setup_bins` and `setup_bins_narrow` for weight compositions when partitions or steps have distinct `length_weight` versions (which `.opal_engine_bin_grid()` in `event_walk` supports). Should bin checks iterate over active `length_weight` versions once stages 8 / 11a land?
3. **`.opal_row_key()` 4-column truncation on `timing` duplicates:** `.opal_row_key()` formats only the first 4 columns `(process, target, step, year)` of `timing`, so `.opal_check_keys()` sums counts across distinct duplicated keys in the same `(process, target, step, year)` (e.g., two duplicated monthly observations in one annual step report `"has 4 rows with the same process, target, year, month and season"`). Should `.opal_row_key()` include non-`NA` `month`/`season`/`fraction` for `timing` rows, as it does for `version_map$month`?

---

## Checked and Found Clean

* **Sound configurations unchanged (Intended #5):** Verified by diff inspection and test runs (`test-opal-setup.R`, `test-engine-messages.R`, `test-opal-structure.R`, `test-setup-start-messages.R`, `test-spec-369-dm-rounding.R`, `test-opal-setup-fuzz.R`, `test-io-yft-new-interface-part1.R`) that no code path alters `inputs`, `engine_inputs`, `sel_versions`, `names`, or `config` on valid configurations.
* **Seasonal, split-catch, multi-pulse, unused-fleet, saved, CSV, and tibble configurations:** Verified wrap-around seasons (Dec–Feb with `year_start_month = 6`), multi-pulse catch at distinct fractions (`0` and `0.5`), split catch across sub-annual steps, fleets with `use = FALSE` or samples outside the calendar, marked `"latin1"` names, and UTF-8 `Encoding == "UTF-8"` configurations loaded in `"C"` locale all set up without false refusals.
* **Direct `prep_lf_data()` and `prep_wf_data()` warnings preserved (Intended #4):** Verified `R/composition-schemes.R` is untouched and `test-composition-schemes-prep.R` / `test-string-options.R` warnings still fire on direct calls, while `.opal_setup_inputs()` muffles `^(LF|WF) scheme [0-9]+ has observed bins narrower than` inside `opal_setup()`.
* **Phase cascading & `phases` table suppression:** Verified `.opal_setup_check_parameter_references()` marks `with_version` and `no_target` rows unsound (`sound[...] <- FALSE`), preventing cascading `setup_phases` errors in `.opal_setup_check_phase_references()` and preventing `length_weight_a/b <= 0` (caught in `"values"`) from reaching `rebin_matrix()` in `"likelihood"`.
* **Existing test updates:** Verified changes in `test-engine-messages.R` (tightened by removing the `(narrow bins)` exception), `test-opal-setup.R`, `test-setup-start-messages.R`, `test-spec-369-dm-rounding.R`, `test-opal-setup-catalogue.R`, and `vignettes/io-yft-new-interface.qmd` accurately reflect the new checks without loosening coverage (apart from `test-informing-checks.R` in Blocking #2 and `test-opal-setup-fuzz.R` in Nit #10).
