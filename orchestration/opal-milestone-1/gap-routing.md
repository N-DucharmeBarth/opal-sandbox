# Configuration gap review: routing of accepted items (user accepted U1-U8, 2026-12-12)

Report: `prototypes/config-gaps/report.md`. Workers of the issues below read this file.

| Item | Issue | What |
|---|---|---|
| U1 | #242/#243, #248 | Adapter writes per-step catchability versions of one index as separate 0.2.0 indices (`cpue_data$index`); vignette uses `vary("catchability", "llcpue", by = seasons())`. Identical objective to four series while index_observation terms are fixed and lambdas equal. |
| U2, U3, A4-A7, A13 (summary) | #244 | See `issue-comment-244-form-verb.md`. |
| U4 | #240, #241 | `origin` column on parameters, likelihood, versions (done in those PRs). |
| U5 (revised by the user 2026-12-12) | #246, #244 | The default preset writes default priors and bounds: 0.2.0's rules (`get_bounds()`, `get_priors()`: normal priors centred on the start values, B0 SD 1, q SD 1.5, selectivity SD 2, growth), centred on #246's data-derived start values, `origin = "default"`, listed by a setup/config message. Changed with `priors()` (incl. `prior = "none"`, `par1 = "init"`) and the parameter-values verb for bounds (#244). The legacy preset keeps 0.2.0's values exactly. Spec §5.9 default for `prior` changes from "none" to these rules (#246). |
| U6 | #243, #244 | Calendar, age, grid settings read-only after creation; setup rejects stale row counts. |
| U7 | #240 | `newton_steps` setting renamed `catch_newton_steps`. |
| U8 | #240 / spec | Ids that cannot fire in 1a marked "from stage 5/6", exempt from the message test. |
| A1 | #242 | Mirrors in `version_map`: duplicate the version's slots into each mapped fleet, share map levels. |
| A2 | #246 | `biology()` takes fixed vectors at age or length (weight, spawning potential, fecundity, M, maturity, sex ratio). |
| A3 | #242 (used by #248) | Exported helper writing fitted estimates into `parameters.init` (e.g. `init_from(cfg, fit)`). |
| A8 | #243 | Reject a `target` on every setting that does not define one. |
| A10 | #243 | Spec §6.1: `opal_obj(setup, control, metadata, makeadfun_args)`; fit options stay arguments. |
| A11 | #242 | §8.3 rows for `wf_addtocomp`, `wf_tails`, `wf_edge_tol`, `wf_cap`, `wf_upper_edge`, `lf_allow_misaligned`. |
| A12 | #248 | Per-quarter index mean scaling as one visible data-preparation line (or q shift). |
| A13 | #243 | `print.opal_setup()` and a table of the messages setup issued. |
| A14 | #243 | Message when both `phases` rows and `parameters.phase` are set. |
| A15 | #246 | B0, not R0, from the catch magnitude. |
| A16 | #248 | SS3 bias-adjustment ramp as a direct edit with `get_bias_adj_vector()` (default all 1 is in #240). |
| B1-B8 | later stages | STATUS follow-ups. |
| C1-C3 | DESIGN.md | End-of-wave proposals (§8.2 rows for discards/retention and age compositions with ageing error; §11 priors on derived quantities). |

## From the 0.2.1 maintenance job (user, 2026-12-12; PR #266 review, #222/#224)
| Item | Issue | What |
|---|---|---|
| M1 | #246 | Growth-SD defaults under `growth_sd_model = "sd"`: CV x the curve's length at A1/A2, per growth curve once partitions exist. |
| M2 | #246 | A usable data-driven start for cessation growth (the current default fits no bundled data set); consider it for #246's acceptance. Comment text: `orchestration/opal-0.2.1-maintenance/comment-draft-246-cessation-defaults.md` on branch `claude/opal-0.2.1-maintenance-orchestrator`. |

## From the 0.2.1 job: #281 (milestone "Stage 1b: new engine"), reservation in 1a
| Item | Issue | What |
|---|---|---|
| R1 | #243 (spec text in its PR) | The 1a format already holds #281's option 1: `parameters.random` and `parameters.phase` per row. Spec §5.9 says: a `random = TRUE` row with a phase earlier than the last is free there as a penalised fixed effect and integrated out in the last phase; its hyperparameter rows (e.g. `log_sigma_r`) must not be free in a phase where it is a fixed effect (`setup_phase`-type error). On the 0.2.0 engine, setup rejects a random row free before the last phase with a stage message naming stage 1b (#281), not a format error. No new columns. |

