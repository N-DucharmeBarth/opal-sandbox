# Pre-PR review: `337-followup` (reviewer prompt v2)

Branch `337-followup` (fork N-DucharmeBarth/opal) at head `a57bda0c`, base
`upstream/dev` `12864ad3`; issue #337 follow-up to PR 345. Scope from
`brief.md` and `issue-draft-29-selectivity-natural-units.md`. Reviewed
2026-12-18. Findings were written before the worker's notes, pr-draft or any
review of PR 345 were read.

Set-up: R 4.6.2 from `install-r-opal-fast.sh`, `R --no-init-file`. Probes
ran with `devtools::load_all()` of the head. The benchmark and renders used
`R CMD INSTALL` of dev and of the head into separate libraries. Probe scripts
are `p1.R`-`p7.R`, run from a scratch directory. Their outputs are quoted
below.

**Counts:** blocking 0, should-fix 4, nit 6, design questions 3.

## Should-fix

### S1. io-yft-ss3-comparison: stock status still comes before the fits to the data (verified)

`vignettes/io-yft-ss3-comparison.qmd:477` ("How we got here") and `:528`
("Multiple minima") still come before `:765` ("Fits to the data"). The
bridge table (`bridge` chunk) has the columns "B0 / SS3 B0" and "Terminal
SSB / B0", and the bullets below it talk about stock size and depletion. The
multiple-minima section draws spawning biomass and SSB / B0 trajectories at
the two minima (`minima-trajectories`) and B0 against objective
(`minima-objective-b0`). So the moved "Stock status" section is now after the
fits, but the reader still sees B0, depletion and SSB trajectories two
sections before the first fit to the data. Decision (2) says fits still lead,
even in a legacy comparison.

Rendered heading order of the head (quarto, `R_LIBS` = the head):

```
The three models / Building AGE-SF / Fit / How we got here / Multiple minima /
Fits to the data (Index, Length compositions, Index size compositions, Selectivity) /
Stock status / Summary / Credit and references
```

