# #336 verb gaps and setup defects: worker notes

Fork branch `336-verb-gaps` (one commit, 0df7835, on upstream/dev 2aecdde). Design approved by the orchestrator, with item 5 changed (setup, not the verb).

## What changed
| Item | Change | Files |
| --- | --- | --- |
| 1 `weights()` | `lambda`, `var_adjust`, `n_cap`: one value, one per target (in `target` order), or named by target. Named = subset, others untouched; with `target = NULL` any known fleet/index may be named and gets a row. Unknown name -> `verb_unknown_target`; wrong length -> `verb_value` naming both sizes. A target given no value keeps `origin`. | `R/opal-verbs.R` |
| 2 `vary(by_mirror())` | `target` may be several names; loops the single-target path (same result as repeated calls). Other patterns with several targets: `verb_value`. Duplicates: `verb_value`; `of` among targets: `verb_mirror_self`. | `R/opal-verbs-vary.R` |
| 3 `init_from()` | New class `legacy_shape`: an element whose size differs from the configuration's (length 1 is still recycled) stops, naming both sizes. Sizes now come from `.opal_legacy_size()`, shared with the adapter. | `R/opal-legacy.R` |
| 4 `use = FALSE` | `opal_setup()` already compared only `use = TRUE` rows. The failing check was the **adapter** (`.opal_adapter_compositions`), which took `unique()` over all rows and named `r$target[1]`. It now uses the fitted rows (all rows if none is fitted) and names the fitted fleets and the columns that differ. | `R/opal-legacy.R` |
| 5 dispersion | In `opal_setup()`: an estimated `length_comp_theta`/`weight_comp_theta` row whose fleet's rows of that component are all `use = FALSE` is mapped off (adapter parameter table) and reported by the new message `setup_dispersion_unused`. The table is unchanged, so `use = TRUE` restores with no logic. Hand-fixed rows give no message. | `R/opal-setup.R`, `R/opal-legacy.R` |
| 6 `initial_f` | Don't require: a fleet with **no catch rows** and no `initial_f` row gets a fixed row at the engine's default (`log(1e-8)`, origin `"preset"`) in the adapter's parameter table (as the comp-theta rows already are). A fleet with catch and no row is still reported (`setup_parameter_value`). With no `initial_f` rows at all nothing changes. | `R/opal-legacy.R` |

CONFIG-SPEC: `weights()` and `vary()` rows, new `setup_dispersion_unused` (9.4, `**`) and `legacy_shape` rows; catalogue test lists `setup_dispersion_unused` as tested in `test-verb-gaps.R`.

## Item 6 justification
CONFIG-SPEC lists `initial_f` as a fleet parameter in the 0.2.0 layout (`log_init_F_f`, one per fleet, 1541) but `initial_state()` is documented (spec 1373, roxygen) to write fisheries only. Writing rows for index fleets would add meaningless fixed rows the user never asked for. The filled value is the engine's own default, fixed (not in `map`), finite; the test builds the objective and checks `fn` and `gr` finite at the start (with an index fleet).

## Regression tests, failing on dev
`tests/testthat/test-verb-gaps.R` (8 tests, ~11 s including package load; model builds are tiny). Run against dev's `R/` (stash of the changes): `[ FAIL 13 | PASS 8 ]`; with the fix `[ FAIL 0 | PASS 39 ]`. The full output on dev is in `dev-failure-output.txt`. Failing lines by defect:
* 3 `init_from()`: test-verb-gaps.R:88, 90, 92 (no error; scrambled values written silently).
* 4: :101 (error naming `'ll'`, the fitted fleet, when `ps` is disabled).
* 5: :124-126 (no message, `log_lf_tau` map keeps `ps` estimated).
* 6: :142 (`initial_f` of 'survey' missing).
* Verbs: :36, :57-61, :73 (vector rejected).

Fixture for 3: a 3-fleet configuration with a fit from a 4-fishery model (par_sel 4 x 6 against 3 fleets); 20-against-17 is the same shape error. The test does not build the review's actual split index model (needs a vignette-sized fit).

## Verification
* Full suite, `NOT_CRAN=true OPAL_SOURCE_ROOT=/home/user/opal`, `load_all`: 0 failures, 0 errors, 6 skips, 32 warnings (same kind as before: not checked against a dev baseline run).
* R CMD check: see end of this file.
* Slowest files unchanged (`test-opal-setup.R` 171 s, `test-opal-legacy.R` 164 s with load_all).

## Notes for the orchestrator
* Roxygen run with the installed roxygen2: only `vary.Rd` and `weights.opal_config.Rd` changed.
* The `weights()` docs now say `use = FALSE` also drops the dispersion estimate (via setup).
* For the IO yft article (PR 332 rebase): replace the per-fleet loop with `weights(cfg, "length_composition", var_adjust = c(...))`.

