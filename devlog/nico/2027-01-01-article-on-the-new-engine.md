---
date: 2027-01-01
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [documentation, vignettes, pre-release]
issues: [301, 306]
prs: [445, 446, 447, 448, 449, 450]
title: One article on the new engine for the pre-release
---

## Done
* Merged: readable names (447), benchmarks of the new engine (445), the memory setting (446, closes #411). Opened: import (448), catchability (449), follow-ups (450).

## Decisions (and why)
* **User: the pre-release 0.2.9003 gets one new article, "A first assessment on the new engine", and a note with a link in the existing ones,** so that the `dev` site stays useful. All eight articles use today's engine, and NEWS is filled in only at a pre-release. The full refresh waits for the change of default (#306), because defaults still change.

## Learned
* Side by side on one machine the new engine builds IO yellowfin in 9 s instead of 53 and bigeye in 6 instead of 51; a gradient is 13 to 17% faster for these two and 5% slower for Opakapaka.
