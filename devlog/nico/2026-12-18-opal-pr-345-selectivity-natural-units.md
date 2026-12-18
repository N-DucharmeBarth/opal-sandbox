---
date: 2026-12-18
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [selectivity, units, configuration, legacy, reviews]
issues: [337]
prs: [345]
title: PR 345 merged - selectivity by slot name and in natural units (#337 step b)
---

## What happened
* PR 345 merged into dev (12864ad3). Users write selectivity by slot name in natural units (cm, years, probabilities); opal_setup() converts to the engine's real-line values. Configurations are config_format 2 (format 1 rejected with a rebuild message). init_from() and opal_from_legacy() convert engine values back, with a clamp message for values beyond what a natural unit can express. Priors act on the estimation scale with no Jacobian (centre in natural units). opal_estimates(fit, cfg) labels estimates by slot.
* Objectives match dev bit for bit wherever the legacy record applies, and within 1e-13 otherwise (opakapaka, io_yft, opal_baseline).
* Deferred to a follow-up on #342's metadata: opal_estimates() without cfg, summary and opal_compare() slot names.

## Reviews, by source
* v2 pre-PR review: 0 blocking, 7 should-fix (cross-kind shares, duplicate estimates rows, legacy len_mid grid, logit bounds, clamp prior, tolerances and surviving mutants).
* Opus stand-in round: 3 should-fix (a 91 s default-tier test, mutants, message count).
* Gemini (user): 3 blocking both Claude rounds missed: opal_estimates() checked the wrong age grid; the width guard ran after de-duplication of shared slots; finite but extreme natural values became non-finite engine values. Plus 4 should-fix, including that the exported opal_estimates() had no test calling it.
* Fix checks caught one regression from the Gemini fixes (NA bounds suppressing later setup checks).

## Decisions (and why)
* Sharing a label across slot kinds or grids is an error: natural units make equal written values map to different engine values.
* The natural/engine conversion stays internal for now; decide in #320 if the converters need it.

## Gotchas / lessons
* Gemini again found entry-path and extreme-input bugs (legacy age grids, shared slots in an output path, subnormal values) after two clean Claude rounds.
* Each new setup check costs every setup call; the CI timing gate confirmed setup unchanged.
