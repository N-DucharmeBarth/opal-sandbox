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

Stage-1b issue snapshot, message 3 of 3 (continues message 2; read-only, from N-DucharmeBarth-NOAA/opal, 2026-12-20). First ~25 lines of each open issue body, verbatim, #306 to #134. #316 is in message 2, not here.

### #306 | Stage 1b validation: timing, case studies on the new engine, docs and DESIGN.md
Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §8.1, principle 2, §12).

## Goal

Close stage 1b: show the new engine is correct and no slower on real models, and bring the documentation up to date.

## Scope

* Timing against 0.2.0 on the benchmark models (`benchmark.yaml` smoke and a full profile; tape size, gradient time, MakeADFun time, sdreport), through the harness #301 moves onto the new engine; a baseline refresh (`update_baseline`); a `Performance rationale:` line and the `performance-accepted` label if a timing change is deliberate.
* Sandbox case studies (io-yft, epo-bet, npo-swo, swpo-alb) rebuilt on the new engine through the legacy preset: objective, gradient, estimates and derived series equal to their stored fits, or within a stated tolerance with the reason. This repeats milestone 1's post-milestone case-study replication on the new engine, so it follows it. The sandbox's `check_opal_contract()` and opal pins (`OPAL_REF`, `renv.lock`, `tests.yaml`) learn the development contract label.
* Articles and README: what changed for users (one engine; v6 fits rebuilt on reading; `config_format` 2 and `catchability_unit`; the `get_*()` outputs and rebuilt plots; the 0.2.x line for users who need the 0.2.0 engine).
* DESIGN.md: §8.1 progress and the stage 2-4 items done in 1b (v7 contract, projections at 0.2.0 scope, `get_*()` outputs and plots), §8.3 schedule, §9 decisions from #293, #294, #295, §11 updates; CONFIG-SPEC §9.5 rows lifted.
* NEWS entries collected from the stage 1b PR drafts (one release-prep PR).

Timing and case studies can start once #309 merges; docs and NEWS last.

## Acceptance

* Benchmark comparison posted on the PR; no unexplained regression.
* Case-study replication table committed in opal-sandbox and linked here.
* `R CMD check` and pkgdown clean.

## Dependencies

#301-#305, #309-#312; milestone 1's case-study replication.

### #305 | Cubic-spline selectivity with any number of knots
Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §7 "cubic-spline selectivity", §8.2; reservation R6).

## Goal

Cubic-spline selectivity with any number of knots, forms `"cubic_spline"` and `"cubic_spline_monotone"`, on the length and age components.

## Context

* Reservation R6 (milestone 1): form options are fixed `parameters` rows of the version (knot positions, gradients at the ends, zero below/above, constant above); values at the knots are the parameters. #243's registry and CONFIG-SPEC §9.5 hold the forms with stage 5; DESIGN §8.2/§8.3 place them after April.
* §8.2 lists cubic-spline selectivity after April (blue shark, IOTC yellowfin). It is planned here because it is the only form that exercises slot counts set by option rows (#297); without it that path is untested until stage 5.

## Scope

* `"cubic_spline"`: SS3 pattern 27 as the reference (a cubic spline of log selectivity through the knots, with set end gradients, scaled to a maximum of 1). `"cubic_spline_monotone"`: a monotone cubic Hermite (Fritsch-Carlson) interpolant of the same knots, non-decreasing.
* Registry entries moved to stage 1b; `form()` writes knots from the data (e.g. quantiles of the composition bins) by default.
* Docs updated in this PR: CONFIG-SPEC §9.5 (`stage_selectivity_form` no longer names stage 5 for splines) and a proposed DESIGN §8.2/§8.3 change for the project lead.
* Setup checks: knots increasing, inside the grid, at least three.

## Acceptance

* `"cubic_spline"` matches an SS3 pattern 27 selectivity vector stored under `tests/` to 1e-8; `"cubic_spline_monotone"` is non-decreasing on a fine grid for random knot values.
* A model with spline selectivity fits on the new engine; versions with different knot counts in one model.
* Documented with an example (principle 3).

## Dependencies

### #304 | Setting for length-at-age tails beyond the model length grid
Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §11 Data, "Should the model length grid get a plus group?"; CONFIG-SPEC §10 Q6).

