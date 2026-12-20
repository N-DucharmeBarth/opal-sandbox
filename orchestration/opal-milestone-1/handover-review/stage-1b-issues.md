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
