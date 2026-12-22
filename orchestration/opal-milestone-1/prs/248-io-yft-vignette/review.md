# #248 pre-PR review: IO yellowfin article on the configuration interface

Reviewer: Claude (pre-PR, Opus), 2026-12-17. Fork branch `248-io-yft-vignette` at
`b36da9d`, base upstream `dev` `80a27ec` (merge base). Diff: `_pkgdown.yml`,
`data-raw/generate-io-yft-new-interface-cache.R`,
`inst/extdata/io_yft_new_interface_cache.rds`,
`tests/testthat/test-io-yft-new-interface.R`, `vignettes/io-yft-new-interface.qmd`
(new), and short pointers in `quickstart.qmd` and `io-yft-ss3-comparison.qmd`.
No engine files are touched, so the engine-readability check does not apply.

Counts: **1 blocking, 6 should-fix, 12 nits, 4 design questions** (two of them are
pre-existing defects for issue drafts).

Line numbers refer to the files at `b36da9d`. "qmd" means
`vignettes/io-yft-new-interface.qmd`.

## Blocking

### B1. Part 2's residual of 7e-7 has a different cause than the article says, and the test is about 1400 times looser than the accepted 1e-8 (verified)

* **Where:** qmd:553-557 (the explanation), qmd:629-630 (Summary),
  `tests/testthat/test-io-yft-new-interface.R:51` and `:56` (tolerances), and the
  pr-draft's "Result" and "Deviation" paragraphs.
* **What the article says:** the remainder comes from the 1e-8 initial F that 0.2.0
  fixes for each fishery, "which the default configuration does not write". The
  article also says the length, index, recruitment and initial-recruitment terms are
  equal "to every digit the report holds".
* **What the code does:** the new model already applies an initial F of 1e-8 to each
  of its 17 fleets, including `llcpue` (`obj2$report()$init_F_f` is 1e-8 throughout).
  The difference comes from 0.2.0's three mirrored index fisheries 18-20. Each carries
  its own fixed 1e-8 initial F, so the index gear's initial F is 4e-8 in 0.2.0 and
  1e-8 here. At year 1 this moves spawning biomass by 1.35 t.
* **Evidence**, at C2's estimates:

  | Legacy reference | new + tau prior − legacy | lp_lf difference | SB difference |
  |---|---|---|---|
  | as stored | −7.36e-7 | −7.361e-7 (all of it) | 1.35 t |
  | `log_init_F_f[18:20] <- -Inf` | **3.6e-12** | 0 | 0 |
  | all 20 initial F at 0 | +2.98e-6 | | |
  | `log_init_F_f[17] <- -Inf` only | −4.9e-7 | | |

  With fisheries 17 at 4e-8 and 18-20 at 0, the legacy objective is unchanged
  (−7.362e-7). That confirms the mechanism.
* **The "every digit" claim is false.** `lp_lf` differs by 7.4e-7. The printed table
  (qmd:559-565, 7 significant digits) hides it, and lp_cpue differs by 7e-11.
* **The test cannot see this.** `expect_equal(..., tolerance = 1e-9)` is relative,
  which on a 14406 objective is about 1.4e-5 absolute. The term-wise check at :51 is
  equally loose (lp_lf is about 14055).
* **Failure scenario:** a change that moves the objective by up to about 1e-5 passes.
  The article teaches a wrong cause and points readers at `initial_f`, which would not
  help: `initial_state(initial_f = )` cannot write the survey fleet anyway (D2, F1).
* **Fix:** treat the mirrored series' initial F as a second legacy term, computed in
  the test, like the `log_lf_tau` priors:
  1. Build the legacy reference from `est` with `log_init_F_f[18:20] <- -Inf`.
  2. Assert `expect_lt(abs(new + tau - legacy_ref), 1e-8)`, absolute.
  3. Check the lp terms term-wise with `expect_lt(abs(diff), 1e-8)`, also absolute.

  Keep the stored-objective check (`:46`) against the unmodified legacy model, or move
  it into the generator (see S2). In the article, replace qmd:553-557 with the real
  cause: "0.2.0's index is four mirrored fisheries, each with a fixed initial F of 1e-8;
  the configuration's one index fleet has one." Show the zeroed reference giving about
  1e-12, list the term next to the tau priors in the Summary, and correct the pr-draft.
  The milestone's 1e-8 acceptance is then met with a margin of about 3000.

## Should-fix

### S1. `lambda = 4` is faithful, but the text and the pr-draft describe the prior counting wrongly (verified)

