---
date: 2026-12-28
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [new-engine, selectivity, review, testing]
issues: [301, 417]
prs: [425]
title: PR 425 merged (#417, length within an age); the new engine's object reviewed twice (#301 B1)
---

## What happened
* **425 merged** into opal's `dev` (96d9bf53) by the user, #417 closed. On the new engine with the default preset, selectivity at length keeps its curve within an age, for the lengths and the weight of the catch (ENGINE-SPEC R58).
* **#301 part B1** (an `opal_obj` on the new engine, `opal_setup(cfg, engine = "event_walk")`) is built on fork branch `tmp-301-object` and was reviewed by two Claude reviewers; the default engine is unchanged. Last small fixes are running, then Gemini reviews it.

## Decisions (and why)
* User: every code part of #301 gets a second, stronger Claude reviewer, for design and to try to break it, before Gemini.
* An object of the new engine whose stored inputs differ from what the installed opal makes of its configuration is refused (`opal_engine_inputs_changed`) *(proposed)*: otherwise it would run on old inputs in silence.

## Gotchas / lessons
* With both a weight at age and a length-weight relationship, weight at age gives the average weight of an age class; the relationship gives only the ratio of the selected fish's weight to that average.
* A function that takes a user's `...` must not pass it on beside arguments of its own: `opal_compare(f = fit)` matched the gate's argument `fn`. Pass one list.
* An attribute on a list of functions (an RTMB object) is lost with `x[names(x)]` or `c(x)`; a mark in its shared environment is not.
* A checksum of the engine's code did not cover the code that makes the engine's inputs. One reviewer changed that code on purpose and nothing noticed.

## Open threads
* #301: Gemini on B1, then B2 (fitting on the new engine).
* When the new engine becomes the default: waits for the user.