## From the 1a reservation review (user accepted 2026-12-14; report `prototypes/reservations/report.md`)
Accepted: R1-R13 and R15; R14 deferred (R1 gives it a migration path). Sub-choices: R4 keyed by `month`; R11 priors on the estimation scale (0.2.0 behaviour, no Jacobian); D5 the stored catchability is uncentred q from now on (adapter centres it).

| Item | Issue | What |
|---|---|---|
| R1 | #285 (draft 19) + #243 | `config_format` setting (int, global, 1; read-only); setup check `setup_config_format`; spec §5.2 bump rule |
| R2 | #285 + #243 | `move()`: `target` = destination area name, `index` = age class; form `matrix_at_age` reserved (stage 11b) |
| R3 | #243 | recruitment deviation rows: target NA shared / pool / settlement group; `stage_recruitment` (7) |
| R4 | #285 + #243 | `version_map$month` (NA in 1a); `stage_versions` for non-NA |
| R5 | #243, #245 | `recruitment_distribution` versioned quantity (`recruitment_share` rows, logit); `recruitment.share` NA when present; `stage_area` |
| R6 | #243, #245 | form options as fixed parameter rows (spline knots/values/gradients, zero below/above, constant above); forms `cubic_spline`, `cubic_spline_monotone`; slots from the registry; `stage_selectivity_form` |
| R7 | #243 | group rows within a version are additive offsets on the estimation scale; `stage_sex` |
| R8 | #285 + #243 | `outputs$target`, `age_lower`, `age_upper`; names `fishing_mortality_*`, `vulnerable_biomass`; `stage_outputs` |
| R9 | #243 | joint sex x length composition rule (spec §5.10); `stage_sex` |
| R10 | #243, #245 | `ageing_error` versioned quantity; likelihood components `age_composition`, `conditional_age_at_length` (configuration only) |
| R11 | #243 (spec §5.9), #246 | table units always; priors on the estimation scale; `logit` reserved (`setup_transform`) |
| R12 | #243, #245 | `initial_catch`, `initial_recruitment_offset`, component `initial_catch`, `version_map` `step = 0`; `stage_initial_state` |
| R13 | #243, #245 | `retention`, `discard_mortality`; components `discard`, `retained_composition`; catch rows = retained catch (§3.2) |
| R15 | #243, #245 | `catch_sd` (quantity `catch_observation`, target fleet) |
| D5 | #285 (after #242) | stored catchability = uncentred q; adapter centres for the 0.2.0 engine; spec §5.12 |
| D6 | #243 | restate the §5.9 `target` keying rule |
| C1 | #243 | §5.5 sentence: covariate effects as `<quantity>_covariate` rows, target = covariate name (later) |
| C2 | #242 | `?init_from` sentence (already done) |
| C10 | #243 | spec Q5 sentence: per-year creep would be a new name |

## From #285 (2026-12-15)

* #243: setup message when a catchability version is fixed, or shared across indices, on the 0.2.0 engine: it is fixed/shared in the centred unit until stage 1b.
* D5 narrowed (user, 2026-12-15): stage 1a keeps centred q in the tables; uncentred q is a reserved stage 1b change (config_format bump plus migration) and is reported after a fit. #246's §5.9 sentence "written by the change that moves the unit" must be reworded to match.
* Analytic (profiled-out) q reserved in #285 spec text (user, 2026-12-15); engine implementation stage 1b or later.
* #321 review D1: `opal_from_legacy()` takes no `bounds`, so SC22 bounds cannot become parameter-table bound rows (DESIGN §5). Candidate stage 1b/4 item.
* #321 review D2: a bundled model as one unit (data, parameters, map, bounds) — e.g. `get_data(..., include_parameters = TRUE)` returning map and bounds. Design question for DESIGN §6.
* #321 review D3: `bet_fit` starts at the optimum and no longer measures a fit's cost; #319 decides before the milestone benchmark refresh.
* #321 review D4: row order of the index table is not part of the contract (recompute path groups by index); candidate DESIGN §6 line.
* #321 Gemini DQ1: bundled bounds are a flat vector in `obj$par` order, so fixing or sharing a non-selectivity block in the map drops all SC22 bounds, while random blocks are subset. Stage 1b: store the bundled bounds as parameter-table rows (same as #321 review D1).
* #321 Gemini DQ2: a single accessor for a bundled model (data, parameters, map, bounds), or `bounds` in the canonical `opal_from_legacy()` recipe for opal_baseline (same as #321 review D2).
* #321 Gemini DQ3: data-driven parameter extensions (growth_model = "richards", growth_sd_model, k_mult_ages) change the parameter layout, so `model = "baseline"` silently drops the SC22 map and bounds. Decide whether alternative growth options keep the SC22 selectivity map and bounds on the core blocks.
* **Readability of the configuration and validation layer (user, 2026-12-17):** the user finds the form registry and validation code hard to read, and accepts it as the cost of robustness. Candidates for stage 1b planning:
  * a readability pass on `opal_setup()`: validation as a rule table, one row per rule (id from the CONFIG-SPEC §9 catalogue, stage, check function, message), so the rules read as a list rather than branches spread through the code;
  * one file per setup phase;
  * deleting the temporary legacy adapter when the new engine lands, which removes most conversion code;
  * the form registry as the single source of form facts (already proposed).
