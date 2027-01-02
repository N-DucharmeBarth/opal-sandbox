# Status: ICCAT case studies

Memory of the orchestrator. Brief: `brief.md`. Open points: `OPEN-ITEMS.md`.
Branch `claude/iccat-case-studies-orchestrator`.

| Step | State |
|---|---|
| 1. Albacore data audit | done and reviewed |
| 2. Albacore SS3 model | done and accepted by the user ("pretty good"); further round of tuning done, nothing better found |
| 3. Bigeye data audit and SS3 rebuild | done and accepted by the user (2026-12-25) |
| 4a. Albacore: SS3 bridge, opal models, vignette | done; reviewed independently, all findings handled (`prs/satl-alb-bridge/`) |
| 4b. Bigeye: SS3 bridge, opal models, vignette | done; reviewed independently (`prs/atl-bet-bridge/final-review.md`) |
| 4c. Speed and memory, tests of selectivity by length and of the harvest limit | done, in both vignettes |
| 5. Close | final reports sent to the user 2026-12-26; open: `OPEN-ITEMS.md` #6 |

## Decisions

* DECISION 2026-12-25 (user): albacore lengths as published first, corrected as
  the first bridge step. Home: `case-studies/satl-alb/README.md`, devlog.
* DECISION 2026-12-25 (user): the output of each case study is a report-style
  vignette, not a list of issues. This replaces the brief where it makes issue
  drafts a main product: gaps in opal go into the vignette. Applies to bigeye
  too. Home: README of each case study, devlog.
* DECISION 2026-12-25 (user): the rebuilt albacore model is good enough; tune it
  a little further. **Bigeye goes through the same process (data audit, SS3
  rebuild, comparison) before either stock is bridged to opal.** This changes the
  brief's order. Home: this file, devlog.

* DECISION 2026-12-25 (user): the rebuilt bigeye model is accepted; the bridges start
  (albacore first). **The opal models use the pre-release `v0.2.9001`** (commit
  `c03ff47a`), in its own library (`/opt/opal-0.2.9001`). Home: this file, README of
  each case study, devlog.

* DECISION 2026-12-26 (user): the vignettes document the selectivity-by-length
  difference, its test and SS3's harvest limit, as the basis of a possible opal
  issue later. Each report gets an independent review and revision; reports are
  factual, read naturally and hedge where needed. Home: this file, devlog.

## Findings that change the brief

* Both papers with the full set-up are public (found 2026-12-25):
  `https://www.iccat.int/Documents/CVSP/CV083_2026/n_3/CV08303156.pdf`
  (albacore, SCRS/2026/156) and
  `https://www.iccat.int/Documents/CVSP/CV082_2025/n_5/CV082050151.pdf`
  (bigeye, SCRS/2025/151). ICCAT names files by volume, part and document
  number, so other SCRS papers can be found the same way.
* Bigeye paper: prints the parameter estimates with SE (Table 5), yearly
  biomass, recruitment and exploitation rate (Table 6), the block years (fleet 3
  from 2008, fleet 6 from 2009, random walk of fleet 8 2013-2023), the Richards
  settings (58, 178.6, 0.42; CV 0.1 and 0.067) and steepness 0.8 for the
  reference case. It is the provisional reference case: check what the
  assessment meeting changed.
* Albacore paper: selectivity forms, years of the deviations, sample-size rule,
  M at age 11 (the preparatory report has ages 6-10), and scenario S05 with
  likelihood, SSB0, SSB2024 and MSY with SE: exact targets for the rebuild.

## Log