* **Where:** qmd:493-496 and 539-540; pr-draft "Deviation from acceptance" ("the
  interface counts a shared parameter's prior once").
* **Is `lambda = 4` honest?** Yes. It is faithful configuration, not a workaround that
  hides anything:
  * C2's estimates are the optimum of an objective with the index selectivity prior
    counted four times.
  * With `lambda = 1`, the gradient at C2's estimates is 0.558, the objective moves by
    29.39 (3 × the prior), and a refit would leave C2. This was checked by mutation:
    with `lambda = 1` the test fails on :56, :58 and :60, so the test guards it.
* **What is wrong is the pr-draft's explanation.** The interface counts a prior once
  **per row**, not once per shared parameter. Fisheries 15 and 16 share fishery 14's
  selectivity via `share`, and each row still carries its prior: removing the priors on
  15 and 16 changes `lp_prior` by −49.09. That is why 14-16 match 0.2.0 with no
  adjustment, and why only the index needs `lambda = 4` (one row here, four in 0.2.0).
* **Failure scenario:** a reader takes `lambda = 4` as a modelling choice, or takes the
  pr-draft's rule as the interface's behaviour.
* **Fix:**
  1. Reword the chunk comment and qmd:539-540: "0.2.0's index is four mirrored
     fisheries, each carrying the selectivity prior; the one `llcpue` row carries it
     with `lambda = 4` so that C2's estimates stay the optimum. A new model of this
     stock would leave `lambda = 1`."
  2. In the Summary, list the three 0.2.0 artefacts together: the tau priors and the
     mirrored initial F (legacy terms), and the four-fold prior (`lambda = 4`).
  3. Correct the pr-draft sentence.

### S2. The new test takes about 100 s against the 60 s per-file budget (verified)

* **Measured:** about 107 s in the worker's run. In the full suite here (4 cores, other
  jobs running): Part 1 54 s, Part 2 46 s.
* **Cost breakdown** (standalone):
  * `opal_config` 3.7 s;
  * `opal_setup` 5.5 s;
  * RTMB tape for the new model 20.6 s;
  * legacy tape 18.2 s.

  The file builds four tapes (Part 1 Dirichlet-multinomial and multinomial, Part 2
  new and legacy), so about 80 s is taping. `fn` and `gr` cost nothing.