* From the Gemini review of #322 / PR 330 (0.2.3 thread):
  * **DQ2, for the estimated-F and catch-likelihood stages (6/10, R15):** with a catch likelihood, missing catch (`NA`, MFCL's `-1`) and observed zero catch (`0`) are no longer equivalent. Missing means "omit this cell's catch term, F may be > 0"; zero is an observation. #322 rejects `NA` and advises "set to 0", which is right for conditioned catch only. Reserve a missing-catch representation in `opal_data()`/CONFIG-SPEC (`data_missing_value` exists), and scope `catch_reconstruction` to conditioned-catch fleets.
  * **DQ1, for partitions:** the invalid-catch check assumes 3-D catch and returns nothing otherwise. Make it fail closed, with partition columns, when catch gains a dimension.

## From the #248 usability review (user adopted the recommendations, 2026-12-17; `prs/248-io-yft-vignette/usability-review.md`)
* Milestone 1, before #320: issue draft 28. Covers C1 (per-fleet weights()), C5 (vary() with several targets), C3a (named selectivity slots), D2 (init_from() shape check), D1 (use = FALSE matching), D3 (DM theta for disabled fleets) and D4a (initial_f rows).
* Stage 1b:
  * C2: age-specific K through biology() (io-yft only);
  * C4: the bias ramp from calendar break points;
  * C3b: selectivity values in length units (a contract change, M to L);
  * C6: a row-display helper;
  * D4b: initial_bias_adjustment rows;
  * D4c: init_from() drops the initial F.
* Design questions go to the end-of-wave DESIGN proposals:
  * the default selectivity priors (SD 2, data-centred; the fit is sensitive to the centre);
  * verbs mark copied rows as user origin, so the defaults message under-reports;
  * share against by_mirror() prior counting (to be documented in the article);
  * get_bias_adj_vector()'s engine argument names.

## Derived-quantity uncertainty (user, 2026-12-17)
* #303 (stage 1b) was edited by the user to add post-fit reporting. It adds `outputs` rows to a fitted object, rebuilds and runs `sdreport()` at the stored optimum without re-optimising, with a guard on the configuration and the objective.
* Later, with the reference-point work:
  * a draws method (from the Hessian or stored MCMC draws) feeding `opal_msy()` and probabilities such as P(B < B_MSY), returning the same tables as the delta method;
  * **an in-model MSY solver**: fixed Newton steps on dY/dF inside the tape, behind a switch, so that MSY, B_MSY, F_MSY and B/B_MSY get delta-method SEs. The user wants its feasibility explored. The prototype is in `prototypes/derived-uncertainty/`.
* Stage 1b (#248 Fable follow-up): opal_data_weights() takes the configuration again, although the fit was built from it.
* Prototype results (claude/opal-milestone-1-derived-uncertainty, results.md):
  * delta path: post-fit reporting is exact. The cost is a fixed re-tape (10-17 s) plus about 2 ms per value. A stored Hessian saves 3-5 s.
  * draws path: about 0.14 s per draw.
  * in-model MSY Newton solver: feasible. 6 steps reproduce opal_msy() to 1e-8, and no fn/gr cost is visible. A central-difference first version is about 90 lines. It needs a u_max clamp and a convergence flag. Seasons, partitions and random effects are untested.
  * The biomass and B/B_MSY draw SDs are 20-40% above the delta SEs (nonlinearity), so the draws method stays useful.
* MCMC follow-up (results.md "MCMC (follow-up)"):
  * SparseNUTS with a dense metric from the stored Hessian gave 2x500 draws in 202 s on io-yft (convergence not checked). opal's default Stan diagonal metric had not finished 2x150 iterations in 25 min.
  * The in-model solver is report-only. Sampling is unaffected (fn/gr bit-identical), and the report() cost is about 0.11 s per draw.
  * Convergence: 0 of 1000 draws failed, from either start. Agreement with the grid is within 5e-8.
  * The clamp and the bound failure modes are still untested in-model.
  * NUTS SDs are closer to the delta SEs than normal draws (B/B_MSY 0.128 against delta 0.123 and normal-draw 0.162).
* #340 (posted 2026-12-17; was proposed as): an early stage 1b issue, finished before the engine swap. io-yft three ways: penalised recruitment deviations, Laplace random effects with sigma_R, NUTS. Reports estimates and SEs, time, and diagnostics (R-hat, ESS, divergences). A dev/vignettes article from a cache, plus an extended-tier smoke test. The draft waits for the user's go-ahead. The slow default MCMC metric is a finding to include.
* Stage 9 (#336 review D3): the 1e-8 initial-F fill for fleets without catch (adapter default) should be revisited with the initial-state rework.
* Stage 1b (#336 Gemini DQ3): data-specific parameters of a likelihood component (composition theta, a future index_extra_sd and so on) should come from a registry (component to parameters), not hard-coded prefixes, so the unused-data rule generalises.
* Stage 1b engine (#337 Gemini DQ3): the double normal joiners (1 + |t| in engine x units) are not unit- or dt-invariant (2e-3 curve difference between engine steps and years). Scale the joiner when the engine drops mean/sd scaling.
* Stage 11a (#336 round-2 DQ2): new composition rows in a partitioned component inherit settings across groups, preferring the same group.
* Stage 1b (#336 round-2 DQ3): the component-wide likelihood settings (distribution, n_cap, add_to_comp, tails) keyed by a component id, not shared by position, once the adapter goes.
* Stage 1b and stage 9 (#336 Gemini round 3 DQ3): init_from() should not depend on .opal_adapter_context()'s stage gates once the adapter goes. Stage 9's initial equilibrium can leave unfished fleets out, with no 1e-8 fill.
* Stage 1b (#342 Gemini DQ2): plot_*() functions build a fresh RTMB tape per call (9 io-yft tapes in the article). Move them onto opal_report() or plain-R trajectories, or reuse the cached runtime.
* Stages 7, 11a and 11b (#342 Gemini DQ3): plots assume one B0, one spawning trajectory and an unpartitioned age axis; partitions, pools and areas need faceting, as plot.opal_data() does by sex.

## From the user's lanczosRTMB note (2026-10-13), routed 2026-12-18
* 1b engine: keep the joint NLL a pure function of one parameter vector with a standard `random =` (no closure state or DataEval side effects), so alternative Laplace wrappers (lanczosRTMB) can wrap an opal object. Check in the 1b engine design and the handover review part 2.
* 1b, after the new dimensionality exists: head-to-head of TMB Laplace against lanczosRTMB on an RE block TMB can barely handle (e.g. AR1 age x step selectivity devs). Candidate for #340 Part B or its own issue.
* #340 Part A: the overnight measurement records nnz(H)/n^2 and fn/MakeADFun time and memory with and without random (prototypes/io-yft-re-mcmc).
* #340 Part A (measured 2026-12-18): RTMB's default `tmbad.sparse_hessian_compress = 0` makes the io-yft RE build fail (bad_alloc above 12.8 GB); `= 1` builds in 22 s at ~1 GB. opal should set it (scoped, restored afterwards) when `random` is non-empty, with a test; check whether it changes results or fixed-effect builds. Mechanism (TMBad SpJacFun): per-row reverse sweeps are replaced by one atomic weighted-Jacobian-row function per block of consecutive rows; exact, not approximate. Experimental per TMB NEWS (improved in 1.9.18); global per DLL, so set it scoped. Checks: identity against compress 0 on a small model, Hessian evaluation time, fixed-effect builds unaffected, sdreport and SparseNUTS, TMB version pinned in renv.lock. Also a contender in the 1b lanczosRTMB head-to-head.
* 1b engine: dynamics-tape size is the other side of RE and MCMC cost (each Hessian row and each NUTS gradient scales with it). The #340 Part A tape breakdown and waste list go to the 1b engine design and the handover review part 2.

## From the #337b pre-PR review (2026-12-18)
* D1: exported natural/engine selectivity conversion (e.g. opal_selectivity_natural() and its inverse, or priors(scale = "engine")): needed by #320's converters and the developer article. Route to #320 (decide there; user decision in the morning summary). User decision 2026-12-18: keep internal for now; decide in #320 if the converters need engine-scale conversion (prefer an exported pair over scale = "engine").
* D2: meaning of `share` for natural-unit selectivity (equal written values vs equal engine slot); 1a ruling: error across slot kinds or grids. Revisit with time-varying selectivity (versions, deviations on named slots) in 1b.
* D3: slot = takes one value per slot name; per-version values need one call per version. Verb ergonomics item for the 1b verbs review.
* D4: opal_estimates() should take forms and grids from the fit once #342's metadata is on opal_obj (cfg optional). Follow-up after #342 merges (with the other #342-dependent 337 items).

## From the engine-options review of #340 Part A (Fable, 2026-12-18; claude/opal-milestone-1-engine-review f3b50b7)
* #340 Part A plan: compress flag scoped when random is non-empty (rank 1); penalised fit first plus outer scaling by its covariance (rank 2, 79 -> 7 min); inner solve reusing the Hessian factor (rank 3, -> 4.5 min; TMB internals, equality test and fallback); quick Schur-complement SEs (rank 8); diagnose the 3.8 h default-start failure; run the fast driver on EPO bigeye and NPO swordfish; bounds and adapt_delta in NUTS.
* 1a follow-ups (new issue candidates): no free selectivity for fleets with few or no composition samples, with a setup message (rank 4); opal_mcmc() defaults: dense metric from the fit's Hessian, stop instead of the diagonal metric at large size, adapt_delta 0.9 (rank 5); zero-count cells skipped in the Dirichlet-multinomial and multinomial (rank 6, exact); logistic width bounded or informed at the bin scale (rank 7, DESIGN §11).
* 1b engine: matrix-product fishery sums, parameter-free work before the loop, per-step collection instead of element-wise [<- (rank 9, benchmark first); variance profiles over penalised fits as the fallback beyond ~1000 coupled random effects (rank 10); the cheap multi-region timing experiment (build, gradient, Hessian taping, one Hessian at two n) before committing to Laplace at 1b sizes; keep the joint NLL a pure function of one parameter vector (needed by the fast inner solve too).
* From Gemini on PR 345 (2026-12-18): DQ2 parametric selectivity deviations on named slots (stage 5; with D2); DQ3 1b engine priors on each row's transform shift lp_prior by a grid constant (record in the 1b objective-equivalence checks); DQ1 partition offset rows, handled in PR 345 if cheap, else stage 11a.
* Recruitment bias adjustment (user, 2026-12-18, after Methot and Taylor 2011): the SS3-style bias_adj_y ramp is a penalised-ML correction; with random rdev (Laplace) or MCMC the full adjustment (1 in every year) applies. opal applies bias_adj_y in get_recruitment() regardless of the estimation mode. Being measured in the engine-validation run (task 5). Route to #340 Part A: opal sets (or warns about) bias_adj_y = 1 when rdev is random or when sampling.
* From Gemini on the engine study (2026-12-18; prototypes/io-yft-re-mcmc/gemini-engine-review.md): 1a follow-up bugs: posfun value discarded in do_dynamics()/get_harvest_rate() (harvest rate > 1, negative numbers); opal_attach_fit() discards converged random-effect modes. #340 Part A: mode-aware bias_adj_y and a Methot-Taylor ramp helper for penalised fits; diagonal outer scaling with a two-step warm start (fixed effects and penalised rdev modes); opal_mcmc dense metric vs bounds design; terminal rdev with no data. 1b: state-space (log N, log F) for sparse Hessians; reduced-rank bases for 2D selectivity and movement deviations; CPUE centring and the meaning of log_cpue_q; parallel Hessian columns and sdreport; time budgets including sdreport.
* MCMC bounds (user, 2026-12-18): no optimiser bounds in MCMC; opal_mcmc() drops them by default, requires a proper prior on every sampled parameter (classed error otherwise; opt-in truncation), keeps only bounds declared as part of a prior, and reports the share of draws outside the fit's bounds. Depends on the posfun cap fix and a bin-scale prior on logistic widths. Issue draft by the engine study.
