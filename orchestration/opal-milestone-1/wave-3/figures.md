# Wave 3 figures (collected 2026-12-22; read only)

## Method and limits
* Cost per session is `get_session` `external_metadata.usage.cost_usd`, NOT the newest result event's `total_cost_usd` (result events are ~5k tokens each). `list_events` was read for 12 sessions, compared in 1c. Most differ by under 2%, but the #342 worker differs by 10% (18.26 v 16.58) and the #320 simulations worker by far more (0.29 v 0.96, result event probably older than the last work).
* Model is `configured_model` / `last_served_model`; earlier models used in a session are not listed (result events show some sessions used more than one version).
* Sessions: all children of session_01DnfY2KFsN352tQp3kpf3R6 created from 2026-12-17 on (60), plus the monitor (created 12-14) and the orchestrator (12-13); those two cover their whole life, not only wave 3. The 0.2.4 and 1b orchestrators were still running. Sessions they made themselves (or in-container subagents) are not listed separately.
* Severity counts are those of each source's own report. "Not used" means no such review ran.

## 1a. Cost by role
| Role | Sessions | USD (computed) |
|---|---|---|
| worker (PR code/spec) | 10 | 148.82 |
| spec test author | 1 | 3.76 |
| pre-PR reviewer | 11 | 99.64 |
| round-2 reviewer (incl. #341 independent) | 7 | 67.56 |
| other review (usability, handover; Fable) | 2 | 57.48 |
| monitor (since 12-14) | 1 | 14.38 |
| study / prototype / #320 replication | 26 | 134.41 |
| sub-orchestrator (engine study, 0.2.4, 1b) | 3 | 382.53 |
| orchestrator (since 12-13) | 1 | 553.33 |
| **All** | 62 | 1461.91 |

## 1b. Cost by PR (wave 3 code PRs)
The #337 worker session did both 345 and 353; it cannot be split.

| PR | Worker | Test author | Pre-PR | Round-2 | Total (computed) |
|---|---|---|---|---|---|
| #337 spec (PR 343, doc) | 4.35 | none | 5.67 | none | 10.02 |
| #337 (PRs 345 + 353) | 47.37 | none | 19.22 | 23.51 | 90.09 |
| #338 (PR 346) | 15.74 | 3.76 | 10.80 | 11.63 | 41.93 |
| #342 (PR 344) | 16.58 | none | 12.91 | 5.65 | 35.14 |
| #347 (PR 354) | 13.22 | none | 8.02 | 13.35 | 34.60 |
| #350 (PR 355) | 6.03 | none | 7.20 | 7.10 | 20.33 |
| **Code PRs (excl. 343)** | 98.94 | 3.76 | 58.15 | 61.24 | 222.09 |

## 1c. Cross-check of the two cost sources
| Session | total_cost_usd (newest result event) | get_session cost_usd | Models in the result event |
|---|---|---|---|
| KJPB (opal #350 round 2 (Opus stand-in for Gemini)) | 7.20 | 7.10 | claude-opus-5-5 |
| FHKp (opal #347 round 2 (Opus stand-in for Gemini)) | 13.46 | 13.35 | claude-opus-5-5, claude-opus-5-6 |
| HCgp (opal #337 follow-up round 2 (Opus stand-in for Gemini)) | 8.98 | 8.88 | claude-opus-5-5 |
| Jxy8 (Worker: opal #350 attach retry) | 6.11 | 6.03 | claude-sonnet-5-5, claude-sonnet-5-6 |
| Ffgy (Worker: opal #347 setup and start messages) | 13.34 | 13.22 | claude-sonnet-5-5, claude-sonnet-5-6 |
| Hqz (Worker: opal #337 step (b) selectivity in natural units) | 47.88 | 47.37 | claude-sonnet-5-5 |
| FUod (Reviewer: opal #350 attach retry pre-PR (v2)) | 7.20 | 7.20 | claude-opus-5-5 |
| H9Gw (Reviewer: opal #347 setup and start messages pre-PR (v2)) | 8.08 | 8.02 | claude-opus-5-5 |
| G9rd (Reviewer: opal #337 follow-up pre-PR (v2)) | 7.40 | 7.35 | claude-opus-5-5 |
| HBSf (Worker: opal #320 replication simulations) | 0.29 | 0.96 | claude-sonnet-5-5 |
| HXJG (Worker: opal #342 plots for configured models) | 18.26 | 16.58 | claude-haiku-5-5, claude-sonnet-5-5 |
| KS7G (Worker: opal milestone 1 cleanup PR (#338 + backlog)) | 16.01 | 15.74 | claude-sonnet-5-5 |

## 1d. Every session
| Session | Created (UTC) | Role | Model (configured / last served) | USD | Title |
|---|---|---|---|---|---|
| session_01DnfY2KFsN352tQp3kpf3R6 | 2026-12-13T22:54 | orchestrator (since 12-13) | opus / claude-opus-5-6 | 553.33 | Orchestrator: opal milestone 1 (wave 3) |
| session_01DnfY2K8qhV7FW5aBpM1MVE | 2026-12-14T07:04 | monitor (since 12-14) | haiku / claude-haiku-5-5 | 14.38 | Worker: opal milestone 1; PR monitor |
| session_01DnfY2JJkyA3jQq5KrmRS5y | 2026-12-17T07:00 | worker (PR code/spec) | sonnet / claude-sonnet-5-5 | 21.82 | Worker: opal #248 IO yellowfin vignette |
| session_01DnfY2HMqk1p3XkmEPzqubG | 2026-12-17T08:08 | worker (PR code/spec) | sonnet / claude-sonnet-5-5 | 10.58 | Worker: opal #319 R-side benchmarks |
| session_01DnfY2H2196HNufQwxcwm8c | 2026-12-17T08:27 | worker (PR code/spec) | sonnet / claude-sonnet-5-5 | 3.77 | Worker: opal #329 test-time report |
| session_01DnfY2Hm11cSkmF1fBRKwBr | 2026-12-17T09:40 | pre-PR reviewer | opus / claude-opus-5-5 | 12.26 | Reviewer: opal #248 IO yellowfin vignette (b36da9d) |
| session_01DnfY2Hd1YveXBwYS4D2NKE | 2026-12-17T10:04 | pre-PR reviewer | opus / claude-opus-5-5 | 6.46 | Reviewer: opal #329 test-time report (e7a196b) |
| session_01DnfY2HXNyRrRwtY4gHVtiz | 2026-12-17T10:08 | pre-PR reviewer | opus / claude-opus-5-5 | 7.81 | Reviewer: opal #319 R-side benchmarks (b4c84fb) |
| session_01DnfY2JHAEnT6hviBrwcqjr | 2026-12-17T18:46 | other review (usability, handover; Fable) | fable / claude-fable-5-2 | 9.49 | #248 usability review (Fable) |
| session_01DnfY2HJpBCPXJhrQx4tfs8 | 2026-12-17T20:22 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 2.47 | Prototype: derived-quantity uncertainty (io-yft) |
| session_01DnfY2HY4tW3UFg8Wgmo6De | 2026-12-17T22:20 | worker (PR code/spec) | sonnet / claude-sonnet-5-5 | 9.35 | Worker: opal #336 verb gaps and setup defects |
| session_01DnfY2ExtJEDeXrB1rWHT3g | 2026-12-17T23:02 | pre-PR reviewer | opus / claude-opus-5-5 | 9.30 | Reviewer: opal #336 verb gaps (0df7835) |
| session_01DnfY2HXJGEey4X4AFS6eyr | 2026-12-18T00:48 | worker (PR code/spec) | sonnet / claude-sonnet-5-5 | 16.58 | Worker: opal #342 plots for configured models |
| session_01DnfY2GgV8ZAbSD7dtLTyZS | 2026-12-18T01:38 | worker (PR code/spec) | sonnet / claude-sonnet-5-5 | 4.35 | Worker: opal #337 selectivity spec addendum |
| session_01DnfY2GEJnLSePCEvmozpAQ | 2026-12-18T01:48 | pre-PR reviewer | opus / claude-opus-5-5 | 5.67 | Reviewer: opal #337 selectivity spec (c17a0c8) |
| session_01DnfY2FUwKcPzhZdVneWjqJ | 2026-12-18T02:42 | round-2 reviewer (incl. #341 independent) | opus / claude-opus-5-5 | 6.33 | Independent review: PR 341 (#336) round 2 |
| session_01DnfY2GG2U3hU18znjwx9Lq | 2026-12-18T04:10 | pre-PR reviewer | opus / claude-opus-5-5 | 12.91 | Reviewer (v2 template): opal #342 plots (b681e07) |
| session_01DnfY2HqzAMMrujJbtmLMiM | 2026-12-18T05:55 | worker (PR code/spec) | sonnet / claude-sonnet-5-5 | 47.37 | Worker: opal #337 step (b) selectivity in natural units |
| session_01DnfY2KS7Gaei9BWqHi64q2 | 2026-12-18T08:11 | worker (PR code/spec) | sonnet / claude-sonnet-5-5 | 15.74 | Worker: opal milestone 1 cleanup PR (#338 + backlog) |
| session_01DnfY2J9bKY7Hy3FY7tZYgH | 2026-12-18T08:14 | spec test author | sonnet / claude-sonnet-5-5 | 3.76 | opal 338 cleanup: spec test author |
| session_01DnfY2GU4mG5Cg5Ua5XMVY3 | 2026-12-18T08:20 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 7.19 | opal #340 Part A: io-yft RE and MCMC measurement |
| session_01DnfY2FsthnWH96V2EmPS5k | 2026-12-18T08:28 | pre-PR reviewer | opus / claude-opus-5-5 | 11.87 | opal #337b pre-PR review (v2) |
| session_01DnfY2FXKw8u51bGb7K9B5Y | 2026-12-18T11:08 | pre-PR reviewer | opus / claude-opus-5-5 | 10.80 | opal cleanup PR (338) pre-PR review (v2) |
| session_01DnfY2FcHqjPqQ5sqbWQtnb | 2026-12-18T12:01 | round-2 reviewer (incl. #341 independent) | opus / claude-opus-5-5 | 14.63 | opal #337b round 2 (Opus stand-in for Gemini) |
| session_01DnfY2GVsf3NFNWgFqEnYgG | 2026-12-18T12:30 | round-2 reviewer (incl. #341 independent) | opus / claude-opus-5-5 | 5.65 | opal #342 round 2 (Opus stand-in for Gemini) |
| session_01DnfY2G5MGwFZNXGkHGA2uW | 2026-12-18T13:30 | round-2 reviewer (incl. #341 independent) | opus / claude-opus-5-5 | 11.63 | opal cleanup (338) round 2 (Opus stand-in for Gemini) |
| session_01DnfY2FfN87QW6UVTt7c83r | 2026-12-18T14:24 | study / prototype / #320 replication | claude-fable-5-2 / claude-fable-5-2 | 9.95 | opal engine-options review (RE and MCMC at io-yft size) |
| session_01DnfY2JeAHcsgtKNMgd4Dmu | 2026-12-18T16:02 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 0.84 | opal engine-review validation (other models, MCMC defaults, zero cells) |
| session_01DnfY2J5J6dvSoQcfPPtUSm | 2026-12-18T19:58 | sub-orchestrator (engine study, 0.2.4, 1b) | opus / claude-opus-5-5 | 88.95 | Orchestrator: opal engine study (RE, MCMC, engine) |
| session_01DnfY2GHXWBceR65M7sXMQo | 2026-12-18T22:09 | other review (usability, handover; Fable) | claude-fable-5-2 / claude-fable-5-2 | 47.98 | opal milestone 1 handover review (Fable) |
| session_01DnfY2FfgyXEBoaCxgjjhvx | 2026-12-18T22:51 | worker (PR code/spec) | sonnet / claude-sonnet-5-6 | 13.22 | Worker: opal #347 setup and start messages |
| session_01DnfY2GXc614e55fggV2r9X | 2026-12-18T22:51 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 2.07 | Worker: opal #320 replication io-yft |
| session_01DnfY2J23eVPFwSkqxF6GW5 | 2026-12-18T22:51 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 1.65 | Worker: opal #320 replication npo-swo |
| session_01DnfY2EuZ8ZbtnH8aDeq5n6 | 2026-12-18T22:58 | study / prototype / #320 replication | opus / claude-opus-5-5 | 8.81 | Reviewer R: independent engine-study review |
| session_01DnfY2FhKhfTtXFJAQGmLPR | 2026-12-18T23:03 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 2.29 | Worker: opal #320 replication epo-bet |
| session_01DnfY2Fp2mXdqJSbuJf4jbd | 2026-12-18T23:03 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 3.07 | Worker: opal #320 replication swpo-alb |
| session_01DnfY2G9rdSprHxNDMqYwNB | 2026-12-18T23:12 | pre-PR reviewer | opus / claude-opus-5-5 | 7.35 | Reviewer: opal #337 follow-up pre-PR (v2) |
| session_01DnfY2HBSfYSPQbqDwWtMgS | 2026-12-18T23:14 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 0.96 | Worker: opal #320 replication simulations |
| session_01DnfY2Jxy8bEN2smM2AWUFD | 2026-12-18T23:25 | worker (PR code/spec) | sonnet / claude-sonnet-5-6 | 6.03 | Worker: opal #350 attach retry |
| session_01DnfY2KXdu5xkKsQPCgWUvz | 2026-12-18T23:44 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 2.31 | Worker S: synthetic Laplace scaling run (opal engine study) |
| session_01DnfY2H9GwJ3GMXmYcyyknX | 2026-12-19T00:08 | pre-PR reviewer | opus / claude-opus-5-5 | 8.02 | Reviewer: opal #347 setup and start messages pre-PR (v2) |
| session_01DnfY2FUodXJdx4f5kwGpwZ | 2026-12-19T00:50 | pre-PR reviewer | opus / claude-opus-5-5 | 7.20 | Reviewer: opal #350 attach retry pre-PR (v2) |
| session_01DnfY2HCgpf99dhRRafto6u | 2026-12-19T01:14 | round-2 reviewer (incl. #341 independent) | opus / claude-opus-5-5 | 8.88 | opal #337 follow-up round 2 (Opus stand-in for Gemini) |
| session_01DnfY2FHKphLkkm9Pz9gL2C | 2026-12-19T02:25 | round-2 reviewer (incl. #341 independent) | opus / claude-opus-5-6 | 13.35 | opal #347 round 2 (Opus stand-in for Gemini) |
| session_01DnfY2KJPBBnhgmaQZcSGED | 2026-12-19T02:44 | round-2 reviewer (incl. #341 independent) | opus / claude-opus-5-5 | 7.10 | opal #350 round 2 (Opus stand-in for Gemini) |
| session_01DnfY2JJ7Y5rQKUX5KKvMsD | 2026-12-19T05:41 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 6.87 | Worker P1: reduced-rank recruitment basis (engine study) |
| session_01DnfY2H2RSTZez5n91XzgeC | 2026-12-19T05:41 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 3.39 | Worker P2: state-space prototype (engine study) |
| session_01DnfY2FR4eaPNE4pnKPjJAW | 2026-12-19T05:45 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 13.27 | Worker P3: tape diet and WCPO convergence (engine study) |
| session_01DnfY2HfV8dQjpbb4CXRucw | 2026-12-19T07:38 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 1.31 | Worker P4: WCPO bigeye MCMC pilot (engine study) |
| session_01DnfY2K7EDXTNLeS3cpvVYz | 2026-12-19T10:53 | study / prototype / #320 replication | fable / claude-fable-5-2 | 6.99 | Fable: engine study final synthesis |
| session_01DnfY2K3RXEoFxBEg8s8jFe | 2026-12-19T11:01 | study / prototype / #320 replication | opus / claude-opus-5-5 | 9.58 | Opus fact-check: engine study final synthesis |
| session_01DnfY2HpUryoYE5DpuHPCzz | 2026-12-19T20:46 | study / prototype / #320 replication | fable / claude-fable-5-2 | 3.62 | Fable: engine study plan-first revision |
| session_01DnfY2KY8ujNPKTRc6huGP4 | 2026-12-20T00:07 | study / prototype / #320 replication | opus / claude-opus-5-5 | 6.03 | Phase 3 K: opal engine prototype contract and base (Opus) |
| session_01DnfY2KWsXD4yng3sV1RyJ2 | 2026-12-20T01:00 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 6.20 | Phase 3 A: state-space module in opal |
| session_01DnfY2JHiinVj5iPEtMEJRR | 2026-12-20T01:00 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 4.21 | Phase 3 B: catch and harvest-cap modules in opal |
| session_01DnfY2H2RBt2vxSsa9LFuPm | 2026-12-20T01:00 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 3.75 | Phase 3 C: lean likelihood and dynamics modules in opal |
| session_01DnfY2JtSGaFBDvEHX9qnNq | 2026-12-20T01:09 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 1.41 | Phase 3 E: operator-style event walk in opal |
| session_01DnfY2Ha9uN8hoX1CthqgX1 | 2026-12-20T04:49 | study / prototype / #320 replication | opus / claude-opus-5-5 | 18.50 | Phase 3 D: integration and compatibility matrix (Opus) |
| session_01DnfY2GdjBR7bGLs84YJrLf | 2026-12-20T08:21 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 5.80 | Phase 3 F: lean Baranov, unfished kept, per-step selectivity |
| session_01DnfY2H6mdLA8YiKnDpdLYg | 2026-12-20T08:21 | study / prototype / #320 replication | sonnet / claude-sonnet-5-5 | 1.87 | Phase 3 T: end-to-end fit timings |
| session_01DnfY2JqmnMX5ckE6WEs1Fo | 2026-12-22T05:37 | sub-orchestrator (engine study, 0.2.4, 1b) | opus / claude-opus-5-6 | 184.89 | Orchestrator: opal 0.2.4 maintenance |
| session_01DnfY2HxAj7oAisPXT19tb8 | 2026-12-22T05:37 | sub-orchestrator (engine study, 0.2.4, 1b) | opus / claude-opus-5-6 | 108.69 | Orchestrator: opal stage 1b step 1 (specification) |

## 3. Findings by source (blocking B / should-fix S)
| PR | Spec test author | Pre-PR reviewer | Round-2 Opus | Gemini | CI | User |
|---|---|---|---|---|---|---|
| 343 (#337 spec) | not used | 0B/7S | not used | 5B/7S | 1 failure (catalogue test) | 0 found (answered 5 open questions) |
| 345 (#337b) | not used | 0B/7S (+1 docs S in fix check) | 0B/3S | 3B/4S | none recorded (green) | none recorded |
| 353 (#337 follow-up) | not used | 0B/4S | 1B/0S | 1B/4S | none recorded | none recorded |
| 346 (#338) | 0 code bugs; 2 design errors before implementation | 0B/5S | 0B/3S (+1 S in Gemini fix check) | 2B/4S | none recorded | none recorded |
| 344 (#342) | not used | 1B/3S (+later S in fix checks) | 0B/1S (+1 S in fix check) | 3B/7S | 1 failure (memory) | CPUE y-axis wrong; label, colour and line style points (no severity) |
| 354 (#347) | not used | 4B/4S at 5ab39f62 (3B at 5cc4bbed) | 0B/2S | 1B/7S | 1 failure (memory) | found the CI failure |
| 355 (#350) | not used | 0B/4S | 0B/2S | 0B/4S | none recorded | none recorded |
| 371 (#307) | 12 failing tests: 0 bugs (a), 2 test errors (b), 10 for orchestrator ruling (c) | 0B/5S | not used | 1B/3S | not found | Windows run: 0 failures |
| 370 (#356/#358) | 0 failing | 0B/3S | not used | 0B/3S | not found | not found |
| 372 (#357/#349) | 0 failing (#349 only; #357 had no spec tests) | 0B/4S | not used | 1B/3S | not found | not found |
| 374 (#359/#368) | 2 bugs (3 failing tests, #368) | 0B/3S | not used | 3B/5S | not found | not found |

Sources (under orchestration/; `M1`=opal-milestone-1/prs, `M4`=opal-0.2.4-maintenance/prs on origin/claude/opal-0.2.4-orchestrator, `S1b`=opal-stage-1b/prs on origin/claude/opal-stage-1b-orchestrator; M1 review files from origin/main, M1 gemini files from the local orchestrator branch):
* 343: `M1/337-selectivity-natural-units/review.md`; STATUS.md "#337 spec review: 0 blocking, 7 should-fix"; `gemini-review.md`; STATUS "Gemini on PR 343 ...: 5 blocking, 7 should-fix"; STATUS "PR 343 CI failure: asked the monitor" and "CI fixed via the 'from stage 1a' marker".
* 345: `M1/337-selectivity-impl/review.md` "0 blocking, 7 should-fix"; `review-round2.md` "0 blocking, 3 should-fix"; STATUS "Gemini review of PR 345 (54a3d39) landed: 3 blocking ..., 4 should-fix".
* 353: `M1/337-followup/review.md` (S1-S4); `review-round2.md` B1, "Should-fix: None."; `gemini-review.md` B1, S1-S4.
* 346: `M1/338-cleanup/test-reconciliation.md`; `review.md` "0 blocking, 5 should-fix"; `review-round2.md` S1-S3 and "not ready, one should-fix (F1"; `gemini-review.md`; STATUS "2 blocking ..., 4 should-fix".
* 344: `M1/342-plots-configured/review.md` B1, S1-S3; `review-round2.md` S1; `gemini-review.md` B1-B3, S1-S7; STATUS "PR 344 memory gate failed: opaka_build alloc +50.4%"; STATUS "The user found the multi-model CPUE y-axis wrong".
* 354: `M1/347-setup-start-messages/review.md` "4 blocking, 4 should-fix"; `review-round2.md` S1-S2; `gemini-review.md` B1, S1-S7; STATUS "PR 354 CI FAILED on df3bee12".
* 355: `M1/350-attach-retry/review.md` "0 blocking, 4 should-fix"; `review-round2.md` "2 should-fix"; `gemini-review.md` "no blocking ... 4 should-fix".
* 307: `S1b/307-reference-harness/test-reconciliation.md` "(a) 0, (b) 2, (c) 10"; `review.md` "0 blocking, 5 should-fix"; `gemini-review.md` (orchestrator branch) finding 1 Blocking, 2-4 Should-Fix; STATUS "#307 opened as PR 371; Windows check ... 0 failures".
* 356/357/359: `M4/<branch>/review.md` counts line; `gemini-review.md` B*/S* headings; `test-reconciliation.md` "Counts" (359: "Failed on the worker's branch (bugs) | 0 | 3 tests, 2 bugs"; the #356/#358 and #357 files say "Failing: 0").

### Blocking findings a later source caught that earlier ones had missed
* 343, Gemini (pre-PR had 0): B1 no grid, B2 fit outputs unspecified, B3 infinite bounds/clamp, B4 round-off at default bounds, B5 prior types (`gemini-review.md`).
* 345, Gemini: "Gemini found 3 blocking that the v2 pre-PR review (0 blocking) and the Opus stand-in round (0 blocking) missed: all three are entry paths or extreme inputs" (`gemini-review.md`).
* 353, round 2: "B1. The extended overlay test now fails: chunk `r-plot` no longer defines `c2`, `models`, ..." (`review-round2.md`). Gemini, missed by both: "B1. `opal_estimates(fit, cfg)` does not check `dt` or `length_units` against the fit's own record" (`gemini-review.md`).
* 346, Gemini: "Gemini found 2 blocking after the v2 pre-PR review (0 blocking), its fix check, the Opus stand-in round (0 blocking) and its fix check" (`gemini-review.md`).
* 344, Gemini: "Gemini then found 3 more blockers in different classes (units in rendered figures, cross-model calendar alignment, a by_blocks entry path)" (STATUS.md, "v2 pilot comparison for #342").
* 354, Gemini: "B1. `opal_diagnose()` on non-finite starts breaks its return contract under the default Dirichlet-multinomial preset and swallows invalid tolerance arguments". Partly the same area as pre-PR B1/B2, which were fixed before it.
* 355: none.
* 371, Gemini (pre-PR 0): "`utils::install.packages()` in the stand-in child check fails unconditionally on Windows".
* 372, Gemini (pre-PR 0): "B1. `opal_from_legacy()` bypasses `.opal_fill_length_grid()`".
* 374, Gemini (pre-PR 0): B1 "`subscript out of bounds`" on a data list that fits on dev; B2 test fails on Windows R 4.6.2; B3 `opal_fit()` warns before validation.
* 370: none.
* CI: the 344 and 354 memory failures and the 343 catalogue failure appear after reviews had passed the branch (for 354: after the Gemini fix check's GO).

## 4. Rounds per PR
Start = worker session created (for 353: the STATUS "22:10" hand-over to the #337 worker). Merge = merge-commit time on upstream `dev` (read-only clone). Days and round counts are computed; a "round" is one batch of changes after "ready for review" (review, Gemini, CI fixes; rebases excluded), counted from STATUS.md, so it depends on how batches are split there.

| PR | Start (UTC) | Merged (UTC) | Days | Rounds | What the rounds were |
|---|---|---|---|---|---|
| 343 | 12-18 01:39 | 12-18 05:53 | 0.18 | 2 (+2 text touch-ups) | pre-PR, Gemini |
| 345 | 12-18 05:55 | 12-18 22:06 | 0.67 | 6 | pre-PR, docs, round 2, its tests, Gemini, Gemini fix check |
| 353 | 12-18 22:10 | 12-22 16:00 | 3.74 | 3 | pre-PR, round 2, Gemini |
| 346 | 12-18 08:11 | 12-18 23:26 | 0.64 | 6 | pre-PR, docs, round 2, text, Gemini, Gemini fix check |
| 344 | 12-18 00:49 | 12-18 17:15 | 0.69 | 9 | pre-PR, fix check F1, Gemini+memory, fix checks 3, 4, 5, round 2, its fix check, test time |
| 354 | 12-18 22:51 | 12-22 19:56 | 3.88 | 7 | pre-PR, docs, round 2, its fix check, Gemini, its fix check, CI memory |
| 355 | 12-18 23:25 | 12-22 16:04 | 3.69 | 5 | pre-PR, round 2, its test fix, Gemini, its test gaps |
| 371, 370, 372, 374 | | not merged at fetch | | not counted | |

Most of the 3.7-3.9 days of 353-355 was waiting for the user and the one-at-a-time Gemini slot over the weekend (STATUS: "Reviews complete; waits for the user to open"; "Gemini is manual and one slot at a time").

## 5. Problems a rule could prevent (STATUS.md line numbers)
| Line | What went wrong | Log text |
|---|---|---|
| 910 | CI failure missed; found by the user | "PR 354 CI FAILED on df3bee12 (memory job; seen by the USER, missed by me) ... Rule: after moving a PR branch, read its CI to the end before calling it ready." |
| 622 | Memory gate failed after review had passed | "PR 344 memory gate failed: opaka_build alloc +50.4%, io_yft_build +21.6%" |
| 599 | Spec PR failed CI (catalogue) | "CI fixed via the 'from stage 1a' marker on the new §9.4 ids" |
| 679 | Monitor could not report | "its send_message is stuck on a permission prompt for the user" |
| 768 | Broken extended test passed a fix check | "Lesson: fix checks must run the extended tier for touched article tests." |
| 596 | Plot error reached the user | "The user found the multi-model CPUE y-axis wrong" |
| 899 | A review fix introduced a defect | "PR 354 fix check NO-GO: option leak in the S4 fix" |
| 569 | Wrong statement about access | "the orchestrator session CAN push to the fork; the earlier 'no push access' note was wrong." |
| 884 | Undecided item written as decided | "I first wrote it into DESIGN as decided and corrected that." |
| 923 | Wrong table given | "Correction: my earlier table was for scaled-down samples, not for real samples of 5 fish." |
| 926 | Wrong claim to the user | "My \"separate whole-fish version\" was wrong for simulation." |
| 957 | Wrong figure | "Correction: B0 with paired deviations is 6.2% too high, not 1.8%." |
| 864 | Rule left out of briefs | "the kickoffs had omitted them (and said Opus workers)" (two-worker tests) |
| 871 | Records not kept | "devlog had no entry for #320 replication, the handover review/1b decisions or the new schedule" |
| 721 | Brief never pushed (gitignored); reviewer blocked | "Lesson: check git status --ignored after writing a file in a new folder." |
| 454 | R install rerun as full build | "it switched the sandbox checkout to the orchestrator branch ... 3 s after starting the install in the background" |
| 633, 699, 748, 900 | Conflicts between parallel PRs (rebases) | "conflicts in opal-setup.R and the catalogue test"; "conflict only in .opal_model_input()"; "conflict was docs only"; "353 x 354: one CONFIG-SPEC conflict" |
| 947 | Command for the user failed | "Rscript is not on the PATH of the user's Git Bash" |
| 853 | Delete refused to the session | "Session push to delete refused (HTTP 403; fork writes need the N-DucharmeBarth account)" |

## Also observed
* README "Two-worker tests (pilot on the cleanup PR, then for code PRs with a spec)": among this orchestrator's sessions only one is a spec test author (#338). None for #337b, #342, #347 or #350; whether each counted as "a code PR with a spec" was not found. The 0.2.4 and #307 PRs have reconciliation files.
