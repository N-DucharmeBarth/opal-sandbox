# Review round 2: #337 step (b), branch `337-selectivity-impl` at 3dfb580

Independent review following `gemini-review-prompt.md`. I did not read any other review
or the notes and draft for this PR before writing this report. The review covers
`git diff origin/dev...fork/337-selectivity-impl` (55 files).

Environment: R 4.6.2 (`/opt/renv46`). The branch was installed with `R CMD INSTALL`;
`devtools::test()` ran with `NOT_CRAN=true` and `OPAL_SOURCE_ROOT` set. Scripts were in a
scratch directory, and mutation checks ran on a throwaway copy of the checkout.

**Summary:** 0 blocking, 3 should-fix, 6 nits, 5 design questions.

## Blocking

None found.

## Should-fix

### S1. The new objective-identity test adds 91 s to the default tier

`tests/testthat/test-opal-setup.R:1229` ("a configuration in natural units has the
objective of the engine configuration") is skipped on CRAN only, so it runs under
`NOT_CRAN=true`. It builds and evaluates opakapaka, io_yft and opal_baseline twice each.

* **Measured:** 91.4 s, the slowest test in `test-opal-setup.R`. The pre-existing 0.2.0
  identity tests take 48.7 s (opal_baseline) and 28.8 s (io_yft).
* **Status:** verified (`testthat::test_dir(..., filter = "selectivity-units|opal-setup$")`,
  sorted by `real`).
* **Suggested fix:** keep opakapaka in the default tier and move io_yft and opal_baseline
  behind `OPAL_EXTENDED_TESTS`. The io_yft identity is already covered by `init_from()`
  on fit C2 in `test-opal-legacy.R`. Alternatively, build each `setup_quiet(recomputed)`
  once: it is called twice per model.

### S2. Surviving mutants in the new code

Each mutation below was applied alone. I then ran the relevant test files with
`load_all()`.

| Mutation | Test files run | Result |
|---|---|---|
| `R/opal-selectivity-units.R:19`: double normal width default prior SD `1` -> `2` (engine SD 4 instead of 0.2.0's 2) | selectivity, setup, config, verbs, default, prior, form | 0 failures |
| `R/opal-estimates.R:135-141`: length-bin check of `.opal_estimates_check()` removed | selectivity-units | 0 failures |
| `R/opal-selectivity-units.R:351`: `peak2` grid-edge check (`setup_selectivity_value`) removed | opal-setup, selectivity-units | 0 failures |
| `R/opal-selectivity-units.R:372`: Richards `descending_offset` text "still rising" -> "flat" | opal-setup, selectivity-units | 0 failures |
| `R/opal-verbs.R`: `priors()` student/beta guard for selectivity removed | opal-verbs, selectivity-units | caught (1 failure) |
| `R/opal-selectivity-units.R:340`: plateau limit disabled | opal-setup | caught (3 failures) |

* **Why each matters:**
  * The first default is what keeps a default-preset configuration on 0.2.0's
    `normal(., 2)` on every engine slot.
  * The S7 slope test (`test-opal-setup.R`, "the engine prior spread follows the slope")
    compares ratios against whatever `prior_par2` holds, so it cannot detect a wrong
    default.
  * The `estimates_config` test hands it a configuration that already fails on the
    fleet count (io_yft) or the forms (other_forms). The length-bin branch is never
    reached.
* **Status:** verified.
* **Suggested fix:**
  1. Pin the default `prior_par2` per kind on a fresh `form()` under the default
     preset, or pin the engine `par2` equal to 2 for every slot after `opal_setup()`.
  2. Add an `estimates_config` case that differs only in `length_bins`.
  3. Add a `peak2`-at-`xmax` case, for example `plateau_fraction` chosen so that `peak2`
     is the largest midpoint.
  4. Match the "still rising" text in one test.

### S3. `setup_selectivity_no_grid` is reported once per version, but the spec says once per quantity

* **Where:** `R/opal-selectivity-units.R:281-286` issues one problem per version when
  rows exist and there is no grid. The CONFIG-SPEC section 9 row (changed in this PR) says
  "reported once per quantity, naming its versions". Only the no-rows path in
  `R/opal-setup.R:649-657` does that.
* **Input:** `opal_from_legacy()` on the opakapaka quickstart, with
  `.opal_sel_grids` mocked to return no grids. This is the setup of the existing test
  "setup_selectivity_no_grid and setup_selectivity_grid".
* **What happens:** three problems, "Selectivity version 'fleet_1' needs ...", then the
  same for 'fleet_2' and 'fleet_3'.
* **Status:** verified.
* **Suggested fix:** collect the versions per quantity in
  `.opal_setup_check_selectivity()` and issue one message with the same wording as
  `R/opal-setup.R`. Alternatively, change the spec row to describe both paths.

## Nits

### N1. `setup_transform` on a selectivity row does not name the slot

* **Where:** `R/opal-setup.R:931-935`. The spec row (section 9) says
  "Parameter '{parameter}' (slot '{slot}' of version '{version}' for selectivity) ...".
* **Input:** `transform = "none"` on fleet_1's `l95_minus_l50`.
* **What happens:** the message is "Parameter 'selectivity' is estimated on the log scale
  in this version; transform 'none' is not available." It says neither the slot nor the
  version.
* **Status:** verified.
* **Suggested fix:** use `.opal_setup_row_label(pt, i, slot)` or the spec's form.

### N2. `summary()` of a format-1 configuration labels engine slots as natural units

* **Where:** `.opal_sel_describe()` (`R/opal-selectivity-units.R:387`) does not read
  `config_format`.
* **Input:** a configuration with `config_format` 1 and engine values in its selectivity
  rows.
* **What happens:** `summary()` prints "l50 0 cm*, l95_minus_l50 0 cm*, ..., peak 0 cm*".
  `opal_setup()` correctly rejects the same object.
* **Status:** verified.
* **Suggested fix:** for format < 2, print the selectivity block as "engine slots
  (format 1; rebuild)", or omit it.

### N3. The logit-normal prior prints "+- 2" next to a probability

* **Where:** `R/opal-selectivity-units.R:418-419`.
* **What happens:** in the article, the double normal line reads
  "plateau_fraction 0.01799* [logitnormal 0.01799 +- 2]". The 2 is an SD on the logit
  scale, but it reads as ±2 on a proportion.
* **Status:** verified (article code run).
* **Suggested fix:** print "+- 2 (logit)". Lognormal already prints a multiplicative
  factor.

### N4. Logit slots lose precision near the top of their range

* **Where:** `R/opal-selectivity-units.R:60, 83`.
* **What happens:** an engine slot p round-trips as `logit(expit(p))` with these absolute
  errors:

  | p | Error |
  |---|---|
  | 5 | 1.9e-14 |
  | 8 | 3.2e-13 |
  | 10 | 9.7e-13 |
  | 12 | 1.2e-12 |
  | 14 | 1.2e-10 |
  | 15 | 2.2e-10 |

  Below 8 the error is within the PR's 1e-13 claim; above about 8 it is not. An estimated
  `end` near 1 sits in that range in many double-normal fits. The `init_from()`
  -> `opal_setup()` slot is then off by up to 2e-10 rather than "within 1e-13". The
  objective effect is negligible, because the curve is flat there.
* **Status:** verified (`.opal_sel_to_natural()` / `.opal_sel_to_engine()` on
  `p = c(5, 8, 10, 12, 14, 15)`).
* **Suggested fix:** state the precision in CONFIG-SPEC 5.12a ("logit rows: relative
  1e-16 / (1 - v)"), or lower the logit cap. Log rows and locations round-trip exactly at
  every value I tried.

### N5. `opal_estimates()` does not check `dt` or `min_age` for age selectivity

* **Where:** `R/opal-estimates.R:142-145` compares `n_age` only. The age grid is
  `(min_age / dt + 0:(n_age - 1)) * dt`.
* **Input:** a configuration with the fit's fleets, forms and `n_age` but another `dt`
  (n_age set explicitly).
* **What happens:** locations and widths are scaled by the wrong factor, and no
  `estimates_config` error is raised.
* **Status:** plausible (from reading the code; not reproduced).
* **Suggested fix:** compare `.opal_sel_grid(cfg, "selectivity_age")` with the fit's age
  grid, as is done for `len_mid`.

### N6. The width guard in `opal_estimates()` differs from setup's for the logistic

* **Where:** `R/opal-estimates.R:167`.
* **What happens:** the guard requires both `l50` and `l95_minus_l50` to be estimated.
  The setup check (`R/opal-selectivity-units.R:327`) needs only the width estimated and
  takes `l50` from `init`. So a fit with `l50` fixed and the width estimated past the grid
  gets no message.
* **Status:** from reading the code.
* **Suggested fix:** take a fixed slot's value from the configuration's `init`.

## Design questions (never blocking)

* **D1. Grids are per quantity, not per version.** `.opal_sel_grids()` keys on
  `selectivity_length` / `selectivity_age`.
  * Stage 5's per-fleet composition grids, sex- or area-specific length grids
    (partitions) and age-based versions with their own age range would each need a grid
    per version.
  * The share-conflict rule ("same kind on the same grid") is then also per version.
  * Should `.opal_sel_context()` take the version's grid now, so the signature does not
    change later?
* **D2. Time-varying selectivity through versions and deviations.**
  * A block of versions works unchanged: each version has its own natural rows on the
    same grid.
  * Random-walk or annual deviations, once added, would act on engine slots. Their SD
    then means different things per kind: grid SDs for a location, a log for a width, a
    logit for a probability.
  * Should the deviation SD follow the prior rule (stated on the estimation scale, per
    kind) and be documented in 5.12a now?
* **D3. Defaults are tied to the grid at the time `form()` ran.**
  * The bounds (the natural values of engine ±7) and the location prior SD (2 grid SDs)
    are written from the grid of the moment.
  * After `length_bins` changes, the natural values stay (as intended), but the bounds
    no longer snap to engine ±7, so explicit bounds appear. The prior SD also no longer
    equals 2 engine units.
  * Should `form()` or a settings change re-derive rows whose `origin` is "default"?
    (Not reproduced.)
* **D4. `slot =` needs the slot in every matched version.**
  * `parameter_values(cfg, "selectivity", slot = "l50", init = 30)` errors as soon as
    one version is a double normal (verified). The error is documented and clear.
  * Would matching only the versions whose form has the slot, with a message, suit
    multi-fleet models better?
* **D5. Age names.**
  * `summary()` shows `A50` and `A95_minus_A50` for age versions.
  * `slot =`, setup messages and `opal_estimates()` labels use `l50` and
    `l95_minus_l50`.
  * Either accept the age names in `slot =` as aliases, or use one name set everywhere,
    before the plot-metadata PR fixes the labels.
* **Stage 1b engine:** if 1b's engine takes natural parameters, the clamp ranges, the
  logit precision (N4) and the legacy-record exception go away. The estimation-scale
  prior rule carries over unchanged.

## Checked and found clean

* **Conversions against the engine:** every slot of all three forms against
  `sel_logistic()`, `sel_double_normal()` and `sel_double_richards()`. Locations, widths
  (`exp(p) s`), double normal half-widths (`s sqrt(log 2 exp(p))`), shapes and
  probabilities all match the engine's formulas.
* **Age selectivity with `dt = 0.25`, end to end:** setup -> `opal_obj()` ->
  `report()$sel_fya` with `l50 = 3`, `l95_minus_l50 = 1` gives selectivity 0.5 at 3 years
  and 0.95 at 4 years. The engine's `min_age` and the configuration's age grid agree.
* **Default priors:** under the default preset every kind maps to 0.2.0's engine
  `normal(init, 2)`. Lognormal and logit-normal centres convert exactly. The slope of a
  double normal width is 2.
* **Adapter priors:** one engine "normal" per `par_sel`, with spreads scaled by the slope.
* **`init_from()` on the stored opakapaka quickstart fit:** after `init_from()` and
  `opal_setup()`, `par_sel` equals the fit's to 2.2e-16.
* **`opal_estimates()`:**
  * On a real fit with a single estimated selectivity element (`opt$par` named
    `par_sel`), it returns one correct row: `fleet_1:l50`, 37.59 cm, SE 0.178.
  * The delta-method slopes match the derivatives.
* **Verbs:**
  * `priors(slot = c(...))` and `parameter_values(slot = c(...))` with per-slot vectors
    map the values in the order given, across several versions.
  * `par1 = "init"` works with `slot`.
  * Duplicate slot names and `slot` given together with `index` are rejected.
* **Setup checks:**
  * Same-kind shares pass and mixed-kind shares are a `setup_share_conflict`.
  * A share across estimated and fixed rows is still reported as before ("differ in
    estimate").
  * Format 1 is rejected with the rebuild message.
  * Logit bounds outside [0, 1] are an error.
  * Infinite bounds stay infinite, and the default bound snaps within 1e-12.
* **Legacy import:** sentinel clamping, the off-centre prior message and a non-uniform
  `len_mid` refusal are covered by tests that fail when their code is removed (spot
  checked).
* **Full suite:** 0 failures. There were 11 skips, all from environment variables or
  pre-existing.
* **Article:** `vignettes/io-yft-new-interface.qmd` ran to completion with
  `knitr::purl()` + Rscript (not rendered to HTML).
  * The printed `peak2` of fishing_other_4, 64.98 cm, matches
    `peak + bw + plateau_fraction (0.99 xmax - peak - bw)`.
  * The "114 cm" (2 grid SDs) is correct.
* **NEWS:** not checked. The entry lives in the PR draft, which this review was told not
  to read.

## Fix check (fork `tmp-337-round2-fixes` at f7cfc52, one commit on 3dfb580)

**Verdict: ready.** One optional nit remains (FC1).

f7cfc52 already contains dev 361e3e9 (`git merge-base --is-ancestor` holds), so the
"merge with dev" is the branch itself; there was nothing to merge.

### Full suite with the extended tier

`devtools::test()` with `NOT_CRAN=true OPAL_EXTENDED_TESTS=true` on f7cfc52:

* **Result:** 0 failures, 0 errors, 5 skips. The skips are the benchmark, the
  fresh-process load, wcpo_bet without `len_lower`, and the two opaka self-tests; none is
  extended.
* **Extended tests that ran:** all of them, including:
  * io-yft-matches-0.2.0 (replication and fresh refit);
  * io-yft-new-interface part1 and refined (fresh fits);
  * the opal_baseline refit;
  * io-yft-multistart, on the stored `io_yft_age_sf_fit.rds`;
  * the moved test "natural-unit objective identity on io_yft and opal_baseline
    (extended)", which passed in 77.6 s.
* **Total:** 2252 s.

### Each finding

| Finding | Fix | Check |
|---|---|---|
| S1 | opakapaka stays in the default tier (0.76 s); io_yft and opal_baseline are extended; the setup is built once | Verified. `test-opal-setup.R` local total 228 s with the extended test included. |
| S2 | four new tests | All four old mutants now fail: dnwidth SD (2 failures), estimates length bins (1), `peak2` edge (2 failures + 1 error), "still rising" (1). |
| S3 | one `setup_selectivity_no_grid` per quantity on both paths (shared `.opal_sel_no_grid_text()`) | Verified. Reverting to one problem per version gives 2 failures. |
| N1 | `setup_transform` names the slot and version | Verified. A mutant of the text gives 1 failure. |
| N2 | `summary()` shows no selectivity block for format < 2 | Verified. Deleting the guard gives 1 failure. |
| N3 | "+- 2 (logit)" | Correct. The text is not pinned by a test (mutant survives); a pure wording change, acceptable. |
| N4 | precision documented in CONFIG-SPEC 5.12a | The numbers match my measurements (2e-14 at 5, 3e-13 at 8, 1e-12 at 10, 2e-10 at 15). |
| N5 | `opal_estimates()` compares `data$age_a` with the configuration's ages in engine steps; the message notes that `dt` cannot be checked | Logic correct: both sides are engine steps (`ctx$min_age` = `min_age / dt`, `data$age_a` = `seq(min_age, ...)`). **Untested:** replacing the `age_a` comparison with `FALSE` passes the opal-setup and selectivity-units tests (see FC1). |
| N6 | slots that are not estimated take the configuration's `init`; the L95 guards need only the width estimated | Verified directly (below). The mutants (line deleted, old condition restored) pass the test files, so N6 is untested too. |

**N6 direct check.** On the opakapaka quickstart configuration:

* Setup: `l50` of fleet_1 is fixed at `xmax - 1` (86.5 cm), and only `l95_minus_l50` is
  estimated (10 cm). `opal_par_index` is mocked as in the existing test.
* With the fix, `.opal_estimates_table()` reports "L95 of 96.5 cm lies above the largest
  grid value, 87.5 cm".
* With `v[fixed] <- ...` deleted, it errors with "subscript out of bounds". So a test
  along these lines would pin the fix.

**Other spec text checked:** the no_grid spec row now matches the code on both paths.

### FC1 (nit, optional)

Add one test each for N5 and N6:

* **N5:** an age-based fit (e.g. `io_yft_age_sf_fit.rds` with its configuration) whose
  `data$age_a` is shifted by one, expecting `estimates_config`.
* **N6:** the mocked case above, expecting `setup_selectivity_implausible_width`.

Neither blocks merging.

## Gemini fix check (fork `tmp-337-gemini-fixes` at fb019e0, three commits on 54a3d39)

**Verdict: ready after one test (FG1).** No code change is needed.

* Every triaged item is fixed as triaged.
* Every reproduction I ran behaves as intended on the merge.
* The full suite, the extended tier and R CMD check are clean.
* The remaining gap: the wiring of B2, a former blocking finding, into
  `.opal_estimates_table()` has no test, so reverting it passes the suite.

Sources: the triage `gemini-review.md` on the orchestrator branch, and the worker notes
at d04b87e.

**Merge used:** fb019e0 merged with dev 8ee5dd9, which includes #342. The merge is clean
(local merge commit 11dbe01, never pushed). All runs below are on that merge unless they
name another build.

### Runs

* **Full suite with the extended tier** (`NOT_CRAN=true OPAL_EXTENDED_TESTS=true`):
  * 0 failures, 0 errors.
  * 5 skips: the benchmark, the fresh-process load, wcpo_bet without `len_lower`, and
    the two opaka self-tests. None is extended.
  * The extended tests that ran include the moved io_yft `init_from()` objective test
    (S3), the io_yft/opal_baseline natural-unit identity and io-yft-multistart on
    `io_yft_age_sf_fit.rds`.
* **R CMD check**, with CI's arguments (`--no-build-vignettes`, `--no-manual`,
  `--ignore-vignettes`):
  * 0 errors, 0 warnings, tests OK.
  * 2 NOTEs, neither from this PR:
    * `head`/`tail` without `importFrom(utils)` in `R/composition-schemes.R`, which is
      the same on dev;
    * a hidden `.git` file, an artefact of building from a git worktree.
  * The quarto R package is not installed here, which is why vignettes were not built.
* **`opal_setup()` time and memory** against dev 8ee5dd9, with `bench::mark` at 15
  iterations, run alternately dev, PR, dev, PR. Medians (ms) and mem_alloc:

  | Case | dev runs | PR runs | Memory, dev -> PR |
  |---|---|---|---|
  | opakapaka, legacy record | 189.8 and 189.1 | 195.0 and 174.8 | 17.80 -> 18.26 MB |
  | opakapaka, from the tables | 187.1 and 205.4 | 209.1 and 189.8 | 16.62 -> 16.78 MB |
  | io_yft `opal_config()`, natural units | 5429 and 5482 | 5476 and 5548 | 1568.9 -> 1569.8 MB |

  Time is unchanged within the run-to-run noise, which is about ±10% here. The new
  finite-value check adds 0.16-0.9 MB per setup (0.06% for io_yft, 2.6% for the
  opakapaka record).

### Each item

| Item | Check | Result |
|---|---|---|
| B1 | Mutants: the fit's ages taken from `cfg` (2 failures); the n_age/min_age guard removed (1 error); the old `data$age_a` comparison restored (1 failure). The test runs `opal_estimates()` on `io_yft_age_sf_fit` and its own `opal_from_legacy()` configuration, which is the case Gemini reported falsely rejected. | fixed and pinned |
| B2 | See the B2 notes below. | fixed; the call site is unpinned (**FG1**) |
| B3 | See the B3 notes below. | fixed; one regression (**FG2**) |
| S1 | See the S1 notes below. | fixed; two parts unpinned (FG3) |
| S2 | See the S2 notes below. | fixed; one part unpinned (FG3) |
| S3 | The io_yft `init_from()` half is extended and ran in the extended tier. | fixed |
| S4 | `config_format` 2 in `R/opal-config.R`, `man/opal_config.Rd` and CONFIG-SPEC 5.2. "Fit outputs" now says what waits for the #342 follow-up. The `estimates_argument` row is present. The `config_default_priors` row does not match the message (FG4). | fixed, one wording nit |
| N1, N2 | The tests fail when their checks are removed (from reading the tests: each test targets the moved check and the new branch). | fixed |
| N3 | The test moves `min_age` by 0.5 yr and the derived `l50` moves by 0.5 yr. | fixed |
| N4 | "still rising" (the mutant to "flat" gives 2 failures), A95 on age, and singular "1 selectivity slot ... lies" are all present. One grammar slip remains in the singular case (FG5). | fixed |
| DQ1 | Group != "all" rows are skipped by the value check, by `.opal_setup_check_selectivity()` and by `summary()`. The test checks with a negative "offset" width. | fixed |

**B2 notes.** Mutants:
* "rising" -> "flat" gives 2 failures.
* Passing the de-duplicated table to the guard (B2a) passes the tests.
* Dropping the fit's `par_sel` at the call site (B2b) passes the tests.

Why: the B2 test calls `.opal_estimates_width_guard()` directly, with the version cells
and `par_sel` built by hand, so the call inside `.opal_estimates_table()` is never
exercised.

End to end, with `opal_par_index` mocked so that one estimated element is shared by
fleet_1 and fleet_2 `l95_minus_l50` = 240 cm on the opakapaka quickstart fit:
* **fb019e0:** 1 row and 2 messages, one per version. L95 uses the fit's own `l50`
  (277.29 cm for fleet_1).
* **Before the fix (f7cfc52):** 1 message, with L95 from the configuration's `init`
  (276.08 cm).

**B3 notes.** On a minimal configuration, with `.opal_setup_check_selectivity()` called
directly:

| Case | Age grid of n_age 31 at dt 0.25 (s 2.27 yr) | Age grid of n_age 4 at dt 0.25 (s 0.32 yr) |
|---|---|---|
| Location 1e308, fixed | finite, so correctly no error | `setup_parameter_value` |
| Location 1e308, estimated, upper Inf | finite, so correctly no error | `setup_parameter_value` |
| Location prior centre 1e308 | finite, no error | `setup_prior` |
| Location prior SD 1e308 | finite, no error | `setup_prior` |
| Width 5e-324 (lower 0) | `setup_parameter_value` | `5e-324 / 0.32` is finite, so correctly no error |
| Lognormal centre 5e-324 | `setup_prior` | finite, no error |
| dnwidth prior SD 1e308 | `setup_prior` | `setup_prior` |
| dnwidth prior SD 1e307 | finite, correctly no error | finite, correctly no error |

The worker's dropped case (a location on a grid with s < 1) is caught. Note that the age
grid at dt 0.25 has s < 1 only for a few age classes. Mutants that remove the
init check or the prior check give 2 failures and 1 error each.

**S1 notes.** On the opakapaka quickstart fit:
* `sdreport = NULL` gives 5 rows with finite SEs, in 1.8 s.
* `sdreport = FALSE` gives NA SEs, in 0.06 s.
* `sdreport = "x"` and `cfg = list()` give `opal_estimates_argument`.
* Another configuration gives `opal_estimates_config` in 6 ms, before `sdreport()` runs.
* No warnings leak.

Mutants:
* Removing the argument check gives 1 error.
* Removing the early `.opal_estimates_check()` call passes (S1a): the table checks
  again, so only the ordering is lost, which no test measures.
* Removing the `suppressWarnings()` around the table passes (S1c).

**S2 notes.** Mutants:
* Dropping `lambdas$prior` gives 1 failure.
* Dropping `prior_mapped_only` gives 1 failure.
* Not clamping the prior centre passes (S2c).

Checked directly: with the prior centred on the sentinel (`par1[3, 5] = -999`, slot -999),
the message claims no change and the measured change is 0. With S2c the message would
claim about 1.1e4.

### Findings

* **FG1 (should-fix; test only).** Pin B2's call site.
  * The end-to-end case above fits in a few lines: the quickstart fit, a mocked
    `opal_par_index` returning `par_sel[1, 2]` and `par_sel[2, 2]` for one element, and
    one width beyond the span. Expect two messages, one per version, and fleet_1's L95
    computed from the fit's `l50`.
  * It fails on the B2a and B2b mutants and runs in well under a second (no fit).
* **FG2 (nit; a regression introduced by B3).** NA bounds on selectivity rows.
  * Where: `.opal_setup_check_selectivity()` runs `.opal_sel_rows_to_engine()` on every
    row before the other value checks' problems stop setup. An NA `lower` or `upper` on
    selectivity rows then raises "NAs are not allowed in subscripted assignments" inside
    the check.
  * What `opal_setup()` reports: still the classed error with the NA-bound problems, plus
    "A later check of this phase could not run (NAs are not allowed in subscripted
    assignments)". The rest of the values phase is skipped: growth values, shares and
    priors.
  * On dev 8ee5dd9, the same input gives only the NA-bound problems.
  * Verified on the io_yft configuration, with NA in `lower` and in `upper` of two rows.
  * Fix: convert only rows with non-NA bounds (`ok & !is.na(rows$lower) &
    !is.na(rows$upper)`), or keep `has_grid` rows only for the conversion.
* **FG3 (nit).** Three surviving mutants for behaviour that is correct now: S1a (the
  check runs before `sdreport()`), S1c (no NaN warning leaks) and S2c (the clamped prior
  centre).
  * A `expect_no_warning(opal_estimates(...))` covers S1c.
  * Mocking `RTMB::sdreport` to fail when called covers S1a.
  * The centred-sentinel case above, expecting no "objective changes" clause, covers S2c.
* **FG4 (nit).** The `config_default_priors` spec row does not match the message.
  * The spec row puts "For selectivity: ... on the logit scale (probabilities)." after
    "Change them with priors()".
  * The message lists "selectivity normal SD 2 grid SDs (locations), ..., logitnormal SD
    2 on the logit (probabilities)" inside the parameter list, before "Change them with
    priors()".
* **FG5 (nit).** In the singular form, the `config_selectivity_clamped` message reads
  "1 selectivity slot of 'fleet_3' lies beyond the range their natural unit can express";
  it should say "its natural unit". This applies to the `opal_from_legacy()` and
  `init_from()` messages and to the spec row.

Gemini's DQ2 and DQ3 are routed to later stages and were not checked here.

## Final check (fork `tmp-337-rebased2` at 8503613: 11 commits on dev 8ee5dd9)

**Verdict: ready.**

### The rebase

* The tree of b514f2b (the rebased branch before the FG commit) is identical to my local
  merge of fb019e0 with dev 8ee5dd9 (11dbe01): `git diff --stat` is empty. The rebase
  lost nothing.
* dev 8ee5dd9 is an ancestor of 8503613.
* The FG commit has the same changes on both branches: its `+`/`-` lines on
  `tmp-337-final` (f5b5f94) match those of b514f2b..8503613.

### Full suite with the extended tier on 8503613

`NOT_CRAN=true OPAL_EXTENDED_TESTS=true`:
* 0 failures, 0 errors, 1214 tests, 2537 s.
* 5 skips: the benchmark, the fresh-process load, wcpo_bet without `len_lower`, and the
  two opaka self-tests. None is extended.

### Each finding

| Finding | Check | Result |
|---|---|---|
| FG1 | Mutants: passing the de-duplicated table to the guard gives 3 failures; dropping the fit's `par_sel` at the call site gives 1 failure. | fixed and pinned |
| FG2 | On the io_yft configuration, with NA in `lower` (or `upper`) of two selectivity rows, `opal_setup()` now reports exactly the two NA-bound problems, as dev does, without "a later check could not run". With an invalid catchability prior added, its `setup_prior` is reported in the same call, so the later checks of the phase run. Mutant (the guard removed): 2 failures. | fixed and pinned |
| FG3 | S1a: mutant (early check removed) gives 1 error, through a mocked `RTMB::sdreport` that fails if called. S2c: mutant (centre not clamped) gives 1 failure. S1c: see the note below. | fixed |
| FG4 | The `config_default_priors` row now quotes the message and gives the selectivity entry separately. | fixed |
| FG5 | On 8503613 the message reads "1 selectivity slot of 'fleet_3' lies beyond the range its natural unit can express and was set to its limit". The spec rows give both forms. | fixed |

**S1c note.** The mutant that removes the `suppressWarnings()` around the table still
passes, but this is harmless:
* The opakapaka fit's SEs are finite, so the table emits no warning. I checked that the
  mutant gives 0 warnings on that fit.
* The NaN warning Gemini saw came from `summary(sdreport)`, which keeps its own
  `suppressWarnings()`.
* So the new `expect_no_warning()` cannot distinguish the outer wrapper. Nothing needs
  changing.
