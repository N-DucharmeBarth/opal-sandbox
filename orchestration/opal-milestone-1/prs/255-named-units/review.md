# #255 named units: pre-PR review

* Branch `255-named-units` @ `810adad` (fork), base `upstream/dev` @ `6e4be08`
* Reviewer: session_01DnfY2JntPpPg5cQCicQgXD (report only; nothing pushed to the fork)
* R 4.6.2, opal dependencies from `renv.lock` (`shared/setup/install-r-opal.sh`)

**Counts:** 0 blocking, 1 should-fix, 5 nits, 4 design questions.

The user decisions listed in the review brief (strict names, the model unit
defaults, required catch units, `bin_units` stored only when given, indices
not converted, conversion deferred to #239/#243) are intended behaviour and
are not reported.

## Blocking

None.

## Should-fix

### S1. #256's composition plot pools bins in different `bin_units` onto one axis (downstream; verified)

`R/plot-opal-data.R:285-318` (branch `256-plot-opal-data`, with this branch
merged in locally), and `:198` (`.opal_plot_samples()` mean size).

* Scenario: one fleet has a length sample in `"mm"` (bins 200-400) and
  another in `"cm"` (bins 20-40). `plot(dat, type = "compositions")` pools
  both samples into one panel on one x axis that runs from 20 to 400. The
  axis has no units (`x = NULL`), and the plot shows two disjoint
  distributions 10x apart. The mean size used by the plot helpers mixes the
  scales in the same way. Verified on the local merge (`ggplot_build()`:
  xmin range 20-300, xmax range 30-400).
* Not a defect of #255's own code. The planned post-#256 commit only
  converts catch mass units. Composition bins are the same problem and
  should go in the same commit.
* Fix (in that follow-up commit): when the `bin_units` column is present,
  convert each sample's edges to one display unit per type before pooling,
  using `opal_units()` factors: cm for length; for weight, kg, or the
  sample's unit when all samples agree. NA stays as the model's units and
  is not pooled with named units. Alternatively, split the panels by unit.
  Label the axis with the unit, and add a test with mm next to cm.

## Nits

### N1. Roxygen says "the configuration" converts, but the spec says setup does

`R/opal-data.R:124`: "converting them to the model's units is the job of
the configuration". Spec §3 and §5.12 say `opal_setup()` converts (#243)
and the configuration only declares the model's units (#239). Suggest:
"setup converts them to the model's units declared in the configuration".
In the same paragraph (`:122`), "and are never converted; so do bin edges
without `bin_units`" reads awkwardly. Suggest: "Bin edges without
`bin_units` are likewise in the model's units".

### N2. `opal_units()` argument error has no condition id (verified)

`R/opal-units.R:64` uses a plain `stop()`, so `opal_units("volume")`,
`opal_units(NA)` and `opal_units(factor("mass"))` give a `simpleError`
with no `opal_condition` class or id. Every `opal_data()` condition carries
one. Either use `.opal_abort()` with an id and list it in §9.1 (or a
general section), or note in the spec that argument errors of helper
accessors have no id. `opal_units(character(0))` silently returns zero
rows; an error would be more helpful.

### N3. An NA index unit next to a named unit gives a confusing message (verified; pre-existing semantics)

`R/opal-data.R:675` turns NA index units into `"numbers"` before the
one-unit-per-series check. A series with units `c("t", NA)` is therefore
`data_index_units_mixed`: "Index 'i' has rows in both t and numbers". The
user never wrote "numbers". Catch behaves differently: NA rows take the
fleet's unit (§3.2). With named units this is more likely to happen than
with #238's two keywords. Suggestion: fill NA rows from the series' given
unit and default to `"numbers"` only for an all-NA series, as catch does.
If it is kept, say in §3.3 that NA rows become `"numbers"`.

### N4. `summary.opal_data()` does not show bin units

`R/opal-data.R:884` and nearby: the per-fleet summary counts length and
weight samples but not their `bin_units`. A summary is where a user would
check that a fleet's samples are in mm rather than cm. This is optional
and could also go in #256's follow-up.

### N5. The `rows 1` wording in `data_units_dimension`

"`fleets` rows 1 have units 'mm'". This follows the house `{rows}`
convention of §9.1 ("rows 2"), so it is consistent, but it reads oddly for
the `fleets` table, where one row is the common case. Leave it unless
`.opal_rows()` changes for every message.

## Design questions (never blocking)

### D1. DESIGN.md §9 says lengths are in cm

`dev/DESIGN.md:726` (decision table): "Configuration tables use
fishery-term units (annual rates, ages and lengths in years and cm)". Spec
§5.2 now makes `length_units` a setting (default `"cm"`), and #240's
parameter rows are in `length_units`. Either DESIGN.md should read
"lengths in `length_units`, cm by default" (end-of-wave DESIGN update), or
`length_units` should be fixed at cm for stage 1a. The orchestrator should
put this to the user.

### D2. Exactness of the §5.12 conversion

`dev/CONFIG-SPEC.md:620-626`: the factors are products and quotients of
`opal_units()` factors, for example mm to cm = 0.1. In floating point,
`300 * 0.1` is `30.000000000000004`, whereas `300 / 10` is exactly 30.
Converted bin edges then miss the model grid by an ulp. `length_edge_tol`
(1e-8 x width) absorbs this, but the conversion is not bit-exact to what a
user would type. #243 could compute `value * factor(unit) / factor(model)`
in that order (300 x 0.1 / 1 has the same issue), or use rational pairs
(numerator and denominator) for exact metric factors. Worth one sentence in
§5.12 so #243 chooses deliberately.

### D3. Future count observations are individuals, not `count_units`

§5.2 makes `count_units` ("1000s") the unit of numbers at age, and §5.12
converts count catch to it. Tag releases and recaptures and close-kin pairs
(DESIGN §7, "Data types to leave room for") are counts of individuals and
must not be scaled by `count_units` in a likelihood. When those tables
arrive (with a contract bump), §5.12 should say that they are always `"n"`.
It would be cheap to note this now, alongside the CAAL length bins, which
would reuse `bin_units` (length) unchanged.

### D4. Units per area and partition

Units are per fleet. The reserved `fleets$area` means a spatial model's
fleets each carry their own units, which fits DESIGN §7 (any number of
areas). The model's units are global (one `count_units` for every
partition). That is the right choice, but §5.2 could say so explicitly,
so that #239 does not add per-partition units.

