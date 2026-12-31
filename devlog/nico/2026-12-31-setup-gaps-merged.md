---
date: 2026-12-31
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [setup-checks, dispersion, encoding]
issues: [427, 301]
prs: [436]
title: opal_setup() stops for five mistakes it let through
---

## What happened
* opal pull request 436 merged (#427). `opal_setup()` now stops for Dirichlet compositions without a dispersion row, a version or a missing fleet name where it makes no sense, two timing rows for one thing, a length-weight value of 0 or below, and names that are not readable text.
* Gemini reviewed the estimates and comparisons of #301 (B3). Rulings in `orchestration/opal-stage-1b-2/prs/301-names/triage.md`.

## Decisions (and why)
* `opal_compare()`: other bin edges, and truncated against pooled compositions, give no `delta`. This is the orchestrator's reading of the rule of 2026-12-30.
* `init_from()` stops between models in different units; it does not convert. Length-weight, catchability and spreads would need it too.

## Gotchas / lessons
* Dirichlet compositions without a dispersion row were fitted with theta held at 1, without a word.
* Two reviewers had tried `opal_compare()` with many differences, and neither tried other bins. A list of what a likelihood is made of, checked item by item against what the comparison reads, would have found it.
* A test list of names that repeats the rule of the code repeats its mistakes. Derive it from the specification.

## Open threads
* #304 and #301 B3 merge `dev` and are opened next.
