# #243 opal_setup() and validation: pre-PR review

Reviewer session: https://claude.ai/code/session_01DnfY2KSKvY1QDZMzzNrk8a (report only; nothing pushed to the fork).
Target: fork `243-setup` @ 8c5cfab, base upstream `dev` 549945f. Read: CLAUDE.md, ORCHESTRATION.md (reviewer prompt), the milestone plan, brief, gap-routing, issue draft 11, worker notes and pr-draft (sandbox e3af937), DESIGN-relevant spec sections.

**Counts: 0 blocking, 5 should-fix, 5 nits, 4 design questions.**

## Should-fix

### S1. `stage_vector_basis` is listed as tested but no test triggers it (verified)
`tests/testthat/test-opal-setup.R:517-524`. The test sets `length_bin_count` to `n_age` (opakapaka: n_age 44, grid 17 bins), which makes the length-basis maturity and fecundity vectors stale. Setup stops in the references phase with two `setup_parameter_value` problems ("has 17 rows but needs one per length bin (44)"), and the test only asserts `opal_setup_errors`. With the id dropped (hook in `.opal_setup_phase()` ignoring it), the whole file still passes, the only one of 17 sampled ids to do so. The check itself works: on opakapaka with `n_age` set to 17, `.opal_stage_check_vector_basis()` issues `stage_vector_basis` for maturity and fecundity.
The catalogue test (`test-opal-setup-catalogue.R`) did not catch it because `setup_catalogue_tested` is a hand-written list.
**Fix:** build the case the other way round (n_age = n_len with vector rows matching), or call the check directly, and assert class `opal_stage_vector_basis`. In the catalogue test, also check that each listed id appears quoted in `test-opal-setup.R` (or the file named in `setup_catalogue_elsewhere`). That one grep would have caught this.

### S2. Phased random effects (R1) pass setup when a `phases` table is used (verified)
`R/opal-setup-stage.R` (`.opal_stage_check_deviations`, `if (!nrow(cfg$phases))`) and `R/opal-setup.R` (`.opal_setup_check_phases`, which returns before the hyperparameter rule when `phases` has rows). Opakapaka with estimated recruitment deviations `random = TRUE` and a `phases` table that frees B0 only in phase 2 builds an `opal_setup` with no message. On 0.2.0 the deviations are then integrated out in phase 1, not penalised fixed effects as spec §5.9 (R1) says. That is the silent difference the stage message is there to prevent. The hyperparameter rule (`sigma_r` free while the deviations are fixed effects) is skipped in the same case.
**Fix:** compute each row's first free phase from the `phases` table when it has rows (the smallest phase with `free = TRUE`), and use it for both rules. Add a test with a `phases` table.

### S3. Cascades within a phase (verified)
`R/opal-setup.R`, `.opal_setup_check_parameter_references` and `.opal_setup_check_row_counts` both run in the "references" phase. With one opakapaka selectivity row's version changed to `nowhere`, setup reports two problems: the reference error and "Parameter 'selectivity' (version 'fleet_1') has 5 rows but needs one per slots of form "logistic" (6); elements 1 are missing". The second follows from the first, which the agreed design (no cascades) rules out. The same applies to the biology check against reference errors.
**Fix:** move row counts (and `check_biology`) into their own phase after references, or have the row-count check skip rows that failed a reference check. Also reword "needs one per slots of form" ("needs one per slot of form \"logistic\" (6); element 1 is missing").

### S4. Format and structure phases report only their first problem (verified)
`.opal_config_check()` (format) and `.opal_check_structure()` (structure) stop at their first error, and the phase runner records that as one problem. Opakapaka with `dt = "one"` and an edited calendar reports only the `dt` problem. A `ricker` stock-recruit form plus an unknown output quantity reports only the form. The roxygen ("Every problem of a phase is reported together"), spec §6.1 and §9 intro, and the PR text all claim every error of a phase. The agreed design says all independent errors are reported.
**Fix (either):** pass `issue` into those two helpers so they collect (the larger change), or state the limit in the roxygen, §6.1 and the PR text ("the format and structure checks stop at their first problem") and leave collection there for stage 1b. The second is enough for this PR, in my view.

