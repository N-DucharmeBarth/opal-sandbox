# #248 usability review: `io-yft-new-interface.qmd` (PR 332)

Reviewed: fork `248-io-yft-vignette` at e426763 (`tmp-248-gemini-fixes` did not exist when this was written). Everything was run on opal `dev` 5911102 (0.2.2, after 80a27ec), R 4.6.2. "Verified" means run here; the rest is read from the code or taken from the worker's notes and marked so.

## Summary

* The clunkiness is mostly the article, not the interface. Of the 84 lines of Part 2 configuration code, about 50 exist only to reproduce 0.2.0's C2 to the last digit (class B), and three of the five loops can be replaced by vectorised calls that give an `identical()` configuration (class A).
* An idiomatic C2-like Part 2 is **38 lines, 1 loop, 1 direct table edit, 0 helper functions**, against 84 lines, 5 loops, 4 table edits (plus 3 data edits and 3 list edits) and 1 helper. It builds, sets up and fits in one `opal_fit(newton_steps = 5L)` call from the defaults and passes `opal_check()`.
* It lands close to C2: B0 4,096,941 against 4,095,646 (+0.03 %), terminal depletion 0.301 against 0.307, the same 310 free parameters. The gap is the size of the model's prior sensitivity (below), not a sign of a different model.
* What remains awkward is real interface: **6 gaps (C)** and **4 defects (D)**. Two of them are worth fixing before #320: per-fleet values in `weights()` (every case study has variance adjustments) and `init_from()`, which silently scrambles selectivity when the parameter list has more fleets than the configuration.
* The largest gap for assessment scientists is selectivity parameters: six numbered slots on the real line, with priors of SD 2 on that scale. A user cannot say "peak at 120 cm" or "fix the descending width", and the fit is sensitive to where those priors are centred (depletion 0.301 to 0.288 in one run).
* Against the SS3 control file, opal is much shorter for selectivity, starting values, seasonal catchability and data weighting by Dirichlet-multinomial. It is worse for age-specific K, the bias-adjustment ramp, and per-fleet variance adjustments.
* Recommendation: lead with the idiomatic build, and move exact 0.2.0 replication to a developer article backed by the existing tests.

## 1. Chunk classification

A: written awkwardly, existing verbs do it. B: needed only to reproduce 0.2.0's C2. C: interface gap. D: interface defect. "ok" is clean.

### Part 1

