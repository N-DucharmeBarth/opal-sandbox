---
date: 2026-12-16
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [milestone-1, setup, validation, testing, review-workflow]
issues: [243]
prs: [313]
title: PR 313 merged - opal_setup() validation and engine inputs; about 45 setup gaps closed; fuzz test
---

## What happened
* PR 313 (#243) merged into opal dev (d121983). `opal_setup(cfg)` validates a configuration in plain R, in phases. It collects every problem of a phase into one `opal_setup_errors` condition, then builds the 0.2.0 inputs through the adapter. `opal_obj()` accepts the setup object; its 0.2.0 call form is unchanged.
* Every stage 1a reservation gets a stage message. A catalogue test ties the spec's §9 ids to the tests and runs in CI through `OPAL_SOURCE_ROOT`. A deterministic fuzz test (single random edits to the bundled configurations) runs in CI in about 1.2 min.
* Findings by source:
  * Claude pre-PR review: 5 should-fix;
  * Copilot: 21 (max depth);
  * fuzz test: 0 new, confirming 4;
  * reviewer's targeted edits: 2;
  * Copilot re-review (max depth, about 2400 credits): 16, one of them a regression from our own fix (`initial_f = 0`).
* Legacy identity (four bundled models) held throughout.

## Decisions (and why)
* The user stopped review rounds after the re-review: setup validates a very large input space and each pass found a new layer. The remaining work is in a setup-hardening issue (draft 21, milestone Stage 1b).
* Documented, not fixed: the format and structure phases, composition bins and duplicate keys report their first problem only (the helpers are shared with `opal_config()`).
* A share label tying length and age selectivity is rejected (`setup_share_conflict`); namespacing would break legacy map levels.
* The #243 worker was replaced by a fresh Sonnet session at 640k context ($42), at the user's suggestion.

## Gotchas / lessons
* Validation code needs adversarial, line-level probing. A design-level review and random fuzzing both under-find; targeted edits and Copilot found most of the gaps.
* Fix rounds can regress (a "no zero on a log scale" rule broke `initial_f = 0`): run every bundled import after each validation change.

## Open threads
* Setup-hardening issue (to post); #245, #248, cleanup PR; then the end-of-wave DESIGN.md proposals.