### S5. The catalogue test runs in no CI job (plausible; R CMD check part verified)
`test-opal-setup-catalogue.R` finds the spec with `test_path("..", "..", "dev", "CONFIG-SPEC.md")`. `dev/CONFIG-SPEC.md` is in `.Rbuildignore`, so in R CMD check both tests skip (verified locally, see below). `test-coverage.yaml` runs `covr::package_coverage()`, which installs the package with its tests and runs them from the install, where `dev/` does not exist, so coverage skips them too. I did not run covr here (it is not installed); I read this from how covr runs tests. Nothing else runs testthat from the checkout except `selftest.yaml`, which filters to `selftest`.
**Proposal:** make `spec_path()` read an environment variable first, e.g. `OPAL_SOURCE_ROOT`, and fail rather than skip when the variable is set but the file is missing. Then set `OPAL_SOURCE_ROOT: ${{ github.workspace }}` in `test-coverage.yaml` (and in `R-CMD-check.yaml`). The tests then run inside covr's run and R CMD check against the checkout's spec and `R/`. Alternative: one extra step in `R-CMD-check.yaml` after the check, `Rscript -e 'testthat::test_local(filter = "opal-setup-catalogue", stop_on_failure = TRUE)'`. Either is a workflow change in this PR, or a follow-up issue if the user prefers to keep workflows out of #243.

## Nits

* **N1. Unbounded problem lists** (verified). `.opal_setup_check_parameter_values` issues one problem per row: init NA on opakapaka's recruitment deviations gives a 76-line error (75 problems). Cap per (parameter, version) as `.opal_setup_check_phase_references` does (`head(bad, 5)` plus "and n more").
* **N2. Non-opal warnings are not in `setup$messages`.** The runner records only `opal_condition` warnings. `prep_lf_data()`/`prep_wf_data()` warnings from the adapter ("observed bins narrower than ...") reach the user but not the A13 table (the bins-rebinned test muffles one). Record them with id NA (or `engine`) in the inputs phase.
* **N3. Hard-coded lists beside the registry.** `.opal_setup_target_kind()` and the likelihood-reference overrides hard-code target kinds by name. The prior types are listed twice (`check_integer_codes`, `check_priors`). These could live in the parameter, likelihood and form registries with the rest.
* **N4. Stage file header** (`R/opal-setup-stage.R:3`) says "the verbs and direct edits write" reserved rows. The verbs keep `.opal_quantities` and do not accept reserved forms (notes, decision 5), so in 1a only direct edits write them.
* **N5. "after April" in user messages.** `stage_age_data`, `stage_retention`, `stage_distribution` and `catch_sd` render as "(age data: after April)". A calendar month will go stale and means nothing to a user. The spec already used it for `stage_catch_likelihood`. Prefer "not scheduled" or a milestone name.

## Design questions (DESIGN.md §2, 6, 7, 8; not blocking)

* **DQ1. Two lists of quantities until stage 1b.** The structure check reads the registry and the verbs read `.opal_quantities`. An agreement test guards this (it passes). Agreed as the 1b opening task; it belongs in the end-of-wave DESIGN proposal with the verbs, #246 defaults and the adapter's form map.
* **DQ2. `stage_outputs` needs the default rows exactly** (same order, same flags). Reordering rows or turning off one ADREPORT is "stage 1b". That matches spec §9.5, but outputs are likely the most edited table. Should row order be ignored, and ADREPORT flags on the default quantities be allowed in 1a (0.2.0 reports a fixed set anyway)?
* **DQ3. `survival` form `"none"` is always `stage_survival_error`**, even with deviation `"none"` (no effect on the model). This is consistent with spec §9.5 ("a survival version"), but a no-op version is rejected. It only matters if `deviations("survival")` rows are edited back to `"none"`.
* **DQ4. Composition mapping is done twice** (setup's `.opal_composition_mapping()` and the adapter's `prep_lf_data()`), about 0.65 s of io_yft's setup. This is acceptable now (setup is outside the objective). Stage 1b could hand the mapping to the engine inputs.

