---
date: 2026-12-30
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [opakapaka, biology]
issues: [360]
prs: []
title: The bundled Opakapaka example is corrected right after 360
---

## What happened
* Follows `2026-12-30-first-age-zero.md`: the example's growth is one year ahead. Issue text: `orchestration/opal-stage-1b-2/issue-draft-04-opaka-growth.md` (branch `claude/opal-1b-orchestrator-2`); the user posts it.

## Decisions (and why)
* **User: correct it in a pull request of its own right after #360**, not when the pages are redone for the new engine. It is where most people meet opal, and it shows recruitment in the wrong years. The price: its stored fits and pages will probably be made again later.
* Tests that compare the engines, or opal with 0.2.1, keep a fixed copy of today's inputs.

## Gotchas / lessons
* None new.

## Open threads
* The issue is to be posted; date after #360 (26 January).
