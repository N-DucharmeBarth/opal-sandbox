---
date: 2026-12-22
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
topics: [bias-adjustment, recruitment, compositions, residuals, release]
issues: [349, 357, 359, 368]
prs: [372, 374]
title: PRs 372 and 374 merged - raw inputs, OSA residuals, bias adjustment functions
---

## What happened
* PR 372 (#357): the help says that the raw `wcpo_bet` and `opaka` inputs are not ready to fit; a data list without the length vectors gets them from the grid fields. (#349): `include` in the `opal_osa()` table is `TRUE` only for finite residuals. No objective changes.
* PR 374 (#359, #368): `methot_taylor_ramp()` and `opal_bias_adjust()`; messages when the bias adjustment does not fit the estimation mode; a warning for composition samples in steps where their fleet has no catch. No result changes unless `opal_bias_adjust()` is called.

## Decisions (and why)
* `opal_bias_adjust()` refits once by default. B0 is then within 0.06% of the settled value on three models, and a message says how far the adjustment is from settled.
* Deviations shared by several steps or ages are refused: the prior counts every copy, so b = 1 - SE^2 / sigma_R^2 is wrong for them. On opakapaka in pairs, B0 comes out 6.2% too high under the model's own prior.
* A deviation fixed at a value other than 0 keeps its adjustment; one fixed at 0 gets 0.
* #368 only warns in 0.2.x; stage 1b predicts such samples from numbers and selectivity.

## Gotchas / lessons
* Issue #359 says b moves by at most 0.002 after one refit. From b = 1 it moves by up to 0.06; B0 hardly depends on the rest.
* An error size depends on its assumption: the first figure for shared deviations (1.8%) assumed a true SD of sigma_R, which the model's prior does not.
* A deviation that m steps share needs b = 1/m, not 1, when integrated or sampled.
* `init_from()` does not carry adjusted values into a configuration (#373).

## Open threads
* #369 (message on Dirichlet-multinomial rounding) is the last code change for 0.2.4; then the port to `main`.
