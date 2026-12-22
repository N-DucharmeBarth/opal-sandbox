# Pre-PR review: #337 step (b), selectivity by slot name and in natural units

Branch `337-selectivity-impl` (fork) at `ec833ff`, base `upstream/dev` `361e3e9`.
Reviewer template v2 (`opal-patches/ORCHESTRATION.md`). R 4.6.2, the branch and
dev installed side by side in separate libraries; every snippet below was run
against them, outputs copied verbatim (long ones trimmed with `...`).

**Summary: 0 blocking, 7 should-fix, 7 nits, 5 design questions.** The core is
sound: every objective I could build on head equals dev's bit for bit (default
configurations, age selectivity at `dt` 0.25, double Richards with
`year_start_month = 7`, the four bundled legacy imports with and without the
record, `init_from()` of the stored fits), the IO yellowfin article prints
values that match the engine, and the touched tests pass in a plain
`devtools::test()`. The findings are at the edges: share labels across slot
kinds, `opal_estimates()` output, a legacy grid the conversion does not see,
bounds on logit rows, sentinels with an off-centre prior, and tests that do not
pin the natural-unit meaning (two mutants survive the suite).

## Should-fix

### S1. Share labels across selectivity rows of different slot kinds now share an engine value, not the written value (verified)

`R/opal-legacy.R:1276-1300` (adapter map from `share`), `R/opal-selectivity-units.R:188-210`.
On dev a `share` label made the rows' engine values equal, and the table held
engine values, so "equal in the table" and "equal in the engine" were the same.
Now two rows sharing a label with the same natural value (20 cm) get different
engine values under one map level; RTMB keeps the first element's start, so the
second row's `init` is silently replaced, and after the fit the two widths are
different lengths in cm.

```r
# cfg0: io_yft_obs default config, fishing_bb_1 double normal
p$init[c(i1, i2)] <- 20; p$lower[c(i1,i2)] <- 2; p$upper[c(i1,i2)] <- 1000
p$share[c(i1, i2)] <- "w"   # i1: fishing_ll_1 l95_minus_l50, i2: fishing_bb_1 ascending_width
s <- opal_setup(cfg); ps <- s$inputs$parameters$par_sel
#> head: engine values: -1.047473 -1.728433 ; map labels: w w
#> dev:  engine values: 20 20 ; map labels: w w
```

At the shared engine value -1.047 the double normal width is
`57.01 * sqrt(log(2) * exp(-1.047))` = 28.1 cm, not the 20 cm written. With
unequal natural bounds the same rows give "elements sharing 'w' differ in
bounds", which hides the cause. The same holds for a `selectivity_length` row
shared with a `selectivity_age` row (different grids). **Fix:** in
`.opal_setup_check_shares`, make sharing selectivity rows of different kinds,
or of different quantities (grids), a `setup_share` error naming the slots
(or define share on the engine slot and say so in CONFIG-SPEC 5.9 and 5.12a).
Not caught by any test.

### S2. `opal_estimates()` returns one row per fleet, not per estimated element (verified)

`R/opal-estimates.R:69-95`. The roxygen says "one row per estimated element of
`par_sel`"; the code emits one row per fleet cell of each element, so a
mirrored version (`by_mirror()`) or a share label gives duplicate rows.

```r
e <- opal_estimates(fit_r, cfg_r)      # the IO yellowfin article's refined fit
sum(duplicated(e$engine_name)); sum(duplicated(e$label))
#> 8 8
e[e$engine_name == "par_sel[14]", c("label", "estimate", "se")]
#>                 label estimate      se
#> 14 fishing_trol_1:peak    65.31 3.44988
#> 15 fishing_trol_1:peak    65.31 3.44988
#> 16 fishing_trol_1:peak    65.31 3.44988
```

With the legacy io_yft age-selectivity fit (`io_yft_age_sf_fit.rds`), fleets 14-16
and 17-20 share elements through the map and give three and four rows per
element under different version labels (`fleet_14:peak`, `fleet_15:peak`, ...,
all `par_sel[53]`). **Fix:** one row per `engine_name` (the first cell's
version, or a `versions` column listing all); test with a mirrored version.

