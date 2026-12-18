# #337 step (b): implementation notes

Fork branch `337-selectivity-impl` (opal), base upstream `dev` fd984a9 (CONFIG-SPEC 5.12a merged in PR 343). Specification: `dev/CONFIG-SPEC.md` section 5.12a. Brief: `brief-impl.md` on the orchestrator branch.

## Design (approved by the orchestrator)

* One module, `R/opal-selectivity-units.R`, has all the unit maths: the per-kind conversions (`.opal_sel_to_engine()`, `.opal_sel_to_natural()`), the grid of a quantity (`.opal_sel_grid()`: model length bin midpoints, or the engine ages times `dt`), the row context (form, slot, kind, `mu`, `s`), the clamp rule, the setup checks and the text of `summary()`.
* Slot names and kinds live in the form registry (`R/opal-forms.R`, `.opal_selectivity_slots`). A **kind** (`loc`, `width`, `dnwidth`, `shape`, `prob`, `unused`) fixes the row transform, the prior family, the default prior SD, the unit and the slope of the conversion. Nothing else knows a slot's formula.
* The generic `.opal_parameter_to_engine()` and `.opal_prior_to_engine()` stay as they are for the other families. `opal_setup()`'s adapter (`.opal_adapter_parameters()`, `.opal_adapter_priors()`) calls the module for `par_sel` only; `opal_from_legacy()` and `init_from()` call the same functions the other way.
* The legacy record still restores the source's engine values for an unedited row, so an unedited import is bit for bit.

## What changed

| Area | Change |
|---|---|
| `R/opal-forms.R` | `.opal_selectivity_slots`: names, kinds and the age display names of the three forms |
| `R/opal-selectivity-units.R` (new) | conversions, grids, context, default priors, bounds and prior conversion, setup checks, `summary()` text |
| `R/opal-config.R` | `config_format` 2 |
| `R/config-defaults.R`, `R/opal-verbs-form.R` | natural starts and bounds, default priors per kind, the no-grid rule and its message |
| `R/opal-verbs.R` | `slot =` in `parameter_values()` and `priors()`; `"logitnormal"`; student and beta rejected on selectivity |
| `R/opal-setup.R` | format 1 rejected; row transform per slot; prior family check; the check function `.opal_setup_check_selectivity()` in the values phase; slot names in problem labels |
| `R/opal-legacy.R` | adapter conversion (init, bounds, priors, default-bound tolerance, init clamp); import (`config_selectivity_clamped`); `init_from()` |
| `R/opal-config-summary.R` | `summary()` of a configuration lists the slots by name |
| `R/opal-estimates.R` (new) | `opal_estimates(fit, cfg, sdreport = NULL)` |
| `dev/CONFIG-SPEC.md` | the "not raised yet" markers removed from the seven ids |
| `vignettes/io-yft-new-interface.qmd` | writes `slot = "descending_width"`; the cache is unchanged (it holds engine fits) |
| `dev/vignettes/io-yft-matches-0.2.0.qmd` | writes 0.2.0's selectivity priors per slot kind through the package's internal conversion |
| Tests | new `test-selectivity-units.R`; updated setup, verbs, legacy, config and catalogue tests |

## Deferred until #342 merges (orchestrator's instruction)

* `opal_obj(setup)` display metadata: #342 already keeps the minimum under `configuration$setup`.
* `opal_estimates(fit, cfg = NULL)` reading that metadata: it takes `cfg` explicitly for now.
* The `opal_compare()` relabel and the `summary.opal_obj()` slot names.

## Checks

See `pr-draft.md` for the numbers that go in the PR.

## Spec observations

