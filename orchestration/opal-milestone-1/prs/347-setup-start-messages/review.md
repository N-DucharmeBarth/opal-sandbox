# #347 pre-PR review (reviewer prompt v2)

Branch `347-setup-start-messages` (fork) at 5ab39f62, base upstream `dev` b69f483b; updated for
5cc4bbed (one docs-only commit on top: the #352 `add_to_comp` text, section "Update for 5cc4bbed").
Reviewer session, 2026-12-19. R 4.6.2 (`/opt/renv46`), the head and `dev` installed side by side
(`/opt/opal-pr-lib`, `/opt/opal-dev-lib`); real cases from
`orchestration/opal-milestone-1/handover-review/scripts/` (handover-review branch) run against both.
Findings were written before the worker's notes and pr-draft were read (pass 2 below).

Counts at 5ab39f62: **4 blocking, 4 should-fix, 6 nits**, 4 design questions. At 5cc4bbed:
**3 blocking** (B4 resolved), 4 should-fix, 8 nits (N7, N8 added). All findings are new (no
earlier review of this PR).

## Blocking

### B1. `opal_diagnose()` still stops with the fit's error on a non-finite start (decision 5)
`R/opal-validation.R:48-52` (unchanged): `opal_diagnose()` builds its runtime with
`opal_rtmb(x, fresh = TRUE)`, which runs `.opal_runtime_start_check()` and stops. Decision 5
asks for the diagnosis to be reported; the issue says "`opal_diagnose()`, and the error of
`opal_fit()`, evaluate the report at the start and name ...". The new test encodes the stop
(`test-setup-start-messages.R:25-33` loops `opal_diagnose` and expects the error class).
Quarterly albacore (`HR_ALB_DT=0.25`, script 11 up to `opal_setup()`):
```r
x <- opal_obj(suppressMessages(opal_setup(cfg)))
tryCatch(opal_diagnose(x), error = function(e) class(e))
#> "opal_start_not_finite" "opal_condition" "error" "condition"
```
**Verified.** Fix: in `opal_diagnose()`, build the runtime without the start check
(`.opal_obj_make_runtime(x, check = FALSE)` or a `fresh` runtime with the check caught) when
the start is not finite, and return the usual list with `passes = FALSE`, the failing checks
and the diagnosis lines (e.g. `metrics$start` or `warnings`); keep the error for `opal_fit()`
and `opal_report()`. Update the test and the `start_not_finite` catalogue row (it lists
`opal_diagnose()` as raising it).

### B2. The diagnosis is empty under the Dirichlet-multinomial (the default preset)
`R/opal-object.R:624` (`.opal_start_diagnosis()`): the report is evaluated with
`tryCatch(..., error = function(e) NULL)`, and under the Dirichlet-multinomial the report
itself errors once the predictions are NaN, so every line (terms, harvest rate and B0) is
dropped. `opal_config()`'s default composition distribution is the Dirichlet-multinomial, so
most configurations built from scratch get the old one-line error.
```r
bio <- biology(natural_mortality = 0.6, growth = c(L1 = 22, L2 = 144, k = 0.5, A1 = 0.25, A2 = 7),
               growth_cv = 0.1, maturity = c(length_50 = 75, length_95 = 100),
               length_weight = c(a = 2.459e-05, b = 2.9667), steepness = 0.8)
cfg <- opal_config(io_yft_obs, dt = 0.25, catch_method = "harvest_rate", biology = bio)
b0 <- cfg$parameters$init[cfg$parameters$parameter == "B0"]
x <- opal_obj(opal_setup(parameter_values(cfg, "B0", init = b0 / 20)))
obj <- opal:::.opal_obj_make_runtime(x, check = FALSE)
obj$fn(obj$par); obj$report(obj$par)
#> NaN
#> Error: All elements of alpha must be positive.
opal:::.opal_start_diagnosis(obj, x)
#> ""
opal_fit(x)
#> Error: Initial objective or gradient is not finite.
```
(the same with `b0 / 1000`). **Verified.** Fix: do not depend on the full report. Options:
evaluate the report on a copy of the data with the composition likelihoods switched off
(`lf_switch`/`wf_switch` to the multinomial, or the compositions dropped) when the first
report errors; or compute the harvest-rate line from `do_dynamics()` alone; and take the B0
start from the parameters (`exp(par[["log_B0"]])`) rather than the report, so the B0 line
survives. Add a Dirichlet-multinomial case to the test (io_yft, as above).

### B3. Sexed compositions now get hundreds of "combine them" errors instead of the stage message
`R/opal-setup.R:93` and `:702-724`: `.opal_setup_check_composition_samples` runs in the
counts phase, before the stage checks, and keys samples by fleet, type and step only, so the
male and female samples of a step are "2 samples". On `dev` such a configuration stops with
the one-line `opal_stage_sex` message (kept for stage 11a); on the head it stops with one
bullet per fleet and step telling the user to sum the counts (that is, to pool the sexes),
which also hides the stage message. DESIGN §7: layouts a partition would break.
```r
comp <- io_yft_obs$compositions; m <- comp; f <- comp; m$sex <- "male"; f$sex <- "female"
obs2 <- opal_data(catch = io_yft_obs$catch, indices = io_yft_obs$indices, compositions = rbind(m, f))
cfg <- opal_config(obs2, dt = 0.25, catch_method = "harvest_rate", biology = bio)  # bio as in B2
opal_setup(cfg)
# dev:  opal_stage_sex: "Compositions by sex is not available on this engine until stage 11a (partitions); ..."
# head: opal_setup_composition_samples: "opal_setup() found 1241 problems (counts checks):
#       * Fleet 'fishing_bb_1' has 2 length composition samples in step 125 (year 1983: no month, no month).
#         ... combine them into one row (for example, sum the counts by bin ...) ..."
```
**Verified.** Fix: include `sex` (and `group` if compositions gain one) in the key, i.e. count
samples per fleet, type, sex and step; or skip the check when the stage checks will reject the
configuration (run it after them). Add the sexed case to the test.

### B4. The #352 documentation is not in the branch, though the pr-draft says it is (resolved at 5cc4bbed)
The pr-draft's "Documentation" section says the PR documents `lf_addtocomp`/`wf_addtocomp`
(roxygen of `get_length_like()` and `get_weight_like()`, CONFIG-SPEC `add_to_comp`). At
5ab39f62 neither file changed:
```sh
git diff --stat upstream/dev...5ab39f62 -- R/likelihoods.R man/get_length_like.Rd man/get_weight_like.Rd
#> (empty)
grep -n "add_to_comp" dev/CONFIG-SPEC.md | head -1
#> 996:| `add_to_comp` | dbl | | yes | `1e-8` | Robustifying constant added to proportions |
```
`R/likelihoods.R:129` still says "added to predicted proportions". **Verified.** Fix: add the
roxygen text and the CONFIG-SPEC row/note (constant added to the predicted catch at length in
the model's number units before normalising; the floor therefore scales with the units; fix in
stage 1b, #352), `devtools::document()`, or remove the claim from the pr-draft.

## Should-fix

### S1. "The first catch above the vulnerable biomass" looks at one fleet at a time and names the wrong step
`R/opal-object.R:641-655`: a step is flagged only when a single fleet's rate
(`hrate_ysfa[y, s, f, ]`) exceeds 1. The engine fails when the fleets' rates together exceed 1
(`posfun(1 - sum(F_f))`, `R/dynamics.R:278`). In the real quarterly albacore case the message
names step 57 / fleet `LL_DWFN_1d`, but the catch first exceeds the biomass in step 56, where
no single fleet is above 1:
```r
obj <- opal:::.opal_obj_make_runtime(x, check = FALSE); r <- obj$report(obj$par)
Fsum <- apply(r$hrate_ysfa, 1:2, function(m) sum(apply(m, 1, max)))
which(Fsum > 1, arr.ind = TRUE)[1, ]          #> 56 1   (sum of fleet rates 1.596)
max(r$hrate_ysfa[56, 1, , ])                  #> 0.7444868
# message: "The first catch above the vulnerable biomass is that of fleet 'LL_DWFN_1d' in step 57 (year 1968)."
# first step with a negative number at age: 57 (the consequence of step 56)
```
**Verified.** Fix: test the step's total, `max over ages of colSums(hrate_ysfa[y, s, , ])` or
`sum_f max_a`, which is what the engine's `sum(F_f)` is, and name the fleets with the largest
shares in that step ("fleets 'A' (0.74) and 'B' (0.6) together remove 1.6 times ..."). The
pr-draft's and NEWS's wording ("the first fleet and step whose catch exceeds") needs the same
change. Add a two-fleet test (each below 1, together above).

### S2. The diagnosis's year label is `first_year + (step - 1) * dt`, not the calendar's
`R/opal-object.R:648-649`. For `dt < 1` most steps print a fractional year, and the label
ignores `year_start_month`. Albacore's calendar (`year_start_month = 10`, `dt = 0.25`):
```r
cfg$calendar[cfg$calendar$step %in% 56:58, c("step", "year", "step_in_year")]
#>  56 1967 4 / 57 1968 1 / 58 1968 2
1954 + (56 - 1) * 0.25   #> 1967.75  (what the message would print for step 56, the correct step of S1)
```
**Verified** (the formula and the calendar; the albacore message names step 57, where it
happens to be whole). Fix: record the calendar's `year` and `step_in_year` per step in
`.opal_plot_tables()`/`b0_origin`'s record (or compute them from `first_year`, `dt` and
`year_start_month` as `.opal_plot_meta()` does) and print "step 56 (1967, step 4 of 4)".

### S3. `years =` / `step_in_year =` silently select the wrong rows when deviations are not per step
`R/opal-verbs.R:254-256` and `:262-311`: `recruitment_deviation` is always treated as indexed
by model step, but `recruitment(deviations = "per_year")` writes one row per model year
(index 1..n_year) and `"per_event"` one per step and settlement event. The verbs run before
`opal_setup()` (which refuses those maps until stage 7), so the rows are edited wrongly with no
message:
```r
dat <- opal_data(catch = data.frame(fleet = "longline", year = 2001:2003, value = c(120, 135, 110), units = "t"))
cfg <- recruitment(opal_config(dat, dt = 0.25, catch_method = "harvest_rate"), deviations = "per_year")
p <- parameter_values(cfg, "recruitment_deviation", years = 2001, init = 0.5)$parameters
p[p$parameter == "recruitment_deviation", c("index", "init")]
#>  1 0.5 / 2 0.5 / 3 0.5        # all three years' deviations changed
parameter_values(cfg, "recruitment_deviation", years = 2003, init = 0.5)
#> Error: no rows of parameter 'recruitment_deviation' match years 2003.
```
**Verified.** Fix: map through the pool's `cfg$recruitment$deviations` (per_year: the model
years' positions; per_event: step x event), or refuse `years`/`step_in_year` with a
`verb_value` naming the deviation map unless it is `"per_step"`. Test per_year.

### S4. The composition-samples message labels the step with the wrong year and shows no season
`R/opal-setup.R:715-720`: `year` is the calendar year of the first sample in the group, not
the step's model year, and only `month` is shown, so samples told apart by `season` print
"no month, no month". Real case (`HR_ALB_LF=quarterly`, `year_start_month = 10`): step 13 is
model year 1966 (`cfg$calendar`), and its samples are Nov 1965 and Feb/May/Aug 1966:
```text
* Fleet 'LL_DWFN_1c' has 4 length composition samples in step 13 (year 1965: month 11, month 2, month 5, month 8).
```
and io_yft at `dt = 1` (seasons, no month):
```text
* Fleet 'fishing_bb_1' has 3 length composition samples in step 32 (year 1983: no month, no month, no month).
```
**Verified.** Fix: label the step from `cfg$calendar` (its `year`, and `step_in_year` when
`dt < 1`) and each sample with `.opal_comp_time()` (year, month, season, sex), e.g.
"step 13 (model year 1966): 1965 month 11, 1966 months 2, 5, 8".

## Nits

* **N1. Error floods.** The albacore case prints 216 bullets and the sexed io_yft case 1241
  (`R/opal-setup.R:713`). Group per fleet and type ("Fleet 'X' has several length samples in
  each of 54 steps (12, 13, 14, ... 70)"), as other setup checks enumerate. Verified (counts
  above).
* **N2.** With `slot =`, `step_in_year = 1` alone errors "`years` must be NULL with `slot`"
  (`R/opal-verbs.R:1117`, `:1203`); name the argument given. Verified:
  `parameter_values(cfg, "selectivity", slot = "peak", step_in_year = 1)` on the swordfish
  configuration.
* **N3. B0 origin wording** (`R/opal-object.R:663-668`): a legacy import's B0 has origin
  `"preset"`, printed as `(origin "preset")` (verified: opakapaka import with B0 / 50); `priors()`
  also sets `origin = "user"` (`R/opal-verbs.R:1154`), so a data-derived `init` with a user
  prior prints "(set by you)" (verified: io_yft B0 origin `data` becomes `user` after
  `priors(cfg, "B0", prior = "none")`); and `"default"` is described as "data-derived". Map
  `preset` to "(from the 0.2.0 parameters)" and say "(origin: opal's default / derived from the
  data)" separately.
