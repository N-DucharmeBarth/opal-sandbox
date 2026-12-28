# #348 pre-PR review

Code: fork `tmp-348-review-fixes` at `8b4e0ba8` (base `upstream/dev` `b2fa93c0`).
Tests read and run in pass 2 at `64ce3276`, which adds only test files.
Snippets use the helpers in the appendix; all output shown is from runs on R 4.6.2.

**1 blocking, 6 should-fix, 8 nits, 3 design questions.** All findings are new
(no earlier review file for this PR).

Labels, values and delta-method SEs were right in every model with the fit's own
record, including maps with reordered, shared and NA levels. The problems are in
the paths around that: a `cfg` that is not the fit's, imports, older records, and
units.

## Blocking

### B1. A `cfg` of another period silently shifts every year label (verified)

`R/opal-estimates.R:204` (`.opal_estimates_check()`), `R/opal-names.R` (`.opal_names_context()`).

For a fit without a record, the calendar comes from `cfg`, and nothing compares
the number of steps with `fit$data$n_year`. Here the fit has 8 years from 2000 and
`long` has 10 years from 1998:

```r
s <- opal_setup(mkcfg(mkdat())); i <- s$inputs
fit <- fakefit(opal_obj(i$data, i$parameters, i$map, bounds = i$bounds), iter = 20)
long <- mkcfg(mkdat(years = 1998:2007))
opal_estimates(fit, cfg = long, sdreport = FALSE)[7:9, c("label", "estimate")]
```

| right `cfg` | `long` | estimate |
| --- | --- | ---: |
| `recruitment_deviation[2000, step 1]` | `recruitment_deviation[1998, step 1]` | 0.7276 |
| `recruitment_deviation[2000, step 2]` | `recruitment_deviation[1998, step 2]` | 0.6765 |

No error or warning. The same call with a `cfg` that has one index where the fit
has two gives no error either: the q rows fall back to `log_cpue_q[1]` on the log
scale, inside an otherwise named table. The help says a `cfg` that is not the
fit's is an `opal_estimates_config` error.

Fix: in `.opal_estimates_check()`, fail when `nrow(cfg$calendar) != fit$data$n_year`,
or when the number of engine indices differs from the fit's. Two periods of equal
length cannot be told apart without a record; the help should say so.

Existing tests: none would catch it.

## Should-fix

### S1. One q for several indices (0.2.0 imports) stays an engine row (verified)

`R/opal-names.R:155`. The adapter writes a recycled per-index parameter as one
value (`R/opal-legacy.R`, "written as one value again"), so `n = 1` while there are
two index names. The size guard then leaves the row unnamed.

```r
q <- opaka_quickstart_inputs(); d <- q$data; p <- q$parameters; m <- q$map
d$priors <- NULL; p$log_cpue_q <- 0; m$log_cpue_q <- NULL
for (n in c("cpue_creep", "log_cpue_tau", "log_cpue_omega")) { p[[n]] <- p[[n]][1]; m[[n]] <- factor(NA) }
cfg <- opal_from_legacy(d, list(first_year = 1949, dt = 1), p, m)
f <- fakefit(opal_obj(opal_setup(cfg)), iter = 3); opal_estimates(f)[1:3, ]
```
```
        label   parameter version      estimate         se se_method origin engine_name
1          B0          B0   stock 6318.69252385 332.443333     delta preset      log_B0
2  log_cpue_q        <NA>    <NA>   -0.03049137   0.011154    direct preset  log_cpue_q
3 fleet_1:l50 selectivity fleet_1   36.95840988   0.134660     delta preset  par_sel[1]
```

The table value is 0.970 (`init_from()` writes it to both `index_1` and `index_2`).
The estimate is on the log scale with no sign of that, and bounds messages and
`largest_diff_label` use the same lookup, so they lose the name too (read, not run).

Fix: when a per-index block has one value and there are several indices, name it by
the first index and list the others in `shared`. Existing tests: none.

### S2. `growth_rmax` has the unit `1/yr`; it is a length per year (verified; the accepted design is wrong)

`R/opal-names.R:88`. `R/growth.R:31`: "maximum growth rate, in length per model
age"; its default is `(L2 - L1) / (A2 - A1)`.

