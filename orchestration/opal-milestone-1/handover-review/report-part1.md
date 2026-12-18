# Milestone 1 handover review, part 1: two builds and the design

Reviewer session, 2026-12-18. opal `dev` at `12864ad3` (0.2.3 plus stage 1a,
after #336, #337, #342 and #345). Read first: `dev/DESIGN.md`,
`dev/CONFIG-SPEC.md`, the `quickstart` and `io-yft-new-interface` articles,
the merged code, and the sandbox converters and scripts of `npo-swo` and
`swpo-alb`. The orchestration notes were read only after sections 1 to 4
were written (commit `617f7e7` on this branch); section 5 compares against
them. For the same reason the `devlog/` entries on milestone 1 were not
read first.

## 1. Summary

* Both models build, set up and fit with the stage 1a interface alone, in
  about 100 lines each (comments included) and 3 to 6 seconds per fit. Swordfish B7 lands on the
  sandbox's converted fit: objective 2444.30 against 2442.69, `B0` 0.6%
  lower, spawning biomass within 3.4% in every year.
* Albacore M3 fits only as an annual model with catch at the start of the
  October-September year. The objective matches the sandbox's seasonal fit
  (5783.15 against 5784.82) but `B0` is 29% higher: seasons within a step,
  which opal 0.2.0 runs, cannot be reached from the configuration (finding 2).
* Neither fit passes `opal_check()` (selectivity widths at bounds, as in the
  sandbox fits). Finding that out is harder than it should be: the fit
  reports `par_sel[13]`, not "F8 plateau_fraction" (finding 5).
* The interface is sound for 1b in its table design. The three things I
  would change before the engine builds on it are: the fitted object does not
  hold its configuration (1), setup builds none of the derived tables the
  design says it builds, so nothing but the 0.2.0 adapter has read the tables
  yet (3), and the first age class cannot be age 0 (7).
* Diagnostics-forward: a start that is not finite stops `opal_fit()`,
  `opal_report()` and `opal_diagnose()` with one line and no component (4);
  OSA and composition plots are labelled in engine positions (5); there is no
  table of all estimates in table units (6).
* Simulation and OSA: OSA runs on both builds. Simulation runs only from the
  tape (`opal_rtmb(fit)$simulate()`), returns engine vectors, and a refit needs
  `opal_update(data = )`, the internal level (8).
* Two defects with a small fix: several composition samples of one fleet in
  one step stop setup with an engine message (9), and two setup messages are
  wrong for the model they are issued on (15).
* Performance is not a concern at this scale: `opal_config()` 0.7 s,
  `opal_setup()` 0.9 s (annual albacore, 40,800 composition rows) and 2.3 s
  (276 quarterly steps); a verb call 1 to 5 ms.

## 2. The builds

Scripts are in `scripts/`; `00` and `10` run the sandbox converters once and
keep the observations, the biology at age and the reference estimates;
`01` and `11` build from those with `opal_data()`, `biology()`,
`opal_config()`, the verbs, `opal_setup()` and `opal_fit()` only (no
`opal_from_legacy()`, no adapter call, no converter table writes).
Classes: A written awkwardly, C interface gap, D defect, E design limitation.

### 2.1 North Pacific swordfish, B7 (single sex, one season)

25 fisheries, one survey fleet, 7 index series, 9 fleets with length
compositions, 47 annual steps, 92 estimated parameters.

| Step | What it took | Class |
|---|---|---|
| Ages 0-15 | `min_age` follows `dt` and is read-only, so the first age class is age 1. SS3's ages 0-15 become classes 1-16, `A1`/`A2` are shifted by one by hand, and every age in outputs is a year high | C (finding 7) |
| Index selectivity | An index takes its `fleet`'s selectivity, so S1-S4, S7 are given the fishery they mirror in the `indices` table. No extra fleets. Clean | none |
| Recruitment index S6 (SS3 units 33) | No `"fixed"` selectivity form runs (stage 5). An age-based double normal is pinned to the first age class with four `parameter_values()` calls; setup then messages that the peak is off the grid | E |
| Selectivity blocks (F1 1994-97, F2 2004-09) | `by_blocks()` writes the rows, setup rejects them (stage 5). The data stay split into block fleets, as in SS3 bridge step B2 | E (known stage) |
| 14 mirrored fisheries | `vary(by = by_mirror())` in a loop over 8 source fleets; `target` takes a vector | none |
| SS3's selectivity estimates as starts | One `parameter_values()` call per slot and version (30 calls in a loop): `slot` takes one name and `init` one value per call | A |
| SS3's 3459 cm descending width | Above the default upper bound (2049 cm). The verb accepts it; setup rejects it, naming version and slot. Good message, late | A |
| Priors off (SS3 prior lambda 0) | `weights(cfg, "prior", lambda = 0)`. `summary()` still prints every prior | A |
| Initial F of one fleet | `initial_state(initial_f = )` needs a value for all 25 fisheries with catch (24 zeros) | A |
| Fix the last recruitment deviation; bias ramp | `parameter_values(index = 47)`: rows are addressed by step number, not year | A (finding 10) |
| Initial-age bias adjustment | Default 1. SS3's ramp has to be known and written with `parameter_values("initial_bias_adjustment")`; without it the initial F is 0.23 instead of 0.28 and the first-year biomass 19% above the sandbox fit | A |

Result. Sets up with four messages, all in fishery terms. Fits in 3 s.
`opal_check()` fails: `par_sel[13]` and `par_sel[22]` at lower bounds
(F8 `plateau_fraction`, F3 `descending_width` 1.87 cm), Hessian not positive
definite. The sandbox's O2 has the same problem; its O2b fixes the eight
selectivity parameters that end on a bound or in a flat direction.

| Quantity | This build | Sandbox O2 / O2b |
|---|---|---|
| Objective | 2444.30 | 2442.69 |
| `B0` | 80,258 | 80,714 |
| Spawning biomass 1975, 2021 | 22,311; 24,465 | 21,796; 24,594 |
| Depletion 2021 | 0.3048 | 0.3047 |
| Index, composition terms | -51.76; 4974.23 | -51.82; 4971.63 |

The 1.6 units of objective are in the compositions and come from selectivity
details I did not chase: SS3's `start`/`end` levels (-999, "not used") become
opal's default 1.2e-4, one width is capped at my 2000 cm, and the bounds are
opal's defaults, not SS3's.

Diagnostics. `opal_data_weights()` is the best first view (names, shares,
effective n). `plot_cpue()` uses the index names and calendar years but one
y-scale for all panels, so six of seven series are flat lines next to S7.
OSA runs in 1 s: SDNR 0.61-0.91 for the five long index series, 0.72-1.07
for the compositions; the table and plot label them `CPUE 1`, `LF 20`,
"Model year". One simulated data set refitted (engine route, finding 8):
`B0` +2.6%, depletion +9.5%.

### 2.2 South Pacific albacore, M3 (region 1)

13 fisheries, 2 index fleets, 12 fleets with length compositions,
October-September years 1954-2022, 106 estimated parameters (as the
sandbox's O2).

| Step | What it took | Class |
|---|---|---|
| October model year | `opal_config(year_start_month = 10)` with data in calendar months. One message says 801 rows moved to the next model year. Clean | none |
| Catch in numbers of fish, weights in tonnes | Catch `units = "n"` is converted to thousands with a message. `biology()` has no units: MFCL's weights at age and length-weight `a` are multiplied by 1000 by hand to reach kg | A |
| Four seasons, annual ages (the sandbox's O1/O2) | Not reachable: with `dt = 1` all catch is one pulse at the step start; two pulses are `stage_catch_timing` (stage 6); the adapter writes `n_season = 1` | E (finding 2) |
| Quarterly compositions with `dt = 1` | `opal_data()` and `opal_config()` accept them; `opal_setup()` stops with "Long composition edges must be finite, increasing and contiguous." | D (finding 9) |
| One composition per fleet and model year instead | An annual row (`month = NA`) is rejected with an October year (stage 1b), so the samples are dated January of the model year | A |
| Growth | `biology()` takes growth parameters only. MFCL gives mean length and SD at age, so a curve with K multipliers is fitted by `optim()` first, and the multipliers are written by a direct edit of `parameters` (as the article does) | C (finding 11) |
| Growth SDs | `growth_variability = "sd"` derives SDs from CVs; MFCL's SDs are then set with two `parameter_values()` calls | A |
| Selectivity groups | `form()` on 14 fleets, three `by_mirror()` calls. Clean | none |
| Fix `plateau_fraction` of every double normal | `parameter_values(slot = "plateau_fraction")` without versions stops on the one logistic version; the double-normal versions have to be listed | A |
| Initial population: one deviation for age 1, one shared by ages 2+ | `share` has no verb: a direct edit of `parameters$share` | A/C (finding 12) |
| Recruitment deviations to 2020 | Step numbers from `cfg$calendar`, with an off-by-one to know: the deviation of step s makes the recruits of step s + 1 | A (finding 10) |
| Quarterly steps (`dt = 0.25`) as the alternative | Annual recruitment is `recruitment(deviations = "per_year")`, stage 7. Stand-in: three of four deviations fixed at -5. The default start is then not finite, and nothing says why | E, D (finding 4) |

Result (annual). Sets up with three messages. Fits in 6 s. `opal_check()`
fails: seven selectivity widths at bounds (the sandbox's O2: 16 at bounds,
maximum gradient 1.4).

| Quantity | This build (annual) | Sandbox O2 (four seasons) |
|---|---|---|
| Objective | 5783.15 | 5784.82 |
| `B0` | 486,566 | 378,382 |
| Spawning biomass, first and last year | 915,800; 215,025 | 557,252; 209,550 |
| Depletion, last year | 0.442 | 0.431 |
| Index, composition, recruitment terms | -4.20; 5740.05; 46.69 | 0.29; 5737.12; 47.41 |

Reasons for the gap: the whole year's catch is removed on 1 October, before
any natural mortality, where the sandbox removes a quarter's catch at the
start of each quarter; and the scale of this model is weakly determined (the
sandbox's O1 runs to the upper bound of `log_B0`). A single simulated data
set refitted gives `B0` +6%, depletion -6%.

Result (quarterly). Sets up. From the default start `opal_fit()` stops with
"Initial objective or gradient is not finite." By hand
(`RTMB::MakeADFun()` on `setup$inputs`): the stock collapses at the
data-derived `B0` because only one quarter in four recruits, numbers at age
go negative and the index and composition terms are `NaN`. With the `B0`
start raised 16-fold it fits to an objective of 14,509 with depletion 0.11
and eight parameters at bounds. Not a usable model; not pursued.

Diagnostics. OSA runs. With the multinomial and MFCL's divisors the
effective sample sizes are 1 to 37 per sample, the counts are rounded to
integers for the residuals, and two fleets end with no residual at all
(`LF 13`, `LF 14`: 100 and 2850 values excluded, n = 0).

## 3. Design findings

Ranked by what it costs to change later (highest first). "When": before
#320, early 1b (before the engine builds on it), later, or accept. "CV":
does it change the contract (scientific contract v7 or `config_format`)?

### Table

| # | Problem | Evidence | Smallest change | When | Size | CV |
|---|---|---|---|---|---|---|
| 1 | A fitted or saved object does not hold its configuration. It holds the 0.2.0 lists and nine scalars for plot labels. `opal_estimates(fit, cfg)` and `opal_data_weights(fit, cfg)` need the user to pass the right `cfg`; the match is checked by sizes and forms only. `opal_update(fit, data = )` is accepted on a configured object and silently parts it from its configuration | `names(fit)` has no `opal_config`; `R/plot-meta.R:1-10` ("No table is stored and nothing enters the object's identity"); `R/opal-lifecycle.R:46`; DESIGN §5.7 "A saved model is its configuration tables" | Store the configuration tables in the object at `opal_obj(setup)`, hash them into `identity$target`, default `cfg` from the object, and make `opal_update()` of data, parameters, map or bounds on a configured object an error that names the verbs (keep one documented internal route for simulation) | Early 1b; before #320 if #320 stores fits meant to be kept | M | No (object schema version) |
| 2 | Seasons within a step (0.2.0's `n_season > 1`: annual ages, catch by season) cannot be configured. A model opal 0.2.0 runs today is out of reach until stage 6 | `R/opal-legacy.R:1435` (`data$n_season <- 1`), `:140-143`; `R/opal-setup-stage.R:40-46`; albacore `B0` +29% against the seasonal fit; swordfish phase D and albacore O1/O2 in the sandbox use it | Decide: (a) let the adapter map equal catch pulses at fractions `(s-1)/n` to `n_season` (what CONFIG-SPEC 9.5 already says), or (b) accept and say so in "What stage 1a runs" and in #320's scope | Before #320 (it sets what #320 can replicate) | M for (a), S for (b) | No |
| 3 | `opal_setup()` builds none of the derived tables the design gives it (event schedule, biology versions, selectivity-biology pairs). The only reader of the tables so far is the 0.2.0 adapter, at `f = 0`, one pulse, one version per target. Fractions, `version_map` steps and months, `recruitment` delays and catch splits have been validated as rows, never executed | `names(opal_setup(cfg))`: `config`, `inputs`, `messages`, `engine`; no `event`/`biology_version` code in `R/`; DESIGN §5.7 "Setup", CONFIG-SPEC §2; invariant 3 "mappings are data, testable without AD" | First 1b work item, before engine code: the derived-table builder in plain R (event schedule per step, biology versions, version lookup per event), tested on the bundled models and these two configurations, and a written setup-to-engine interface. Expect it to send a few changes back to the tables | Early 1b | M-L | Possibly (`config_format`) if it finds table changes |
| 4 | A start that is not finite gives one line and no way in. `opal_fit()`, `opal_report()` and `opal_diagnose()` all stop; the random-effects path explains itself, the fixed-effects path does not. The data-derived `B0` start can itself be infeasible | `R/opal-object.R:549-555`; albacore quarterly: numbers at age negative, penalty 6.6e7, index and composition terms `NaN`; invariant 1 (`obj$fn(obj$par)` stays finite) | Let `opal_diagnose()` (and the error of `opal_fit()`) evaluate the report at the start and name the terms that are not finite, the first step and fleet whose catch exceeds the vulnerable biomass, and the `B0` start; in 1b keep numbers positive under infeasible catch (the smooth cap) so the objective stays finite | Before #320 (replication will meet it often); engine part 1b | S-M | No |
| 5 | Fit diagnostics speak engine positions although the object knows the names. Bounds and `opal_check()` report `par_sel[13]`; OSA tables and plots `CPUE 1`, `LF 20`, "Model year"; `plot_composition()` strips are three integers and `fishery = "F1"` matches nothing; `opal_catchability()` returns index and fishery numbers | swordfish and albacore fits; `R/opal-residuals.R:389`; `R/opal-posterior.R:106`; only `R/plots.R` uses `.opal_plot_meta()` | Use the stored names and calendar in the OSA summary and plots, `plot_composition()` and `opal_catchability()`; add the `version:slot` label of `opal_estimates()` to `metrics$at_bounds` and to the warning | Before #320 or with it | S-M | No |
| 6 | No table of all estimates in table units. `opal_estimates()` returns estimated selectivity slots only; `B0`, catchability, initial F, deviations and dispersion are read from `fit$fit$parameters` on the engine scale (`log_init_F_f[6]`, per step) | `R/opal-estimates.R:30-35`; both builds | Extend `opal_estimates()` to every estimated row of `parameters` (table units, delta-method SE, origin, at-bound flag). `init_from()` already has the mapping | Before #320 or with it | S-M | No |
| 7 | The first age class cannot be age 0. `min_age` is `dt` and read-only. Annual SS3 models recruit at age 0 (swordfish here, blue shark in Task 4): ages are labelled a step high, and reference ages and vectors at age are shifted by hand | `R/opal-verbs.R:1177`, `R/config-biology.R:48-49`; swordfish build | `opal_config(min_age = )` (0 or `dt`), used for age labels, `biology()` interpolation and the `A1`/`A2` conversion | Early 1b (it fixes what "age" means in age-indexed rows before configurations are kept) | S-M | `config_format` only if stored ages are re-read |
| 8 | No simulation at the interface level. The tape simulates (the likelihoods use `OBS()`), but the result is engine vectors (`cpue_log_obs`, `lf_obs_flat`), and a refit goes through `opal_update(data = )` with knowledge of three internal composition fields. The helper that does it lives in the tests | `tests/testthat/helper-selftest.R:1-23`; scripts `03` and `12` | `opal_simulate(fit, n, seed)` returning `opal_data` objects with the fit's keys, and a way to rebuild a configuration on new data of the same shape. It needs a data-row to engine-element map, which 1b's "likelihoods indexed by observation event" provides if it is designed for it | Design in early 1b, build with 1b | M | No |
| 9 | Several composition samples of one fleet in one step stop setup with an engine message naming no fleet or step. Monthly or quarterly samples with annual steps are the design's headline case (§5.2) | `R/composition-schemes.R:25-36` (samples grouped by fishery and step); albacore, `HR_ALB_LF=quarterly` in script `11` | A setup check naming the fleet, step and number of samples and saying how to combine them; or pass a sample id as `source` so each stays its own row, if the 0.2.0 likelihood takes two rows of a fishery in a step | Before #320 | S | No |
| 10 | Rows per step are addressed by step number, and a recruitment deviation's step is the spawning step: its recruits appear in the next step. Users think in years. With 276 steps or a recruitment delay this is an off-by-one waiting to happen | `parameter_values(index = 2021)`: "no rows ... match index 2021"; script `11` (`cfg$calendar$year[-1]`) | A `years =` (and `steps =`) argument for step-indexed parameters in `parameter_values()` and `priors()`; state in the specification which step a deviation is indexed by, and decide before stage 7's deviation map whether it should be the step the recruits enter | Verb: before #320. Meaning: early 1b | S; M | Meaning change would bump `config_format` |
| 11 | Growth can only be parametric. Converters and MFCL users have length (and SD) at age; SS3's K multipliers have no verb or `biology()` argument (the article edits the table) | albacore script `11` (an `optim()` before `biology()`); `io-yft-new-interface.qmd` "Growth: SS3's age-specific K" | Reserve a growth form `"vector"` (mean length and SD per age class, fixed) in the form registry now; add `biology(growth_k_multiplier = )`. The 1b biology versions take any length at age | Reserve: early 1b. Run: stage 8 | S + M | Additive name |
| 12 | `share` has no verb, and its future is narrowed to "within one version" from 1b. Tying initial deviations of ages 2+ (albacore) needs it | CONFIG-SPEC 5.9 "`share` and mirrors"; script `11` | `parameter_values(share = )` | Later | S | No |
| 13 | Default priors are centred on the data-derived start and stay there when the user sets `init`. `summary()` then shows, for example, `plateau_fraction` 6e-5 with a prior centred on 0.018. A prior the user never chose, centred on a value the user replaced | swordfish `summary(cfg)`; CONFIG-SPEC 5.9 "Default priors" | When `parameter_values(init = )` changes a row whose prior has origin default and centre equal to the old `init`, move the centre and say so once; or message | Later (with the default-prior review the article promises) | S | No |
| 14 | OSA for the multinomial with small effective n rounds counts to integers and drops whole fleets | albacore: `LF 13`, `LF 14` n = 0; `R/opal-residuals.R` details | State it in the OSA summary (a `reason` per dataset is there; the SDNR plot shows nothing); consider randomised PIT on the unrounded effective counts | Later | S-M | No |
| 15 | Two setup messages are wrong for the model. `setup_composition_n` warns of large input sample sizes and recommends `n_cap`/`var_adjust` when `var_adjust` of 29 to 372 is set. "LF Dirichlet-multinomial integerization skipped 8 observations" is printed for a multinomial model. The selectivity width message is repeated by every `opal_setup()`, `opal_estimates()` and plot call | `R/opal-setup.R:1447-1468`; `R/composition-schemes.R:326`; albacore log | Test the effective n (after `n_cap` and `var_adjust`); issue the integerisation message only for the Dirichlet-multinomial; issue value messages once per setup | Before #320 | S | No |
| 16 | `plot_cpue()` uses one y-scale for all series | swordfish figure: S7 near 7, the others near 0.3 | `scales = "free_y"` when the series are not normalised | Later | S | No |
| 17 | Small verb frictions that make scripts long: one slot per `parameter_values()` call; `initial_state(initial_f = )` needs every fishery; `slot =` across forms stops; `biology()` has no units while observations do | both scripts | Accept a named vector of slots; default missing `initial_f` to 0 with a message; skip versions without the slot when others have it | Later | S | No |

### Notes on the top findings

**1. The object and its configuration.** This is the one place where stage 1a
and DESIGN §5.7 disagree on something 1b depends on. Today a fit made from a
configuration is a 0.2.0 object with labels. Everything that reads it in
fishery terms needs the configuration passed in again, and nothing stops the
two from drifting (I refitted simulated data by replacing `fit$data`, and
the object was accepted). When 1b removes the adapter, the object has to
carry the tables anyway: its report is indexed by observation events that
only the configuration defines. Doing it at the start of 1b also gives
findings 5, 6 and 8 a place to read names from. If #320 is going to store
replication fits for later comparison, storing the configuration with them
now is worth more than the migration later.

**2. Seasons within a step.** The specification's message catalogue (9.5)
words `stage_catch_timing` as "catch fraction other than `(s-1)/n_season`,
or more than one pulse per fleet and step beyond 0.2.0's seasons", which
reads as if 0.2.0's seasons run. The code allows one pulse at the step start
and the import refuses `n_season > 1`. Either is defensible; the cost is
that the two sandbox case studies whose opal fits use seasons (albacore
O1/O2, swordfish phase D) cannot be replicated in #320 except as annual
models, and annual removal at the start of the year moved albacore's scale
by 29%.

**3. The tables have one reader.** This is a risk, not a defect: the table
design reads well and every wrapper is checked against direct edits. But
DESIGN's test of the configuration is that a generic engine can walk it, and
stage 1a never built the walk. The pieces most likely to need a change once
executed: catch `timing` rows in two forms (with and without `year`) and
their resolution rule; `version_map.month`; the `f = 1` boundary events; the
recruitment-deviation index (finding 10); and how an observation row finds
its biology version. Building the derived tables first, in R, on these two
configurations and the bundled ones, tests the contract before any tape is
written, and is the natural basis of "the engine reads like the model".

**4, 5, 6. Diagnosing a model.** The setup messages are good: in both builds
they named fleets, slots and units, and caught my out-of-bounds width and
off-grid peak. After `opal_fit()` the language changes to engine names, and
a failed start has no diagnostics at all. For #320, which is mostly about
getting models to fit and explaining gaps, these three are the daily
friction.

**7. Age 0.** The engine's growth ages are 1..n whatever `min_age` is
(`R/config-biology.R:569-571`), so numerically nothing is lost by shifting.
The cost is in meaning: a blue shark configuration will say age class 1 is
"age 1" for a fish SS3 calls age 0, in every table, plot and comparison.

## 4. Documents out of date or contradicted

`dev/DESIGN.md`

* Status line (2026-12-11) and the two progress notes (to 2026-12-12) stop
  before #242-#248, #336, #337, #342. §4 still says selectivity is chosen by
  integer code.
* §5.7 lists the verbs as `vary(by = blocks()/seasons()/devs()/mirror()/partitions())`;
  the code has `by_blocks()` and so on, and `form()`, `parameter_values()`,
  `setting()`, `biology()` and `init_from()` are not in the list.
* §5.7 "Setup ... rebuilds the derived tables" and "A saved model is its
  configuration tables": neither holds in stage 1a (findings 3 and 1).
* §9 has no row for the Dirichlet-multinomial default, selectivity in
  natural units (#337) or `config_format`.
* §11 still asks "Should selectivity get a fishery-term form (stage 5)?
  Stage 1a keeps selectivity in engine slots"; #337 answered it.

`dev/CONFIG-SPEC.md`

* Header: "Status: draft until merged into `dev`". It is merged. Section
  5.12a opens "Specification addendum for #337 (step (a); implementation is
  step (b), after approval)".
* §2: the setup output "holds derived tables (event schedule, biology
  versions, selectivity-biology pairs)". It holds `config`, `inputs`,
  `messages`, `engine`.
* §5.2: `min_age` "allowed: age of the first class, years". It cannot be
  set.
* §5.10 calls the default Dirichlet-multinomial "0.2.0's linear form:
  concentration theta x the predicted proportions" and reserves
  `"dirichlet_multinomial_saturating"` (SS3 CompError 2) as not scheduled.
  A concentration that does not grow with n, and an effective n of
  n (1 + theta) / (n + theta), is the saturating form
  (`R/likelihoods.R:239`); the article says so and says the linear form is
  the missing one. The reserved name is the wrong way round.
* §9.5: `stage_catch_timing` and `stage_observation_timing` are worded for
  0.2.0's seasons; the code allows only one pulse at `f = 0` (finding 2).
* §5.9, `form()` row of §6.2: "`init` as the engine's 0 ... bounds -10 to 7"
  is superseded by the data-derived starts stated at the end of the same
  cell.
* §6.1 does not list `opal_estimates()`, `opal_data_weights()` or
  `opal_catchability()`, which the articles use and §9.6 has messages for.

## 5. New against known

Compared, after the sections above were committed (`617f7e7`), with
`gap-routing.md`, `cleanup-backlog.md`, `STATUS.md`, the issue drafts, the
`prs/` notes and reviews, and the #248 usability review. "Known" means the
problem is recorded there; "routed" that it has an issue or backlog entry.

| # | Finding | Status | Where it is recorded, and what is new here |
|---|---|---|---|
| 1 | Object does not hold its configuration | Known as an open question, not routed as work | `prs/243-setup/notes.md` Q5 ("a stage 1b / contract question"); #342 added the nine-scalar record; `gap-routing.md` notes that `opal_data_weights()` and `opal_estimates()` take `cfg` again. New: `opal_update(data = )` parts a configured object from its configuration; the case for doing it first in 1b, with the identity hash |
| 2 | Seasons within a step not reachable | Known as a fact, new as a problem | #242's accepted design excludes `n_season > 1` from the import; issue draft 31 names the adapter's `n_season = 1` as the cause of the plot fault. New: issue draft 23 (#320) lists the npo-swo phase D models and swpo-alb among the fits to round-trip through `opal_from_legacy()`, which refuses them; the measured 29% on albacore; the 9.5 wording |
| 3 | Setup builds no derived tables; the tables have one reader | New | Nothing found |
| 4 | No diagnostics at a start that is not finite | New; related items known | `cleanup-backlog.md` has one cause (length of `log_cpue_q`); the engine study found the cause of negative numbers (the `posfun` value is discarded in `do_dynamics()`/`get_harvest_rate()`), routed as a 1a follow-up bug. New: the missing report at the start, and the data-derived `B0` start as a cause |
| 5 | Engine labels after the fit | Partly known | #342 did `plot_cpue()`, `plot_biomass_spawning()` and others; its notes leave `plot_composition()`, `plot_osa_residuals()` and `plot_natural_mortality()` "for stage 1b". New: `par_sel[k]` in the bounds warning and `opal_check()`, the OSA summary table, `opal_catchability()` |
| 6 | No table of all estimates | New | `gap-routing.md` D4 and the #337 follow-up brief make `cfg` optional in `opal_estimates()`; neither extends it beyond selectivity |
| 7 | First age class cannot be age 0 | New | The #237 review (S9) noted the class-to-age conversion when `min_age` is not 1; nothing on configuring an age-0 class |
| 8 | No simulation at the interface level | New; the requirement is known | `STATUS.md` 2026-12-18 records the user's requirement (simulation and OSA for every model). The gap at the interface is not recorded |
| 9 | Several composition samples in one step | Seen, not routed | `prs/246-data-driven-defaults/review.md` met the same message on io_yft with `dt = 1` and treated it as a note on the worker's `dt` |
| 10 | Step numbers, and the step a deviation belongs to | Partly known | Usability review gap C4 (bias-ramp break points in step numbers; "not in scope (stage 1b)" in issue draft 28). New: `years =` for any step-indexed row, and the spawning-step off-by-one |
| 11 | Growth only parametric | Half known | K multipliers through `biology()`: usability review gap C2, routed to stage 1b. New: a growth form given as length and SD at age |
| 12 | `share` has no verb | Known in part | The usability review and `gap-routing.md` D2 discuss what `share` means; no verb is proposed |
| 13 | Default prior stays where the start was | Known in general | Usability review design question 2 (priors centred on data-derived values; depletion 0.301 to 0.288 when re-centred). New: the centre does not follow a user's `init` |
| 14 | OSA drops fleets with small effective n | New | The engine review's "zero-count cells skipped" item is about the likelihood, not the residuals |
| 15 | Two wrong setup messages | New | `setup_composition_n` was designed on the input n (`prs/243-setup/notes.md` Q2) |
| 16 | One y-scale in `plot_cpue()` | New | |
| 17 | Verb frictions | Mostly known | One slot per call: `gap-routing.md` D3 ("1b verbs review"). `initial_f` for every fishery: the #336 fix made a fleet without catch need no row; every fishery with catch still does. `biology()` units: new |
| Doc | Dirichlet-multinomial "linear" label | Known, routed | `cleanup-backlog.md` (user decision 2026-12-17: rename the reservation to the linear form), in the cleanup PR, not yet on `dev` |
| Doc | The other DESIGN and CONFIG-SPEC items of section 4 | Expected at the end-of-wave document update (`gap-routing.md` "DESIGN proposals"); the `min_age`, setup-output and 9.5 items are new |

Initial-age bias adjustment (build table 2.1) is in `cleanup-backlog.md`
(#248 finding: `initial_state(deviations = TRUE)` writes rows that differ
from 0.2.0), undecided.

## 6. What I did not do

* No sex-averaged swordfish variant (B7s) and no four-season swordfish
  model (phase D): the second needs finding 2.
* The 1.6 objective units between the swordfish build and O2 were not
  attributed term by term.
* One simulated data set per model, refitted once: a check that the route
  works, not a self-test.
* No random effects or MCMC (the engine study's scope), no reference points
  or projections (management quantities; `opal_msy()` needs `fleet_weights`
  and was not tried further).
* The orchestration `prototypes/` and `opal-engine-study/` folders were not
  read.
* Scripts write to `/tmp/hr` (`HR_OUT`), not to the repository; the fits
  are not stored.