### S3. `opal_estimates()` accepts a configuration that is not the fit's and relabels silently (verified)

`R/opal-estimates.R:76-90` reads forms and grids from `cfg` only.

```r
opal_estimates(fit_r, cfg1)    # cfg1: the article's first config, all logistic
#>                 label estimate engine_name
#> 1    fishing_gi_1:l50 72.59661  par_sel[1]      # a double normal peak, labelled l50
#> ...
```

No error, no message. The fit carries `data$sel_type_f`, `n_fishery`,
`len_mid` and the ages, so a mismatch is detectable. **Fix:** check the
cfg's forms per fleet against `fit$data$sel_type_f` (and the grid against
`fit$data$len_mid`) and stop with a message; or convert with the fit's own
`len_mid` and forms and use `cfg` only for the version names. (Independent of
the deferred `cfg = NULL` default.)

### S4. A legacy model whose `len_mid` is not the settings grid is converted on the wrong grid (verified)

`R/opal-selectivity-units.R:113-131` (`.opal_sel_grid()` uses `.opal_grid_mids()`,
built from `length_bin_start/width/count`); `R/opal-legacy.R:940-960` keeps a
non-default `len_lower/len_upper/len_mid` in the record. `opal_from_legacy()`
accepts such a list (as on dev); the engine runs on the record's `len_mid`, but
the natural values are computed on the uniform settings grid. The objective is
unchanged (both directions use the same wrong grid), but every value a user
reads or writes in cm is off.

```r
# opakapaka quickstart list with the last 5 bins twice as wide (hand-written 0.2.0 list)
cfg <- opal_from_legacy(d, list(first_year = 1949, dt = 1), s$parameters, s$map)
#> import obj 70357.864260133254 70357.864260133254  len_mid identical: TRUE
#> conversion grid mu,s: 47.5 25.24876  engine len_mid mu,s: 52.79412 32.91659
#> table l50 of fleet_1: 36.0792931   engine l50 of fleet 1 in cm: 37.90504
```

`summary(cfg)` prints `l50 36.08 cm*`, and `parameter_values(slot = "l50",
init = 40)` would place the curve at another length. The spec's "non-uniform
length grid" round trip is tested only on `.opal_sel_grid_of()` directly. **Fix:**
convert on the record's `len_mid` when it differs from the settings grid, or
refuse the import (`legacy_not_imported`) of a `len_mid` that is not the
settings grid. Plausible only for hand-written lists (`prep_lf_data()` always
writes the uniform grid).

### S5. Logit-row bounds outside [0, 1] are silently made infinite (verified)

`R/opal-selectivity-units.R:47-50` (`bound = TRUE` clamps to [0, 1]) and
`R/opal-setup.R:935-960` (the bounds check knows log rows, not logit rows).
A negative bound on a log row is an error, a bound of 1.5 or -0.2 on a
probability is not:

```r
parameter_values(cfg0, "selectivity", version = "fishing_bb_1", slot = "ascending_width", lower = -5)
#> [setup ERROR] Parameter 'selectivity' (version 'fishing_bb_1', slot 'ascending_width') is negative on its log scale ...
parameter_values(cfg0, "selectivity", version = "fishing_bb_1", slot = "plateau_fraction", upper = 1.5, lower = -0.2)
#> (no problem; setup succeeds)
#> finite bounds count lower/upper: 311 311  of 312     # baseline: 312 312
```

A typo (`upper = 15` for 0.15) removes the bound without a word. **Fix:** a
`setup_parameter_value` problem for a logit row's bound outside [0, 1] ("use
values in [0, 1]; 0 and 1 mean no limit"), matching the log rows.

### S6. A clamped sentinel whose prior is not centred on it changes the objective by a large amount once the record no longer applies (verified)

