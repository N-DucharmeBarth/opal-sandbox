# #243 opal_setup() and validation: worker notes

Worker session: https://claude.ai/code/session_01DnfY2HY3uKWGG2SsMPWhvQ
Fork branch `243-setup` (not created yet). Base: upstream `dev` after PR 289 (#246) and PR 291 (#285) merge; the orchestrator names the commit.

## Early design (sent to the orchestrator 2026-12-15, before code)

Read on upstream dev 5a24c5c plus the diffs of 246-data-driven-defaults and 285-format-reservations.

### 1. Entry point

```r
opal_setup(cfg)                       # -> class "opal_setup"
opal_obj(setup, control = NULL, makeadfun_args = list(), metadata = list())
print(setup)                          # print.opal_setup()
```

* `opal_setup()` runs, in order: the format check (`config_format`, `.opal_config_check()`), settings, structure (`.opal_check_structure()`), calendar and split catch steps, references and row counts, parameters and priors, likelihood and bins (`.opal_composition_mapping()`), phases, then the engine (section 9.5) checks, then the adapter.
* Errors stop at the first failing check (as `opal_data()`, one condition per call). Messages and warnings are signalled as they arise and also recorded.
* Returned object: `list(config = cfg, inputs = list(data, parameters, map, bounds, random, phases), messages = data.frame(id, kind, text), engine = "0.2.0")`, class `"opal_setup"`. `print.opal_setup()`: calendar, fleets and indices, estimated-parameter count (a `share` level counts once), rows by origin (default / data / preset / user), and the messages table (gap A13).
* `opal_obj()`: if `data` inherits `opal_setup`, it takes `parameters`, `map`, `random`, `bounds` and `phases` from `setup$inputs`; giving any of those as well is an error (`setup_argument`, new). Fit options (`control`, `makeadfun_args`, `metadata`, `model`) stay arguments (A10). The object's layout is unchanged (no new fields, so the saved-fit contract stays v6); `configuration$origins` read "supplied".

### 2. The adapter

`.opal_adapter(cfg)` stays the only writer of 0.2.0 lists; `opal_setup()` calls it once after validation. `.opal_adapter_supported()` (the adapter's own subset of section 9.5) moves into setup's stage checks; the adapter keeps a one-line guard for direct internal calls. The `prep_lf_data()` misaligned-bins warning is replaced by `setup_bins_rebinned` from `.opal_composition_mapping()` (spec 8.3 says so): the adapter muffles that one warning when setup has already reported the samples, after a test that the mapping's fractional overlap equals `prep_lf_data()`'s rebin matrices on io_yft_obs (the bins prototype found they agree).

### 3. Where each routed item lives

New files: `R/opal-setup.R` (opal_setup, print, message recording, validation driver and the 9.4 checks not yet written), `R/opal-setup-stage.R` (9.5 stage checks, one function per id), `R/opal-forms.R` (registry, point 5), `tests/testthat/test-opal-setup.R`, `tests/testthat/test-opal-setup-catalogue.R`.

| Item | Where |
|---|---|
| U6 read-only settings / stale rows | setup: calendar vs settings (`setup_calendar`, exists); per-step, per-age, per-bin row counts vs `n_age`, steps, grid (`setup_parameter_value`, "wrong length"); split catch rows whose step no longer matches year/month (`setup_calendar`; answers spec §10 Q4 and DQ3 by rejecting, with "rebuild with opal_config()") |
| A8 target on a setting that defines none | `setup_setting` (exists for global settings; extended to every setting whose registry entry has no target kind) |
| A14 both `phases` rows and `parameters.phase` | new M `setup_phase_table` |
| #241 wiring | `.opal_composition_mapping()` (setup_bins, setup_bins_rebinned), tails pooling and `min_size`/`max_size` against the grid (`setup_likelihood`), `.opal_check_structure()`, `setup_bins_grid_short` (mean length at the oldest age + 2 SD from the growth rows, plain R through 0.2.0's growth functions); a weight sample lying inside one converted model bin (`setup_bins`, detail text); the plus bin's finite upper edge (message text in `setup_bins_rebinned` / grid-short, no numerical change) |
| #239 DQ3 split-row steps | as U6 |
| R1 phased random effects | spec §5.9 text; setup: a random row free before the last phase is `stage_random_effects` with text naming stage 1b (#281); its hyperparameter rule `setup_phases` |
| Reservations | registry entries + structure options so every reserved name passes the format check and is rejected by a stage check: R1 `setup_config_format` (new E; value above the package's); R2 `move()` keys / `matrix_at_age` -> `stage_area`; R3 deviation rows with a target or a group other than "all" -> `stage_recruitment`; R4 non-NA `version_map$month` -> `stage_versions`; R5 `recruitment_distribution` -> `stage_area`; R6 spline forms and option rows -> `stage_selectivity_form` (slot counts from the registry); R7 group rows inside a version -> `stage_sex`; R8 non-default outputs -> `stage_outputs`; R9 sexed likelihood rows -> `stage_sex`; R10 `ageing_error`, `age_composition`, `conditional_age_at_length` -> new `stage_age_data` (after April); R11 `logit` -> `setup_transform`; R12 initial-state rows, `initial_catch` component, `version_map` step 0 -> `stage_initial_state`; R13 `retention`, `discard_mortality`, `discard`, `retained_composition` -> new `stage_retention` (after April); R15 `catch_sd` -> `stage_catch_likelihood` |
| D6, C1, C10 | spec text only (§5.9 keying restated, §5.5 covariate sentence, §10 Q5 per-year creep) |
| Selectivity `selectivity_at_length` / `"fixed"` length | `stage_selectivity_form` (stage 5) |
| `"dirichlet_multinomial_saturating"` | spec name + option list; setup rejects it with new `stage_distribution` (after April); see Q3 |
| Effective n / theta at bound | see question Q2 |
| Versions with no observations | new W `setup_version_no_data` (a catchability version none of whose steps has index rows; a selectivity version none of whose fleets has catch, index or composition rows in its steps) |
| Length-basis vectors when n_len == n_age | new E `stage_vector_basis` (stage 1b): 0.2.0 tells age from length by vector length |
| Catchability fixed or shared on 0.2.0 | new M `setup_catchability_centred` ("fixed/shared in the centred unit until stage 1b") |
| Analytic catchability | `stage_catchability_form` (exists in adapter; moves to setup) |
| Defaults #246 wrote | one M `setup_defaults` per call (counts of rows with origin default/data by quantity; full list in `print()`) |
| Observation units | `setup_units_converted` (adapter already converts catch; setup issues the one message, spec 5.12) |

Spec text only: R1 §5.9 random-phase sentence; R3, R5-R7, R9-R13, R15 key rules and names (§5.7, 5.9, 5.10, 7.2); R11 §5.9 three rules; D6, C1, C10; saturating DM name; §9.4/9.5 rows for every new id; §6.1 `opal_obj(setup, ...)`; §10 Q4 closed.

### 4. Spec-text-only vs code

Code: every 9.4/9.5 id above, the registry, opal_setup/print/opal_obj. Text only: D6, C1, C10, R11 rules 1-2, and the meaning sentences of R3, R5, R7, R9, R12 (their stage checks are code).

### 5. Form registry

Proposed for #243: `R/opal-forms.R` with one list `.opal_forms`, one entry per (quantity, form): parameter names, slot count (a number, or a function of the version's option rows for splines), option-row names, estimated slots, the stage it runs from on this engine (`"1a"` or a stage). Setup's stage checks and `.opal_check_structure()`'s option lists read it (`.opal_quantities$...$forms` becomes derived from it; one edit in `R/opal-structure.R`). `.opal_selectivity_forms`, `.opal_form_parameters` (verbs, #246's hook) and the adapter's form-to-code map are not moved in #243; a test checks they agree with the registry. Moving the verbs, #246's defaults and the adapter onto it is the stage 1b opening task (DESIGN proposal already collected). Reason: those files are #246's and moving them in #243 widens the PR and its review.

### 6. Test plan: every §9 message triggered

* `test-opal-setup.R`: one `test_that()` per id of §9.4 and §9.5 (and the new ids), each building the smallest edited configuration (from `opal_config(io_yft_obs-like small data)` and the legacy opakapaka config) and expecting the condition class `opal_<id>` and a fragment of the text.
* `test-opal-setup-catalogue.R`: a table of the ids tested; a test that reads `dev/CONFIG-SPEC.md` from the source tree (skipped when absent: dev/ is build-ignored) and checks every §9.4/9.5 id not marked "from stage n" is in that table, and every id signalled in `R/` with prefix `setup_`/`stage_` is in the spec.
* Legacy acceptance: for opal_baseline, opakapaka, wcpo_bet, io_yft: `opal_obj(opal_setup(opal_from_legacy(...)))` gives `identical()` `fn(par)` and gradient to `opal_obj()` on the source lists; the golden Opakapaka test also runs through `opal_setup()`.
* Default preset smoke: `opal_setup(opal_config(io_yft_obs, biology = ...))` builds and `fn(par)` is finite.

### 7. File overlap with open PRs (289, 291)

Both will have merged before code. Files they touch that #243 edits: `dev/CONFIG-SPEC.md` (§5.2, 5.5, 5.7, 5.9, 5.10, 5.12, 6.1, 7.2, 9.4, 9.5, 10), `R/opal-structure.R` (option lists, registry hook), `R/config-parameters.R` (registry rows for reserved parameter names), `R/config-likelihood.R` (reserved component and distribution names), `R/opal-legacy.R` (adapter guard, warning), `R/opal-object.R`, `NAMESPACE`, `_pkgdown.yml`. Read-only use: `R/opal-data-weights.R` (`.opal_dispersion_bounds()`).

### Questions (defaults in brackets; proceeding with them)

* Q1. Errors: first failing check only, or collect all setup errors into one condition? [first only, as opal_data()]
* Q2. Effective-n / theta at bound needs a fit; setup runs before one. [setup: one M `setup_composition_n` per call listing composition fleets whose median input n exceeds 1000 under the multinomial (WCPO bigeye's case), pointing to Dirichlet-multinomial and `opal_data_weights()`; theta at bound stays in `opal_data_weights()` (#246), sharing nothing new. Alternative: a post-fit message in `opal_fit()` using `.opal_dispersion_bounds()`, which widens the PR into the fit path]
* Q3. New ids: `setup_argument`, `setup_config_format`, `setup_phase_table`, `setup_version_no_data`, `setup_catchability_centred`, `setup_defaults`, `setup_composition_n`, `stage_age_data`, `stage_retention`, `stage_vector_basis`, `stage_distribution` (saturating DM). [all as listed]
* Q4. Registry scope as point 5 [setup-facing registry in #243, consolidation at stage 1b]
* Q5. `opal_obj(setup)` keeps the object layout unchanged (no stored configuration) [yes; storing the configuration in the object is a stage 1b / contract question]
* Q6. Design: invariants 2, 9 (choices resolved in setup), principle 3. No conflict found with DESIGN §5-7.

## Orchestrator's answer (2026-12-15)

Accepted with changes: errors collected per phase into one condition (test: two independent reference errors), Q2 default, Q3-Q5 yes, `opal_obj()` 0.2.0 form unchanged (setup dispatched by class; `setup_argument` only with a setup object). Base 5a24c5c; new files first; shared files after PRs 289 and 291 merge.

## Progress

* 3444592 -> rebased onto aa6b48c (PR 291 merged): 300a50c new files (`R/opal-forms.R`, `R/opal-setup.R`, `R/opal-setup-stage.R`, tests), 99b245a tests, e961020 NAMESPACE/Rd (the fork's document.yaml had pushed 992cb96 "Update documentation" because NAMESPACE was not committed: same roxygen output as local; replaced), 294c645 structure check reads the registry (`R/opal-structure.R`, touched only by 291).
* Full suite on 5a24c5c + new files: 897 results, 0 errors, 2 failures = the two catalogue tests (spec text pending, expected), 6 skips.
* `test-opal-setup.R`: 40 tests pass; skips: wcpo_bet objective (its bundled list has no len_lower, does not run as given; input identity is the check) and stage_year_start (needs #246's biology(); helper `setup_small_config()`).

## Decisions made while implementing

* Bounds are checked on estimated rows only: the bundled models hold fixed double-normal slots at -9 outside -7..7, which 0.2.0 ignores.
* Selectivity form "fixed" on the age component is `stage_selectivity_form` too (the adapter rejected it with `setup_option`; 0.2.0's `sel_fa_external` is not imported).
* A configuration without biology (default preset before #246): `setup_no_version` naming the missing quantities, and `setup_setting` for n_age, in the references phase (the adapter would otherwise fail with an R error).
* `setup_version_no_data` and `setup_catchability_centred` run in the engine phase, before the adapter.
* The structure check reads quantities and forms from the registry (`.opal_structure_quantities()`); the verbs keep `.opal_quantities`, so `form()` does not accept reserved forms. Reserved quantities need not cover every target. `version_map` step 0 is valid (R12) and ignored by `.opal_version_lookup()`.
* `stage_composition_form` and `stage_biology_timing` fire only with non-zero timing or several pulses (spec 8.4: otherwise equivalent on this engine).

## After PR 289 merges

Rebase; spec text (§5.2, 5.4, 5.5-5.7, 5.9, 5.10, 5.12, 6.1, 7.2, 9.4, 9.5, 10); `setup_small_config()` tests with biology(); check #246's default-preset configs through setup (dispersion rows, default priors, catchability start); `setup_defaults` against #246's origins; full suite, R CMD check, catalogue test.

## Ready for review (2026-12-15)

Fork `243-setup` @ 8c5cfab, base upstream `dev` 549945f (#246 and #285 merged). Commits: f5da15c new files, f962ca2 tests, 2d3b402 roxygen, 0daa37d structure check reads the registry, 8c5cfab spec, pkgdown, smoke test.

Verification:
* Full suite from source with NOT_CRAN=true (`testthat::test_dir()` after `load_all()`): 941 results, 0 failures, 0 errors, 5 skips. Catalogue test passes both directions (every §9.4/9.5 id not "from stage n" tested; every `setup_`/`stage_` id in `R/` in the spec).
* `R CMD check --no-manual --ignore-vignettes` (tests included, NOT_CRAN unset): Status 2 NOTEs, both pre-existing (`.renvignore` hidden file; `head`/`tail` globals in the composition-scheme code); tests FAIL 0, PASS 10863, SKIP 24 (the catalogue tests skip in the built package because `dev/` is build-ignored; the legacy-objective tests skip on CRAN).
* Default preset on io_yft_obs with biology(): setup in ~7.6 s (adapter ~5 s, the new checks ~1 s), finite objective.

Files changed vs 549945f: new `R/opal-forms.R`, `R/opal-setup.R`, `R/opal-setup-stage.R`, `man/opal_setup.Rd`, three test files; edited `R/opal-object.R` (dispatch), `R/opal-structure.R` (registry quantities, reserved outputs, step 0), `dev/CONFIG-SPEC.md`, `NAMESPACE`, `man/opal_obj.Rd`, `_pkgdown.yml`. Not edited (not needed): `R/config-parameters.R`, `R/config-likelihood.R`, `R/opal-legacy.R` (reserved names live in the registry; the adapter keeps its guard; setup muffles prep_lf_data()'s misaligned warning).

Open for the reviewer / orchestrator:
* wcpo_bet's bundled data list has no `len_lower` and does not run as given; its setup check is identity of inputs only.
* Moving the verbs, #246's defaults and the adapter onto the registry: stage 1b proposal (DESIGN end-of-wave).

## Review fixes (review on claude/opal-milestone-1-243-review @ 17c658c)

One commit c9753c8 on 8c5cfab, fork branch `tmp-243-review-fixes` only (243-setup untouched).

* S1: the `stage_vector_basis` test now reaches the check (biology at age with n_age = n_len = 10, then maturity's basis edited to length; #246's biology() refuses such vectors itself). Catalogue: new test that every listed id is asserted by name (quoted, or as class `opal_<id>`) in its test file. Mutation: dropping the id's emission fails the test; renaming the asserted id fails the catalogue.
* S2: `.opal_setup_free_phases()` (rows x phases, from the `phases` table when it has rows, else the phase column) feeds both the R1 stage check and the sigma_r rule (`.opal_setup_check_random_hyperparameters()`, now also run in the table branch). Test with a `phases` table; mutant (ignore the table) fails it.
* S3: new phase "counts" after "references" (row counts, split steps, catch shares, biology). Test: a selectivity row moved to version 'nowhere' gives one problem; the row count problem alone is in phase "counts", worded "needs one per slot of form \"logistic\" (6); element 1 is missing". Mutant (row counts back in references) fails it.
* S4: documented, not collected: `.opal_config_check()` and `.opal_check_structure()` are shared with `opal_config()`'s round trip, which stops at the first problem; threading `issue` through ~40 abort sites in two merged files is not a contained change. Stated in the roxygen, spec §6.1 and §9 intro, and the PR text; collection there is left for stage 1b.
* S5: `OPAL_SOURCE_ROOT: ${{ github.workspace }}` in R-CMD-check.yaml and test-coverage.yaml; `source_root()` in the catalogue test reads it first and errors when it is set but holds no dev/CONFIG-SPEC.md (checked: OPAL_SOURCE_ROOT=/nowhere gives errors, not skips). Local `R CMD check` with it set runs the catalogue tests (see below).
* Nits: N1 at most five problems per (parameter, version), then "{n} more rows with problems" (test); N2 non-opal warnings recorded with id NA (print shows "engine"); N4 header; N5 "not scheduled" instead of "after April" (registry and spec). N3 not done (registry consolidation is the stage 1b task).

Design questions (my view):
* DQ1: agreed; already in the end-of-wave proposal (form registry).
* DQ2: leave as is in 1a. The adapter writes 0.2.0's fixed ADREPORT set whatever the outputs table says, so accepting a reordered table or an ADREPORT flag turned off would be a setting the engine silently ignores; `stage_outputs` for any change is the honest 1a behaviour. Relaxing (order ignored, flags honoured) belongs with stage 1b's outputs; worth a DESIGN §11 line.
* DQ3: a survival version with deviation "none" is a no-op; accepting it would be harmless but `process_error("survival")` always writes deviations, so the case only arises from hand edits. Leave as is.
* DQ4: agreed; hand the mapping to the engine inputs in stage 1b (the 1b engine takes the mapping matrices directly).

Verification of c9753c8: touched tests (test-opal-setup.R 44 pass, 1 skip = wcpo_bet objective; catalogue 3 pass); full suite from source with NOT_CRAN=true 945 results, 0 failures, 0 errors, 5 skips; `R CMD check --no-manual --ignore-vignettes` with OPAL_SOURCE_ROOT set: Status 2 NOTEs (pre-existing), tests FAIL 0, PASS 10892, SKIP 22 (the catalogue tests now run: 24 skips before).

## Fix check of c9753c8 (review 5a3423a): F1-F3 in 37cc2b9 (on c9753c8, tmp-243-review-fixes)

* F1: `id_asserted()` in the catalogue test: comments dropped; counts `expect_setup_error()`/`expect_setup_message()` with the id as second argument, `expect_s3_class(x, "opal_<id>")`, and `class = "opal_<id>"` only inside a positive `expect_error/warning/message/condition()` (the nearest `expect_*()` call above; `expect_no_*()` excluded). A test of the matcher covers comments, `expect_false(inherits(...))`, `expect_no_message(class =)` and handler names. The reviewer's M7 (weak test + id in a comment + check dropped) now fails the catalogue.
* F2: the bins test asserts a `messages` row with id NA, kind "warning", phase "inputs" for prep_lf_data()'s narrower-bin warning; M6 (not recorded) fails it.
* F3: spec §9.5 `stage_catch_likelihood`: "not scheduled", and names `catch_sd` (R15).
* Runs (NOT_CRAN=true, OPAL_SOURCE_ROOT set): test-opal-setup.R 44 tests, 0 failures, 1 skip (wcpo_bet objective); catalogue 4 tests, 0 failures, 0 skips.

## Copilot review of PR 313 (C1-C21): a5ddfb2 on 37cc2b9, fork tmp-243-copilot-fixes

One commit (themes a-e in its message). Every fixed comment has a test named "C<n>: ..." that fails on 37cc2b9 (all 20 confirmed failing there; C18's test reworked to the case where the old code errors). C20 documented (roxygen, spec §6.1) like S4. Adapter (C10): only the base-version loop skips the reserved quantities; identity round trips unchanged (test-opal-legacy.R 44 and golden Opakapaka pass). New safety net: an ordinary R error after problems in a phase is reported with them.
Replies: `copilot-replies-313.md` (one per id, each ending with the footer).
Runs: test-opal-setup.R 65 tests, 0 failures, 1 skip; catalogue 4, 0 failures (OPAL_SOURCE_ROOT set); full suite NOT_CRAN=true 967 results, 0 failures, 0 errors, 5 skips; R CMD check (OPAL_SOURCE_ROOT set) 2 NOTEs (pre-existing), tests FAIL 0, PASS 10992, SKIP 22.
A fuzz test (tmp-243-fuzz, other session) is to be cherry-picked here when it lands.

## Fuzz round: efea548 on tmp-243-copilot-fixes

5b5d200 = cherry-pick of the fuzz commit 0ab5361 (tests/testthat/test-opal-setup-fuzz.R); efea548 empties `fuzz_known_failures` and extends the C13 test to NA indices on other parameters (G4).
* On a5ddfb2 with OPAL_FUZZ_ALL=true (1 min 58 s): all 247 cases pass the property; F026 and P01-P07 (G1-G6) all end in classed errors (C2, C3, C13, C19). Outcomes: 189 classed error, 35 built, 23 same inputs as base. Nothing left to fix; the known-failure list is empty.
* Runs at efea548 (NOT_CRAN=true, OPAL_SOURCE_ROOT set): fuzz default 1.35 min, 2 tests, 0 failures, 0 skips; test-opal-setup.R 65 tests, 0 failures, 1 skip (wcpo_bet objective); catalogue 4, 0 failures; full suite 969 results, 0 failures, 0 errors, 5 skips; R CMD check 2 NOTEs (pre-existing), tests FAIL 0, PASS 11001, SKIP 24 (the two fuzz tests skip_on_cran without NOT_CRAN).

## Fix check 2 (review 624de42): 7de060e on tmp-243-copilot-fixes

* G1: `.opal_setup_log_zero_ok` ("index_extra_sd"): 0 on a log scale is a value only there; elsewhere fixed or estimated 0 is setup_parameter_value ("0 on its log scale ..."). Bundled models checked: only index_extra_sd holds init 0; other log rows use 0 only as a lower bound. Test: growth_L1 fixed 0 rejected; index_extra_sd fixed 0 builds log_cpue_tau = -Inf.
* G2: weight branch min_size > max_size check (test on opal_baseline).
* N1/N2: spec §9 intro (C20 limits, safety net, fuzz), roxygen (safety net), pr-draft (limits, safety net, review-round checks, fuzz, verification numbers, NEWS). N3: fuzz counts safety-net problems as findings; bounds hint "0 and Inf on this log scale" for log rows.
* Runs (NOT_CRAN=true, OPAL_SOURCE_ROOT set): test-opal-setup.R 65 tests, 0 failures, 1 skip; fuzz 2 tests, 0 failures (1.2 min); catalogue 4, 0 failures.

## Copilot re-review of PR 313 (R1-R16), follow-up worker (2026-12-16)

Fork `tmp-243-copilot2-fixes` @ 45d5567 on 7de060e (7cf107e code, tests, spec; 45d5567 fuzz test). Replies: `copilot-replies-313-rereview.md`.

* All 16 fixed; none rejected. R9 is rejected-at-setup (`setup_share_conflict`), not namespaced (adapter map levels are identity-bound). R7 runs in the diagnostics phase (needs the engine inputs for a vector at length).
* The fuzz test's new drop-all edit found one more class: dropping every `index_extra_sd` or `index_hyperstability` row passed setup and failed `opal_obj()`; now required. Also silent but harmless today: dropping all `initial_f`, `index_creep`, `length_comp_theta`, `initial_deviation` or bias-adjustment rows passes and builds (defaults); not changed.
* Known-failure list empty. Fuzz: default run and `OPAL_FUZZ_ALL=true` 263 pass; `OPAL_FUZZ_N=1200 OPAL_FUZZ_SEED=7` 1208 pass.
* Full suite (NOT_CRAN=true, OPAL_SOURCE_ROOT): 985 results, 0 failures, 0 errors, 5 skips. `R CMD check --no-manual --ignore-vignettes`: 2 NOTEs (the two known ones), tests OK. Catalogue tests pass (no new ids).
