# opal milestone 1: status

Brief: `README.md`. Branch `claude/opal-milestone-1-orchestrator`.

## Milestone tracker

Milestone "Configuration contract and stage 1a" (due 2027-02-26): https://github.com/N-DucharmeBarth-NOAA/opal/milestone/1 ; "0.2.1 maintenance": milestone/2 (#220-#222, #224-#227, #232).

| Key | Issue | State | Depends on | Ready for a worker | Design note |
|---|---|---|---|---|---|
| D1 | #233 | **closed by #250** | - | - | §7 population structure; proposal: flattened partition axis from 1b |
| D2 | #234 | **closed by #250** | D1 | - | §7 data types; reserve as schema entries rejected by setup |
| D3 | #235 | **closed by #250** | - | - | §6 inv. 8, §7 time; no design-doc proposal, orchestrator suggestions given |
| D4 | #236 | **closed by #250** | - | - | §6 inv. 7; schedule only, 1a schema accepts all catch methods |
| W0 | #237 | **closed by #251** | D1-D3 | yes (on proposals) | the contract later items are checked against |
| W1 | #238 | **in review** (238-opal-data @ 5269236) | W0 | started | inv. 8; fits |
| W2 | #239 | draft | W1 | no | §7 time (dt a setting); fits |
| W3 | #240 | draft | W2 | no | §9 weights/lambdas; partition-group rows |
| W4 | #241 | draft | W2 | no | §5.5/§7 versions plus a map from the start |
| W5 | #242 | draft | W3, W4 | no | inv. 4, 5; no contract bump |
| W6 | #243 | draft | W5 | no | principle 3; inv. 2, 9 |
| W7 | #244 | draft | W3, W4 | no | inv. 10; §11 verb naming question |
| W8 | #245 | draft | W0, W4 | no | inv. 9; deprecate integer inputs one release |
| W10 | #246 | draft | W3, W4 | no | principle 3; defaults are table rows; per fleet and partition group |
| W11 | #247 | draft | W1 | no | inv. 8; no converter in 1a |
| W9 | #248 | draft | W5-W7, W10, W11 | no | inv. 12; IO yellowfin vignette, part 2 identical to C2 |

Maintenance milestone "0.2.1 maintenance": #220-#222, #224-#227 (not tracked here).

## Follow-ups (not started)

* (handed off 2026-12-10 to Orchestrator: opal catch-method research) Baranov under MCMC: short NUTS run (shark-like, prototype engine) with Baranov k = 3 versus Pope; divergences, Newton residuals at visited points, Newton at 2-3x catch (`decisions-overview.md`, "Baranov and MCMC").

