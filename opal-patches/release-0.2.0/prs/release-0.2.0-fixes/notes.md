# release-0.2.0-fixes: fixes from the Copilot review of #218

* Fork branch: `N-DucharmeBarth/opal` `release-0.2.0-fixes`, head
  `819c9ff` (one commit).
* Base: `upstream/dev` `93f05b3` (opal 0.2.0, merge of #217).
* PR into `dev`. Version unchanged (0.2.0). `NEWS.md`: a "Bug fixes" list at
  the end of the `# opal 0.2.0` section.
* Copilot's verbatim comments (`copilot-218.md` on
  `claude/release-0.2.0-copilot-218`) never appeared on the sandbox. The work
  used STATUS.md's summary of items 1-7 and the code.
* Items 3, 5 and 7 are not fixed here; they become issues.

## Fixes and their tests

Each test fails on `93f05b3` and passes on `819c9ff`. To check this, the
`R/`, `dev/` and `helper-benchmark.R` changes were stashed and the new tests
run: 9 failures/errors before, 0 after.

1. **Nested fits in saved profiles** (`R/opal-object.R`).
   `.opal_obj_migrate()` now also migrates `opal_obj`s nested in derived
   results: the new `.opal_obj_migrate_nested()` walks plain lists, as in
   `derived[[name]]$result$fits`. The derived record's `payload_id` is then
   re-hashed. As before, this happens only when the record verifies against
   its current content. Without it, `opal_save()` under R <= 4.5 left a
   pre-0.1.5 profile's conditional fits with legacy identities, and on
   R >= 4.6 they failed with "Model state was modified directly".
   *Test:* `test-opal-object.R`, "re-saving migrates the conditional fits of
   a legacy profile". It uses the same hash mocks as the existing legacy
   migration test: profile under the old hash, save under the R 4.5 hash,
   read under the real hash. It then validates each fit, checks its objective
   from a fresh runtime, and checks that the unmigrated fit still errors.
2. **`opal_globals()`** (`R/model.R`). This registers `.opal_matmul`. A
   closure check found three more package functions the model calls that
   were missing: `do_dynamics`, `log1pexp` and `log_2pow_m1`. These are
   registered too.
   *Test:* `test-model-weight-integration.R`, "opal_globals covers every
   package function the model calls". It does a `codetools::findGlobals()`
   walk from `opal_model` over the package namespace, and every function
   reached must be in `opal_globals()`.
   *Worker check:* with an installed package, a real
   `opal_mcmc(cores = 2L)` on `small_opal_object()` (length-composition
   likelihood, so `.opal_matmul` is taped) samples correctly on both HEAD
   **and pre-fix `dev`**. The workers resolve namespace functions through the
   closures' namespace environment. So the missing global could not be
   reproduced as a failure here; the fix makes `opal_globals()` complete, as
   its own tests assume.
4. **Zero-length parameter blocks** (`R/opal-par-index.R`).
   `.opal_par_elements()` returns no rows for a block of length 0. Before,
   `array` had length 1 while `parameter` had length 0, so `data.frame()`
   failed.
   *Test:* `test-opal-compare.R`, "opal_par_index() and opal_compare() accept
   zero-length blocks". It uses `log_wf_tau = numeric(0)` and checks
   `.opal_par_elements()`, `opal_par_index()` both ways, and
   `opal_compare(parameters = TRUE)` on a fitted object.
6. **Grid checkpoints and phases** (`R/opal-sensitivity.R`). The checkpoint
   key includes `phases` **only when set**, so checkpoints of unphased
   scenarios keep their keys (and files). The `@return` doc says the key
   includes the phase plan (`man/opal_grid.Rd` regenerated).
   *Test:* `test-assessment-tools.R`, "grid checkpoints distinguish scenarios
   that differ only in phases". Two scenarios (plain, `par_sel` in phase 2)
   give two checkpoint files, and neither is reused. Only the phased fit has
   a phase record. A rerun reuses both.
T. **timing-ab with a BASE that lacks data sets**
   (`tests/testthat/helper-benchmark.R`, `dev/run-benchmark-ab.R`).
   * New helpers: `benchmark_model_datasets()` (the `utils::data()` sets per
     model; `benchmark_inputs()` now reads its lists from it),
     `benchmark_case_model()` and `benchmark_missing_datasets(cases,
     libraries)`. The last one reads each library's data index with
     `utils::data(package = "opal", lib.loc =)`, without loading the
     package.
   * `benchmark_ab_main()` drops timing and count cases that either library
     lacks data for, with a message. It records them in
     `metadata$skipped_cases` and appends a "Skipped cases" table to
     `summary.md`. It stops if no timing case is left.
   * Measured code is unchanged: `benchmark_operation()`, the timed closures
     and `benchmark_objective()` are untouched. `benchmark_inputs()` only
     gets its name lists from the new helper.
   *Test:* `test-benchmark-models.R`, "A/B runs skip cases whose data sets a
   library lacks". It builds fake installed-library indexes: BASE has the BET
   data only, HEAD has everything.

## Numerical impact

None for any fit. Model code, likelihoods and reported quantities are
unchanged, and so is the scientific contract (v6). What changes:

* `opal_save()` of an object whose derived results hold `opal_obj`s with
  pre-0.1.5 (legacy) identities now rewrites those nested identities and the
  record's `payload_id` to the portable hashes. Objects written by opal >=
  0.1.5 are unaffected.
* `opal_grid()` with `directory`: a scenario with `phases` set gets a new
  checkpoint key. Its old checkpoint, keyed without phases, is not reused, so
  it is refitted once. Unphased scenarios keep their keys.
* `opal_globals()` has four more entries.
* timing-ab: cases without data in a library are skipped instead of erroring.

## Verification (R 4.6.2, this container)

* `devtools::document()`: only `man/opal_grid.Rd` changes (the `@return`
  sentence), and it is committed.
* Full `devtools::test()`: 0 failures, 0 errors, 2 skips (the opt-in
  benchmark baseline and the installed-package fresh-process test, both
  skipped on `dev` too).
* `R CMD check --no-manual --ignore-vignettes`: Status 2 NOTEs, both
  already there before this PR (hidden `.renvignore`; `head`/`tail` without
  visible global definitions in the composition helpers). W1 reported the
  same two.
* timing A/B, smoke profile, 5 rounds, single-threaded BLAS/OMP. BASE was
  `upstream/main` `ad6ba77` (opal 0.1.1, no `io_yft_*` data) and HEAD
  `819c9ff`, each installed to its own library, with HEAD's harness. Exit 0.
  `io_yft_fn` and `io_yft_gr` were skipped and listed; `opaka_fn`,
  `opaka_gr` and the `opaka_fit` paired counts were compared, and every
  enforced gate passed. Summary: `ab-smoke-vs-0.1.1-summary.md` beside this
  file. (HEAD is faster than 0.1.1 on opaka, from the work since 0.1.1, so
  the harness prints "refresh baseline" messages; these are informational.)

## Open points

* The upstream CI timing-ab on this PR compares against `dev` (0.2.0, which
  has the `io_yft_*` data), so it runs all smoke cases. The skip only takes
  effect when #218 (`dev` -> `main`) re-runs after this merges.
* Fix 2 is a completeness fix: no worker failure was reproducible with an
  installed package (see above).