`R/opal-legacy.R:1580-1620` (`.opal_import_selectivity()`), CONFIG-SPEC 5.12a
"Engine values that do not invert". The spec says that with value and centre
both clamped "its term is the constant it was"; that holds only when the
source's prior centre is the sentinel itself (as `get_priors()` writes it).
With a prior centred elsewhere (0.2.0's `normal(0, 2)` on every slot, counted
for fixed slots since `prior_mapped_only = FALSE`), only `init` moves and the
prior term changes:

```r
p$par_sel[3, 5] <- -999      # opakapaka fleet 3 'start' (fixed), source prior normal(0, 2)
cfg <- opal_from_legacy(d, list(first_year = 1949, dt = 1), p, m)
#> [msg] 1 selectivity slots of 'fleet_3' lie beyond the range ... the legacy record keeps the exact values.
#> import 192405.41871699039 192405.41871699039
cfg2$parameters$origin[1] <- "user"      # any edit: the record no longer applies
#> edited 128905.2937169904  rel -0.3300329
```

The difference, 63500, is `(999^2 - 700^2) / 8`, the prior term. The lead's
rule is identity to 1e-13 off the record. **Fix:** at import, when a clamped
slot's prior centre is not clamped with it, say so in `config_selectivity_clamped`
with the size of the change to the objective once the tables are recomputed
(or clamp the prior's contribution by moving its centre by the same amount);
correct the spec sentence. Plausible only for hand-written 0.2.0 lists.

### S7. Tests do not pin the natural-unit meaning or the lead's tolerance (verified by mutation)

* Objective identity is asserted at `tolerance = 1e-10`
  (`test-opal-setup.R:1231`, `test-opal-legacy.R:945` and `952`); the lead's
  decision is 1e-13 relative, and the measured differences are 0 (opakapaka,
  io_yft, opal_baseline, article fit) and 3.4e-15 (`io_yft_age_sf_fit`).
* **Mutant survives: double normal width slope 2 -> 1**
  (`.opal_sel_slope()`): no failure in `test-opal-setup.R` (whole file),
  `test-opal-legacy.R`, `test-config-biology.R`, `test-config-parameters.R`,
  `test-selectivity-units.R`, yet a default config with a double normal changes
  objective (`18437.444090453719` vs `18440.216679175959` on dev). Round trips
  import-then-export are self-consistent under the mutant; nothing compares a
  default-preset configuration with a double normal to dev's objective outside
  the extended (`OPAL_EXTENDED_TESTS`) article tests.
* **Mutant survives: age grid in steps instead of years**
  (`x <- (min_age / dt + seq_len(n_age) - 1)` without `* dt`): no failure in
  `test-opal-verbs.R`, `test-config-biology.R`, `test-selectivity-units.R`.
  No test checks an age slot's natural value (e.g. `l50` in years against the
  engine's `mu + p s` times `dt`).
* **No test of the format-1 rejection**: removing the `v < package_format`
  branch of `setup_config_format` fails nothing (`test-opal-setup.R`,
  `test-opal-structure.R`, catalogue).
* Clamp-range mutants survive: logit range 15 -> 37 and `init_from()` without
  the clamp fail nothing (the tests use only `-999`, which both ranges clamp).

**Fix:** tolerance 1e-13 on the three objectives; a test that the default
config of `io_yft_obs` with `form(..., "double_normal")` and an age-selectivity
version has dev's objective (18440.216679175959 for the two fleets above);
a test that an age `l50` reads in years; a format-1 test; a clamp test at
`p = 20` on a logit row.

## Nits

* **N1** `R/opal-selectivity-units.R:337-342`: the logistic width message says
  "the curve is nearly flat" whenever `l50 + l95_minus_l50 > xmax`, also when
  the width is narrow and `l50` is high:
  `init = c(200, 5)` gives "l95_minus_l50 of 'fishing_ll_1' is 5 cm: L95 of
  205 cm lies above the largest grid value, 202.5 cm; the curve is nearly flat
  over the grid." The curve is a step at the top of the grid. Use the spec's
  words ("never reaches 95% within the grid") for the logistic and Richards
  ascending cases. The same text is in `.opal_estimates_width_guard()`.
* **N2** `R/opal-verbs-form.R:57` (`form.Rd`): "`start` and `end` at 0.0001";
  the code writes `expit(-9)` = 0.000123 (spec: 0.000123).
* **N3** `vignettes/io-yft-new-interface.qmd:333-336`: "`descending_width` (cm;
  the distance from the peak at which the limb is one half)": the descending
  width is measured from `peak2`, and 5.12a asks that a width never be described
  as a 50% point. The printed table under the chunk shows `index`, not the slot
  names, so the reader cannot see which row is `descending_width`; printing
  `summary(cfg_r)$selectivity` (or adding a slot column) would show the article's
  point.
