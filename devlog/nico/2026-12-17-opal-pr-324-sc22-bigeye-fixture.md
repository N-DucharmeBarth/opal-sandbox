---
date: 2026-12-17
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [data, fixtures, benchmarks, testing, ci]
issues: [321]
prs: [324]
title: PR 324 merged - bundled WCPO bigeye replaced by the WCPFC SC22 retained model
---

## What happened
* PR 324 (#321) merged into dev (80a27ec). `opal_baseline_*` is now the SC22 retained 15-fishery model:
  * MFCL's -1 missing catch set to 0;
  * weighted compositions;
  * four seasonal indices;
  * 21 estimated selectivity slots;
  * the SC22 estimates as parameters, plus a new `opal_baseline_bounds`.
* The objective at the estimates is 4087.164083, and a quickstart refit passes `opal_check()`, with three slots at bounds.
* `model = "baseline"` brings its own map and bounds unless supplied: it is keyed on the model and the parameter layout, uses a canonical map comparison, and drops random blocks' bounds. An invalid `model` raises `opal_fn_option` for new objects, and stored labels are read leniently, so dev-saved objects still build.
* Benchmarks: the bet trajectory was regenerated, and the `bet_*` memory rows were refreshed on a hosted runner (fork `tmp-*` workflow).
* Test time: the first version added about 15 min per CI check job. After profiling:
  * decision helpers are tested directly;
  * builds are cached per file;
  * smaller fixtures are used where the test is not about the bigeye model;
  * the 3-min refit is gated behind a new `OPAL_EXTENDED_TESTS`, which only test-coverage sets.
  The suite is about +6 min over dev. Final CI: oldrel 19 min and renv 15 (about dev +4); coverage 24; release 25, which is under investigation as possibly a slow runner.
* Reviews, by source:
  * Claude pre-PR: 1 blocking, 6 should-fix;
  * Claude fix checks: 5 rounds, finding F1, H1 (backward compatibility) and W1-W3 (weakened assertions in the test-time rewrite);
  * Copilot (max): 1 bug, a random-effect bounds regression from F1, plus docs;
  * Gemini (user-run): 2 blocking and 4 should-fix, all on the new `model = "baseline"` defaults.

## Decisions (and why)
* The CONFIG-SPEC bit-for-bit claim now has a stated exception: `log_cpue_q` round trips as `log(exp(q))`, asserted exactly.
* The package grows about 3.7 MB, which the user accepted; nothing stored is redundant.
* The refit test runs in coverage only (user): every PR still runs it once.

## Gotchas / lessons
* New defaults that depend on context (model plus layout plus map) drew most findings, from four reviewers in turn. Test such rules at the decision-helper level and keep one end-to-end build per branch of the rule.
* Test-time cuts need a no-weakened-assertions check of their own: two assertions quietly weakened.
* A fixture swap changes CI time across many test files, not just the new one.

## Open threads
* #319 (R-side benchmarks) and the test-time issue start now. `bet_fit` starts at the optimum, so #319 decides its start.
* Design questions (bounds as table rows; a bundled model as one unit; growth extensions dropping the SC22 map) are in gap-routing for stage 1b.