1. Existing tests compared recomputed `par_sel` bit for bit with the source. 5.12a says natural to engine round-trips to about 5e-14 (rounding of the slot), so those assertions now use 1e-12. An unedited import is still exact through the legacy record.
2. Without a length grid (no compositions and no `length_bins`) there are no natural units to write, so `opal_config()` writes no selectivity rows (B1). Two tests expected the engine-slot default rows and now expect none.
3. The adapter's `par_sel` prior `par2` is per element (a matrix) because a location's SD in cm is divided by `s`. The engine and the objective are unchanged.
4. `setup_selectivity_grid` cannot fire on this engine's configurations (the grids are equally spaced); its test mocks the grid.
5. `setup_selectivity_no_grid` is reached only when a configuration has selectivity rows and no grid (for example age selectivity without `n_age`); a configuration with one length bin fails the row-count checks first.
6. `opal_estimates()` computes the `sdreport` itself (`RTMB::sdreport(opal_rtmb(fit))`) unless one is given.

## Changed assertions (reviewer checklist)

Line numbers are those on dev fd984a9. "Tolerance 1e-13" means `expect_equal(..., tolerance = 1e-13)`, used only where the recomputed (table) path is the one tested. Every assertion on a path through the legacy record stays `expect_identical`.

| file:line | old | new | why |
|---|---|---|---|
| test-opal-legacy.R:139 | `expect_identical(out$parameters[par_names], src$parameters[par_names])` (recomputed, `legacy = NULL`) | identical for all but `par_sel`; `par_sel` with tolerance 1e-13 | recomputed natural → engine rounds in the last ulp (2e-16 to 9e-16 measured); the record path is tested separately and stays identical |
| test-opal-legacy.R:491-493 | `par_sel[2, ]` identical to the table's `init`; `[2, 5:6]` identical to -9 | converted `init` through the module, tolerance 1e-13 | table holds natural values; recomputed path |
| test-opal-legacy.R:497 | `par_sel[-2, ]` identical to source | tolerance 1e-13 | recomputed path (the verb edit invalidates the record hash) |
| test-opal-legacy.R:506 | prior `dnorm` with scalar `par2` | `par2` per element (matrix) | a location's SD in cm is divided by `s`, so `par2` differs by slot |
| test-opal-setup.R:779 | `setup$inputs$parameters` identical to `setup_quiet(opaka())` | identical except `par_sel`, which uses 1e-13 | the versions edit invalidates the record: recomputed path |
| test-opal-structure.R:70 | `config_format` 1 | 2 | spec |
| test-config-biology.R:226-230 | engine slot formulas on `s$init` (`sel_logistic(mids, s$init)`, `mean + a sd`, `exp(b) sd`) | `s$init[1] == left`, `s$init[2] == peak - left`, transforms `none`, `log` | rows are natural values |
| test-config-biology.R:235-236 | no compositions: 12 default rows, `init` 0 | no rows | B1: no grid, no natural units |
| test-config-biology.R:247-251, 257, 265 | curves evaluated at `s$init`; prior `normal` x 6 | curves at `sel_engine(cfg, s)`; priors `normal, logitnormal, lognormal, lognormal, logitnormal, logitnormal` | natural rows; per-kind priors |
| test-config-biology.R:325 | `check("selectivity", "normal", 2)` | families in `normal/lognormal/logitnormal`, centre = `init`, lognormal SD in {1, 2}, location SD = 2 grid SDs | per-kind default priors (5.12a) |
| test-config-parameters.R:77 | all selectivity priors `normal`, SD 2 | families as above, centre = `init` | per-kind default priors |
| test-config-parameters.R:116-119 | fleet without compositions: `selectivity_length` and `recruitment_deviation` rows, 26 rows | `recruitment_deviation` only, 20 rows | B1 |
| test-opal-verbs.R:36-37 | `with_selectivity()` computed priors from the old form | sets the form first | priors are per kind of the version's form |
| test-opal-verbs.R:394-395, 968-969 | `lower` = `c(-7, ..., -10, -10)`, `init[5:6]` = -9, `upper` = 7 | the natural conversion of those engine values (`expect_equal`) | natural bounds |
| test-opal-verbs.R:398, 601 | age `form()` on a config without `n_age` | `setting(cfg, "n_age", 12L)` first | age selectivity needs the age classes (no_grid) |
| test-opal-verbs.R:745 | `sel$init[c(3, 6)]` identical to 0 | engine slots of the rows equal 0 | natural rows |
| test-opal-setup-catalogue.R | ids listed | seven ids added (six setup ids tested in test-opal-setup.R; `config_selectivity_clamped` in test-opal-legacy.R) | catalogue |

