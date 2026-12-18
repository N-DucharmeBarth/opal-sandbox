# 338-cleanup: worker notes

Fork branch `338-milestone-1-cleanup` (base dev 361e3e9). Design accepted by the orchestrator, with rulings (check in `opal_build()`; class names; spec rows; build timings).

## Deviations from the design message and findings

* **A6 / opal_baseline.** The design message said opal_baseline still holds the -1. It does not (#324 fixed it); wcpo_bet holds the only -1. The existing test (`test-biological-validation.R`, "wcpo_bet's -1 ... opal_baseline has none") already covers baseline. New: `test-cleanup-338.R` checks opaka, io_yft and the bundled data lists have no invalid catch, and `opal_diagnose()` of opaka has no warning.
* **A2, second reproduction.** `list(r = TRUE, ri = FALSE, intern = TRUE)`: `r` and `ri` both resolve to `ridge.correct`, which stays after `intern` is dropped, so renaming still left duplicate names and `opal_obj()` failed on the printed snippet. The snippet now also drops the later entry of a kept duplicate pair (the first stays) and says so. This is a judgement call: such an object could never be built (MakeADFun matches both to one formal), so there is no setting to preserve.
* **F1 (#284), estimability probe with a PD Hessian: not changed.** `test-blas-check.R` ("faults found from an estimability error are warned about when the check passes", l.188) and the `opal_check()` roxygen make the probe on an estimability error with a PD Hessian intentional (the Hessian test factorised the matrix that `check_estimability()` could not, which a faulty BLAS explains). I found no reading of F1 that removes it without contradicting both, and the F1 text is not in the sandbox. I only added a comment saying why. Needs the orchestrator's ruling if F1 meant something else.
* **G1 (#284):** comment reworded; `metrics$hessian_error` already took any error.
* **`weights()` zero-length vector:** the message no longer shows `c(ll = NA)` on dev (verified, test added).
* **Stale roxygen at R/config-parameters.R (#246 review 5):** already correct on dev (the text there says the legacy preset writes none and the default preset writes them), nothing to fix.
* **update-benchmark-baseline.R:** the subset path already keeps the baseline's top-level metadata on dev (`benchmark_updated_metadata()`, #321, with a test). Added `cpu_models` at the top level (the AMD/Intel mix) and a test. The partial `measurement_runs` entry listing all 25 cases is not changed.
* **OPAL_BENCHMARK_LAYER test:** parses `dev/run-benchmark-ab.R` and asserts the `Sys.setenv(OPAL_BENCHMARK_LAYER = "timing-ab")` call exists and precedes `source()`; skipped when `dev/` is absent (built package).
* **New spec rows** for `obj_index_q_length` and `bounds_layout` in CONFIG-SPEC section 9 (next to `data_catch_invalid`, whose row says where it is now raised). The catalogue test covers only `setup_` and `stage_` ids; it passes.
* A4: `opal_read(rebuild = TRUE)` validates before `opal_build()`/`opal_rtmb()`, since a built object's runtime would otherwise come from the cache without `opal_build()` checking its data.

## Held nits not done (with reasons)

* #244 review 3 (test gaps, `verb_form_reset` text in section 9.3, `?form` "fixed length selectivity" wording), #242 review 3 N1-N4, #242 Copilot re-review nits (unequal init on a shared element, indices-table reorder hash, spec row placement), #279 final review N2 (comment reflow): the review files that define them (`review-3.md` of #244 and #242, the Copilot re-review files) are not in the branches I can read, and the backlog text alone does not say which lines or what wording. Each of these changes behaviour or spec text that deserves its own look (hash of the cpue table, silent drops), so I left them in the backlog rather than guess. Say if you want them with the review files attached.
* Done from #279 re-review 2: an empty name no longer yields a no-op drop line (`nzchar`), the message says why inert entries are dropped, the local `quote` no longer shadows `base::quote`, and the MakeADFun formals lookup is one helper.
* #246 review 5: test message noise (not located), DQ about a kept dispersion row changing meaning (a decision, left).

## Verification

See the report to the orchestrator (suite, R CMD check, timings; timings are also in pr-draft.md).

## Condition class of the unsupported `makeadfun_args` error

`.opal_check_makeadfun_args()` raises it with plain `stop(call. = FALSE)`: the error is unclassed (class `simpleError`/`error`/`condition`). There is no `opal_makeadfun_unsupported_args` class on dev, and this PR does not add one; the existing behaviour is kept. A6 as corrected by the orchestrator: wcpo_bet warns (kind "negative", fleet 12); opal_baseline, opaka and io_yft are clean. The tests and notes already say so.

## After reconciliation (head 1394dc2)

Spec tests imported; 15 duplicate worker tests removed (the runner-layer test went with the spec one); `opal_update()` runs the index-q check; the recovery notes name the dropped entries (`ri`/`r`, `inter`); failed-line wording kept, spec string changed. Full suite 1183 tests, 0 failures; R CMD check with tests: 2 NOTEs, both on dev.

## After the pre-PR review (fork `tmp-338-review-fixes` 7710955, `tmp-338-docs` dd4c5f7)

* S1: the q-length check uses the engine's index count (`max(n_index, largest CPUE index)`); S2: the catch remedy depends on the object (`opal_obj`: `opal_update(x, data = )`; legacy fit: edit, `save_opal_fit()` to a new path or with `overwrite = TRUE`, `opal_read()`; `opal_obj()`/`opal_update(data = )`: none); S3: `plot_*()` build with `.opal_build(catch = FALSE)`, and `project_selectivity()` does not refuse; builders, `opal_project()`, MCMC, jitter and grid refuse; S4: classes documented, `bounds_layout` is raised at build; S5: #242 review 3 N1/N3/N4 done (N2 was fixed on dev), #244 N1/N2 already fixed on dev, the rest left (see "Left for later" in pr-draft).
* Left, no decision needed: review nits N2 (the in-memory snippet starts `y <- x`; the message says so), N6, N7 (the snippet calls internal `opal:::.opal_stored_model()`), N8 (pre-existing).
* Docs tidy (dd4c5f7): the legacy remedy names `overwrite = TRUE`; `project_selectivity()` is listed as not refusing (spec row, ?opal_build, NEWS), with a test assertion.

## After round 2 (fork `tmp-338-round2-fixes` d8ed699, on dd4c5f7)

* S1: the legacy-fit remedy no longer keeps the stale optimum: correct the cells, rebuild unfitted with `opal_obj(x$data, x$parameters, x$map, random, bounds, control, makeadfun_args, metadata)` and refit. I used `opal_obj()` rather than `opal_from_legacy()`: a legacy fit holds engine-format data and no calendar, which `opal_from_legacy()` needs. The test builds a fit optimised with -Inf (opaka, cell [3,1,1]), runs the printed code on the fit with the cell set to half its catch (not the original value), and refits.
* S2: the q length check in `opal_update()` runs after the default-parameter reset (test: opal_baseline with data cut to one index builds; supplied parameters still checked). S3: `cpu_models` is the full run's CPU for a full run, the previous list plus the run's CPU for a subset run, and absent when no run recorded one.
* Nits done: N1 (inert note per entry), N3, N4, N5, N6 (spec text for the order error; opal_grid records the error per scenario). Not done: N2 (the snippet's internal `opal:::.opal_stored_model()`: an exported resolver is a decision), N7 (the snippet's `x <-` is used by the spec tests; the spec-test grep of a comment is the spec author's file), D1-D3.

## Text follow-ups (fork `tmp-338-text` aa5c986, on d8ed699)

?opal_io's legacy remedy lists `makeadfun_args` and `metadata` as the message does; the message says `x` is `readRDS(file)` when it comes from `opal_read(file)` (remedy `fit_file`; test strings updated). pr-draft.md finalised (title on line 1, blank line, body).

## Gemini review (fork `tmp-338-gemini-fixes` f0f92f7, on `tmp-338-rebased` d119a15 = dev 8ee5dd9 + the PR)

B1 legacy random flag on a fixed row: decided once before the bounds (test builds with a non-default bound); B2 no `n_index` counts one index (wcpo_bet added to the spec test cases, "1 index" grammar); S1 default-origin `log_cpue_q` sized to the data (first value recycled), supplied checked; the end-to-end test (baseline cut to one index builds with one q, each with a gradient) is in the extended tier (47 s); S2 `upper` names checked; S3 test-cleanup-338.R now 9 s (was ~57 s), rows refreshed; S4 a first run starts `measurement_runs` and `cpu_models`; N1-N5 done (the unused local was `formal` in test-spec-338-makeadfun-args.R); DQ1 `catch = FALSE` exempts only -Inf; DQ2 "(x$parameters are the estimates under the invalid catch; use your own starting parameters)"; DQ3 refused in `opal_check_makeadfun_args()` (unclassed, as its neighbours); DQ4 backlog; DQ5 documented in dev/update-benchmark-baseline.R.