* **N4** `R/opal-setup.R:1100-1135`: the selectivity prior problems other than
  the family check ("Prior on 'selectivity' is logitnormal with centre 0; ...",
  "lognormal with median 0", "normal with prior_par2 0") name neither slot nor
  version; with 17 versions the user cannot find the row.
* **N5** With a one-bin grid, `opal_setup()` lists 17 "Parameter 'selectivity'
  (version ...) has no rows; form \"logistic\" needs 6 (form() writes them)."
  `form()` cannot write them either; one `setup_selectivity_no_grid` per
  configuration would say what to do (notes item 5 acknowledges this).
* **N6** `slot` with `index`: the message is "`slot` must be given without
  `index` (give `slot` or `index`, not both)."; the spec's text is
  "parameter_values(): give `slot` or `index`, not both.".
* **N7** pr-draft "Checklist" says the recomputed `par_sel` assertions use
  1e-12; the notes and the tests use 1e-13.

## Design questions (non-blocking)

* **D1 (DESIGN §2 principle 1, invariant 10).** There is no exported
  conversion: the developer article writes 0.2.0's engine prior with
  `opal:::.opal_sel_context()`, `opal:::.opal_sel_to_natural()` and
  `opal:::.opal_sel_slope()`, and #320's converters will need the same to turn
  SS3/MFCL values into rows. An exported `opal_selectivity_natural(cfg, version,
  engine)` / inverse (or `priors(..., scale = "engine")`) would keep the
  tables writable without internals.
* **D2 (§7, varying quantities).** What `share` means for selectivity rows in
  natural units (S1): equal written values, or equal engine slots. Time-varying
  selectivity through versions (deviations on named slots, 5.12a) will meet the
  same question.
* **D3 (§2 principle 3).** `slot =` takes one value per slot name, so per-version
  values need one call per version; `index` took one value per matched row.
* **D4 (§7, interfaces).** `opal_estimates()` labels by version from `cfg`;
  when #342's metadata lands, taking forms and grids from the fit (S3) would
  make the function correct by construction and `cfg` optional.
* **D5.** Default prior SD on a location is `2 s` (114 cm on the IO grid), kept
  for identity (decision 2); the article now prints it in cm, which makes the
  near-flat prior visible to users. Worth a line in the article until the
  default-priors PR.

## Entry-path table