## R CMD check
`R CMD build --no-build-vignettes`, then `check --no-manual --ignore-vignettes --no-tests` (tests run separately above with NOT_CRAN and OPAL_SOURCE_ROOT): Status 2 NOTEs, no errors or warnings; examples OK (including the new `weights()` and `vary()` examples). The NOTEs are the hidden `.renvignore` and unimported `head`/`tail` in the composition code, neither touched by this PR.

## Review fixes (tmp-336-rebase)
S1 all mismatches in one `legacy_shape` error; S2 message wording per CONFIG-SPEC (is/are, fleet/fleets, it/them); S3 all-disabled component: first row stands in, setup and adapter agree; S4 the "fished fleet without a row" check is above `skip_on_cran()`; D1 several unnamed values need `target` (named otherwise; also settles nits 2 and 3); D2 §9 decision line; nit 1 `setup_defaults` skips mapped-off rows; nit 4 scalar-component message; nit 5 wording per element; nit 6 "no catch rows" in spec, code comment, roxygen and NEWS, test wraps messages in a handler. None of the nits was wrong. Refined article model: still 310 free parameters (it fits the multinomial for every fleet, so there are no theta rows to map off); the cached fit is unchanged and still the optimum. Full suite once: 0 failures, 0 errors, 11 skips (extended tier off).

## Gemini fixes (tmp-336-gemini-fixes)
B1 hash includes the unused-dispersion set (only when non-empty, so imported hashes are unchanged); B2/B3 `init_from()` dims, recycling, classed errors (`.opal_legacy_check_shapes`); B4/S4 `.opal_setup_effective_estimate()` in phases, random hyperparameters, print, defaults message, adapter; S1-S3 `weights()`; S5 positive in-calendar catch (`.opal_setup_fished_fleets`), missing `initial_f` rows checked in setup, `initial_f = 0` allowed; N1-N4; DQ1a documented in the message and CONFIG-SPEC; DQ2 keyed by (target, group), shared labels. New tests in `test-verb-gaps.R`; the ones failing on 2583552 are listed in `gemini-fixes-old-failure-output.txt`.

## Round 2 (tmp-336-round2-fixes, from a8692ca)
S1/S2: a new composition row takes `distribution`, `n_cap`, `add_to_comp`, `tails` from the component's fitted rows, else any row, else the defaults; the call's values override. S3: with `target = NULL` and a named vector, every argument applies to the named targets only (docs, CONFIG-SPEC). Tests for S1-S3 fail on a8692ca (`round2-old-failure-output.txt`: 5 failing tests of the new ones). Nits, all done and none wrong: N1 bounds/finite-start checks use the effective flag; N2 the "constant prior" clause is dropped under `prior_mapped_only`; N3 `summary(cfg)` counts with the helper; N4 "no positive catch in the model years" in roxygen, adapter comment, CONFIG-SPEC; N5 an empty element the configuration also lacks is skipped (and "values" in the message); N6 non-numeric or NA elements are a classed `legacy_argument` error; N7 the CONFIG-SPEC `weights()` row says one thing about new rows; the test file's `expect_message()` leaks are replaced by a muffling helper.

Design questions (proposals, not implemented):
* DQ1 (`n_cap` per target): keep the verb as is (it writes the table; setup checks the engine). Proposal: one sentence at `@param n_cap` and in the `weights()` details ("per-fleet caps set up on this engine only when equal, or for fleets with `use = FALSE`; stage 1b runs them"), and keep the example's unequal caps out of the headline test where it implies they run (the test checks the table, which is fine). Small docs change for the PR if wanted.
* DQ2 (partitions and new rows): the component-wide columns are one value per component across groups on this engine, so inheritance should look across all groups of the component (fitted rows first, same group preferred), not only the same group. Revisit with partitions in stage 11a; until then the groups are all `"all"`.
* DQ3 (several composition components per fleet): the unused-dispersion rule needs the component id in its key, `(component, target, group)`, and the type loop should come from a registry of component to data-specific parameters. Same as round 1 DQ3: stage 1b, routed.

## Round 3 (tmp-336-round3-fixes, from 9ed13a7)
B1 was already fixed by 7c45d59. B2: the adapter takes the recorded parameters and map only when no dispersion row is unused (the hash no longer includes the set; a fleet already left out at import is covered). B3: "fished" is positive catch on a calendar step (`.opal_catch_steps()`), tested both ways with `year_start_month = 10`. S1: a first composition row takes the preset's default distribution (Dirichlet-multinomial under the default preset) and always gets its dispersion row, so the order of names does not matter. S2: the "constant prior" clause only when a prior on the rows is active (not "none", `prior_lambda` > 0, the prior term used, not `prior_mapped_only`). N1-N5 and DQ1a done (N3's "dims on 1-D parameters" rejects matrices for vectors; `par_sel` accepts a matrix or a vector read in column order; N5's comment at the old line 137 was the one claiming the check named fitted fleets). The new tests fail on 9ed13a7 (`round3-old-failure-output.txt`: 11 failing).
