---
date: 2026-12-25
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KcMfPjkVjgVHdQk6z
topics: [case-studies, iccat, albacore, ss3, data]
issues: []
prs: []
title: ICCAT case studies started; South Atlantic albacore data rebuilt from public files, with fish counted twice in the source
---

## What happened
* New case studies `satl-alb` and `atl-bet` on branch `claude/iccat-case-studies-orchestrator` (brief, status and open items in `orchestration/iccat-case-studies/`).
* Both set-up papers are public: SCRS/2026/156 (albacore) and SCRS/2025/151 (bigeye, with parameter estimates). They replace most guesses.
* Albacore catch, lengths and indices rebuilt from ICCAT's Task 1 and Task 2 files and independently reviewed (nothing blocking). Catch agrees with the printed totals within 1 t in all years but 2023 and 2024; the printed totals are used there.

## Decisions (and why)
* **Lengths as published first, corrected as the first bridge step** (user). The rebuild can then be checked against the printed results, and the effect of the correction is seen on its own. opal is built on the corrected data.
* **The output is a report-style vignette, like the other case studies, not a list of issues** (user). What opal lacks is a section of the vignette. This holds for bigeye too.

## Gotchas / lessons
* ICCAT's size file holds South African baitboat fish twice: 1985-1988 again as gear "UN" (label 1 cm lower), 1994-1999 again in 2 cm classes. Check bigeye for the same.
* The published lengths take the class label as the length, whether it names the lower limit, the centre or the upper limit.
* In untuned trial runs the corrections move SSB2024/SSBMSY from 0.99 to 1.10.
* ICCAT names papers by volume, part and document number, so their addresses can be worked out (`CVSP/CV083_2026/n_3/CV08303156.pdf`).

## Open threads
* The SS3 rebuild, then a stop for the user: is it close enough?
* Whether to tell the ICCAT Secretariat about the duplicates.