* **Proposal.** None of these drops an assertion:
  1. **Remove a duplicate build elsewhere.** `test-opal-setup.R:625` ("the default
     preset sets up and builds on io_yft_obs", 29 s) tapes the same data with the same
     default preset and only other biology. Move its two assertions into Part 1's
     Dirichlet-multinomial test: the `opal_setup_bins_rebinned` message class, and the
     `setup_bins_rebinned` and `setup_defaults` ids. Delete the duplicate. This saves
     29 s suite-wide.
  2. **Move the multinomial optimum check to `skip_if_not_extended()`**
     (`helper-skip.R`; `test-coverage.yaml` sets `OPAL_EXTENDED_TESTS=true`, so it
     still runs on every PR). Add the checks that prove the cache can be rebuilt
     (S3): a fresh `opal_fit(newton_steps = 5L)` of Part 1 from the defaults, and the
     `relabel = FALSE` Part 2 build. This saves about 25 s from the file.
  3. **Part 2 keeps two tapes**, new and the zeroed legacy reference of B1. The check
     at :46 (stored estimates give the stored legacy objective) is already a
     `stopifnot` in the generator (data-raw:50). It can stay there, or the generator
     can store the zeroed-reference objective so the test compares against it with no
     third tape.
  4. **Result:** about 30 s (Part 1) + about 45 s (Part 2) = about 75 s. That is still
     above 60 in one file, so split it into `test-io-yft-new-interface-part1.R` and
     `-part2.R`. Alternatively, store the legacy reference's lp terms in the cache
     (verified by the generator) and drop the legacy tape: one file of about 57 s,
     at the cost of comparing against stored numbers rather than a live legacy build.
     I recommend the split; the live cross-check is the acceptance criterion.

### S3. Several cached numbers the article prints are not checked by the test (verified)

* **Where:** qmd:288-296 (Part 1's terminal depletions 0.216 and 0.307),
  qmd:608-617 (`refit_unchanged`: lp_lf, B0, depletion), and the `at_c2_estimates`
  lp_lf. The test checks only `refit$B0`, `refit$objective`, the Part 1 objectives and
  the gradients.
* **Failure scenario:** a change to `static_depletion_y`, or to the rebinning, leaves
  the stored numbers stale while the test stays green.
* **I rebuilt the cache from the data-raw script** with the sandbox file
  `case-studies/io-yft/vignettes/data/io-yft-workflow-fit.rds` (sandbox `main`, last
  changed in 7c0cfe8). The result is `identical()` to the committed `.rds` apart from
  `created`, so it is reproducible here today. The test does not prove that, though:
  it proves the stored estimates are an optimum, not that a fresh build reproduces the
  stored numbers.
* **Fix**, all cheap, with no new tape:
  * In Part 1: `expect_equal(terminal(obj$report()), cache$part1[[nm]]$terminal_depletion, tolerance = 1e-8)`.
  * In Part 2: `expect_equal(sum(new$report()$lp_lf), cache$c2$refit$at_c2_estimates$lp_lf, tolerance = 1e-10)`.
  * The `refit_unchanged` numbers and a fresh fit under the extended skip (S2.2).

### S4. The article says the multinomial fit starts from the defaults; the script starts it from the Dirichlet-multinomial estimates (verified)

* **Where:** qmd:53-54 ("Part 1's fits from the default starting values") and
  qmd:285 ("made like the first"). In fact `data-raw/...:99-100` uses
  `init_from(weights(cfg, ..., distribution = "multinomial"), dm$parameters)`.
* **Failure scenario:** a reader repeats the multinomial fit from the defaults, as the
  article describes it, and may reach a different optimum or take longer. The
  article's "nothing is tuned" claim then covers a fit it did not run.
* **Fix:** either fit the multinomial model from the defaults (and confirm it passes
  `opal_check()`), or say "started from the Dirichlet-multinomial estimates".

### S5. `opal_data_weights(fit1)` prints `fleet_1` … `fleet_17` and `index_1`, not fleet names (verified)

* **Where:** qmd:267. The help says the second argument `cfg` names fleets and
  indices.
* **Failure scenario:** the section that is meant to show the effective n per fleet
  shows positions, and the reader has to map `fleet_15` (absent: `fishing_trol_2` has
  no compositions) back by hand.
* **Fix:** `opal_data_weights(fit1, cfg1)`.

### S6. The setup output shows an engine warning that the text does not explain (verified)

* **Where:** qmd:207-218. `setup1` prints `[warning] engine: LF scheme 1 has observed
  bins narrower than the model grid.` The text says "the first message is the one to
  read" and does not mention the warning.
* **Cause:** the 195-198 bin is 3 cm wide.
* **Failure scenario:** a new user sees an unexplained warning on the default path,
  which the article presents as needing no tuning.
* **Fix:** one sentence: the 3 cm bin 195-198 is narrower than the 5 cm grid, and the
  rebinning handles it. The global `warning: false` also hides R-level warnings, so a
  new one would not surface at render; consider leaving it on for Part 1.

## Nits

* **N1** qmd:55-57: "Each part places the stored estimates with `init_from()`".
  Part 1 uses `opal_attach_fit()`.
* **N2** qmd:339: "2 of 39 bin edges per sample". A sample has 39 bins and 40 edges.
* **N3** qmd:621: "B0 moves by a few tonnes". The move is 24 t (4095646 to 4095622).
* **N4** qmd:309: "the stored 310 parameters of `cache$c2`". The list holds 477
  values, of which 310 are free.
* **N5** The "not run" table, qmd:67-76, against CONFIG-SPEC §9.5:
  * Deviations are stage 5 for every quantity (`stage_deviations`), not 8 for growth
    and M.
  * `by_seasons()` on catchability runs in stage 1a (Part 2 uses it), but the row
    reads as if catchability varying in time were stage 8.
  * Optionally add rows for composition form (6), the catch interval (10) and outputs
    and year start (1b).

  The brief's required items (catch methods, event fractions, blocks, partitions) are
  all present and correct: Pope 6, continuous 10, timing 6, biology 5, spawning 7,
  initial state 9, sex 11a, areas 11b, random effects not scheduled.
* **N6** qmd:389-391: "the objective equals 0.2.0's four series while the index
  observation terms are fixed and equal" does not parse.
* **N7** qmd:458-459: "; with a logical for `do_rec_bias_ramp` since #245." is a
  sentence fragment.
* **N8** data-raw:2-3 and :30 say the article "renders in about a minute" and that the
  fits take "about 6 minutes". Measured: render 3 min 16 s here (the worker measured
  3 min 4 s); regeneration 7 min 31 s here (the worker's notes say about 20 min).
* **N9** data-raw:21-23 says the Part 1 configuration "repeats the article's chunk",
  but the script skips the `weights(…, "llcpue", tails = "accumulate")` line (a no-op
  apart from `origin`). Both the script and the test (:65-71) copy the biology instead
  of reading the chunk, as Part 2 does. Run the `biology`, `config` and
  `weights-tails` chunks instead, so the article, test and cache cannot drift apart.
* **N10** qmd:594: the comment "samples in 190-195, …" should read "fish in".
* **N11** `cache$source` records the sandbox path and opal's SHA, but not the sandbox
  commit or a checksum of the source `.rds`. Add `tools::md5sum(stored)` and the
  sandbox commit, so the C2 estimates can be traced exactly. Today the trace holds:
  the sandbox file is unchanged since 7c0cfe8, and the generator asserts its objective
  against the stored `opt` to 1e-6 and its 310 parameters.
* **N12** test:7 reads the cache at file level, outside any `test_that()`. A missing
  file then errors the whole file instead of failing a test. Minor; move it inside, or
  add `skip_if_not(nzchar(...))`.

## Design questions

### D1. `init_from()` silently misplaces or drops values on a parameter list of the wrong shape (verified; pre-existing, issue draft, not this PR)

* **Where:** `R/opal-legacy.R:1657-1690`. It uses `rep_len(value, count)`, and
  `keep <- !is.na(i)` drops without a message. The article depends on it: it has to
  cut C2's 20-fishery list to 17 by hand (qmd:508-513).
* **Contract sweep:**

  | Valid-looking input | Result |
  |---|---|
  | C2's full 20-fishery list (`init_from(cfg2, est)`) | no error; **84 of 102** selectivity `init` values misplaced (the 20×6 matrix is truncated column-major to 102 elements) |
  | `rdev_y` of length 255 for 256 steps, or 257 | no error (recycled or truncated) |
  | `par_sel` 17×5 | no error |
  | `log_B0 = NA` | `init` becomes NA, `origin` "user" |
  | `log_B0 = numeric(0)` | no error |
  | `log_init_F_f` with no `initial_f` rows (the worker's finding 3) | silently dropped |
  | `log_B0 = "15"` | unclassed base error |

* **Fix:** a classed `legacy_argument` error when a length differs from the slot count
  (other than 1), and when a value is non-numeric or NA. Give a message naming the
  elements dropped for lack of rows.
* **Why it matters here:** a reader who follows the article with the full list gets a
  silently wrong model.

### D2. The worker's findings 1-3 are confirmed; none belongs in this PR (verified)

* **F1.** `initial_state(cfg2, initial_f = 1e-8)` writes rows for the 16 fisheries
  only. `opal_setup()` then raises `opal_setup_parameter_value` (missing `initial_f`
  for `llcpue`). This is a valid verb call leading to a setup error. It also blocks
  writing 0.2.0's index initial F on the new side, which is why B1's term belongs in
  the test.
* **F2.** With the `initial_bias_adjustment` rows that `initial_state(deviations = TRUE)`
  writes kept, the objective at C2's estimates rises by 0.393. Whether those rows
  should default to 1 is a design question against 0.2.0's initial population.
* **F3.** `init_from()` drops `log_init_F_f` silently. This is part of D1.

All three belong in issue drafts. The article documents its workaround for F2 openly
(qmd:473-482).

### D3. One rule for 0.2.0 artefacts in a "reproduce the legacy model" configuration

The PR handles three artefacts three ways:
* the unused tau priors are a legacy constant;
* the four-fold index prior is configuration (`lambda = 4`);
* the mirrored-series initial F is unexplained, and wrongly attributed (B1).

**Proposed rule:** configure what changes the gradient at the estimates (needed for
"a refit stays"), and compute in the test, as listed legacy terms, what is constant or
cannot be written. That gives `lambda = 4` as configuration, and the tau priors and
the 18-20 initial F as legacy terms. Then state the rule once in the article.

### D4. The global `warning: false` and the `suppressWarnings()` calls around every `opal_rtmb()`

The article and test hide any warning a future engine change would raise. A docs
article on the default path could let warnings show where they are expected to be
none.

## Wave-2 carry-overs and composition weighting (README sections)

**Relabelled last bins** (qmd:313-341): done, inside `prepare()`.
* It is two assignments (`bin_upper` and `bin_lower`) rather than one line, and is
  explained in a sentence.
* "Reproduces C2 exactly" is met only after B1's fix (today the difference is
  7e-7 + tau).

**Data unchanged** (qmd:585-622): present.
* It uses the default 5 cm grid.
* The rebinning message for the 198 edge is referenced back to Part 1's output (shown
  there in full) rather than shown again.
* The comparison with C2 is shown and explained: the `rebin_counts()` example is
  correct (2/7 of the plus bin goes to 195-200).
* "Close, not identical" holds: lp_lf 14054.65 against 14054.76; B0 −24 t (N3).
* The numbers are not tested (S3).

**`tails = "accumulate"` for llcpue, with the reason:** present (qmd:170-192).
* The −30 bin and the 45 cm plus bin in plots are explained.
* It is indeed the default for all 16 composition rows (verified).
* The verb equals the direct edit: `identical()` TRUE (verified).

**Quarterly observations at f = 0 in stage 1a, and stage 6:** stated (qmd:78-80).

**Composition weighting**, all four items present:
* What the Dirichlet-multinomial does, with the effective n formula; the formula
  matches `opal_config()`'s message.
* Effective n per fleet, through `opal_data_weights()`. It prints positions, not
  names (S5).
* The depletion shift: 0.216 against 0.307, from the cache (S3, S4).
* Switching with `weights()`: theta rows go from 16 to 0 (verified).
* The reserved name `"dirichlet_multinomial_saturating"` exists
  (`R/opal-forms.R:172`, not scheduled), as stated.

**Gap items:**
* U1: `vary("catchability", "llcpue", by = by_seasons())` is correct. The brief's
  `seasons()` does not exist; `by_seasons()` is the exported name.
* A12: one line (`ave()` per season).
* A16: `get_bias_adj_vector(..., do_rec_bias_ramp = TRUE)` takes the logical. The ramp
  is 8.8e-7 from the stored rounded values, as stated.

**Option names:** used throughout; no integer codes.

## Checked and found clean

* **Full suite** (NOT_CRAN=true, OPAL_SOURCE_ROOT=/home/user/opal, at b36da9d):
  12051 passed, 0 failed, 0 errors, 6 skipped, 32 warnings (existing), 22 min on
  4 shared cores.
* **R CMD check with CI's arguments:**
  * build: `--no-manual --no-build-vignettes`;
  * check: `--no-manual --ignore-vignettes`;
  * result: 0 errors, 0 warnings, 2 NOTEs, both on dev (`.renvignore`; `head`/`tail`
    globals).

  `_R_CHECK_FORCE_SUGGESTS_=false` was needed only because the `quarto` R package is
  not in this environment.
* **Article render** (Quarto, as written, from the cache): 3 min 16 s, no errors. All
  printed outputs match the text except where listed above.
* **Cache regeneration** from the data-raw script: identical to the committed file
  apart from the timestamp (7 min 31 s).
* **Test integrity:**
  * Mutation (`lambda = 4` to 1): three expectations fail.
  * No leaks: no options, environment variables, files or `setwd()`. Chunks are
    evaluated in fresh environments whose parent is `globalenv()`, and nothing is
    assigned globally.
  * Part 2 skips when `vignettes/` is absent, as in R CMD check, where tests run from
    `opal.Rcheck/tests`.
* **Part 2 configuration against `io_yft_map`:**
  * the 9 fixed selectivity parameters (index 2 for fisheries 4, 5, 7 and 13; index 4
    for 4, 5, 7, 9 and 13);
  * the 14-16 share (map levels 44-47);
  * the K multipliers at age classes 2-10;
  * the 28 initial deviation rows, fixed at 0;
  * 310 free parameters in both models;
  * the refit stays: B0 4095646, depletion 0.30718, both equal to C2.
* **Function claims:** `by_seasons()`, `opal_attach_fit()`, `rebin_counts()`,
  `opal_data_weights()`, `init_from()`, `initial_state()` and `get_bias_adj_vector()`
  are all exported with the arguments used. The Pope setup message is shown live and
  matches §9.5's `stage_catch_method`. `newton_steps = 5L` is what the quickstart uses.
  Part 1's gradient goes from 8e-3 to 1.5e-10 after the Newton steps.
* **Cross-links:** `quickstart.qmd` and `io-yft-ss3-comparison.qmd` link
  `io-yft-new-interface.html` relative to the pkgdown site, and the article is listed
  in `_pkgdown.yml`. The Opakapaka quickstart keeps the legacy preset; the comparison
  article is kept.

## Not run here

* **`pkgdown::check_pkgdown()`** fails in this environment before it reads the site
  configuration: the `quarto` R package is not installed. The worker reports it
  passing.
* **The pkgdown article build and `dev/check-site-links.py`** were not run. The worker
  reports cdnjs is blocked; both need CI.

## Fix check (de8cc80 on fork `tmp-248-review-fixes`, 2 commits on b36da9d)

Scope:
* the fix diff `b36da9d..de8cc80`;
* a mutation check;
* the touched tests (`-part1`, `-part2`, `test-opal-setup.R`, `test-opal-setup-catalogue.R`) from source, with and without `OPAL_EXTENDED_TESTS`, and in the installed-package layout CI uses;
* regenerating the cache.

The article was not re-rendered, and pkgdown is left for CI.

Counts: **1 blocking, 0 should-fix, 4 nits.** The blocking item was already in the PR at b36da9d, and I missed it in the first review. The fixes made it matter, because they moved a CI-run assertion into a file that CI skips.

### Blocking

#### FC1. The article tests never run in CI, so the assertion moved out of `test-opal-setup.R` loses its CI coverage (verified)

* **Where:** `tests/testthat/helper-io-yft-new-interface.R:5-7`. `io_yft_article_path()` is `test_path("..", "..", "vignettes", ...)`, and it ignores `OPAL_SOURCE_ROOT`.
* **How CI runs the tests:** R CMD check (`R-CMD-check.yaml:34`) and covr (`test-coverage.yaml:23`) run them from the installed package with `OPAL_SOURCE_ROOT` set. There, `../../vignettes` does not exist.
* **What happens:** both `test_that` blocks without the extended switch skip with "package sources not available". So do the extended ones in `test-coverage`, the only workflow that sets `OPAL_EXTENDED_TESTS`.
* **Reproduced:** I copied `tests/` out of the tree and ran `test_dir(load_package = "installed")` with `NOT_CRAN=true` and `OPAL_SOURCE_ROOT` set. Result: 0 expectations run, every article test skipped.
* **What was lost:** before the fix, the removed test in `test-opal-setup.R` ran in CI. It asserted the `opal_setup_bins_rebinned` message by class, the `setup_defaults` id, and a finite objective of the default preset on `io_yft_obs`. Those assertions now run only locally.
* **The catalogue test still passes:** `setup_catalogue_elsewhere` only checks the text of the named file. In form the relocation is correct, but the assertion it points to never executes in CI.
* **Not a regression in timing:** the original single test file had the same skip, so B1, S3 and the whole Part 2 identity were never exercised by CI either. My first review wrongly listed that skip as clean.
* **Fix:** resolve the root as `test-opal-setup-catalogue.R`'s `source_root()` does:
  ```r
  io_yft_article_path <- function() {
    root <- Sys.getenv("OPAL_SOURCE_ROOT")
    if (!nzchar(root)) root <- test_path("..", "..")
    file.path(root, "vignettes", "io-yft-new-interface.qmd")
  }
  ```
  With this change, in the installed layout Part 1 passes 5 and Part 2 passes 16 (33 s and 44 s here), and the extended tests then run in `test-coverage`.
* **Cost:** R CMD check's test step grows by about 80 s, minus the 29 s duplicate build that was removed. The fix check also wants the extended pair in coverage: about 6 min there.

### Nits

* **FN1 (verified).** The test no longer builds the unmodified 0.2.0 model.
  * The old check (unmodified legacy equals the stored objective, relative 1e-10) is now a bound: `0 < |stored − reference| < 1e-5` (`-part2.R:32-34`). The exact check is the generator's `stopifnot` at 1e-6.
  * The term is computed, not hard-coded. But a change confined to the three mirrored fisheries' path could move it by up to 1e-5 unseen.
  * Suggestion: have the generator store `objective_reference`, and assert `expect_equal(legacy$fn(legacy$par), cache$c2$objective_reference, tolerance = 1e-10)`. That needs no extra tape.
  * The comment at :31 says "positive", but the test asserts `abs()`.
* **FN2 (verified).** `cache$source$sandbox_commit_of_file` depends on the clone's history depth.
  * The worker recorded `05586e9`, the boundary commit of a shallow clone. On sandbox `main` the file's commit is `7c0cfe8`, and that is what my regeneration recorded.
  * The blob is the same: `7428802…` at both commits. The md5 `4c254463…` matches the file.
  * Suggestion: record `git hash-object` of the file (or the md5 only) rather than a commit from `git log -1`.
* **FN3 (plausible).** qmd "objectives differ only by constants, so the gradient of the two models is the same". The mirrored initial-F term depends weakly on the parameters, through the population, so it is not strictly constant. The effect is negligible: the gradient is below 1e-3 and the refit stays. Something like "differ only by terms that do not move the optimum" would be exact.
* **FN4 (verified).** The removed `test-opal-setup.R` test also checked a finite objective at the **default starting values**, with a Linf/k/t0 biology.
  * The new Part 1 test checks at the stored estimates. Default starts are now covered only by the extended fresh fit.
  * The Linf form is still covered by `test-config-biology.R` and `test-growth.R`.
  * If FC1 is fixed, this is minor. Optionally add `expect_true(is.finite(...))` at `cfg`'s own `init` in Part 1, which costs one more tape (about 20 s), or leave it to the extended test.

### Checked and found clean

**B1:**
* The reference is built in the test from the stored estimates, with `log_init_F_f[18:20] <- -Inf`. It is computed, not hard-coded.
* The test asserts the objective identity and each lp term to an **absolute** 1e-8.
* Mutation: removing the `-Inf` line fails 3 expectations (lp_lf 7.4e-7; objective 7.4e-7; mirrored term 0).
* The article's explanation, objective table, term table (with an `abs_difference` row) and Summary now match the code: about 1e-12 residual, and stored = reference + initial-F term.

**S1:** the text says priors count per row, and `lambda = 4` is described as a 0.2.0 artefact, with "a new model would leave `lambda = 1`".

**S2 (no assertion weakened):** every old assertion is still asserted at the same or a tighter strength.
* Terms: relative 1e-9 became absolute 1e-8.
* Refit B0: 1e-4 became 1e-6.
* Both Part 1 optima: objective 1e-8 and gradient below 1e-3. The multinomial one is now under the extended switch.
* The old unmodified-legacy check became a bound (FN1).

Times from source on 4 shared cores:

| File | Without the switch | With `OPAL_EXTENDED_TESTS=true` |
|---|---|---|
| `-part1` | 5 passed, 2 skipped, 47 s | 10 passed, 156 s |
| `-part2` | 16 passed, 1 skipped, 38 s | 24 passed, 209 s |

`test-opal-setup.R` (673 passed) and `test-opal-setup-catalogue.R` (12 passed) pass. The catalogue entry is a correct relocation in form; see FC1 for whether it runs.

**S3:**
* Part 1 depletion, `at_c2_estimates` lp_lf and objective, and the refit B0, objective and depletion are now tested in the default run.
* `refit_unchanged` and the fresh fits are tested under the extended switch, and pass.

**S4:**
* The multinomial fit now starts from the defaults.
* It reaches the same optimum: objective 12245.952170 in both caches, parameters within 1e-13, depletion 0.3074687.

**S5 and S6:** `opal_data_weights(fit1, cfg1)` is used, and the 3 cm bin warning is explained.

**Nits N1-N12:** applied as listed in the worker's notes.
* N5's table now matches §9.5, including by-season catchability running in stage 1a and deviations at stage 5.
* N9: the generator and the tests read the article's `biology`, `config` and `weights-tails` chunks.

**Cache:**
* I regenerated it from `data-raw/` at de8cc80 with the sandbox file.
* The result is `identical()` to the fix branch's `.rds`, apart from `created` and `sandbox_commit_of_file` (FN2).
* The md5 recorded in the cache matches the source file.
* C2's parameters and refits are unchanged from b36da9d.

## Fix check 2: Gemini round and restructure (e426763..0f1021d on fork `tmp-248-gemini-fixes`)

**Verdict: GO.** No blocking or should-fix findings; 5 nits.

Scope:
* the diff `e426763..0f1021d` (557a6e8, dc959ac, 0f1021d);
* the Gemini list (`gemini-review.md`) and the worker's notes;
* claims in the user article checked against running code;
* the developer article diffed against Part 2;
* two mutations;
* the touched tests in CI's installed layout (`OPAL_SOURCE_ROOT` set), with and without `OPAL_EXTENDED_TESTS`;
* both articles rendered;
* `check_pkgdown()`.

`dev/check-site-links.py` was not run (left for CI).

### Gemini items, spot-checked against running code

**B1 (verified).**
* `opal_obj(setup, random = "rdev_y")` raises `opal_setup_argument`.
* `random = TRUE` on every `recruitment_deviation` row sets up, and the object's random effects are `rdev_y`.
* `random = TRUE` on 10 of those rows: "not scheduled".
* The article's rows and paragraph say exactly this.

**B2 (verified).**
* `R/likelihoods.R:239` uses `alpha = pred * exp(log_lf_tau)`, a concentration independent of n.
* The article now calls it saturating (SS3 CompError 2), with effective n = n(1+theta)/(n+theta), at most 1+theta.
* It says the linear form is not offered.
* The reserved name is untouched, as routed.

**S1 (verified).**
* Catchability `by_blocks(1990)` sets up.
* Catchability `form = "analytic"` gives stage 8.
* Selectivity `by_blocks(1990)` gives stage 5; the `"fixed"` selectivity form gives stage 5.
* The table rows match.

**S6 (verified).**
* The generator reads LEN from the bundled `io_yft_multistart.rds` and asserts its stored objective to 1e-6.
* It records the md5 of that file; no outside file is needed.
* The rendered developer article shows `stored_C2` 14406.5847983, `legacy_reference` 14406.5847975 and `mirrored_initial_F` 7.36e-7.

**The other items:**
* S2 and S4 are applied.
* S3, N1 and N2 are applied, moved with the text to the developer article.
* S5.1, S5.2 and S5.4 are applied; S5.3's non-extended check was dropped, as the notes say (the stored multinomial optimum is extended-only, accepted).
* N4, N5 and N6 are applied.
* DQ3 is answered.
* **N3 is not applied** (FN5 below), although the notes say it moved.

### User article: claims against code (verified)

* **Counts and grid:**
  * 15 of 16 fisheries have compositions.
  * 198 cm is the one off-grid edge, in 1114 fishery samples.
  * Defaults: `recruitment_bias_adjustment` init 1, `add_to_comp` 1e-8, one catchability, logistic selectivity, no K multipliers.
* **Double normal slots 1-6:** peak, plateau, ascending width, descending width, initial level, final level (`sel_double_normal()` docs).
* **The four logistic fisheries:** `fishing_ll_1`, `ll_2`, `ll_4` and `ps_4` are io_yft_map's fixed rows 4, 5, 7 and 13. C2's curves for them are 0.999 at the largest length, so C2 did make them asymptotic. `fishing_other_4` (row 9) is dome-shaped in C2 (0.316 at the largest length).
* **`by_mirror()`:** it removes the 12 selectivity rows of `trol_2` and `trol_4`, so the shared curve carries one prior.
* **K multipliers:** equal to `exp(io_yft_parameters$log_k_mult)` at indices 2-10.
* **The refined model:**
  * 310 free parameters;
  * objective 14125.02, passes `opal_check()`;
  * B0 4,096,941 and depletion 0.3011, against C2's 4,095,647 and 0.3072, as the orchestrator stated;
  * the developer article's unchanged-data B0 move is 24.07 t, as the user article says.

### Developer article

Against Part 2 at 557a6e8 (after the Gemini fixes), the developer article differs only in:
* the new intro;
* the share sentence at `io-yft-matches-0.2.0.qmd:150-153`;
* a shorter Summary.

Against e426763, it also carries the Gemini N1/N2 text and the DQ3 paragraph.

### Mutations

| Mutation | Default tier | Extended tier |
|---|---|---|
| Refined: drop `vary(..., by_seasons())` | **fails**: 307 parameters, tape error | |
| Refined: drop the `var_adjust` loop | **fails**: objective 9912 vs 14125, gradient 25.7 | also fails the fresh fit |
| Replication: `lambda = 4` → 1 in the developer article | passes (not covered, as accepted) | **fails**: 10 expectations (at-C2 objective, refit objective, B0, depletion, both data variants) |

### Tests, in CI's installed layout

| Test | Default tier | Extended tier |
|---|---|---|
| `-part1` | 3 + 3 expectations, 17 s | 22 + 11, 45 + 49 s |
| `-refined` | 9, 27 s | 9 + 6, 27 + 112 s |
| `matches-0.2.0` | skipped | 15 + 9, 202 + 214 s |

No failures in either tier. The other io-yft tests also pass.

### Renders and pkgdown

* User article: 4 min 9 s, no errors.
* Developer article: 51 s, no errors.
* `check_pkgdown()`: "No problems found", with the quarto R package installed from its GitHub source, which this environment had lacked.

### Nits

* **FN5.** Gemini N3 was not applied. `abs_difference` still prints as `0.000` inside the mixed matrix (developer article c2-terms), although the notes say it moved. Print it on its own line, e.g. `signif(abs(...), 2)`.
* **FN6.** The developer article explains `share` against `by_mirror()` twice: at :150-153 (the new sentence) and at :181-185 (557a6e8's paragraph). Keep one.
* **FN7.** In the developer article, "The remainder … is of the order of 1e-12": with the multistart estimates it prints exactly `0`. Say "below 1e-10" or "zero to printing precision".
* **FN8.** The user article says twice that the stage-1a list is at the end (:42-43 and :66).
* **FN9.** The user article's comments:
  * :303 "(default: no default, required)" is awkward;
  * :264 is one long line;
  * the "not the same model" list (:467-478) omits the smaller differences: the initial-state rows, and `add_to_comp` 1e-8 against 1e-10. It does not claim to be exhaustive, so this is optional.