| Chunk | Class | Finding | Idiomatic |
| --- | --- | --- | --- |
| `setup`, `data`, `data-plot`, `data-rows` | ok | | |
| `not-run` | A | Builds `bio_demo`, a copy of the `bio` defined 40 lines later, to show one error message. The reader meets five lines of biology before knowing what `biology()` is. | Move the Pope example after `config` and reuse `bio`, or drop the demo and keep the table. |
| `biology`, `config`, `config-summary` | ok | The best part of the article: 8 lines to a configured model. | |
| `weights-tails` | A | The first verb the reader sees writes a value that is already the default, so nothing changes except `origin`. The row is then shown with `lk[which(lk$target == ...), c(...)]`. | Show a verb that changes something (for example `weights(..., distribution = "multinomial")`, which the article needs later) and print with `subset()`. |
| `parameter-rows` | A, C6 | Base-R subsetting of a 600-row table by string matching is how every table is shown. | `subset(cfg1$parameters, quantity == "stock_recruit", c(parameter, init, ...))`; better, a print helper (C6). |
| `setup1` | ok | | |
| `fit1` | ok | `opal_attach_fit()` is a render-time device and is explained. | |
| `fit1-metrics` | A | Reaches into `fit1$validation$fit$metrics` for numbers `opal_check()` printed one chunk earlier. | Drop the chunk. |
| `fit1-plots`, `data-weights` | ok | | |
| `switch-multinomial` | ok | Two `table()` calls and a row count could be `summary(cfg1_mn)`. | |
| `weighting-depletion` | C6 | Terminal depletion has no accessor; the generator needs `static_depletion_y[n - 1]` (the report has one more element than steps, a trap the worker's notes record). | Stage 1b's `get_ssb()` outputs; until then a one-line note. |

### Part 2

| Chunk | Lines | Class | Finding | A new model writes |
| --- | --- | --- | --- | --- |
| `c2-data` | 13 | B | The whole `prepare()` helper. Relabelling 198 to 200 reproduces how 0.2.0 read the bins; `opal_setup()` rebins unchanged data. Scaling the index per quarter reproduces 0.2.0's four series with q near 1; the default q start is the index's own scale, so no scaling is needed (verified: the idiomatic fit uses the raw index). | `obs <- opal_data(io_yft_obs)` |
| `c2-biology` | 12 | ok, B | Clean. Only `d$M * 4` and `exp(p$log_k) * 4` are conversions from 0.2.0's per-quarter lists. | The same call with the user's own numbers per year. |
| `c2-weights` | 11 | C1, A, B, D1 | The loop exists because `var_adjust` takes one number (verified: a vector is `verb_value`). `tails = "accumulate"` is the default (A). `add_to_comp = 1e-10` is 0.2.0's constant (B). The switched-off index fleet must repeat `add_to_comp` and `tails` (D1, verified). `fleets[1:16][fleets[1:16] %in% ...]` is `intersect()` (A). | `weights(cfg, "length_composition", distribution = "multinomial")`, the loop for `var_adjust` only, `weights(..., "llcpue", use = FALSE)`; or nothing at all with the Dirichlet-multinomial default. |
| `c2-q` | 4 | ok | One line, readable. This is what the whole article should feel like. | The same. |
| `c2-selectivity`, `form()` loop | 1 | A | `form()` takes a vector of targets (verified `identical()` to the loop). | `form(cfg, "selectivity_length", fisheries, form = "double_normal")` |
| `c2-selectivity`, map loop | 9 | A, B, C3 | A nested loop over `io_yft_map`'s `NA` entries. `parameter_values()` takes vectors of versions (verified `identical()` with two calls). The fixed values make four fisheries asymptotic, which a new model writes as the logistic form (B). Slots are addressed by number (C3). | Leave those four fisheries on the default logistic form; one `parameter_values(..., estimate = FALSE)` for the fifth. |
| `c2-selectivity`, `share` loop | 7 | B, C5 | A direct edit of `share` in place of `by_mirror()`, to keep 0.2.0's three prior copies. The article does not say why (Gemini question 3). `vary()` takes one target, so the idiom is two calls (C5). | `vary(cfg, "selectivity_length", "fishing_trol_2", by = by_mirror("fishing_trol_1"))`, and the same for `fishing_trol_4`. |
| `c2-growth` | 14 | C2, B | No verb or `biology()` argument writes age-specific K. The article clones `growth_k`'s row, renames it, clears its prior and splices it in at a computed position: nine lines of table surgery for one line of an SS3 control file. The `priors()` line adds a constant on fixed rows (B). | The same surgery, without the splice position (appending works, verified) and without the prior. |
| `c2-bias` | 7 | A, B, C4 | The direct edit is `parameter_values(cfg, "recruitment_bias_adjustment", init = ramp)` (verified). Using the rounded stored values is B. The ramp's break points are model step numbers (-29.7, 156.7), not calendar years (C4). | `parameter_values()` with the ramp. |
| `c2-initial` | 3 | B, D4 | Adds 28 fixed zero deviations, then deletes the `initial_bias_adjustment` rows the verb wrote. A new model omits the chunk. | Nothing. |
| `c2-priors` | 5 | B | All five lines restore 0.2.0's prior centres; `lambda = 4` is a 0.2.0 artefact. | Nothing: the default priors. |
| `c2-init` | 6 | B, D2 | Slices 0.2.0's 20-fishery list to 17. Without the slice `init_from()` gives a wrong configuration with no message (D2). | Nothing: fit from the defaults. |
| `c2-setup` | 3 | ok | | `opal_fit(opal_obj(opal_setup(cfg)), newton_steps = 5L)` |
| `c2-legacy`, `c2-objective`, `c2-terms`, `c2-refit` | 27 | B | The replication proof. Valuable, and already asserted by the tests, but it is developer evidence, not a user's workflow. | Not in a user article. |
| `rebin-example`, `c2-unchanged` | 13 | B | Explains a difference the user only has because C2 relabelled bins. | One sentence next to the setup message. |

Totals for Part 2's configuration chunks (`c2-data` to `c2-init`, display lines excluded): 84 lines; 5 `for` loops (one nested); 1 helper function; 4 direct edits of configuration tables (`share`, K multiplier rows, bias adjustment `init`, dropped `initial_bias_adjustment`); 3 edits of data tables (two bin edges, the index); 3 edits of the parameter list.

## 2. The idiomatic Part 2

Script: `idiomatic-part2.R` in this folder (`Rscript --no-init-file idiomatic-part2.R [logistic|double_normal] [out.rds]`). The configuration, variant `logistic`:

```r
obs <- opal_data(io_yft_obs)                       # data unchanged
d <- io_yft_data; p <- io_yft_parameters           # SS3's biology at age
bio <- biology(
  natural_mortality = d$M * 4,
  growth = c(L1 = exp(p$log_L1), L2 = exp(p$log_L2), k = exp(p$log_k) * 4, A1 = 0.25, A2 = 7),
  growth_cv = exp(p$log_CV1),
  maturity = d$maturity, fecundity = d$fecundity, weight = d$weight,
  spawning_potential = d$spawning_potential,
  length_weight = c(a = d$lw_a, b = d$lw_b),
  steepness = 0.8, sigma_r = exp(p$log_sigma_r))
cfg <- opal_config(obs, dt = 0.25, catch_method = "harvest_rate", biology = bio)

fisheries <- obs$fleets$fleet[obs$fleets$type == "fishery"]
var_adjust <- setNames(d$lf_var_adjust[1:16], fisheries)
cfg <- weights(cfg, "length_composition", distribution = "multinomial")
for (f in intersect(fisheries, obs$compositions$fleet)) {            # gap C1
  cfg <- weights(cfg, "length_composition", f, var_adjust = var_adjust[[f]])
}
cfg <- weights(cfg, "length_composition", "llcpue", use = FALSE)

cfg <- vary(cfg, "catchability", "llcpue", by = by_seasons())

asymptotic <- c("fishing_ll_1", "fishing_ll_2", "fishing_ll_4", "fishing_ps_4")
cfg <- form(cfg, "selectivity_length", setdiff(fisheries, asymptotic), form = "double_normal")
cfg <- parameter_values(cfg, "selectivity", version = "fishing_other_4", index = 4,
                        estimate = FALSE)
cfg <- vary(cfg, "selectivity_length", "fishing_trol_2", by = by_mirror("fishing_trol_1"))
cfg <- vary(cfg, "selectivity_length", "fishing_trol_4", by = by_mirror("fishing_trol_1"))

k_mult <- cfg$parameters[cfg$parameters$parameter == "growth_k", ][rep(1, 9), ]   # gap C2
k_mult$parameter <- "growth_k_multiplier"
k_mult$index <- 2:10
k_mult$init <- c(0.5, 0.75, 1, 1, 1, 1.8, 1.8, 1.2, 1.2)
k_mult$prior <- "none"; k_mult$prior_par1 <- k_mult$prior_par2 <- NA_real_
k_mult$origin <- "user"
cfg$parameters <- rbind(cfg$parameters, k_mult)
cfg <- setting(cfg, "growth_plus_group", "ss3_approximation")

ramp <- get_bias_adj_vector(1:256, do_rec_bias_ramp = TRUE,                       # gap C4
                            bias_years = c(-29.7273, 156.6903, 246.8297, 253.2922),
                            max_bias_adj = 0.7107)
cfg <- parameter_values(cfg, "recruitment_bias_adjustment", init = ramp)

fit <- opal_fit(opal_obj(opal_setup(cfg)), newton_steps = 5L)
```

### Run results

| | C2 (0.2.0 inputs) | Article Part 2 (at C2's estimates) | Idiomatic, `logistic` | Idiomatic, `double_normal` |
| --- | --- | --- | --- | --- |
| Builds, sets up | | yes | yes | yes |
| Fits from the defaults, one call | | not run (placed with `init_from()`) | yes, `opal_check()` passes, max gradient 1.5e-11 | yes, passes, 5.5e-12 |
| Free parameters | 310 | 310 | 310 | 310 |
| Objective | 14406.585 | 14361.088 | 14125.019 | 14152.578 |
| `lp_cpue` | -240.255 | equal | -240.420 | -240.380 |
| `lp_lf` | 14054.760 | equal | 14041.293 | 14034.924 |
| `lp_rec` | 136.283 | equal | 136.080 | 136.065 |
| Priors | 444.369 | 398.873 | 188.066 | 221.969 |
| B0 (t) | 4,095,646 | 4,095,646 | 4,096,941 | 4,058,029 |
| Terminal depletion | 0.307 | 0.307 | 0.301 | 0.298 |

The `double_normal` variant keeps all 16 fisheries double normal and fixes the plateau and descending width of the four asymptotic ones at C2's values (two more `parameter_values()` calls with slot numbers and real-line values).

Each fit takes about 3 minutes here including setup (the two ran side by side). The objectives are not comparable between columns, because the priors differ; the likelihood terms, B0 and depletion are.

### Why it differs from C2

The idiomatic model differs from C2 in five ways, all deliberate:

1. Default priors are centred on the data-derived starting values; 0.2.0 centres selectivity on 0 and catchability on 1.
2. The mirrored troll fisheries' selectivity prior counts once, not three times, and the index selectivity prior once, not four times. The priors on the unused `log_lf_tau`, the fixed initial deviations and the 1e-8 initial F are absent.
3. Four fisheries are logistic, not double normal with a fixed wide plateau (variant `logistic` only).
4. The compositions are rebinned, not relabelled (the article measures this alone: B0 moves by 24 t).
5. The index is not scaled per quarter (it changes only the scale of q and so where its prior sits).

One attribution run was made: the `logistic` variant with the selectivity priors re-centred on 0 (`priors(cfg, "selectivity", prior = "normal", par1 = 0, par2 = 2)`) gives B0 3,954,838 and depletion 0.288, and passes the check. A zero-centred prior means something else for the logistic slots than for double-normal slots, so this run does not move the model toward C2; it shows that the prior centres alone move depletion by 0.013 and B0 by 3.5 %. The 0.006 gap to C2 is within that. The differences were not separated further.

This sensitivity is a finding in itself (design question 2 below).

### Counts

| | Article Part 2 | Idiomatic (`logistic`) |
| --- | --- | --- |
| Lines of configuration code | 84 | 38 |
| Of which `biology()` and `opal_config()` | 12 | 12 |
| `for` loops | 5 (one nested) | 1 |
| Helper functions | 1 (`prepare()`) | 0 |
| Direct edits of configuration tables | 4 | 1 (K multipliers) |
| Edits of data tables | 3 | 0 |
| Edits of the 0.2.0 parameter list | 3 | 0 |
| Verb calls | 14 written (50 run, counting loops) | 10 written (24 run) |

With the four changes marked "milestone 1" below, the idiomatic version would be about 26 lines with no loop and no table edit.

## 3. Interface changes

DESIGN check: §2 is principle 1 (wrappers only write tables, for common tasks) and principle 3 (default, fishery name, message, example); §6 is invariants 8-10 and 12; §7 is the forward-compatibility checklist. Size: S is under a day, M a few days, L a week or more. "Others" are the sandbox case studies that would hit the same thing, from a skim of their converter configurations.

### Gaps (C)

| # | Change | Example | DESIGN check | When | Size | Others |
| --- | --- | --- | --- | --- | --- | --- |
| C1 | `weights()` takes one value per target for `lambda`, `var_adjust`, `n_cap` (a vector the length of `target`, or named by fleet). Verified: a vector is rejected today. | `weights(cfg, "length_composition", var_adjust = c(fishing_gi_1 = 0.38, fishing_gi_4 = 1.11, ...))` | Fits principle 1 (writes the same `likelihood` rows; `priors()` and `parameter_values()` already take one value per matched row). No §7 conflict: `group` stays an argument. | Milestone 1, before #320 | S | All: every converter configuration carries per-fleet variance adjustments (epo-bet, npo-swo, npo-bsh from SS3; swpo-alb's `lf_var_adjust`). |
| C2 | A way to write age-specific K. Smallest: `biology(growth_k_multiplier = c("2" = 0.5, ...))`, named by age class, writing the `growth_k_multiplier` rows the form registry already lists as optional. | `biology(..., growth = c(L1 = 22, L2 = 145, k = 0.455, A1 = 0.25, A2 = 7), growth_k_multiplier = c("2" = 0.5, "3" = 0.75, ...))` | Fits principle 1 and invariant 8 (fixed inputs are configuration rows). §7: rows are keyed by version, so a growth version per sex or area needs no change. Name in fishery terms: "K multiplier at age" is SS3's term. | Milestone 1 if #320 replicates IO yellowfin with SS3's growth; else stage 1b | S | io-yft only (`growth.model: ss3_age_k`). epo-bet uses cessation, which `biology(growth_form = )` covers. |
| C3 | Selectivity parameters by name and in length units. Two steps. (a) Names for the slots, accepted wherever `index` is: `slot = "peak"`, `"plateau_width"`, `"ascending_width"`, `"descending_width"`. (b) Table values in fishery terms (peak in cm, widths in cm), converted at setup like every other parameter. | (a) `parameter_values(cfg, "selectivity", version = "fishing_other_4", slot = "descending_width", estimate = FALSE)`. (b) `parameter_values(cfg, "selectivity", version = "fishing_ll_1", slot = "peak", init = 120)` | (a) fits principle 1 (the names resolve to `index`; the table is unchanged) and principle 3 (names in fishery terms). (b) changes stored values: CONFIG-SPEC 5.12 keeps selectivity as "the form's slots ... real-line parameters", the only parameter family not in fishery units, against principle 3 and the table's own header ("value in the table unit"). §7: the form registry already names slots per form, so new forms fit. | (a) milestone 1. (b) a decision for stage 1b, when stored values are converted anyway (the catchability unit); it bumps the contract. | (a) S, (b) M to L | All: every case study fixes or bounds selectivity slots (the `selectivity` blocks of all four configurations). |
| C4 | The bias-adjustment ramp from calendar break points. Smallest: `recruitment(cfg, bias_adjustment = c(last_early = , first_full = , last_full = , first_recent = , max = ))` writing the `recruitment_bias_adjustment` rows; or leave it a table edit and give `get_bias_adj_vector()` a method for a configuration. | `recruitment(cfg, bias_adjustment = c(last_early = 1944.5, first_full = 1991, last_full = 2013.5, first_recent = 2015.25, max = 0.71))` | Fits principle 1 (the rows exist; the verb already rewrites them). Invariant 8 and §7 "time": break points in calendar time, not step numbers, so the same call works at any `dt`. `do_rec_bias_ramp` and `bias_years` are engine names, not fishery terms (principle 3). | Stage 1b (the worker's brief accepted a direct edit as gap A16); milestone 1 if cheap | S | The SS3 case studies: epo-bet, npo-swo, npo-bsh, io-yft. Not swpo-alb. |
| C5 | `vary()` takes several targets for `by_mirror()`, as `form()` does. Verified: a vector is rejected today. | `vary(cfg, "selectivity_length", c("fishing_trol_2", "fishing_trol_4"), by = by_mirror("fishing_trol_1"))` | Fits principle 1. Consistency: `form()`, `weights()`, `priors()` and `parameter_values()` are vectorised over targets; `vary()` is the exception. | Milestone 1 | S | epo-bet, npo-swo, npo-bsh (each has a `selectivity: mirror:` block). |
| C6 | A way to look at rows without base-R subsetting: a filter on `print()` or `summary()` of a configuration. | `summary(cfg, "selectivity_length")`, or `parameters(cfg, quantity = "stock_recruit")` returning the rows | Principle 1 asks that wrappers and tables are documented together; the article's many `x[x$col == ..., c(...)]` displays are how it does that today. Read-only, so no invariant is touched. | Stage 1b | S | All (documentation and debugging). |

### Defects (D)

| # | Defect | Evidence | Smallest fix | DESIGN check | When | Size | Others |
| --- | --- | --- | --- | --- | --- | --- | --- |
| D1 | A fleet with `use = FALSE` must still carry the fitted fleets' `add_to_comp`, `n_cap` and `tails`. The message names a fitted fleet, not the disabled one. | Verified: fisheries at 1e-10, `llcpue` switched off at the default 1e-8, `opal_setup()` stops with the one-value-per-component error naming `fishing_gi_1`. | Compare only rows with `use = TRUE` (the check at `R/opal-setup.R:1186` and the adapter, as in Gemini question 1). | Principle 3: a setup message in the user's terms. | Milestone 1 | S | Any model that switches a fleet's compositions off: io-yft (`keep_fisheries`); the others not checked. |
| D2 | `init_from()` does not check the shape of a 0.2.0 parameter list. With 20 rows of `par_sel` and 17 fleets it writes scrambled selectivity values, without a message. | Verified: `init_from(cfg, est)` and `init_from(cfg, est17)` differ in about 90 selectivity rows (for example `fishing_ps_4` slot 2: -3.51 against 3.64). | Stop with a message when an element's dimensions do not match the configuration (`par_sel` rows against fleets, vectors against their row counts), naming both sizes. | Principle 3 (message when misused); invariant 12. | Milestone 1, before #320: every replication places a 0.2.0 fit this way. | S | All four (each has stored 0.2.0 fits whose index series are split into mirrored fisheries). |
| D3 | With the Dirichlet-multinomial default, `weights(use = FALSE)` leaves the disabled fleet's `length_comp_theta` estimated. | Verified: 16 free `log_lf_tau` for 15 fitted fleets; the extra one has a zero likelihood gradient and is held only by its prior. | `weights(use = FALSE)` fixes or removes the fleet's dispersion row (and restores it on `use = TRUE`), or setup maps it off. | Principle 1: the verb must write it as a table change, so "fix the row" is the conforming form. | Milestone 1 | S | Any model that disables a fleet under the default. |
| D4 | `initial_state()`: (a) `initial_f = ` writes rows for the fisheries only and `opal_setup()` then reports the index fleet's row missing (verified); (b) `deviations = TRUE` writes `initial_bias_adjustment` rows that change the initial population against 0.2.0 (worker's finding 2, not re-run); (c) `init_from()` drops `log_init_F_f` when there are no `initial_f` rows (worker's finding 3, not re-run). | (a) verified: "Parameter 'initial_f' (target 'llcpue', element 1) is missing". | (a) write a row for every fleet, or do not require one for a fleet without catch. (b), (c): a message, or document. | Principle 1: a verb's output should set up without a further edit. | (a) milestone 1; (b), (c) stage 1b (stage 9 reworks initial states) | S | Not checked. |

### Design questions (not blocking)

1. **`origin` after a verb.** `vary()` and `form()` mark the rows they copy or derive as `"user"`, so the setup message "Estimated parameters starting from opal's defaults" stops counting seasonal catchabilities and double-normal selectivities that are still at data-derived starts (verified: catchability disappears from the message after `by_seasons()`). The message then under-reports what the user has not looked at.
2. **Default priors on selectivity.** Normal, SD 2, on real-line slots, centred on values derived from the same compositions that are then fitted. The attribution run shows the centre matters (depletion 0.301 to 0.288). Whether the default should be weaker, or none, for well-informed slots is a question for the configuration contract, cheaper to settle now than after #320. DESIGN principle 3 asks for sensible defaults from the data; it does not say priors.
3. **`share` and `by_mirror()` give different objectives** (priors count per row). CONFIG-SPEC 5.9 already says `share` is for 0.2.0 map levels and mirrors go through `version_map` from stage 1b. The article should say this where it uses `share`.
4. **`get_bias_adj_vector()`** is exported with engine argument names (`do_rec_bias_ramp`, `bias_years`). If C4 is not done, at least document it in fishery terms.

## 4. The SS3 comparison

SS3 files: `case-studies/io-yft/model-files/ss3/xx-io-yft-sim-iattc-sample-tree-4-lensel/` (`control.ss` 640 lines, 250 of them not comments; `data.ss` 3545 lines). "Concepts" are the things a user must know to write the lines.

| C2 feature | SS3 control file | opal interface (idiomatic) | Verdict |
| --- | --- | --- | --- |
| Data | 3545 positional lines; fleets by number; bins declared once, with the last bin's meaning implicit | Long tables with named columns; `opal_data()` validates; bins per row | opal clearer |
| Biology at age (M, maturity) | 2 lines of 28 numbers, plus 4 option codes (`natM_type 3`, `maturity_option 3`, ...) | `biology()` with named arguments, 9 lines | Even in length; opal clearer (names, no codes) |
| Growth with age-specific K | 5 lines (model 3, the reference ages, 9 ages) and 9 parameter lines of 14 fields | 7 lines of table surgery (gap C2) | **SS3 clearer** |
| Stock-recruitment, sigma R | 6 parameter lines of 7 fields, 2 option codes | 2 arguments of `biology()` | opal clearer |
| Recruitment bias ramp | 5 numbers, one per line, commented | 4 lines calling an engine helper, break points in step numbers (gap C4) | **SS3 slightly clearer** |
| Selectivity forms, 17 fleets | 34 lines of pattern codes (24, 5, 1, ...) in two tables | 1 `form()` call; logistic is the default | opal much clearer |
| Selectivity parameters and starting values | 90 lines of 14 fields: bounds, INIT, prior, phase for every parameter; peaks in cm | None: starts from the compositions, default bounds and priors | opal much shorter. **SS3 clearer on meaning**: its peak is in cm; opal's slots are numbered, on the real line (gap C3) |
| Fixing a parameter | A negative phase on its line | `parameter_values(..., index = 4, estimate = FALSE)` | Even; opal needs slot names (C3) |
| Mirrored selectivity | `5 0 0 14` per fleet: pattern code and fleet number | `vary(..., by = by_mirror("fishing_trol_1"))` per fleet, by name | opal clearer, wordier |
| One catchability per quarter | Not expressible in this file: the model's "years" are quarters, so SS3 has one q; 0.2.0 split the index into four fleets | `vary(cfg, "catchability", "llcpue", by = by_seasons())` | opal much clearer |
| Composition variance adjustment | 1 line of 17 numbers | 3-line loop (gap C1), or nothing with the Dirichlet-multinomial default | **SS3 clearer** for fixed adjustments; opal clearer for estimated weighting |
| Switching a fleet's compositions off | A lambda line `6 17 1 0 1` (component code, fleet number, phase, value, method) | `weights(cfg, "length_composition", "llcpue", use = FALSE)` | opal clearer |
| Priors | On every parameter line (type code, mean, SD) | Defaults, stated in a message; `priors()` to change | opal shorter; SS3 more visible per parameter |
| Catch method, initial F | 5 option lines and 16 initial-F parameter lines | 1 argument; equilibrium by default | opal clearer |
| What the model will run | Read `echoinput.sso` and `warning.sso` after a run | `summary(cfg)`, `opal_setup()` messages before a run | opal clearer |

Overall: about 250 control-file lines, most of them positional numbers, against 38 lines of named calls. opal is worse in exactly three places, and they are gaps C1, C2 and C4. The converter workflow users have today (`scripts/05-io-yft-ss3-to-opal-workflow.r`, 424 lines, with a 207-line YAML configuration) is longer than either; the new interface replaces it for a model built from scratch.

## 5. Structure

The article tries to be three documents: a first tutorial, a reference showing each verb beside its rows, and a proof that the interface reproduces 0.2.0. The proof takes more than half of the page and sets its tone. Recommendation:

1. **User article** (`io-yft-new-interface.qmd`): the idiomatic build only. No `io_yft_map`, no 0.2.0 parameter list, no `lambda = 4`.
2. **Developer article** (`dev/` or a pkgdown article under a "Developers" heading, for example `io-yft-matches-0.2.0.qmd`): today's Part 2 from `c2-data` to `c2-unchanged`, unchanged, with the tests it is backed by (`test-io-yft-new-interface-part2.R`). The user article links to it in one sentence: "this interface reproduces opal 0.2.0's fit of the same model term by term".
3. The "What stage 1a runs" table moves to the end of the user article (or to the reference), with a one-line pointer at the top. A reader should see a model before a list of what is missing.

### Proposed outline of the user article

1. **The stock and the data** (as today: `opal_data()`, `summary()`, `plot()`, a few rows).
2. **A model in ten lines** (`biology()`, `opal_config()`, `summary(cfg)`; the four defaults the messages name).
3. **Check and fit** (`opal_setup()` and its messages, including the rebinning message in one paragraph; `opal_fit()`; `opal_check()`; two plots).
4. **Composition weighting** (as today, with Gemini's B2 corrected; `opal_data_weights()`; the switch to multinomial as the first verb, shown beside the rows it writes).
5. **Refining the model, one verb at a time**, each with a one-line display of the rows written:
   * a catchability per quarter (`vary()` with `by_seasons()`);
   * dome-shaped selectivity for the surface fisheries (`form()` on a vector of fleets);
   * fisheries that share a selectivity (`by_mirror()`);
   * fixing a parameter (`parameter_values()`);
   * fixed composition weights from an earlier assessment (`weights(var_adjust = )`);
   * a direct table edit where no verb exists (the K multipliers, until C2), stated as such.
6. **Fit the refined model and compare** (the two fits' depletion and data weights side by side; the refined model is the idiomatic Part 2 of this review).
7. **What stage 1a does not run** (today's table) and **where next** (the cross-model article, the developer article on 0.2.0 equivalence).

Display convention throughout: `subset(cfg$parameters, ...)` or `summary(cfg)`, never `x[x$a == ... & x$b %in% ..., c(...)]`.

## Follow-up: the restructured article (2026-12-17)

Read: `vignettes/io-yft-new-interface.qmd` at fork `tmp-248-gemini-fixes` 0f1021d, source only (not rendered, no fits re-run). One value check was run: the scalar biology behind the `exp(p$log_...)` expressions.

### 1. Does it read as the elegant interface?

Mostly yes. The refined model is now the idiomatic build: nine short sections, each one call followed by the rows it writes, with no 0.2.0 map, parameter list or `lambda = 4`. The replication is out of the way, and the stage-1a table is at the end. A reader sees a model after about 20 lines of code and a C2-like model after about 40 more. The honest sentences where a verb is missing ("until `weights()` takes one value per fleet", "no verb or `biology()` argument writes the multipliers yet") read well and set the right expectation.

What still holds it back is the first half, which was carried over almost unchanged, and a few places where the refined model still speaks in 0.2.0's terms.

### 2. What still reads as clunky

| # | Where | What | Kind |
| --- | --- | --- | --- |
| 1 | `weights-tails` and the text around it (lines 141-166) | The first verb the reader meets still writes a value that is already the default, after a 9-line paragraph on SS3's generalised size bins, shown with `lk[which(...), c(...)]` and a direct edit written out in prose. The refined model then switches those compositions off, so the explanation serves nothing later. | Article |
| 2 | `r-biology` | `exp(p$log_L1)`, `exp(p$log_k) * 4`, `exp(p$log_CV1)`, `exp(p$log_sigma_r)` unpack a 0.2.0 parameter list. They are 22, 145, 0.455, 0.1 and 0.6 (checked). One comment is garbled ("default: no default, required"). | Article |
| 3 | `not-run` | Still builds `bio_demo`, a copy of `bio`, which is now defined above it. | Article |
| 4 | `fit1-metrics`, `parameter-rows` | The first still digs in `fit1$validation$fit$metrics` for what `opal_check()` printed. The second still uses `pt[pt$quantity == ..., c(...)]` while the refined model uses `subset()`; and the `subset(...)[rows, c(cols)]` displays could use `select = `. | Article |
| 5 | `r-compare` | Eight lines of `rbind()`, `sapply()` and a local `terminal()` helper with an off-by-one index, at the point where the article should be at its simplest. | Article now (store the table in the cache); interface later (outputs, stage 1b) |
| 6 | Selectivity text | "the four fisheries whose curves C2 made asymptotic by fixing parameters" explains the choice by 0.2.0's history. An assessor wants the fishery reason: three longline fisheries and one purse seine take large fish, so their selectivity is asymptotic. "C2" appears about a dozen times in the user article. | Article |
| 7 | Lines 42 and 66 | The sentence that the not-run list is at the end appears twice. | Article |
| 8 | End of the refined model | No plot and no `opal_data_weights()` for the refined fit; the first model has both. The comparison is a table of likelihood terms only. | Article |
| 9 | `r-weights` loop | One `var_adjust` per call. | Interface: gap C1 |
| 10 | `r-mirror` | Two `vary()` calls for one mirror. | Interface: gap C5 |
| 11 | `r-selectivity` | `index = 4`, with a sentence listing what the six slots mean. | Interface: gap C3 |
| 12 | `r-growth` | Seven lines of table surgery. | Interface: gap C2 |
| 13 | `r-bias` | Break points in step numbers, engine argument names. | Interface: gap C4 |
| 14 | `data-weights` | `opal_data_weights(fit1, cfg1)` takes the configuration again although the fit was built from it. | Interface: not in my earlier list; small, stage 1b |

I could not read the upstream issues, so rows 9-13 name this review's gap numbers; the orchestrator maps them to #336, #337 or stage 1b.

### 3. Edits worth making before merge

1. **Replace the `weights-tails` subsection.** Delete the generalised-size paragraph and the no-op call. Show "a verb and the rows it writes" on the multinomial switch that the next section already makes: the call, `subset(cfg1_mn$likelihood, component == "length_composition", select = c(target, distribution, origin))[1:3, ]`, and one sentence that the same edit by hand gives an `identical()` configuration. Keep `tails` as one sentence in the composition-weighting section.
2. **Type the scalar biology in `r-biology`.** `growth = c(L1 = 22, L2 = 145, k = 0.455, A1 = 0.25, A2 = 7)`, `growth_cv = 0.1`, `sigma_r = 0.6`; keep `d$...` for the vectors at age only, drop `p`, and fix the garbled comment.
3. **Tidy the first model's leftovers.** Reuse `bio` in `not-run`; delete `fit1-metrics`; use `subset(..., select = )` in `parameter-rows`; delete the duplicate sentence at line 66.
4. **Simplify `r-compare`.** Store the two-row comparison in the cache next to the fit (the generator already computes its parts) and print it, so the helper and the `sapply()` go. Add `plot_biomass_spawning(fit_r)` or the two depletion series side by side.
5. **Say it in fishery terms.** In the selectivity section give the fishery reason for the four asymptotic fleets and keep "C2" for the comparison section and the link to the developer article.

None of these changes a number or a test except edit 4, which adds one cache element.
