# #337 follow-up: round-2 review (Opus stand-in for the Gemini round)

Branch `337-followup` (fork) at `dc6f960d`, base upstream `dev` `b69f483b`.
Scope: `git diff b69f483b...dc6f960d` and its callers, and the reordered
articles. R 4.6.2 from the sandbox's prebuilt `/opt/renv46`, opal loaded with
`pkgload::load_all()` from the checkout, `NOT_CRAN=true`,
`OPAL_SOURCE_ROOT` set. Every finding was reproduced (verified) unless it
says otherwise. Not re-reported: F1 and F2 of the fix check.

Counts: blocking 1, should-fix 0, nit 4 (N0-N3), design questions 0 new
(D1 and D2 repeat the first review's N6 and N1; kept for the record). See
"New or repeat" at the end.

## Blocking

### B1. The extended overlay test now fails: chunk `r-plot` no longer defines `c2`, `models`, `labels`, `colours`

`tests/testthat/test-io-yft-new-interface-refined.R:48` runs the article's
chunk `r-plot` to build C2 and the three-model list. The reorder in
`vignettes/io-yft-new-interface.qmd:465-479` moved that set-up into the new
first chunk `r-cpue`; `r-plot` is now the single line
`plot_biomass_spawning(models, labels = labels, colours = colours)`. The test
is extended tier (`skip_unless_extended()`), so neither the default suite nor
PR CI sees it.

```r
# chunk code as the test reads it
env <- new.env(parent = globalenv())
io_yft_chunk_code("r-plot")
#> [1] "plot_biomass_spawning(models, labels = labels, colours = colours)"
tryCatch(io_yft_eval_chunks("r-plot", env), error = function(e) conditionMessage(e))
#> [1] "object 'models' not found"
```

The test file itself, `OPAL_EXTENDED_TESTS=true`, via `testthat::test_file()`:

```
── 1. Error ('test-io-yft-new-interface-refined.R:48:3'): the article's overlays
Error in `eval(parse(text = io_yft_chunk_code(label)), env)`: object 'models' not found
 8.       └─opal::plot_biomass_spawning(models, labels = labels, colours = colours)
```

(the two other tests in the file pass.) Fix: evaluate `"r-cpue"` (which now
holds C2's set-up) instead of `"r-plot"` at line 48, and update the comment
"C2 through opal_from_legacy(), then the three plots". Then run the file with
`OPAL_EXTENDED_TESTS=true` (about 2.5 min). The article renders, since the
chunks run in order; only the test is affected.

## Should-fix

None.

## Nits

### N0. `io-yft-ss3-comparison.qmd`: stock-status numbers still come before "Stock status", and the new lead sentence says otherwise

(Was S1 in my draft; downgraded after reading the first review, whose S1
moved "Fits to the data" up and judged the lead sentence still reads. The
fits now lead, which was the ask; what remains is wording and an optional
move.)

The new order is Fit → Fits to the data → How we got here → Multiple minima →
Stock status → Summary. Before "Stock status" the reader already gets:

* the bridge table (`bridge` chunk, line 612): "B0 / SS3 B0" and "Terminal
  SSB / B0" for every bridge fit, SS3 and the truth, and the bullets after it
  ("Held at SS3's selectivity, opal reproduces SS3's stock size", "move opal's
  depletion from ... to ...");
* `minima-table` (680) and the AGE-SF-NP and `arm-table` tables (853, 877):
  B0 and terminal depletion by minimum;
* `minima-trajectories` (781): "Spawning biomass (top) and static depletion
  SSB / B0 (bottom) at AGE-SF's two minima, against SS3 and the simulated
  truth" — the article's first SSB and depletion figure, before the main one
  (`trajectories`, 899).

Then the new "Stock status" opening (line 894) reads "The fits to the data
above are the diagnostics of the model; the stock status it gives, and how it
compares with SS3 and the simulated truth, follows", which is not true by
then. Located with:

```
$ grep -n "^# \|label: bridge\|label: minima-trajectories\|label: trajectories" vignettes/io-yft-ss3-comparison.qmd
437:# Fit
477:# Fits to the data
604:# How we got here
612:#| label: bridge
655:# Multiple minima {#sec-minima}
781:#| label: minima-trajectories
892:# Stock status
899:#| label: trajectories
951:# Summary
```

The other text checks out: no moved chunk uses a variable defined later
(`sf_pred` and `ss3_like` are defined at 418-419, the rest in `setup`), and no
later chunk reads a name the moved section now overwrites (`width` at 774 is
an argument).

Suggested fix: the user's choice; either
(a) move "Stock status" to straight after "Fits to the data" (Fit → Fits to the
data → Stock status → How we got here → Multiple minima → Summary), so the
bridge and the minima read as sensitivity of a status already shown, and drop
or reword the new opening sentence; or
(b) keep the order and reword the opening to say that the bridge and the
minima have already shown B0 and depletion by fit, and that this section
compares the stored fit's trajectory with SS3's and the truth's.
(a) puts the bridge's and the minima's diagnostics after status, (b) keeps
stock-status numbers before the status section; the brief's "data, fits and
diagnostics before stock status" does not settle which.

### N1. Forward reference to `@sec-minima` in the Fit section

`io-yft-ss3-comparison.qmd:444`: "(see the section on multiple minima,
@sec-minima)" points two sections ahead; it was there before this PR, but the
brief asks for no forward references. Either "(described in the section on
multiple minima below)" or move the sentence to the minima section. Verified by
reading (line shown by `grep -n "@sec-" vignettes/io-yft-ss3-comparison.qmd`:
444, 978).

### N2. `io-yft-new-interface.qmd`: the C2 comparison table (B0, depletion) precedes the fits to the data

In "Setup, fit and comparison with C2", `r-compare` (line 447,
`cache$refined$comparison`: likelihood terms, `B0` and depletion) still comes
before the new CPUE-first overlays (`r-cpue`, 465). The prose leading into the
plots now says "the fits to the data come first". Minor: moving `r-compare`
after `r-recruitment`, or noting that the table's B0 and depletion are read
against the plots, would make the section consistently diagnostics-forward.
Verified by reading.

### N3. Three cheap new tests skip in a plain local run

The seven new tests in `test-selectivity-units.R` (from line 472) call
`skip_on_cran()`. A plain `testthat::test_file()` without `NOT_CRAN`:

```
NOT_CRAN= Rscript ... test_file("tests/testthat/test-selectivity-units.R")
#> tests 23-29: skipped = TRUE; the last new test ("the recorded selectivity
#>   versions equal the adapter's") runs (2 expectations)
```

Fine for the fit-based ones (repository convention). "a fit without the record
gives engine names, not an error" and the old-object half of "summary() names
parameters at bounds" only read the bundled fit; they could drop the skip so
the engine-label fallback runs everywhere. Optional.

## Design questions (never blocking)

### D1 (repeat of first review N6). `opal_compare()` labels every fit with the reference's record

Documented in the new `@details`, but worth a decision: with fits whose
selectivity versions differ (renamed, or a different form on the same estimated
cells), the label is the reference's, not the fit's.

```r
# b: the same model with fleet_3's selectivity version renamed "fleet_3_alt",
# par_sel[3] shifted by 1 from a's optimum
as.data.frame(opal_compare(a = fit_a, b = fit_b, parameters = TRUE))[, c("fit", "largest_diff", "largest_diff_label")]
#>   fit largest_diff largest_diff_label
#> 1   a         <NA>               <NA>
#> 2   b   par_sel[3]       fleet_3:peak
.opal_sel_labels(fit_b)[["par_sel[3]"]]
#> [1] "fleet_3_alt:peak"
```

Labelling each row from its own fit's record (`.opal_sel_labels(fits[[i]])`)
costs one `opal_par_index()` per fit and would also cover a reference without a
record. Either is defensible; the layout check already guarantees the same
cells.

### D2 (repeat of first review N1). `.opal_sel_active_versions()` reads the version map more loosely than the adapter

It takes every selectivity row of a fleet, step-0 and month rows included;
`.opal_version_lookup()` drops those. A fleet with a step-0 selectivity row of
another version (or a fill row overridden in every step) gets `NULL` for the
whole record: engine labels for all fleets, silently. Not a wrong label (the
code comment says so), so not a bug; whether stage 5 should record per-fleet
`NA` rather than dropping the whole vector is a forward-compatibility question
for CONFIG-SPEC 5.12a. Plausible (not built: no verb writes such a map today).

## Checked and found clean

Every snippet was run against `dc6f960d`. "record = cfg" means
`opal_estimates(fit)` was identical (or `all.equal`) to `opal_estimates(fit, cfg)`.

* **Entry paths.** `opal_save()`/`opal_read()` round trip keeps the record
  and the same table. An object from `dev` (#342 record without
  `sel_versions`/`length_units`, simulated by removing them) gives engine
  labels without `cfg` and full labels with `cfg` (the versions check is
  skipped when there is no record). The bundled legacy fit gives engine labels.
  `opal_update(x, map = , bounds = NULL)` keeps the record, and labels follow
  the new map; `opal_update(x, data = )` drops the record
  (`opal-lifecycle.R:49`), so stale versions cannot label new data.
* **Shapes.** Mirror (`vary(cfg, "selectivity_length", "fleet_3",
  by_mirror("fleet_1"))`): record `c("fleet_1", "fleet_2", "fleet_1")` equals
  the adapter's; `par_sel[1]` covers `par_sel[1, 1]` and `par_sel[3, 1]` and is
  one row, `fleet_1:l50`; record = cfg. One fleet (an `opal_config()` of
  fleet_3 only): record = cfg, labels and `summary()` strings right. One
  estimated element (opt name `par_sel`, not `par_sel[1]`): estimates,
  `.opal_sel_labels()`, `.opal_sel_label_bounds()` and `opal_compare()` agree
  on the name `par_sel`. Age basis on one fleet (`form(..., "selectivity_age",
  "fleet_1", "logistic")` with length `"none"`): `sel_basis_f = c(2, 1, 1)`,
  units `yr` for fleet_1 and `cm` for fleet_3, record = cfg. `length_units =
  "mm"`: units `mm`, record = cfg. Sub-annual age grid: engine `min_age` is
  the configuration's `min_age / dt` (`opal-legacy.R:1131, 1439`), so
  `(min_age + 0:(n_age-1)) * dt` equals `.opal_sel_grid()`'s
  `(min_age / dt + 0:(n_age-1)) * dt` for any `min_age`, `dt`.
* **Other readers of `configuration$setup`.** Only `.opal_plot_meta()`
  (`plot-meta.R:110`) and the new code read it, by field name; nothing
  compares whole records, so the two new fields cannot change overlays.
* **Extreme values.** At the engine bounds (±7) through
  `opal_attach_fit()`: peak −129.2 / 224.2 cm, descending width 0.6348 /
  696.1 cm, end 0.000911 / 0.9991, each printed by `summary()` as
  `fleet_3:<slot> <value> [cm] (par_sel[k])`. (A peak of −129 cm at the lower
  bound is #337's natural-range matter, not this PR's.)
* **opal_compare schema.** `largest_diff_label` is present and `NA` for a
  reference without a record, and absent without `parameters = TRUE`, as
  documented.
* **Articles.** `quickstart.qmd` (diagnostics section before spawning
  biomass, no dangling text at the end) and the other user articles
  (`opakapaka-fit-review`, `phased-estimation`, `projections`,
  `assessment-tools`, `seasonal-cpue-impact`) put no stock status before
  their diagnostics. No moved chunk in either io-yft article depends on a later
  one (B1 is the test, not the render).

## New or repeat (after reading `review.md` on `claude/opal-milestone-1-337-followup-review`)

| Here | First review | Status |
| --- | --- | --- |
| B1 extended overlay test | S2's fix moved C2's set-up into `r-cpue`; the fix check ran plain `devtools::test()` (extended tests skipped) | **new** |
| N0 stock status before "Stock status" | S1 (fits before status), fixed; lead sentence judged fine | follow-on, wording only |
| N1 `@sec-minima` forward reference | noted as an existing link in S1 | repeat, low value |
| N2 `r-compare` before the overlays | not raised | new |
| N3 cheap tests skip without `NOT_CRAN` | not raised (suite run with `devtools::test()`) | new |
| D1 reference's labels for every fit | N6 (plausible there; reproduced here) | repeat |
| D2 loose version-map read | N1 | repeat |

## Fix check (2026-12-19): `tmp-337-followup-round2` at `76106542`

One commit on `dc6f960d` ("Round-2 review fixes for the #337 follow-up"):
`git diff --stat dc6f960d 76106542` touches the refined-model test,
`test-selectivity-units.R` and the two io-yft articles only (no `R/` change).

| Finding | Change | Check |
| --- | --- | --- |
| B1 | line 48 evaluates `"r-cpue"` (which builds `c2`, `models`, `labels`, `colours`); comment updated | `OPAL_EXTENDED_TESTS=true`, `testthat::test_file()` of `test-io-yft-new-interface-refined.R`: all three tests pass, no failure (was `object 'models' not found`). Default tier: in the full suite below, the extended test skips as before |
| other chunk readers | none changed | `grep -rn "io_yft_chunk_code\|io_yft_eval_chunks\|chunk_code\|read_chunk\|ref.label"`: only `helper-io-yft-new-interface.R` (`data`, `biology`, `config`, `switch-multinomial`, `r-biology` ... `r-bias`, `c2-*`) and `data-raw/generate-io-yft-new-interface-cache.R` (the same labels). None of them was renamed or moved, and each still exists in the articles. `r-cpue` is the only reader of a moved chunk |
| N0 | option (b): the "Stock status" lead now says the bridge and minima have already shown B0 and depletion by fit, and that this section gives the stored fit's trajectory against SS3 and the truth | true of the rendered article; the order is unchanged (Fit / Fits to the data / How we got here / Multiple minima / Stock status / Summary) |
| N1 | "(described in the section on multiple minima below)"; `@sec-minima` stays only in the Summary (backward) | read |
| N2 | `r-compare` and its sentence moved after `r-recruitment`; "its `B0` is the one in the table below" | rendered order: "the table below" < CPUE overlay < spawning biomass < recruitment < "The refined model has the 310" < "The two are close" (positions in the HTML: 100048, 100065, 102656, 103526, 104277, 105478) |
| N3 | `skip_on_cran()` removed from "a fit without the record gives engine names"; the old-object half of the summary test is its own test with no skip | read; both run in the suite |

**Articles rendered.** The fix head was installed into a separate library
(`R CMD INSTALL`) and both articles were rendered with `quarto render --to
html` and `R_LIBS` set to that library: exit 0 for each, no error text in the
HTML. Headings in the rendered order:
`io-yft-ss3-comparison`: The three models / Building AGE-SF / Fit / Fits to
the data (Index, Length compositions, Index size compositions, Selectivity) /
How we got here / Multiple minima / Stock status / Summary / Credit and
references. `io-yft-new-interface`: unchanged headings; within "Setup, fit
and comparison with C2" the plots come before the comparison table, as above.
Both read diagnostics-forward. The bridge and minima tables still precede
"Stock status", and the new lead says so (accepted as option (b)).

**Full suite.** `devtools::test()` with `NOT_CRAN=true` and
`OPAL_SOURCE_ROOT` set to the checkout: 1301 tests, 0 failed, 0 errors,
21 skipped. That is one more test than the first fix check's 1300, from
splitting the summary test (N3), and the same skip count.

**New nits (not blocking).**
* `vignettes/io-yft-new-interface.qmd:446` is 87 characters (the rewrapped
  paragraph was not reflowed). `io-yft-ss3-comparison.qmd:443` is 82.
* `test-io-yft-new-interface-refined.R:47`, the new comment, is 129
  characters. Lines 5, 36, 50 and 54 of that file are already over 100.

**Verdict: ready** at `76106542`.

## Fix check of the Gemini fixes (2026-12-22): `tmp-353-gemini-fixes` at `05256d34`

One commit on `76106542` ("Gemini review fixes for the #337 follow-up (B1,
S1-S4, N1-N3)"). It changes `R/opal-estimates.R`, `R/opal-legacy.R`,
`R/opal-object.R`, `R/opal-setup.R`, `R/plot-meta.R`, CONFIG-SPEC, one Rd
and two test files. Scope: that diff, its callers and the touched test files.
The Gemini findings and the triage are in `gemini-review.md` and
`gemini-triage.md`.

### Binding rule: no objective, gradient or estimate changes

`pkgload::load_all()` was run at `76106542` and at `05256d34` in separate
processes, on three models: the opakapaka quickstart (`opal_from_legacy()`),
the io-yft age model (`io_yft_age_sf_fit.rds` through `opal_from_legacy()`,
`dt = 0.25`) and the quickstart with `fleet_2` mirroring `fleet_1`. For each,
the engine `data`, `parameters`, `map`, `bounds`, the `identity` record, and
`fn`/`gr` at the start were `identical()` between the heads. So was the
recorded `sel_versions`. A quickstart fit (`newton_steps = 0L`) gives an
identical `opt$objective` and `opt$par`.

### Each fix reverted

Each fix was reverted alone in its own worktree, then
`test-selectivity-units.R` was run (`NOT_CRAN=true`):

| Fix | Reverted | Result |
| --- | --- | --- |
| head | — | 36 tests, 0 bad |
| B1 | the record checks (fleets, `dt`, length units) in `.opal_estimates_check()` | "checks dt, the length units and the fleets against the record (B1)" fails (4) |
| S1 | `.opal_sel_recorded_versions()` trusts the record always | "a record made stale by opal_update(map =) ... (S1)" fails (4) |
| S2 | fallback `version = version[k]`; no per-row slot guard | "a fallback row has no version ... (S2)" fails (2) |
| S3 | `R/plot-meta.R`, `R/opal-object.R` back to `76106542` (the old derivation) | "the recorded selectivity versions are the adapter's ... (S3)" fails (the `by_partitions()` case) |
| S4 | no `tryCatch()` around `.opal_adapter_context(cfg)` | the S4 test and the B1 test error (`opal_stage_versions` and so on, not `opal_estimates_config`) |

N2 (test only): `test-io-yft-new-interface-refined.R` with
`OPAL_EXTENDED_TESTS=true` passes (3 tests). Each chunk is now evaluated once,
through `io_yft_chunk_code()`, so a broken `r-plot` chunk now fails the test
(by reading). N3 (test only) is in the 36.

### The three questions

**1. Other ways a wrong `dt`, units or grid can reach an estimate.** None
found.
* The record path (`cfg = NULL`, `summary()`, `opal_compare()`) takes `dt`
  and `length_units` from the record that `opal_obj(opal_setup(cfg))`
  writes, and the grids from the engine's own `len_mid`, `min_age` and
  `n_age`.
* The engine data carry no `dt`: the adapter divides `min_age` by `dt`
  (`opal-legacy.R:1134`) and writes no other `dt`-scaled field. So the record
  is the only source of `dt`, and there is nothing to check it against.
* `opal_read()`: a save and read round trip at the head gives an identical
  table. An object saved at `76106542` and read at the head gives the same
  labels as one made at the head.
* `opal_from_legacy()`: the calendar `dt` the user gives defines the model,
  and the record carries that same value. Ages in years follow it; that is
  the model definition, not a mis-scaling.
* `opal_update(data = )`: any data change drops the whole record
  (`opal-lifecycle.R:49`), so the fit has engine labels and no stale grid.
* The plots read only the #342 calendar fields of the record. No plot uses
  `sel_versions` or a selectivity grid.
* `opal_estimates(fit, cfg)` now refuses a `cfg` whose `dt`, length units or
  fleet ids differ from the record (B1 test). A length-only model with
  another `dt` is refused too. That is harmless: such a `cfg` is not the
  fit's.

**2. After `opal_update()`, can a fleet still get another fleet's label?**
No path found.
* Labels come from `opal_par_index()`'s cell (engine fleet `f`) and
  `sel_version[f]`. Fleets with distinct versions always get their own.
* Fleets that share a version are trusted only while their `map$par_sel` rows
  have identical codes and their fixed `parameters$par_sel` values are equal.
  Otherwise the result is `NULL`, which means engine labels.
* Probed on the mirrored quickstart fit:
  * `opal_update(parameters = )` that moves one fixed slot of `fleet_2` only:
    `NULL`.
  * `opal_profile(fit, "par_sel", element = 1L)`, which fixes the shared
    element in both rows; `droplevels()` renumbers both rows alike: the record
    is kept (`c("fleet_1", "fleet_1", "fleet_3")`).
  * `opal_jitter()` returns start vectors, not objects, so there is nothing
    to label.
* A map that newly ties elements of fleets with different versions gives one
  row labelled by the first version that uses it, as documented. The
  `opal_compare()` labelling uses the reference's record for every fit (D1
  above, documented).
* One loss, not a wrong label: with `prior_mapped_only = TRUE`,
  `opal_profile()` passes `data =` to `opal_update()`
  (`opal-sensitivity.R:66`), which drops the record. The profile's fits then
  have engine labels and no #342 calendar. This predates the PR for the
  calendar, and the lambda defaults to `FALSE` on all three models.

**3. Stored setups and objects from before `on_context`.**
* `opal_obj()` reads `data$sel_versions` from the `opal_setup` object. A setup
  made at `76106542` (no such field), passed to `opal_obj()` at the head,
  gives `sel_versions = NULL`: engine labels, no error, no wrong label.
* An `opal_obj` made at `76106542` keeps its old-derivation record. For every
  configuration the verbs write, that record equals the adapter's (the S3 test
  and the three-model check above). It reads correctly at the head.