## Brief items (check 1)

All routed items are implemented or text-only as planned:
* U6 (row counts, `setup_parameter_value`; stale split rows, `setup_calendar`);
* A8 (`setup_setting` target);
* A10 (`opal_obj(setup, ...)`);
* A13 (`print()`, `messages`);
* A14 (`setup_phase_table`);
* #241 wiring (`.opal_composition_mapping()`, `setup_bins_rebinned` replacing the prep warning, `.opal_check_structure()`, `setup_bins_grid_short`, min/max size on the grid);
* #239 DQ3;
* R1 (spec plus stage check, with S2's gap);
* R1-R13 and R15 reservations as stage checks (R2 `matrix_at_age` -> `stage_area`, R3 `stage_recruitment`, R4 `stage_versions`, R5 `stage_area`, R6 registry slots "options" -> `stage_selectivity_form`, R7/R9 `stage_sex`, R8 `stage_outputs`, R10 `stage_age_data`, R11 `setup_transform`, R12 `stage_initial_state` including step 0, R13 `stage_retention`, R15 `stage_catch_likelihood`);
* `selectivity_at_length` / `"fixed"` -> `stage_selectivity_form`;
* the saturating DM name;
* D6, C1, C10 (spec text);
* the effective-n message (`setup_composition_n`; theta-at-bound stays in `opal_data_weights()`, agreed Q2);
* `setup_version_no_data`, `stage_vector_basis` (see S1), `setup_catchability_centred`;
* the analytic q stage;
* the registry (setup-facing, agreed);
* `setup_defaults`.

Deliberately not done, with reasons in the notes: the verbs, #246 defaults and the adapter onto the registry (stage 1b).

## Checked and clean

* **Legacy acceptance (check 2):** full suite with `NOT_CRAN=true` runs the four legacy tests. `identical()` data, parameters and map for opal_baseline, opakapaka, wcpo_bet and io_yft, and identical `par`, `fn` and `gr` through `opal_obj(setup)` for the three runnable ones. **wcpo_bet:** pre-existing on dev. The `opal_obj()` path for a plain list is unchanged by this PR, and `opal_obj(get_data("wcpo_bet", include_parameters = TRUE)...)` fails there with "object 'len_lower' not found". Input identity is the right check for the adapter. Acceptable; a follow-up could bundle `len_lower` or document that the list needs `prep_lf_data()` first.
* **Phase collection (check 3):** two independent reference errors are collected (test). Later phases do not run (the `catch_method` stage problem is not reported with reference errors). Messages and opal warnings are recorded and still signalled. No legacy import emits a warning. The only message on a legacy import is `setup_composition_n` on opal_baseline. Exceptions: S3 and S4.
* **Worker decisions (check 5):**
  * Bounds on estimated rows only: consistent with 0.2.0, which bounds only free elements (nlminb). The bundled fixed slots at -9 then pass. Random rows are still checked, which is harmless.
  * Fixed age selectivity as `stage_selectivity_form`: consistent. The adapter already refused it (`setup_option`), the new id names the stage, and spec §9.5 is updated.
  * Structure check reading the registry while the verbs keep `.opal_quantities`: consistent for 1a. The agreement test covers forms, targets, slots and estimate flags; see DQ1 and N4.
* **Downstream (check 6):**
  * The `opal_obj()` 0.2.0 form is unchanged (a plain list never reaches the new branch). The object layout is unchanged, so the saved-fit contract stays v6.
  * `opal_globals()` is not affected (setup code is not in the model closure).
  * `.opal_check_structure()` and `.opal_adapter()` have no callers outside setup and tests.
  * No vignette, `data-raw/` script or sandbox case study calls the changed internals.
  * `opal_setup` is in `_pkgdown.yml`, and NAMESPACE and Rd match roxygen.
  * Setup time: io_yft 3.9 s here (adapter 3.0 s, bins 0.65 s, structure 0.12 s, values 0.05 s); opal_baseline 3.0 s (adapter 1.8 s). The new checks add about 1 s, and setup runs once outside the objective.
* **Test integrity (check 4):** each id was dropped through a hook in `.opal_setup_phase()` (problems and opal messages with that id ignored), and `test-opal-setup.R` rerun.
  * 16 of 17 sampled ids fail as they should: setup_config_format, setup_phase_table, setup_version_no_data, setup_catchability_centred, setup_defaults, setup_composition_n, setup_calendar, setup_catch_shares, setup_bins_grid_short, stage_age_data, stage_retention, stage_distribution, stage_random_effects, stage_recruitment, stage_outputs, stage_selectivity_form.
  * `stage_vector_basis` does not (S1).
  * Reverting `R/opal-structure.R` to dev fails "reserved quantities, forms, outputs and step 0 reach their stage". Reverting `R/opal-object.R` fails the `opal_obj()` test.
  * No leaks: no `options()`, env vars, RNG or files.
  * No weakened assertions or new skips in existing files. The only new skips are `skip_on_cran()` on the legacy and default-preset tests, the wcpo_bet objective, and the catalogue tests outside the source tree.
* **Full suite** (`load_all()` + `test_dir()`, `NOT_CRAN=true`): 11109 expectations, 0 failures, 0 errors, 5 skips (benchmark, installed-package load, wcpo_bet objective, two selftests).
* **R CMD check** (`--no-manual --ignore-vignettes`, `_R_CHECK_FORCE_SUGGESTS_=false` because the `quarto` R package is not installed here): Status 2 NOTEs, both pre-existing (`.renvignore` hidden file; `head`/`tail` globals in the composition-scheme code). Tests `[ FAIL 0 | WARN 32 | SKIP 24 | PASS 10863 ]`; the two catalogue tests skip ("dev/CONFIG-SPEC.md is not in this tree"), as S5 says.

## Scoped fix check (fork `tmp-243-review-fixes` @ c9753c8, one commit on 8c5cfab; notes at sandbox d7dea30)

**Counts: 0 blocking, 1 should-fix, 2 nits. S1-S5 resolved (S4 by documentation).**

Runs, with `NOT_CRAN=true` and `OPAL_SOURCE_ROOT` set, `load_all()` of c9753c8:
* `test-opal-setup.R`: 44 tests, 435 expectations, 0 failures, 1 skip (the wcpo_bet objective). The legacy identity tests ran and pass.
* `test-opal-setup-catalogue.R`: 3 tests, 0 failures, 0 skips.

### Per finding
* **S1 resolved.** The new test builds n_age = n_len = 10 with biology(), then edits maturity's basis. It reaches the engine phase and asserts `opal_stage_vector_basis` with one problem. Mutant M1 (the check returns early) fails the test.
* **S2 resolved.** `.opal_setup_free_phases()` reads the `phases` table when it has rows. An element without a row is free, as spec §5.14 says. It feeds both the stage check and the `sigma_r` rule, which the table branch now calls. The rule now looks only at phases from the deviations' first free phase to the one before last. That is more precise than before, and correct. Two mutants each fail the new test:
  * M2: the table is ignored.
  * M3: the `sigma_r` rule is dropped from the table branch.
* **S3 resolved.** Phase "counts" (row counts, split steps, catch shares, biology) now runs after "references". These checks only issue errors, so valid configurations behave the same: no messages moved phase, and legacy identity still holds. The wording is fixed ("needs one per slot of form \"logistic\" (6); element 1 is missing"). Mutant M4 (row counts back in references) fails the cascade test.
* **S4 resolved by documentation.** It is accurate in the roxygen/Rd, spec §6.1, the §9 intro and the PR text. Strictly, the format phase still collects across its three checks; only each check stops at its first problem. Deferring collection there to stage 1b is acceptable: the two helpers are shared with `opal_config()`'s round trip, and the gap now costs only extra runs, not wrong results.
* **S5 resolved.**
  * Both workflows set `OPAL_SOURCE_ROOT: ${{ github.workspace }}` at job level. That is an absolute path to the full checkout, inherited by R CMD check's and covr's test subprocesses. R-CMD-check is Linux only.
  * Installed-package simulation (`R CMD INSTALL --install-tests` of the built tarball, catalogue test run from the installed `tests/testthat`):
    * unset: 2 skips, as before;
    * set to the checkout: 0 skips, 0 failures;
    * set to `/nowhere`: 2 errors, not skips.
  * covr itself was not run (not installed here). It runs the installed tests in a child R process with the same environment, so it behaves like the simulation (plausible).
  * The workflows need only read permission, so this works for fork PRs.

### Should-fix
* **F1. The catalogue's new "asserted by class" test can be gamed (verified).** It counts any quoted `"<id>"` or `"opal_<id>"` anywhere in the test file, comments included. Mutant M7 combines three things:
  * the old weak `stage_vector_basis` test, which only checks `opal_setup_errors`;
  * a comment naming `"stage_vector_basis"`;
  * the check made to return early.

  With all three, both files are green. A negative mention also counts: `expect_false(inherits(e, "opal_stage_catch_method"))` in the collected-errors test.
  **Fix:** drop comment text before matching (`sub("#.*$", "", lines)`, safe here since ids contain no `#`). Then accept only assertion forms: `expect_setup_error(..., "<id>"`, `expect_setup_message(..., "<id>"`, `class = "opal_<id>"`, and `expect_s3_class(<x>, "opal_<id>")`. A grep cannot prove an assertion. The firm guard is the drop-id mutation used in this review, which could be a dev/ script for reviewers. The tightened grep closes the cheap ways around it.

### Nits
* **F2. N2 has no test.** Mutant M6 (non-opal warnings not recorded) leaves both files green. Add one expectation, e.g. in the bins test: a `messages` row with `is.na(id)` and kind `"warning"` for prep_lf_data()'s "narrower than the model grid" warning.
* **F3. "after April" is left in spec §9.5** on the `stage_catch_likelihood` row ("not scheduled (after April)"). The registry now says "not scheduled".
* N1, N4 and N5 are done. N3 is deferred to stage 1b, which I agree with. On the design questions, I agree with the worker's answers. DQ2 is worth the proposed DESIGN §11 line.

### Mutants (each restored afterwards)
| Mutant | Expected | Result |
|---|---|---|
| M1 `stage_vector_basis` not emitted | S1 test fails | fails |
| M2 `phases` table ignored in free phases | S2 test fails | fails |
| M3 `sigma_r` rule skipped in table branch | S2 test fails | fails |
| M4 row counts back in references | S3 test fails | fails |
| M5 no cap on problems | N1 test fails | fails |
| M6 engine warnings not recorded | a test fails | **passes (F2)** |
| M7 weak test + id in a comment + check dropped | catalogue fails | **passes (F1)** |

## Scoped fix check 2: Copilot round of PR 313 and the fuzz test (fork `tmp-243-copilot-fixes` @ efea548)

Diff 37cc2b9..efea548: a5ddfb2 (C1-C21), 5b5d200 (fuzz test), efea548 (known-failure list emptied). Read: `copilot-313.md` (orchestrator branch), `copilot-replies-313.md` and notes (243-setup branch at 3415a6a, which holds the replies and notes; 5d2ab95 was not on the remote), `fuzz-findings.md`.

**Counts: 0 blocking, 2 should-fix, 3 nits.** All C fixes do what their comments ask, and the replies are accurate. C20 and S4 are documented accurately in the roxygen and spec §6.1. The fuzz property is unchanged and runs in CI.

### Runs (`load_all()` of efea548, `NOT_CRAN=true`, `OPAL_SOURCE_ROOT` set)
| File | Tests | Expectations | Failures | Skips | Time |
|---|---|---|---|---|---|
| `test-opal-setup.R` | 65 | 536 | 0 | 1 (wcpo_bet objective) | 110 s |
| `test-opal-setup-fuzz.R` | 2 | 255 | 0 | 0 | 63 s (86 s with `OPAL_FUZZ_ALL=true`) |
| `test-opal-setup-catalogue.R` | 4 | 12 | 0 | 0 | <1 s |
| `test-opal-legacy.R` (C10 identity) | 44 | 872 | 0 | 0 | 100 s |
| `test-golden-opaka.R` | 7 | 104 | 0 | 0 | 5 s |

### (1) The C fixes
* **C4 (catch shares):** correct. A split data row wholly inside the calendar must have shares summing to 1 (tolerance 1e-8). A row partly outside still needs at most 1. Checked on a quarterly configuration with half-year catch rows:
  * valid shares pass, and the engine catch equals the data catch;
  * 0.2 + 0.2 is `setup_catch_shares`;
  * a total of 1 - 1e-6 is `setup_catch_shares`. That is strict but right, since opal_config() writes exact shares.
* **C5:** a registry `source = "data"` row with `estimate` or `random` TRUE is `setup_parameter_value`. `random = TRUE` with `estimate = FALSE` on `sex_ratio` is caught too.
* **C10 (adapter):** only the base-version loop skips the reserved quantities. Legacy configurations have none, so that loop is unchanged for them. `test-opal-legacy.R` (44 tests, 872 expectations), the golden Opakapaka test and the four legacy-acceptance tests in `test-opal-setup.R` all pass, `identical()` throughout.
* **Safety net:** an ordinary R error after a phase has collected problems becomes one more problem, with id `setup_errors` ("A later check of this phase could not run (...)"). An ordinary error with no problems collected is still raised as is. I counted firings with a logger during the full fuzz run (`OPAL_FUZZ_ALL=true`, 247 cases): **0**. So it hides no unclassed error the fuzz reaches. It is documented in spec §6.1 but not in the roxygen (N2).
* **C1-C3, C6-C9, C11-C19, C21:** each implements what its comment asks, and each reply matches the code. Checked by reading the diff and the tests, and by these spot runs:
  * C6: shared elements with phases 1 and 2 in the phase column give "differ in phases".
  * C13: an NA index on B0 is classed.
  * C21: a non-integer phase is `config_structure`.
  * C2: a composition timing row moved out of its year is `setup_timing_missing`.
  * C2: annual indices in a quarterly default-preset model raise no false `setup_calendar`.

### (2) C20 and S4
Accurate in the roxygen/Rd and spec §6.1: the format and structure phases stop at their first problem, `setup_bins` reports the first failing sample and `setup_duplicate` the first duplicated key of each table. Leaving collection for stage 1b is acceptable, for the same reasons as S4. Two places lag: the §9 intro mentions only format and structure, and the PR text mentions neither C20 nor the safety net (N1).

### (3) Fuzz test
* **Property not weakened.** 5b5d200 is identical to the fuzz branch's file. efea548 changes only the known-failure list, now empty, and the expectations hold: an `opal_*` classed error, or a setup that builds with finite objective and gradient and no catch loss.
* **It runs in CI.** `setup-opal-env` uses `r-lib/actions/setup-r@v2`, which exports `NOT_CRAN=true` unless already set (`installer.ts`). So the fuzz runs in the three R-CMD-check jobs and in test-coverage. Local `R CMD check` without NOT_CRAN skips it, as the worker saw.
* **Runtime:** 63-90 s here. That is acceptable per job. Under covr's instrumentation it will be several times slower; watch the coverage job's time on the PR.
* **Limitation (N3):** by default only opakapaka objectives are built (`fuzz_big_builds = 0`). Settings and `cfg$data` edits are not fuzzed (stated in fuzz-findings.md).

### (4) Contract sweep (my own targeted edits)
Thirteen edits, mostly on opakapaka and on small quarterly configurations: B0 lower -Inf, a fixed log parameter at 0, `sex_ratio` random, C4 shares (three edits), year_start_month 4 splits, annual index in a quarterly model, shared phase schedules, weight min/max on and off the grid, NA index, non-integer phase, a moved composition timing row. Eleven end correctly (classed error, or a valid setup that builds). Two do not:

#### Should-fix
* **G1. A fixed log-scale parameter at 0 passes setup, then the objective is not finite (verified).** Opakapaka with `growth_L1` fixed at `init = 0` passes `opal_setup()`. `opal_rtmb(opal_obj(setup))` then fails with an unclassed "Initial objective or gradient is not finite" (log_L1 = -Inf). C17 allows 0 on every log-scale parameter because 0 can mean "none" (e.g. `index_extra_sd`, no added SD). For most log parameters (L1, L2, k, B0, CVs, sigma_r, dispersion) a fixed 0 is invalid.
  **Fix:** allow a fixed 0 only on parameters whose engine field takes -Inf (a registry flag, e.g. `zero_ok` on `index_extra_sd`). Otherwise require init > 0 on log-scale rows, as `setup_parameter_value`. Add the case to the C17 test.
* **G2. Weight-composition `min_size` above `max_size` gives an unclassed error (verified).** On opal_baseline, `min_size` = start + 2 widths and `max_size` = start + 1 width are both on the weight grid. `opal_setup()` then stops in data preparation with the unclassed "minbin/maxbin must be valid per-fleet bin indices". The length branch checks `min_size > max_size`; the new weight branch (C7) does not.
  **Fix:** the same `min_size > max_size` check in the weight branch, with a test.

#### Nits
* **N1.** Two documentation gaps:
  * The spec §9 intro says only the format and structure phases stop early. Add composition bins and duplicate keys, as §6.1 does.
  * The PR text (pr-draft.md at 3415a6a) mentions neither the C20 limits, the safety net nor the fuzz test. Its verification lines predate the Copilot round.
* **N2.** The roxygen does not mention the safety net (§6.1 does). One clause would do: an ordinary error after problems is reported with them as `setup_errors`.
* **N3.** Two notes on the fuzz:
  * It could also count safety-net firings (problems with id `setup_errors` whose text starts "A later check") as findings. Today they would pass as classed errors, though none fire now.
  * The bounds message's hint "-Inf and Inf for none" is wrong for log-scale rows, where -Inf is now rejected as negative and 0 means none. Name the log case in the message.

### (5) Each new test fails with its fix reverted
I reverted 11 fixes one at a time and ran `test-opal-setup.R` (`NOT_CRAN=false`), restoring each afterwards. Every one fails exactly its own test: C2, C3, C4, C5, C8, C10 (adapter loop), C13, C17, C19, C21 (`free` NA), and the safety net.

## Scoped fix check 3 (last before merge): Copilot re-review R1-R16 (fork `tmp-243-copilot2-fixes` @ 45d5567)

Two commits on 7de060e: 7cf107e (R1-R15, plus the index terms the fuzz test found) and 45d5567 (fuzz test, R16). Read: `copilot-313-rereview.md` (orchestrator branch), and the replies and notes on 243-setup at 5ef8d4e. Scope as asked: only what these changes touch. Further gaps are listed for the hardening issue.

**Counts: 0 blocking, 0 should-fix, 0 nits. 2 items for the hardening issue.** All 16 fixes do what their comments ask, and the replies are accurate.

### Runs (`load_all()` of 45d5567, `NOT_CRAN=true`, `OPAL_SOURCE_ROOT` set)
| File | Tests | Expectations | Failures | Skips |
|---|---|---|---|---|
| `test-opal-setup.R` | 81 | 677 | 0 | 1 (wcpo_bet objective) |
| `test-opal-setup-fuzz.R` | 2 | 263 | 0 | 0 (65 s) |
| `test-opal-setup-catalogue.R` | 4 | 12 | 0 | 0 |
| `test-opal-legacy.R` | 44 | 872 | 0 | 0 |
| `test-golden-opaka.R` | 7 | 104 | 0 | 0 |

### (1) The R fixes
* **R13:** `initial_f` joins `index_extra_sd` in the log-zero list, so a fixed 0 (unfished equilibrium) is allowed again. An estimated row at 0 still fails the finite-start check.
  * All four legacy imports (opal_baseline, opakapaka, wcpo_bet, io_yft) pass `opal_setup()`.
  * Identity holds: the legacy-acceptance tests in `test-opal-setup.R`, `test-opal-legacy.R` and the golden Opakapaka test are all `identical()`.
* **R9:** rejecting a share label used on rows of different quantities, as `setup_share_conflict`, is right for 1a.
  * The check is keyed by the engine field, so only quantities that land in one 0.2.0 parameter (`par_sel`) can collide.
  * Namespacing would change the map levels the legacy round trips keep identical.
  * No bundled import has a cross-quantity label (all four set up).
* **R2-R6 (silent loss):** each is now a classed error. The pinned fuzz cases P08-P12 exercise them.
  * R2: missing index or composition likelihood rows are `setup_likelihood`; `use = FALSE` stays the deliberate exclusion.
  * R3: no recruitment deviation rows under the per_step or per_year map is `setup_parameter_value`.
  * R4: a single value must have one row, at element 1.
  * R5: a matched timing row with no step is `setup_timing_missing`; a step on an observation outside the calendar is `setup_calendar`.
  * R6: fecundity joins the required biology quantities.
* **Index terms:** `index_extra_sd` and `index_hyperstability` rows are now required when the data has indices.
  * All four legacy imports and the default preset on io_yft_obs (with `biology()`) still set up.
  * So does io_yft_obs with `biology(length_weight = NULL, weight = ...)` (R12).
* **R1, R7, R8, R10, R11, R12, R14, R15:** each implements its comment, and the replies match the code. R7 runs in the diagnostics phase, as the reply says, because it needs the engine inputs. It shares the growth helper with `setup_bins_grid_short`, which reads the same as before.
* **Spec §9.4:** the rows for `setup_timing_missing`, `setup_fraction`, `setup_parameter_value`, `setup_share_conflict`, `setup_likelihood` and `setup_phases` are extended to match.

### (2) No new over-strict rule
* No vignette, `data-raw/` script, README or `inst/` file calls `opal_setup()`, `opal_config()` or `opal_from_legacy()`. The only Rd example that calls `opal_setup()` (`opal_setup.Rd`) runs cleanly.
* All bundled configurations set up: the four legacy imports, the default preset on io_yft_obs, and the R12 weight-version variant.
* Verb-built variants of the default preset reach their stage messages, not a format or validation error:
  * `recruitment(deviations = "per_year")` gives `stage_recruitment`;
  * `timing(catch fraction 0.5)` gives `stage_catch_timing` and `stage_biology_timing`.

### (3) Fuzz additions and R16
* **Property unchanged.** The new edit kind `drop_all` removes every row of one quantity/parameter, component, process/target or quantity. The out-of-range candidates are extended (fraction 1, `fraction_end` Inf/0/1.5, element index 2). Pinned cases P08-P15 cover R2-R7, R14 and R15. The known-failure list is still empty, and the default run has 263 expectations, all passing.
* **Case ids changed.** Adding a kind changes the random draws, so the F ids are not the earlier ones. That is harmless while the known list is empty.
* **R16:** `fuzz_defaults` now drives both the appended pinned cases and the expected count and ids. With `OPAL_FUZZ_N=5 OPAL_FUZZ_SEED=1` both tests pass (13 expectations), where before they failed whatever the result.

### (4) Each new test fails with its fix reverted (7 sampled)
I reverted each fix and ran `test-opal-setup.R`, restoring it afterwards. Each failed exactly its own test:
* R2 (likelihood-row check removed);
* R3 (empty-series check off);
* R4 (single-value check off);
* R9 (cross-quantity label check off);
* R13 (`initial_f` taken out of the log-zero list);
* the index-term requirement (fuzz F206's test);
* R5 (unstepped rows).

### For the hardening issue (not blocking this PR)
* **H1 (R9 and legacy):** a 0.2.0 model whose `par_sel` map ties a length-selectivity fleet to an age-selectivity fleet would import with one share label on two quantities, and now fails setup. The tie is the source's intent. No bundled model has one. If one appears, exempt labels written by `opal_from_legacy()`, or namespace them in a stage 1b adapter.
* **H2 (index terms):** the new requirement asks for at least one `index_extra_sd` and one `index_hyperstability` row in the whole configuration, not one per observed index (`.opal_setup_check_required_parameters`). I noticed this reading the diff and did not test whether the adapter fills a missing index's row or fails.
