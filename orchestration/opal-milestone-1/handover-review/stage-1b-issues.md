Stage-1b issue snapshot, message 1 of 3 (read-only snapshot of N-DucharmeBarth-NOAA/opal, taken 2026-12-20 09:30Z). This message is part 1: open PRs, milestones, open issues by milestone, closed issues since 2026-12-01, and no-milestone issues.

## Open PRs
None. PRs 341, 343, 344, 345 and 346 have all merged since 2026-12-18.

## Milestones (number | title | open | closed | due | state)
1 | Configuration contract and stage 1a | 7 | 38 | 2027-02-26 | open
2 | 0.2.1 maintenance | 0 | 11 | none | open
3 | 0.2.2 maintenance | 0 | 10 | none | closed
4 | Stage 1b: new engine | 24 | 0 | 2027-02-26 | open
5 | 0.2.3 maintenance | 0 | 6 | none | open
(no milestone: 4 open)

## Open issues (number | title | labels | created), grouped by milestone
### Configuration contract and stage 1a (7)
#350 | opal_fit(): retry the final attach from the fitted random effects when the attach from the configured start fails | none | 2026-12-18
#349 | opal_osa(): the residual table's `include` is TRUE for composition bins that have no residual | none | 2026-12-18
#348 | Fit outputs by name and in table units (before or with #320) | none | 2026-12-18
#347 | Setup and start messages that replication will meet (before #320) | none | 2026-12-18
#338 | Follow-ups from the 0.2.3 release review: non-finite catch message, duplicate makeadfun_args abbreviations, recovery advice outside opal_read() | stage: 1a, maintenance | 2026-12-17
#337 | Selectivity parameters by name and in natural units | enhancement, stage: 1a | 2026-12-17
#320 | Replicate the sandbox case studies through the new interface (closes the milestone) | documentation, stage: 1a | 2026-12-16

### Stage 1b: new engine (24)
#340 | Random effects and MCMC on a full-size model: io-yft reference before the engine swap, revisited after | none | 2026-12-17
#316 | opal_setup(): validation hardening (follow-up to #243) | stage: 1b | 2026-12-16
#314 | Newton steps after the fit for models with random effects | enhancement, stage: 1b | 2026-12-15
#312 | Port MSY, OSA residuals, sensitivity, validation and catchability to the new engine | enhancement, stage: 1b | 2026-12-15
#311 | get_*() long outputs on the new engine, and the plots rebuilt on them | enhancement, stage: 1b | 2026-12-15
#310 | Projections on the new engine at 0.2.0's scope | enhancement, stage: 1b | 2026-12-15
#309 | Remove the 0.2.0 engine and adapter; contract v7 and rebuild of v6 fits | enhancement, stage: 1b | 2026-12-15
#308 | opal_from_legacy() imports seasonal models and fixed selectivity at age | enhancement, stage: 1b | 2026-12-15
#307 | Reference harness: equality tests against opal 0.2.1 from a separate library | enhancement, stage: 1b | 2026-12-15
#306 | Stage 1b validation: timing, case studies on the new engine, docs and DESIGN.md | documentation, stage: 1b | 2026-12-15
#305 | Cubic-spline selectivity with any number of knots | enhancement, stage: 1b | 2026-12-15
#304 | Setting for length-at-age tails beyond the model length grid | enhancement, stage: 1b | 2026-12-15
#303 | outputs table sets the reported quantities on the new engine | enhancement, stage: 1b | 2026-12-15
#302 | Uncentred catchability: catchability_unit, config_format 2, migration and start rule | enhancement, stage: 1b | 2026-12-15
#301 | Object workflow on the new engine; adapter off the engine's path | enhancement, stage: 1b | 2026-12-15
#300 | Likelihoods by observation event on the new engine; golden tests under the legacy preset | enhancement, stage: 1b | 2026-12-15
#299 | New engine core: N[age, p] state and the event-walk loop | enhancement, stage: 1b | 2026-12-15
#298 | opal_setup() builds the new engine's inputs: events, versions, biology, observation records | enhancement, stage: 1b | 2026-12-15
#297 | Form registry as the single source for verbs, setup, defaults, docs and the engine | enhancement, stage: 1b | 2026-12-15
#296 | Stage 1b specification: engine inputs, loop, likelihoods and migration (dev/ENGINE-SPEC.md) | documentation, stage: 1b | 2026-12-15
#295 | Decision: the 0.2.0 data list and report for downstream functions in stage 1b | decision, stage: 1b | 2026-12-15
#294 | Decision: stored catchability unit and centring under the legacy preset in stage 1b | decision, stage: 1b | 2026-12-15
#293 | Decision: stage 1b engine inputs, and the 0.2.0 engine until stage 4 | decision, stage: 1b | 2026-12-15
#281 | Phased fits with random effects: estimate them as penalised fixed effects in earlier phases, then as random effects in the last | stage: 1b | 2026-12-13

### No milestone (4)
#352 | `lf_addtocomp` is added in number units, so the composition likelihood depends on the units of catch | none | 2026-12-18
#351 | Stage 1b engine design: a harvest-rate cap that caps (posfun()'s capped value is discarded today) | none | 2026-12-18
#142 | [Request]: Create an SS3 to opal skill | enhancement, status: triage_needed | 2026-10-14
#134 | Adding selectivity time blocks | enhancement | 2026-09-16

