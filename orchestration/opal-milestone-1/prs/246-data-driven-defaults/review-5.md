# #246 data-driven defaults: review 5 (rebase onto dev 11d5520, and 3335003)

* **Target:** fork branch `tmp-246-rebase` at **3335003**, base upstream `dev` **11d5520** (contains #242, PR 287, and #279, PR 286).
* **Commits:** e541afc, 47fc199, 8103051 and c7771f1 are c5fe40b, ba6b8ab, eab549b and 806f5c8 rebased from 6e7878b. 3335003 is new: the one-rule decision and review 4's S1, S2 and N1.
* **Worker notes and PR draft:** sandbox `claude/opal-milestone-1-246-data-driven-defaults` at 9b34ff5.
* **Reviewer:** a fresh session, report only. Nothing was pushed to the fork or written upstream.
* **Environment:** R 4.6.2, with the packages from the lock (`shared/setup/install-r-opal.sh`).
* **Scripts** are next to this file. Run each with `Rscript --no-init-file <script> <lib> ...`, where `<lib>` is a library that has opal installed:
  * `review5-legacy-identical.R`: runs `opal_from_legacy()`, the adapter and `weights()` under the legacy preset on the four bundled models. Run it once with dev's library and once with the branch's, then compare the two RDS files.
  * `review5-one-rule.R`: writes the dispersion rows for each preset, each composition type and each `weights()` path.

**Counts:** blocking 0, should-fix 0, nit 4, design questions 1.

## A. Rebase check

**Base.** I compared against the old base 6e7878b, the merge-base of `tmp-246-review-fixes`. The range-diff command was `git range-diff c5fe40b~..806f5c8 11d5520..c7771f1`:

* ba6b8ab → 47fc199 is `=` (no change);
* 806f5c8 → c7771f1 is `=`;
* c5fe40b → e541afc and eab549b → 8103051 are `!`. Every difference is one of the conflict resolutions the notes list. Details below.

**Conflict resolutions, checked against #242's code:**

* **`@param preset` (`R/opal-config.R`).**
  * e541afc keeps #242's text.
  * 8103051 onwards has #246's per-preset text plus #242's sentence "[opal_from_legacy()] imports an opal 0.2.0 model with the legacy preset".
  * Nothing of #242's meaning is lost.
* **`@param biology`.** #246's text. #242 did not change this parameter.
* **End of `opal_config()`.** The order is #242's legacy origin loop (default → preset on timing, parameters and likelihood), then `cfg <- structure(...)`, then `.opal_config_defaults(cfg, biology)`.
  * Under legacy, `.opal_config_defaults()` repeats the relabelling on `parameters` and `likelihood` for the rows it writes itself.
  * The passthrough `opal_config(<opal_config>)` returns before this code, so #242's `identical(opal_config(cfg), cfg)` is untouched.
* **CONFIG-SPEC verb table.** #246's `verb_form_values` row, then #242's `verb_phase_table` row. Both are present, with #242's text unchanged.
* **`man/opal_config.Rd`.** At 3335003 it matches `roxygen2::roxygenise()` exactly (the regenerated tree is clean), and `\seealso` includes `opal_from_legacy()` (#242's `@seealso`). See nit N1 for the intermediate commits.
* **`test-opal-legacy.R` :226, :229 and :449.** These are the patch from the notes, applied in 8103051.
  * :226 and :229 now allow origin `"data"` next to `"preset"` and `"default"`. :226 also gains `expect_false(any(origin == "default"))`, so the legacy-preset check is tighter on the case that matters.
  * :449 now expects `form()` to start from the compositions instead of from zeros, and still checks slots 5-6 at -9 and the map.
  * All three are intended changes from #246's data-derived starts. None weakens a guarantee of #242.

**What #242 guarantees under `preset = "legacy"` is unchanged (verified with `review5-legacy-identical.R`, dev 11d5520 against 3335003).** For opal_baseline, opakapaka, wcpo_bet and io_yft:

* `opal_from_legacy()` returns a configuration that is `identical()` to dev's, **table by table**;
* `.opal_adapter()` returns output `identical()` to dev's;
* the round trips hold on both libraries: the adapter's data and parameters are identical to the source, and `identical(opal_config(cfg), cfg)` holds;
* `weights(cfg, "length_composition", distribution = "dirichlet_multinomial")` on the imported configuration writes `parameters` identical to dev's.

So #246's data-derived rows are all replaced by the import. Under the legacy preset, `weights()` is still #244's rule: fixed at 1, no prior. `test-opal-legacy.R` passes in full with `NOT_CRAN=true`, so the golden tests ran.

## B. Fix check for 3335003

### The one rule (project lead's decision): verified

I ran `review5-one-rule.R` on opal_baseline's data, which has both length and weight compositions. Every path through `opal_config()` and `weights()` ends as the decision says.

**Default preset:**

* `opal_config()` writes the Dirichlet-multinomial (DM) with one dispersion row per composition fleet. Each row is estimated, prior lognormal(1, 2), init 1.
* These paths end with the row estimated with the prior, for `length_comp_theta` and `weight_comp_theta` alike:
  * multinomial → Dirichlet;
  * multinomial → DM;
  * multinomial → Dirichlet → DM.
* `opal_config()` → Dirichlet keeps the existing row: estimated, with the prior, origin "default".

**Legacy preset:**

* `opal_config()` writes the multinomial and no dispersion rows.
* Every row `weights()` adds, Dirichlet or DM, length or weight, is fixed, with prior "none".

The code that applies the rule:

* `weights()` passes `estimate = preset == "default"` (`R/opal-verbs.R:754`);
* `.opal_form_priors()` adds the default prior only under the default preset.

The roxygen (`man/weights.opal_config.Rd`), spec 5.10 and the spec 6.2 `weights()` row all state the one rule. The PR draft's "What changes" and NEWS say the same. The only stale text left is nit N2.

### S1, a `parameter_values()` edit survives `weights()` with the same distribution: verified

An existing row is no longer touched (`else if (!any(have))`). In `review5-one-rule.R`, an edit to init 5, estimate FALSE (default preset) or estimate TRUE (legacy) survives `weights(n_cap = 500, distribution = "dirichlet_multinomial")`, for both composition types. Review 4 N2 (origin set to "user" on an untouched row) is gone with it.

### S2, a classed error on random-effect fits and on non-finite terms: verified

* `opal_data_weights()` on `small_opal_object(random = TRUE)` gives `opal_weights_fit` with the message "fits with random effects (rdev_y) are not supported yet".
* `fit$random` is where `opal_obj()` stores the random-effect names (`R/opal-object.R:383`).
* The non-finite guard works but has no test of its own (nit N3).

### N1, the objective-guard test: verified

The test mocks `opal_rtmb()` so that the report drops `lp_rec_w`. The function then has to stop with `opal_weights_fit`.

### Each new test with its fix reverted (run)

| variant | what fails |
|---|---|
| 3335003's tests on c7771f1's `R/` | the one-rule/S1 test (4 failures: Dirichlet added estimated; `opal_config()` → Dirichlet estimated and origin "default"; the DM S1 edit survives), and the random-effect test (error) |
| random-effect guard removed | the random-effect test fails. The non-finite guard catches the fit instead, with a different message |
| objective guard removed | the N1 test (1 failure) |
| non-finite guard removed | **nothing fails** (nit N3) |

On c7771f1, the Dirichlet S1 assertion (`dir_again` stays fixed) passes by coincidence, because the old rule also fixed the Dirichlet. Its DM counterpart fails, so S1 is covered.

## C. General review of upstream/dev...3335003

### Nits

* **N1. Intermediate commits are not self-consistent.**
  * At e541afc and 47fc199, #242's `test-opal-legacy.R` :226, :229 and :449 fail. The patch arrives only in 8103051.
  * At 8103051 and c7771f1, `man/opal_config.Rd` lacks `opal_from_legacy()` in `\seealso`, although the roxygen source has it. 3335003 restores it.
  * The head is correct. Because opal merges with a merge commit, these states stay in history and would mislead a `git bisect`.
  * **Fix (optional):** move the three test edits into e541afc and the Rd regeneration into 8103051 with `git rebase -i`. Otherwise leave it.
* **N2. Stale text: composition dispersion rows "are not written by default".**
  * `R/config-parameters.R:309-311` (`man/opal_config_parameters.Rd`) still says the dispersion parameters "are needed only by the Dirichlet likelihoods and are not written by default".
  * The internal comment at `R/config-parameters.R:224-225` says the default is multinomial.
  * Under the default preset, `opal_config()` now writes them, estimated. The same Rd page says so 20 lines later (:332-335).
  * **Fix:** add "by #240's tables; the default preset adds them for its Dirichlet-multinomial (below)", or similar.
* **N3. The non-finite guard of `opal_data_weights()` has no test** (`R/opal-data-weights.R:86-90`). Removing it fails nothing, because the random-effect test hits the random-effect guard first. The brief asked for a classed error on non-finite terms. The guard is there, but it is not tested.
  * **Fix:** in the N1 test's mock, set `r$lp_cpue_w <- NA`, then `expect_error(..., "not finite", class = "opal_weights_fit")`.
* **N4. Test output noise.** Some `test-config-biology.R` calls do not suppress their messages. The full suite prints many "Defaults derived from the data", "Compositions" and "Default priors" messages. This is cosmetic: the messages are intended, and the tests do not assert on them.

### Design question (not blocking)

* **DQ1 (§2 principle 3; §6 invariant 6). A kept dispersion row changes meaning when the distribution switches.**
  * Under the one rule, DM ↔ Dirichlet keeps the row's `init` (and any fitted value from `init_from()`).
  * The two likelihoods use theta differently. The DM's effective n is n(1+θ)/(n+θ). The Dirichlet's is nθ+1.
  * Example: a fitted DM theta of 30 with n = 2000 gives about 31 fish per sample. As a Dirichlet start, the same theta means about 60,000.
  * The docs say the row "is kept as it is", so this is stated behaviour, and it is only a start. Should `weights()` say so with a message when the distribution changes between the two Dirichlet forms and the row's `init` is not 1? That would be a one-line `verb_*` message, without touching the row.

### Checked and clean

* **Bugs:**
  * `weights()` matches dispersion rows by parameter, target and group; multinomial removes only the matched rows;
  * `opal_data_weights()` rejects random effects before any evaluation, so `rt$fn()` is never called on a Laplace runtime;
  * the at-bound lookup by position (review 3 S1) is unchanged by the rebase.
* **Consistency:**
  * every new error uses `.opal_abort("weights_fit", ...)`;
  * spec 9.2's `weights_fit` row lists all four messages, matching the code verbatim;
  * the `@param fit` text matches the behaviour.
* **Downstream:**
  * no vignette, `data-raw/`, `inst/` or `dev/` script, and no sandbox case-study script, calls `opal_config()`, `weights()` on a configuration, `biology()` or `opal_data_weights()`. The only `opal_config()` caller in the package is `opal_from_legacy()`, which is unchanged in output (section A);
  * NAMESPACE exports `biology` and `opal_data_weights`, with print methods;
  * `_pkgdown.yml` lists `biology` and `opal_data_weights`;
  * no engine, saved-fit, lifecycle or contract file is touched;
  * NEWS.md is untouched (the entry is in the PR draft, as the workflow requires).
* **Test integrity:**
  * 3335003 flips two expectations (the Dirichlet fixed → estimated). That is the decision, not a weakening;
  * no new `skip_*()` and no looser tolerance;
  * `local_mocked_bindings()` is scoped to its test;
  * no options, environment variables, files or RNG state leak.
* **Roxygen:** `roxygen2::roxygenise()` on 3335003 leaves the tree unchanged.
* **Full test suite** (`testthat::test_local()`, `NOT_CRAN=true`, 3335003):
  * 0 failures, 0 errors, 10528 passed;
  * 4 skipped, as on dev: benchmark, fresh-process, two self-tests;
  * 32 warnings, all from untouched tests (likelihood schemes and others), as in the earlier reviews.
* **R CMD check** (`--no-manual --ignore-vignettes`, built without vignettes): Status 2 NOTEs, both on dev too:
  * hidden files: `.renvignore`, plus `.git` because the build was from a worktree;
  * `head`/`tail` undeclared in the existing composition-scheme code.

  Examples OK; tests OK.
