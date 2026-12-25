# Brief: ICCAT case studies (South Atlantic albacore, Atlantic bigeye)

For a new top-level orchestrator session (Opus), started by the user on `opal-sandbox` with four PDFs attached. Written 2026-12-25 (UTC) by the opal milestone orchestrator, from the user's request. The user's own words later overrule this file.

## The job

Two case studies: `case-studies/satl-alb/` (South Atlantic albacore, 2026 assessment) and `case-studies/atl-bet/` (Atlantic bigeye, 2025 assessment).

1. **Rebuild the SS3 model** that the reports describe, from the reports and ICCAT's public data.
2. **Bridge it to what opal can do now**, one change at a time, each step an SS3 run.
3. **Build and fit the opal model** and compare it with the last SS3 step.
4. **Say where opal falls short**, as drafts of issues. This is a main purpose of the work, as in the other case studies.

Out of scope: the uncertainty grids, projections, the production models (JABBA, SPiCT, mpb), and any change to opal itself.

## Read first

`CLAUDE.md`, `devlog/README.md` and `INDEX.md` with the entries of the last 14 days, `opal-patches/ORCHESTRATION.md`, the root `README.md` (layout of a case study), and two finished case studies as models: `case-studies/npo-swo/` (seasonal SS3, bridge in steps) and `case-studies/epo-bet/` (quarterly bigeye). The converter is in `shared/ss3-to-opal/`.

## Decided by the user (2026-12-25)

* Data that the reports do not print come from **ICCAT's public databases**. `www.iccat.int` is allowed in the Default environment.
* The new orchestrator is a session of its own, not a child of another one.
* The SS3 models are bridged to current opal before the opal models are built.

## Assumed; the user has seen these and has not objected

* **Reference models only.** Albacore: all indices, growth and M at the 50th percentile. Bigeye: the final reference case (below).
* **Albacore first.** It is much simpler and tests the way of working.
* **opal version:** the SS3 work needs no opal. For the opal models use the pre-release `v0.2.9001`; if its tag does not exist yet, opal's `dev` at a commit that you write down. Install it in a library of its own: the prebuilt R environment has 0.2.0, which the other case studies use.
* The repository is public: commit extracted and aggregated tables with their source, **not the PDFs** and not the raw ICCAT downloads (72 MB for the albacore sizes); a script downloads them. ICCAT asks that the source is acknowledged (`https://www.iccat.int/Data/Data_protection_ENG.pdf`): name file, version and date of download.

## The four reports

| PDF | What it is |
| --- | --- |
| CV08303005 (SCRS/2026/005) | Albacore data preparatory meeting, April 2026 |
| CV08303001 (SCRS/2026/010) | Albacore stock assessment meeting, June 2026 |
| CV082050005 (SCRS/2025/005) | Bigeye data preparatory meeting, April 2025 |
| 2025_BET_SA_ENG | Bigeye stock assessment meeting, July 2025 (marked preliminary until adopted) |

`pdftotext -layout` reads most tables. Some are pictures (bigeye fleets: Table 4 of the assessment, Table 8 of the preparatory report; the bigeye list of model steps, Table 3 of the assessment): render the page and look at it. Check each extracted table against its printed totals.

### South Atlantic albacore (from a first reading; check it)

* SS3, one area, one sex, annual, 1956-2024, five fleets (Table 11 of the preparatory report), Beverton-Holt, steepness 0.75 fixed, sigma_R 0.4 fixed, R0 estimated.
* Growth L-inf 121.24 cm, K 0.238, t0 -0.891 (fixed); M 0.36 for adults (ages 6-10) with Lorenzen's form; length-weight 1.3718e-5 and 3.0973; 50% mature at age 5, 100% at 6; maximum age 15 (Tables 1-3 and 12).
* Indices with CVs in Table 9: Chinese Taipei longline in two periods, Japan longline from 1979 on (JPNLL2; the early series JPNLL1 was a sensitivity run), Brazil-Uruguay longline, South Africa baitboat.
* Length bins of 5 cm fork length, all five fleets.
* **Not in the reports:** the length data, the selectivity forms, the catch by fleet (Table 4 has it by area and gear, the fleets are by flag), sample sizes, recruitment deviations' years, index CVs as used. Each needs a decision that you write down with its reason.
* **To compare with:** Table 2 of the assessment (SSB/SSBMSY and F/FMSY by year), SSB2024/SSBMSY 0.94-0.95, F2024/FMSY 0.90, MSY 24,333 t (23,190-25,476), SSB0 between 114,274 and 123,536 t over the three index scenarios. The two other scenarios (without Chinese Taipei late, without Brazil-Uruguay) are a good second test: the reports give their status (0.43 and 1.29).

### Atlantic bigeye (from a first reading; check it)