## Issues closed since 2026-12-01 (number | title | milestone | closed)
#342 | Plots for configured models: calendar time, seasons and names; three-model comparison in the IO yellowfin article | Configuration contract and stage 1a | 2026-12-18
#336 | Verb gaps and setup defects found by the IO yellowfin interface review | Configuration contract and stage 1a | 2026-12-18
#329 | Report test-suite time per file on pull requests, warn on large increases, and set a test-time budget | Configuration contract and stage 1a | 2026-12-17
#328 | opal_check() and opal_read(): accurate messages on rare failure paths (0.2.2 release review) | 0.2.3 maintenance | 2026-12-17
#322 | Biology check: report invalid observed catch as its own problem, not max_relative_catch_error = Inf | 0.2.3 maintenance | 2026-12-17
#321 | Replace the bundled WCPO bigeye fixture with the SC22 retained model | Configuration contract and stage 1a | 2026-12-17
#319 | Benchmark the R-side pipeline (data, configuration, setup, build), gated on pull requests | Configuration contract and stage 1a | 2026-12-17
#288 | opal_check(): accept convergence at parameter bounds with a warning (as SS3) | 0.2.2 maintenance | 2026-12-15
#285 | Stage 1a format reservations in merged code (config format version, move() keys, version_map month, outputs columns, catchability unit) | Configuration contract and stage 1a | 2026-12-15
#284 | Diagnose a faulty BLAS library beyond the random-effect start check | 0.2.2 maintenance | 2026-12-16
#279 | Random-effect start check runs more often than needed (first fits, jitter centre) and the read-time makeadfun_args error has no way out | 0.2.2 maintenance | 2026-12-15
#277 | Random-effect start check: inner Newton dropout at a zero-deviation start on some CPUs | none | 2026-12-13
#274 | Random-effect start check: inner Newton dropout at a zero-deviation start on some CPUs | 0.2.2 maintenance | 2026-12-14
#270 | The runtime cache (.opal_obj_cache) never evicts RTMB runtimes | 0.2.2 maintenance | 2026-12-15
#267 | opal_build() start check intermittently fails for a random-effect model ("Initial objective or gradient is not finite") | 0.2.1 maintenance | 2026-12-12
#265 | makeadfun_args accepts intern = TRUE (and other MakeADFun options) that opal's fit path does not support | 0.2.1 maintenance | 2026-12-12
#261 | Refit of a fitted random-effect object attaches with the old fit's random effects as inner start | 0.2.1 maintenance | 2026-12-13
#256 | plot() method for opal_data: data availability, catch, indices, compositions, mean size | Configuration contract and stage 1a | 2026-12-11
#255 | Named units in the observation tables (tonnes, kg, lb, numbers, cm, mm, in) | Configuration contract and stage 1a | 2026-12-11
#248 | Vignette: the IO yellowfin model built with opal_data(), opal_config() and the verbs | Configuration contract and stage 1a | 2026-12-17
#247 | IO yellowfin observations as calendar-time long tables | Configuration contract and stage 1a | 2026-12-12
#246 | Default configuration and initial parameter values from the data | Configuration contract and stage 1a | 2026-12-15
#245 | Replace integer option codes with string names | Configuration contract and stage 1a | 2026-12-17
#244 | Configuration verbs as table writers | Configuration contract and stage 1a | 2026-12-14
#243 | opal_setup(): validation and setup messages | Configuration contract and stage 1a | 2026-12-16
#242 | Legacy preset, opal_from_legacy() and the temporary adapter | Configuration contract and stage 1a | 2026-12-15
#241 | Configuration tables: timing, versions, version_map, recruitment and spawning | Configuration contract and stage 1a | 2026-12-12
#240 | Configuration tables: parameters and likelihood | Configuration contract and stage 1a | 2026-12-12
#239 | Calendar and the opal_config() object | Configuration contract and stage 1a | 2026-12-12
#238 | opal_data(): observation tables in calendar time | Configuration contract and stage 1a | 2026-12-11
#237 | Stage 1a specification: tables, signatures, adapter mapping and setup messages (dev/CONFIG-SPEC.md) | Configuration contract and stage 1a | 2026-12-10
#236 | Decision: does the work plan's Baranov deliverable need continuous F before April 2027? | Configuration contract and stage 1a | 2026-12-10
#235 | Decision: calendar defaults (event resolution, multi-month annual catch, season-to-month table) | Configuration contract and stage 1a | 2026-12-10
#234 | Decision: what the v7 model contract reserves (sex, areas, conditional age-at-length, tagging, genetics) | Configuration contract and stage 1a | 2026-12-10
#233 | Decision: partition axis in the population state from stage 1b | Configuration contract and stage 1a | 2026-12-10
#232 | opal_fit() fails on a random-effects model ("obj does not reproduce opt$objective") because the fresh runtime was first evaluated at the start | 0.2.1 maintenance | 2026-12-12
#228 | Update README &amp; vignettes/* to opal v 0.2.0 | none | 2026-12-09
#227 | opakapaka-fit-review article assumes the multistart finds two minima | 0.2.1 maintenance | 2026-12-12
#226 | opal_compare() and opal_phase_records() error on a numeric optimisation elapsed | 0.2.1 maintenance | 2026-12-12
#225 | generate-opaka-quickstart-fit.R deletes the bundled fit before validating the new one | 0.2.1 maintenance | 2026-12-12
#224 | Cessation growth: log_rmax start is Inf/NaN when A2 &lt;= A1 or L2 &lt;= L1 | 0.2.1 maintenance | 2026-12-12
#222 | Cessation growth with SD-linear variability: default SDs not CV-implied | 0.2.1 maintenance | 2026-12-12
#221 | Composition plots drop pooled minbin/maxbin tail boundaries | 0.2.1 maintenance | 2026-12-12
#220 | render-rmarkdown.yaml skips every changed document after a force-push to dev | 0.2.1 maintenance | 2026-12-12
#213 | opal_compare() and opal_phase_records(): compare fitted objects and read phase records | none | 2026-12-08
#209 | Add weekly all-branch development report workflow | none | 2026-12-05
#200 | CI: chol() rejects positive-definite Hessians on some runners (OpenBLAS 0.3.20 Cooperlake kernels) | none | 2026-12-05
#199 | Opakapaka quickstart: a second, lower minimum (objective 1831.669 vs 1832.412) | none | 2026-12-08
#195 | `opal_fit(verbose = )`: optional progress output while fitting | none | 2026-12-05
#194 | Multi-start 2/2: `opal_multistart()` | none | 2026-12-05
#193 | Multi-start 1/2: `opal_fit(start = )` and `opal_jitter()` | none | 2026-12-05
#192 | IO yellowfin minima 2/2: multiple-minima section in the article | none | 2026-12-08
#191 | IO yellowfin minima 1/2: multi-start generator and reproducible fits | none | 2026-12-05
#190 | Jittered starts and multi-start fits: `opal_fit(start = )`, `opal_jitter()`, `opal_multistart()` | none | 2026-12-05
#188 | Phased estimation 4/4: `opal_phases()` helper and vignette example | none | 2026-12-08
#187 | Phased estimation 3/4: random effects in the last phase | none | 2026-12-05
#186 | Phased estimation 2/4: fit fixed-effect models in phases | none | 2026-12-05
#185 | Phased estimation 1/4: store and validate `phases` on `opal_obj` | none | 2026-12-05
#184 | Phased estimation: a `phases` setting alongside `map` | none | 2026-12-07
#183 | Optimisation diagnostics 3/3: gradient vector and KKT-masked max gradient | none | 2026-12-05
#182 | Optimisation diagnostics 2/3: elapsed time per pass and in total | none | 2026-12-05
#181 | Optimisation diagnostics 1/3: `opal_attach_fit(diagnostics = )` | none | 2026-12-05
#180 | Record timing, the gradient vector and a bound-aware gradient for every fit | none | 2026-12-05
#178 | Vignettes: the Opakapaka refine loop fails pkgdown at random (stored fit misses the gradient check) | none | 2026-12-04
#177 | Memory job: committed-baseline peak-RSS gate fails on runner noise (IO yellowfin) | none | 2026-12-04
#174 | Make the Opakapaka fit-count gate robust to rounding-level changes | none | 2026-12-03
#172 | Tape the catch-at-age × PLA products in the composition likelihoods as atomic matrix products | none | 2026-12-03
#171 | IO yellowfin: explore multiple minima with multi-start fits (article section + reproducible generator) | none | 2026-12-08
#169 | `setup-r-env.R` fails on Windows when run without a phase argument | none | 2026-12-03
#167 | Upgrade to R version 4.6.2 | none | 2026-12-02