Fix (text moves only): move "# Fits to the data" (with its four
subsections) to just after "# Fit" (after the `fit-table` chunk), before
"# How we got here". The fits section does not refer to the bridge or minima
sections, so nothing needs rewording. "# Fit" already links to `@sec-minima`
by cross-reference. The new lead sentence of "Stock status" ("The fits to the
data above are the diagnostics...") also still reads after that move.

### S2. io-yft-new-interface.qmd still shows spawning biomass before the fit to the CPUE (verified, source)

The brief asks for the other user articles to be checked and fixed when they
put stock status first. This article was not changed.

* `vignettes/io-yft-new-interface.qmd:192-196`: the `fit1-plots` chunk calls
  `plot_biomass_spawning(fit1)` and then `plot_cpue(fit1)`.
* `:456-484` (`r-plot`, `r-recruitment`, `r-cpue`): the three models are
  compared on spawning biomass first, then recruitment, then CPUE.

Fix: in `fit1-plots`, swap the two calls. Move `r-cpue` and its paragraph
before `r-plot`. Then reword "the same label and colour as above" (it points
back at the biomass plot) and move the `colours` sentence to the first of
the three plots. The weighting sensitivity at `:243-254` (terminal depletion
under two likelihoods) is a sensitivity of a fitted quantity and can stay.
quickstart, opakapaka-fit-review and phased-estimation are clean
(phased-estimation draws no stock status; the fit review shows the CPUE fit
and diagnostics first).

### S3. `opal_compare()`'s `largest_diff_label` column depends on the values (verified)

`R/opal-compare.R:253-255` adds the column only when the reference fit has
the record **and** at least one `largest_diff` is a selectivity element. With
the same two configured models, the columns therefore depend on which
parameter happens to move most:

```r
# p6.R: fit, f2 (par_sel[3] + 0.5), f3 (log_B0 + 0.5), all attached to opal_obj(opal_setup(cfg))
c1 <- opal_compare(a = fit, b = f2, parameters = TRUE)
c2 <- opal_compare(a = fit, c = f3, parameters = TRUE)
#  fit largest_diff largest_diff_label
#    a         <NA>               <NA>
#    b   par_sel[3]       fleet_3:peak
#  fit largest_diff
#    a         <NA>
#    c       log_B0
rbind(c1, c2)
# Error: numbers of columns of arguments do not match
```

A program that reads `cmp$largest_diff_label` gets `NULL` in one case and a
column in the other. A grid or loop that stacks comparisons fails. The PR's
test makes this behaviour part of the contract (`expect_false("largest_diff_label"
%in% names(cmp))` in its else branch).

Fix: when the reference has the record, always add the column, with `NA`
for elements that are not selectivity ones. Better still, always add it when
`parameters = TRUE` (`NA` without the record), so the schema depends only on
the arguments. Update the roxygen and CONFIG-SPEC 5.12a ("adds
`largest_diff_label` ... when the reference fit has the record and the
element is a selectivity one") to match.

### S4. Tests: one tautology, one branch that never runs, and three fixes no test catches (verified)

In `tests/testthat/test-selectivity-units.R` (new block, lines 456-543):

* The last test ends with
  `expect_false(identical(...) && FALSE)`, which passes whatever the code
  does.
* The `opal_compare` test is conditional. In the run it takes the `else`
  branch (`largest_diff` is not a selectivity element), so the label itself
  is never checked. See the mutation below.
* `summary()` is tested only through the internal helper
  `.opal_sel_label_bounds()`. Neither `summary(x)$at_bounds_labelled` nor
  `print.summary.opal_obj()` is called.
* No test reads an **age**-selectivity fit through the record (the `dt`
  path of `.opal_sel_fit_context()`). The new tests all use opakapaka, which
  is length-based.

Mutation checks (`devtools::test(filter = "selectivity-units")` on a copy of
the head; FAILED/ERR counts):

| Mutation | Result |
| --- | --- |
| `.opal_sel_fit_context()`: age grid without `* s$dt` (ages in steps, not years) | 0 failed, 0 errors: **survives** |
| `print.summary.opal_obj()`: back to `x$at_bounds` (engine names) | 0 failed, 0 errors: **survives** |
| `opal_compare()`: `largest_diff_label` set to `NA` | 0 failed, 0 errors: **survives** |

Fix:

* Drop the tautology.
* Make the compare test deterministic: attach a second `opt` whose largest
  change is a known `par_sel` element, as `p6.R` does with
  `opal_attach_fit()`.
* Add a `summary()`/`print()` test that injects a current at-bounds record,
  or uses a fit with a selectivity bound set at its estimate.
* Add an age-selectivity case. For example, `io_yft_data` with
  `sel_basis_f <- c(rep(2L, 10), rep(1L, 10))` through `opal_from_legacy()`
  and `opal_attach_fit()`, then check that
  `opal_estimates(fit)` equals `opal_estimates(fit, cfg)`. That gives the age
  grid 0.25-7 yr, `mu` 3.625 (`p4.R`, below), and catches the first mutation.

## Nits

### N1. `.opal_sel_active_versions()` can disagree with the adapter (verified, hand-built map)

`R/plot-meta.R:51-70` reads the version map directly instead of through
`.opal_version_lookup()`. It does not apply the lookup's rule that
step-specific rows override the fill row. Suppose a fleet has a fill row with
version A and step rows with version B for every step. Then
`.opal_adapter_context()` (and setup) accept the map and use B, but the
shortcut sees {A, B} and returns `NULL` for the whole model:

```r
# p6.R, cfg1 = opal_config(io_yft_obs, ...); add a step row for every step of one fleet
.opal_adapter_context(cfg5)$sel_version[1]   # "fishing_gi_1" (no error)
.opal_sel_active_versions(cfg5)              # NULL
```

The effect is benign: no wrong label, only a silent fall-back to engine
names. The verbs do not build such maps (`by_blocks` and `by_seasons` give
several versions, which setup rejects, and `by_mirror` matches; `p5.R`).
Fix: `opal_setup()` already runs `.opal_adapter_context()`, so record its
`sel_version` instead of recomputing. That gives one source and no
divergence. If that is not possible, add a comment that the shortcut assumes
the verbs' maps.

### N2. Elements whose grid is unknown are dropped from `opal_estimates()` (verified, hand-edited record)

`.opal_estimates_table()` returns `NULL` for a cell whose grid is `NULL`, so
the element disappears instead of falling back to its engine label:

```r
# p4.R: io_yft with 10 age-based fleets, record's dt removed
fit2$configuration$setup$dt <- NULL
nrow(opal_estimates(fit2, sdreport = FALSE))   # 16 of 49 par_sel elements
```

Through the record this needs a hand edit. Through a `cfg` the same drop
already happens on dev when a grid is `NULL` (one length bin, `n_age` < 2).
Fix: give those elements the engine row (`.opal_estimates_engine_table()`
style) so that the table always has one row per estimated element, as the
`@return` says.

### N3. Only `summary()` names bounds by slot (verified, reading)

`print.opal_obj()` (`R/opal-lifecycle.R:445-450`, "at bounds: ...") and the
`opal_converged_at_bounds` warning (`:525-534`) still list `par_sel[k]`. A
user sees `par_sel[3]` in the fit's warning and `fleet_3:peak 19.03 cm
(par_sel[3])` in `summary()`. The spec scopes this to `summary()`, so this
is a nit, but it is the sibling-fix pattern. Either relabel the warning too,
or note the choice in 5.12a.

### N4. `opal_estimates()` `@return` is out of date (verified, reading)

`R/opal-estimates.R:36-38` still says `label` is `"<version>:<slot>"`. With
no record and no `cfg`, `label` is `par_sel[k]`, `version`, `slot` and `unit`
are `NA`, and `estimate` is the engine value (bundled `opaka_quickstart_fit`:
`par_sel[1]` ... `-0.404`). The `@param cfg` text says so, but `@return` and
the description ("its estimate in the slot's natural unit") do not. Mention
the fall-back in `@return`.

### N5. quickstart: unwrapped lines (verified, reading)

The two new sentences in `vignettes/quickstart.qmd:129` and `:136` are not
wrapped like the rest of the file. The order is now right: the pointer to
the diagnostics sits before "Inspect spawning biomass", and the render shows
no forward reference.

### N6. `largest_diff_label` uses the reference's versions for every fit (plausible)

The labels come from `fits[[reference]]` only. The layouts are required to
be equal, but forms and versions are not. A compared fit with the same map
layout but another selectivity form would get the reference's slot names.
Rare, because different forms usually map different slots. Say it in the
roxygen.

## Design questions (not blocking)

* **One version per fleet in the record** (§6 and §7). `sel_versions` holds
  one active version per fleet. Stage 5 (versions over time, length and age
  both active) needs per-step and per-component versions. Today that case is
  `NULL` and falls back to engine names, which is safe. The record's shape
  will have to change then, so state that in 5.12a as a stage 5 item.
* **Summary of the io-yft comparison leads with "Against the truth"** (stock
  status), before "Against SS3". This is allowed for a legacy comparison
  under decision (2), but a first bullet on fit quality would match the new
  section order.
* **Forms and grids from the engine data** rather than the record: good for
  §2 (no duplication, the record stays small). It does tie
  `opal_estimates()` to the engine's `sel_type_f` codes. A stage 5 form must
  register its option name in `.opal_option_names()`, or `opal_estimates()`
  falls back to engine labels silently. Worth a line in the forward-
  compatibility checklist.

## Entry-path table

| Path | Record? | Tested | Result |
| --- | --- | --- | --- |
| `opal_config()` + verbs -> `opal_setup()` -> `opal_obj()` (io_yft_obs, dt 0.25) | yes | `p5.R` | `sel_versions` equals the adapter's, default and `by_mirror` |
| `opal_from_legacy()` (opakapaka, length) | yes | `p1.R` | `opal_estimates(fit)` equals `opal_estimates(fit, cfg)` |
| `opal_from_legacy()` (io_yft, length, 20 fleets) | yes | `p3.R` | identical, 49 rows |
| `opal_from_legacy()` (io_yft with 10 age fleets) | yes | `p4.R` | identical; age grid 0.25-7 yr, mu 3.625, s 2.056, same as the `cfg` grid |
| `opal_save()` -> `opal_read()` of a configured fit | kept | `p2.R` | labels unchanged |
| `opal_read()` of the bundled `opaka_quickstart_fit.rds` (legacy) | none | `p2.R` | engine labels with no `cfg`; with the matching `cfg`, natural labels |
| `opal_update(map = ...)` (one `par_sel` element left) | kept | `p7.R` | `fleet_1:l95_minus_l50`, also as `"par_sel"` (one element) |
| `opal_update(data = ...)` | dropped (`R/opal-lifecycle.R:46`) | reading | falls back to engine names |
| `opal_from_fit()`, data-list `opal_obj()` (phased-estimation, fit review) | none | reading | engine names; those articles are unaffected |
| `init_from()` | new `cfg` -> new record | not run | same path as the first row |
| multistart, profile, grid fits | inherited from `x` | reading (`opal_multistart()` updates `x`) | not run |
| sandbox case-study converters | data lists, no record | not run | engine names |
| wrong `cfg` (renamed version) | yes | `p2.R` | `estimates_config` error, as documented |

## Caller sweep

| Changed item | Readers and writers | Verdict |
| --- | --- | --- |
| `opal_estimates(cfg = NULL)` | tests only; no article calls it | the default is new; old calls that pass `cfg` behave the same (`p1.R`, `p3.R`) |
| `.opal_estimates_check()` skipping length and age checks when `cfg` is `NULL` | only `.opal_estimates_context()` | not affected: with `cfg = NULL` the grids come from the fit itself |
| `configuration$setup$sel_versions`, `length_units` | written in `plot-meta.R:45`; read in `opal-estimates.R`; `.opal_plot_meta()` ignores them | not affected; the identity hash is unchanged (equal dev and head identities in the benchmark) |
| `.opal_sel_active_versions()` | `.opal_plot_tables()` only | N1 |
| `summary.opal_obj()` `at_bounds_labelled` | `print.summary.opal_obj()` | the print is untested (S4) |
| at-bounds names elsewhere | `print.opal_obj()`, `.opal_at_bounds_warning()`, `opal_check()` messages | unchanged (N3) |
| `opal_compare()` `largest_diff_label` | phased-estimation and fit-review articles (data-list models, no record) | the column schema varies (S3); the articles are unaffected |
| CONFIG-SPEC 5.12a | | matches the code except for the S3 wording |

## Checked and found clean

* **Memory gate** (decision 4): `bench::mark(opal_obj(setup))`, 5
  iterations, alternating dev/head child processes, three rounds each.
  `mem_alloc` is deterministic:

  | Model | dev | head | change |
  | --- | --- | --- | --- |
  | opakapaka (legacy cfg) | 1,438,744 B | 1,468,784 B | **+2.1%** |
  | io_yft (`opal_config(io_yft_obs)`) | 9,571,824 B | 9,582,320 B | **+0.1%** |

  The record goes from 2,544 to 3,032 B (opakapaka) and from 4,608 to
  6,112 B (io_yft). That is well under the +10% gate. Identity hashes are
  equal between dev and head for both models.
* **`opal_setup()` time** (median of 5, three alternating rounds):

  | Model | dev | head |
  | --- | --- | --- |
  | opakapaka | 0.180 / 0.196 / 0.195 s | 0.194 / 0.197 / 0.200 s |
  | io_yft | 5.01 / 5.14 / 5.21 s | 5.08 / 5.05 / 5.14 s |

  The setup time is unchanged within noise. The record is built in
  `opal_obj()`, not in setup.
* **Articles rendered** (quarto, head library): `quickstart.qmd` and
  `io-yft-ss3-comparison.qmd` both exit 0, with no error output. The moved
  "Stock status" section has both figures and the status table. `opal_tr`,
  which the Summary chunk uses, is still defined before it. There are no
  forward references to sections that are now later. The one "above" in
  minima (`:737`) points inside its own section.
* **Natural values agree between the two paths:** record and `cfg` give
  identical tables for length and age selectivity (`p1.R`, `p3.R`, `p4.R`).
  The single-element `par_sel` naming is consistent with `opal_par_index()`
  (`p7.R`).
* **Run like a contributor:** plain `devtools::test(filter =
  "selectivity-units|plots-configured|opal-compare|summary")` from a fresh
  worktree with no environment variables passes. The only skips are six
  pre-existing extended tests in `test-plots-configured.R`. None of the new
  tests skip off CRAN. There are no OS-specific paths or encodings in the
  diff.
* **Decision 3 (simulation and OSA):** the engine and data are untouched and
  the record is not hashed, so neither is affected.

## Pass 2: the tests and the worker's claims

This pass was done after the findings above were written. It reads the PR's
tests, `notes.md` and `pr-draft.md` (sandbox branch
`claude/opal-milestone-1-337-followup`).

**Would an existing test have caught the pass-1 findings?**

* S1, S2: no (articles).
* S3: no. The compare test's `else` branch asserts that the column is
  absent, so it makes the varying schema part of the contract.
* S4: this is the test finding itself.
* N1: no. The test compares the shortcut with the adapter only on maps built
  by the verbs.
* N2 to N6: no.

**Claims checked:**

| Claim (notes / pr-draft) | Check | Verdict |
| --- | --- | --- |
| "Six of them fail on dev" | the head's `test-selectivity-units.R` run on a dev worktree: 6 tests fail or error (the six new ones after the first) | confirmed |
| "The other user articles (io-yft-new-interface, ...) already put fits and diagnostics before status" | `io-yft-new-interface.qmd:194-195` and `:456-484` draw spawning biomass before CPUE | **not true for io-yft-new-interface** (S2) |
| io-yft-ss3-comparison: "Fits to the data now comes before Stock status" | true | but bridge and minima (B0, depletion, SSB) still precede the fits (S1) |
| Memory: opaka `opal_obj()` 0.906 -> 0.906 MB | my legacy-cfg opakapaka: 1,438,744 -> 1,468,784 B (+2.1%, deterministic, 3 rounds) | not reproduced (different object?), but well under the gate either way |
| Memory: io_yft 9.597 -> 9.608 MB (+0.1%); record 2544/4608 -> 3032/6112 B | 9,571,824 -> 9,582,320 B (+0.1%); record sizes identical | confirmed |
| "`.opal_version_lookup()` per fleet cost +8% to +15%" | not re-measured | the reason for the shortcut; N1 suggests reusing setup's adapter result, which costs nothing |
| "The compare test cannot force the largest difference onto a selectivity element with a real second fit" | `opal_attach_fit()` of the unfitted `opal_obj(opal_setup(cfg))` with a chosen `opt$par` does it (`p6.R`) | **not true**; see S4 |
| summary prints the labels "in the printed fit check" | true by reading (`R/opal-object.R:953`) | untested (S4 mutation survives) |
| R CMD check 0/0/2, full suite 0 failures and 20 skips | not re-run in full: 4 touched files pass with plain `devtools::test()` | not checked |
| "Both changed articles render" | rendered here, both exit 0 | confirmed |
| NEWS text | matches the code; with S3 fixed, say "adds `largest_diff_label`" without "for a selectivity element" | fine |

**Mutation checks:** see S4. All three mutations survive. The record and
`cfg = NULL` paths are covered: tests 1 and 2 of the new block fail on dev.

**Test leaks and weakened assertions:** no earlier assertion was weakened,
since the diff only adds tests. `followup_fit()` caches in
`.opal_test_cache`, like the other helpers. The new tests emit no warning
(they run under `suppressWarnings`). Weak assertions: see S4.

## New or repeat

Earlier reviews of PR 345:

* the pre-PR review `337-selectivity-impl/review.md` and `review-round2.md`;
* the Gemini review `337-selectivity-impl/gemini-review.md`.

| Finding | New / repeat |
| --- | --- |
| S1, S2, S3, S4 | new (this PR's changes) |
| N1, N3, N4, N5, N6 | new |
| N2 | new. Related to PR 345 review S2 (one row per element), which fixed duplicates; this one is about missing rows |
| Design questions | new |

## Fix check (2026-12-19): `tmp-337-followup-fixes` at `dc6f960d`

This checks one fix commit on `tmp-337-followup-rebased` `e4c3399`, which is
`a57bda0c` rebased onto dev `b69f483b` (#346 merged).

**Verdict: ready** (two new nits, neither blocking).

### The rebase

I compared `git diff 12864ad3 a57bda0c` with `git diff b69f483b e4c3399`.
Apart from hunk offsets, the only difference is the `summary.opal_obj()`
`@return` text and its `.Rd`. That text merges #346's list of fields with
this PR's `at_bounds_labelled` sentence, and it reads correctly. No other
content changed.

### Each finding

| Finding | Fix | Mutation check (revert the fix, run `test-selectivity-units.R`) |
| --- | --- | --- |
| S1 io-yft-ss3-comparison order | "Fits to the data" moved to just after "# Fit", before "How we got here" and "Multiple minima". Removed and added lines are identical apart from rewrapping the Stock status lead sentence, so it is a pure move | article. Rendered order: Fit / Fits to the data / How we got here / Multiple minima / Stock status / Summary. The moved section has no reference to minima, bridge models (SS3-SEL, LEN, AGE-SF-NP), "above"/"below" or `@sec` |
| S2 io-yft-new-interface | `fit1-plots`: CPUE, then spawning biomass. Comparison: `r-cpue` (it now builds `c2`, `models`, `labels` and `colours`), then `r-plot` (SSB), then `r-recruitment`. The `colours` sentence moved to the first plot, and "as above" was removed | article. It renders (exit 0), and no text refers forward |
| S3 compare schema | `largest_diff_label` is always present with `parameters = TRUE`: `NA` without the record or for non-selectivity elements. Roxygen, `.Rd` and CONFIG-SPEC were updated | **caught**: putting back the conditional column fails 1 test (plus 1 error) |
| S4 tautology | removed | n/a |
| S4 compare branch | deterministic: `opal_attach_fit()` with `par_sel[3]` + 5 gives `fleet_3:peak`, `log_B0` + 0.05 gives `NA`, the two results `rbind()`, and a reference without the record gives an `NA` column | covered by the S3 row |
| S4 summary print | new test of `summary()` and its print, with `.opal_validation_current` mocked | **caught**: printing `x$at_bounds` fails 1 test |
| S4 age path | new test on `io_yft_age_sf_fit.rds` via `opal_from_legacy()`: record equals `cfg`, unit `yr`, grid `mu` 3.625 | **caught**: dropping `* s$dt` fails 1 test |
| N1 | comment in `.opal_sel_active_versions()` (the alternative chosen) | n/a |
| N2 missing rows | a cell with no grid or no named slots gets an engine row. The `p4.R` probe with the record's `dt` removed now gives 49 of 49 rows (was 16) | **survives**: putting back `return(NULL)` fails no test (new nit F2) |
| N3 | CONFIG-SPEC 5.12a now says only `summary()` and `opal_compare()` name the slots | n/a |
| N4 | `@return` describes the engine-row fall-back | see new nit F1 |
| N5 | quickstart lines rewrapped | n/a |
| N6 | roxygen says the reference's record is used for the other fits | n/a |
| Design questions | CONFIG-SPEC 5.12a: one version per fleet until stage 5, and stage-5 forms must register in `.opal_option_names()` | n/a |

### New nits

* **F1** (verified): the new `@return` says that for an engine row
  "`version`, `slot` and `unit` are `NA`". For an element whose grid is
  missing but whose version is known, the code (`R/opal-estimates.R:107-112`)
  sets `version = version[k]`:

  ```r
  # p4f.R (fix head), io_yft with 10 age fleets, record's dt removed
  #        label  version slot unit   estimate se engine_name
  # 1 par_sel[1] fleet_01 <NA> <NA> -0.6075569 NA  par_sel[1]
  ```

  Keeping the version is the more useful behaviour, so say in `@return` that
  `version` is `NA` only when it is not known.
* **F2**: the N2 fix has no test. Add one: remove `dt` from a fitted age
  model's record, as `p4f.R` does, and expect one row per estimated element.

### Articles rendered

All three render (quarto, fix-head library) with exit 0 and no error
output: `quickstart.qmd`, `io-yft-ss3-comparison.qmd` and
`io-yft-new-interface.qmd`. The heading orders are as above, and quickstart
is unchanged from the first review apart from the rewrapping.

### Tests

The full suite was run with plain `devtools::test()`, no environment
variables, on both the base and the fix head:

| Tree | Tests | Failed | Errors | Skipped |
| --- | --- | --- | --- | --- |
| base `b69f483b` | 1292 | 0 | 0 | 21 |
| fix `dc6f960d` | 1300 | 0 | 0 | 21 |

The two skip lists are identical. The 21st skip, compared with the worker's
earlier 20 on `12864ad3`, is `test-cleanup-338.R` "the default parameters of
a data list cut to one index build with one q, each with a gradient (Gemini
S1)". It calls `skip_unless_extended()` and was added on dev by #346. It is
expected and does not come from this PR.

### Memory (decision 4)

Against `b69f483b`: `bench::mark(opal_obj(setup))`, alternating
base and fix processes, three rounds each. `mem_alloc` is deterministic:

| Model | base | fix | change |
| --- | --- | --- | --- |
| opakapaka (legacy cfg) | 1,535,904 B | 1,565,944 B | +2.0% |
| io_yft (`opal_config(io_yft_obs)`) | 9,580,064 B | 9,590,560 B | +0.1% |

The identity hashes are equal between base and fix for both models.
