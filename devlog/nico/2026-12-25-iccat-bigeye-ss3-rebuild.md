---
date: 2026-12-25
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KcMfPjkVjgVHdQk6z
topics: [case-studies, iccat, bigeye, albacore, ss3]
issues: []
prs: []
title: ICCAT Atlantic bigeye rebuilt in SS3 from public files; both stocks are rebuilt before either is bridged to opal
---

## What happened
* Bigeye data rebuilt from CATDIS and the Task 2 size file, independently reviewed, all findings handled.
* The SS3 reference case is rebuilt: SSB within 3.2% of the printed values on average and inside their 95% interval every year, F/FMSY within 0.9% since 1970, SSB0 2.5% higher. The level of the likelihood is not matched (3,920 against 4,225); it depends on settings that are not printed.
* Albacore: eight more settings tried, none adopted.
* Everything is on `claude/iccat-case-studies-orchestrator`; tables in the README of each case study.

## Decisions (and why)
* **The albacore rebuild is good enough** (user).
* **Bigeye goes through the same process before either stock is bridged to opal** (user). This changes the order of the brief.

## Gotchas / lessons
* An SS3 par file also holds the fixed parameters. Sensitivities on M or steepness started from the reference par file silently ran the reference case again; identical likelihoods gave it away. Write the new values into the par file and check them in the report.
* SS3's report after a Hessian run had slightly different weights at age from the one without (same estimates, 2.9 units of likelihood). Compare likelihoods from `ss3.par`. Cause unknown.
* Comparing an estimate with a printed one means nothing if its prior is centred on the printed one: leave those out.
* SCRS/2025/151 Table 6 has misplaced rows (F and recruitment). The catch and the recruitment deviations show where they belong.
* SCRS/2025/085 prints how the authors screened the length samples.

## Open threads
* User: is the bigeye rebuild close enough to start the bridges?
* Whether to tell the ICCAT Secretariat about duplicated samples and the authors about Table 6.