## What was checked and found clean

* **Diff read in full**: `R/opal-units.R`, `R/opal-data.R`, both test
  files, `dev/CONFIG-SPEC.md`, the Rd files, `NAMESPACE` and
  `_pkgdown.yml`.
* **Unit factors**: lb = 0.45359237 (exact international pound), in =
  2.54, mm = 0.1, t = 1000, 1000s = 1000. Bases are kg, n and cm. The spec
  §3 table matches the code.
* **Edge cases** (all run, scratch script):
  * Factor `units` and `bin_units`, and data.table input, are coerced and
    accepted.
  * `"KG"`, `""` and `"tonnes"` give `data_units`; `""` as a bin unit gives
    the bin-unit text.
  * A logical all-NA `bin_units` column is stored as character, and the
    object re-validates `identical()`.
  * A zero-row composition table keeps the column and re-validates
    `identical()`.
  * Mixed length and weight samples with mm, kg and NA validate and
    re-validate `identical()`.
  * An empty sample with units is dropped, and the column is kept.
  * Rows that differ only in `bin_units` give `data_duplicate`, before
    the mixed check.
  * Annual and monthly rows with different bin units give
    `data_time_overlap`.
  * Sexes with different bin units validate (separate samples).
  * Catch `c("t", NA)` per fleet fills both tables.
  * Fleet `"weight"` with catch `"t"` gives `data_units_mixed`.
  * An all-zero catch with no units gives `data_units_missing`.
  * A survey with `"cm"` gives `data_units_dimension`.
  * An index in `"n"` on a fleet with catch in `"t"` validates.
  * Seasonal compositions with `bin_units` validate.
  * `print()` and `summary()` work with the column present.