New tests: `test-selectivity-units.R` (round trips, curves, bounds, clamp, grid, `opal_estimates()`, `summary()`, explicit `length_bins` without compositions), `test-opal-setup.R` (the six messages, bound recognition, objective identity on `opakapaka`, `io_yft` and `opal_baseline` with the record dropped), `test-opal-legacy.R` (clamp on import, `init_from()` clamp and bundled-fit objectives), `test-opal-verbs.R` (`slot =`).

## Rebase onto dev 361e3e9 (#336 merged)

Two conflicts, both kept on both sides: the finite-init check in `.opal_setup_check_parameter_values()` (#336's precomputed `est[i]` plus `!is_sel[i]`) and the "elsewhere" list of `test-opal-setup-catalogue.R` (`setup_dispersion_unused` and `config_selectivity_clamped`). #336's `.opal_setup_effective_estimate()`, the unused-dispersion rule and the fished-fleet check are unchanged. After the rebase the full suite has 0 failures (11 skips). Head: ec833ff, on `337-selectivity-impl` and `tmp-337-rebased`.

R CMD check with tests on ec833ff (rebased): 0 errors, 0 warnings, 2 notes. io_yft setup: 5 interleaved rounds, +3.8% on the median, selectivity code about 0.4% of one call by Rprof; no `tmp-337-setup-perf` branch made.

## Review fixes (fork branch `tmp-337-review-fixes`, from ec833ff)

Review: `review.md` on `claude/opal-milestone-1-337-impl-review` (0 blocking, 7 should-fix, 7 nits, 5 design questions). One commit, afe8ff3. Every new test fails on ec833ff, except the pins that describe behaviour that was already right (format 1, slopes, age grid, clamp ranges), which kill the listed mutants.

| Item | Fix | Test |
|---|---|---|
| S1 | `setup_share_conflict` when selectivity rows sharing a label are of different slot kinds (same kind keeps working); spec 5.9 row and a "Sharing" bullet in 5.12a | `test-opal-setup.R` "sharing a label must be of the same slot kind" |
| S2 | `opal_estimates()`: one row per `engine_name`, labelled by the first version | `test-selectivity-units.R` (mocked `opal_par_index`) |
| S3 | `opal_estimates()` stops with class `opal_estimates_config` if the fleets, forms, bases, length grid or age classes differ from the fit's | `test-selectivity-units.R` |
| S4 | `opal_from_legacy()` refuses (`legacy_not_imported`) a `len_mid` that is not the settings' uniform grid | `test-opal-legacy.R` |
| S5 | a finite bound outside [0, 1] on a probability slot is a `setup_parameter_value` problem | `test-opal-setup.R` |
| S6 | `config_selectivity_clamped` says when a clamped slot's prior is not centred on the sentinel and by how much the objective changes once the tables are recomputed; spec sentence corrected | `test-opal-legacy.R` (the claimed change equals the measured one) |
| S7 | objective identity at 1e-13 (three places); tests for the double normal width slope, the age grid in years, format-1 rejection and the clamp ranges, and `init_from()` at p = 20 | `test-opal-setup.R`, `test-selectivity-units.R`, `test-opal-legacy.R` |
| N1 | logistic and Richards ascending L95 messages say "the curve never reaches 95% within the grid"; spec 9.4 text | n/a |
| N2 | `form()` doc: `start` and `end` at 0.000123 | n/a |
| N3 | article: the descending width is a half-width from the end of the plateau; it prints `summary(cfg_r)$selectivity` | extended article tests not rerun |
| N4 | selectivity prior problems name the slot and version | n/a |
| N5 | one `setup_selectivity_no_grid` per quantity in the row-count check instead of a message per version | n/a |
| N6 | `slot` with `index`: "give `slot` or `index`, not both." | n/a |
| N7 | pr-draft says 1e-13 | n/a |
| D5 | one paragraph in the article: the default location prior is wide (114 cm) until the default-priors work | n/a |
| D1-D4 | routed; no change | |

Decision for the orchestrator: none needed. The Richards `descending_offset` implausible-width wording is unchanged ("still rising"); only the L95 cases changed (N1).

## Head 54a3d39

Round 2 fixes (f7cfc52, `tmp-337-round2-fixes`) and the two tests of `tmp-337-tests` (54a3d39) are on `337-selectivity-impl`; `pr-draft.md` describes that head.

## Gemini review fixes (fork branch `tmp-337-gemini-fixes`, from 54a3d39)

Triage: `gemini-review.md` on the orchestrator branch. Head fb019e0 (three commits). Each test fails on 54a3d39 (checked by running the new tests against a worktree of it); B1, B2, S1 call the exported `opal_estimates()` on the bundled fits (opakapaka, `io_yft_age_sf_fit`) and a fresh double Richards fit.

| Item | Fix |
|---|---|
| B1 | the age check compares `seq(min_age, length n_age)` (what `opal_model()` evaluates) and gives a classed error when `cfg` has no `n_age` or `min_age` |
| B2 | the width guard runs per version before de-duplication, takes the slots the fit does not estimate from `fit$fit$parameters$par_sel`, and shares `.opal_sel_width_findings()` with `opal_setup()`; descending_offset says "still rising" |
| B3 | `.opal_setup_check_selectivity()` converts every selectivity row with a grid and reports non-finite engine init (`setup_parameter_value`) and prior parameters (`setup_prior`) |
| S1 | `opal_estimates()` validates `cfg` (and the fit) before the sdreport and the empty-selectivity return, accepts `sdreport = FALSE`, classes bad arguments (`estimates_argument`), suppresses the NaN warning; tests on real fits |
| S2 | the clamp message's objective change includes `lambdas$prior`, `prior_mapped_only` (fixed slots) and a clamped prior centre |
| S3 | the io_yft half of the `init_from()` objective test is extended-tier; csv rows refreshed (local) |
| S4 | `config_format` 2 in the docs and CONFIG-SPEC 5.2; `config_default_priors` and `verb_form_values` rows; 5.12a "Fit outputs" says what waits for the #342 follow-up; `estimates_argument` row; NEWS stays in the PR text |
| N1 | `len_mid` without the bin fields is `legacy_not_imported` (the check moved before the first use) |
| N2 | `slot` on a form without named slots says so |
| N3 | age data-derived starts add `min_age / dt - 1` steps (the class positions were read as engine ages); test with `min_age` three steps later |
| N4 | "still rising" wording, A95 for age, "1 selectivity slot ... lies", the stale `.opal_selectivity_forms` comment, tests for each width-guard branch |
| DQ1 | natural-value checks, `summary()` and the guards ignore groups other than "all" |
| DQ2, DQ3 | routed |

## Gemini fix check (FG1-FG5) and the rebase onto dev 8ee5dd9

Fork branches: `tmp-337-final` (fb019e0 plus one commit) and `tmp-337-rebased2` (8503613, 11 commits on upstream/dev 8ee5dd9; clean rebase). The full suite on 8503613: 0 failures, 20 skips; R CMD check with tests: 0 errors, 0 warnings, 2 notes.

| Item | Fix |
|---|---|
| FG1 | test that `.opal_estimates_table()` passes every cell (not the de-duplicated table) and the fit's `par_sel` to the width guard: a mocked `opal_par_index` gives one estimated element to two versions, and fleet_2's fixed `l50` is read from the fit (shifted in the test copy). Fails under both mutants |
| FG2 | the finite-value check skips rows with an NA `lower` or `upper` (left to the NA-bound check); test fails on fb019e0 |
| FG3 | tests: validation before `sdreport()` (mocked to fail), no warning leaks, a prior centred on the sentinel claims no change |
| FG4 | CONFIG-SPEC `config_default_priors` row matches the message |
| FG5 | "its natural unit" in the singular clamp messages, the spec row and 5.12a |

Test-time rows (local measurements): `test-opal-setup.R` 180.2 s, `test-opal-legacy.R` 157.5 s, `test-selectivity-units.R` 18.7 s (before FG1/FG3 tests, which add under 3 s).