Messages 2 and 3 carry the first ~25 lines of each open issue body, verbatim, in the order of this list. Message 2 is #352 to #307; message 3 is #306 to #134.

Stage-1b issue snapshot, message 2 of 3 (continues message 1; same snapshot, read-only, from N-DucharmeBarth-NOAA/opal, 2026-12-20). First ~25 lines of each open issue body, verbatim, #352 to #307.

### #352 | `lf_addtocomp` is added in number units, so the composition likelihood depends on the units of catch
Found in #320 (swpo-alb, annual variant), opal dev 12864ad3.

**Decision (2026-12-18):** document the current behaviour now (roxygen and CONFIG-SPEC, in the #347 PR); fix in stage 1b with the likelihood work, where objectives change anyway. Until then, a difference between a legacy import (numbers in individuals) and an `opal_setup()` build (numbers in thousands) in the composition terms of this size has this reason.

## Problem
`lf_addtocomp` (default 1e-8) is documented as "a small constant added to predicted proportions before
normalisation" (`R/likelihoods.R`, the `@param lf_addtocomp` text). The code adds it to the predicted catch
at length, which is in the model's number units, before normalising (`R/likelihoods.R:213`,
`pred &lt;- pred + lf_addtocomp; pred &lt;- pred / sum(pred)`; `pred` comes from `catch_pred_fya %*% t(pla)`).
The floor mass in each bin is therefore `lf_addtocomp / sum(catch at length)`, which changes with the units of
the numbers: a model with numbers in thousands (what `opal_data()`/`opal_setup()` use: "numbers 1000s") has a
floor 1000 times larger, relative to the prediction, than the same model with numbers in individuals (the legacy
converters). Bins far from the data (predicted 1e-14) get 7.6e-11 instead of 7.6e-14, and where fish were
observed in those bins the log likelihood changes.

## Evidence
Same model, same estimates (`opal_from_legacy()` import of a legacy annual albacore fit versus the
verb-built build of the same model with bias adjustments set equal; see
`orchestration/opal-milestone-1/replication/swpo-alb/report.md` section 5, `scripts/03e-composition-floor.R`):

| | `lf_addtocomp` | objective | compositions |
|---|---|---|---|
| legacy (individuals) | 1e-8 | 5785.065 | 5742.980 |
| verb build (thousands) | 1e-8 | 5783.734 | 5741.649 |
| verb build, floor / 1000 | 1e-11 | 5785.065 | 5742.980 |

### #351 | Stage 1b engine design: a harvest-rate cap that caps (posfun()'s capped value is discarded today)
Design item for the stage 1b engine, with a cost target of at most 5% tape. Not a stage 1a change (user decision 2026-12-18). Belongs with the catch-equation choice (milestone 1 issue draft 04, Baranov scope). Found by the engine study for #340 Part A.

## The bug

`do_dynamics()` (`R/dynamics.R:281`) and `get_harvest_rate()` (`R/dynamics.R:397`) call `tmp &lt;- posfun(1 - sum_F, eps)` and use only `tmp$penalty`. The capped value `tmp$new` is discarded. Harvest rates, the predicted catch and the survivors `(1 - hrate)` all use the uncapped rates. When the catch demands more than the stock, harvest rates pass 1, numbers at age go negative, and the objective is NaN instead of a large finite penalty.

## Reproductions (sandbox, opal dev 8ee5dd9; 361e3e9 identical)

| case | objective | largest harvest rate | negative numbers at age |
| --- | --- | --- | --- |
| bundled opakapaka, `log_B0` lowered by 1 | NaN | 3.97 | 360 |
| bundled opakapaka, `log_B0` lowered by 1.5 | NaN | 1.80 | 864 |
| bundled opakapaka, `log_B0` lowered by 3 | NaN | 19.9 | 1373 |
| io-yft at its Laplace optimum, recruitment deviations at 0 | NaN | 6.66 | 701 |

Effect on fitted models today: none. Across 25 bundled and case-study fits the largest harvest rate is 0.42, and no number at age is negative. In stage 1a the visible effect is the attach failure fixed by the attach-retry issue. The cap matters for:
* random-effect inner solves that start far from the modes;
* unbounded MCMC draws (the MCMC issue lists it as a dependency).

## A measured candidate fix (sandbox patch 0001, not proposed for 1a)

