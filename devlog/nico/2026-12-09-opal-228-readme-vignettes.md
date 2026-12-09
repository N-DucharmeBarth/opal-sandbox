---
date: 2026-12-09
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KPXVpkcWTGaKZVgDu
topics: [docs, readme, vignettes, workflow, orchestration, review, design]
issues: [228]
prs: [229]
title: "#228 README and vignettes for 0.2.0 (PR #229); pre-PR review step, approval routing, session names"
---

## What happened
* #228 (README and four vignettes for 0.2.0, text only) done as one PR, #229, into `dev` (`a40d077`); #228 closed by hand. Status: `opal-patches/228-readme-vignettes/STATUS.md` (on `claude/opal-228-orchestrator`).
* Sonnet worker built `179a3d0`; a new pre-PR reviewer (Sonnet, ~3 min, report only) found 1 should-fix (rebuild section in seasonal-cpue-impact still said v5, though README now links there for v5 -> v6) and 4 nits; a Sonnet fixer added `cf3457d`. CI green at first opening.
* The joint docs-only `dev` -> `main` (with the DESIGN.md PR) is owned by the DESIGN.md orchestrator (session_01DnfY2GNPCVuE5LwauCmzan).

## Decisions (and why)
* Pre-PR review worker for every PR, report only, before the user opens it (ORCHESTRATION.md §6, reviewer prompt): backstops Copilot when its tokens run out; fixes land before CI. Four required areas (bugs, consistency, downstream, test integrity); the listed items are examples.
* Workers act autonomously; every approval goes through the orchestrator to the user.
* Session titles: `Orchestrator: <job>` and `Worker: <job>; <task>`.
* Design alignment is checked mainly at planning, with the reviewer as backstop (design questions, never blocking), against opal's new `dev/DESIGN.md`; handed to a separate orchestrator.

## Gotchas / lessons
* Create workers and readers with `extra_allowed_tools` (send_message, add_repo, register_repo_root, Bash, file tools): the issue reader's `send_message` sat on a permission prompt nobody watched. Entries the orchestrator lacks are dropped silently.
* An archive by the user did not take: the "archived" worker kept running while a restarted one started, both aimed at one branch. Check `get_session` status before restarting a worker.
* A reader's output can be read from its transcript (`list_events`, kind `user`) if its message stalls.
* Docs PRs: the reviewer checks claims against the code, no R needed; worth it (found a contradiction the worker's own grep missed).
* Not runnable here: `check_pkgdown()` (no R `quarto`), shields.io badges; CI covered them.
* Costs: workers ~$0.85 and ~$0.60 (duplicate), reviewer ~$0.76, fixer ~$0.46, reader ~$0.01.

## Open threads
* Joint docs-only `dev` -> `main` and the DESIGN.md PR (other orchestrator).
* Merge `claude/opal-228-orchestrator` and `claude/opal-design-doc-orchestrator` (ORCHESTRATION.md changes) into sandbox `main`, with the user's OK.
* `dev` pkgdown run 48255017752 (release follow-up) still unchecked.