## Goal

A setting for how the length distribution at age treats fish beyond the model length grid.

## Context

0.2.0 truncates each age's length distribution to the grid and renormalises it (`get_pla()`), so fish beyond the grid are spread over it. SS3 puts them in the end bins. Stage 1a keeps 0.2.0's rule and warns when the grid ends below the largest fish (`setup_bins_grid_short`).

## Proposal (project lead to confirm on this issue)

* Setting (name proposed `length_grid_tails`): `"renormalise"` (0.2.0) or `"accumulate"` (tails into the first and last bins, as SS3).
* Legacy preset `"renormalise"` (invariant 4). Default preset `"accumulate"`, since the default preset is not yet released; if the project lead prefers, both presets stay on `"renormalise"` until the contract bump (stage 4).

## Acceptance

* Legacy unchanged (golden test); `"accumulate"` matches an SS3 length-at-age matrix stored under `tests/` (from a converted sandbox case study) to 1e-8.
* Vignette and article caches that show default-preset fits regenerated.
* Setting documented with its default, message and example (principle 3); `setup_bins_grid_short` reworded for each value.

## Dependencies

#300.


### #303 | outputs table sets the reported quantities on the new engine
Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5.7 outputs, §7 interfaces; CONFIG-SPEC §5.11, reservation R8, `stage_outputs`).

## Goal

The `outputs` table sets the reported (ADREPORTed) quantities on the new engine; `stage_outputs` is lifted except for the stage 3 F options.

## Scope

