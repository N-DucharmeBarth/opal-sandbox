---
date: 2026-12-10
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2HeqgVKJuqMfvKmwsP
topics: [milestone, design, prototype, performance, mcmc, catch, spec, orchestration]
issues: [226, 232, 233, 234, 235, 236, 237]
prs: [249, 250, 251]
title: opal milestone 1 set up; D1-D4 decided with prototypes; stage 1a spec merged
---

## What happened
* First upstream milestone, "Configuration contract and stage 1a" (due 2027-02-26): decisions #233-#236, work #237-#248; "0.2.1 maintenance" (#220-#227, #232) on hold. Created by the user from `orchestration/opal-milestone-1/create-milestone-1.sh` (body drafts fetched from the sandbox, cross-references filled in a second pass).
* Decisions (record: `decisions-summary.md`; DESIGN.md via #250): flat partition axis `N[age, p]`, no time dimension in the state; v7 reserves partitions only; exact event fractions with a monthly-grid interpolation switch (12·dt + 2), f = 1 for the step boundary; compositions snapshot / catch-weighted; continuous F the eventual default (default follows the engine: harvest rate 1a, Pope stage 6, continuous stage 10); fishery-term units in tables.
* Three sandbox prototypes (`orchestration/opal-milestone-1/prototypes/`): layouts give identical RTMB tapes; atomic age-length-key products cut tape 28-68%; year-varying event fractions give 967 biology versions without interpolation; Pope pulses do not converge to Baranov; Baranov k = 3 exact and cheapest per ESS under NUTS; ~0.02-0.06 s per ADREPORTed value.
* Deliverable widened by the user: an IO yellowfin vignette built with the new interface (#246 data-driven defaults, #247 long tables, #248).
* `dev/CONFIG-SPEC.md` (#251), reviewed (2 blocking, 12 should-fix fixed). Project board and catch-method research handed to their own orchestrators.

## Decisions (and why)
* Prototype before deciding D1 and D3: cheap (about $2.6 and $12.6) and changed two defaults (catch method, interpolation).
* Selectivity stays in engine slots in 1a: the SS3-term conversion is not injective; fishery-term form open for stage 5.

## Gotchas / lessons
* A worker message that quotes external text (an issue body) is held for the owner's approval; `extra_allowed_tools` cannot pre-approve it. Workers now put such text in their final reply and send a pointer.
* Container restarts kill background jobs and can drop a message sent at the same time; check `worker_epoch` and re-send.
* GitHub Projects reserve the field name "Type".
* External PR #249 (AI-generated fix for #226 from a serial-fork account) was harmless; opal's workflows use no `pull_request_target`, so fork CI is read-only.

## Open threads
* Next wave: #238 `opal_data()`, then #239 with #247.
* End-of-wave DESIGN.md §11: new-engine default spawning fraction (stage 7); fishery-term selectivity (stage 5).
* MCMC final results with the catch-method research orchestrator.
