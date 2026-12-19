# #347 round-2 review (Opus stand-in for the Gemini round)

Branch `347-setup-start-messages` (fork) at `e7bb9934`, base upstream `dev`
`b69f483b`. Scope: `git diff b69f483b...e7bb9934` and its callers. R 4.6.2,
opal installed from the branch (`/opt/renv46`) and from the base
(separate library) for the A/B checks. Probe scripts were run with
`NOT_CRAN=true` and the test helpers sourced
(`testthat::source_test_helpers()`).

Counts: blocking 0, should-fix 2, nit 5, design questions 1.

Written before reading `review.md`; overlap noted afterwards: S1 is new (the
earlier N3 is the origin *wording*, not a stale origin); N-e (was drafted as
S2) is downgraded to a doc nit because the earlier review records the
random-effects path as unchanged by decision 6.

## Should-fix

### S1. The B0 origin is stale after `opal_update(parameters = )`, so `opal_profile()` (and any parameter edit of a built object) misattributes B0 (verified)

`R/opal-object.R:421-424` stores `configuration$setup$b0_origin` once, from
the configuration. `opal_update()` (`R/opal-lifecycle.R:49`) drops
`configuration$setup` only when `data` changes; a `parameters` change keeps
it. `.opal_start_findings()` (`R/opal-object.R:686-697`) then prints the
configuration's origin next to a B0 value that came from somewhere else.
`opal_profile()` builds every point with `opal_update(x, parameters = p)`,
so a profile over `log_B0` reaching a non-finite start records the wrong
cause in its table:

```r
cfg <- setup_legacy_config("opakapaka")
cfg$parameters$origin[cfg$parameters$parameter == "B0"] <- "data"   # as opal_config() writes it
fit <- opal_fit(opal_obj(setup_quiet(cfg)))
pr <- opal_profile(fit, "log_B0", values = c(0, fit$fit$parameters$log_B0))
cat(pr$derived$profile$result$table$error[1])
```
```
Initial objective or gradient is not finite.
Not finite at the start: lp_cpue (82 of 82 values), lp_lf (81 of 82 values).
The catches first exceed the vulnerable biomass in step 1 (model year 1949): the fleets' harvest rates sum to 169 ('fleet_2' 110 and 'fleet_1' 55).
B0 starts at 1 (derived from the data by opal's default).
```

B0 = 1 is the profile value, not a data-derived default. The same with a
direct `opal_update()` of an io_yft default-preset object (`log_B0` lowered
by `log(20)`): `b0_origin kept: data` and "B0 starts at 750570 (derived from
the data by opal's default)". With the bundled legacy import the label
reads "the preset's value, e.g. the 0.2.0 parameters of an import" instead,
equally wrong. The line's purpose (#347) is to point the user at where the
start came from, so a wrong origin sends them to the wrong fix
(`parameter_values()` on a configuration that never had that value).

Fix: in `opal_update()`, when `parameters` is supplied, set
`x$configuration$setup$b0_origin <- NA_character_` (the line then prints the
value without an origin), or store the configuration's B0 `init` next to its
origin and print the origin only when `exp(log_B0[1])` equals it (this also
covers the next case). Test: the profile snippet above, expecting no
"derived from the data" in the error.

Related (same mechanism, less clear-cut, verified): editing
`cfg$parameters$init` directly, the route the `setup_defaults` message
itself recommends ("or by editing cfg$parameters"), leaves `origin = "data"`,
and the start error reports the edited value as "derived from the data by
opal's default". The `init`-comparison fix covers it; otherwise document
that the origin is the table's `origin` column.

### S2. CONFIG-SPEC still says the width guard runs on `opal_estimates()` (verified by reading)

`dev/CONFIG-SPEC.md:1693` ("Fit outputs"): "* The width guard (above) runs
on `opal_estimates()`'s estimated rows." The PR removed that call
(`R/opal-estimates.R:114-116`) and changed §5.12a (line 1737) and the
catalogue row (2489) to "not repeated by `opal_estimates()`", so the spec
now contradicts itself.

```
$ grep -n "width guard" dev/CONFIG-SPEC.md
1693:* The width guard (above) runs on `opal_estimates()`'s estimated rows.
```

Fix: replace the bullet with "The width message is `opal_setup()`'s only
(#347); `opal_estimates()` does not repeat it." (The kept, now uncalled
`.opal_estimates_width_guard()` is the known N-item; not re-reported.)

## Nits

### N-a. The harvest-rate sum is not the engine's penalty test, as the comment claims (verified by reading and on io_yft)

