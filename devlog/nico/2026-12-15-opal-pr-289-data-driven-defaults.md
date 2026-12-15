---
date: 2026-12-15
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [milestone-1, configuration, defaults, compositions, biology]
issues: [246]
prs: [289]
title: PR 289 merged - data-driven defaults, biology(), Dirichlet-multinomial default, opal_data_weights()
---

## What happened
* PR 289 (#246) merged into opal dev (549945f):
  * `opal_config(data, biology = biology(...))` builds a complete starting configuration from the observations and a few biological inputs. Each default is a table row, and a message names the rule that produced it.
  * Data-derived starts: B0 from catch, selectivity from pooled compositions, catchability from the index's geometric mean (centred unit).
  * Default priors under the default preset.
  * The new `opal_data_weights(fit)`: each component's and fleet's share of the objective, and effective n.
* Reviews: five Claude rounds (pre-PR, then fix and rebase checks) and Copilot (9 comments: 8 fixed, 1 refused with a classed error). Two scoped Sonnet fix checks. Two rebases (onto #242 and #285).

## Decisions (and why)
* Dirichlet-multinomial (linear) is the default composition likelihood under the default preset, so the data weigh themselves. Experiment: every bundled model passes except WCPO bigeye B, which hits a genuine harvest-penalty check.
* One rule: every dispersion row, Dirichlet or Dirichlet-multinomial, is estimated with the normal(0, 2) prior under the default preset; legacy keeps it fixed with no prior.
* A length-basis vector on a grid with as many bins as ages is refused, because the 0.2.0 engine would read it at age. Generated defaults are written at age instead.
* Legacy `opal_fit(data, obj, opt)` objects are refused by `opal_data_weights()`: a second, untested path was not worth it.

## Gotchas / lessons
* Copilot found nine real edge cases after five Claude reviews. It and Claude find different things; keep both.
* A rebase can hide a semantic conflict: #285's new `version_map$month` broke #246's writer with no textual conflict. Run the full suite with NOT_CRAN=true after every rebase.

## Open threads
* Saturating Dirichlet-multinomial name reserved in #243; engine later.
* Kept dispersion rows change meaning when weights() switches distribution (follow-up).
* #248 vignette documents the Dirichlet-multinomial default and opal_data_weights().
