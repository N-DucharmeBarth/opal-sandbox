<!-- Gemini review of #369 (21607e32), run by the user 2026-12-23; local paths shortened -->

# Code Review: `369-dm-rounding-message` (Issue #369)

- **Branch / Range:** `N-DucharmeBarth/opal:369-dm-rounding-message` (`21607e32`) vs `N-DucharmeBarth-NOAA/opal:dev` (`1e212697`) — 5 commits, 11 files changed (`+1005 / -25`). *(Note: no open or closed PR object exists yet on GitHub for `369-dm-rounding-message` on either `N-DucharmeBarth-NOAA/opal` or `N-DucharmeBarth/opal`; commit messages on `origin/dev..HEAD` and issue `#369` were reviewed after findings were written.)*
- **Environment & Test Run:** R 4.6.2 (`2026-10-29 ucrt`) on Windows.
  `devtools::test(filter = "dm-rounding|setup-start-messages|prep-lf|prep-wf|composition-schemes|opal-legacy|opal-setup-catalogue")` passed with **`0` failures, `27` expected test warnings, `1` skip** (`OPAL_EXTENDED_TESTS` at [test-opal-legacy.R](tests/testthat/test-opal-legacy.R#L971)), and **`2708` passing expectations**.

---

## Blocking Findings

### 1. Printed `parameter_values(..., estimate = TRUE)` call errors or silently skips fleets when `<type>_comp_theta` rows are absent from `cfg$parameters` or shared with an unaffected fleet

- **Location:** [composition-schemes.R](R/composition-schemes.R#L408-L410), [composition-schemes.R](R/composition-schemes.R#L437-L442), [opal-legacy.R](R/opal-legacy.R#L1169-L1181), [opal-legacy.R](R/opal-legacy.R#L1803-L1813) (interacting with [opal-verbs.R](R/opal-verbs.R#L128-L138)).
- **Status:** **Verified** (all three failure modes reproduced in R 4.6.2).
- **Why it is blocking:** Violates Intended Design Decision #5 (*"every call it prints runs as printed and does what the message says"*) and [DESIGN.md](dev/DESIGN.md#L33-L45) §2 Principle 1 / [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L76-L90) §2 (direct data-frame editing of `cfg` tables is a first-class supported interface).
- **Concrete failing inputs and what happens:**
  1. **No `<type>_comp_theta` rows in `cfg$parameters` (`opal_verb_unknown_parameter`):** `.opal_adapter_parameter_table()` ([opal-legacy.R](R/opal-legacy.R#L1176-L1180)) synthesizes temporary fixed `length_comp_theta` / `weight_comp_theta` rows (`estimate = FALSE`, mapped to `NA` in `map$log_lf_tau`) when `cfg$parameters` lacks them, without writing them back to `cfg$parameters`. This occurs whenever `distribution` is set by table edit on a `preset = "legacy"` config, after `weights(..., distribution = "multinomial")` removed dispersion rows, or on a `0.2.0` legacy import whose `parameters` lacked `log_wf_tau` once any parameter is edited:
     ```r
     cfg <- opal_config(first_year = 1, last_year = 2, preset = "legacy",
                        length_bins = list(min = 10, max = 30, width = 10))
     cfg <- fleets(cfg, add = c("f1", "f2"))
     cfg <- catch(cfg, data.frame(fleet = c("f1", "f2"), year = c(1, 1), catch = c(10, 10)))
     cfg <- compositions(cfg, data.frame(
       fleet = "f1", year = 1, type = "length",
       bin_lower = c(10, 20), bin_upper = c(20, 30), count = c(4.7, 0.3)))
     cfg <- selectivity(cfg, "s1", form = "logistic", parameters = c(l50 = 15, slope = 2), fleets = c("f1", "f2"))
     cfg <- biology(cfg, n_age = 4, natural_mortality = 0.2,
                    growth = list(linf = 28, k = 0.3, l1 = 12, l2 = 25, a1 = 1, a2 = 4, cv_young = 0.1, cv_old = 0.1),
                    length_weight = c(a = 1e-5, b = 3), maturity = c(l50 = 15, slope = 1))
     cfg <- recruitment(cfg, parameters = list(r0 = 1000, steepness = 0.8, sigma_r = 0.6))
     cfg$likelihood$distribution[cfg$likelihood$component == "length_composition"] <- "dirichlet_multinomial"

     s <- opal_setup(cfg)
     # Prints: cfg <- parameter_values(cfg, "length_comp_theta", target = "f1", estimate = TRUE)
     cfg <- parameter_values(cfg, "length_comp_theta", target = "f1", estimate = TRUE)
     # Error (opal_verb_unknown_parameter):
     #   parameter_values(): no parameter 'length_comp_theta' in the parameters table.
     ```
  2. **Subset of named fleets missing `<type>_comp_theta` rows (silent partial no-op, then `opal_verb_no_rows`):** On the same `cfg`, give `"f2"` the same `c(4.7, 0.3)` sample, switch `"f1"` via `cfg <- weights(cfg, "length_composition", "f1", distribution = "dirichlet_multinomial")` (creates `"f1"`'s row only, fixed under `preset = "legacy"`), and set `"f2"`'s `cfg$likelihood$distribution` to `"dirichlet_multinomial"` directly. `opal_setup(cfg)` prints `cfg <- parameter_values(cfg, "length_comp_theta", target = c("f1", "f2"), estimate = TRUE)`. Because `.opal_parameter_match()` ([opal-verbs.R](R/opal-verbs.R#L137)) checks `p$target %in% value` and errors only when *zero* rows match, running the printed call **silently leaves `"f2"` fixed without error**. Calling `opal_setup(cfg)` again still warns for `"f2"` and prints `target = "f2"`, which then errors with `opal_verb_no_rows`.
  3. **Fixed `theta` shared with an unaffected fleet (`opal_setup_share_conflict`):** Noted in the comment at [composition-schemes.R](R/composition-schemes.R#L408-L410), which conflicts with Decision #5. If `"f1"` (`c(4.7, 0.3)`, 6% lost) and `"f2"` (`c(3, 2)`, 0% lost) have `length_comp_theta` rows with `estimate = FALSE` and `share = "shared_theta"`, `opal_setup(cfg)` prints `cfg <- parameter_values(cfg, "length_comp_theta", target = "f1", estimate = TRUE)`. Running that call succeeds, and the next `opal_setup(cfg)` aborts with `opal_setup_share_conflict: Parameter 'length_comp_theta' elements sharing 'shared_theta' differ in estimate.`
- **Suggested fix:**
  - In `.opal_adapter_dm_message()` ([opal-legacy.R](R/opal-legacy.R#L1803-L1813)), inspect `cfg$parameters` for `<type>_comp_theta`:
    1. Expand the fixed target set to include any other fleet whose `<type>_comp_theta` row carries the same non-`NA` `share` label so shared fixed parameters are freed together.
    2. If any fixed fleet to be named has no `<type>_comp_theta` row in `cfg$parameters`, precede `parameter_values(...)` with `cfg <- weights(cfg, "<type>_composition", distribution = "dirichlet_multinomial")` (which creates missing dispersion rows while leaving existing rows intact) or require explicit dispersion rows during setup validation.

---

## Should-Fix Findings

### 2. Short or `NA`-containing `data$removal_switch_f` in `prep_wf_data()` / `.opal_dm_rounding_read()` either hides a due message via `tryCatch()` or leaks a `split()` warning and drops fleets

- **Location:** [composition-schemes.R](R/composition-schemes.R#L331-L339), [composition-schemes.R](R/composition-schemes.R#L358), [composition-schemes.R](R/composition-schemes.R#L390-L393).
- **Status:** **Verified** (both branches reproduced in R 4.6.2).
- **Concrete failing input and what happens:** `prep_lf_data()` resets `data$removal_switch_f <- rep(0L, data$n_fishery)`, whereas `prep_wf_data()` intentionally preserves `data$removal_switch_f`. If `data` has a stale shorter `removal_switch_f` (for example after adding a second fishery and increasing `data$n_fishery <- 2L` before calling `prep_wf_data()`, with `removal_switch_f` updated afterward):
  ```r
  d <- list(len_bin_start = 1, len_bin_width = 1, n_len = 20L, n_fishery = 1L,
            lw_a = 0.01, lw_b = 2, wt_bin_start = 0, wt_bin_width = 2, n_wt = 2L)
  lf <- data.frame(fishery = 1, year = 1, month = 1, ts = 1, `1` = 10, check.names = FALSE)
  for (b in 2:20) lf[[as.character(b)]] <- 0
  d <- prep_lf_data(d, lf)          # sets d$removal_switch_f = 0L (length 1)
  d$n_fishery <- 2L

  # Case A: wf has fishery 2 only (6% lost)
  wf_a <- data.frame(fishery = 2, year = 1, month = 1, ts = 1, `0` = 4.7, `2` = 0.3, check.names = FALSE)
  d_a <- prep_wf_data(d, wf_a, wf_switch = "dirichlet_multinomial")
  # -> 0 messages! `read` is NA, `if (!any(read))` throws "missing value where TRUE/FALSE needed",
  #    and tryCatch() at line 358 swallows it and returns NULL.

  # Case B: wf has fishery 1 (0% lost) and fishery 2 (6% lost)
  wf_b <- data.frame(fishery = 1:2, year = 1, month = 1, ts = 1,
                     `0` = c(3, 4.7), `2` = c(2, 0.3), check.names = FALSE)
  d_b <- prep_wf_data(d, wf_b, wf_switch = "dirichlet_multinomial")
  # -> Emits base-R Warning: "data length is not a multiple of split variable"
  #    (length(which(read)) == 1 vs length(fishery[read]) == 2, c(1L, NA)),
  #    not caught by tryCatch(..., error = ...), and emits 0 rounding messages!
  ```
- **Suggested fix:** Validate `removal_switch_f` before indexing in `.opal_dm_rounding_read()` and index both arguments of `split()` with the integer positions `keep <- which(read)`:
  ```r
  if (!is.null(data$removal_switch_f)) {
    rf <- data$removal_switch_f
    if (!is.numeric(rf) && !is.logical(rf)) return(NULL)
    flags <- rf[fishery]
    flags[is.na(flags) & fishery > length(rf)] <- 0L
    if (anyNA(flags)) return(NULL)
    read <- flags == 0
  }
  if (!any(read)) return(NULL)
  keep <- which(read)
  rows <- split(keep, fishery[keep])
  ```

### 3. `.opal_dm_rounding_read()` ignores `data$n_lf` / `data$n_wf`, emitting the message even when `opal_model()` skips the entire component

- **Location:** [composition-schemes.R](R/composition-schemes.R#L361-L364) (compare [model.R](R/model.R#L106-L109), [model.R](R/model.R#L315), [model.R](R/model.R#L345), [composition-no-catch.R](R/composition-no-catch.R#L11-L12)).
- **Status:** **Verified** (reproduced in R 4.6.2).
- **Concrete failing input and what happens:** `opal_model()` evaluates `get_length_like()` only when `lf_switch > 0 && n_lf > 0` (missing `n_lf` defaults to `0L`, setting `lp_lf <- 0`), and `.opal_composition_samples()` checks `if (!isTRUE(switch_value > 0) || !isTRUE(n_obs > 0)) return(NULL)`. `.opal_dm_rounding_read()` checks only `field("switch") == 3L`. If a legacy data list has `lf_switch = 3L` with leftover `lf_*` arrays and `n_lf = 0L` (or `n_lf = NULL`):
  ```r
  opk <- opaka_quickstart_inputs()
  wide <- data.frame(fishery = 1, year = 1949, month = 1, ts = 1, check.names = FALSE)
  for (b in seq(10, by = 2, length.out = opk$data$n_len)) wide[[as.character(b)]] <- 0
  wide[["10"]] <- 4.7; wide[["12"]] <- 0.3
  d <- suppressMessages(prep_lf_data(opk$data, wide, lf_switch = "dirichlet_multinomial"))
  d$n_lf <- 0L
  cfg <- suppressMessages(suppressWarnings(
    opal_from_legacy(d, list(first_year = 1949, dt = 1), opk$parameters, opk$map)))
  s <- opal_setup(cfg)
  # Emits `setup_dm_integerization` naming fleet_1 as fitted, even though
  # opal_report(opal_obj(s))$lp_lf == 0 (component is not evaluated).
  ```
- **Suggested fix:** Guard the top of `.opal_dm_rounding_read()` with `if (!isTRUE(data[[paste0("n_", prefix)]] > 0)) return(NULL)`, matching `.opal_composition_samples()`. (`prep_lf_data()` and `prep_wf_data()` assign `data[[paste0("n_", prefix)]]` at line 326 before calling `.opal_dm_rounding_message()` at line 343.)

### 4. Unchanged `opal_from_legacy()` import whose `0.2.0` `parameters` lacks `log_wf_tau` / `log_lf_tau` passes `map = NULL` and omits the `theta` advice

- **Location:** [opal-legacy.R](R/opal-legacy.R#L930-L935), [opal-legacy.R](R/opal-legacy.R#L1810-L1811), [composition-schemes.R](R/composition-schemes.R#L413-L414), [composition-schemes.R](R/composition-schemes.R#L437).
- **Status:** **Verified** (reproduced in R 4.6.2).
- **Concrete failing input and what happens:** Older `0.2.0` parameter lists (including `opaka_quickstart_inputs()$parameters`) contain `log_lf_tau` without `log_wf_tau`. When `wf_switch = "dirichlet_multinomial"` is prepared onto such a data list and imported with `opal_from_legacy()`, `record$values$hash` is unchanged on `opal_setup(cfg)`, so `.opal_adapter()` ([opal-legacy.R](R/opal-legacy.R#L931-L932)) overwrites `pars$map` with `record$values$map`, where `map$log_wf_tau` is `NULL`. `.opal_dm_rounding_message()` treats `map = NULL` as *"every fleet's is estimated"* and omits `, and estimate theta: ...` even though no `weight_comp_theta` parameter is estimated (or even present in `cfg$parameters`):
  ```r
  opk <- opaka_quickstart_inputs()
  d <- opk$data; d$wt_bin_start <- 1; d$wt_bin_width <- 1; d$n_wt <- 30L
  wf <- data.frame(fishery = 1, year = 1949, month = 1, ts = 1, check.names = FALSE)
  for (b in 1:30) wf[[as.character(b)]] <- 0
  wf[["1"]] <- 4.7; wf[["2"]] <- 0.3
  d <- suppressMessages(prep_wf_data(d, wf, wf_switch = "dirichlet_multinomial"))
  cfg <- suppressMessages(suppressWarnings(
    opal_from_legacy(d, list(first_year = 1949, dt = 1), opk$parameters, opk$map)))
  s <- opal_setup(cfg)
  # WF message says "... with var_adjust = 1 and no n_cap; combine weight bins..."
  # — omits `theta` completely because s$inputs$map$log_wf_tau is NULL!
  ```
- **Suggested fix:** Treat `theta` as estimated for fleet `f` only when `log_<prefix>_tau` exists in `pars$parameters` **and** `(is.null(tau_map) || !is.na(tau_map[f]))` (and in `.opal_adapter()` line 930, preserve synthesized `log_<prefix>_tau` entries when `v$parameters` lacks a dispersion vector needed by an active DM component).

### 5. Unstated approximations in `.opal_dm_rounding_read()` and missing `NEWS.md` entry

- **Location:** [composition-schemes.R](R/composition-schemes.R#L382-L387), [composition-schemes.R](R/composition-schemes.R#L401-L402), [NEWS.md](NEWS.md#L1-L15) (compare `.github/CONTRIBUTING.md` [line 47](.github/CONTRIBUTING.md#L47) and GitHub issue `#369` acceptance criteria).
- **Status:** **Verified** (reproduced in R 4.6.2).
- **Details (reported per Intended Design Decision #7 and docs/NEWS review):**
  1. **Mismatching or missing `addtocomp` (`add < actual_add` vs `add > actual_add`):** When `data[[paste0(prefix, "_addtocomp")]]` equals the `add` used by `prep_lf_data()`/`prep_wf_data()`, `p = pmax(x / rowsum(x, sample)[sample, 1L] * (1 + nbins[sample] * add) - add, 0)` recovers the tail-pooled proportions to machine precision (`max |diff| = 1.11e-16` on `io_yft_data`). However, if an older data list lacks `lf_addtocomp` (`NULL`, falling back to `1e-8`) while `obs_flat` was prepared with a larger `add_0` (e.g. `lf_addtocomp = 0.002` across 30 bins with all 50 fish in bin 1), the 29 empty bins retain `~0.002` each and `.opal_dm_rounding()` reports `median_lost = 0.05094 > 0.05` (`above = TRUE`) when `0%` of fish were lost:
     ```r
     d <- list(len_bin_start = 1, len_bin_width = 1, n_len = 30L, n_fishery = 1L)
     wide <- data.frame(fishery = 1, year = 1, month = 1, ts = 1, check.names = FALSE)
     for (b in 1:30) wide[[as.character(b)]] <- if (b == 1) 50 else 0
     d <- suppressMessages(prep_lf_data(d, wide, lf_switch = "dirichlet_multinomial", lf_addtocomp = 0.002))
     d$lf_addtocomp <- NULL
     opal:::.opal_dm_rounding(d, "lf")  # median_lost = 0.05094314, above = TRUE (true lost = 0)
     ```
     Conversely, if `add > add_0` (the case noted in lines 383–384), `pmax(..., 0)` clips empty bins to `0` while subtracting `(add - add_0)` from non-empty bins, understating `lost` in small positive bins.
  2. **Floating-point tolerance `0.05 + 1e-8`:** Line 402 tests `out$median_lost > 0.05 + 1e-8` so exact `5%` (`0.05 + 7e-18` in binary floating point) stays silent; this is an unstated `1e-8` tolerance (`~10^8` ULPs above `0.05`) that also silences true shares in `(0.05, 0.05000001]`.
  3. **`NEWS.md` omitted:** Issue `#369`'s acceptance list specifies *"A NEWS entry and the message's id in CONFIG-SPEC section 9"*, and [CONTRIBUTING.md](.github/CONTRIBUTING.md#L47) requires a `NEWS.md` entry for user-visible changes. [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2526) was updated, while [NEWS.md](NEWS.md#L1-L15) was not.
- **Suggested fix:** Document in [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2526) (and code comment) that `addtocomp` removal assumes `lf_addtocomp`/`wf_addtocomp` matches preparation (or infer `min_bin_baseline` when `is.null(field("addtocomp"))` and many bins share an identical tiny positive floor), tighten `1e-8` to e.g. `64 * .Machine$double.eps` (`~1.4e-14`) unless `1e-8` is intentional, and add the `NEWS.md` entry (or note in the PR description if `NEWS.md` is deferred to the `0.2.4` release branch).

---

## Nit Findings

### 6. Two-significant-digit formatting `signif(100 * d$median_lost, 2)` prints `"5%"` for shares strictly above 5% and `"100%"` when a fish is still kept

- **Location:** [composition-schemes.R](R/composition-schemes.R#L422-L428).
- **Status:** **Verified** (reproduced in R 4.6.2).
- **Concrete failing inputs and what happens:**
  - Counts `c(9496, 168, 168, 168)` with `lf_var_adjust = 1000` (`n = 10`, true share lost `5.04% > 5%`): triggers `d$above = TRUE` and prints `"fishery 1 (10, 5%)"` alongside a threshold defined as strictly above 5%.
  - Count `1` in each of `300` bins with `lf_var_adjust = 300` (`n = 1`, `n_int = 1`, 1 bin rounded to `1` and 299 bins emptied, `99.67%` lost, `0` samples left out): prints `"fishery 1 (1, 100%)"`.
- **Suggested fix:** Use `number(100 * d$median_lost, 3)` (which still formats `0.06` as `"6"` and `0.12` as `"12"`, while rendering `5.04%` as `"5.04%"` and `99.67%` as `"99.7%"`).

### 7. `skip_on_cran()` on three tests in `test-setup-start-messages.R` skips fast, unique coverage on CRAN

- **Location:** [test-setup-start-messages.R](tests/testthat/test-setup-start-messages.R#L623), [test-setup-start-messages.R](tests/testthat/test-setup-start-messages.R#L709), [test-setup-start-messages.R](tests/testthat/test-setup-start-messages.R#L750).
- **Status:** **Verified** (inspected execution times and `NOT_CRAN=false` behavior).
- **Concrete failing input and what happens:** On CRAN (`NOT_CRAN=false`), all three tests skip even though unskipped tests in the same file ([line 764](tests/testthat/test-setup-start-messages.R#L764)) already call `dm_legacy(weight = TRUE)`. In particular, line 622 builds no RTMB tape (`~0.2 s` plain R) and is the **only** test verifying `"and no n_cap"` on an unchanged import and mocking `prep_lf_data` to prove stored fields are not recomputed; line 708 is the **only** test executing the printed `weight_comp_theta` call; line 749 is the **only** `opal_setup()` test of a legacy list without `lf_n_fi` / `wf_n_fi`.
- **Suggested fix:** Remove `skip_on_cran()` at line 623, and at lines 709 and 750 guard at most the `opal_rtmb()` calls if CRAN taping time is the concern.

### 8. Direct-call `theta` wording says *"only for fisheries with samples"* even when a fishery with samples is excluded via `removal_switch_f = 1`

- **Location:** [composition-schemes.R](R/composition-schemes.R#L434-L436), [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2526).
- **Status:** **Verified** (reproduced via [test-setup-start-messages.R](tests/testthat/test-setup-start-messages.R#L794-L803)).
- **Concrete failing input and what happens:** In `prep_wf_data(data, wide, wf_switch = "dirichlet_multinomial")` with `removal_switch_f = c(1L, 0L)` and samples for fisheries 1 and 2, fishery 1 has samples in `data` yet `get_weight_like()` skips it, so leaving `log_wf_tau[1]` unmapped gives a zero-gradient parameter.
- **Suggested fix:** Say *"estimate `log_%s_tau` only for fitted fisheries with samples (`NA` in the map for the others)"*.

### 9. `CONFIG-SPEC.md` parenthetical `(the data's)` overstates bin identity when native tails are pooled

- **Location:** [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2526).
- **Status:** **Verified**.
- **What happens:** Line 2526 says *"in the bins the likelihood reads (the data's)"*. For native-grid observations with `min_size` / `max_size` (`minbin` / `maxbin`), the likelihood reads the tail-pooled native bins rather than the unpooled input bins (as tested in [test-spec-369-dm-rounding.R](tests/testthat/test-spec-369-dm-rounding.R#L394-L409)).
- **Suggested fix:** Reword `(the data's)` to `(with tails pooled; the data's bins for non-native schemes)`.

---

## Design Questions (Non-Blocking)

1. **Empirical check of the 5% median-share-lost rule and the "combine bins" way out ([composition-schemes.R](R/composition-schemes.R#L398-L403), [composition-schemes.R](R/composition-schemes.R#L447)):**
   To test both the 5% rule and whether each suggested way out cures the bias, I ran a 100-replicate Monte Carlo experiment in R 4.6.2 (`40` samples/rep of `200` fish drawn from an overdispersed Dirichlet-multinomial with true $\theta = 20$, $n_{\text{eff}} \approx 19.1$, across `20` unit bins `[0, 20]` with true mean `10` and true $\text{SD} = 2.50$, fitting `(mu, log_sd, log_tau)` under `opal::ddirmult()` and multinomial):

   | Scenario | Mean `median_lost` | Replicates > 5% | Mean $\widehat{\text{SD}}$ (bias vs `2.50`) | Median $\hat{\theta}$ |
   |---|---:|---:|---:|---:|
   | Way out 1: DM, `var_adjust = 1` ($n = 200$), `20` bins, free $\theta$ | `0.00%` | `0/100` | `2.503` (`+0.1%`) | `20.2` |
   | Baseline bad: DM, `var_adjust = 40` ($n = 5$), `20` bins, free $\theta$ | `23.8%` | `100/100` | `2.159` (`-13.6%`) | $\to \infty$ |
   | Partial fix A: DM, `var_adjust = 40` ($n = 5$), `20` bins, fixed $\theta = 1$ | `23.8%` | `100/100` | `2.189` (`-12.4%`) | `1.0` (fixed) |
   | Partial fix B: DM, `var_adjust = 1` ($n = 200$), `20` bins, fixed $\theta = 1$ | `0.00%` | `0/100` | `3.417` (`+36.7%`) | `1.0` (fixed) |
   | **Way out 2 (combine bins 4-to-1):** DM, `var_adjust = 40` ($n = 5$), `5` bins, free $\theta$ | **`1.23%`** | **`0/100`** | **`2.374` (`-5.1%`)** | **$\to \infty$** |
   | Control on same `5` bins: DM `var_adjust = 1` ($n = 200$) / Multinomial ($n = 5$) | `0.00%` / n/a | `0/100` | `2.499` / `2.497` (`-0.1%`) | `20.0` / n/a |
   | Sub-threshold fine bins: DM, `var_adjust = 12` ($n = 16.7$), `20` bins, free $\theta$ | `3.82%` | `0/100` | `2.413` (`-3.5%`) | $\to \infty$ |
   | **Multi-era fleet:** `19` early samples at $n = 3.3$ (`42%` lost) + `21` late samples at $n = 200$ (`0%` lost) | **`0.00%`** (mean `19.9%`) | **`0/100`** | early era narrow | — |

   Two design questions follow from these numbers:
   - **Combining bins under fixed `var_adjust`:** Combining bins 4-to-1 drops `median_lost` to `1.23%` (silencing the message in `100/100` replicates), yet `5.1%` SD narrowing remains (purely from integerizing $n = 5$, as the `5`-bin `var_adjust = 1` and multinomial controls are unbiased at `2.499` and `2.497`), and $\hat{\theta}$ still diverges to $+\infty$ because pre-dividing $n = 200$ down to $n = 5 < n_{\text{eff}} \approx 19.1$ makes between-sample variance sub-multinomial. Should the check also trigger when `median_n` is very small (e.g. `< 20`), or note that `var_adjust` is meant for the multinomial rather than DM?
   - **Fleet-wide median on multi-era fleets:** When `19` historical samples have small pre-adjusted sizes (`42%` lost) and `21` modern samples have raw counts (`0%` lost), `median_lost` is identically `0%`. Once time-varying selectivity blocks/deviations arrive in Stage 5 ([DESIGN.md](dev/DESIGN.md#L186-L195) §5.5, §7), early-block selectivity can be biased silently. Using a higher quantile (e.g. 75th percentile) or reporting when a meaningful fraction of samples exceed 5% would catch bimodal sample-size histories.

2. **Printing a runnable `weights(..., var_adjust = 1)` call alongside `parameter_values(..., estimate = TRUE)` ([composition-schemes.R](R/composition-schemes.R#L444-L446)):**
   As the table above shows, freeing `theta` *without* resetting `var_adjust = 1` does not help (`-13.6%` vs `-12.4%`), and resetting `var_adjust = 1` *without* freeing a fixed `theta = 1` severely over-disperses the fit (`+36.7%`). Because Way Out #1 currently prints copy-pasteable R code only for `parameter_values(...)` and mentions `var_adjust = 1` / `n_cap` in prose, a user who runs only the printed `cfg <- parameter_values(...)` snippet (as [test-setup-start-messages.R](tests/testthat/test-setup-start-messages.R#L724-L725) does) keeps `var_adjust = 50`. Printing `cfg <- weights(cfg, "<type>_composition", var_adjust = 1, n_cap = NA)` when `var_adjust != 1` or `n_cap` is set would make the full remedy copy-pasteable.

3. **Partition `group` keying in Stage 1b / Stage 11a ([opal-legacy.R](R/opal-legacy.R#L1808-L1811)):**
   `.opal_adapter_dm_message()` indexes `capped` and `theta` by `target` (fleet) alone. That is sufficient while the temporary Stage 1a `.opal_adapter()` targets the sex-aggregated `0.2.0` engine, and will need `(target, group)` keying when ported to the native Stage 1b builder and Stage 11a sex-structured compositions ([DESIGN.md](dev/DESIGN.md#L276-L315) §7).

---

## Checked and Found Clean

- **No result or numerical changes (Decision #1):** Verified in R 4.6.2 that `data` list fields (`obs_flat`, `obs_ints`, `n_int`, `dm_zero_n_f`, `dm_zero_weight_f`), RTMB objective, gradient, and legacy reference checks (`test-opal-legacy.R`, `test-opal-setup-catalogue.R`) are unchanged.
- **Independent raw-data verification of `share lost` (Decisions #2 & #3):** Recomputed per-sample and per-fleet lost shares directly from raw `io_yft_data$lf_obs_in` across all 15 fisheries under `lf_var_adjust = 50`, native tail pooling (`minbin`/`maxbin` and `min_size`/`max_size`), generalized non-native bin schemes (`nbins_i`), unsorted `wide` input (`flat_order` alignment), and `add_to_comp` values up to `0.05`. Matched `.opal_dm_rounding()` to `1.11e-16`. Confirmed `n_int == 0` samples are excluded (`NA_real_`) from `median_lost` and counted in `left_out`.
- **`use = TRUE` with `lambda = 0` (Decision #4):** Confirmed fleets with `use = TRUE` and `lambda = 0` are still named.
- **Single-emission and silence guarantees (Decision #6):** Verified across all entry points:
  - `opal_setup()` suppresses inner `prep_lf_data()` / `prep_wf_data()` messages via `.opal_prepare_quietly()` (`on.exit` restores `opal.dm_report_fisheries` cleanly even on error), emits at most one `opal_setup_dm_integerization` message per component (`lf`, `wf`), and records it in `setup$messages`.
  - Direct `prep_lf_data()` and `prep_wf_data()` emit once per call when `lf_switch` / `wf_switch` is `3L` / `"dirichlet_multinomial"`.
  - Multinomial (`1`), Dirichlet (`2`), disabled (`0`), `use = FALSE` fleets, out-of-calendar samples, `opal_from_legacy()` itself, `init_from()`, `opal_obj()` (including when `data$lf_switch <- 3L` is edited by hand), `opal_update()`, and `opal_read()` / `opal_from_fit()` emit zero DM rounding messages.
- **Fleet names with special characters:** Verified fleet names containing spaces, double quotes, single quotes, backslashes, `$`, `%`, and backticks (`c("back\\slash", "quote\"and'space", "pct%sign$tick`")`): `encodeString(..., quote = "\"")` produces valid R string literals that parse and match cleanly.
- **Shape, size, and missing-field edge cases:** Verified 1 fleet, 1 sample, 1 bin (`100%` kept when `n_int >= 1`, left out when `n_int == 0`), 0 composition rows, mixed bin schemes within one fleet, large sample sizes (`100000` formatted without scientific notation), and truncated/missing legacy fields (`lf_n_fi`, `lf_n_int_fi`, `lf_scheme`, `lf_rebin_s`, `lf_nbins_i`) — all handled without error.
- **Revert check on tests:** Confirmed the new tests in [test-spec-369-dm-rounding.R](tests/testthat/test-spec-369-dm-rounding.R) and [test-setup-start-messages.R](tests/testthat/test-setup-start-messages.R) assert the `opal_setup_dm_integerization` condition class and exact message structure, and fail immediately if the PR's code changes are reverted.
