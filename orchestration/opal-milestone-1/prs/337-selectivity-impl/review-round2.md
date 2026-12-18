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