* **N4.** `.opal_estimates_width_guard()` (`R/opal-estimates.R:173`) has no caller in `R/`
  now, only tests; remove it with its tests or mark it as kept for a later use.
* **N5.** The Dirichlet-multinomial integerisation message (`R/composition-schemes.R:327`) is
  still a plain, unclassed `message()` outside the catalogue (pre-existing); since the PR
  touches it, give it an id (`setup_dm_integerization`) and a catalogue row.
* **N6.** `years = c(2021, 2020), init = c(0.2, 0.1)` gives 2020 the 0.2 and 2021 the 0.1
  (values in table order, as with `index`). Verified on swordfish. Documented as "table
  order" for `index`, but with years it reads as a pairing; either pair values with `years`
  or say "in table order" in the `years` doc.

## Update for 5cc4bbed (docs-only commit, #352)

`git diff 5ab39f62 5cc4bbed`: roxygen of `lf_addtocomp` (`get_length_like()`) and
`wf_addtocomp` (`get_weight_like()`), their `.Rd` files and CONFIG-SPEC's `add_to_comp` row; no
code line changed, so the findings above stand as they are. B4 is resolved.

Against the code: `R/likelihoods.R:213` (`pred <- pred + lf_addtocomp; pred <- pred / sum(pred)`)
acts on `pred_yl = catch_ya %*% t(pla)` (`:189`), the predicted catch at length in the
model's number unit, after the tail pooling; the weight side (`:358`) on `pred_yw =
catch_ya %*% t(rebin_pla)` (`:345`), also numbers per weight bin. The new roxygen says this
correctly ("added to the predicted catch in number units (not to proportions) before the
prediction is normalised"). Two nits:

* **N7. The CONFIG-SPEC row tells half of it.** The same `add_to_comp` value is also added to
  the **observed** proportions when the compositions are prepared
  (`R/composition-schemes.R:272`, `p <- p + add; p / sum(p) * n[i]`, and `:318` for
  `obs_prop`), where it is unit-free. The row now reads as if the constant acts only on the
  prediction. Add: "and to the observed proportions (unit-free) when the compositions are
  prepared". (`prep_lf_data()`'s own `lf_addtocomp` doc already describes the observed side,
  `R/prep-lf.R:77`.)
* **N8. "catch units" should be "number units".** Roxygen and the row say the effect depends
  on "the catch units"; it depends on the model's count unit (`count_units`: individuals in
  0.2.0/legacy models, thousands from `opal_setup()`), whatever the catch's unit (a fleet
  with catch in tonnes still has its catch at length in thousands of fish). Say "the model's
  number unit (`count_units`)".

## Design questions (non-blocking; DESIGN §2, 6, 7, 8)

* **Which parameters are step-indexed** is a name regex (`_deviation$` minus
  `initial_deviation`, plus `recruitment_bias_adjustment`; `R/opal-verbs.R:254`). The
  parameter definitions (`R/config-parameters.R`) are the place for an `index_kind`
  (step / age / year / bin) that the verbs, setup and `init_from()` could share (§6 one source
  of truth); S3 is one consequence.
* **The harvest-rate line assumes one area and one season per step** (`length(dim(hrate)) ==
  4L`, fleets indexed by the engine's order). With partitions or areas the line silently
  disappears; fine for 1a, worth a note for 1b's report layout (§7).
* **Decision 4, "never for legacy fits":** `opal_setup()` of the `opal_baseline` legacy import
  still issues `setup_selectivity_outside_grid` and `setup_selectivity_implausible_width` for
  `fleet_11` (same on `dev`). If "legacy fits" includes `opal_from_legacy()` imports, setup
  should skip value messages for preset `"legacy"`; if it means only 0.2.0 objects through
  `opal_estimates()`, nothing to do. Orchestrator's call.
* **The composition-samples advice** ("combine them ... this changes the weighting, or keep
  one") does not present summing as neutral (decision 3 met). It could also offer the other
  model-side answer: a finer `dt` so that each sample has its own step (what the albacore data
  imply).

## Entry-path table

| Change | Path | Tested | Result |
| --- | --- | --- | --- |
| Start diagnosis | `opal_config()` + verbs, multinomial (albacore quarterly) | yes | works, but S1, S2 |
| | `opal_config()` + verbs, Dirichlet-multinomial default (io_yft) | yes | empty diagnosis (B2) |
| | `opal_from_legacy()` (opakapaka, B0 / 50) | yes | works; origin "preset" (N3) |
| | `opal_obj()` of a 0.2.0 data list (no configuration) | code | no `b0_origin`: origin omitted, fleets by number; fine |
| | `opal_read()` of a stored object made on `dev` | code | `configuration$setup$b0_origin` absent: origin omitted; not in identity, so no hash change |
| | `opal_diagnose()` | yes | stops (B1) |
| | random effects | code + existing test | unchanged (decision 6 met) |
| Composition samples | `opal_config()` + `opal_data()` (albacore `HR_ALB_LF=quarterly`) | yes | clean classed error, labels wrong (S4), flood (N1) |
| | sexed compositions | yes | pre-empts `opal_stage_sex` (B3) |
| | `use = FALSE` on every composition fleet | yes | still refused; `dev` also fails (engine), so not a regression |
| | `opal_from_legacy()` | code | legacy data are one sample per step already (`legacy_sample_collision`); not reached |
| `setup_composition_n` | `opal_from_legacy("opal_baseline")` (var_adjust 400-40000) | yes | message gone, correct (engine: `n <- pmin(n, cap) / adjust`, `R/composition-schemes.R:256-257`) |
| DM integerisation message | albacore multinomial (`dev` printed it) | yes | gone on the head; still printed for DM (test) |
| Width message | `opal_setup()` of the bundled imports | yes | unchanged (opal_baseline only, as on dev) |
| | `opal_estimates()` / plots | test | no longer issued |
| `years` / `step_in_year` | swordfish `years = 2021` vs `index = 47` | yes | identical tables; `index = 2021` still `verb_no_rows` |
| | `per_year` / `per_event` deviations | yes | wrong rows (S3) |
| | `priors()` | yes | works |
| | `init_from()`, `opal_from_fit()` | code | do not use the verbs' keys; not affected |
| Seasons refusal | `opal_from_legacy()` with `n_season = 2` | test | message says out of scope (decision 7 met) |

## Caller sweep

| Changed item | Reader / writer | Verdict |
| --- | --- | --- |
| `.opal_runtime_start_check(object, x)` | `R/opal-object.R:516` (only caller); mocks in `test-random-effect-validation.R`, `test-runtime-cache.R` | updated to `...`; fine |
| "Initial objective or gradient is not finite." text | `R/` no handler matches it; `test-random-effect-validation.R:251` | first line kept; fine |
| `opal_start_not_finite` class | `opal_fit`, `opal_report`, `opal_diagnose`, `opal_build`, `opal_rtmb` (all via `.opal_obj_make_runtime`); multistart/jitter/profile catch errors generically | fine except B1 |
| `x$configuration$setup$b0_origin` | `.opal_plot_tables()` consumers (`R/plot-meta.R`); identity excludes `configuration$setup` | fine |
| `.opal_setup_check_composition_samples` | `opal_setup()` counts phase; catalogue test | B3, S4, N1 |
| `.opal_comp_sample()` | `opal_data`, setup checks, `setup_composition_n` | unchanged |
| `setup_composition_n` | `test-opal-setup.R:328` (now resets var_adjust), new test | fine |
| integerisation `message()` | `prep_lf_data()`, `prep_wf_data()` (switch already an integer via `.opal_composition_switch`) | fine; N5 |
| `.opal_estimates_width_guard()` | no `R/` caller now; `test-selectivity-units.R:245, 331, 346` | N4 |
| `.opal_parameter_match(..., years, step_in_year)` | `priors()`, `parameter_values()`; slot path refuses them | S3, N2 |
| `opal_from_legacy()` refusal text | `test-setup-start-messages.R`, catalogue row | fine |
| `add_to_comp` docs | `R/likelihoods.R:129, 279`, CONFIG-SPEC 996 | not changed (B4) |

## Checked and clean

* No objective or engine change: `R/model.R`, `R/dynamics.R`, `R/likelihoods.R` untouched; the
  `opal_setup()` 0.2.0-objective tests pass (decision 1; simulation and OSA untouched,
  decision 9).
* `step_in_year` naming and `index` = model step (decision 2); errors name the valid range
  (verified: years 2022, step_in_year 2 at `dt = 1`, `index` with `years`, non-step parameter,
  non-whole and empty values).
* Swordfish: `parameter_values(cfg, "recruitment_deviation", years = 2021, estimate = FALSE)`
  is `identical()` to `index = 47`.
* `setup_composition_n` matches the engine's effective n (cap, then divide).
* Random-effects start message unchanged (decision 6).
* Performance (decision 8), alternating runs, this container:

  | | `dev` | head |
  | --- | --- | --- |
  | io_yft `opal_setup()` median of 7 | 5.13 s | 5.02 s |
  | io_yft `opal_obj()` + start check, median of 5 | 9.63 s | 9.59 s |
  | opakapaka `opal_setup()` median of 40 (two rounds) | 0.162 / 0.160 s | 0.164 / 0.161 s |
  | opakapaka `opal_obj()` + start, median of 20 | 0.351 / 0.354 s | 0.352 / 0.351 s |

  The new composition check costs 1-2 ms on opakapaka. No cost on the success path.
* Contributor run: `devtools::test()` of the six touched files from a plain environment
  (`env -i`, no `NOT_CRAN`/`OPAL_*`): 1047 expectations, 0 failures; 2 skips, both pre-existing
  (`test-opal-setup.R:38` wcpo_bet without `len_lower`, `:1261` extended tests).
  The new file has `skip_on_cran()` on four blocks, which `devtools::test()` runs.

## Pass 2: tests and the worker's claims

* Would an existing test have caught the findings? B1: no (the test asserts the stop). B2: no
  (only opakapaka, multinomial). B3: no (no sexed case). B4: no test (docs). S1, S2: no (B0 = 1
  fails in step 1, one fleet, whole year). S3: no (io_yft per_step only). S4: no (month-dated
  samples in a calendar-year model).
* Mutation checks (head, `test-setup-start-messages.R`): removing the diagnosis call: 10
  failures; dropping the composition-samples check: 1 error; dropping the `var_adjust`
  division: 2 failures; dropping the `n_cap` step: 1; the integerisation condition: 1; the
  `years` filter: 3; the `step_in_year` filter: 1; the legacy refusal text: 1 error. All main
  fixes are caught.
* No leaks seen (the new file builds its configurations locally; mocks are `local_`). One
  weakened assertion: `test-random-effect-validation.R:251` now accepts any text after the first
  line; it adds a `expect_no_match` for the random-effects text, which is adequate.
  `test-selectivity-units.R` deletes the FG1 test of the estimates width guard (shared elements,
  the fit's own fixed slots); consistent with decision 4, but the guard's code stays (N4).
* Claims: "Documents #352 ..." (pr-draft) is false at 5ab39f62 (B4), true at 5cc4bbed. "if the report itself
  cannot be evaluated, the old message stands" is true, and is the default-preset case (B2).
  "the first fleet and step whose catch exceeds" (pr-draft, NEWS) is inaccurate (S1). Notes'
  `opal_diagnose()` stop is acknowledged by the worker and contradicts decision 5 (B1). Timing
  claim (noise) agrees with my measurements. Full-suite and `R CMD check` claims not re-run
  here (touched files only).

## Fix check: tmp-347-review-fixes at 713d1d7d (on 5cc4bbed)

Verdict: **ready**. Every blocking and should-fix finding is fixed and has a test that fails
when the fix is reverted. Nothing remains open except nits (N7, N8 not done; see below).

Two commits: aaba78e (the fixes) and 713d1d7 (the start diagnosis derives the calendar from the
stored settings, so nothing new is stored for the plots). Head installed in `/opt/opal-fix-lib`;
mutation checks in a separate worktree. Each check uses `test-setup-start-messages.R` (failures/errors).

| Finding | Fix | Real or edge case re-run at 713d1d7d | Mutation (revert) |
| --- | --- | --- | --- |
| B1 `opal_diagnose()` stops | catches `opal_start_not_finite`, returns the list with `passes = FALSE`, check `start_finite = FALSE`, `start` lines | albacore quarterly: `passes FALSE`, `start` = the three lines of the error | `stop(object)` instead of the list: 0 failures / 2 errors |
| B2 empty under the Dirichlet-multinomial | report re-evaluated with `lf_switch`/`wf_switch` = 1; B0 from `log_B0`, which needs no report | io_yft default (DM), B0/20: terms line "(the composition likelihoods evaluated as multinomial)", harvest line, B0 line | no retry: 4 failures; B0 only from the report: 1 failure |
| B3 sexed compositions | sex in the key | io_yft by sex: `opal_stage_sex` again, as on `dev` | sex out of the key: 2 failures |
| B4 #352 docs | 5cc4bbed (checked earlier) | — | — |
| S1 one fleet at a time | sum over fleets of each fleet's maximum rate (the engine's `sum(F_f)`); top fleets named | albacore: "step 56 (model year 1967, step 4 of 4): the fleets' harvest rates sum to 1.6 ('LL_DWFN_1b' 0.74, ...)", i.e. the true first step | `max` instead of `sum`: 2 failures |
| S2 fractional year | `.opal_step_label()` from the calendar | as above | label without step-in-year: 2 failures |
| S3 per_year / per_event rows | `verb_value` unless the deviation map is `per_step` (also for `recruitment_bias_adjustment`) | `years = 2001` under `per_year`: error that names the map and says "Use `index`" | check removed: 1 failure |
| S4 labels | step from the calendar, samples by `.opal_comp_time()` | albacore `HR_ALB_LF=quarterly`: "step 12 (model year 1965) has 2: year 1965, month 5; year 1965, month 8"; io_yft `dt = 1`: "year 1983, season 1; ..." | times replaced: 1 failure |
| N1 flood | one problem per fleet and type | albacore 216 → 9 problems; io_yft `dt = 1` 344 → 15 | grouping per step again: **0 failures** (no test; nit) |
| N2 | names the argument given | `step_in_year` with `slot`: "`step_in_year` must be NULL with `slot`" | — |
| N3 | origin wording per origin | "derived from the data by opal's default", "set with parameter_values() or priors()" | — |
| N5 | `setup_dm_integerization` classed, catalogue row | — | class renamed: 1 failure |

Other checks:
* Swordfish: `years = 2021` still `identical()` to `index = 47`.
* A 0.2.0 object with no configuration (`opal_obj(quick$data, p, quick$map)`, `log_B0 = 0`):
  the error and `opal_diagnose()$start` give the three lines with fleet numbers, "step 1" and no
  origin. No error from `.opal_plot_meta()` (it returns NULL there).
* N7 and N8 (my docs nits) **not done**. The CONFIG-SPEC `add_to_comp` row still omits the
  observed-side constant; roxygen still says "catch units" (`R/likelihoods.R:132, 286`). Nits,
  not blocking.
* New nit N9: `.opal_start_findings()` has an unreachable branch
  (`else x$configuration$setup$calendar`; `R/opal-object.R`, the `calendar <-` line): nothing
  stores a calendar now. Remove it.
* Memory gate: `test-plots-configured.R` is unchanged from b69f483b (`git diff --quiet`), and so
  are `test-performance-gates.R` and `helper-benchmark.R`. The assertion `expect_null(s$calendar)`
  ("only raw scalars and short vectors are stored") is the test the stored calendar failed; the
  fix removes the stored calendar, so no test or gate was weakened. The only addition to
  `configuration$setup` is the `b0_origin` string.
* Memory and time against b69f483b (both trees through `pkgload::load_all`, two alternating
  rounds; `peak` = `gc()` maximum after a reset):

  | | b69f483b | 713d1d7d |
  | --- | --- | --- |
  | io_yft `opal_setup()` median of 7 | 5.37 / 5.67 s | 5.27 / 5.81 s |
  | io_yft `opal_obj()` | 0.030 / 0.032 s | 0.029 / 0.033 s |
  | io_yft `opal_obj()` object size (serialized) | 1 904 816 B (1 795 526) | 1 904 992 B (1 795 563) |
  | io_yft peak, `opal_obj()` / `opal_setup()` | 325.3 / 527.8 MB | 325.8 / 527.8 MB |
  | io_yft start (`opal_rtmb(fresh = TRUE)`) median of 3 | 13.0 / 9.4 s | 11.7 / 12.0 s |
  | opakapaka `opal_setup()` median of 30 | 0.176 / 0.160 s | 0.161 / 0.160 s |
  | opakapaka `opal_obj()` | 0.010 / 0.008 s | 0.0085 / 0.009 s |
  | opakapaka object size (serialized) | 121 744 B (79 098) | 121 920 B (79 137) |
  | opakapaka peak, `opal_obj()` / `opal_setup()` | 314.3 / 466.1 MB | 314.8 / 467.1 MB |
  | opakapaka start median of 10 | 0.353 / 0.325 s | 0.355 / 0.379 s |

  The object is 176 bytes larger (`b0_origin`). Times are within this container's noise: the io_yft
  start varies 9.4-13 s on the base alone. CI's gate is the authority.
* Tests: the full suite at 713d1d7d, plain `devtools::test()` (`env -i`, no `NOT_CRAN`/`OPAL_*`):
  13 773 expectations, 0 failures, 0 errors, 21 skips. All skips are pre-existing extended-tier
  or data skips (e.g. `test-plots-configured.R`'s six `skip_unless_extended()`, unchanged from
  b69f483b). No weakened assertion in the test diff since 5cc4bbed: the finite-start
  no-message check is kept (now also on `opal_diagnose()`'s result), and the opakapaka
  expectations were rewritten for the new wording, not dropped.
* Merge: b69f483b is an ancestor of 713d1d7d; `git merge-tree --write-tree b69f483b 713d1d7d`
  is clean. upstream `dev` is still b69f483b.

### Head update: e7bb9934 (docs only, on 713d1d7d)

* `git diff 713d1d7d e7bb9934`: four files (`R/likelihoods.R` roxygen, the two `.Rd` files, the
  CONFIG-SPEC `add_to_comp` row). No code line changed, so the fix check above holds unchanged
  for e7bb9934: tests, mutations, memory, time and real cases.
* N7 done: the row now says the constant is also added to the observed proportions in the data
  preparation (`R/composition-schemes.R`), unit-free.
* N8 done: "the model's number unit (`count_units`: individuals in 0.2.0 models, thousands from
  `opal_setup()`)". The roxygen and the `.Rd` files agree (`\code{count_units}`).
* `git merge-tree --write-tree b69f483b e7bb9934` is clean.
* Verdict unchanged: **ready** at e7bb9934. Still open, both nits: N1's grouping has no test,
  and N9 (the unreachable calendar branch in `.opal_start_findings()`).