`cap_harvest_rate()`, called after `posfun()`. Per age, `h_a = colSums(h_rate_fa)`. The fishery rates are multiplied by `1 - excess / h_a`, where `excess` is a smooth (posfun-style) function of `1 - h_a`, plus a floor. Properties:
* exactly the identity in double precision where `1 - h_a` exceeds about 0.04, so slack fits are bit-identical (25 fits, difference exactly 0);
* the capped total is at most 1 - 6.9e-4 for any demand;
* no branch on parameters, and a finite gradient;

### #350 | opal_fit(): retry the final attach from the fitted random effects when the attach from the configured start fails
Bug fix, milestone 1. Found by the engine study for #340 Part A.

## Problem

After optimising, `opal_fit()` attaches the result with `opal_attach_fit()` (`R/opal-lifecycle.R:432`, `.opal_optimise_attach()`). That builds a new runtime with `.opal_refit_runtime()` (`:131`, `:176`), whose random effects start at their configured values (0), and evaluates the objective at `opt$par`. The independence from the earlier fit is deliberate and tested (#261). But at the optimum of a large random-effect model, a start at 0 can make the inner solve begin where the objective is not finite. When that happens the whole fit is lost at its last step.

Measured on io-yft (Indian Ocean yellowfin, 256 recruitment deviations as random effects, sandbox, opal 361e3e9 and dev 8ee5dd9):

| evaluation at the Laplace optimum | result | time |
| --- | --- | --- |
| inner start at deviations 0 | NaN | 47 s |
| inner start at the fitted conditional modes | 12429.26447272 | 4.5 s |
| `opal_attach_fit(x, list(par = theta*, ...))` | error "`obj` returned a non-finite objective at `opt$par` ... inner optimisation failed" | 188 s |

This is how a 3.8 h random-effect fit of io-yft failed. From deviations of 0, the dynamics at the optimum remove more fish than exist. The harvest-rate cap adds a penalty but does not cap (`R/dynamics.R:281`, `:397`; tracked separately as a stage 1b design item). The result is harvest rates up to 6.66, 701 negative numbers at age, and a NaN objective.

On bundled opakapaka the attach from 0 succeeds and costs 0.6 s. The bundled random-effect examples (`phased-estimation.qmd`, `io-yft-new-interface.qmd`) succeed today.

## Proposal

* An internal `.opal_attach_fit(..., random_start = NULL)`. The public `opal_attach_fit()` calls it with no start, so its behaviour and documentation do not change.
* `.opal_optimise_attach()` first attaches from the configured start, as now. Only if that errors does it retry once, with the optimised runtime's modes (`last.par.best[random]`) as the inner start.
* A successful attach is unchanged. `last_par_best` stays bit-identical and the #261 test holds.
* Starting from the modes every time would be faster. It is not proposed: the attached state would then depend on the fit's path (`last_par_best` differs in the 13th digit), which goes against #261.

### #349 | opal_osa(): the residual table's `include` is TRUE for composition bins that have no residual
Found while replicating the IO yellowfin fits (#320), opal upstream `dev` 12864ad, R 4.6.2.

## What happens

`opal_derived(opal_osa(fit))$residuals` has an `include` column and a `reason` column. For the stored IO yellowfin C2 fit (`io-yft-workflow-fit.rds`, 20 fleets, multinomial length compositions), 18,659 of the 43,446 composition rows have `residual = NA` and `include = TRUE`: 17,545 with `reason = "exhausted counts"` and 1,114 with `reason = "constrained final bin"`. No row has `include = FALSE`. The same holds for the AGE-SF fit (18,965 of 45,224 rows).

`?opal_osa` says that fisheries, zero lambdas, zero sample sizes, exhausted counts and numerical failures "remain in the table with explicit exclusion reasons". A user who filters on `include` to count or plot the residuals gets 18,659 NAs, and has to filter on `is.finite(residual)` or `reason == ""` instead. The `excluded` column of the SDNR summary does count them (for example 126 of 147 for dataset LF 1 of C2), so the two disagree.

## Repro

```r
library(opal)
x &lt;- opal_read("case-studies/io-yft/vignettes/data/io-yft-workflow-fit.rds")   # sandbox repository
r &lt;- opal_derived(opal_osa(x))$residuals
table(include = r$include, finite = is.finite(r$residual), reason = r$reason)
```

## Suggested fix

Either set `include = FALSE` where a bin has no residual (and keep `reason`), or document that `include` is the row-level likelihood inclusion and `reason` the per-bin exclusion; say which column to filter on. Add a test that `include` implies a finite residual, or the documented alternative.

### #348 | Fit outputs by name and in table units (before or with #320)
Part of milestone "Configuration contract and stage 1a". From the milestone 1 handover review, part 1 (findings 5 and 6). The setup messages name fleets, slots and units; after `opal_fit()` the language changes to engine positions. Diagnostics-forward: the fit's diagnostics should speak the configuration's names. Builds on the #337 follow-up (selectivity labels in `summary()` and `opal_compare()`, `opal_estimates()` from the fit's record).

## Changes

1. **Names in diagnostics** (finding 5), for models built from a configuration (engine names stay for legacy objects):
   * bounds and `opal_check()`: `metrics$at_bounds` and its warning carry the `version:slot` label as well as `par_sel[k]`;
   * OSA tables and plots: fleet and index names, and calendar years, instead of `CPUE 1`, `LF 20` and "Model year";
   * `plot_composition()`: strips named by fleet, and `fishery = "F1"` selects by name;
   * `opal_catchability()`: index and fishery names.
2. **All estimates in table units** (finding 6): `opal_estimates()` covers every estimated row of `parameters` (`B0`, catchability, initial F, deviations, dispersion), not only selectivity, with table units, delta-method SE, origin and an at-bound flag. `init_from()` already holds the mapping.

## Acceptance

* Tests that fail on `dev` for each change, on a configured model (io_yft) and a legacy one (unchanged output).
* The fit record stays small (CI memory gate, +10%).
* The user articles that print these outputs are re-rendered.


### #347 | Setup and start messages that replication will meet (before #320)
Part of milestone "Configuration contract and stage 1a". From the milestone 1 handover review, part 1 (findings 4, 9, 10 and 15): building NPO swordfish and SWPO albacore from scratch through the stage 1a interface. These are the frictions that #320 (replication of the case studies) will meet daily, so they come first. All size S.

## Changes

1. **A start that is not finite names its cause** (finding 4). Today `opal_fit()`, `opal_report()` and `opal_diagnose()` stop with one line when the objective at the start is not finite; the fixed-effects path gives no component. `opal_diagnose()`, and the error of `opal_fit()`, evaluate the report at the start and name:
   * the likelihood and penalty terms that are not finite;
   * the first step and fleet whose catch exceeds the vulnerable biomass;
   * the `B0` start and where it came from (data-derived default or user).
   Nothing changes in the engine (keeping numbers positive under infeasible catch is 1b work).
2. **Several composition samples of one fleet in one step** (finding 9) stop `opal_setup()` with an engine message that names no fleet or step. Add a setup check that names the fleet, the step, the number of samples and how to combine them (classed, in the message catalogue).
3. **Two setup messages are wrong for the model** (finding 15):
   * `setup_composition_n` warns about large input sample sizes and recommends `n_cap`/`var_adjust` even when `var_adjust` is set: test the effective n after `n_cap` and `var_adjust`;
   * the Dirichlet-multinomial integerisation message is printed for multinomial models: issue it only for the Dirichlet-multinomial;
   * value messages (e.g. the selectivity width message) are repeated by every `opal_setup()`, `opal_estimates()` and plot call: issue them once per setup.
4. **Step-indexed rows by year** (finding 10, verb part only): `parameter_values()` and `priors()` take `years =` (and `steps =`) for step-indexed parameters, so `parameter_values(..., years = 2021)` works where today `index = 2021` matches nothing. CONFIG-SPEC states which step a recruitment deviation is indexed by. (Whether that should change is a 1b question.)

## Out of scope

Seasons within a step (0.2.0's `n_season &gt; 1`): out of scope for stage 1a and #320 (decided 2026-12-18); `opal_from_legacy()` keeps refusing them, with a message that says so.

## Acceptance

* A test for each change that fails on `dev`.
* Messages added to CONFIG-SPEC's message catalogue (section 9).
* No change to any objective; CI timing and memory gates pass.

### #340 | Random effects and MCMC on a full-size model: io-yft reference before the engine swap, revisited after
Part of milestone "Stage 1b: new engine". Part A should run early, before the new engine replaces the 0.2.x one. Part B runs at the end of stage 1b.

## Problem

opal supports random effects on whole deviation sets (e.g. `random = TRUE` on the recruitment deviations) and stores MCMC draws. Neither is tested on a full-size model. IO yellowfin has about 310 fixed effects plus a few hundred recruitment deviations, with Dirichlet-multinomial compositions. A new engine most easily drifts unnoticed exactly here: Laplace accuracy, inner-optimisation failures, posterior geometry. Once the engine is replaced, a reference on the current engine can no longer be made.

A sandbox prototype (December 2026, derived-quantity uncertainty) also found:
* SparseNUTS with a dense metric taken from the stored Hessian gave 2 × 500 draws of the io_yft fit in about 200 s;
* opal's default Stan diagonal metric had not finished 2 × 150 iterations in 25 min.

So the default MCMC route is effectively unusable at this model size today.

## Part A: reference on the current engine (early 1b)

The same io-yft model fitted three ways:
1. recruitment deviations as penalised fixed effects (today's default);
2. recruitment deviations as random effects (Laplace), with sigma_R estimated;
3. NUTS MCMC. The sampler and metric are chosen and justified; a dense metric from the Hessian is the starting point.

For each, record:
* the estimates and uncertainty of B0, terminal depletion, recruitment and the MSY quantities (via the post-fit reporting of #303 where available; otherwise `opal_msy()` per draw);
* wall time, and machine details;
* diagnostics:
  * Laplace: the inner-optimisation convergence, plus a check of the Laplace approximation, e.g. a `checkConsistency()`-style simulation or a comparison with the MCMC marginal;
  * MCMC: R-hat, bulk and tail ESS, divergences, and the tree depth.

### #338 | Follow-ups from the 0.2.3 release review: non-finite catch message, duplicate makeadfun_args abbreviations, recovery advice outside opal_read()
Milestone "Configuration contract and stage 1a" (milestone 1), folded into the cleanup PR: points 2 and 3 touch the same code (`.opal_read_check_args()`) as the cleanup backlog item on the recovery hint's own copy of the model aliases (from #321's review), and point 1's message change lands on dev anyway.

Found by the independent (Gemini) review of the 0.2.3 release (PR text in opal-sandbox `orchestration/opal-0.2.3-maintenance/release/`). None blocks 0.2.3; the NEWS text was corrected there.

## Problems

1. **Wrong reason for `-Inf` catch.** The `non-finite` message of `.opal_catch_observation_warning()` and the `opal_data_catch_invalid` error (`R/opal-validation.R`) say "The model cannot be evaluated with this value". That holds for NA and NaN (error at taping) and `+Inf` (non-finite objective), but not for `-Inf`: the model evaluates it as no catch for the whole fleet (sum is `-Inf`, so the composition switch in `R/model.R` treats the fleet as having no catch). `-Inf` is the only non-finite value a stored 0.2.x object can hold and still build, so it is the main way users see the biology-check message.
2. **Duplicate abbreviations in `makeadfun_args`.** For an unbuilt object saved before 0.2.1 with `makeadfun_args = list(p = NULL, prof = "log_B0")` (or `list(r = TRUE, ri = FALSE, intern = TRUE)`), `.opal_makeadfun_resolve_names()` resolves both to the same formal and `.opal_read_check_args()` (`R/opal-io.R`) prints `names(args) &lt;- c("profile", "profile"); args[["profile"]] &lt;- NULL`, which drops the wrong entry; the printed snippet then fails.
3. **Recovery advice outside `opal_read()`.** `opal_from_fit()` (its own example uses `read_opal_fit(..., rebuild = FALSE)` then `opal_from_fit()`) and `opal_save()` of an in-memory legacy `opal_fit` bypass `.opal_read_check_args()` and give the generic "Rebuild the object without it." advice.
4. **Validation boundary (decided below).** `.opal_validate_catch_observations()` runs in `opal_obj()` and `opal_update(data = )` only. A stored object with `-Inf` catch reads and accepts `opal_update(priors = , lambdas = )`, but `opal_profile(prior_mapped_only = TRUE)` passes `data =` and so errors per point, while `prior_mapped_only = FALSE` fits each point and marks `passes = FALSE`. 
5. **`max_relative_catch_error` and `negative-changes-fleet` cells.** These cells are excluded from the metric (target `NA`), although the engine removes zero catch there too. `passes` is already FALSE through `catch_observations_valid`; see the rule below.

## Proposed

* (1) Word the message per value: NA/NaN/`+Inf` "cannot be evaluated"; `-Inf` "is treated as no catch for the whole fleet, which changes the model". Same text on dev and any later maintenance branch.
* (2) Drop entries by index, then rename the rest; test both reproductions by running the printed snippet.
* (3) Run the same check with the recovery advice in `opal_from_fit()` (and so in `opal_save()` of a legacy fit).
* (4) Check catch wherever the model is evaluated with the stored data: add the check to `opal_profile()` (every path, not only `prior_mapped_only = TRUE`) and `opal_read(rebuild = TRUE)`, so a stored object with `-Inf` catch fails the same way on every path.
* (5) Compare `negative-changes-fleet` cells with 0 in `max_relative_catch_error`, as for warning-only cells: the engine treats them as zero catch. `passes` is already FALSE through `catch_observations_valid`, so only the metric becomes more honest.
* A bundled-model test with no invalid catch (opakapaka or io_yft) beside the `-1` one, on any branch where `opal_baseline` still holds the `-1`.


### #337 | Selectivity parameters by name and in natural units
Part of milestone "Configuration contract and stage 1a". This should land before #320 (case-study replication), which writes selectivity starts, fixes and bounds for four case studies.

## Problem

Selectivity is the only parameter family whose configuration values are not in fishery units. CONFIG-SPEC §5.12 stores the form's six engine slots as the real-line parameters of `sel_logistic()`, `sel_double_normal()` and `sel_double_richards()`. Length selectivity is also scaled by the mean and SD of `len_mid`, so a slot's value depends on the length grid as well (§ on the length grid). Users address slots by number (`index = 1..6`).

So a user cannot write "peak at 120 cm", "fix the descending width at 15 cm" or "50% selected at 60 cm". They have to invert the engine's transform by hand. The #248 usability review found this the largest remaining gap for assessment scientists (its C3a and C3b), and every case study fixes or bounds selectivity slots.

The default selectivity priors (normal, SD 2, on the real-line slot, centred on data-derived starts) have the same problem: their spread means nothing in fishery terms, and the IO yellowfin fit is sensitive to their centre.

## Proposed

Do this in two steps, in one issue or as two PRs.

### (a) Specification (CONFIG-SPEC addendum, approved before any code)

For each selectivity form (logistic, double normal, double Richards, and the spline and fixed forms where they apply), the addendum gives:

1. **Slot names** in fishery terms, accepted wherever `index` is. Examples: `peak`, `plateau_width`, `ascending_width`, `descending_width`, `start`, `end` for the double normal; `l50`, `l95_minus_l50` or similar for the logistic. The names come from the form registry.
2. **The natural unit of each slot** where one makes sense:
   * lengths in the length unit (cm), and ages in years for age selectivity;
   * widths either as lengths, or as the length at which selectivity falls to 0.5, whichever reads better;
   * end values as probabilities.
   A slot without a natural meaning stays on its transformed scale, and the spec says so.
3. **The transform** from each natural-unit value to the engine's real-line slot, including the `len_mid` scaling. Like every other parameter, this conversion happens at setup (the row's `transform`).

### #320 | Replicate the sandbox case studies through the new interface (closes the milestone)
Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §8.1 stage 1a; invariants 4 and 5). The milestone closes only when this passes.

## Goal

Show that the stage 1a interface reproduces every opal model built so far, not only the bundled examples. The models are the case studies in the opal-sandbox repository, fitted with opal 0.2.x. Each one must replicate its previous runs when rebuilt through:

* `opal_from_legacy()` and the legacy preset, from each stored fit's data, parameters and map;
* where practical, a configuration written from the observations with `opal_data()`, `opal_config()`, the verbs and table edits, as #248's part 2 does for IO yellowfin;
* `opal_setup()` and `opal_obj(setup)`, then a fit.

## Scope

Case studies (sandbox `case-studies/`), one per worker:

* `io-yft`: SS3 conversion; fits C2 and the age-based fits;
* `epo-bet`: quarterly; cessation growth; second composition bin scheme;
* `npo-swo`: four seasons; selectivity blocks as fleets; the phase D models;
* `swpo-alb`: MFCL conversion, two regions;
* the simulation studies that fit opal models (`simulations/`).

For each stored fit:

1. The legacy round trip gives identical inputs (`identical()` data, parameters and map) and an identical objective and gradient at the stored estimates.
2. The refit through `opal_setup()` reproduces:
   * the objective, max gradient and estimates;

### #316 | opal_setup(): validation hardening (follow-up to #243)
Follow-up to #243 (`opal_setup()`, PR #313). Three Copilot reviews, two Claude reviews and a fuzz test found about 45 invalid-input gaps in setup's validation, and #313 fixed them. Further review rounds kept finding new layers, so the remaining work is collected here instead of more rounds on #313.

## Known limits (documented in #313, not fixed)

* The format and structure phases stop at their first problem (`.opal_config_check()` and `.opal_check_structure()`, shared with `opal_config()`). Every other phase reports all of its problems.
* `setup_bins` reports the first failing composition sample, and `setup_duplicate` the first duplicated key of each table (`.opal_composition_mapping()` and `.opal_check_keys()`, #241's helpers).
* A share label that ties a length-selectivity fleet to an age-selectivity fleet is rejected as `setup_share_conflict`. The 0.2.0 adapter cannot keep such a tie without changing legacy map levels. A 0.2.0 model with such a tie would no longer set up after `opal_from_legacy()`; no bundled model has one.
* The required index terms (`index_extra_sd`, `index_hyperstability`) are checked for at least one row overall, not one row per index.

## Classes of invalid input found so far (checklist for new setup checks)

* Required rows missing entirely: a likelihood row per observed index and composition fleet, recruitment deviations, fecundity, B0, growth parameters, index terms.
* Cardinality: a second row of a scalar; rows outside the step, age or slot range; NA `index`.
* Values that the engine cannot use: zero or negative on a log scale (except where the engine takes log 0 = -Inf, such as `index_extra_sd` and `initial_f`); zero terminal natural mortality; equal growth reference ages; a Richards exponent of 0.
* Timing: NA or out-of-range fractions and steps; a stale step after a calendar change; split shares that do not sum to 1.
* Flags: `estimate = TRUE` on data-only inputs; phase schedules that `opal_obj()` rejects (an empty first phase, held in the last phase, NA or zero phases).
* Missing options: `transform`, `tails`, `var_adjust`, `add_to_comp`, including on unused rows.
* Unclassed errors that lose collected problems (a safety net now reports them with the collected problems).

## Proposed

1. Collect every problem in the format and structure phases, composition bins and duplicate keys, so the all-problems rule holds everywhere.
2. Check index terms per index (H2), and review the remaining "drop every row" cases that build on defaults (`initial_f`, `index_creep`, `length_comp_theta`, `initial_deviation`): decide whether each is intended.
3. Extend the fuzz test (`tests/testthat/test-opal-setup-fuzz.R`) with targeted edits for the classes above that random single edits rarely reach (pairs of edits, verb-built configurations, other presets), and move its runtime budget into a tiered CI setting if it grows.
4. A shared map-label namespace when the stage 1b engine replaces the adapter, so cross-quantity ties become representable.

### #314 | Newton steps after the fit for models with random effects
Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5.6 "process error and random effects"; follows #178 and #281). Not on the stage 1b critical path.

## Context

`opal_fit(newton_steps = )` (#178) polishes a fit after `nlminb()` with Newton steps on RTMB's exact Hessian: bounded, step-halving, stopping at a maximum gradient of 1e-8 or when the Hessian is not positive definite. It is opal's equivalent of ADMB's `-hess_step` (documented for SS3 in nmfs-ost/ss3-doc#131), with bounds and safeguards ADMB lacks.

For models with random effects it is skipped with a warning (`.opal_optimise_check_args()`): the marginal (Laplace) objective has no exact Hessian on the tape. #281 makes phased random-effect fits routine, and DESIGN §5.6 makes state-space estimation a design requirement, so these fits will more often stop with a maximum gradient above `opal_check()`'s tolerance.

## Goal

Newton steps for random-effect models on the marginal objective, using a finite-difference Hessian of its gradient (`stats::optimHess()` on `obj$fn`/`obj$gr`, as TMB users do).

## Scope

* `.opal_newton_polish()` takes a Hessian function: exact (`obj$he()`) for fixed-effect models, finite differences of `obj$gr()` for random-effect models; the same bounds, KKT holding, step-halving and stopping rules.
* The inner (random-effect) optimisation at each step starts from the previous step's mode, so the result does not depend on evaluation history (#232 note).
* The record in `fit$diagnostics$optimisation$newton` says which Hessian was used.
* Remove the warning; document the cost (one finite-difference Hessian per step, about 2 x the number of fixed effects gradient evaluations).

## Acceptance

* On the Opakapaka random-effects example (phased-estimation article), `newton_steps = 5` brings the maximum gradient below `opal_check()`'s tolerance from a stopped `nlminb()` pass, and never raises the objective.
* The finite-difference Hessian agrees with `sdreport()`'s Hessian of the fixed effects within a stated tolerance.
* Fixed-effect fits unchanged (same steps, same result).
* Timing on the largest bundled random-effect configuration reported in the PR.

### #312 | Port MSY, OSA residuals, sensitivity, validation and catchability to the new engine
Part of milestone "Stage 1b: new engine" (decision #295).

## Goal

The remaining functions that read the 0.2.0 data list or report run on new-engine objects: `opal_msy()` and reference points, one-step-ahead residuals (`opal_osa()`, `plot_osa_*()`), `opal_sensitivity()`, validation (`R/opal-validation.R`), `opal_catchability()`, `opal_compare()`, natural-mortality helpers.

## Scope

* Each reads the configuration, the engine inputs or the `get_*()` outputs (#311) instead of `data$...` and the 0.2.0 report.
* MSY and reference points use the engine's survivorship calculation (invariant 11).
* A test inventory: grep shows no `data$` read of a 0.2.0 data list and no 0.2.0 report field outside `opal_from_legacy()`.

## Acceptance

* Each function on new-engine objects of the bundled models equals its 0.2.0 result (reference harness #307).
* The grep test above passes.

## Dependencies

#301, #311.

## Design note

Invariant 11 (one survivorship calculation); §7 return shapes kept where they are public.


### #311 | get_*() long outputs on the new engine, and the plots rebuilt on them
Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5.7 outputs, §8.1 stage 3, §7 return shapes; decision #295).

## Goal

The long-format outputs `get_ssb()`, `get_numbers()`, `get_catch()`, `get_f()`, `get_recruitment()`, `get_selectivity()` on new-engine objects, and the plotting functions rebuilt on them.

## Scope

* Each returns a long `data.frame` in calendar terms with the columns #296 specifies (including sex and area columns, length one in 1b) and the aggregation rule of its kind (DESIGN §5.7: flows summed, stocks at a stated time, spawning output at spawning events, rates as annual equivalents, age curves grouped to ages in years).
* History rebuilt after the fit in plain R from the engine at the given parameters (no history on the tape; App. A), and from MCMC draws when given.
* The plotting functions (`R/plots.R` and the fit-review plots) rebuilt on these outputs; appearance kept where practical, differences listed in the PR.

## Acceptance

* On each bundled model, each `get_*()` equals the corresponding 0.2.0 report quantity (reference harness #307) after the documented aggregation.
* An annual summary of a quarterly model equals the annual model's for flows and stocks (stage 3's key test, where 1b can express it: the `dt = 1/4` model of #299).
* Every exported plot runs on new-engine objects; examples and vignettes render.

## Dependencies

#301, #296.

## Design note

§7 (return shapes are a public interface; partitions fit without a breaking change); principle 3 (fishery-term outputs). Stage 3 keeps `summary()`, `plot_mappings()` and later output kinds.

### #310 | Projections on the new engine at 0.2.0's scope
Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §8.1 stage 2, §7 interfaces; decision #295).

## Goal

Projections on the new engine at 0.2.0's scope: `project_dynamics()`, `project_selectivity()`, `project_rec_devs()` and `opal_project()` run on new-engine objects with results equal to 0.2.0's.

## Scope

* Projection steps run the engine's event loop (no separate R reimplementation of the dynamics), from the final state of the fit, with future catch or F, recruitment and selectivity as 0.2.0 takes them.
* MCMC draws and parameter draws as 0.2.0 does.
* The interface leaves room for stage 2 (future catch, recruitment and selectivity in calendar terms) and the closed-loop step interface (§7: advance one step or year from a supplied state with draws fixed across calls): no shapes that block them.

## Acceptance

* For each bundled model, projections from a new-engine fit equal those of the 0.2.0 fit (reference harness #307) for deterministic and MCMC-draw projections.
* No call to the 0.2.0 engine or data list.

## Dependencies

#301, #307.

## Design note

§7 interfaces (step-wise projection for MSE); invariant 11 (one survivorship calculation for projections and equilibria). Stage 2 adds calendar-term inputs on top.


### #309 | Remove the 0.2.0 engine and adapter; contract v7 and rebuild of v6 fits
Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §8.1 stage 4 brought forward, invariant 5; decision #293).

## Goal

Remove the 0.2.0 engine (`opal_model()`, `do_dynamics()` and the 0.2.0 likelihood paths) and the stage 1a adapter, bump the scientific contract to `opal_model_contract_v7`, and rebuild v6 saved fits on reading.

## Scope

* `opal_obj(data, parameters, map)` (0.2.0 call form): converted through `opal_from_legacy()` to a configuration and built on the new engine, with a message (deprecated; removal later).
* `opal_read()` of a v6 fit: detected, rebuilt from its stored data list through `opal_from_legacy()`, refit or re-evaluated at the stored estimates, with a report of the differences (stage 4's key test: "saved v6 fits are detected and rebuilt, with changes reported"). `check_opal_contract()`-style errors for v5 and older stay.
* Contract v7 constant, NEWS, `CONTRIBUTING.md` numerical-change record.
* Regenerate the package's stored fits and data that hold 0.2.0 objects (bundled data, `data-raw/`, vignette caches).
* Remove `.opal_adapter()`, `opal_globals()` entries for the 0.2.0 engine, dead helpers.

## Acceptance

* Each bundled v6 stored fit reads, rebuilds and reports its differences (identical objective under the legacy preset, or the known CONFIG-SPEC §8.5 exceptions).
* No reference to `opal_model()` or the adapter in the package; R CMD check and pkgdown clean.
* Equality tests still pass through the reference harness (#307).

## Dependencies

#301, #307, #308, #310, #312 (nothing may still need the 0.2.0 data list or report).

## Design note

### #308 | opal_from_legacy() imports seasonal models and fixed selectivity at age
Part of milestone "Stage 1b: new engine" (CONFIG-SPEC §8.2, §9.6 `legacy_not_imported`; decision #293).

## Goal

`opal_from_legacy()` imports every 0.2.0 model, so that removing the 0.2.0 engine (#309) strands none: models with several seasons per year (`n_season &gt; 1`) and fixed selectivity at age (`sel_fa_external`), which it refuses today.

## Scope

* Seasons within a year: calendar with `dt = 1 / n_season`, catch at the season starts (fraction `(s - 1) / n_season`, which CONFIG-SPEC §9.5 already lets the 0.2.0 engine and the new engine run), compositions and indices per season, biology as 0.2.0 evaluates it.
* `sel_fa_external`: `selectivity_at_age` rows (form `"fixed"`, age component); 3-D (by step) arrays as per-step versions, which the new engine runs (`stage_versions` lifted for this case only if #296 says so; otherwise a stage message naming stage 5).
* Remove the `legacy_not_imported` messages these cover; keep the prior-type one.

## Acceptance

* A two-season variant of Opakapaka (as in sandbox prototype P1) and a model with `sel_fa_external` import, run on the new engine and equal 0.2.1 (reference harness #307).
* The sandbox NPO swordfish phase D models (four seasons) import and reproduce their stored objective (checked in opal-sandbox, linked here).

## Dependencies

#300 (to run the imported models), #307.

## Design note

Invariant 5 (saved fits rebuilt, not reinterpreted); principle 3 (messages for what still cannot be imported).


### #307 | Reference harness: equality tests against opal 0.2.1 from a separate library
Part of milestone "Stage 1b: new engine" (dev/DESIGN.md invariant 4; decision #293).

## Goal

A reference harness that compares the new engine with opal 0.2.1 run from a separate R library, so equality tests keep a live 0.2.0 reference after the 0.2.0 engine is removed from the package (#309).

## Scope

* A helper (in `tests/testthat/helper-*.R` and `dev/`) that installs or finds opal 0.2.1 (tag `v0.2.1`) in its own library and evaluates a bundled model there in a child R process: objective, gradient, report, fitted estimates at given parameter vectors.
* The same mechanism `benchmark.yaml`'s timing A/B uses for its BASE library (`OPAL_BENCHMARK_HEAD_LIBRARY` and the base library), reused rather than duplicated.
* CI: a job (or a step of the existing check) that runs the reference comparisons on the bundled models; skipped on CRAN and when the reference library cannot be built, with a message.
* Stored reference values (objective, gradient and key report quantities at the start values and a perturbed vector, per bundled model) as a fallback, written by a `dev/` script from 0.2.1.

## Acceptance

* The harness reproduces 0.2.1's objective and gradient bit for bit on the bundled models against the current package's 0.2.0 engine (before #309).
* #299, #300, #310-#312 use it for their equality tests.

## Dependencies

None in this milestone; before #299's equality tests and before #309.

## Design note

Invariant 4 (the legacy preset reproduces 0.2.0 exactly: the check needs a reference); principle 2 (one mechanism with the benchmark harness).