* 2026-12-25: branch created; albacore data audit
  (`case-studies/satl-alb/README.md`). Independent review: 0 blocking, 7
  should-fix, all handled (two verified duplicates in ICCAT's size file).
* Trial SS3 runs (about 80 s each without Hessian): table in the README.
* 2026-12-25, bigeye: data extracted; independent review with 2 blockers and 9
  should-fix, all handled (`prs/atl-bet-data/response.md`). SCRS/2025/085
  (`CV082050085.pdf`, same folder as SCRS/2025/151) prints how the length samples
  were screened; with that rule P151 Figures 9 and 11 are matched.
* 2026-12-25, bigeye rebuilt: SSB within 3.2% on average, F/FMSY within 0.9%; table in
  `case-studies/atl-bet/README.md`. The first M and steepness runs were invalid (the par
  file they started from holds the fixed parameters too) and were rerun.
* 2026-12-25, albacore bridge: seven SS3 steps. opal turns selectivity by length into
  selectivity by age (lengths and catch weight), so the last step does the same in SS3;
  opal then agrees with it. With selectivity by length opal gives 2.4 times SS3's
  biomass in 2024: 16 of the 41 kt come from opal's limit on the sum of the harvest rates,
  about 24 from length within an age.
* SS3 with Pope's equation can leave out catch at its 95% limit and then finds solutions
  that opal cannot have. Check expected against observed catch in every run with a crash
  penalty above 0; the bridges weight that penalty by 1,000 from the catch step on.
* SS3 seeds its jitter from the clock and ignores the starter file's seed: runs started
  in the same second are copies. Of the 12 albacore rebuild runs 11 differ (README corrected).
* 2026-12-25, user's request: a benchmark of SS3 and opal in the vignettes, speed and memory, for a
  comparable model of each species. Models: albacore SS3 step 07 and opal O1; bigeye SS3 step 09 and
  opal O1 (same data, parameters and likelihood). Timed on an otherwise idle machine after all fits are
  finished (`shared/benchmark/`). The user also allowed workers for the remaining tasks.
* 2026-12-25, bigeye bridge: all 24 first runs of steps 03-09 finished, gradients below 1e-3, no crash
  penalty. Different starts end up to 20 units apart (steps 05, 06), with SSB of 2023 within 1.3%.
* 2026-12-25, user: the benchmark shows time to optimisation and time for the standard errors (own rows, plus the total).
* 2026-12-25, user's question on standard errors (albacore). With the poorly determined parameters fixed in opal's
  configuration, opal gives all standard errors of O1, O3 and O4, equal to the report's (O1 SSB2024 6.7 kt, O3 9.5, O4 11.4;
  `opal_estimates()` accepts the fits). Moving each fixed parameter by a factor e changes SSB2024 by at most 0.09 standard
  errors, so fixing them hides little; the report's "too small, above all for O3" is to be reworded. `prs/satl-alb-bridge/test-standard-errors.r`.
* 2026-12-25, user's question on selectivity by length (albacore). opal reduces the curve to one value per age. Keeping P(l|a) s(l)
  for the predicted lengths, the catch weight and indices in weight (a change in memory, about 20 lines) gives at SS3's estimates of
  step 06 the same SSB2024 (29.06 kt) and length likelihoods within 0.11 per fleet; fitted 29.2 kt with SS3's harvest limit and
  31.1 with opal's own, against 69.7 (O3). So with this fix the harvest limit matters 2 kt, not 16. Now models O3L and O3La of
  script 04 (`shared/ss3-to-opal/opal-test-variants.R`) and a section of the report, with SS3's harvest limit from its source.
* Benchmark script written and tested by a worker (`shared/benchmark/`, notes in `prs/benchmark/`); final timing after the fits.
* 2026-12-25, user's decisions: (1) the reports document opal's use of selectivity by length, the test of a fix, and the harvest
  limits of SS3 and opal, in enough detail for a later opal issue (no issue is drafted now); (2) once a report's final draft is
  finished, a Fable worker reviews and revises it independently; (3) the reports are factual and read naturally, without
  overconfident statements, realistic about uncertainty and hedged where appropriate.

**2026-12-26, state.** Albacore: selectivity by length and harvest limits documented (report section "Two differences examined"). Bigeye: SS3
bridge finished; at SS3's estimates of step 08, opal with the curve by length kept gives SS3's biomass within 0.06% (as it is: see the cache, `o0_length`).
Next: opal fits of bigeye (running), benchmark of both stocks on the idle machine (the reports' "Speed and memory" sections need
`<stock>-benchmark.rds` and do not render before), remaining CHECK comments, then the Fable review and revision of both reports.