```
                label unit    estimate         se
          growth_rmax 1/yr 56.33761575 2.83313214     (L1 = 20 cm, L2 = 90 cm)
   growth_k_cessation 1/yr  0.38705977 0.01935585
```

Section A of the design message lists `rmax` with the `1/yr` rates, and
`test-spec-348-estimates.R:136` asserts it. Fix: `paste0(length_units, "/yr")`,
correct the test, and add the unit to CONFIG-SPEC 5.12a.

### S3. Annual steps that cross a year: OSA and strips show the year before the observations (verified)

`R/opal-names.R:351`. The year is `floor(t_start)`. With `year_start_month = 7`
and `dt = 1`, model year 2000 is July 1999 to June 2000.

```r
d <- mkdat(); d$compositions <- d$compositions[d$compositions$season == 2, ]
f <- opal_osa(fakefit(opal_obj(opal_setup(mkcfg(opal_data(d), dt = 1, year_start_month = 7L))), iter = 10))
```

| | years |
| --- | --- |
| length samples in the data (April to June) | 2000, 2003, 2006 |
| OSA `year` and `plot_composition()` strips | 1999, 2002, 2005 |

`season` is `NA`, so nothing shows that the label is a step start. This follows
ruling 14 as documented ("calendar year the step starts in"), but the reader looks
for a 2000 sample and finds 1999. It matches neither the data nor the model year
that `opal_estimates()` shows. `test-outputs-by-name.R` ("a diagnostic year is the
calendar year the step starts in") asserts the behaviour.

Fix (needs a ruling): where a step crosses a year end, show the span in the strip
(`Jul 1999-Jun 2000`) and say in the `opal_osa()` help that an observation can fall in
the following year; or add a `model_year` column.

### S4. Older records: `version` can name a version that does not exist (verified)

`R/opal-names.R:163`. Without recorded catchability versions, an unsplit index is
given its own name as `version`. That is wrong when two indices share a version.

```r
cm <- vary(mkcfg(mkdat()), "catchability", "cpueB", by = by_mirror("cpueA"))  # the only version is "cpueA"
```

| | label | version | shared |
| --- | --- | --- | --- |
| record made now | `cpueA:catchability` | `cpueA` | `NA` |
| record without `index_versions` | `cpueB:catchability` | `cpueB` | `cpueA:catchability` |

A join on `cfg$parameters` finds nothing for `cpueB`. The index label is as
designed; the key is not. Fix: `version = NA` when the record has no versions.

### S5. `B0` keeps the unit `t` when fecundity was edited in the table (verified)

`R/opal-names.R:37`. The test for mature biomass reads `origin` only. Editing the
tables is a supported route (DESIGN §2, principle 1) and does not change `origin`.

```r
c1 <- mkcfg(mkdat()); w <- c1$parameters$parameter == "fecundity"
c1$parameters$init[w] <- c1$parameters$init[w] * 1e6
opal_obj(opal_setup(c1))$configuration$setup$b0_unit   # "t"
```

`parameter_values(c1, "fecundity", ...)` gives no unit, as ruling 23 wants. Fix:
also compare the fecundity values with the weight at length that opal derives.

### S6. `pr-draft.md` does not describe this head (verified by reading)

* "`B0` is in mass units times count units" contradicts ruling 23.
* The full suite, `R CMD check` and memory numbers are from `a0eefdbb`. The notes
  say they were not rerun; the draft does not.
* `plot_composition(x, fishery = "1")` worked on 0.2.0 objects on `dev` and is now an
  `opal_composition_argument` error. That follows ruling 5, but the draft says only that
  such objects keep their engine names, and not that this call now fails.
* `notes.md` says `b0_unit` "has since been dropped" from the record; it is there.

## Nits

1. `opal_estimates(fit, sdreport = <sdreport of another point>)` uses its SEs without a
   word (`LL1:length_comp_theta` 7.49 instead of 16.16). `dev` does the same, but
   `.opal_estimates_at_bound()` now detects the mismatch and only sets `at_bound` to
   `NA`. An `estimates_argument` error is one line away.
2. The SE of a parameter held at a bound is not meaningful (`PS2:l50` 52 cm, SE 2.16).
   The help could say so beside `at_bound`.
3. A mirrored selectivity split by `opal_update(map =)` gives engine rows without
   `cfg`, but with `cfg` it gives `LL1:l50 (1)` and `LL1:l50 (2)`, where the second is fleet
   `TR3`. Engine rows in both cases would be safer.
4. If one fleet's label is another fleet's id, `fishery = "<label>"` selects the
   fleet with that id, not the one whose strip shows the name.
5. `.opal_estimates_width_guard()` and `.opal_estimates_engine_table()` have no
   callers in `R/`; `test-selectivity-units.R` still calls the first.
6. The comment at `R/opal-selectivity-units.R:461` still says `A50`.
7. OSA panels are in alphabetical order, not in index and fleet order (as before).
8. Test gap: with every element of a block given the origin of the first, all spec
   tests pass, and the `io_yft` model has no estimated block with mixed origins. A
   split q (`user` for four versions, `data` for the other index) would cover it.

## Design questions (not blocking)

1. `.opal_sel_labels()` and `.opal_sel_label_bounds()` now name all parameters. The names
   mislead; rename them when stage 5 touches this code?
2. The record keeps one catchability version per engine index and one selectivity
   version per fleet. Partition groups (`group` is always `"all"`) and versions that
   change in time will need another shape (DESIGN §7). CONFIG-SPEC says so for
   selectivity only.
3. `origin` is the row's origin when the model was built. After
   `opal_update(parameters =)` it still says `data` or `default`. Is that what users expect?

## Entry paths

| Path | Tested | Result |
| --- | --- | --- |
| New configuration and verbs | synthetic models: quarterly and annual, July start, 1 and 3 fleets, 0 to 3 indices | clean, except S2, S3, S5 |
| `opal_from_legacy()` | opal_baseline, io_yft, opakapaka, wcpo_bet | clean, except S1 |
| `init_from()` | used as the independent check of keys and values | clean |
| Data list, no record | with and without `cfg` | B1 |
| `opal_read()` of fits saved by `dev` | split, age-based and mirrored models; stored OSA tables plot | S4 |
| Bundled 0.2.0 fit | `opaka_quickstart_fit.rds`, with and without `cfg` | clean |
| `opal_from_fit()` | through the bundled fit and spec tests only | clean |
| `opal_update()` | `map` and `bounds`; `data` drops the record | nit 3 |
| Sandbox converters | searched `shared`, `case-studies`, `simulations`, `tests` | no use of the changed functions |

## Caller sweep

| Changed | Readers | Verdict |
| --- | --- | --- |
| `opal_estimates()` columns and rows | tests; no article or `dev/` script | tests filter on selectivity |
| `metrics$at_bounds$label` | fit warning, MCMC warning, progress line, `summary()` | fine; tables without `label` still work |
| `.opal_sel_labels()` | `opal_compare()`, `.opal_label_at_bounds()` | fine |
| `.opal_sel_context()$slot` (age names) | setup messages, verbs, import message, `summary(cfg)` | messages only; the verbs match both names |
| OSA `dataset`, `year`, `season`, `time` | SDNR and residual plots; `dev/vignettes/bet.qmd` matches `^(LF\|WF) ` | fine |
| `.opal_composition_rows()$step` | `opal_osa()`, `plot_composition()` | fine |
| `x$configuration$setup` | plots, start messages, `opal_update()` | fine; not part of the identity |
| `opal_setup()$names` | `opal_obj()` | fine |

## Checked and clean

* **Keys, estimates and SEs.** My own check moves each estimate, maps it back with
  `init_from()`, and takes the slope numerically and the SE from the covariance. No
  mismatch in 13 fits: selectivity by length and age, q, dispersion, B0, steepness,
  creep, initial F, initial and recruitment deviations, multipliers, and von
  Bertalanffy, Richards and cessation growth. Double normal and double Richards
  slots were not in it. SEs were NaN, so not compared, in several of the
  barely optimised fits.
* **Maps.** Reordered levels, NA, sharing across versions and random blocks.
* **`at_bound`** equals `metrics$at_bounds`; without a check it comes from the
  `sdreport`; with neither it is `NA`.
* **Random effects**: SEs are the prediction SEs, larger than those that ignore the
  uncertainty of the fixed effects.
* **Unchanged against `dev`** (exact, one configured and one data-list model): engine
  inputs, identity, objective, gradient, and for the data-list model also the OSA,
  catchability, summary, comparison and composition outputs.
* **Record size**: 2510 bytes serialised for io_yft, in a 1.73 MB fit.
* **Speed**: `opal_estimates(sdreport = FALSE)` 0.05 s on io_yft (310 estimates).
* **Figures** viewed: OSA residuals and length composition strips, quarterly model.
* `merge-tree` with `upstream/dev` is clean.

## Tests

* `devtools::test()` at `64ce3276` with no environment variables: `outputs-by-name`,
  `selectivity-units`, `opal-setup-catalogue` and the eight `spec-348` files all pass,
  with no skips and one expected "fit check failed" warning.
* No existing test catches B1 or S1 to S5. S2 and S3 are asserted as they are.
* Mutations of the code:

| Mutation | Caught by |
| --- | --- |
| map levels in order of appearance | `selectivity-units` (not by the spec tests) |
| random SEs reversed | `spec-348-random` |
| `at_bound` without the gradient | `spec-348-bounds` |
| `B0` unit always given | `spec-348-estimates` |
| `shared` always NA | `spec-348-random` |
| index name instead of version | `spec-348-names` |
| OSA year = model year | not by the spec tests; `outputs-by-name` asserts it (read, not run) |
| one origin per block | not by the spec tests (nit 8); the `outputs-by-name` run was stopped at 280 s |

* The changed assertions in `test-selectivity-units.R` are the accepted ones; I found no
  weakened assertion.

## Not checked

The full suite, `R CMD check`, the memory and timing benchmarks, the re-rendered
articles, Windows and macOS, weight composition panels (only the `WF` dataset names
were seen), and MCMC sampling (the at-bounds code was read only).

## Appendix: helpers for the snippets

Messages and warnings are muffled in my runs.

```r
mkdat <- function(fleets=c("LL1","PS2","TR3"), years=2000:2007, seasons=1:4, idx=c("cpueB","cpueA"), idxfleet=c("LL1","PS2"), wt=FALSE, scale=1){
  set.seed(1)
  g <- expand.grid(season=seasons, year=years)
  annual <- length(seasons)==1
  tm <- function(n) if (annual) data.frame(year=g$year) else g[,c("year","season")]
  catch <- do.call(rbind, lapply(fleets, function(f) cbind(fleet=f, tm(), value=scale*runif(nrow(g),50,150), units="t")))
  ind <- do.call(rbind, lapply(seq_along(idx), function(i) cbind(index=idx[i], fleet=idxfleet[i], tm(), value=exp(rnorm(nrow(g),0,.15)), cv=0.2)))
  comp <- do.call(rbind, lapply(fleets, function(f) do.call(rbind, lapply(seq(2,nrow(g),by=3), function(k) {
    lo <- seq(20,95,5); p <- dnorm(lo+2.5, 55+5*match(f,fleets), 12);
    cbind(fleet=f, type="length", tm()[rep(k,length(lo)),,drop=FALSE], bin_lower=lo, bin_upper=lo+5, count=as.vector(rmultinom(1,100,p)), bin_units="cm") }))))
  rownames(comp) <- NULL
  if (wt) { lo <- seq(1,15,1); w <- do.call(rbind, lapply(seq(3,nrow(g),by=5), function(k) cbind(fleet=fleets[2], type="weight", tm()[rep(k,length(lo)),,drop=FALSE], bin_lower=lo, bin_upper=lo+1, count=as.vector(rmultinom(1,80,dnorm(lo,5,3))), bin_units="kg")))
    comp <- rbind(comp,w) }
  fl <- data.frame(fleet=fleets, label=paste("Fleet", fleets))
  opal_data(fleets=NULL, catch=catch, indices=ind, compositions=comp)
}
mkcfg <- function(dat, dt=0.25, ...) {
  bio <- biology(natural_mortality=0.4, growth=c(L1=20,L2=90,k=0.3,A1=0.5,A2=6), growth_cv=0.12, maturity=c(length_50=50,length_95=65), length_weight=c(a=2e-5,b=2.95), steepness=0.8)
  opal_config(dat, dt=dt, catch_method="harvest_rate", biology=bio, ...)
}
# a fit at a given point, no optimisation unless iter>0
fakefit <- function(x, iter=0, jitter=0) {
  o <- opal_rtmb(x); p <- o$par
  if (jitter) { set.seed(3); p <- p + rnorm(length(p),0,jitter) }
  if (iter) { b <- x$bounds; if (is.null(b)) b <- opal_build(x)$bounds
    r <- nlminb(p, o$fn, o$gr, control=list(iter.max=iter,eval.max=2*iter), lower=b$lower, upper=b$upper); p <- r$par }
  names(p) <- names(o$par)
  opal_attach_fit(x, list(par=p, objective=as.numeric(o$fn(p)), convergence=0L), check=FALSE)
}
```

---

# Fix check: `984a250c`

Diff `64ce3276..984a250c`, rulings 25 to 31.

**No-go at this head, narrowly: two small should-fix (F1, F2) and one nit. Nothing is
blocking, and every finding of the review is fixed as ruled.** Both should-fix come from
the fixes themselves.

## Open

### F1. An unchanged fit can fail with an error whose advice does not work (verified; new)

`R/opal-estimates.R:128`. With `sdreport = NULL`, `opal_estimates()` calls
`RTMB::sdreport(opal_rtmb(fit))`, which uses the cached objective's `last.par.best`, not
the fit's estimates. After a user has evaluated a better point through `opal_rtmb(fit)`
(easy with a fit that stopped early), the new check of nit 1 rejects opal's own `sdreport`.

```r
f <- opal_fit(x, control = list(iter.max = 25, eval.max = 40))
o <- opal_rtmb(f); nlminb(f$fit$opt$par, o$fn, o$gr, control = list(iter.max = 30))  # 1093.02 -> 1091.19
opal_estimates(f)
```

| Head | Result |
| --- | --- |
| `8b4e0ba8` | SEs of the other point, no message (`B0` 236.8 instead of 252.7) |
| `984a250c` | `estimates_argument`: "leave it NULL, or give RTMB::sdreport(opal_rtmb(fit))" |

`sdreport` was `NULL`, and the other remedy gives the same error. Fix: compute it with
`RTMB::sdreport(opal_rtmb(fit), par.fixed = opt$par)`, and name that call in the message.
A supplied `sdreport` made that way is accepted and gives the right SEs.
`opal_fit()` (0, 1 and 3 Newton steps, converged and stopped early) and
`opal_profile()` do not trigger it.

### F2. Removing the width-guard tests lost the only test of one message (verified)

`R/opal-selectivity-units.R:335`: "the curve never reaches 95% within the grid" is still
used by `opal_setup()`. The two removed tests and the removed half of N3 were the only
ones that asserted it. With the text replaced by "XX", `selectivity-units`,
`opal-setup` and `spec-348-age` pass. Fix: one `expect_match()` in "width findings
use the right wording", whose first case already gives this message.

The rest of what they covered is still tested: the finding for a fixed `l50` with an
estimated width, the wording of the other shapes, and the message from `opal_setup()`.
The loop over versions belonged to the removed function.

### Nit F3

* The comment at `R/opal-selectivity-units.R:290` still says "shared by `opal_setup()`
  and `opal_estimates()`".
* Without a record, a `cfg` with the same number of indices or fleets in another order, or
  with other names, is accepted, as ruling 27 allows. The help warns only about the years.

## Findings

Every mutation was run against the 11 new or changed tests in `test-outputs-by-name.R`;
each made exactly one fail, the one meant for it.

| Finding | Status | Own check | Mutation caught |
| --- | --- | --- | --- |
| B1 | fixed | other step, index, fleet or age counts are errors; the right `cfg` or setup, no index, and shared q are accepted | steps, indices, ages: 3 of 3 |
| S1 | fixed | one q and one extra SD for two indices: values and `shared` agree with `init_from()`; also a data-list fit with `cfg` | `recycled` off; `also` off |
| S2 | fixed | `cm/yr`; `NA` without length units | `1/yr` |
| S3 | fixed | all 6 step lengths by 12 start months: the year is that of the step's last month, and only steps that cross a year end change. July annual model: samples of 2000, 2003, 2006 show those years in OSA and strips (figure viewed) | start year |
| S4 | fixed | `version` `NA`, label `cpueB:catchability`, `shared` `cpueA:catchability` | index name as version |
| S5 | fixed | unit lost after scaling fecundity or changing one cell by 0.1%; kept for SD growth, cessation, Richards, age maturity and a weight vector | comparison off |
| S6 | fixed | draft and notes read against the head | not applicable |
| Nit 1 | fixed, but F1 | another point is an error | check off |
| Nit 2 | fixed | help | not applicable |
| Nit 3 | fixed | engine rows with and without `cfg`; an intact mirror, one with its shared `l50` fixed, and one with all selectivity fixed keep their names | `cfg` names used |
| Nit 4 | fixed | error names both fleets; numbers and unambiguous names work | check off |
| Nit 5 | fixed | no callers left; see F2 | see F2 |
| Nit 6 | fixed | read | not applicable |
| Nit 7 | fixed for the residual panels | index, then fleet order; stored OSA tables of `dev` still plot | order off |
| Nit 8 | fixed | test added | first origin for all |

In S5, changing `length_weight_a` but not fecundity also gives no unit. That is the
safe side: the stored fecundity is then not the model's weight.

## Other checks

* `B0` of the imported io_yft model has no unit, as before the fixes.
* My oracle (values, SEs, keys, origins) on the new head: no mismatch in three fits
  (recycled q, random deviations, initial deviations).
* Spec tests: only the `growth_rmax` unit changed.
* Run at `984a250c`: the `spec-348` files, `opal-setup-catalogue` and `selectivity-units`,
  0 failures, 0 skips.
* `merge-tree` with `upstream/dev` (`b2fa93c0`) is clean.

Not repeated: the full suite, extended tests, `R CMD check` and memory cases (the
worker's runs). Not run: MCMC sampling, Windows and macOS.

---

# Second fix check: `a2352e67`

Only the diff `984a250c..a2352e67`. **Go.** F1 to F3 are fixed; one optional nit is open.

* **F1 fixed.** I moved the cached objective to a better point (largest change in a
  parameter 0.60 with fixed effects only, 1.01 with random deviations).
  `opal_estimates(fit)` then gives the same table as a fresh objective evaluated at the
  fit's estimates, in both models. An `sdreport` made with the call that the
  message names is accepted and gives the same table; one made at the other point is still an
  error. Mutation: without `par.fixed` the new test fails.
* **Runtime state.** `last.par.best` and `value.best` are as before the call, and the
  objective and gradient at the estimates are unchanged. `last.par` is not restored (nit below).
  Mutation: without the line that restores `last.par.best` the new test still
  passes, because TMB replaces the best point only when it finds a lower value. The line is
  a harmless safeguard.
* **F2 fixed.** With the text replaced by "XX", `selectivity-units` now fails in the
  intended test.
* **F3 fixed.** Comment and help read; the `.Rd` matches.
* `outputs-by-name` and `selectivity-units` pass at this head, with no skips. No other test
  file was run.

Open nit (optional, not from this diff): `opal_estimates()` leaves `last.par` at the fit's
estimates, so a user's own `opal_rtmb(fit)$report()` without arguments then reports
the fit and not the point the user evaluated last. `8b4e0ba8` does the same. Restoring
`last.par` beside the other two would avoid it.

---

# Fix check 3: `fd7f458c` (Gemini round)

Only the commit on `a2352e67`, against rulings 32 to 39. **Go.** No blocking or should-fix
finding; three optional nits.

**Correction to the two checks above.** The model I called "random deviations" there
(`f40`) has fixed effects only. I repeated both checks on a model that does have random
recruitment deviations (`f41`), and the conclusions hold: at `a2352e67` the table after a
better point was evaluated equals the fresh one (largest relative difference in an SE
8e-10; the point had moved by up to 0.92), and at `fd7f458c` my oracle finds no mismatch in
its 51 rows.

## Nits (optional)

1. **Two lines have no test.** Mutations that `test-outputs-by-name.R` does not catch: the table-unit
   bounds in `opal_mcmc()`'s warning (`R/opal-mcmc.R:145`, `table_bounds = NULL`), and the
   start from `fit$fit$last_par_best` (`R/opal-estimates.R`, line removed). Without the second
   the tested models reach the same modes, so it is a safeguard. MCMC sampling was not run.
2. **Import of a data list that still counts a removed index.** Drop the rows of one of
   Opakapaka's two indices but keep `n_index = 2` and both q values, then import: the data-list
   fit refuses that `cfg` ("1 indices in `cfg`, 2 in the fit"). By reading, `a2352e67` does too, and
   `opal_setup()` rejects the same configuration. With the full configuration the fit
   is accepted.
3. The `io_yft` helper keeps the starting values in `fit$fit$parameters`, and
   `opal_catchability()` fails on it. Its comment says it is only for outputs that need no
   model; it could also say that `fit$fit$parameters` is not the optimum.

## 1. Rulings

| Ruling | Result |
| --- | --- |
| 32, K multiplier ages | met: names from the engine's ages, other ages refused |
| 33, `cfg` checks | met: see point 2 |
| 34, double years | met |
| 35, duplicate labels | met: `Long (LL1)`, `Long (PS2)`, `Purse`, in OSA too; the error lists ids and labels |
| 36, `fishery` numbers | met: 0, 1.5, 99, `NA`, empty are errors, for a legacy fit also 9, 1.5 and empty |
| S3, S4 | met (read) |
| 37, tests | met: `test-outputs-by-name.R` 63 s here for 44 tests; see point 4 |
| 38, `sdreport` | met: see point 3 |
| 39, bounds | met: `PS2:l50 (par_sel[2]) at its upper bound (52 cm, engine value -0.336067)`; `metrics$at_bounds` stays on the engine scale |
| N1 to N4 | met: two strip lines unless a fleet and time has several samples, legacy panels unchanged; `NA` SEs; versions in use; catalogue test |

## 2. No fit is refused its own configuration

`opal_estimates(fit, cfg)` was accepted for each of these, and where it applies also with the
record dropped:

| Fit | Cases |
| --- | --- |
| K multipliers (io_yft import) | all fixed (as supplied), partly fixed (8 rows, ages 0.75 to 2.5), all estimated, ages stored as double |
| Data carry `k_mult_ages`, multipliers absent or empty | cannot be fitted: the engine stops with "must have the same length", as data list and as import. `k_mult_ages = integer()` is accepted |
| Synthetic configurations | annual, half-year, quarterly and monthly steps; January start, and July start except annual, which this engine does not run with annual data; an `opal_setup()` or `init_from()` result as `cfg` |
| Observations removed | first rows, a whole index, the first block of a split q, every index row |
| Split q | by blocks and by seasons; the unsplit `cfg` is refused |
| Imports | opakapaka, baseline and io_yft, as data-list fit and as configured fit; wcpo_bet, configured fit only; `min_age` missing or 0; no `n_index`; `ts` as double |
| Stored | five fits saved by `dev`, the bundled fit |

## 3. `sdreport` and state

Fits with random deviations: `f41`, a data-list model at its start and fitted, and
Opakapaka. The cached objective was evaluated at 8 random points up to
sd 0.3 (6 points up to sd 0.05 for Opakapaka, whose run hit my time limit) before each call:

* `sdreport = NULL`: the same SEs as a fresh objective.
* A user's `sdreport(opal_rtmb(fit), par.fixed = fit$fit$opt$par)` is always accepted. Its modes
  differ by at most 4e-9 (relative), far inside the 1e-6 tolerance.
* All six stored points (`last.par` and the others) are identical before and after. This also
  closes the nit of the second check.
* A saved and reread fit gives the same SEs (not reached for Opakapaka).

## 4. Moved tests

No assertion is lost. Those that moved have an equivalent on the small model, and the
at-bound test is stronger: it now has a parameter that is held. For the outputs
that the remaining `io_yft` tests use (`opal_estimates()` with and without `cfg`, `summary()`'s
bounds, labels, the record) the hand-made object gives the same as one from `opal_attach_fit()`
with the same optimum.

Mutations, run against `test-outputs-by-name.R`: 16 of 18 caught (the other two are nit 1). They
cover the multiplier names and `cfg` check, `min_age`, the observation pairs and their
subset rule, recorded versions and settings, the modes, the restored state, `NA` SEs, bounds in
table units, double years, versions in use, fleet numbers, duplicate labels and the strip row.

## 5. Values

Between `a2352e67` and `fd7f458c`, with tolerance 0: identity, estimates tables and catchability
of six stored fits; and, for a new configured fit, the data, bounds, objective, gradient,
optimum, estimates, OSA residuals and composition data. All identical. The only
difference is `NaN` SEs that are now `NA`.

`outputs-by-name`, `plots-configured`, `spec-348-arguments` and `setup-catalogue` pass at
`fd7f458c` (88 tests, 0 failures, 6 skips). Not run: the full suite and `R CMD check`.

---

# Rebase check: `eadefefc` on #297's `e52c3cc4`

**No-go at this head, narrowly: one should-fix (R1), a one-line change and a test.** Nothing of
#348 was lost, and all outputs of today's forms equal those at `fd7f458c`. R1 affects no form that
opal has now; it breaks what #297 prepared for new ones.

## R1. A form with fewer than six slots stops `opal_estimates()` and drops every label (verified)

`R/opal-names.R:180-196`, `.opal_element_names()`. It loops over all columns of `par_sel` (always six)
and reads `tab$kind[j]` for each. With fewer rows in the slot table, `kind` is `NA`, and
`if (.opal_sel_kinds[[NA]]$unit)` stops. No literal 6 appears, so #297's guard test cannot see it.

Input: a fitted model with three logistic fleets, a two-slot form registered with
`code = 4L`, and `sel_type_f[1]` set to 4 (object sealed again). Registering `logistic` itself with only
its two used slots gives the same.

| | `e52c3cc4` | `eadefefc` |
| --- | --- | --- |
| `opal_estimates(fit)` | `LL1:toy_loc`, `LL1:toy_width`, other fleets named | unclassed error "argument is of length zero" |
| names in bounds messages, `summary()`, `opal_compare()` | selectivity named | none, not even `B0`, and no message |

Today it needs such a registration by hand: a form without a 0.2.0 code stops earlier, clearly (see point 2).

Fix (tried): `if (is.null(tab) || is.null(grid) || j[i] > nrow(tab))` in that loop. Both cases above then
give the right names, table bounds included. Add a test with a two-slot form.

## 1. The rebase

* I compared the added and removed lines of the two versions in `R/`, `dev/` and `man/`. The differences are the
  registry accessor (`.opal_form_slots(quantity, form)`) in place of the old table, the age names moved into the
  registry's slot table and into #297's `check` and `derived` functions, and wording in `form()`'s help. Nothing is lost.
* The changes to `test-selectivity-units.R`, `dev/` and the spec tests are the same as before.
  `test-outputs-by-name.R` differs only by the two new tests' lines and a comment.
* The removed width guard had no caller in `R/`. #297's B2 (a form without a location slot) is
  still covered where the message is issued: `test-form-registry.R` checks `opal_setup()`.
  `opal_estimates()` issues no width message, and names a six-slot form without a location slot correctly.
* The removed age-check block is now the check for every `cfg`, not only for age selectivity (ruling 33b).

## 2. Registry use

* No use of `.opal_selectivity_slots`, `.opal_sel_slot_kinds` or the two removed helpers is left. I found no second list of forms or slots
  in #348's code.
* `.opal_check_logistic()` and `.opal_check_double_richards()` pass their own form name to
  `.opal_slot_display()`. That is right for the forms that use them; a new form that reuses
  one of these checks for age selectivity would show the length name in that message. Not worth a change now.
* A toy form without a 0.2.0 code: a `cfg` that has it is `estimates_config` ("not available on this engine"), and
  `opal_setup()` refuses it. A fit whose code no registered form has gives the engine's rows for selectivity and keeps the other names.

## 3. Outputs against `fd7f458c`

Five configured models, each built and fitted with both versions: length selectivity; q split by blocks; age selectivity; double normal;
age-based double Richards. Compared with tolerance 0: setup and fit messages, objective,
estimates, data, map, bounds, record, identity, `opal_estimates()` with and without `cfg`, labels,
`at_bounds`, `summary()`, OSA table, catchability and composition data. All identical. No parameter
was at a bound in these five.

## 4. New tests

With `table_bounds = NULL` in `opal_mcmc()`, and without the start from `last_par_best`,
`test-outputs-by-name.R` fails each time in the one intended test. Both gaps of nit 1 in fix check 3 are closed.

Run at `eadefefc`: `form-registry`, `selectivity-units`, `outputs-by-name`, the `spec-348` files and
`setup-catalogue`: 177 tests, 0 failures, 0 skips.

## 5. `pr-draft.md`

True as far as I can check without repeating the runs: what changes, the order (#297 first), the tests, the two
removed helpers and the 123 test files. The suite, `R CMD check` and memory numbers are the worker's and I did not check
them. After R1 is fixed the head it names changes.
