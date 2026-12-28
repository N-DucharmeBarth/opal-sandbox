# Audit of the milestone 1 lists (independent reader, 2026-12-23)

Audit of recorded opal follow-ups against `upstream/dev` b2fa93c0, 2026-12-23. I read code and documents only: nothing was run or changed. "Read in code" means I traced the code but did not reproduce the behaviour.

## What went wrong, in short
- **Four parking places have no issue behind them.**
  - The config-gap items B1-B8. gap-routing.md:22 says only "later stages, STATUS follow-ups". STATUS.md:38 lists them, but nobody carried them into DESIGN or an issue.
  - A "1b verbs review", named in gap-routing.md:126, report-part1 section 5 and report-part2 section 2. No issue or design document mentions it.
  - "Stage 1b" items from the #248 review (gap-routing.md:87-93). Posted draft 28 names them as out of scope ("stage 1b"), and no stage 1b issue picked them up.
  - "End of milestone" benchmark items.
- **Two items can give wrong results today** (W1, W2). W1 is lost. W2 is covered for the new engine but is silent now.
- **One sentence in the user article is wrong** (W3). I found it in passing; it is on none of the lists.

## Can give wrong results in today's opal

| # | What | Evidence | Status and home |
|---|---|---|---|
| **W1** | `init_from()` silently drops a fit's estimated initial F when the configuration has no `initial_f` rows. The same happens to initial-age deviations, or any element without rows. The rebuilt model then starts close to unfished. | gap-routing.md:93 (D4c). `R/opal-legacy.R`, `init_from()`: `keep <- !is.na(i) & !duplicated(i)`, no message. `.opal_legacy_check_shapes()` checks the length against the number of fleets, so it passes. #373 is only about the bias adjustment. | **LOST.** Small. Extend #373, or a new small issue: a message naming what was dropped. Better before #320 closes. |
| **W2** | Deviations fixed at 0 still get a bias adjustment of 1. `initial_state(cfg, deviations = TRUE)` writes fixed zeros with b = 1, which lowers all initial numbers by `exp(-sigma_R^2/2)`, 16% at sigma_R 0.6. Recruitment deviations fixed with `parameter_values(estimate = FALSE)` behave the same. | gap-routing.md:92 (D4b), cleanup-backlog.md:59. `R/opal-verbs.R:1499-1503`; `R/dynamics.R`, `get_initial_numbers()`. The setup message fires only for *estimated* deviations (`R/bias-adjustment.R:702-720`). `opal_bias_adjust()` does set b = 0. | **COVERED for v7** (ENGINE-SPEC R35, #361). Nothing covers 0.2.9001. Suggest that the verb writes b = 0 for fixed zeros, or that setup gives a message. Small. |
| **W3** | The IO yellowfin article says of the bias adjustment "the default is no adjustment (all ones)". All ones is the *full* adjustment. | `vignettes/io-yft-new-interface.qmd:413-414` against `R/recruitment.R`, `get_recruitment()`. | New finding. One line; put it in the next docs PR or #348. |

L2 and L3 below can also change results, but less directly.

## 1. LOST items, most important first
† = only under OPEN-ITEMS' blanket line "#320 gaps and the remaining part 1 findings ... sorted while #348 runs". That line does not name them, so I count them as lost until each has a home.

| # | Source | What it is | Evidence it is not done or covered | Why it matters | Size | Suggested home |
|---|---|---|---|---|---|---|
| L1 | gap-routing.md:93 | W1 above | above | **Results** | S | #373 or new |
| L2 † | report-part1, finding 13 | A default prior stays centred on the data-derived start after the user changes `init`. | `parameter_values()` writes `init` only. DESIGN section 11 asks whether priors should be located without the data, not this. | **Results**: the prior pulls towards a value the user replaced. Visible in `summary(cfg)`, no message. | S | New: message, or move the centre |
| L3 | gap-routing.md:65 (#321 DQ3) | `model = "baseline"` with another growth option (Richards, K multipliers, growth SD) drops the bundled SC22 map and bounds without a message. | `R/opal-object.R:1032-1057`, `R/get-data.R:191`: layout differs, so generic `get_map()` and `get_bounds()`. Help says "as long as the parameters have the bundled layout". | **Results**: a different selectivity set-up is estimated than expected. | S | New (message), or #309 |
| L4 | STATUS.md:38 (B1) | Update a configuration with a new year of data while keeping the user's edits (`opal_config(data, from = cfg)`). | No text in DESIGN, CONFIG-SPEC or any draft. Setup only detects stale rows. #363 covers new data of the *same* shape only. | **Usability**: every annual assessment update needs it. | M-L | DESIGN 8.2 and a stage 4 issue |
| L5 | STATUS.md:38 (B2) | Reference-point settings (fleet allocation, benchmark years, SPR targets) as configuration. | `opal_msy()` takes them as arguments. DESIGN stage 2 covers future catch and recruitment, not these. | **Usability, reproducibility**: a saved model does not say how its MSY was defined. Relevant to blue shark in April. | M | DESIGN 8.2, stage 2 |
| L6 | gap-routing.md:88 (C2); replication/summary.md:11 | Age-specific K through `biology()`. | No `growth_k_multiplier` in `R/config-biology.R`; the article still builds the rows by hand (qmd:397). ENGINE-SPEC 9.4 only shifts their ages. | **Usability**: one line in SS3, about seven lines of table editing in opal. | S | New verbs issue, 1b |
| L7 † | report-part1, finding 11 | Growth given as mean length and SD at age. | Growth forms are `von_bertalanffy`, `richards` and `cessation` only (CONFIG-SPEC 7.2); not reserved. | **Usability**: MULTIFAN-CL users must fit a curve first. | S to reserve, M to run | Reserve with #297; run at stage 8 |
| L8 | STATUS.md:38 (B8) | Francis and McAllister-Ianelli reweighting that writes `var_adjust`. | No mention in any document or issue. | **Usability**: standard practice with the multinomial. | M | DESIGN 8.2, stage 3 |
| L9 | STATUS.md:38 (B5) | Recruitment-deviation options: sum-to-zero, early/main/forecast periods. | #361 and #362 cover fixing, tying and per-year, not these. | **Results parity** with SS3 `do_recdev`; converters need an answer. | M | DESIGN section 11, stage 7 |
| L10 | reservations report R14 (gap-routing.md:42) | Composition sample rules: minimum sample size and SS3-style tail compression. Deferred by decision, recorded nowhere else. | No `n_min` or `tail_compression` in the documents. "Tail pooling" in DESIGN 8.2 is only part of it. | **Results parity** with MULTIFAN-CL and SS3 | S-M | Add to the DESIGN 8.2 composition row |
| L11 | gap-routing.md:89 (C4) | SS3 bias-ramp break points given in calendar years. | `get_bias_adj_vector()` is called with model steps in the article. DESIGN section 11 asks only about argument names. `opal_bias_adjust()` reduces the need. | **Usability**: easy to be off by some steps. | S | Verbs issue |
| L12 † | report-part1, findings 12 and 17; epo-bet replication report line 97 | Verb gaps: no `share` argument, `initial_f` must be given for every fishery with catch, `biology()` has no units argument, no argument for `growth_age_offset`. | Checked in the `parameter_values()` and `initial_state()` code and the CONFIG-SPEC 6.2 table. | **Usability** | S-M | Verbs issue |
| L13 | gap-routing.md:91 (C6) | Show the rows of a table with a filter, e.g. `summary(cfg, "selectivity_length")`. | `summary.opal_config(object, ...)` has no filter. | **Usability** | S | Verbs issue |
| L14 | gap-routing.md:126 (D3) | One value per version and slot in a single `parameter_values()` call. | `slot` takes several names, but values are one per slot name. | **Usability** (long loops) | S | Verbs issue |
| L15 † | replication/summary.md:25 | The data-derived default start can end in a local minimum (NPO swordfish, 1.6 units worse). The summary calls it "already routed", but the #320 comment only lists it. | No issue or DESIGN question. | **Results**: a user could stop at the wrong optimum. `opal_multistart()` and `opal_jitter()` exist. | S | A sentence in the help and article advising a multistart |
| L16 | STATUS.md:38 (B6) | Stock-recruit forms beyond Beverton-Holt. | No mention of Ricker or hockey stick. | Usability, later | M | DESIGN 8.2 |
| L17 | gap-routing.md:113 (#342 DQ3) | Fitted-model plots must split by sex, spawning pool and area. | ENGINE-SPEC R44 gives the *tables* sex, area and pool; no document says the plots split. | Needed for blue shark (two sexes) | M | Comment on #311, for stage 11a |
| L18 | report-part2, 4.11 | `opal_mcmc()` should say which sampled parameters still carry data-derived default priors. | #365 requires *proper* priors only; a default prior passes. | **Results** for Bayesian fits | S | Comment on #365 |
| L19 † | report-part1, finding 16 | `plot_cpue()` uses one y-scale for all indices. | `R/plots.R:466`, `facet_wrap(~panel)`. | Usability: small indices show as flat lines | S | #311 or #348 |
| L20 | gap-routing.md:67 (#322 DQ1) | The check for invalid catch returns "no problems" if the catch array is not three-dimensional. | `R/opal-validation.R:192`. | Not reachable through `opal_setup()` today | S | Comment on #309 |
| L21 | gap-routing.md:106 (#336 DQ3) | Parameters belonging to a data component should come from a registry. | CONFIG-SPEC section 9 states the rule "for later"; the names stay hard-coded (`R/opal-setup.R:1370`). | Housekeeping | S | Comment on #297 |
| L22 | gap-routing.md:108 (#336 round 2 DQ2) | New composition rows should inherit settings from the same sex or area first. | Not in CONFIG-SPEC or any issue. | Stage 11a only | S | DESIGN note for 11a |
| L23 | STATUS.md:38 (B7) | Rename a fleet across all tables. | No verb, no mention. | Usability | S | Verbs issue |
| L24 | gap-routing.md:135 (rank 10) | Timing experiment for several regions with random effects before committing to Laplace at that size. | The #340 comment gives scaling with the number of deviations, not regions. | Planning risk for WCPO models | S-M | DESIGN section 11, before 11b |
| L25 | cleanup-backlog.md:61 | `bet_fit` benchmark starts at the optimum, so it no longer measures the cost of a fit. | STATUS.md:462 left it for the baseline refresh; the OPEN-ITEMS line on the refresh does not mention it. | Housekeeping | S | Add to the refresh line |
| L26 | report-part1, section 4 | CONFIG-SPEC still out of date: status "draft until merged"; 5.12a "after approval"; section 2 says setup holds derived tables; the `stage_catch_timing` and `stage_observation_timing` rows still say `(s-1)/n_season`; 6.1 omits `opal_estimates()`, `opal_data_weights()` and `opal_catchability()`. | Lines 12, 1246, 64, 2629-2631; section 6.1. | Housekeeping | S | Next docs PR |
| L27 | cleanup-backlog.md:60, 64 | CI: articles re-render on every push, forks included; the coverage job has no per-file times. | `render-rmarkdown.yaml` has no branch filter; `test-coverage.yaml` has no timing. | Housekeeping | S | One small CI issue, or drop |
| L28 | cleanup-backlog.md:73 | Length checks for `log_cpue_tau`, `log_cpue_omega` and `cpue_creep`. | `R/likelihoods.R:49-64`: too short gives NA (non-finite start); too long is ignored. | Crash with an unclear message, 0.2.0 call form only | S | Drop: that form goes through the import after #309 |
| L29 | replication/summary.md:21; epo-bet report line 103 | Sandbox converter stores the month within the quarter where opal reads a calendar month. | `case-studies/epo-bet/config`, `month_labels: [1]`. | Objective unaffected | S | Sandbox note |

**Suggestion:** four actions clear most of this.
1. One "configuration verbs" issue: L6, L11, L12, L13, L14, L23.
2. One DESIGN 8.2 and 11 edit: L4, L5, L8, L9, L10, L16, L24. Issue #378 has to go into 8.2 anyway.
3. One small "silent changes" issue for 0.2.9001: L1, L2, L3, W2.
4. Short comments on #297, #309, #311 and #365.

## 2. Doubtful

| Item | What is unclear |
|---|---|
| Variance profile over penalised fits when Laplace is too large (gap-routing.md:135) | The #340 comment advises "profile sigma_R over a few values", but for WCPO bigeye only, not as an opal feature. |
| Head-to-head against lanczosRTMB (gap-routing.md:117) | The pure-function rule is in DESIGN section 7; the comparison is nowhere. Probably overtaken by the state-space results; I found no decision dropping it. |
| 1e-8 initial F for fleets without catch, stage 9 (gap-routing.md:105) | CONFIG-SPEC 6.2 says "stage 9 reviews this"; DESIGN's stage 9 does not. |
| `init_from()` independent of the adapter (gap-routing.md:110) | Draft 09 of #301 has a table-keyed version; it does not mention stage gates or the 1e-8 fill. |
| Dispersion row kept when switching Dirichlet and Dirichlet-multinomial (cleanup-backlog.md:37) | Documented in `?weights`, but not that theta then means something else. Matters only for a *fixed* theta. |
| OSA residuals lost for samples with small effective n (report-part1, finding 14) | ENGINE-SPEC 13.2 has the open question (n below 0.5), settled in #363, a simulation issue. #312 would be the natural place. |
| Held review nits (#244, #242, #279) | The cleanup brief took them; STATUS.md:651 says "unlocated held nits stay in backlog" without naming them. The third `verb_form_reset` text is still missing from CONFIG-SPEC 9.3. |
| Per-sex normalisation and area panels in `plot.opal_data()` (README wave 1; STATUS.md:127) | Sexes are normalised separately, which hides the sex ratio. Not named for 11a; may be intended. |

## 3. Counts
LOST and doubtful are exact for the tables above. The other classes are estimates: I grouped duplicates across lists and did not tally row by row.

| Class | Count |
|---|---|
| LOST | 29 (6 only under the blanket OPEN-ITEMS line; 1 suggested to drop) |
| Doubtful | 8 |
| TRACKED by name in OPEN-ITEMS | about 15 |
| DROPPED by a decision | about 6 |
| COVERED by an issue or design document | about 75 |
| DONE | about 95 |

- **Examples of DROPPED:**
  - default of an absent `init_bias_adj_a` stays 0 (`comment-358-keep-default.md`)
  - seasons in #320 (STATUS.md:728)
  - estimability probe (STATUS.md:651)
  - double normal joiners left until stage 5 (STATUS.md:992; also tracked)
- **Limits:**
  - For the accepted gap-review and reservation rows (U, A and R series) I relied partly on `coverage.md` and spot checks in the code.
  - For posted issues I read the drafts and comment files, not the live GitHub text.
  - I did not check unmerged branches such as #348 and #297, so L19, L21 and L7 may already be touched there.
