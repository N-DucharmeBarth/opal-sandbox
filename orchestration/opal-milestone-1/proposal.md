# Milestone 1 proposal (sent to the user 2026-12-10)

## Candidates
* **A (recommended): "Configuration contract and stage 1a"**, due 2027-02-26.
  Decisions D1-D4, then stage 1a work W0-W8. Key tests (§8.1): golden tests
  exact; adapter data list identical for every bundled model; every setup
  message triggered by a test; verbs and direct edits give identical tables.
* **B: "Configuration contract"** (decisions + 1a spec only), due 2026-12-23;
  stage 1a a second milestone. Fast but thin.
* **C: "April 2027 frozen release"** (stages 1a, 1b, 5-7 partial, 8, 11a,
  minimal 3, converter), due 2027-04-23. Matches the work-plan deliverable;
  ~30 issues, most not specifiable before 1a exists.

## Draft issue list for A
Decisions (§11), closed by a DESIGN.md PR moving the answer to §9:
* D1 State carries a partition axis from stage 1b (proposal: yes, length 1 when unused).
* D2 v7 contract reservations: sex, any number of areas, data slots for CAAL, tagging, genetic samples (proposal: reserve all; CAAL firm stage July-Sept).
* D3 Calendar defaults: default event resolution (quarters/months/per model), season-to-month table, annual catch with several catch months (equal split vs must state).
* D4 Meaning of the work plan's "Baranov" deliverable: stage 10 before April or not (affects schedule).

Stage 1a work (PR-sized):
* W0 1a specification: table schemas, function signatures, setup-message catalogue (`dev/` doc PR); depends D1-D3.
* W1 `opal_data()`: catch, indices, compositions, fleets tables in calendar time, validation.
* W2 calendar and `opal_config()` object; default tables from data and dt.
* W3 Configuration tables: parameters and likelihood.
* W4 Configuration tables: timing, versions/version_map, recruitment (L), spawning (W), at today's engine's scope.
* W5 Legacy preset: `opal_config(preset = "legacy")`, `opal_from_legacy(data, calendar)`, temporary adapter to today's data list; identical for every bundled model; golden tests.
* W6 `opal_setup()` validation; every documented setup message triggered by a test.
* W7 Verbs at 1a scope (`timing()`, `vary()`, `weights()`, `priors()`, ...); verbs vs direct edits identical.
* W8 String option names replace integer codes (selectivity types; invariant 9).
* (docs: each W item documents its tables and wrappers together; a vignette closes the milestone.)

Existing issues: none absorbed. #134 becomes stage 5 (`vary(selectivity, by = blocks())`); #142 stage 4+; #220-#227 are 0.2.0 maintenance.