* **Message catalogue** (scripted): the 36 ids raised in `R/` and the 36
  ids in spec §9.1 are the same set. Every code text literal matches its
  §9.1 text, including the alternative texts of `data_units`,
  `data_units_dimension`, `data_units_mixed` and `data_comp_bins`. No §9.1
  id is left that the code does not raise, and `data_default_units`
  remains only in the §9.1 preamble as history.
* **Every id has a test**: all 36 ids appear in the tests.
* **Tests at 810adad**: `test-opal-units.R` (10 tests, 72 expectations)
  and `test-opal-data.R` (59 tests, 227 expectations) pass, with 0 skips.
  The worker's full-suite and `R CMD check` runs were not repeated.
* **Mutation sample**: 13 mutations, all killed:
  * lb factor and in factor;
  * keyword-as-bin-unit check removed;
  * bin mixed check removed, or made NA-blind;
  * bin dimension check removed;
  * length accepted for catch units;
  * unknown-unit check removed;
  * optional column always kept;
  * missing units defaulted to `"weight"`;
  * "both" dropped from the units list;
  * the index/catch word in the message;
  * `.opal_data_check_bin_units()` call removed.
* **#238 identity**:
  * `opal_baseline`, `wcpo_bet` (with lf and wf) and `io_yft` built through
    `legacy_observation_tables()` with base `6e4be08` and with `810adad`
    are `identical()`, and so are their re-validations.
  * A synthetic object with weight and numbers catch, a cv weight index, a
    sexed weight composition and an empty sample is also `identical()`.
* **Changed #238 tests**: only `"kg"` -> `"kilo"` (two places) and the
  `data_default_units` test rewritten as `data_units_missing`. No other
  #238 assertion was loosened or removed.
* **Callers**:
  * The removed internal `.opal_units` has no other users.
  * `helper-opal-data.R` gives units for every fleet.
  * No other R code, vignette or `data-raw/` script calls `opal_data()`.
  * No sandbox case study calls `opal_data()`.
* **#256 merged locally** into 810adad:
  * One trivial `_pkgdown.yml` conflict: both `opal_units` and
    `plot.opal_data` go in "Observation data", so whichever PR merges
    second needs a one-line rebase.
  * `test-plot-opal-data.R` (15 tests), `test-opal-units.R` and
    `test-opal-data.R` pass on the merge.
  * The catch plot puts t and kg fleets in separate panels ("Catch (kg)",
    "Catch (t)"), as the planned follow-up expects.
  * The availability and index plots work with `bin_units` present.
* **Roxygen**: `roxygen2::roxygenise()` at 810adad leaves the tree
  unchanged.
* **Examples and pkgdown**: the examples of `opal_units` and `opal_data`
  run. Every non-internal Rd topic is in the `_pkgdown.yml` reference
  index, `opal_units` included. `check_pkgdown()` itself needs the
  `quarto` R package and was not rerun; the worker ran it.
* **Spec coherence**:
  * §3 and §3.1-3.4 match the code: NA units for fleets without catch;
    the required catch units; `bin_units` optional and NA as the model's
    units; the closed sex set.
  * §5.2 defaults give t as the biomass unit, so catch in `"t"` is not
    converted, as the user confirmed. The §5.12 factors are dimensionally
    right (kg catch -> 1/1000; n -> 1000s, 1/1000; mm -> cm, 0.1).
  * §6.1 `...` and `opal_units()` match the signatures.
  * §8.2's "positive entries" matches 0.2.0 and the bundled -1 code.
  * §9.4 `setup_units_converted` is reserved, kind M.
  * §11 rows for #255, #239 and #243 are consistent with the issue's
    scope.
* **Leaks**: the new tests set no options, environment variables, RNG
  state, files or working directory.