`R/opal-object.R:658-663`: "each fleet's largest harvest rate over the ages;
the engine's penalty tests their sum". The engine (`R/dynamics.R:279-281`)
tests `sum_F = sum(F_f)`, where `hrate_ysfa[f, ] = F_f * sel_fya[f, y, ]`, so
`max_a hrate = F_f * max_a sel`, which is below `F_f` whenever a fleet's
selectivity at age peaks below 1 (length selectivity through the age-length
key). In io_yft (default preset) `range(apply(sel_fya, 1:2, max))` is
`0.964 1`, so the printed sum can understate the penalty's by ~4% and, at
the margin, name a later step or none. On io_yft at B0/20, /8, /6 and /5 the
first step agreed under all three definitions (message sum, `sum_F`, and the
per-age total that makes numbers negative: 137, 183, 201, 218), so this is
wording, not a wrong step. Fix: say "each fleet's largest harvest rate at
age" without claiming it is the penalty's quantity, or divide by
`max(sel_fya[f, y, ])` when the report has it.

### N-b. A non-finite harvest rate is reported as "exceed the vulnerable biomass ... sum to NA ()" (verified, synthetic)

`which(!is.finite(total) | total > 1)` (line 669) also picks a step whose
rates are all NA/NaN; the fleet list is then empty:

```r
h <- array(NA_real_, c(2,1,2,2))
f(list(report = function(p) list(hrate_ysfa = h, lp_cpue = NaN), par = NULL),
  list(parameters = list(log_B0 = log(5)), fit = list()))
```
```
[2] "The catches first exceed the vulnerable biomass in step 1: the fleets' harvest rates sum to NA ()."
```

I could not reach it from a bundled model (setup bounds stop the extreme
inputs I tried: B0 1e-300, 1e300, 0.001), so nit. Fix: for a non-finite
total say "the harvest rates are not finite in step ..." instead of
"exceed".

### N-c. `years =`: "calendar years" in the docs, "model years" in the error (verified)

Roxygen (`R/opal-verbs.R:1083`) and CONFIG-SPEC say `years` are "calendar
years (`cfg$calendar$year`)"; the error says "outside the model years 1-64".
With `year_start_month != 1` the two differ, and `cfg$calendar$year` is the
model year. Use "model years (`cfg$calendar$year`)" throughout, as
`by_devs(years = )` does ("model years in %d-%d"). Cosmetic: `years = 1e10`
prints "`years` 1e+10 outside ...".

### N-d. The end-to-end start-message tests skip in a plain local run (verified)

`test-setup-start-messages.R` without `NOT_CRAN`: 0 failed, 6 of 15 skipped,
including all four `opal_start_not_finite` end-to-end tests and the
integerisation test. The two remaining start tests are the unit tests of
`.opal_start_findings()`. CI sets `NOT_CRAN`, so this is informational; with
`NOT_CRAN=true` all 15 pass.

### N-e. `opal_diagnose()`'s documented non-finite-start result does not hold for random-effect models (verified)

The new roxygen (`R/opal-validation.R:47-51`) says without qualification:
"When the objective or gradient at the start is not finite, the result has
`passes = FALSE`, the check `start_finite` failing and `start` ...". Only the
fixed-effects path is classed (`opal_start_not_finite`); the random-effects
explanation (`R/opal-object.R:614`) is still a plain `stop()`, so
`opal_diagnose()` stops on it:

```r
for (re in c(FALSE, TRUE)) {
  x <- small_opal_object(re); p <- x$parameters; p$log_B0 <- 0
  x2 <- opal_update(x, parameters = p, bounds = NULL)
  d <- tryCatch(opal_diagnose(x2), error = function(e) e)
  ...
}
```
```
== random = FALSE
diagnose returned; passes FALSE
[1] "Not finite at the start: lp_cpue (2 of 2 values)." ...
== random = TRUE
opal_diagnose ERROR: simpleError Initial objective or gradient is not finite: the start evaluation of the random effects (rdev_y) failed, even when retried (...)
```

