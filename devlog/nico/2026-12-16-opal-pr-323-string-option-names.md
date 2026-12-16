---
date: 2026-12-16
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [configuration, api, deprecation, stage-1a]
issues: [245]
prs: [323]
title: PR 323 merged - exported functions take option names; integer codes deprecated
---

## What happened
* PR 323 (#245) merged into opal dev (bc1b524).
* The exported functions that took integer codes now take names, and integers warn with class `opal_fn_integer_code_deprecated`:
  * `sel_length()`, `convert_ss3_selex_to_rtmb()` and `convert_rtmb_selex_to_ss3()`;
  * `prep_lf_data()` and `prep_wf_data()`;
  * `get_bias_adj_vector()`, which takes a logical.
* One lookup, `.opal_option_codes` (R/opal-forms.R), feeds the adapter and the resolver. Unknown names raise `opal_fn_option`, and a wrong number of forms raises `opal_fn_option_length`.
* Reviews:
  * Opus pre-PR: 1 blocking, 3 should-fix, all from the contract sweep;
  * one fix check;
  * one doc/spec round, checked by the orchestrator;
  * Copilot (balanced): 1 finding, an unclassed error in `get_bias_adj_vector()`, missed by Claude except as a nit.

## Decisions (and why)
* The data list keeps the integer codes: the engine is unchanged, and stage 1b replaces it.
* A failed fix check did not rerun the full suite locally; PR CI covered it and was green.

## Open threads
* Engine-side names arrive with stage 1b; the vignettes move to `opal_config()` in #248.