* Before this PR, only setups and objects from `dev` exist outside this
  branch, and they have no `sel_versions`. No bundled `.rds` in `inst/extdata`
  holds an `opal_setup` or a `configuration$setup` (scanned).
* The adapter's only other caller is `opal_setup()` itself, through
  `.opal_setup_inputs()`. `on_context` defaults to `NULL`, and the hook runs
  before any engine field is built, with no side effect on the inputs (the
  identity check above).

### merge-tree

`git merge-tree --write-tree 05256d34 origin/<branch>`:

| Branch | Tip | Result |
| --- | --- | --- |
| `350-attach-retry` | `f8adf92` | clean |
| `design-wave-3` | `52b9f1d` | clean |
| `tmp-354-gemini-fixes` | `8b3a3c7` | 2 conflicts |

The conflicts with `tmp-354-gemini-fixes`:
* `R/opal-object.R:421`: this PR passes `data$sel_versions` to
  `.opal_plot_tables()`; #354 adds `b0_origin` and `b0_init` after the same
  call. Resolve by keeping both: this PR's call, then #354's lines.
* `dev/CONFIG-SPEC.md` "Fit outputs": #354 edits the pre-follow-up text.
  Resolve by taking this PR's text and replacing its last bullet ("The width
  guard runs on `opal_estimates()`'s estimated rows ...") with #354's "The
  width message is `opal_setup()`'s only (#347); `opal_estimates()` and the
  plots do not repeat it."