CONFIG-SPEC's `start_not_finite` row does say "fixed-effects fit ... the
random-effects explanation is unchanged", so the code matches the spec; the
roxygen and `man/opal_diagnose.Rd` do not. A caller looping
`opal_diagnose()` over models, or catching `opal_start_not_finite`, gets an
unclassed error for exactly the random-effect models. The random-effects
path staying as it is is a recorded decision (6), so the fix is the doc:
qualify the roxygen ("of a fixed-effects model; a random-effect start that
fails still stops with its own explanation").

## Design question

### D1. Origin labels describe the table, not the value

Even with S1 fixed, `b0_origin` is a property of the configuration row,
while the line reports the start value of the runtime. For stage 1b's
`init_from()` / refit paths (rows written by `init_from()` get
`origin = "user"`, printed as "set with parameter_values() or priors()",
although the values came from a fit), consider an origin value for
"from a fit" (`init_from`) in §5.12 so the message can say so.

## Checked and clean

* **No objective changes on any bundled model** (A/B, base vs branch,
  `opal_build()` objective to 10 significant digits): `opal_baseline`
  4087.164083, `opakapaka` 67665.47223, `io_yft` 14920.56936,
  `io_yft` default preset (`opal_config(io_yft_obs, dt = 0.25, ...)`)
  18391.85131, and the same three as 0.2.0 objects without a configuration,
  identical. `wcpo_bet` fails on both base and branch with
  `object 'len_lower' not found` in the test helper's legacy sources
  (pre-existing, not this PR: `wcpo_bet` is the raw MFCL inputs, not buildable as
  bundled; see `../../issue-draft-36-wcpo-bet-raw-inputs.md`). Setup messages differ only by the intended
  removal of `setup_composition_n` on `opal_baseline` (its own
  `var_adjust` 10000-40000).
* **Other entry paths**: a 0.2.0 object (`opal_obj(data, parameters)`, no
  configuration) gets "step 1" and "fleet 2" labels and no origin; `x = NULL`
  and parameters without `log_B0` give `character(0)` (no error replacing
  the start error); `.opal_plot_meta()` returns NULL safely for objects
  without `configuration$setup`; stored objects without `b0_origin` print no
  origin. `opal_update(data = )` drops `setup` (and the origin) as before.
* **Sub-annual dt**: io_yft dt = 0.25 labels "step 137 (model year 1986, step
  1 of 4)", matching `(1986 - 1952) * 4 + 1`.
* **Two samples in one step**: on base the same input fails in setup with an
  unclassed "Long composition edges must be finite, increasing and
  contiguous."; the branch's `setup_composition_samples` replaces it, so
  the new check refuses nothing base accepted.
* **`years` / `step_in_year` edge values**: NA, `NA_real_`, Inf, "2", 0 and
  out-of-range values are `opal_verb_value`; a mismatched `init` length is
  the existing length error; `initial_deviation` is refused; deviation rows
  of other quantities (`by_devs()`, `process_error()`) are written with
  `index = steps`, so `years` selects them correctly.
* **Readers of changed messages**: no test, vignette, README or sandbox
  script matches the old `"^Initial objective ... finite\\.$"` text or the
  unclassed integerisation message; the multi-line start error lands in
  `opal_profile()` / `opal_grid()` / multistart `error` columns as text
  (shown above, readable).
* **Windows/macOS formatting**: the diff adds no non-ASCII characters
  (`grep -P '[^\x00-\x7F]'` empty); quotes are ASCII `'`; `\r` is only an
  internal paste key. No `sQuote()`/`dQuote()` (locale-dependent) in new
  messages.
* **The alternative multinomial runtime** in `.opal_start_findings()` is
  built without the runtime cache (`.opal_obj_make_runtime()` caches
  nothing), so it evicts nothing.
* **Roxygen output** is current (`roxygen2::roxygenise(roclets = "rd")` on a
  copy: no diff).
* **Tests**: `test-setup-start-messages.R` (15), `test-opal-setup-catalogue.R`
  (4), `test-random-effect-validation.R` (24), `test-runtime-cache.R` (12),
  `test-selectivity-units.R` (22): all pass with `NOT_CRAN=true`.

## Fix check: fork `tmp-347-round2` at `db77548a` (on `e7bb9934`)

Verdict: **not ready, one item open.** The direct-edit case of S1 is still
wrong. Everything else is resolved and verified.