| Path | Tested how | Result |
|---|---|---|
| New configuration (`opal_config()` + `form()`/`parameter_values()`/`priors()`) | io_yft_obs default; age DN and age logistic at dt 0.25; double Richards with `year_start_month = 7`; head vs dev objective | identical (18391.851305280594, 18440.216679175959, 18418.990298194163, 18234.655991743886) |
| IO yellowfin article (`cfg1`, `cfg_r`) | purled, head vs dev objective | identical (18391.851305280594, 18315.172016929817) |
| `opal_from_legacy()` / legacy preset | opakapaka, io_yft, opal_baseline: record path and after an edit (record dropped); wcpo_bet setup inputs (data list not runnable, as on dev) | objective identical both ways; par_sel within 3.3e-14; wcpo_bet record path identical to dev, recomputed par_sel within 3.3e-14, priors within 1.7e-16 |
| legacy with non-uniform `len_mid` | hand-made opakapaka list | objective identical, natural values wrong (S4) |
| legacy with sentinels | `-999` on a logit slot | clamp message; record path exact; recomputed objective -33% (S6) |
| `init_from()` | opaka quickstart fit, `io_yft_age_sf_fit` (age, dt 0.25, logit slots at 11-12), article fit_r into cfg_r | rel 0, 3.4e-15, 0 |
| `opal_read()` of stored objects | the bundled fits read and used above; format-1 configuration (`config_format` set to 1) | fits fine; format 1 rejected with the rebuild message (untested, S7) |
| `opal_from_fit()` | not affected (no configuration tables) | not run |
| bundled models | opakapaka, io_yft, wcpo_bet, opal_baseline as above | as above |
| sandbox case-study converters | not run (they write legacy lists or engine slots; #320 will rewrite them) | see D1 |
| phases | `parameter_values(slot = c("descending_width", "plateau_fraction"), phase = c(3, 2))` | rows and `phases$par_sel` correct |
| random effects | `random = TRUE` on one selectivity row | same "not available" error as dev |
| mapped-off / shared rows | fixed slots (article fishing_other_4), mirror (`by_mirror`), share labels | fine within one kind; across kinds S1; estimates S2 |

## Caller sweep

| Changed item | Readers / writers | Verdict |
|---|---|---|
| `selectivity` rows' meaning (natural) | `.opal_adapter_parameters`/`_priors` (converted), `.opal_import_selectivity`, `init_from`, `.opal_selectivity_rows`, `.opal_default_priors`, `.opal_form_priors`, `.opal_setup_check_parameter_values`, `.opal_setup_check_priors`, `.opal_setup_check_shares` | converted everywhere except the share check (S1) |
| `vary()` copies of version rows | `R/opal-verbs.R` (copies `init`) | fine: same quantity, same grid |
| `.opal_parameter_to_engine/_from_engine("selectivity")` | `opal-legacy.R:1279, 1325-1326, 1448`, `config-parameters.R:209-210` | bypassed for `par_sel` (`sel` branch); `config-parameters.R` defaults overridden in `.opal_selectivity_rows` |
| `.opal_transforms` / `"logit"` | `opal-forms.R:198-199` (logit still reserved), setup option and transform checks | per-slot override in `.opal_setup_check_parameter_values`; a user-written `logit` on another family still errors |
| prior types (`"logitnormal"`) | `priors()`, `.opal_setup_check_priors`, setup option check, `.opal_prior_to_engine` | fine; on B0 a clear error |
| `config_format` 2 | `opal-config.R:95`, `opal-setup.R:244-258`, `test-opal-structure.R:70` | fine; format-1 branch untested (S7) |
| `.opal_default_priors(p, dt, cfg)` | `config-defaults.R:93`, `opal-verbs-form.R:492` | both pass `cfg` |
| `.opal_selectivity_rows()` `no_grid` | `config-defaults.R:252`, `opal-verbs-form.R:356` | both handled |
| `.opal_setup_row_label(slot =)` | `opal-setup.R:905` | fine |
| `summary.opal_config` `$selectivity` | `print.summary.opal_config` | fine |
| `opal_estimates()` (new) | article does not call it | S2, S3 |
| `dev/vignettes/io-yft-matches-0.2.0.qmd` c2-priors and `data-raw/generate-io-yft-new-interface-cache.R` | runs the article chunks | the cache records the article's md5 (not checked anywhere); cache not regenerated, still valid (objective unchanged) |
| `prep_lf_data()` doc | text only | fine |

## Run like a contributor

Fresh clone at `ec833ff`, `devtools::test(filter = "selectivity-units|opal-setup|opal-legacy|opal-verbs|config-biology|config-parameters|opal-structure")`
with `CI` and `NOT_CRAN` unset: 3400 expectations, 0 failures, 1 skip
("opal_setup() gives wcpo_bet's 0.2.0 inputs and objective", which skips
because `wcpo_bet` has no `len_lower`; the same skip is on dev). The
objective-identity tests use `skip_on_cran()`: they run under `devtools::test()`
and skip under `testthat::test_file()` or a CRAN-style check. No paths, encodings
or quoting in the change differ by OS (messages use ASCII, `\r` only as an
internal key separator).

## Outputs: the IO yellowfin article

Rendered `vignettes/io-yft-new-interface.qmd` with the branch's library: no
errors. `summary(cfg1)` prints a "Selectivity (natural units; * estimated)"
block; checked against the engine for `fishing_ll_1`: printed `l50 52.85 cm`,
`l95_minus_l50 79.65 cm`, `L95 132.5 cm`; engine `mean(len_mid) + p1 sd` =
52.84991, `exp(p2) sd` = 79.65009, the curve is 0.4999935 at 52.85 cm and 0.95 at
132.5 cm; prior `normal 52.85 +- 114 cm` is engine `normal(-0.9586, 2)`. The
article's figures (`fit1-plots`, `r-plot`) are biomass and CPUE, unaffected.
See N3 for the text.

## Benchmarks (head vs dev 361e3e9, `bench::mark`, 7 iterations, two rounds in separate processes)

| case | dev median, s | head median, s | ratio (round 1, 2) | mem ratio |
|---|---|---|---|---|
| io_yft `opal_config()` | 3.67, 3.54 | 3.66, 3.36 | 0.997, 0.948 | 1.0002 |
| io_yft `opal_setup()` | 5.05, 5.05 | 5.45, 5.40 | 1.079, 1.068 | 1.0004 |
| io_yft `opal_obj()` | 0.031, 0.029 | 0.028, 0.027 | 0.901, 0.940 | 1.0000 |
| io_yft `opal_build()` | 14.9, 12.0 | 12.7, 12.0 | 0.854, 1.001 | 1.0000 |
| opaka `opal_from_legacy()` | 0.075, 0.082 | 0.075, 0.082 | 1.008, 1.000 | 1.0022 |
| opaka `opal_setup()` | 0.172, 0.179 | 0.190, 0.171 | 1.105, 0.952 | 1.0098 |
| opaka `opal_obj()` | 0.0061, 0.0069 | 0.0073, 0.0066 | 1.195, 0.961 | 1.0000 |
| opaka `opal_build()` | 0.349, 0.367 | 0.369, 0.369 | 1.059, 1.005 | 1.0000 |

io_yft setup is +7-8% on the median in both rounds (above the brief's +5%,
below the CI gate's +10%), but its minimum ratios are 1.035 and 0.971, and an
`Rprof` of four head calls puts all selectivity code (`.opal_sel_*`,
`.opal_adapter_selectivity*`, `.opal_setup_check_selectivity`) under 0.05 s of
21.3 s (below 0.3%): I attribute the difference to machine noise, as the
worker did. Memory is flat (+1% on opaka setup, 144 kB).

## Checked and clean

* Conversions and their inverses for every kind; the default bounds (snap at
  1e-12, init clamp into engine bounds); infinite bounds; the default priors
  per kind (engine `normal(par1, 2)` on every slot, as dev).
* Verbs: `slot` with `index`, unknown/duplicated/empty/NA/numeric names, a name
  absent from one matched form, `slot` on a non-selectivity parameter, a vector
  `slot` matched in the order given, `unused_3` on a logistic, Student and beta
  rejected, `par1 = "init"` with `slot`.
* Setup checks: values without a slot (0, 1, negative, NaN, Inf), the edge
  singularity at `xmin` and `xmin + 1e-9`, outside-grid, plateau zone, the width
  guard on estimated rows only, prior centre checks, format 1 and 1.5.
* `opal_estimates()` delta-method slopes for each kind (against the derivative
  of the conversion), units (`yr` for age fits, `NA` for probabilities).
* Pass-2 claims: the pr-draft's objective, round-trip and memory numbers agree
  with mine; its io_yft setup timing (+3.8% median over five rounds) is
  consistent with my +7-8% given the noise and the profile.

## Pass 2: would an existing test have caught each finding?

| Finding | Caught? |
|---|---|
| S1 share across kinds | no |
| S2 duplicate estimate rows | no (the test uses opakapaka, no mirror) |
| S3 mismatched cfg | no |
| S4 non-uniform legacy `len_mid` | no (round trip on `.opal_sel_grid_of()` only) |
| S5 logit bounds | no |
| S6 sentinel with off-centre prior | no (the clamp test checks values, not the recomputed objective) |
| S7 | is itself the test gap (mutants M1, M8, format 1, clamp ranges survive; M2 bound snap, M3 init clamp and M4 estimated-only guard are caught) |

No test leaks found (no options, environment or global state set by the new
tests; the cache helpers are the existing ones).

## Earlier reviews

Read after writing the findings above: `prs/337-selectivity-natural-units/gemini-review.md`
(of the spec PR, PR 343). That review checked the specification; the items
below that touch one of its decisions say so.

| Finding | New / repeat |
|---|---|
| S1 share across kinds | new |
| S2 duplicate estimate rows | new (spec B2 specified `opal_estimates()`, not the shared case) |
| S3 mismatched cfg | new |
| S4 legacy `len_mid` off the settings grid | new |
| S5 logit bounds outside [0, 1] | new (spec B3 settled infinite bounds and 0/1, not values outside) |
| S6 sentinel with off-centre prior | new (spec S4 settled what is clamped, not the prior term after an edit) |
| S7 test gaps and tolerance | new (the format-1 rule is spec S5; its implementation is right but untested) |
| N1 logistic width message | new |
| N2 form() doc 0.0001 | new |
| N3 article width text | new (spec N2 asked to qualify the half-height reading) |
| N4 prior messages without slot/version | repeat: spec S6 ("setup_prior names the slot and version"), implemented for the family check only |
| N5 one-bin grid messages | repeat: spec B1 ("setup reports the missing grid"), reached only with rows present (notes item 5) |
| N6 slot+index wording | new |
| N7 pr-draft 1e-12 | new |
| D1-D5 | new (D2 is near spec DQ1 on deviations, but about `share`) |

## Fix check 1 (fork `tmp-337-review-fixes` at `afe8ff3`, one commit on `ec833ff`)

**Verdict: not ready, for documentation only.** Every code fix works and has a
test that kills its mutant. Four CONFIG-SPEC §9 catalogue rows (F1) do not yet
describe the new triggers and messages. The code needs no change. `afe8ff3`
contains dev `361e3e9`, so the merge with dev is the branch itself.

### Per finding

| Item | Re-run of my pass-1 snippet on `afe8ff3` | Mutation (revert the fix, run its test) |
|---|---|---|
| S1 | width + DN width sharing 'w': `setup_share_conflict` "Selectivity rows sharing 'w' are of different slot kinds ('fishing_ll_1:l95_minus_l50' and 'fishing_bb_1:ascending_width'); ..."; two DN widths still share (setup passes); length `l50` with age `l50`: the existing "used by 'selectivity_length' and 'selectivity_age'" error | kind check off: "sharing a label must be of the same slot kind (S1)" fails 3 |
| S2 | article fit `opal_estimates(fit_r, cfg_r)`: 0 duplicated `engine_name`, 0 duplicated labels | dedupe removed: S2/S3 test fails 2 |
| S3 | `opal_estimates(fit_r, cfg1)`: "opal_estimates(): `cfg` is not the configuration of this fit (the selectivity forms differ)." class `opal_estimates_config` | check call removed: S2/S3 test fails 2 |
| S4 | refused as ruled. None of these lists is refused: opal_baseline, opakapaka, wcpo_bet, io_yft, the stored opaka quickstart and `io_yft_age_sf_fit` data; also all 23 data lists embedded in the committed sandbox caches (`case-studies/*/vignettes/data/*.rds`, `io-yft/opal-export`), whose `len_mid` is the uniform grid | refusal off: S4 test fails 1 |
| S5 | `upper = 1.5` and `lower = -0.2` on `plateau_fraction`: "... is outside [0, 1] on its logit scale (bounds ... to 1.5); use values in [0, 1] (0 and 1, or -Inf and Inf, mean no limit)."; 0/1 and -Inf/Inf accepted | check off: S5 test fails 2 |
| S6 | -999 sentinel with a `normal(0, 2)` prior: message adds "For 1 of them the prior is not centred on the sentinel, so once the tables are recomputed (any edit of the configuration) the objective changes by -63500."; measured after an edit: 128905.2937 - 192405.4187 = -63500.12 | size formula halved: S6 test fails 1 |
| S7 | tolerances 1e-13 in the three places | my surviving mutants: **dnwidth slope 2 -> 1** killed (test-opal-setup.R, slope test, fails 1); **age grid in steps** killed ("age selectivity converts on the grid in years", fails 1); **format-1 branch removed** killed (fails 2); **logit range 15 -> 37** killed (range pin fails 2; init_from clamp test fails 1); **init_from without clamp** killed (fails 1) |
| N1 | `init = c(200, 5)`: "... the curve never reaches 95% within the grid." | n/a (text) |
| N2 | `form.Rd`: 0.000123 | n/a |
| N3 / D5 | article rendered on `afe8ff3` with no errors. The width text now reads "a half-width of the descending limb, measured from the end of the plateau". The new `summary(cfg_r)$selectivity` line prints `peak 57.5 cm* [normal 57.5 +- 114 cm], ..., descending_width 5.989 cm [lognormal 5.989 x/ 2.718], ...`, consistent with the table above it (row 4, 5.98891876, fixed). The D5 paragraph's "114 cm" matches 2 s = 2 x 57.01 | n/a |
| N4 | "Prior on 'selectivity' (slot 'plateau_fraction' of version 'fishing_bb_1') is logitnormal with centre 0; ..." | n/a |
| N5 | one-bin grid: one problem, `setup_selectivity_no_grid`, "Selectivity version 'fishing_gi_1', ... and 11 more needs at least two model length bins ..." (grammar: "versions ... need" when there are several; nit) | n/a |
| N6 | "parameter_values(): give `slot` or `index`, not both." | n/a |
| N7 | pr-draft says 1e-13 (notes) | n/a |

### Wider checks

* Objective identity unchanged on `afe8ff3`. Default `io_yft_obs` 18391.851305280594, age double normal 18440.216679175959, age logistic 18418.990298194163, Richards with `year_start_month = 7` 18234.655991743886, all equal to dev. Legacy opal_baseline, opakapaka and io_yft are bit for bit with and without the record.
* R CMD check on `afe8ff3` (built without vignettes, `NOT_CRAN=true`, full suite): Status 2 NOTEs, both pre-existing: the hidden `.renvignore`, and `head`/`tail` without an import in the composition code. testthat: `[ FAIL 0 | WARN 36 | SKIP 37 | PASS 12674 ]`. The skip count is higher than the worker's 11 because quarto-dependent and extended tests skip under R CMD check.
* Extended tests (`OPAL_EXTENDED_TESTS=true`): test-io-yft-matches-0.2.0.R 37, test-io-yft-new-interface-part1.R 26, test-io-yft-new-interface-refined.R 15 expectations. 0 failures, 0 skips.

### F1 (should-fix, docs only): §9 catalogue rows behind the code

* `setup_share_conflict` (§9.4, CONFIG-SPEC line 2475): its trigger and message cover only "differ in estimate, bounds, transform or phases" and the quantity case. Add the slot-kind case and its message ("Selectivity rows sharing '{share}' are of different slot kinds ({version:slot list}); ...").
* `setup_selectivity_no_grid` (§9.4): the trigger still reads "a selectivity version with rows and no grid". It now also fires from the row-count check for versions without rows, with one problem per quantity that lists the versions.
* `config_selectivity_clamped` (§9.4): the message column lacks the new off-centre sentence.
* `legacy_not_imported` (§9.6, line 2581): no message for the `len_mid` refusal. §8.3's `len_mid` row ("derived from the length settings") could say that a list with another grid is not imported.
* `opal_estimates_config` is registered nowhere in the spec. Add it to 5.12a "Fit outputs", or to §9 beside the other function errors. The catalogue test (`test-opal-setup-catalogue.R`) needs no change: `setup_share_conflict` is already listed, and `opal_estimates_config` is not a setup id.

New nit: N5 grammar (above).
