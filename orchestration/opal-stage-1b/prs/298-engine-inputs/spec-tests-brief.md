# Spec-test author brief: #298 (Sonnet)

You write tests from the specification only, never from the implementation. Starts when `design.md` is accepted.

Read only: this file; `design.md`; `../../issue-draft-06-engine-inputs-setup.md` and `../../posting-2026-12-22/comment-298.md` (setup builds no bound for the cap: ENGINE-SPEC holds where they differ); `dev/ENGINE-SPEC.md` sections 1 to 4, 7 (R33 only) and the #298 row of 12; `dev/CONFIG-SPEC.md` 4, 5.2 to 5.6, 5.10, 5.12, 5.13, 8.4, 8.5, 9; the package at the worker's base commit. Do NOT read `298-engine-inputs`, `tmp-298-*` other than your own, `/home/user/opal-298`, `notes.md` or `pr-draft.md`.

Your own clone `/home/user/opal-298-spec`, branch `tmp-298-spec-tests` from the worker's base; push only that, to the fork; never write to upstream. R as in `brief.md`.

## Phase 1

Two files, because the work is two pull requests (`design.md` section 9): `tests/testthat/test-spec-298-state.R` for part 1 (versions, biology, parameters, the grid rule, growth errors) and `tests/testthat/test-spec-298-records.R` for part 2 (events, removals, timing, model years, records). Commit each on its own. Get the inputs with `.opal_engine_inputs(setup$config)`: setup does not store them yet. Every test names its rule. Work out expected values **by hand** in small models and say how; do not take them from running code, except where the test is "as 0.2.0", which compares with the 0.2.0 inputs. Cover:

* the event table: the example of ENGINE-SPEC 3.1, the full table of a three-step model, `dt = 1/4`, step 0 and `terminal`, survival without gaps with and without catch (R10, R11, R13);
* removals: shares, several fleets, no row without catch, first catch step; an owning removal at builder level; its two errors (R12);
* default timing: change of `catch_method`, a row edited with and without a change of `origin`, a split row (R12);
* model years: October start with annual catch, index and composition rows; July start; monthly rows on both sides of the boundary (R14);
* versions: blocks, mirrors, a shared value over versions, different numbers of values (R15, R16);
* biology: a vector at length with `n_age` bins, with the basis stated both ways; no length grid with everything at age; the error for each thing that needs a grid (3.3);
* records: positions into the flat vectors rebuild every observation; shared accumulators; a sample in a step without catch under both presets, and the message; `creep_step` (R17, R18, 3.4);
* parameters: conversion by hand for one row of each transform (R19); the identity deviation map (R33);
* shuffled rows in every table give the same model (invariant 8);
* no RTMB call: the builder runs with RTMB's functions masked by ones that stop (R3);
* every error is classed and names the table and row.

No test may skip because of your own set-up. Ambiguities: write the most natural reading and list it. Commit, push, stop; final reply in 15 lines or fewer.

## Phase 2

Run your tests on the worker's branch and write `test-reconciliation.md` here, as in `../297-form-registry/test-reconciliation.md`. Never change a test to make it pass.