One semantic interaction merges cleanly but needs the same care:
* #354 removes the `.opal_estimates_width_guard()` call from
  `.opal_estimates_table()` and keeps the function, "with its tests, for
  stage 1b".
* After the merge, this PR's N3 test ("opal_estimates(fit) gives the
  standard errors and the width message from the record") still passes,
  because it calls the guard directly. Its title then claims what
  `opal_estimates()` no longer does.
* The S2 change to the guard's loop (`!is.na(version)`) would also be on code
  that has no caller.
* Whichever PR merges second should retitle that test (e.g. "... and the
  width guard works from the record") and check the spec bullet.
* The merged tree keeps the `on_context` hook (`opal-setup.R:115`,
  `opal-legacy.R:893`).

### Nits (new, not blocking)

* `R/plot-meta.R:43`: the edited comment line is about 130 characters (not
  reflowed).
* `test-selectivity-units.R` S1 test: `fixed$map$par_sel <- factor(...)` edits
  an object directly to test the helper. Fine for a unit test. The
  `opal_update()` route is covered by the `un` half of the same test.

**Verdict: go** at `05256d34`. B1 and S1-S4 are fixed, and each fix's test
fails without it. No objective, gradient or estimate changed. No path to a
wrong label or a mis-scaled estimate was found. Merging with
`tmp-354-gemini-fixes` needs the two conflict resolutions above and the
test-title fix.
