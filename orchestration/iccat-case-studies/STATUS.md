# Status: ICCAT case studies

Memory of the orchestrator. Brief: `brief.md`. Open points: `OPEN-ITEMS.md`.
Branch `claude/iccat-case-studies-orchestrator`.

| Step | State |
|---|---|
| 1. Albacore data audit | done and reviewed |
| 2. Albacore SS3 model | done and accepted by the user ("pretty good"); further round of tuning done, nothing better found |
| 3. Bigeye data audit and SS3 rebuild | done; waits for the user: is it close enough? |
| 4. Bridges to opal, opal models, vignettes: albacore, then bigeye | not started; after step 3 |
| 5. Close | not started |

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