## Log
* 2026-12-10: brief written by the design-doc orchestrator; orchestrator session started.
* 2026-12-10: orchestrator read CLAUDE.md, devlog, ORCHESTRATION.md, DESIGN.md (§2-8, 11) and the brief. Started reader `Worker: opal milestone 1; upstream inventory` (haiku, session_01DnfY2JNibhpumGoEpNWPEC, source_url upstream).
* 2026-12-10: inventory received (`inventory.md`), reader archived. Proposal sent to the user (`proposal.md`); waiting for the milestone choice and decisions. User rule recorded in README: workers autonomous, all requests via the orchestrator.
* 2026-12-10: user chose A, decisions as issues, labels decision + stage: 1a, one issue per PR, separate 0.2.1 maintenance milestone, §8.2 extras deferred. Drafts and `create-milestone-1.sh` written (dry-run with a fake gh: numbering and cross-reference pass OK). Waiting for the user to run it and paste the numbers.
* 2026-12-10: user decided D2 (partitions only) and D4 (continuous-F prototype by April); D3 being fleshed out (`d3-calendar-timing.md`: fractions of dt, month midpoints, season-to-month table; 7 sub-choices open); D1 open, user wants it explained. Script not yet run.
* 2026-12-10: started `Worker: opal milestone 1; partition-axis prototype` (opus, session_01DnfY2HTnfqkGpYHFvV1oyA, branch claude/opal-milestone-1-partition-prototype): forms A/F/D and time-in-state S0/S1/S2 (brief in prototypes/partition-axis/). D1 waits for its report.
* 2026-12-10: D3 partly answered (season table default+message; coarse data equal split); fine-data and four defaults under discussion.
* 2026-12-10: D3 decided (one pulse default, monthly pulses optional; compositions at observation time; year_start_month, point observations, ties records-before-catch, exact fractions). Only D1 open, waiting for the prototype.
* 2026-12-10: composition rule settled: snapshot (sel x N at observation time, lengths then) by default; catch-weighted default where a composition covers several pulses or continuous F; option per fishery. DESIGN.md PR to reword §3 blue shark and §5.6.
* 2026-12-10: form H (flat groups x separate area, SS3 layout) added to the prototype by message; user adopts H only for a clear computational benefit. decisions-overview.md written (SS3 comparison; 3 SS3 points to verify against the manual).
* 2026-12-10: computational implications listed (decisions-overview.md): proposed P2 (biology versions by fraction) and P3 (pulses, Newton); not started, user wants to discuss first. SS3 comparison not yet in the plan, issue drafts or DESIGN.md PR plan.
* 2026-12-10: partition-axis prototype reported (head 53066b9, files copied here; worker archived, ~$2.6): identical tapes for A/F/D and S0/S1/S2; axis free at run time; flat F + state-only S0 recommended. Form H not run (worker restarted after my message; the H message was lost). Evidence added to D1 draft.
* 2026-12-10: D1 decided (flat axis). SS3 comparison: not added (user). W0 on hold until prototyping is done. Prototype 2 (movement, ALK atomic products, P2 fractions, P3 catch) briefed in prototypes/timing-catch/.
* 2026-12-10: started `Worker: opal milestone 1; timing and catch prototype` (opus, session_01DnfY2FH5wF4m6yG5vVAE5o, branch claude/opal-milestone-1-timing-prototype).
* 2026-12-10: part U (sdreport cost by ADREPORT set; history from MVN draws) added to prototype 2 by message (check the worker received it: the first prototype lost a message on restart).
* 2026-12-10: preliminary read of prototype 2 (branch head 247b34b, accuracy and equality only, no timings yet): 68 equality checks pass; P2 exact fractions with year-varying catch months give 280 (shark) / 967 (tuna) biology versions; interpolation from a 1/24 grid gives 7 with SSB error <= 3e-5; snapping gives 6 with SSB error ~1%. P3 Newton k = 3 reaches machine precision (k = 2 ~1e-11, 6e-9 at 1.5x catch). One Pope pulse per step vs Baranov: SSB 2-3% off (10% at 1.5x catch); 4 pulses 0.01-0.6%. Snapshot vs catch-weighted under Baranov: small (comps 1e-5 to 1e-4).
* 2026-12-10: Baranov-under-MCMC test kept as a separate follow-up (user).
* 2026-12-10: started `Worker: opal milestone 1; Baranov MCMC test` (opus, session_01DnfY2Ev3Pt5DMBce2AnCgE, branch claude/opal-milestone-1-baranov-mcmc) overnight at the user's request.
* 2026-12-10: prototype 2 reported (head 4ff34a3, files copied here, worker archived). 68/68 equality. M: movement 1-4% of tape; per-group atomic, scalar sums for age-varying. K: atomic ALK products by default (tape -28 to -68%, gr -7 to -72%). P2: exact stays default; year-varying catch months (967 versions) cost 5.5x gr, 2.2 GB; add "biology on a 1/24 grid interpolated, events exact" setting (7 versions, SSB error 3.5e-5); not plain snapping. P3: Baranov k = 3 (4 for margin), atomic Jacobian; costs 1.5-2x one Pope pulse; Pope pulses do not converge to Baranov (constant catch rate, not constant F); one pulse is the right Pope default; monthly pulses a different model. U: ~0.02-0.06 s per ADREPORTed value; keep 0.2.0's set, per-partition series opt-in; history and its uncertainty via plain-R draws (~0.4 s/draw). Waiting for prototype 3 before the morning message.
* 2026-12-10: user made the IO yellowfin vignette (data prep, setup, configuration with the new interface) the milestone deliverable: W9 rewritten, W10 (data-driven defaults) and W11 (IO yellowfin long tables) added; script now creates 16 issues.
* 2026-12-10: user: MCMC results do not affect milestone 1; interim report requested now, full runs continue (all variants) and go into design for later milestones.
* 2026-12-10: MCMC interim report (head d44f4e5; report.md, results.csv copied here). Baranov k = 3 sound under NUTS (exact at every point, cheapest per ESS with dense metric); infeasible catch is its only failure, fixed by a smooth cap on Newton iterates plus catch penalty (adopt). Pope: same spread, depletion 2.5% lower (catch bias), hides infeasible catch. Estimated F is a different model (hierarchical F prior informs stock size: depletion 0.52 vs 0.43), samples worse; offer as a separate model. Mixing problems come from a weakly identified selectivity in the test model. Pending: pope_4, stan-metric baranov_k3 raw, estf05_c, estf05_nc (two restarted after an 18:40 container restart). For later milestones' design, not milestone 1.
* 2026-12-10: D3 refined: interpolation switch at grid points per step (24·dt+1); piecewise-constant F (Baranov per interval) proposed as the continuous-F monthly option; D3.6 option for lengths at each pulse's time added.
* 2026-12-10: user confirmed the prototype-driven changes (continuous F as planned default, interpolation switch at 24·dt+1, piecewise-constant F option, ADREPORT default, D3.6 length option). D4 and W0 drafts updated. W0 not started (user to confirm).
* 2026-12-10: interpolation grid changed to monthly (user): month midpoints plus step start/end, switch above 12·dt+2. User will create the milestone and issues before W0 starts.
* 2026-12-10: upstream #232 (opal_fit() random-effects re-evaluation on a fresh runtime) read by a haiku reader (archived); added to the 0.2.1 maintenance milestone in the script, label bug. Design note for stage 1b: Laplace inner state must not depend on evaluation history (§5.6 random effects).
* 2026-12-10: #232 reader's send_message was held for the user's approval (service hold on a message quoting an upstream issue body). Rule added to README: worker messages never quote external text; short pointer only.
* 2026-12-10: user created labels, milestones 1 and 2 and issues #233-#248 (D1-D4 = #233-#236, W0-W8 = #237-#245, W10 = #246, W11 = #247, W9 = #248) and the maintenance assignments. Starting the W0 worker.
* 2026-12-10: started `Worker: opal milestone 1; #237 config spec` (opus, session_01DnfY2HmDAm9bvusWvSvfzV; fork branch 237-config-spec; sandbox branch claude/opal-milestone-1-237-config-spec).
* 2026-12-10: started `Worker: opal milestone 1; DESIGN.md decisions` (sonnet, session_01DnfY2GXtCY4TuB8mAFCLSD; fork branch 233-design-decisions; sandbox branch claude/opal-milestone-1-design-decisions). Told W0 not to touch DESIGN.md.
* 2026-12-10: DESIGN.md decisions branch ready (233-design-decisions @ 1fc4e4b on 34e7515; DESIGN.md only, +83/-36); worker reported 5 open questions. Started pre-PR reviewer (sonnet, session_01DnfY2JLd6XSogRj1n7vE5M, review branch claude/opal-milestone-1-design-decisions-review).
* 2026-12-10: no GitHub Project exists; create-project.sh written (opal roadmap: Stage, Type fields; 24 issues).
* 2026-12-10: DESIGN.md review: 0 blocking, 4 should-fix, 5 nits, 3 design questions (review on claude/opal-milestone-1-design-decisions-review). Fixes sent to the worker (should-fix, nits, DQ2, DQ3); DQ1 (default catch method before stage 10) asked of the user.
* 2026-12-10: review fixes applied: 233-design-decisions @ 3e78605 (on 1fc4e4b). Waiting for the user's DQ1 answer (default catch method before stage 10).
* 2026-12-10: W0 early questions answered: legacy record accepted (internal, temporary) plus a recompute-path test; units (engine scale in 1a vs fishery terms) to the user; f = 1 as step boundary after ageing accepted (to add to DESIGN PR §5.2); weights() as S3 method; adapter sources accepted.
* 2026-12-10: project #1 'opal roadmap' created and linked; field 'Type' is reserved by GitHub: script made resumable with 'Kind' instead.
* 2026-12-10: user accepted: default catch method follows the engine (harvest rate in 1a, Pope from stage 6 with biology at the pulse's time, continuous F from stage 10; blue shark sets the continuous-F prototype explicitly); fishery-term units in tables from 1a, adapter converts. Sent to the DESIGN.md worker (final edits incl. §8.1 stage 6 "mid-season biology" slip and §5.2 f = 1) and to W0 (units, default, continuous-F catch-weight biology).
* 2026-12-10: project board handed off to `Orchestrator: opal project board` (sonnet, session_01DnfY2FC2py5pFzHnHhXQe2; brief orchestration/opal-project-board/README.md).
* 2026-12-10: 233-design-decisions final head 5fa0fb7 (base 34e7515 checked); worker archived. Open-PR command sent to the user.
* 2026-12-10: MCMC follow-up handed off to `Orchestrator: opal catch-method research` (opus, session_01DnfY2KGAEkcxj9tCV8cPZ7; brief orchestration/opal-catch-method-research/README.md); MCMC worker redirected to report there. 0.2.1 maintenance milestone on hold (user).
* 2026-12-10: W0 ready: 237-config-spec @ bad2a9d on 34e7515 (dev/CONFIG-SPEC.md ~1090 lines, .Rbuildignore); mapping verified with R; 5 open questions (spec §11). Started pre-PR reviewer (opus, session_01DnfY2K8WMKKXHT5D6q5Vss, branch claude/opal-milestone-1-237-review). W0 worker kept alive as fixer.
* 2026-12-10: #237 review (6980bc0): 2 blocking, 12 should-fix, 8 nits, 5 DQs; all sent to the W0 worker as fixer, incl. DQ1-5 and §11 recommendations (catchability forms estimated/analytic; keep f = 1; legacy f = 1 default in 1a; new-engine spawning fraction -> DESIGN §11 open question at end of wave).
* 2026-12-10: #237 fixes applied: 237-config-spec @ 1bf604c (base 34e7515 checked); selectivity kept in engine slots in 1a (SS3-term conversion not injective; open question for stage 5). Open-PR command sent. Worker kept until PR opened.
* 2026-12-10: user opened PRs #250 and #251 (DESIGN.md decisions and config spec; which is which to confirm). Unknown external PR #249 appeared; reader started (haiku, session_01DnfY2KNppkoYQwA5RvMyHc) to inspect #249 (files, workflows, CI) and #250/#251 checks; findings in its final reply, not in its message.
* 2026-12-10: PR #250 = DESIGN.md decisions (233-design-decisions @ 5fa0fb7), PR #251 = config spec (237-config-spec @ 1bf604c); CI in progress, selftest green on both. External PR #249 (fork LeonidasZhak/opal, branch codex/numeric-elapsed-diagnostics, b19d5b5): 3 files (NEWS.md, R/opal-compare.R, test), fixes #226 with an `.opal_elapsed()` helper; no workflow/script changes; no pull_request_target or workflow_run in opal's workflows; its runs await maintainer approval. Diff read by the orchestrator: correct and harmless. Reader archived.
* 2026-12-10: user merged #250 (DESIGN.md decisions; closes #233-#236) and #251 (dev/CONFIG-SPEC.md; closes #237); closed external #249 (unsolicited AI PR for #226) with a comment. Spec worker archived; project board orchestrator asked to give the Done commands. Next ready: #238 (opal_data()). Wave 0 (decisions, prototypes, spec) complete.
* 2026-12-10: user asked for a CONTRIBUTING note on unsolicited PRs (introduce in Discussions > Introductions first). Done by the orchestrator directly: fork branch contributing-introductions @ aca7bb1 on upstream/dev ea297fd (CONTRIBUTING.md section + table row; PR template reminder, CRLF kept). Open-PR command sent.
* 2026-12-10: #252 (CONTRIBUTING introductions) merged. Clean-up: fork dev fast-forwarded to upstream dev 0016794 (by the orchestrator); fork branches 233-design-decisions, 237-config-spec, contributing-introductions merged but deletion refused (403: needs the N-DucharmeBarth account; user). PR notes, drafts and reviews copied here from worker branches; sandbox DESIGN.md snapshot refreshed from dev; CLAUDE.md pointer and ORCHESTRATION.md §3a lessons updated.
* 2026-12-11: sandbox PR #33 (this branch into main) opened at the user's request. Deleting the six finished worker branches was refused for sessions (git push --delete and the refs API both 403); command given to the user.
* 2026-12-11: wave 1 orchestrator started (session_01DnfY2FbP2Ajsejiv7RyBBd), taking over from the wave 0 orchestrator. Wave 1 plan sent to the user: #238, then #239 + #247, pre-PR review on each; waiting for the go to start #238. Sandbox PR #33 merged and the six worker branches deleted (user); later pushes to this branch need a new sandbox PR when the user asks.
* 2026-12-11: user: go for #238. Started `Worker: opal milestone 1; #238 opal_data()` (opus, session_01DnfY2HtPGgLTWzS4eehUuv; fork branch 238-opal-data; sandbox branch claude/opal-milestone-1-238-opal-data). PR opened by the user once reviewed.
* 2026-12-11: #238 early design questions: classed conditions `opal_<id>` in R/conditions.R; fleets$units NA allowed for fleets without catch; spec additions data_column_type, data_comp_sex; `...` raises data_table_planned; cv stored as sd_log; CONFIG-SPEC over DESIGN §5.7 wording; bundled-data test helper (not exported). Accepted; catch units default "weight" now with a classed message (opal_data_default_units).
* 2026-12-11: #238 ready: 238-opal-data @ 5269236 on 0016794 (one commit); tests 0 failures, R CMD check NOTEs as on dev, pkgdown OK; spec additions data_column_type, data_missing_value, data_comp_sex, data_default_units. Open for #242: catch -1 (MFCL missing code) in wcpo_bet/opal_baseline fleet 12 step 265 is rejected by opal_data(); spec §8.2 to say "positive entries"; legacy record must keep it. Notes on claude/opal-milestone-1-238-opal-data (fa05baa). Started pre-PR reviewer (opus, session_01DnfY2HUnT8fJSaYFpmQR59; branch claude/opal-milestone-1-238-review). Worker kept as fixer.
