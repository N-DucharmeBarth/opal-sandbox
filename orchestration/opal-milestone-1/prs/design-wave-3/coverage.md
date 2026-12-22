# Coverage of decisions in opal's documents (2026-12-22)

Sources: DS = `decisions-summary.md`; RM = milestone 1 `README.md`; ST n = its `STATUS.md`, line n; GR = `gap-routing.md`; HR = `handover-review/report-part2.md`; DA n = `handover-review/design-amendments.md`, entry n; 1b ST = `orchestration/opal-stage-1b/STATUS.md`. All are in opal-sandbox.

DESIGN and CONTRIBUTING are as edited on `design-wave-3`. CONFIG-SPEC is `dev` b69f483b with PRs 353 and 354 taken into account. The last column names a gap in CONFIG-SPEC, whatever the row's destination. Rows that start "Proposal", "Question" or "Candidate" are not lead decisions.

| # | Decision | Source | Date | Where it is now | Destination | Gap in CONFIG-SPEC |
|---|---|---|---|---|---|---|
| 1 | State N[age, p], one flat partition axis (D1) | ST "D1 decided"; DS | 2026-12-10 | DESIGN 5.1, 9 | already in DESIGN |  |
| 2 | No time dimension in the state; history rebuilt after the fit | DS D1 | 2026-12-10 | DESIGN 5.1, 9 (5.1 reworded: the working state is one step) | already in DESIGN |  |
| 3 | Contract v7 reserves partitions only (D2) | ST; DS D2 | 2026-12-10 | DESIGN 9 | already in DESIGN |  |
| 4 | Event fractions are exact, data at month midpoints (D3) | DS D3.1 | 2026-12-10 | DESIGN 5.2, 9 | already in DESIGN |  |
| 5 | Biology interpolated on a monthly grid above 12·dt + 2 versions (replaces 24·dt + 1 of the same day) | ST 68-69 | 2026-12-10 | DESIGN 5.8, 9 | already in DESIGN |  |
| 6 | `year_start_month` default 1; model year named by the year it ends in; equal seasons by default, with a message | DS D3.2-3 | 2026-12-10 | DESIGN 5.2, 9 | already in DESIGN |  |
| 7 | Finer catch is one pulse at the catch-weighted month; monthly pulses optional | DS D3.5 | 2026-12-10 | DESIGN 5.6, 9 | already in DESIGN |  |
| 8 | Compositions are snapshots; catch-weighted over several pulses or continuous F | DS D3.6 | 2026-12-10 | DESIGN 5.6, 9 | already in DESIGN |  |
| 9 | Order of simultaneous events | DS D3.7 | 2026-12-10 | DESIGN 5.2, 9 | already in DESIGN |  |
| 10 | Continuous F: prototype by April, full at stage 10 (D4) | DS D4 | 2026-12-10 | DESIGN 8.3, 9 | already in DESIGN |  |
| 11 | Continuous F is the planned default catch method, 3 Newton steps, smooth cap plus catch penalty; piecewise-constant F option | DS D4; ST 68 | 2026-12-10 | DESIGN 5.6, 9. Kept; whether it stays is in 11 (reviewer proposal) | already in DESIGN |  |
| 12 | Until stage 10 the default catch method follows the engine: harvest rate, then Pope from stage 6; blue shark sets continuous F explicitly | ST 81 | 2026-12-10 | DESIGN 8.3; CONFIG-SPEC 5.13 | already in DESIGN |  |
| 13 | Tables use fishery-term units from stage 1a | ST 81 | 2026-12-10 | DESIGN 9 | already in DESIGN |  |
| 14 | f = 1 is the step boundary after ageing | ST 79, 81 | 2026-12-10 | DESIGN 5.2 | already in DESIGN |  |
| 15 | ADREPORT default is 0.2.0's four series; partitions opt-in | DS | 2026-12-10 | DESIGN 5.7, 9 (cost corrected) | already in DESIGN | App. A still says 0.06 s per value |
| 16 | Atomic age-length-key and Newton-Jacobian products | DS | 2026-12-10 | DESIGN 5.8, 9 | already in DESIGN |  |
| 17 | IO yellowfin vignette is the stage 1a deliverable | ST 64 | 2026-12-10 | CONFIG-SPEC 11 (#248); DESIGN 8.1 progress | already in DESIGN |  |
| 18 | Contributors introduce themselves before a first pull request | ST 91 | 2026-12-10 | CONTRIBUTING "Before your first contribution" | already in CONTRIBUTING |  |
| 19 | Overlapping time resolutions are an error in catch, indices and compositions | ST 102-103 | 2026-12-11 | DESIGN 9 | already in DESIGN |  |
| 20 | `opal_data(<opal_data>)` re-validates | ST 102 | 2026-12-11 | CONFIG-SPEC 9.1 (messages); code (#238) | already in CONFIG-SPEC |  |
| 21 | No `sex` on indices; composition `sex` is a closed set until partitions | ST 102, 105; devlog wave 1 | 2026-12-11 | DESIGN 9 | new in DESIGN |  |
| 22 | Named units; model units cm, kg, 1000s | ST 105, 119 | 2026-12-11 | DESIGN 9; CONFIG-SPEC 5.2 | already in DESIGN |  |
| 23 | Catch units required, no default | ST 119 | 2026-12-11 | DESIGN 9 | already in DESIGN |  |
| 24 | Classed validation messages | design-wave-1 brief | 2026-12-11 | DESIGN 9 | already in DESIGN |  |
| 25 | Observation plots: brand palette, turbo for many, white theme, catch as stacked bars in a common weight unit | ST 115, 120 | 2026-12-11 | code (#256, #255); shared style now in CONTRIBUTING Plots | issue, code or NEWS only |  |
| 26 | A season across the year end is named by the year it ends in; seasons are consecutive months | ST 146 | 2026-12-11 | DESIGN 9; CONFIG-SPEC 3.5 | new in DESIGN |  |
| 27 | Catch rows spanning steps are split by month share; indices and compositions go to the step of their midpoint | ST 147 | 2026-12-11 | DESIGN 9 (row corrected; it said "split equally"); CONFIG-SPEC 4.3 | new in DESIGN |  |
| 28 | `io_yft_obs` keeps SS3's true bin edges and real years 1952-2015 | ST 146, 163 | 2026-12-12 | data docs; CONFIG-SPEC 5.2 (example) | already in CONFIG-SPEC |  |
| 29 | Model length grid from the data or the user; off-grid samples rebinned by default | ST 160-161 | 2026-12-12 | DESIGN 9; CONFIG-SPEC 5.2 | already in DESIGN |  |
| 30 | Zero catch means no catch | ST 165 | 2026-12-12 | DESIGN 9 | already in DESIGN |  |
| 31 | Seasonal catchability of one index through `vary()` (U1) | GR U1 | 2026-12-12 | CONFIG-SPEC 8.3 (adapter) | already in CONFIG-SPEC |  |
| 32 | `form()`, `parameter_values()`, `setting()` and wider `weights()`, `priors()`, `summary()` (U2, U3, A4-A7) | GR | 2026-12-12 | DESIGN 9; 5.7 verb list extended; CONFIG-SPEC 6.2 | already in DESIGN |  |
| 33 | Every row records its origin (U4) | GR U4 | 2026-12-12 | DESIGN 9 | already in DESIGN |  |
| 34 | Default priors and bounds in the default preset (U5, reversed the same day from "none") | GR U5; ST 201 | 2026-12-12 | DESIGN 9; CONFIG-SPEC 5.9 | already in DESIGN |  |
| 35 | Calendar, age and grid settings are fixed once built (U6) | GR U6 | 2026-12-12 | DESIGN 9 | already in DESIGN |  |
| 36 | `newton_steps` setting renamed `catch_newton_steps` (U7) | GR U7 | 2026-12-12 | CONFIG-SPEC 5.2 | already in CONFIG-SPEC |  |
| 37 | Message ids that cannot fire yet are exempt from the message test (U8) | GR U8 | 2026-12-12 | CONFIG-SPEC 9 | already in CONFIG-SPEC |  |
| 38 | Accepted gap items A1-A3, A8-A16 | GR | 2026-12-12 | CONFIG-SPEC 5.2, 5.9, 6, 8.3; vignette (#248) | already in CONFIG-SPEC |  |
| 39 | Discards with retention; age compositions with ageing error | GR C1-C2 | 2026-12-12 | DESIGN 8.2 | already in DESIGN |  |
| 40 | Priors on derived quantities | GR C3 | 2026-12-12 | DESIGN 11 | DESIGN open question |  |
| 41 | Index observation terms belong to the series | design-wave-2 brief | 2026-12-12 | DESIGN 9 | already in DESIGN |  |
| 42 | Growth-SD and cessation defaults (M1, M2) | GR M1-M2 | 2026-12-12 | CONFIG-SPEC 5.9 | already in CONFIG-SPEC |  |
| 43 | Phased random effects, option 1 | RM; ST 205 | 2026-12-13 | DESIGN 5.6, 9 (#281); CONFIG-SPEC 5.9 | new in DESIGN |  |
| 44 | Refits skip the random-effect start check and start from the configured random effects | RM proposals; #267, #261 | 2026-12-13 | DESIGN 5.6, as current behaviour | new in DESIGN |  |
| 45 | `by_blocks()`, `by_seasons()`, `by_partitions()`, `by_devs()`, `by_mirror()` | ST 236 | 2026-12-14 | DESIGN 5.7, 9; CONFIG-SPEC 6.2 | new in DESIGN |  |
| 46 | `selectivity_at_length` for fixed forms | ST 236 | 2026-12-14 | CONFIG-SPEC 5.12 | already in CONFIG-SPEC |  |
| 47 | One form registry | RM; ST 261 | 2026-12-14 | DESIGN 5.8, 9 (#297) | new in DESIGN |  |
| 48 | Selectivity not limited to six parameters | RM; ST 261 | 2026-12-14 | DESIGN 5.8, 7, 9; CONFIG-SPEC 5.9 | new in DESIGN |  |
| 49 | Place for spline knots reserved in stage 1a | RM; ST 262 | 2026-12-14 | DESIGN 8.2, 9; CONFIG-SPEC 5.9 | new in DESIGN |  |
| 50 | Table-format reservations R1-R13 and R15; R14 deferred | GR; ST 269 | 2026-12-14 | DESIGN 9 (one row); CONFIG-SPEC 5.2-5.11 | new in DESIGN |  |
| 51 | `config_format`, separate from the contract | GR R1 | 2026-12-14 | DESIGN 5.7, 9; CONFIG-SPEC 5.2 | new in DESIGN |  |
| 52 | Priors on the estimation scale, no Jacobian | GR R11; ST 525 | 2026-12-14, 2026-12-17 | DESIGN 5.6, 9; CONFIG-SPEC 5.9 | new in DESIGN |  |
| 53 | `year` in `opal_data()` is the calendar year | cleanup backlog; ST 281 | 2026-12-14 | DESIGN 5.7, 9 | new in DESIGN |  |
| 54 | Convergence at a bound accepted with a warning, as SS3 | ST 285, 287 | 2026-12-14 | DESIGN 9 (#288); NEWS | new in DESIGN |  |
| 55 | Dirichlet-multinomial is the default preset's composition likelihood; multinomial stays in legacy | RM; ST 291 | 2026-12-15 | DESIGN 9; CONFIG-SPEC 5.10 | new in DESIGN |  |
| 56 | One rule for composition dispersion rows | ST 309 | 2026-12-15 | DESIGN 9; CONFIG-SPEC 5.10 | new in DESIGN |  |
| 57 | Post-fit diagnostic of data weights | RM; ST 291 | 2026-12-15 | DESIGN 9; CONFIG-SPEC 5.10 | new in DESIGN |  |
| 58 | Linear Dirichlet-multinomial later; the reserved name corrected | RM; ST 498 | 2026-12-15, 2026-12-17 | DESIGN 8.2, 9; CONFIG-SPEC 5.10 | new in DESIGN |  |
| 59 | #248 vignette documents the likelihood choice | RM | 2026-12-15 | article `io-yft-new-interface` | issue, code or NEWS only |  |
| 60 | Catchability stays centred in stage 1a (D5 narrowed) | ST 316-317 | 2026-12-15 | DESIGN 9; CONFIG-SPEC 5.12 | new in DESIGN |  |
| 61 | Analytic catchability reserved | ST 317 | 2026-12-15 | DESIGN 5.6, 8.2; CONFIG-SPEC 5.12 | new in DESIGN |  |
| 62 | Runtime cache of 4 by count | ST 321 | 2026-12-15 | DESIGN 9 (#270); NEWS | new in DESIGN |  |
| 63 | #293: new engine replaces the 0.2.0 engine in stage 1b, contract v7 | 1b ST; issue #293 | 2026-12-15 | DESIGN 8.1, 9 | new in DESIGN |  |
| 64 | #294: `catchability_unit`, legacy centred, default uncentred | issue #294 | 2026-12-15 | DESIGN 9 | new in DESIGN | 5.12 says the unit becomes uncentred, with no setting and no legacy exception |
| 65 | #295: downstream functions ported in stage 1b, no 0.2.0 view | issue #295 | 2026-12-15 | DESIGN 8.1, 9 | new in DESIGN |  |
| 66 | Quarterly dt = 1/4 equivalence test in #299 | 1b ST | 2026-12-15 | DESIGN 8.1 key tests | new in DESIGN |  |
| 67 | Splines kept in stage 1b (superseded 2026-12-20) | 1b ST | 2026-12-15 | superseded; not recorded | issue, code or NEWS only |  |
| 68 | Setup hardening goes to its own issue (#316) | ST 379 | 2026-12-16 | issue #316 | issue, code or NEWS only |  |
| 69 | Bundled bigeye model replaced by the SC22 retained model | ST 394 | 2026-12-16 | DESIGN 9 (#321) | new in DESIGN |  |
| 70 | Tarball growth from the new bigeye model accepted | devlog PR 324 | 2026-12-17 | no opal document needed | issue, code or NEWS only |  |
| 71 | R-side benchmarks gate pull requests; timing step limit 30 minutes | ST 385, 490 | 2026-12-16, 2026-12-17 | CONTRIBUTING, Performance benchmarks | already in CONTRIBUTING |  |
| 72 | Case-study replication gates the close of stage 1a | ST 386; RM | 2026-12-14, 2026-12-16 | DESIGN 8.1 key tests | new in DESIGN |  |
| 73 | Fit-check status is "check failed" | ST 399 | 2026-12-16 | NEWS | issue, code or NEWS only |  |
| 74 | Full refit tests run only in the coverage job | ST 441 | 2026-12-17 | CONTRIBUTING, Development workflow | already in CONTRIBUTING |  |
| 75 | Test-time report with a soft warning and a budget | ST 441; #329 | 2026-12-17 | CONTRIBUTING, Test-time budget | already in CONTRIBUTING |  |
| 76 | Engine readability is a central principle; readability check on engine pull requests | RM; ST 442 | 2026-12-17 | DESIGN 1, 2, 5.8, 9; CONTRIBUTING, Engine readability | new in DESIGN |  |
| 77 | The IO yellowfin user article is the idiomatic build; exact replication goes to `dev/vignettes/` | ST 513, 555 | 2026-12-17 | CONTRIBUTING, Vignettes | new in CONTRIBUTING |  |
| 78 | More comments in the idiomatic article's code | ST 526 | 2026-12-17 | that article only; not made a general rule | issue, code or NEWS only |  |
| 79 | Replication identity test in the extended tier; identity with legacy prior terms accepted | ST 458, 539 | 2026-12-17 | tests | issue, code or NEWS only |  |
| 80 | Post-fit reporting of quantities | ST 537; GR | 2026-12-17 | DESIGN 5.7, 9 (#303) | new in DESIGN | 5.11 has no post-fit reporting |
| 81 | Draws method and in-model MSY solver later, with reference points | GR; ST 537 | 2026-12-17 | DESIGN 8.2 | new in DESIGN |  |
| 82 | Random effects and MCMC on IO yellowfin as reference before the swap (#340) | ST 558; GR | 2026-12-17 | DESIGN 8.1 key tests | new in DESIGN |  |
| 83 | Verb gaps to milestone 1, C2 and C4 and the rest to stage 1b | ST 512-515; GR | 2026-12-17 | issues #336 and stage 1b notes | issue, code or NEWS only |  |
| 84 | Selectivity by name and in natural units | ST 523 | 2026-12-17 | DESIGN 9, 11; CONFIG-SPEC 5.12a | new in DESIGN |  |
| 85 | Five #337 choices (config_format only; default priors kept; logit for three slots; half-width; l95_minus_l50) | ST 589; CONFIG-SPEC 5.12a | 2026-12-18 | DESIGN 9; CONFIG-SPEC 5.12a | new in DESIGN |  |
| 86 | Plausibility guard on wide selectivity widths, a message | ST 589 | 2026-12-18 | CONFIG-SPEC 5.12a | already in CONFIG-SPEC |  |
| 87 | Selectivity conversion stays internal; decide in #320 | ST 689; GR | 2026-12-18 | DESIGN 11 (whether to export) | DESIGN open question |  |
| 88 | Plots: shared palette and theme everywhere, observations black or grey, one colour per model | ST 579, 588 | 2026-12-18 | CONTRIBUTING, Plots | new in CONTRIBUTING |  |
| 89 | Plots for configured models: calendar time, names, relative index when several models are drawn, small metadata record | ST 571-573, 596; devlog PR 344 | 2026-12-18 | code and help (#342); CONFIG-SPEC 5.12a (metadata) | issue, code or NEWS only |  |
| 90 | Diagnostics before stock status | RM; ST 710 | 2026-12-18 | DESIGN 2, 9; CONTRIBUTING, Vignettes | new in DESIGN |  |
| 91 | Simulation and residuals for every model | RM; ST 713 | 2026-12-18 | DESIGN invariant 13, 5.8, 9; CONTRIBUTING, Model components | new in DESIGN |  |
| 92 | Full b = 1 for random or sampled deviations (Methot and Taylor) | GR; ST 695 | 2026-12-18 | DESIGN 5.6, 9 | new in DESIGN | 5.9 has the bias rows at 1 but no mode rule |
| 93 | No optimiser bounds in MCMC; proper priors; draws outside the bounds reported | GR; ST 716 | 2026-12-18 | DESIGN 5.6, 8.2, 9 (#365) | new in DESIGN | no rule for priors that sampling needs; App. A still says "bound or put priors on" |
| 94 | Seasons within a step out of scope for #320 | ST 728 | 2026-12-18 | DESIGN 9 (as the scope of #320); CONFIG-SPEC 9.6 on PR 354 | new in DESIGN |  |
| 95 | Attach retry in milestone 1 | ST 740 | 2026-12-18 | DESIGN 8.1 progress (#350) | new in DESIGN |  |
| 96 | Harvest-rate cap in stage 1b, at most 5% of the tape | ST 740 | 2026-12-18 | DESIGN 5.6, 8.1, 9 (#351) | new in DESIGN | no setting or message for a harvest-rate cap |
| 97 | `lf_addtocomp`: document now, fix in stage 1b | ST 746 | 2026-12-18 | DESIGN 8.1, 9 (#352); CONFIG-SPEC 5.10 on PR 354 | new in DESIGN |  |
| 98 | Option to fix or tie poorly informed deviations | ST 794 | 2026-12-19 | DESIGN 8.1, 9 (#362); default treatment in 11 | new in DESIGN | no `window` argument or rule |
| 99 | State-space horizon 300-400 steps | ST 799 | 2026-12-19 | DESIGN 11 | new in DESIGN |  |
| 100 | MCMC prior machinery: sampling, pushforward, predictive, comparison | ST 797 | 2026-12-19 | DESIGN 5.6, 8.2, 9 (#366) | new in DESIGN |  |
| 101 | Joint likelihood a pure function of one vector (design point of the lead's lanczosRTMB note) | GR; ST 642 | 2026-12-18 | DESIGN 7, Interfaces | new in DESIGN |  |
| 102 | Loop: selectivity by time step, unfished trajectory kept, continuous F as well | ST 831; engine report 2.2 | 2026-12-20 | DESIGN 5.3, 9 | new in DESIGN |  |
| 103 | Part 2, decision 1: bias helper, default and warning now, reset with v7 | HR 7 | 2026-12-20 | DESIGN 5.6, 9 (#358, #359, #361) | new in DESIGN | as the row on b = 1 |
| 104 | Part 2, decision 2: #305 out of stage 1b | HR 7 | 2026-12-20 | DESIGN 8.2, 9 | new in DESIGN |  |
| 105 | Part 2, decision 3: MCMC without bounds after the cap | HR 7 | 2026-12-20 | DESIGN 8.2, 9 | new in DESIGN |  |
| 106 | Part 2, decision 4: penalty scale settled in #351 with an MCMC test | HR 7 | 2026-12-20 | DESIGN 9; the scale in 11 | new in DESIGN |  |
| 107 | Part 2, decision 5: a recruitment deviation is indexed by its spawning step | HR 7 | 2026-12-20 | DESIGN 5.4, 9 | new in DESIGN | 5.7 says "one per settlement step"; PR 354 calls it a stage 1b question |
| 108 | Part 2, decision 6: seasonal import with dt = 1 and pulses | HR 7 | 2026-12-20 | DESIGN 9 (#308) | new in DESIGN | section 8 states 0.2.0's timing but not the mapping; 8.2 and 9.6 still refuse the import |
| 109 | Dates: 0.2.4 by 31 Dec, stage 1a by 15 Jan, stage 1b by 26 Feb; #362 and #314 cut first | schedule; ST 862 | 2026-12-22 | DESIGN 8.3 | new in DESIGN |  |
| 110 | Stage 1a wave: finish PRs 353-355, then #348 and #320; #338, #349 to maintenance | ST 849; schedule | 2026-12-20 | DESIGN 8.1 progress; milestones | new in DESIGN |  |
| 111 | Article on dt = 1 against dt = 1/12 | RM, development meeting | 2026-12-14 | DESIGN 8.2 | new in DESIGN |  |
| 112 | Estimated F with priors centred on a Baranov solution recorded as a question | RM, development meeting | 2026-12-14 | DESIGN 11, Catch | DESIGN open question |  |
| 113 | Proposal: slot for a per-step random state (amendment 1) | DA 1 | 2026-12-20 | DESIGN 5.1, marked proposed | proposal |  |
| 114 | Proposal: deviation map as rdev = M z (amendment 2; carried by #361) | DA 2 | 2026-12-20 | DESIGN 5.4, marked proposed | proposal | no zero-row or tied-column rule in 5.7 or 5.9 |
| 115 | Proposal: build purpose, constants recomputed (amendment 3) | DA 3 | 2026-12-20 | DESIGN 5.8, marked proposed (the lead's full-likelihood requirement is not marked) | proposal |  |
| 116 | Proposal: one-factor cap (amendment 5) | DA 5 | 2026-12-20 | DESIGN 5.6, marked proposed; its bound in 11 | proposal |  |
| 117 | Proposal: default catch method decided at stage 10; Newton steps per model (amendment 5) | DA 5 | 2026-12-20 | DESIGN 11; the lead's decision of 2026-12-10 stands | proposal |  |
| 118 | Proposal: owned intervals, terminal record, row-local predictions, taping mode (amendment 7) | DA 7 | 2026-12-20 | DESIGN 5.3, 5.8, marked proposed | proposal |  |
| 119 | Proposal: reported quantities in reference tests (amendment 8; adopted in #307) | DA 8 | 2026-12-20 | DESIGN 2, invariant 4, 8.1, marked proposed; CONTRIBUTING, Tests; lead asked to approve in the PR text | proposal |  |
| 120 | Proposal: the object holds its configuration (amendment 9; carried by #301) | DA 9 | 2026-12-20 | DESIGN 5.7, 8.1, marked proposed | proposal |  |
| 121 | Proposal: age of the first age class a setting (amendment 11; #360) | DA 11 | 2026-12-20 | DESIGN 5.1 ("is to become a setting") | proposal | 5.2 lists `min_age` without saying it cannot be set, or its two values |
| 122 | Question: scale of the penalty; treatment of end deviations; when to build state-space (amendment 10) | DA 10 | 2026-12-20 | DESIGN 11 | DESIGN open question |  |
| 123 | Question: data-centred default priors; weaker priors for selectivity (amendment 6, usability review) | DA 6; RM | 2026-12-17, 2026-12-20 | DESIGN 11 | DESIGN open question |  |
| 124 | Question: origin of rows copied by verbs; engine argument names in helpers | RM, #248 usability review | 2026-12-17 | DESIGN 11, Interface | DESIGN open question |  |
| 125 | Question: length-grid tails (#304) | #304 | 2026-12-15 | DESIGN 11, Data | DESIGN open question |  |
| 126 | Question: default `newton_steps` of `opal_fit()` | cleanup backlog | 2026-12-15 | DESIGN 11, Interface | DESIGN open question |  |
| 127 | Question: missing catch against zero catch under a catch likelihood | GR (#322 review) | 2026-12-17 | DESIGN 11, Data | DESIGN open question |  |
| 128 | Question: a bundled model as one unit | GR (#321 review) | 2026-12-17 | DESIGN 11, Interface | DESIGN open question |  |
| 129 | Question: less correlated stock-recruit parameterisation | 1b design note | 2026-12-15 | DESIGN 11, Framework | DESIGN open question |  |
| 130 | Question: centred or scaled deviations under MCMC | references.md; #361 | 2026-12-22 | DESIGN 11, Framework | DESIGN open question |  |
| 131 | Candidate: row order of the index table is not part of the contract | GR (#321 D4) | 2026-12-15 | not recorded; reviewer suggestion, never put to the lead | missing |  |
| 132 | Candidate: readability pass on `opal_setup()` (rules as a table, one file per phase) | GR | 2026-12-17 | not recorded; idea for stage 1b, not decided | missing |  |
| 133 | Question: `add_to_comp` on observed proportions; samples in steps without catch; penalty of fixed or tied deviations; double-normal joiners (#296) | #296 notes and review | 2026-12-22 | DESIGN 11, Stage 1b specification | DESIGN open question |  |
| 134 | Decisions as issues, one issue per pull request, milestones as umbrellas | RM; ST | 2026-12-10 | sandbox (orchestration README, devlog); not for opal | sandbox workflow |  |
| 135 | All worker requests go through the orchestrator; relayed text not quoted | RM | 2026-12-10 | sandbox (orchestration README, devlog); not for opal | sandbox workflow |  |
| 136 | Independent review of fix commits; review tiers | RM; ST 240-241, 314 | 2026-12-14, 2026-12-15 | sandbox (orchestration README, devlog); not for opal | sandbox workflow |  |
| 137 | Devlog entry per merge and for workflow decisions | RM | 2026-12-15 | sandbox (orchestration README, devlog); not for opal | sandbox workflow |  |
| 138 | Pull requests get the milestone and project entry; default branch stays `main`; the lead closes issues | RM | 2026-12-15 | sandbox (orchestration README, devlog); not for opal | sandbox workflow |  |
| 139 | Contract sweep and fuzz tests in reviews | RM | 2026-12-15 | sandbox (orchestration README, devlog); not for opal | sandbox workflow |  |
| 140 | External review rules (one Copilot review; sharper prompts without it; Gemini for code, stand-in for docs) | RM; schedule | 2026-12-15 to 2026-12-22 | sandbox (orchestration README, devlog); not for opal | sandbox workflow |  |
| 141 | Two-worker tests, worker models, conflict checks, leaner orchestrator | RM | 2026-12-17 | sandbox (orchestration README, devlog); not for opal | sandbox workflow |  |
| 142 | Wave clean-up deliverables and workflow re-evaluation | RM | 2026-12-17 | sandbox (orchestration README, devlog); not for opal | sandbox workflow |  |
| 143 | Reviewer prompt v2 | ST 595 | 2026-12-18 | sandbox (orchestration README, devlog); not for opal | sandbox workflow |  |
| 144 | Prebuilt R environment for sessions | ST 392, 399 | 2026-12-16 | sandbox (orchestration README, devlog); not for opal | sandbox workflow |  |
| 145 | Board: "In progress" only when work runs or a pull request is open | ST 868 | 2026-12-22 | sandbox (orchestration README, devlog); not for opal | sandbox workflow |  |
| 146 | Fork `tmp-*` branches archived, then deleted by the lead | ST 851-853 | 2026-12-20 | sandbox (orchestration README, devlog); not for opal | sandbox workflow |  |

## Counts

| Destination | Rows |
|---|---|
| new in DESIGN | 55 |
| already in DESIGN | 29 |
| DESIGN open question | 13 |
| sandbox workflow | 13 |
| issue, code or NEWS only | 10 |
| already in CONFIG-SPEC | 9 |
| proposal | 9 |
| already in CONTRIBUTING | 4 |
| new in CONTRIBUTING | 2 |
| missing | 2 |
| **Total** | 146 |
| Rows with a CONFIG-SPEC gap | 12 |
