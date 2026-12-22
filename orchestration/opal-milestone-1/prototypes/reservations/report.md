# Stage 1a reservations: what the configuration contract should hold now

Reservation reviewer, 2026-12-14. Design review only: no code, no PR.

**Read.** From opal upstream `dev` 6e7878b (#244 merged as PR 282, #274 as PR 283):
`dev/DESIGN.md` (all sections), `dev/CONFIG-SPEC.md` (all sections),
`R/opal-config.R` (schema and settings registry) and `R/config-parameters.R`.
From the fork: `242-legacy-preset` @ 7a1e288 (spec §5.3, §6.1 `init_from()`,
§8, §9.6). From this repository: the milestone README (wave 3 DESIGN proposals,
case-study replication plan), `gap-routing.md`, `decisions-summary.md`,
STATUS.md follow-ups (B1-B8, #244 review DQ2/DQ6, #242 review D1), the #246
brief, and `prototypes/config-gaps/report.md`. This review builds on that gap
review and does not repeat its items.

**Case studies.** I inventoried every case study's model files, converter
configs and fit scripts: io-yft (C2), epo-bet (B0, B1, O0-O2), npo-swo (00,
07/07s, O0-O2b, phase D), swpo-alb (M0-M3, O0-O4), npo-bsh (S6, B2e, O0-O2),
wcpo-bet (MFCL, SS3 01/02; there is no opal model yet), and
`simulations/{timing,selectivity}`. The last two are a standalone RTMB model,
not opal; they only need opal's selectivity functions.

**What "reserve" means here.** The spec has a line, and table rows, columns or
option values can represent the feature. `opal_setup()` (#243) rejects it with
a §9.5 stage message until an engine runs it.

Not every later change costs the same. `.opal_check_config()` requires the
exact tables and the exact columns (`config_structure`), so the kind of change
sets the cost:

| Kind of change | Effect on configurations saved earlier | Cost later |
|---|---|---|
| **K: key or meaning** (what a column value means) | Read silently with the new meaning (no error) | Highest: silent reinterpretation, which breaks invariant 5's spirit |
| **F: format** (a new column or table) | Fail `config_structure` | High: needs a migration for every saved configuration and converter output |
| **N: name** (a new option value, quantity, form, parameter or component name) | Still valid | Low: additive. Reserving the name now only gives a stage message in place of `setup_option`, and lets converters write it |

Ranks in (B) follow this order.

---

## (A) Feature matrix per case study

The Status column uses these values:

* **yes**: the 1a tables hold it, and the 0.2.0 engine runs it.
* **res n**: the tables hold it, and setup rejects it until stage n (CONFIG-SPEC §9.5).
* **missing-N / missing-F / missing-K**: the tables have no home for it. The suffix is the cost class of adding one later, from the table above.

"→ Rn" points to the recommendation in (B).

### io-yft (SS3 3.24, quarterly as years; opal fit C2)

| Feature | Used where | Status | Spec |
|---|---|---|---|
| 16 fisheries + 1 survey; catch in numbers | SS3, C2 | yes | §3.1-3.2 |
| Quarter-as-year steps, 256 steps | SS3, C2 (`dt = 0.25`) | yes | §4.2, §5.1 |
| Age 0 dropped; ages 1-28 | C2 | yes (`min_age`) | §5.2 |
| Age-specific K (GM3, 9 multipliers) with SS3 plus-group length | SS3, C2 | yes | §5.12 `growth_k_multiplier`, `growth_plus_group` |
| CV of length-at-age (pattern 0) | SS3, C2 | yes | §5.12 `growth_variability` "cv" |
| M, maturity, Mat×Fecund and weight as vectors at age | SS3, C2 | yes (#246 A2) | §7.2 "vector" |
| Beverton-Holt; h, sigmaR fixed | SS3, C2 | yes | §5.12 |
| Rec devs, sum-to-zero (`do_recdev 1`) | SS3 | missing-N (sum-to-zero: gap B5, stage 7) | §5.9 |
| Bias-adjustment ramp | SS3, C2 | yes (rows; A16) | §5.9 |
| Hybrid F, catch se 0.01 | SS3 | res 10 (`catch_method`); catch with error res (`likelihood` "catch") | §5.2, §5.10 |
| F-ballpark penalty (year 160, lambda 1) | SS3 | missing-N (not carried to C2) | (C) |
| Age-based double normal (SS3 age pattern 20), 4 of 6 estimated | SS3 | res 5 (`selectivity_age` double normal) | §5.5, §7.2 |
| Length-based double normal in place of it | C2 | yes | §5.12 slots |
| Mirrors 15, 16 → 14 | SS3, C2 | yes (A1) | §5.6 |
| Logistic survey selectivity | SS3, C2 | yes | §7.2 |
| Analytic (float) q; extra SD flag with SD 0 | SS3 | res 8 ("analytic"); yes (`index_extra_sd`) | §7.2, §5.12 |
| Four quarterly q for one series | C2 | yes (U1 adapter) | §5.6 |
| Index normalised to mean 1 | C2 | data prep (A12) | — |
| Length comps on their own bins, open last bin 198+ | SS3, C2 | yes (rebinning; #248 carry-over) | §3.4, §5.2 |
| `mult_by_lencomp_N`; add_to_comp 1e-9/1e-10 | SS3, C2 | yes (`var_adjust`, `add_to_comp`) | §5.10 |
| Generalised size comps, first bin -30 (accumulate) | SS3 (dropped in C2) | yes (`tails`) | §3.4, §5.10 |
| Default priors N(0, 2) on selectivity, prior lambda 0 in SS3 | C2 | yes (U5) | §5.9 |
| Benchmarks: MSY, SPR/B targets, benchmark years; F report units | SS3 | missing-F (gaps B2, B3) | → R8 (F report); B2 (C) |

### epo-bet (SS3 3.30, quarterly ages; opal O0-O2)

| Feature | Used where | Status | Spec |
|---|---|---|---|
| 22 fisheries + 1 survey; mixed numbers/biomass catch | SS3, opal | yes | §3.1 |
| Growth cessation (GM8); SD linear in length (CV pattern 2) | SS3, opal | yes | §7.2 "cessation", "sd" |
| M vector at age (41 quarters) | SS3, opal | yes | §7.2 |
| Fleet-specific catch weight-at-age | SS3 | missing-N (opal derives catch weight; DESIGN §9) | (C) |
| Mid-step weight (`Wt_Mid`) | opal | res 5/6 (biology at fractions) | §4.5-4.6 |
| Initial equilibrium with fixed InitF (fleets 2, 19); initial-equilibrium catch, lambda 0 | SS3 | yes (`initial_f`); initial catch missing-N | → R12 |
| SR_regime initial offset (B0 only, estimated -0.41) | SS3 B0 | missing-N (DESIGN §9 decided "initial recruitment offset with its own prior") | → R12 |
| Early devs (quarters -7 to 16) as initial deviations | SS3, opal | yes (`initial_deviation`) | §5.12 |
| Rec devs not sum-to-zero; late devs | SS3 | yes | §5.9 |
| Length double normal plus age pattern 10 (age 0 = 0), multiplied | SS3 | res 5 (both components) | §5.5 |
| Age pattern 11 (ages 1-3 = 1) for OBJ-Disc | SS3; opal age double normal | res 5 (`selectivity_age` "fixed"); yes (age double normal) | §7.2 |
| Mirrors (8-14 → 1-7; 21-22 → 15, 19) | SS3, opal | yes | §5.6 |
| Float q | SS3 | res 8 | §7.2 |
| Length comps 2 cm + generalised size comps 10 cm, positive first bin (truncate) | SS3, opal | yes | §5.10 `tails` |
| Var-adjust factors 4 and 7 | SS3, opal | yes | §5.10 |
| Ageing-error definition; CAAL (lambda 0) | SS3 | data missing (D2: later contract bump); ageing-error config missing-N | → R10 |
| Forecast (average F, control rule) and benchmarks | SS3 | missing-F (stage 2) | (C) |

### npo-swo (SS3 3.30, two sexes, four seasons, annual ages)

| Feature | Used where | Status | Spec |
|---|---|---|---|
| 19 fisheries + 8 surveys; block fleets in the bridge | SS3, opal | yes | §3.1 |
| Four seasons with **annual ages** (`dt = 1`, events within the year) | SS3 00 | res 6 (catch pulses, observation fractions) | §4.3, §5.4 |
| Seasonal (quarterly) catch removed through the season | SS3 00, phase D | res 6/10 | §4.3 |
| Spawning month 5, settlement month 7 | SS3 00 | res 7 (`timing` spawning; `recruitment.fraction`, `delay`) | §5.4, §5.7 |
| Two sexes: sex-specific growth and M (direct parameters, offset approach 1) | SS3 00 | res 11a (partitions, `by_partitions()` versions) | §5.3, §6.2 |
| Female fraction 0.5; SSB from females | SS3 | res 11a (`spawning` by group); yes as `spawning_potential` × 0.5 | §5.8 |
| Weight-at-age by season | SS3 00, phase D | res 5 (biology at fractions) | §4.5 |
| Growth linear below A1 = 0.5 (SS3 young-age rule) | SS3 | missing-N | (C) |
| Age-specific M by sex | SS3 00 | res 11a | §5.3 |
| Selectivity blocks 1994-97 and 2004-09, replace | SS3 00 | res 5 (`by_blocks()`) | §6.2 |
| Mirrors, including survey → fishery | SS3, opal | yes | §5.6 |
| Pattern 24 with start/end logits at -999 | SS3, opal | yes (slots 5-6 at -9) | §5.12 |
| Recruitment index (SS3 units 33) at age 0 | SS3; opal age-0 selectivity | yes (age component "fixed" or age double normal) | §7.2 |
| Float q; failed q mirror (link 2) | SS3 | res 8; mirror yes (`version_map`) | §5.6 |
| Init F on F6 applied through the year | SS3 | yes at f = 0; through the year res 9/10 | §5.12 |
| Quarterly compositions with each quarter's lengths | SS3 00 | res 6 (`length_time`) | §5.10 |
| Composition rows: sex code 0 with both vectors | SS3 | yes (sex NA) | §3.4 |
| mintailcomp, minsamplesize | SS3 | missing-F (no column) | → R14 |
| Lambdas 0.5 on fisheries; lambda 0 indices dropped | SS3, opal | yes (`lambda`, `use`) | §5.10 |
| F report units 4 (ages 1-10) | SS3 | missing-F | → R8 |
| MSY, SPR target, forecast F_MSY | SS3 | missing-F (stage 2) | (C) |

### swpo-alb (MULTIFAN-CL 2.2.7.0, two regions; opal O0-O4 from M3)

| Feature | Used where | Status | Spec |
|---|---|---|---|
| October-September model year (`month_1` = 10) | MFCL, opal | yes (`year_start_month`; `stage_year_start` 1b where a year is split) | §4.2 |
| Fishing incidents in months; Baranov per incident | MFCL | res 6/10 (pulses, piecewise-constant F) | §4.3 |
| Two regions; fixed movement matrices: 4 periods × 12 ages × 2×2 | MFCL M0 | res 11b (`movement`). Movement **by age** and **by period within an annual step**: missing-K/F | → R2, R4 |
| Movement weeks (periods) | MFCL M0 | res 11b (`timing` movement rows, `step` + `fraction`) | §5.4 |
| Fixed recruitment split 0.82/0.18; estimable region parameters | MFCL M0 | split yes as `recruitment.share` (fixed); estimated or time-varying missing-K | → R5 |
| Regional recruitment deviations (all 0 here) | MFCL M0 | missing-K | → R3 |
| SRR lag 1 year, SRR fitting window, last 2 recruitments at the mean | MFCL | lag yes (`recruitment.delay`, res 7); window and terminal rules partly (fixed `estimate` rows) | §5.7, §5.9 |
| SRR as a penalty with steepness fixed | MFCL | yes (BH, `sigma_r`) | §5.12 |
| Initial population from average Z of the first periods; total population scaling | MFCL | missing-N (an `initial_state` option); scaling apart from the SRR → R12 | §5.2 |
| VB with independent mean lengths of ages 1-4 | MFCL | missing-N (closest: `growth_k_multiplier`) | (C) |
| SD of length-at-age linear in mean length | MFCL, opal | yes ("sd") | §7.2 |
| Lorenzen M (fixed) | MFCL | yes as vector; form "lorenzen" missing-N | (C) |
| Length-based **cubic spline selectivity, 3-4 nodes** | MFCL | decided reservation (knots in 1a, spline form) | → R6 |
| Selectivity groups (shared across fisheries) | MFCL | yes (mirror) | §5.6 |
| **Seasonal selectivity** (4 patterns, fisheries 1-7) in an annual-step model | MFCL | missing-F (`version_map` has no within-step key) | → R4 |
| Non-decreasing; zero for the first n ages; constant above age 11 | MFCL | missing-N (form options) | → R6 |
| CPUE from index fisheries with a time-varying CV | MFCL, opal | yes (`sd_log` per row) | §3.3 |
| Catch-conditioned with effort; effort devs (all 0); catch error flags | MFCL | not needed (effort-conditioned F is a separate model, DESIGN §5.6) | (C) |
| Robust-normal LF likelihood; drop samples < 50 fish; cap 1000; Francis divisors | MFCL; opal multinomial | distribution missing-N; minimum n missing-F; cap and divisors yes (`n_cap`, `var_adjust`) | → R14 |
| Dirichlet-multinomial; tail pooling | opal script 07 | yes | §5.10 |
| Conditional age-at-length (33 records) | MFCL M0-M2 | data missing (D2, later contract bump) | (C) |
| Catch in numbers and weight, mixed | MFCL, opal | yes | §3.1 |
| MFCL catch code -1 (missing catch) | adapter | yes (legacy record, #242) | §8.4 |

### npo-bsh (SS3 3.30.19, S6 base; opal from B2e). DESIGN §3's April driver

| Feature | Used where | Status | Spec |
|---|---|---|---|
| Two sexes: sex-specific M, growth, weight-length | S6 | res 11a (`by_partitions()` versions) | §5.3, §6.2 |
| **Female selectivity as offsets from the male curve** (Male option 4: peak, two widths, final, apical scale; 12 fleets) | S6 | missing-K (`parameters.group` within a version is undefined) | → R7 |
| F18 male dogleg offsets on a spline (Male option 2) | S6 | missing-K/N | → R6, R7 |
| **Joint sex × length compositions** (SS3 sex 3; every lencomp row) | S6 | missing-K (no rule for one likelihood row over both sexes' samples) | → R9 |
| **F18 cubic spline, 5 knots** (auto-placed from data, fixed); GradLo/GradHi estimated; node 3 fixed reference | S6 | decided reservation | → R6 |
| F8 blocks 1973-81 / 1982-92 (replace) | S6 | res 5 | §6.2 |
| F19 annual deviations on peak and female peak offset, 2004-2020, multiplicative, SD 0.6 fixed | S6 | res 5 (`by_devs()`); deviation on an offset → R7; link function: §5.5 helper | §6.2 |
| Initial-equilibrium regime offset (1970, estimated) | S6 | missing-N | → R12 |
| F-ballpark penalty (2013) | S6 | missing-N | (C) |
| Initial F on F4 with initial-equilibrium catch 40,000 t, lambda 1 | S6 | `initial_f` yes; initial catch as data and its likelihood missing-N (DESIGN §8.2, stage 9) | → R12 |
| Settlement month 7, spawning month 1 | S6 | res 7 | §5.7 |
| Richards (shape 1) growth, CV young/old | S6 | yes | §7.2 |
| Fecundity a·L^b (pups) | S6 | yes (vector at age) | §7.2 |
| Float q; extra SD via add_to_survey_CV | S6 | res 8; yes (`index_extra_sd`, or added to `sd_log` in data prep) | §5.12 |
| Indices and comps in month 7 | S6 | res 6 | §4.1 |
| Hybrid F | S6 | res 10 | §5.13 |
| Survey and fishery mirrors (pattern 5, 15) | S6 | yes | §5.6 |
| One generalised size-frequency sample (F11, 24 irregular bins) | S6 | yes (own bins, rebinned) | §3.4 |
| MSY (Do_MSY 2), benchmarks, F report basis F/F_MSY | S6 | missing-F | (C) |

### wcpo-bet (MFCL 2020 simplified; SS3 rebuild; no opal model yet)

| Feature | Used where | Status | Spec |
|---|---|---|---|
| Quarterly steps; 4 recruitments a year with an annual SRR | MFCL | yes (`dt = 0.25`); annual SRR on quarterly recruitments res 7 (`deviations = "per_year"`, L) | §5.7 |
| Cubic spline, 5 nodes; zero above an age class; first 3 ages zero; non-decreasing | MFCL | decided reservation + form options | → R6 |
| Seasonal catchability on the index fishery | MFCL | res 8 (`by_seasons()` on catchability) | §6.2 |
| Weight compositions (1 kg bins; SS3: 1-2 kg bins with plus group) | MFCL, SS3 | yes | §3.4 |
| SS3 natM_type 4 (seasonal interpolation) | SS3 | yes as vector | §7.2 |
| F report ages 12-40 | SS3 | missing-F | → R8 |

### Cross-cutting features from DESIGN.md (§5-8) not used by a case study yet

| Feature | Driver | Status | Spec |
|---|---|---|---|
| Recruitment distribution as a versioned quantity (DESIGN §5.5 list) | IOTC yft, albacore | missing-K (not in §7.2; `recruitment.share` fixed) | → R5 |
| Covariates in the versions-plus-map helper; DSEM plug-in | research track | missing-K (data table later, D2) | → R11 |
| Selectivity applied to the initial catch is a chosen version (DESIGN §5.6) | blue shark, albacore | missing-K | → R12 |
| Discards with retention curves (DESIGN §8.2) | swordfish, longline | missing-N/K (which catch the data hold) | → R13 |
| Age compositions with ageing error (DESIGN §8.2) | otolith data | data later (D2); config missing-N | → R10 |
| Vulnerable biomass by fishery at the observation time (DESIGN §7 interfaces) | swordfish MSE | missing-F (`outputs` has no target) | → R8 |
| Catch with error, with a per-fleet SD | IOTC yft | component reserved; SD parameter missing-N | → R15 |
| Projections, reference points, closed-loop state | blue shark, MSE | missing-F (gap B2; stage 2) | (C) |
| Tagging, close-kin, conditional age-at-length | various | data later (D2) | (C) |

---

## (B) Recommended reservations

**15 recommendations, ranked by the cost of doing each one later** (K, then F,
then N; within a class, by how soon a driver needs it). Each one can be
accepted or rejected on its own. "Spec" means opal `dev/CONFIG-SPEC.md`.

Most of them need only spec text and setup's stage check (#243, not started).
Three change code that has already merged: R1, R2 and R8. They need one small
follow-up issue; a draft is in Appendix E.

### R1. A configuration format version (F; foundation for the rest)

* **Reserve:** the setting `config_format` (int, global; value 1 in stage 1a). `opal_config()` and `opal_from_legacy()` write it, and it is read-only like `preset` (§5.2, `verb_setting_read_only`). `opal_setup()` and the round trip check it. A value above the package's is an error: new id `setup_config_format`, "made by a newer opal; update opal". A value below is upgraded by a migration function from stage 4. Spec §5.2 also gets a line saying that a format change (new table, column or key meaning) bumps it.
* **Why:** a saved model is its configuration (DESIGN §5.7, spec §2). `config_structure` rejects a configuration whose tables or columns differ, and nothing records which format wrote one. Stage 4's contract bump has a rebuild path for fits (v6 → v7), but none for configurations. Two further format changes are already planned: explicit length edges (spec §5.2) and the catchability unit when centring stops (spec §5.12; see D5). Every reservation this review rejects, or misses, will need the same mechanism.
* **Cost:** now, one settings row, a registry entry and one check, with no effect on the 0.2.0 engine. Later, configurations saved without it can be told apart only by looking at their columns, which is fragile and fails for any K-class change.
* **Issue:** #243 (spec, setup check) plus the follow-up issue in Appendix E (`opal_config()` and `opal_from_legacy()` write the row; #242 if it has not merged yet). Implemented at stage 4.

### R2. Movement rows keyed by area name and age (K; #244 review DQ6)

* **Reserve:** spec §5.9's keying rule and §6.2 `move()`. `movement` parameter rows use `group` for the area moved from, `target` for the **name** of the area moved to, and `index` for the age class (1 when the rate is the same at every age, under form `"matrix"`). Reserve the form `"matrix_at_age"` (one row per age class, from stage 11b) in §7.2. Seasonal or period movement goes through `version_map` (by step, and R4 within a step).
* **Why:** today `index` is the position of the destination among the areas of `partitions`, in order of first appearance. That breaks spec §1 ("every reference between tables is by name, never by position"): rerunning `partition()` with the areas in a different order silently changes what each rate means. It also uses up `index`, the only element key, which age-varying movement needs. Age-varying movement is required by DESIGN §7, by swpo-alb (12 age-specific matrices per period) and by IOTC yellowfin.
* **Cost:** now, a small change to the merged `move()` code and spec text, before any configuration has movement rows. Later, a K change: saved rows would be reinterpreted, and the position-based meaning would need a migration.
* **Issue:** new follow-up (Appendix E), since #244 has merged; spec text in #243. Implemented at stage 11b.

### R3. Recruitment deviations keyed by pool and settlement group (K; #244 review DQ2)

* **Reserve:** a spec §5.9 rule for `recruitment_deviation` and `recruitment_bias_adjustment` rows:
  * `target` NA means deviations shared by every pool (today's one pool);
  * `target` = a pool name means that pool's own deviations;
  * `group` other than `"all"` holds deviations for one settlement group (MFCL's regional recruitment variation, a time-varying split), applied on top of the group-`"all"` rows.

  `recruitment()` writes and replaces only the rows of its own pool once there is more than one pool. Setup issues `stage_recruitment` (7) for any row with a non-NA target or a group other than `"all"`.
* **Why:** `recruitment()` rewrites the global deviation rows from one pool's `deviations` map, so with two pools the last call wins. DESIGN §7 requires more than one spawning pool. swpo-alb M0 has regional recruitment deviations (all 0 in the diagnostic case, but they are part of the model's structure).
* **Cost:** now, spec text only. NA keeps today's meaning, so no 1a code or rows change; the verb change can wait for stage 7. Later, a K change, because the meaning of NA-target rows would have to be decided after configurations exist.
* **Issue:** #243 (spec text and stage check). The verb change is the stage 7 work.

### R4. Versions that vary within a step (F)

* **Reserve:** a `month` key column (int, NA = every event of the step) in `version_map`. A row with `month = m` applies to the target's events whose calendar time falls in month m of the step. Setup issues `stage_versions` (5; 11b for movement; 8 for catchability) for any non-NA `month`. As an alternative the project lead may prefer `fraction` intervals; month matches how data and seasons are dated (spec §4.1).
* **Why:** DESIGN §5.2 makes annual dynamics with sub-annual events the way to model seasons without empty age classes. But `version_map` resolves versions by step only, so a quantity cannot change between the pulses or events of one step. The case studies need exactly that:
  * swpo-alb: seasonal selectivity (four patterns for fisheries 1-7) and four movement periods within an annual model;
  * npo-swo: four seasons with annual ages;
  * wcpo-bet: seasonal catchability.

  With `dt = 1/4` the step key works, but then ages are quarters, and the swordfish and albacore converters need annual ages.
* **Cost:** now, one column that is always NA in 1a. #241's lookup (`.opal_version_lookup()`) and the `by_*()` verbs write NA, so the change is small, but it touches merged code. Later, an F change to the table every converter writes.
* **Issue:** spec and stage check in #243; the column in the follow-up (Appendix E). Implemented at stage 5.

### R5. Recruitment distribution as a versioned quantity (K)

* **Reserve:**
  * the quantity `recruitment_distribution` in §7.2: versioned per pool, form `"shares"`, with `parameters` rows `recruitment_share` (`group` = the settlement group the share goes to, table unit a proportion, transform reserved as `"logit"`, see R11) and with deviations through `by_devs()`;
  * a spec §5.7 rule: when a pool has a `recruitment_distribution` version, its parameter rows give the shares and `recruitment.share` must be NA. Otherwise `recruitment.share` is the fixed split, as today.

  Setup rejects it with `stage_area` (11b).
* **Why:** DESIGN §5.5 lists "recruitment distribution" among the versioned quantities, and DESIGN §7 requires a split that varies over time (IOTC yellowfin). swpo-alb's MFCL "region parameters" are an estimable split. In the spec, the split is only a fixed column of `recruitment`, so an estimated split has no home, and adding one later gives two homes for the same number.
* **Cost:** now, spec text and names. Later, a K change to `recruitment.share`, which would no longer always mean the split.
* **Issue:** #243 (spec, stage message), #245 (names in §7.2). Implemented at stage 11b.

### R6. Form options as fixed `parameters` rows; spline and MFCL selectivity shapes (decided in principle; complete it)

* **Reserve:** proposal (2) of the user's "selectivity beyond 6 parameters" note takes the parameters-rows route; no new table is needed. Numeric form options are fixed `parameters` rows of the version (`estimate = FALSE`, `transform "none"`), named in the form registry. The rows:
  * `selectivity_spline_knot` (index k, in `length_units` for the length component, years for the age component): the number of rows sets the number of knots;
  * `selectivity_spline_value` (index k, estimated; the reference node fixed);
  * `selectivity_spline_gradient_low` and `selectivity_spline_gradient_high` (SS3 pattern 27 estimates both);
  * `selectivity_zero_below` (the first n ages or lengths at zero; MFCL fish flag 75; wcpo-bet);
  * `selectivity_zero_above` (wcpo-bet FAD fisheries);
  * `selectivity_constant_above` (MFCL fish flag 3).

  Discrete variants are form names: `"cubic_spline"` and `"cubic_spline_monotone"` (MFCL's non-decreasing flag 16). Knot placement from the data (SS3 Spline_Code 2) is a verb or converter rule that writes knot rows, not a stored option. The slot count comes from the registry and the option rows, never from a fixed 6 (spec §5.12 "engine slots 1-6 in stage 1a" becomes "slots of the form"). Setup issues `stage_selectivity_form` (5) for the spline forms and option rows.
* **Why:** decided for spline knots (user, 2026-12-14). Every spline in the case studies needs it: npo-bsh F18 (5 knots, gradients, a fixed reference node), wcpo-bet (5 nodes), swpo-alb (3-4 nodes). The zero, constant and monotone options are how MFCL age selectivity is written (swpo-alb, wcpo-bet), and the converters need them. Fixed rows keep invariant 8 ("fixed inputs belong in the configuration"), and spec §5.9 already says every fixed numeric input is a parameters row.
* **Cost:** now, spec rows, registry entries and the stage message. Later, nothing structural if the route is fixed now, but a separate options table added later would be an F change.
* **Issue:** #243 (spec, setup slot counts against the registry), #245 (form names). Implemented at stage 5.

### R7. Partition rows within one version are offsets (K; blue shark's female selectivity)

* **Reserve:** a spec §5.9 rule. In a version's `parameters` rows:
  * the `group = "all"` rows are the base;
  * rows with another group hold that group's **offsets** from the base, on the estimation scale (additive);
  * offset-only parameters are named in the registry, e.g. `selectivity_scale` for the apical scale (SS3 Male option 4's fifth offset).

  Separate values per group remain separate versions (`by_partitions()`). `by_devs()` deviations may target an offset row (S6's F19 deviations on the female peak offset). Setup issues `stage_sex` (11a) for any group row other than `"all"` within a versioned quantity.
* **Why:** DESIGN §8.2 requires "female selectivity as an offset from the male curve" for blue shark (12 S6 fleets use SS3's Male option 4, and F18 a male dogleg on a spline). SS3's sex offsets for growth (offset approach 2) take the same form. Today `parameters.group` within one version has no stated meaning, while `by_partitions()` already gives separate versions. Whatever a group row means must be fixed before any configuration has one.
* **Cost:** now, spec text and a stage check. Later, a K change, because existing group rows would be reinterpreted.
* **Issue:** #243. Implemented at stage 11a (the April path).

### R8. `outputs` gets `target`, `age_lower`, `age_upper` (F; gap B3 and DESIGN §7)

* **Reserve:** three columns in `outputs`:
  * `target` (chr; NA = the population; a fleet or index for per-fleet quantities);
  * `age_lower` and `age_upper` (dbl, years; NA = all ages).

  Reserve the quantity names `"fishing_mortality"` (with an F-type option through the name, e.g. `"fishing_mortality_apical"` or `"fishing_mortality_average"`) and `"vulnerable_biomass"` (target a fleet or index, at the observation time). Setup issues `stage_outputs` (1b; F options from stage 3).
* **Why:** every SS3 case study reports F over an age range or relative to F_MSY:
  * npo-swo: F report units 4, ages 1-10;
  * wcpo-bet: ages 12-40;
  * io-yft, epo-bet, npo-bsh: F_report_basis settings.

  DESIGN §7 requires "vulnerable biomass by fishery and index at the observation time" for the swordfish MSE. Gap B3 already asked to "reserve an outputs options column at 1b". Typed columns follow spec §1 better than a generic options column.
* **Cost:** now, three always-NA columns in a table that holds only default rows. #241 has merged, so this needs a small change in the follow-up issue. Later, an F change (the reason gap B3 put it before 1b).
* **Issue:** follow-up (Appendix E) for the columns; spec text in #243. Implemented at stages 1b and 3.

### R9. Joint sex × length compositions: one rule for likelihood groups (K)

* **Reserve:** a spec §5.10 rule:
  * a `likelihood` row whose group holds both sex partitions, applied to sexed samples (`compositions.sex` set), is a **joint** composition, with proportions over sex × bin summing to 1 (SS3 sex 3);
  * rows for single-sex groups are separate per-sex compositions (SS3 sex 1 or 2);
  * samples with `sex` NA under a sexed model are compared with the sum over sexes (SS3 sex 0).

  Setup issues `stage_sex` (11a).
* **Why:** DESIGN §8.2 requires "joint sex-by-length compositions" for blue shark, and every S6 length-composition row is sex 3. The 1a rows (`likelihood.group`, `compositions.sex`) can already hold all three cases. What is missing is what they mean, and that must be fixed before converters write them.
* **Cost:** now, one paragraph. Later, a K change to existing likelihood rows.
* **Issue:** #243. Implemented at stage 11a.

### R10. Ageing error through versions, not a likelihood column (N; design choice now)

* **Reserve:**
  * the quantity `ageing_error` in §7.2: versioned, form `"normal"`, parameters `ageing_error_bias` and `ageing_error_sd` per true age class (`index`), in years;
  * `version_map` rows with `target` = the fleet whose age data use it;
  * the likelihood components `"age_composition"` and `"conditional_age_at_length"` (as `"catch"` is reserved).

  The data tables stay out of 1a (D2). Setup issues `stage_age_data` ("after April, with a contract bump").
* **Why:** the orchestrator's list proposed "an ageing-error option on age-composition likelihood rows". A likelihood column would be an F change, and a version per definition mapped to fleets needs none. It also lets ageing error vary over time (new readers) through `by_blocks()`. epo-bet has one ageing-error definition and conditional age-at-length data; swpo-alb has conditional age-at-length data; DESIGN §8.2 lists age compositions with ageing error.
* **Cost:** now, names and a spec paragraph. Later, low (additive), *if* the route is fixed now; the cost avoided is a likelihood column.
* **Issue:** #243, #245. Implemented after April.

### R11. Parameter scales: bounds, priors and transforms (K for MCMC)

* **Reserve:** spec §5.9 rules:
  1. `init`, `lower`, `upper` and the prior parameters are always in table units, whatever the transform. A later change of a parameter's transform (stage 1b or a fishery-term form) never changes stored values.
  2. A prior's density applies on the **estimation scale** of the row's `transform`, as in 0.2.0 (no Jacobian). The stated pairs are "lognormal" with "log" and "normal" with "none". Changing a row's `transform` therefore changes its prior, and setup says so. Alternatively the lead may decide that densities apply to the table value, with a Jacobian; either way, decide it now.
  3. Reserve the transform value `"logit"` (steepness, shares, proportions, R5) with a `"beta"` or logit-normal prior pairing, rejected by `setup_transform` in 1a.
* **Why:** opal fits with NUTS (`opal_mcmc()`), where the scale on which a prior density applies changes the posterior. Today the spec implies rule 2 only for the log case. A later engine that estimates steepness on the logit scale, or a fishery-term selectivity form, would otherwise reinterpret every stored prior silently. These are the orchestrator's "parameter scales/transforms for bounds and priors".
* **Cost:** now, text. Later, a K change for every configuration with priors (the default preset writes them, U5).
* **Issue:** #243 (spec §5.9), with #246 (U5 default priors follow rule 2).

### R12. Initial state: initial catch, recruitment offset, initial selectivity (N + K)

* **Reserve:**
  * the `initial_state` parameters `initial_catch` (target a fleet, table unit the fleet's catch units, fixed) and `initial_recruitment_offset` (log-scale, with its own prior; DESIGN §9 "initial recruitment offset with its own prior");
  * the likelihood component `"initial_catch"` (SS3's initial-equilibrium catch lambda; S6 lambda 1);
  * a spec rule that `version_map` rows with **`step = 0`** apply to the initial equilibrium cycle, falling back to the step-1 version when absent (DESIGN §5.6: "the selectivity applied to the initial catch is a chosen version").

  Setup issues `stage_initial_state` (9).
* **Why:**
  * blue shark: S6's initial-equilibrium catch on F4 (DESIGN §8.2, stage 9), the regime offset in S6 and in epo-bet B0, and the initial F that doubles when left free without the catch;
  * swpo-alb and DESIGN §8.2: an initial population scaled apart from the stock-recruit relationship;
  * npo-swo: init F applied through the year.

  The initial catch is a fixed input, not a calendar observation, so it belongs in the configuration (invariant 8).
* **Cost:** now, names plus one key rule. Later, the names are N, but `step = 0` is a K change to the step domain.
* **Issue:** #243, #245. Implemented at stage 9.

### R13. Retention and discard mortality, and what `catch` holds (N + K)

* **Reserve:**
  * the quantities `retention` (versioned per fleet; forms `"none"` (default, all retained), `"logistic"`, plus an asymptote parameter) and `discard_mortality` (versioned per fleet, form `"vector"`, a proportion);
  * the likelihood components `"discard"` and `"retained_composition"`;
  * a spec §3.2 sentence: catch rows are **retained** catch (landings). With retention `"none"` that is the total catch, as today. Discard observations are a later data table (contract bump, D2).

  Setup issues `stage_retention` ("after April", DESIGN §8.2).
* **Why:** DESIGN §8.2 has "selectivity times retention, as two versioned components". No case study uses discards now (discard option 0 throughout), but SS3 longline fleets do, and the swordfish case studies are expected to. The one thing that cannot wait is what the catch data mean.
* **Cost:** now, names and one sentence. Later, a K change to what every catch row means, if left unstated.
* **Issue:** #243 (spec text), #245 (names).

### R14. Composition sample rules: minimum sample size and SS3 tail compression (F)

* **Reserve:** two `likelihood` columns:
  * `n_min` (dbl, NA = none): samples with fewer fish are left out. MFCL parest 312 = 50 (swpo-alb); SS3 `minsamplesize` is a floor, not a filter, so its meaning goes in the spec text;
  * `tail_compression` (dbl, NA = off): SS3 `mintailcomp`, which pools end bins whose observed proportion is below the threshold. That differs from `min_size`/`max_size`, which pool at fixed edges.

  Also reserve the distribution names `"robust_normal"` (MFCL 141 = 3; swpo-alb, wcpo-bet) and, for the record, `"dirichlet_multinomial_saturating"` (SS3 CompError 2). One value per component on the 0.2.0 engine; setup issues `stage_likelihood_option` (after April, DESIGN §8.2's composition likelihood options).
* **Why:** swpo-alb's conversion drops samples under 50 fish in data preparation, which makes a modelling choice part of the data. SS3 files set both options (off or near-off in these case studies, but set). DESIGN §8.2 lists composition likelihood options for albacore.
* **Cost:** now, two always-NA columns. #240 merged `likelihood`, so this goes in the follow-up. Later, an F change to a table every converter writes.
* **Issue:** follow-up (Appendix E) and #243. Implemented after April. *Reject this one if the lead prefers to wait for R1's migration path: of the F items it has the weakest driver.*

### R15. Catch with error: a per-fleet SD (N)

* **Reserve:** the parameter `catch_sd` (quantity `catch_observation`, unversioned, `target` = fleet, table unit the SD of log catch, transform log) next to the already reserved component `"catch"`. Setup issues `stage_catch_likelihood`.
* **Why:** every SS3 case study carries a per-fleet catch SE (0.01-0.05), and IOTC yellowfin needs catch fitted with a small error (DESIGN §3, §8.2). Converters can then write it instead of dropping it.
* **Cost:** low either way; listed so that the reserved component is complete.
* **Issue:** #243, #245.

### Items on the orchestrator's candidate list: where each went

| Candidate | Outcome |
|---|---|
| Recruitment deviations keyed by pool | R3 (extended to settlement groups) |
| `move()` keyed by area name | R2 (extended to age) |
| Covariate links as a time-variation kind | Spec text only, no rows: see (C) C1. The data are out of 1a (D2), and R2's and R3's key rules leave room for covariate effects as `<quantity>_covariate` rows with `target` = the covariate name. Add the sentence to §5.5 in #243; no recommendation of its own |
| Retention and discard mortality quantities | R13 |
| Ageing-error option on age-composition likelihood rows | R10, through versions instead of a column |
| `outputs` options column | R8 (typed columns) |
| Table-keyed `init_from()` | (C) C2: an API addition, cheap at any time; still worth a sentence in #242 |
| Spec rule on parameter scales and transforms | R11 |
| **Added:** R1, R4, R5, R6 completion, R7, R9, R12, R14, R15 | |

---

## (C) What not to reserve

| # | Item | Why not now |
|---|---|---|
| C1 | Covariates: a `covariates` data table; covariate link columns in `versions` | Data tables are later contract bumps (D2, #234). DESIGN §5.5 makes covariates columns of the design matrix of the helper, which fit as parameter rows (`<quantity>_covariate`, `target` = covariate name) under R2's and R3's keying rule. Reserve the deviation value `"external"` (the DSEM plug-in) only when stage 5 designs the plug-in: names are additive |
| C2 | Table-keyed `init_from()` (#242 review D1) | API, not format: a data-frame method can be added at stage 1b at no cost. One sentence in #242's docs ("a table-keyed form follows with the new engine") is enough |
| C3 | Benchmarks, forecasts and reference points as a table (gap B2) | Stage 2 designs it with the projection interface (DESIGN §7). A table designed now would be speculative, and with R1 adding it later is a routine migration |
| C4 | Conditional age-at-length, age compositions, tagging, close-kin and effort data | Decided: data tables come later, each with a contract bump (D2, DESIGN §9). R10 holds only their configuration side |
| C5 | Estimated F, effort-conditioned fisheries, effort deviations (MFCL), F-ballpark penalties | DESIGN §5.6: a separate model, longer term, whose parametrisation is open (§11). The F ballpark is an SS3 tuning device; no driver fit uses it, and npo-bsh's bridge removed it |
| C6 | Growth forms the converters approximate: MFCL independent mean lengths of the first ages, SS3 linear growth below A1, Lorenzen M as a form, SS3 fleet-specific catch weight-at-age | New form or parameter names are additive (N), and converters already approximate them (K multipliers, vectors at age). Fleet-specific catch weight conflicts with DESIGN §9 (catch weight derived from the grid); raise it as a §11 question instead |
| C7 | Explicit length-bin edges (spec §5.2), length plus group (spec Q6) | Already planned as a later table or a numerical change. R1 makes the table cheap |
| C8 | Selectivity in fishery terms (spec Q2, DESIGN §11) | New form names (additive); engine slots stay a form |
| C9 | Projection steps beyond `last_year` in `version_map` and `timing` | Stage 2. With R12 fixing `step = 0`, steps above the calendar can be defined then without conflict |
| C10 | `index_creep` in per-year units (spec Q5) | Do not change the unit of the existing name. If wanted, add a new name (e.g. `index_creep_annual`), which is additive. Add that sentence to spec Q5 in #243 |
| C11 | Hermaphroditism, size-transition models, uneven steps | Out of scope (DESIGN §10) |
| C12 | Growth morph assignment and natal homing beyond `partitions` | Already representable (`partitions.morph`, `natal_origin`, `recruitment.group`); stage "not scheduled" in §9.5 |

---

## (D) Conflicts with DESIGN.md and the open branches

| # | Conflict | Where | Proposed resolution |
|---|---|---|---|
| D1 | `move()` keys the destination by its **position** among the areas of `partitions` | merged #244 (PR 282), spec §6.2, against spec §1 ("never by position") and DESIGN §7 (planned partitions without breaking layouts) | R2 |
| D2 | `recruitment()` rewrites the global deviation rows from one pool's map | merged #244, against DESIGN §7 ("spawning pools can be more than one") | R3 (spec rule now; verb change at stage 7) |
| D3 | DESIGN §5.5 lists recruitment distribution as a versioned quantity; spec §7.2 does not have it, and §5.7 makes it a fixed column | spec §5.7, §7.2 | R5, or DESIGN changes |
| D4 | DESIGN §5.6 "the selectivity applied to the initial catch is a chosen version" has no representation | spec §5.6 | R12 (`step = 0`) |
| D5 | Spec §5.12: the `catchability` table unit "changes when the engine stops centring". A planned K change for every stored catchability value | spec §5.12 against invariant 5's spirit ("never silently reinterpreted") | Covered by R1: setup converts stored q when `config_format` is older. Say so in §5.12 (#243). Otherwise define the table unit now as the uncentred q and let the adapter centre it |
| D6 | Spec §5.9's keying rule ("`target` is used only by `initial_f`, the index observation terms and composition dispersion") excludes R2, R3, R10 (via `version_map`), R12 and R15 | spec §5.9 | Restate the rule: `target` names the second named dimension of an element where §5.12 says so (movement: destination area; deviations: pool; observation terms: index; initial catch: fleet) |
| D7 | Spec §5.12 "engine slots 1-6 in stage 1a" and #244's `form()` writing exactly slots 1-6 | merged #244, spec §5.12 | R6 and the form-registry proposal: slot counts from the registry. `form()` changes when the registry lands (#243 or the start of 1b) |
| D8 | DESIGN §7 interfaces ("vulnerable biomass by fishery and index at the observation time") cannot be written as `outputs` rows | spec §5.11 | R8 |
| D9 | `parameters.group` within a version has no stated meaning, while `by_partitions()` creates per-group versions | spec §5.9, §6.2 | R7 |
| D10 | `init_from()` takes a list keyed by 0.2.0 engine names (`log_B0`, `par_sel`), a public API tied to the 0.2.0 layout | `242-legacy-preset` §6.1 | C2: a doc sentence now, a table-keyed method at 1b |
| D11 | D2 / DESIGN §8.2 say conditional age-at-length is "not reserved in v7"; R10 reserves only configuration names, not data | DESIGN §8.2, §9 | No conflict if R10 is worded as configuration-only; mention it in the R10 spec text |

No conflict was found with DESIGN §2 (layering: every reservation is a table
row or column that a direct edit can write) or §6 (no reservation changes a
number on the 0.2.0 engine; the legacy preset and golden tests are
unaffected).

---

## Appendix E. Follow-up issue draft (for the orchestrator to place)

Title: "Stage 1a format reservations in merged code (config format version,
`move()` keys, `version_map$month`, `outputs` and `likelihood` columns)"

Context: the reservation review
(`orchestration/opal-milestone-1/prototypes/reservations/report.md` in
opal-sandbox), items R1, R2, R4, R8 and R14, as accepted by the project lead.
#239-#241 and #244 have merged, so these schema and verb changes need their own
PR, ahead of #243, which adds the matching spec text and stage checks.

Scope (only the accepted items):
* R1: `config_format` setting (int, global, 1), written by `opal_config()` and,
  if #242 has merged, `opal_from_legacy()`; read-only in `setting()`;
  `.opal_check_config()` accepts it.
* R2: `move()` writes `target` = destination area name and `index` = age class
  (1); tests that reordering `partitions` changes nothing.
* R4: `version_map$month` (int, NA), written NA by every writer;
  `.opal_version_lookup()` ignores NA.
* R8: `outputs$target`, `age_lower`, `age_upper` (NA).
* R14: `likelihood$n_min`, `tail_compression` (NA).

Acceptance criteria:
* Default configurations are unchanged apart from the new NA columns and the
  setting.
* The verbs-versus-direct-edit `identical()` tests pass.
* The adapter output is identical for the four bundled models.
* `config_structure` names the new columns.

Design note: §6 invariant 4 (the legacy preset is unchanged); §7 (any number of
areas; return shapes and layouts are a public interface); spec §1 (references by
name).

Labels: `stage: 1a`.