* SS3 3.30.23 (`executables/stock-synthesis/3.30.23.1/` is here), one area, sexes combined, four seasons, 1950-2023, unfished in 1950, 22 fleets with their selectivity forms and years in Table 4 of the assessment. Three have time-varying selectivity.
* Growth: Richards curve of Hallier et al. (2005), fixed. The preparatory report (section on growth) names only an L-inf of 217.28 cm and a K of 0.180 for that paper; the Richards parameters are not printed as far as seen: look, and find the paper. Length-weight 2.396e-5 and 2.9774. Maturity logistic at length, 50% at 100-110 cm. M: Lorenzen, mean 0.32 over ages 4-10+. Steepness 0.8 is taken as the reference case, as the middle of 0.7, 0.8 and 0.9; the report does not say so in one sentence, so confirm it.
* Indices: joint longline region 2 (Table 6 of the preparatory report, in two periods, with fleet 11's selectivity; find out which columns the reference case used), acoustic buoy index by quarter (Table 7, with fleet 4's). CVs scaled to a mean of 0.2. The likelihood of the joint longline index is weighted **ten times** in the final reference case (section 4.1 of the assessment).
* Length bins of 4 cm; input sample size log10 of the number of fish. A Dirichlet-multinomial run was a sensitivity.
* **Not in the reports:** catch by fleet and quarter, length data by year (Figure 6 has the fits for all years together), exact blocks of the time-varying selectivities.
* **To compare with:** Figures 4 to 9 and 15 (fits, selectivity, recruitment, biomass of the reference case; digitise what you need and say how accurate that is). Tables 5 and 6 are medians of the 18 grid models, not the reference case.

## ICCAT's public files (page `https://www.iccat.int/en/accesingdb.html`; opened on 2026-12-25)

| File | Holds |
| --- | --- |
| `/Data/Catdis/cdis5024_bySpecies.zip` | CATDIS: catch in t by flag, stock, gear, school type, **quarter**, sampling area and 5x5 cell, 1950-2024 |
| `/Data/t1nc_20260129.zip` | Task 1 nominal catch (Excel) |
| `/Data/t2size/t2sz/t2sz_ALB1950-2024.zip`, `t2sz_BET1950-2024.zip` | Observed size samples by flag, gear, time and area |
| `/Data/t2size/t2cs/t2cs_ALB1950-2024.zip`, `t2cs_BET1950-2024.zip` | Catch at size as submitted; `/Data/t2size/ReadmeT2SZ-CS.pdf` explains both |
| `/Data/t2ce_20260130.zip` | Catch and effort |

Checked: the albacore size file has the southern stock (`Stock` = ATS) from 1956 (Japan) and 1975 (Chinese Taipei) to 2024, with frequency type, bin width and sex as columns. The files are of 2026: for bigeye they can differ from what the 2025 meeting used, so compare with Table 2 of its report (by gear and year). Only `www.iccat.int` and `iccat.int` were added to the allowed hosts. If another host is needed, ask the user through the environment tool.

The papers with the full set-up are SCRS/2026/156 (albacore) and SCRS/2025/151 (bigeye). Look whether ICCAT's site has them (Collective Volume of Scientific Papers); they would replace many guesses. ICCAT's folders cannot be listed.

## Likely gaps in opal (check against the version you use)

Cubic-spline selectivity (#305, not there; a double normal or a non-parametric form as a stand-in changes the fit), many quarterly fleets, time-varying selectivity (the swordfish study turned blocks into fleets), Richards growth in the converter, a weight on one index, composition weights by log10 of n. Before you draft an issue, look for it in opal's open issues and in `orchestration/opal-milestone-1/OPEN-ITEMS.md` on branch `claude/opal-milestone-1-orchestrator`.

## How the user works

* Short summary first, then what they should do, then decisions **one at a time**, in plain language: what each choice changes for results, accuracy, speed and cost, with your recommendation. Times in Hawaii time. Few messages.
* **Statistical correctness comes before computing time** unless the user says otherwise. Do not loosen a test to make it pass.
* The rebuilt models are **not the ICCAT assessments**: say so in each README and vignette (like the notice in the root README), and never give their results as advice.
* Mark every number: printed in a report (page and table), from ICCAT's data (file and date), digitised (with its error), or your assumption (with the reason). A table of assumptions belongs in each README.
* Record a decision on the day it is made (plan, README of the case study, devlog). Ask before adding new ideas.
* Credit methods, data and code that you use.
* No pull request unless the user asks. Nothing is written to `N-DucharmeBarth-NOAA/opal`: issues go to `orchestration/iccat-case-studies/issue-draft-*.md`, with a command for the user to post them.
* Nothing is deleted that you did not make.

## How to set up

* Branch `claude/iccat-case-studies-orchestrator`; status in `orchestration/iccat-case-studies/STATUS.md`, one list of open points in `OPEN-ITEMS.md` there.
* Workers as in `ORCHESTRATION.md`: one task each, short, with a written brief; an independent reviewer for each stock's data and for each finished case study. Titles `Worker: ICCAT case studies; <task>`.
* Other sessions work on opal at the same time (stage 1b, the pre-release). They do not touch `case-studies/`. Leave their branches and folders alone.

## Order, and where to stop for the user

1. **Data audit, albacore:** what the reports and the files give, catch by fleet and lengths by fleet against the printed tables, the list of assumptions. **Stop:** show the user the assumptions that matter most, one at a time.
2. SS3 model of albacore: fits, diagnostics, comparison with the report. **Stop:** is it close enough to go on? Say what you think the differences come from.
3. Bridge, opal model, vignette, gaps; review.
4. The same for bigeye. Its data audit can start while step 3 runs, if a worker is free.
5. Close: devlog, README tables, issue drafts, what you learned about the converter.

Start with step 1. In your first message to the user: what you understood, what you will do first, and any question that stops you.