| Item | Status | Evidence |
| --- | --- | --- |
| S1, `opal_update(parameters = )` | fixed | io_yft default preset, `log_B0 - log(20)`: "B0 starts at 750570." (no origin) |
| S1, `opal_profile()` | fixed | opakapaka (origin set to `"data"`), profile at `log_B0 = 0`: table error ends "B0 starts at 1." |
| S1, unchanged start keeps its origin | yes | io_yft, rdev -5: "B0 starts at 15011400 (derived from the data by opal's default)."; opakapaka import: "(the preset's value, ...)" |
| S1, `parameter_values()` | correct | "B0 starts at 750570 (set with parameter_values() or priors())." |
| **S1, direct `cfg$parameters$init` edit** | **open** | `c1$parameters$init[pb] <- init / 20`: "B0 starts at 750570 (derived from the data by opal's default)." |
| Setup record size | small | `object.size(x$configuration$setup)` 4896 bytes, including `b0_origin = "data"` and `b0_init = 15011402` (one character and one double added) |
| S2 (CONFIG-SPEC:1693) | fixed | now "The width message is `opal_setup()`'s only (#347) ..."; `grep "width guard" dev/CONFIG-SPEC.md` is empty |
| N-a (penalty wording) | fixed | comment now "close to ... exact where each selectivity peaks at 1" |
| N-b (non-finite rates) | fixed | the synthetic all-NA case gives "The harvest rates are not finite in step 1." |
| N-c ("calendar" vs "model" years) | fixed | roxygen and CONFIG-SPEC now say "model years" (`1e+10` formatting left alone, fine) |
| N-d (skips in plain run) | informational | unchanged, as expected |
| N-e (`opal_diagnose()` doc) | fixed | roxygen and `man/opal_diagnose.Rd` qualified for fixed effects |

Why the direct edit is still open: `b0_init` is read from the configuration
that reaches `opal_obj()`, which is already the edited table. The start
therefore equals the recorded init, and the stale `origin = "data"` is
printed. My S1 text said the `init` comparison "covers it"; it does not,
because the comparison needs the value the origin describes, not the
table's current value. That route is the one the `setup_defaults` message
recommends ("or by editing cfg$parameters"). Smallest fixes:

* reword the origin as the table's record, which is then always true:
  `B0 starts at 750570 (its parameters row has origin "data": derived from the data by opal's default).`; or
* compare with the data-derived default where the origin is `"data"` (the
  value `opal_config()` writes) and drop the origin when they differ.

Either takes a one-line test with `cfg$parameters$init[...] <- init / 20`.
If the project lead accepts the table-origin reading as intended, this
becomes a nit and the branch is ready.

Mutation checks (each fix reverted on a copy, branch tests with
`NOT_CRAN=true`):
* removing the `origin <- NULL` line: 2 expectations fail, in "the B0
  origin is not printed once the start has been changed";
* `if (is.finite(total...))` -> `if (TRUE)`: "a harvest rate that is not
  finite is not called an excess" fails.

Tests: `test-setup-start-messages.R` 17 of 17 pass with `NOT_CRAN=true`.
Full suite, plain run (`NOT_CRAN` unset, `OPAL_SOURCE_ROOT` set): 0 failed,
0 errors, 64 skipped, 1309 tests. `roxygenise(roclets = "rd")` on a copy
gives no diff.

## Final check: fork `tmp-347-round2` at `c32965f4` (fast-forward on `db77548a`)

Verdict: **ready.** S1's direct-edit case is resolved with option (a), as
ruled: the origin is now worded as the parameters row's record.

Wording per origin (`.opal_start_findings()` with `b0_init` equal to the
start):

```
data     B0 starts at 250 (its parameters row has origin "data": the data-derived default unless the row was edited).
default  B0 starts at 250 (its parameters row has origin "default": opal's default unless the row was edited).
preset   B0 starts at 250 (its parameters row has origin "preset": the preset's value, e.g. the 0.2.0 parameters of an import, unless the row was edited).
user     B0 starts at 250 (its parameters row has origin "user": set with parameter_values() or priors()).
other    B0 starts at 250 (origin "other").
NA       B0 starts at 250.
changed  B0 starts at 1.            (b0_init 250: the origin is dropped)
```

End to end (io_yft default preset unless noted):
* `parameter_values()`: "(its parameters row has origin "user": set with parameter_values() or priors())".
* Direct `cfg$parameters$init` edit: "(its parameters row has origin "data": the data-derived default unless the row was edited)". This is now true as worded.
* `opal_profile()` at `log_B0 = 0`: "B0 starts at 1." (no origin).
* Untouched starts keep their origin (opakapaka "preset", io_yft "data").

Mutation: reverting the `data` wording to "(derived from the data by
opal's default)" fails 3 expectations in 2 tests, including the new
direct-edit expectation.

Nits, not blocking:
* An unknown origin still prints the old short form `(origin "x")`, not
  the "its parameters row has origin" form.
* `user` has no "unless the row was edited". It is also the origin of
  rows `init_from()` writes (D1).

Tests: `test-setup-start-messages.R` 17 of 17 with `NOT_CRAN=true`. Full
suite in a plain run (`NOT_CRAN` unset): 0 failed, 0 errors, 64 skipped,
1309 tests. No R, spec or Rd text still carries the old wording.
