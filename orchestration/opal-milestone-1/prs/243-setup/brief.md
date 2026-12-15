# #243 opal_setup() and validation: worker brief (wave 3 orchestrator, draft 2026-12-15)

Status: DRAFT. Start only after PR 290 (#270) merges, since #243 touches `R/opal-object.R` and `R/opal-fit.R`. Rebase the plan onto whatever of PR 289 (#246) and PR 291 (#285) has merged by then. If either is still open, list the overlap in the early design message.

Issue: upstream #243, text in `../../issue-draft-11-opal-setup-validation.md`. Spec: opal `dev/CONFIG-SPEC.md` (§5, §6.1, §7 stages, §8 legacy, §9 message catalogue). DESIGN.md §2 (principle 3), §5-8 (invariants 2, 4, 5, 9, 10).
Base: upstream `dev` after PR 290. Fork branch `243-setup`. Sandbox branch `claude/opal-milestone-1-243-setup`.

## Core scope (issue)
* `opal_setup(cfg)`: cross-table validation in plain R, with messages in the user's terms. It then builds the 0.2.0 inputs through #242's adapter.
* `opal_obj()` accepts the setup output (A10: `opal_obj(setup, control, metadata, makeadfun_args)`; fit options stay arguments).
* Every §9 setup message triggered by a test. `opal_setup()` on every bundled legacy configuration gives the same `opal_obj()` objective as 0.2.0 (and the golden Opakapaka).
* `print.opal_setup()`, plus a table of the messages setup issued (A13).

## Routed items (`../../gap-routing.md`; spec text in this PR unless noted)
* Validation: U6 (read-only settings; stale row counts); A8 (reject a `target` on settings that define none); A14 (message when both `phases` rows and `parameters.phase` are set).
* Wiring from #241: `.opal_composition_mapping()` (setup_bins_rebinned), tails pooling, `.opal_check_structure()`, setup_bins_grid_short. Also tails on a weight sample lying inside one converted model bin, and the plus bin's finite upper edge.
* From #239: `.opal_catch_steps()` re-check of split-row steps (DQ3).
* R1 (phased random effects, #281 option 1): §5.9 text; on the 0.2.0 engine a random row free before the last phase is rejected with a stage message naming stage 1b.
* Reservations, as setup checks plus spec text. Each is rejected with a stage message, never a format error:
  * R1 `setup_config_format`;
  * R2 `move()` keys, `matrix_at_age`;
  * R3 recruitment deviation targets (`stage_recruitment`);
  * R4 non-NA `version_map$month` (`stage_versions`);
  * R5 `recruitment_distribution` (`stage_area`);
  * R6 spline form options as fixed parameter rows, forms `cubic_spline` and `cubic_spline_monotone`, slot counts from the registry, never a fixed 6 (`stage_selectivity_form`);
  * R7 group offsets (`stage_sex`);
  * R8 outputs (`stage_outputs`);
  * R9 joint sex x length compositions;
  * R10 ageing error, `age_composition`, `conditional_age_at_length`;
  * R11 `logit` reserved (`setup_transform`);
  * R12 initial state (`stage_initial_state`);
  * R13 retention and discards;
  * R15 `catch_sd`.
* Spec sentences: D6 (§5.9 `target` keying), C1 (§5.5 covariates), C10 (Q5 per-year creep).
* Selectivity: `selectivity_at_length` rows and form `"fixed"` on `selectivity_length` are rejected with `stage_selectivity_form` (§9.5, stage 5).
* Compositions: reserve the distribution name `"dirichlet_multinomial_saturating"` in the spec (engine later).
* Diagnostics: an effective-n / theta-at-bound message, sharing code with #246's `opal_data_weights()`.
* A warning for versions with no observations. A check of length-basis vectors when n_len == n_age (#246 now refuses user vectors there; setup re-checks edited configurations).
* Catchability (#285 narrowed D5): setup message when a catchability version is fixed, or shared across indices, on the 0.2.0 engine (centred unit until stage 1b). The analytic form stays rejected (`stage_catchability_form`, stage 8 / not before 1b).
* Form registry (user, 2026-12-14): setup's stage checks read one registry. Do the refactor here, or propose it for stage 1b in the early design message.
* Setup messages listing the defaults #246 wrote (#246 writes the rows and the config-time message).

## Early design message (before code)
Send the orchestrator: the entry-point signature; how the adapter is called; where each routed item lives (file and function); which items are spec text only; the registry decision; the test plan for "every §9 message triggered"; and file overlap with any open PR.

## Coordination and rules
* Avoid editing files of open PRs. If unavoidable, list the lines.
* Push the PR branch only before the pre-PR review. After any review, fix commits go to a `tmp-*` fork branch, and reach `243-setup` only after the orchestrator's scoped fix check (README "Review tiers").
* NEWS entry in `pr-draft.md`.