* Default rows: opal 0.2.0's four series (unchanged).
* `adreport` on or off for each of the table's quantities, including `recruitment` and `numbers` (DESIGN §5.7: opt-in), and off for a default row.
* `age_lower`, `age_upper` on `numbers` and `recruitment`; `target` (fleet, index, pool); `vulnerable_biomass` by fishery and index at the observation time (§7 interfaces; swordfish MSE).
* `by_partition = TRUE` accepted (one partition in 1b, so the same values; tested with the internal two-partition builder of #299).
* `fishing_mortality_*` rows stay rejected with `stage_outputs` naming stage 3.
* `sdreport()` cost stays proportional to what is asked (a fixed re-tape of about 10-17 s plus about 2 ms per reported value; io-yft prototype, December 2026); a message when a row adds many values.
* Post-fit reporting: a function (name to be settled, e.g. `opal_report_outputs(fit, ...)`) takes a fitted object and extra `outputs` rows (or the verb that writes them), rebuilds the model with them, and runs `sdreport()` at the stored optimum without re-optimising (random effects: inner mode only). It refuses, with a message, when the configuration differs from the fitted one in anything but `outputs`, or when the objective at the stored parameters differs. The many-values message points to it. Store the fixed-effect Hessian with the fit (identical SEs between sessions); the configuration hash excluding `outputs` is the primary guard, the objective check secondary.

## Acceptance

* Default outputs give the same `sdreport()` as 0.2.0 on the bundled models.
* Each accepted row kind is tested (value against the report, SE present); rejected kinds give the stage message.
* Post-fit reporting of a row gives the same estimates and SEs as a fit with that row on from the start (bundled model, tolerance on SEs), and refuses a changed configuration.

## Dependencies

#301.

### #302 | Uncentred catchability: catchability_unit, config_format 2, migration and start rule
Part of milestone "Stage 1b: new engine" (dev/CONFIG-SPEC.md §5.12 "Catchability unit", reservation D5 narrowed; #285, PR #291).

## Goal

The stored catchability can be the uncentred q (the index's prediction is q times its vulnerable biomass or numbers), as CONFIG-SPEC §5.12 reserves for stage 1b, with a `config_format` bump and a migration (#294).

## Scope

* Setting `catchability_unit`, `"centred"` (0.2.0) or `"uncentred"`; the stored q, its bounds and prior parameters are in that unit. Legacy preset `"centred"`, default preset `"uncentred"`.
* Engine: index predictions centred or not by that setting (resolved in R).
* `config_format` 2. Migration of a format 1 configuration: legacy preset -&gt; `"centred"`, q unchanged; default preset with every catchability row estimated and used by one index -&gt; converted at its start values (`log q = log_cpue_q - centre`, bounds and prior parameters shifted with it) to `"uncentred"`, with a message; a fixed q, or a q shared by several indices -&gt; stays `"centred"` with a message saying how to switch and that switching changes the model. This is a q-specific migration inside 1b; CONFIG-SPEC §5.2's stage 4 migration sentence is reworded.
* Start rule where start values cannot be evaluated (CONFIG-SPEC §5.12): `q = exp(mean(log index)) / V`, V the unfished equilibrium vulnerable quantity at the start values; bounds 0.001 to 10 times the start; q = 1 with a message without B0 or per-recruit quantities. `opal_config()`'s data-driven q start (#246) uses it under `"uncentred"`.
* `opal_catchability(fit)` reads q directly under `"uncentred"`; computes it from the report under `"centred"`.
* Messages and spec rows (CONFIG-SPEC §9); #243's `setup_catchability_centred` message reworded.
* Regenerate vignette and article caches that show q or default-preset fits (#248's IO yellowfin vignette; #246's recorded default-preset objectives).

## Acceptance

* Legacy configuration migrated from format 1: identical engine inputs (golden).
* Default preset, estimated unshared q: format 1 and migrated format 2 give the same objective at the start values (tolerance stated) and the same MLE fit; fixed and shared q: not converted, message tested.
* Start rule on the bundled models: start within a factor of 3 of the fitted q (or the PR states the factor reached and why).
* Default priors on q (#246) written in the uncentred unit.

## Dependencies


### #301 | Object workflow on the new engine; adapter off the engine's path
Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §8.1 "adapter removed"; §5.6 random effects; invariants 4, 5).

## Goal

Run the portable object workflow on the new engine for every configuration. The 0.2.0 engine, the adapter and the 0.2.0 call form are removed afterwards by #309; downstream functions are ported by #310-#312.

## Scope

* `opal_obj(setup, ...)` dispatches on `setup$engine` (`"event_walk"`) and builds the new engine's tape; `opal_fit()`, `opal_mcmc()`, `opal_multistart()`, phases (`opal_phases()`, with #281's rule), `opal_profile()`, `opal_sensitivity()`, `opal_residuals()`, `opal_compare()`, `opal_data_weights()`, `opal_save()` / `opal_read()` work on new-engine objects.
* Until #309 merges, the 0.2.0 engine still serves v6 objects and the 0.2.0 call form; new-engine objects carry contract v7 from #296. Projections, plots, sensitivity and validation work on new-engine objects once #310-#312 merge (`dev` is unreleased meanwhile).
* `cfg$legacy` is removed (CONFIG-SPEC §8.4); `opal_from_legacy()` writes tables only; the `setup_legacy_recomputed` path goes; configurations no longer reach the adapter.
* Table-keyed `init_from()`: a data-frame method keyed by quantity, parameter, version, target, group and index (#242 review D1), alongside the list method for 0.2.0 names.
* `opal_globals()` covers the new engine for MCMC workers.
* Benchmark harness (`tests/testthat/helper-*.R`, `dev/run-benchmark-ab.R`) builds configurations through `opal_setup()` and the new engine, with the 0.2.0 path kept as a reference, so `benchmark.yaml`'s timing A/B measures the new engine.
* Keep the 0.2.1-0.2.2 behaviours (milestone 1 hand-off): the random-effect start check only for unfitted objects; refits start from the configured random effects; `makeadfun_args` restrictions; the bounded runtime cache (`opal_clear_cache()`, #270).

## Acceptance

* `opal_fit()`, `opal_mcmc()`, `opal_multistart()`, phases, profile, save/read, data weights and `init_from()` on a new-engine object of each bundled model give results equal to the 0.2.0 object's (tolerances as #300).
* `opal_fit(newton_steps = )` polishes new-engine fits with the exact Hessian as it does on the 0.2.0 engine: same steps, same stopping reason and the same final maximum gradient on each bundled model (and on random-effect models once #314 merges).
* No configuration reaches the adapter; no reference to `cfg$legacy` in the package.

## Dependencies

#300; after #281 merges (both touch `R/opal-phases.R`).

### #300 | Likelihoods by observation event on the new engine; golden tests under the legacy preset
Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5.6 observations, §8.1 key test; invariants 4, 6).

## Goal

Likelihoods, priors and penalties on the new engine, indexed by observation event, and the golden tests under the legacy preset.

## Scope

* Index likelihood (lognormal; creep, extra SD, hyperstability; centred under `catchability_unit = "centred"`, #294).
* Length and weight compositions: multinomial, Dirichlet, Dirichlet-multinomial (linear), with 0.2.0's rebinning, tail pooling and sample sizes; evaluated after the walk, batched per fleet and composition scheme (sandbox prototype P1: per-event evaluation costs 1.5-1.7 times the gradient time), each term keyed to its observation record.
* Priors (table units converted to the estimation scale), recruitment-deviation penalty and bias adjustment, the initial-recruitment term, the harvest-rate penalty.
* The report's likelihood components, per observation record and summed by component and fleet (the seven terms `opal_data_weights()` reads).
* A bare optimiser fit (`nlminb` on the internal tape builder of #299) for the golden comparison.

## Acceptance

* Golden Opakapaka test under the legacy preset: objective, gradient and fitted estimates identical to 0.2.0 (invariant 4). Other bundled models: identical, except CONFIG-SPEC §8.5's recompute exceptions (`opal_baseline` compositions about 1e-6 relative; `io_yft` integer counts read only by the Dirichlet-multinomial), with the tolerance stated.
* Objective equals the sum of the reported weighted likelihood, prior and penalty terms within tolerance for every bundled model (invariant 6).
* Each likelihood form tested on a configuration that switches only that form (verbs and direct edits give the same objective).

## Dependencies

#299. May be stacked on #299's branch.

## Design note

### #299 | New engine core: N[age, p] state and the event-walk loop
Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5.1-5.3, §5.6, §5.8; invariants 1, 2, 11).

## Goal

The new engine: state `N[age, p]` on one flat partition axis (length one in 1b) with no time dimension, walking each step's event list from #298 and dispatching by operator type.

## Scope

* Operators: inflow (settlement through L at the legacy timing, f = 1), survival (M over each gap; catch removal by `"harvest_rate"`, the only catch method in 1b), record (index and composition predictions, spawning output through W), transition (ageing with the plus group at the step end).
* Legacy initial equilibrium; one survivorship calculation for the initial state, the unfished state and reference points (invariant 11).
* Biology versions computed once per version, selectivity per version pair used by an event (§5.5); atomic age-length-key products where 0.2.0 has them.
* Observation accumulators (snapshot or catch-weighted windows, #293) kept for the likelihood (#300); no history on the tape (outputs rebuild it after the fit, #311).
* An internal tape builder (`MakeADFun` on the engine inputs) used by the tests until #301 wires `opal_obj(setup)`.
* Fixed iteration counts, no branching on parameter values (invariant 2); `obj$fn(obj$par)` finite (invariant 1).

## Acceptance

* At the start values and at a perturbed vector, numbers at age, spawning output, recruitment, harvest rates and predicted catch equal `opal_model()`'s (live, or through the 0.2.1 reference harness #307): identical for Opakapaka and `wcpo_bet`; for `opal_baseline` and `io_yft` identical except CONFIG-SPEC §8.5's recompute exceptions, with the tolerance stated.
* Flexible time step: a quarterly model with `dt = 1/4` (ages counted in quarters, every event at `f = 0` or `f = 1`) built from the tables equals 0.2.0 running the same model with quarters as model years (objective, gradient, numbers at age, spawning output), so the step length is exercised before stages 5-7 add within-step timing (work plan Task 1).
* Two identical partitions (the group duplicated, recruitment halved each), built with the internal builder, reproduce the one-partition results (§7; the axis is exercised before stages 11a/11b).
* Laplace inner state independent of evaluation history: on a random-effects model, `obj$fn(par)` after any earlier sequence of evaluations equals a fresh tape's (#232 note).
* Tape size and gradient time no worse than 0.2.0 beyond noise on the benchmark models (principle 2; method from sandbox prototype P1).

## Dependencies


### #298 | opal_setup() builds the new engine's inputs: events, versions, biology, observation records
Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5.2-5.5, §5.8; invariant 3).

## Goal

`opal_setup()` builds the stage 1b engine's inputs from the configuration tables in plain R, as specified in #296: the event list per step, partition index sets, versions and the version map, biology versions and selectivity-biology pairs, observation records, and the RTMB parameter list, map, bounds, priors, random set and phases.

## Scope

* Events from `calendar` and `timing` rows in CONFIG-SPEC §4.4's order: within a fraction in [0, 1) settlement, records, catch; at the step boundary (f = 1) movement, ageing, spawning records, settlement.
* Version parameter vectors of the registry's lengths (#297) and the map target x step x group -&gt; version; `parameters.share` across versions as #296 decides.
* Observation records: one per index row and composition sample, with its event, likelihood component and form, weights and data on the model grid (the composition mapping of #241/#243).
* Parameters converted from table units to engine scales (CONFIG-SPEC §5.12).
* Stored as `setup$engine_inputs`; `setup$engine` becomes `"event_walk"` (#243's field, `"0.2.0"` today); `print.opal_setup()` summarises the inputs.
* Lifts `stage_year_start`: model years split by `year_start_month` (October-September models), with #296's rule for annual index and composition rows that span two model years.
* Lifts `stage_vector_basis` (#243): biology vectors at length on a grid with as many bins as age classes, told apart by the version's basis.

## Acceptance

* For every bundled model under the legacy preset the inputs carry the same numbers as the adapter's 0.2.0 data list (a test maps each field), identical except CONFIG-SPEC §8.5's recompute exceptions; the record-guarded entries of §8.4 (`values`, `derived`, `weights`) derived from the tables.
* A unit test of the legacy preset's event table: ageing, then spawning at f = 1, then settlement.
* Built and tested without AD (invariant 3); no RTMB call.
* A MULTIFAN-CL-style calendar (`year_start_month` 10) with an annual index row gives the stated steps and events; a length-basis vector on an `n_age`-bin grid equals the explicit basis.

## Dependencies


### #297 | Form registry as the single source for verbs, setup, defaults, docs and the engine
Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §7 "room for new named forms"; invariant 9; CONFIG-SPEC §5.12, §7.2).

## Goal

One form registry (`.opal_forms`, `R/opal-forms.R`, added by #243 for setup's checks) as the single source of each functional form's facts, read by the verbs, setup, the data-driven defaults, the documentation and the stage 1b engine. Slot counts come from the registry, never a fixed six.

## Context

The same facts live today in `.opal_quantities`, `.opal_selectivity_forms`, `.opal_form_parameters` (`R/opal-verbs-form.R`), the data-driven defaults (#246), the adapter's form-to-code map (`.opal_legacy_sel_forms`) and CONFIG-SPEC §5.12/§7.2; #243 keeps them in step with a test and names moving them onto the registry "the first task of stage 1b". Proposal recorded at the end of milestone 1's wave 3 (form registry; selectivity not limited to six parameters, proposals 1-4).

## Scope

* Each entry: quantity, form name, parameter names and slot count (fixed, per grid, or set by option rows such as spline knots), option rows, default estimated slots, bounds and default values, engine function, the stage it runs from, the options it needs.
* `form()` and the other verbs, `opal_config()`'s defaults and `biology()` read the registry; the duplicate lists are removed.
* Per-version parameter vectors of any length: setup checks counts against the registry; the engine takes the vector as given (#298, #299).
* The reference documentation of forms is generated from, or tested against, the registry.

## Acceptance

* No list of forms or slot counts outside the registry (a test greps the package).
* Verbs, defaults and setup give identical tables and messages before and after on every bundled model and the test configurations.
* A form registered in a test (a toy two-slot selectivity, and a toy form whose slot count is set by option rows) is accepted by `form()`, defaults and setup without other code changes.

## Dependencies


### #296 | Stage 1b specification: engine inputs, loop, likelihoods and migration (dev/ENGINE-SPEC.md)
Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5, §8.1 stage 1b).

## Goal

`dev/ENGINE-SPEC.md`: the stage 1b counterpart of `dev/CONFIG-SPEC.md`. CONFIG-SPEC stays the contract of the tables; ENGINE-SPEC says how `opal_setup()` turns them into engine inputs and what the engine computes. Every stage 1b pull request is checked against it, as CONFIG-SPEC was for stage 1a (#237).

## Scope

1. Scope and status: what 1b runs, which stage messages (CONFIG-SPEC §9.5) it lifts (`stage_outputs`, `stage_year_start`, `stage_vector_basis` from #243, spline selectivity forms, random effects free before the last phase from #281) and which stay; the contract label of new-engine objects until stage 4 (#293).
2. Layers: `opal_config` -&gt; `opal_setup()` -&gt; engine inputs (`setup$engine_inputs`; `setup$engine` becomes `"event_walk"`) -&gt; `opal_obj(setup, ...)`; the adapter, `cfg$legacy` and the 0.2.0 engine are removed by the end of the stage (#293, #309).
3. Engine inputs (#293; P1's accumulator tables): event list per step (CONFIG-SPEC §4.4 order, including the f = 1 boundary order), partition index sets, versions and map, biology versions, observation records, parameter list, map, bounds, priors, random set, phases.
4. The loop: state `N[age, p]`, operators, legacy initial state, one survivorship calculation (invariant 11).
5. Likelihoods by observation event; objective = reported terms (invariant 6); an internal tape builder and a bare optimiser fit used by the engine issues before the object workflow (#301).
   Rules to settle here: annual index and composition rows in a model year split by `year_start_month` (placement, as `config_year_start` places moved rows); `parameters.share` across versions after 1b (keep honouring it as map levels, or migrate to `version_map` mirrors with a message; io_yft's shared selectivity levels must keep working).
6. Catchability: `catchability_unit` (`"centred"` / `"uncentred"`), `config_format` 2 migration (a q-specific migration inside 1b; §5.2's stage 4 migration function reworded), start rule (#294).
7. Outputs (#295): the `get_*()` long tables (columns including sex and area for later partitions, aggregation rule per kind of quantity, DESIGN §5.7), the projection interface at 0.2.0's scope, and the ADREPORT set from `outputs`.
7a. Removal of the 0.2.0 engine (#293): contract v7, detection and rebuild of v6 fits through `opal_from_legacy()`, the reference harness against opal 0.2.1 (#307). Which stage 2-4 items DESIGN §8.1 moves into 1b.
8. New settings with default, fishery-term name, message and example: `catchability_unit`, length-grid tails (#304), spline forms (#305).
9. Migration `config_format` 1 -&gt; 2.
10. Tests that define done: golden Opakapaka identical under the legacy preset (invariant 4); other bundled models identical except CONFIG-SPEC §8.5's recompute exceptions, with tolerances; engine inputs against the adapter's data list; Laplace history independence; timing against 0.2.0. Which steps of the numerical-change protocol (CONTRIBUTING.md) the default-preset changes defer to stage 4.
11. Open questions carried (default spawning fraction, fishery-term selectivity, split catch parts, analytic q).

An outline is in opal-sandbox `orchestration/opal-stage-1b/spec-outline.md`.

## Acceptance

### #295 | Decision: the 0.2.0 data list and report for downstream functions in stage 1b
Decision for milestone "Stage 1b: new engine" (dev/DESIGN.md §5.1, §5.7 outputs, §8.1 stages 2-3; §7 "return shapes and table layouts are a public interface"; CONFIG-SPEC Appendix A "Time").

## Decision (project lead, 2026-12-15)

**Option 3**: port the downstream functions to the new engine in stage 1b, with no 0.2.0 view: projections (#310), the `get_*()` long outputs and the plots rebuilt on them (#311), and sensitivity, validation, catchability, MSY, residuals and compare (#312). The output table shapes are specified in #296 with the partition columns, so stages 11a/11b add rows, not a breaking change (DESIGN §7). The options below are kept for the record.

## Question

When the stage 1a adapter stops feeding the engine, where do the functions downstream of a fit get the 0.2.0 data list and report they read, until stages 2 and 3 replace them?

## Context

* The consumers read both the 0.2.0 **data list** (`data$n_season`, `data$n_fishery`, ...: about 50 uses in `R/plots.R`, 22 in `R/projections.R`, more in validation and `opal_catchability()`) and the 0.2.0 **report** (`number_ysa`, `sel_fya`, `weight_fya`, harvest rates).
* Stage 2 rebuilds projections on the new engine; stage 3 adds `get_*()` long outputs and rebuilds the plots on them.
* The new engine's state has no time dimension (D1, DESIGN §5.1); App. A: history is rebuilt after the fit in plain R, on request.

## Options

| Option | For | Against |
|---|---|---|
| 1. **Proposed:** an internal **0.2.0 view** for one-partition models: the 0.2.0 data list built from the engine inputs (the adapter's builders, renamed and no longer on the engine's path), and the 0.2.0 report fields built by one plain-R replay of the state at the fitted (or given) parameters, off the tape. Deleted in stages 2-3 | Every exported function works on new-engine objects, testable against 0.2.0; the tape stays history-free (App. A) | Temporary code kept for a few months; plotting a fit costs one replay (sub-second on the bundled models) |
| 2. As 1, but the report fields come from a year-season history stored on the tape | No replay | Tape and build cost for every model (milestone 1 prototype: in-place history adds 7-38% build) |
| 3. Port each consumer to new outputs in 1b | No temporary layer | Pulls stage 2-3 work onto the critical path of 1b |

Projections (`project_dynamics()`) keep working through the view, unchanged, until stage 2.

### #294 | Decision: stored catchability unit and centring under the legacy preset in stage 1b
Decision for milestone "Stage 1b: new engine" (dev/CONFIG-SPEC.md §5.12 "Catchability unit"; dev/DESIGN.md invariants 4, 5, 9).

## Decision (project lead, 2026-12-15)

**Option 1**: the string setting `catchability_unit` (`"centred"` / `"uncentred"`), legacy `"centred"`, default `"uncentred"`, with the migration below. The options below are kept for the record.

## Question

When stage 1b removes the centring of index predictions, what unit does the stored catchability have, and does the legacy preset keep centring?

## Context

* 0.2.0 centres each index's log predictions (`get_cpue_like()`): `log pred_i = log(adjust_i) + omega log(sum_n_i) - centre + log_cpue_q`, `centre` the log mean of the index's unscaled predictions, one centre per index. Stage 1a stores q in this centred unit (#285, PR #291).
* CONFIG-SPEC §5.12 reserves for stage 1b: the stored unit becomes the uncentred q, with a `config_format` bump and a migration at the starting values (#302).
* For an **estimated** q of one index, centred and uncentred q are the same model (same maximum likelihood, same fitted values), but the optimiser's path, the bounds and 0.2.0's prior on `log_cpue_q` are in different units, so the golden Opakapaka test would no longer match bit for bit. For a **fixed** q, or a q **shared** by several indices (one value, one centre per index), no uncentred value reproduces the centred model: converting them changes the model.

## Options

| Option | For | Against |
|---|---|---|
| 1. **Proposed:** a string setting `catchability_unit`, `"centred"` (0.2.0) or `"uncentred"`; the stored q is in that unit. Legacy preset `"centred"`, default preset `"uncentred"` | Invariant 4 stays exact; no numerical-change protocol in 1b; legacy bounds and priors keep their meaning; a model is never changed silently | One more branch in the index likelihood (resolved in R, not on the tape) |
| 2. Remove centring everywhere; the golden test changes under the numerical-change protocol | One index likelihood | A numerical change before stage 4's v7; every legacy fit moves slightly; fixed and shared q change meaning |

Migration from `config_format` 1 under option 1 (#302): a legacy-preset configuration gets `"centred"` and keeps its q unchanged; a default-preset configuration whose catchability rows are all estimated and unshared is converted at its start values to `"uncentred"` with a message; one with a fixed or shared q stays `"centred"`, with a message saying how to switch and that switching changes the model.


### #293 | Decision: stage 1b engine inputs, and the 0.2.0 engine until stage 4
Decision for milestone "Stage 1b: new engine" (dev/DESIGN.md §5.2-5.3, §5.8, §8.1; invariants 2-5).

## Decision (project lead, 2026-12-15)

**Part 1: option 1.** The new engine replaces `opal_model()` in stage 1b. The 0.2.0 engine is removed, the contract moves to v7, and v6 saved fits and the 0.2.0 call form `opal_obj(data, parameters, map)` are rebuilt through `opal_from_legacy()` (#309). Equality tests run against opal 0.2.1 from a separate library (#307); `opal_from_legacy()` learns seasonal models and fixed selectivity at age (#308). Users who need the 0.2.0 engine stay on the 0.2.x line. **Part 2: the proposed input format** (P1 findings below). The options below are kept for the record.

## Question

What does `opal_setup()` hand the stage 1b engine, and what happens to the 0.2.0 engine (`opal_model()`) during stage 1b?

## Context

* §8.1 stage 1b: "the event-walk loop in operator form, with the state carrying a partition axis; likelihoods indexed by observation event; adapter removed". Key test: golden tests match under the legacy preset.
* Stage 4 owns the contract bump to `opal_model_contract_v7` and the rebuild path for saved fits (§8.1). Saved v6 fits store 0.2.0 data lists; invariant 5 forbids reinterpreting them silently.
* Stage 1a keeps the 0.2.0 call form `opal_obj(data, parameters, map)` unchanged (#243).
* Sandbox prototype P1 ([report](https://github.com/N-DucharmeBarth/opal-sandbox/blob/claude/opal-stage-1b-orchestrator/orchestration/opal-stage-1b/prototypes/engine-loop/report.md)): an event-walk engine against `opal_model()` on bundled models: equality, tape size, gradient and build time, per-event versus batched composition records. Its findings are summarised below.

## Part 1: the fate of the 0.2.0 engine

| Option | For | Against |
|---|---|---|
| 1. Replace `opal_model()` in 1b; the 0.2.0 call form and v6 fits go through `opal_from_legacy()` and the new engine | One engine from 1b | Pulls stage 4's saved-fit rebuild into 1b; no reference engine left for equality tests in stages 1b-3 |
| 2. **Proposed:** keep `opal_model()` frozen (no new features) for v6 objects and the 0.2.0 call form until stage 4; every configuration runs on the new engine | Golden and equality tests keep their reference; stage 4 keeps its scope; v6 fits are never reinterpreted | Two engines in the package for a few months |

Under option 2, objects built on the new engine carry a development contract label until stage 4; stage 4 rebuilds them from their stored configuration (a saved model is its configuration, DESIGN §5.7), so no 1b-3 fit is stranded.

### #281 | Phased fits with random effects: estimate them as penalised fixed effects in earlier phases, then as random effects in the last
Follow-up to #186/#187 (phases) and #261 (refit inner start). Design question
for phases (DESIGN §6, §7) before stage 5 adds more random-effect blocks.

## Current behaviour

In a phased fit, random-effect parameters can be free only in the last phase
(`.opal_phase_sets()`, R/opal-phases.R, errors otherwise). Phases 1, ..., K-1
are fixed-effect tapes without random effects, and the random effects are
**held constant**: at the starting values for an unfitted object, at the
stored fit's values for a fitted one (`.opal_phase_parameters()`). The last
phase is the Laplace fit; since #261 its inner optimisation starts from the
configured random effects.

Consequences:

- Earlier phases estimate the fixed effects (R0, selectivity, ...) with, e.g.,
  recruitment deviations held at 0, so phase K can start far from its optimum.
- A refit with `phases` is not a first fit from `start`: earlier phases hold
  the old fit's random effects while phase K ignores them (#261 review, D1).
  Without phases a refit is a first fit from `start`.

## Proposal (option 1): penalised fixed effects first, random effects last

- Allow random-effect parameters to be free in earlier phases. There they are
  estimated as fixed effects of the joint objective, which already contains

### #142 | [Request]: Create an SS3 to opal skill
### Describe the problem, idea, or request and, if possible, provide a solution.

This will help people to move from SS3 to opal.

### Additional context

_No response_

### #134 | Adding selectivity time blocks
Dear Opal developers,

I want to test Opal using the model inputs for EPO bigeye tuna. In the current assessment models for EPO tropical tuna, some fisheries with high catch amounts and rich composition data are specified to have a few time blocks for their selectivity curves. In this way, fish can be removed at the right sizes (fishery selectivity in nature varies over time) and the length composition data from those important fisheries won't have a very large impact on the estimated scale of the population. Considering that the number of model time steps for tuna assessments is usually large, having selectivity time blocks balances model complexity and model stability. I am wondering whether your team is considering adding this feature to Opal?

Best,
Haikun
