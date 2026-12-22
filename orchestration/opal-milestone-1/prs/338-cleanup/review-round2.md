# Review round 2: #338 milestone 1 cleanup (fork `338-milestone-1-cleanup`, head dd4c5f7)

Independent review following `gemini-review-prompt.md`. Base `upstream/dev`
(merge base of the branch). R 4.6.2 from `install-r-opal-fast.sh`, the
checkout loaded with `devtools::load_all()`. Reproduction scripts were run in
the session scratchpad; the inputs are given in each finding.

Counts: blocking 0, should-fix 3, nit 7, design questions 3.

## Blocking

None.

## Should-fix

### S1. The legacy-fit catch remedy fails for a fit that was optimised with the invalid catch (verified)

`R/opal-validation.R:228-230` (`.opal_catch_remedies["fit"]`), also used by
`.opal_from_fit()` (`R/opal-io.R:227`) and repeated in `?opal_io`
(`R/opal-io.R:248-251`) and the CONFIG-SPEC `data_catch_invalid` row.

The remedy for a legacy `opal_fit`: set the cells in `x$data$catch_obs_ysf`,
`save_opal_fit()`, `opal_read()`. `opal_read()` converts with
`opal_fit_object()` -> `rebuild_opal_object(strict = TRUE)`, which compares the
rebuilt objective with the stored `fit$opt$objective`
(`R/opal-fit.R:1042-1055`). A legacy fit that actually holds `-Inf` (the only
non-finite value a 0.2.x fit can have been fitted with) was optimised with the
fleet treated as having no catch, so a finite replacement changes the
objective and the read stops.

Input: `opaka_quickstart_inputs()$data` with the third positive catch cell
(`[3, 1, 1]`) set to `-Inf`; `MakeADFun(cmb(opal_model, data), ...)`;
`opt` at `obj$par`; `fit <- opal_fit(data, obj, opt)`; `save_opal_fit(fit, f)`;
then exactly the remedy: `fit$data$catch_obs_ysf[3, 1, 1] <- 0`,
`save_opal_fit(fit, f, overwrite = TRUE)`, `opal_read(f)` ->
`Rebuilt objective (67696.70333) differs from saved objective (67668.38643).`

The test of the route (`test-cleanup-338.R`, "the catch remedy names a route
that works", S2) passes only because it puts back the *original* finite value,
so the objective is unchanged; with the helper fixture the objective is also
insensitive to the cell (I checked: same value with `-Inf` and 0), so even a
different value would not expose it.

Suggested fix: for a legacy fit, give a route that does not keep the stale
optimum, e.g. "rebuild it unfitted with `opal_obj(x$data, x$parameters, x$map,
random = x$random, ...)` after correcting the cells, and refit", or strip
`x$fit` before saving if the legacy reader supports that. Make the test use a
fit whose objective depends on the cell (opakapaka data) and a value other than
the original.

### S2. `opal_update(x, data = )` raises `opal_obj_index_q_length` from default parameters it is about to discard (verified)

`R/opal-lifecycle.R:57-60`. The q check runs on `x$parameters` before the
block at lines 66-70 resets parameters whose origin is `"default"` (they are
re-resolved from the new data at build). So a change of index count on an
object built with default parameters fails, although dev accepts it and the
object builds.

Input: `x <- opal_build(opal_obj(opal_baseline_data, model = "baseline"))`
(origin `"default"`, `log_cpue_q` length 4); `d <- x$data`;
`d$cpue_data <- d$cpue_data[d$cpue_data$index == 1, ]; d$n_index <- 1L`;
`opal_update(x, data = d)` -> `opal_obj_index_q_length`: "`parameters$log_cpue_q`
has length 4 but `data$n_index` is 1". `opal_build(opal_obj(d, model =
"baseline"))` and `opal_build(opal_update(x, data = d, parameters = NULL))`
both succeed.

Suggested fix: move the check after the parameter/map reset and skip it when
`x$parameters` is `NULL` (or check only when `parameters` was supplied or its
origin is `"supplied"`). Add the default-origin case as a valid-neighbour test.

### S3. `cpu_models` after a subset run names CPUs of runs that a later full run replaced (verified)

`tests/testthat/helper-benchmark.R:955-962` (`benchmark_updated_metadata()`,
used by `dev/update-benchmark-baseline.R:26`). For a subset run, `runs` is the
whole `measurement_runs` history, which keeps runs from before the last full
run. Those runs no longer measure any row of the baseline.

Input: `full <- benchmark_updated_metadata(list(git_sha = "older", cpu =
"AMD", measurement_runs = list(list(git_sha = "older", cpu = "AMD"))),
list(git_sha = "full", cpu = "Intel"), subset = FALSE)` gives
`cpu_models = "Intel"`; then `benchmark_updated_metadata(full, list(git_sha =
"sub", cpu = "Intel", cases = "opaka_fn"), subset = TRUE)` gives
`cpu_models = c("AMD", "Intel")`, although every row was measured on Intel.
Also, a subset run where no run records `cpu` leaves an earlier `cpu_models`
in place unchanged (it is only overwritten when `cpus` is non-empty).

Suggested fix: take the runs from the last full run onward (the full run is
`previous` itself when it has no history, otherwise the last entry whose
`cases` is NULL), or carry `previous$cpu_models` forward and union in
`run$cpu`. The N5 test covers only the full-run branch.

## Nits

N1. `R/opal-io.R:309-312`: the inert-entry note lists every dropped
unsupported argument as what the inert name "would match", not those it is a
prefix of. `list(intern = TRUE, inter = TRUE, i = 1)` prints "`inter` ... would
match `intern`, `integrate` once that is dropped"; `inter` cannot match
`integrate`. It also says "that" for two arguments. Verified. Fix: list
`resolved[unsupported][startsWith(resolved[unsupported], name)]` per inert
entry.

N2. `R/opal-io.R:337`: the printed recovery snippet calls
`opal:::.opal_stored_model(m)`. It runs (verified for four argument sets), but
user-facing code now depends on an internal name that can be renamed without
notice. An exported predicate, or the inline alias vector as before (now with
the full alias set), would keep the snippet stable.

N3. `R/opal-io.R:331`: a line containing only spaces was left in the
`paste0()` call after `rename,` (trailing whitespace).

N4. `R/opal-validation.R:232`: `.opal_catch_remedy` is defined and never used.
`R/opal-validation.R:681`: `if (g$what == "-Inf") "-Inf" else g$what` is
`g$what`.

N5. `R/opal-lifecycle.R:392-394` (`?opal_update`): says the q length must be 1
or `data$n_index`; `?opal_obj` and CONFIG-SPEC correctly say the engine's
count (`n_index`, or the largest CPUE index when higher). Copy the
`?opal_obj` wording.

N6. CONFIG-SPEC `bounds_layout` row: its Text column gives only the length
message; the order case raises a different message ("The `bounds` are not
ordered like the estimated parameters (...)"), which the row's condition
covers. Add the second text. Also, `opal_grid()` is listed under
**Refusing**, but it records the classed error per scenario and returns an
`opal_grid` with `passes = FALSE` and the message in `error` (verified on
opakapaka with `-Inf`); say so.

N7. `test-spec-338-docs.R:58-68` ("E: the baseline script notes the AMD/Intel
mix and the A/B runner sets the layer"): the `run-benchmark-ab.R` assertion
holds on `dev` already, and the AMD/Intel assertion is a grep of a comment, so
the test does not exercise the metadata behaviour (S3 shows the gap). The
`.opal_read_check_args()` snippet for a legacy fit also assigns
`x <- opal_obj(...)`, overwriting the user's legacy fit `x` it was read from;
`y <- x` first keeps a copy, so it works, but naming the result `obj` would be
kinder.

## Design questions (non-blocking)

D1. The q check runs only on supplied parameters (`opal_obj()`,
`opal_update()`). Default parameters are not checked: `opal_obj(d, model =
"baseline")` with one index builds with a length-4 `log_cpue_q` (verified), and
so does a longer supplied vector in dev. If a longer vector is harmless (extra
elements unused), should the rule reject only shorter vectors, or should
`opal_build()` check resolved defaults too, so both routes agree?

D2. Plots and projections of a legacy `opal_fit` go through `opal_from_fit()`
and so refuse invalid catch, while the same data in an `opal_obj` plot. This
predates the PR (the conversion went through `opal_obj()` before), but the
"inspection keeps working" rule could cover legacy fits by converting with the
catch check deferred to the build.

D3. With the remedy depending on what holds the data, a future stored object
schema (DESIGN §7 forward compatibility) will need the remedy table extended;
keeping `.opal_catch_remedies` keyed by class rather than a string argument
would make that explicit.

## What I checked and found clean

- Every listed refusing path reaches the check: `opal_build()` (before the
  cached-build shortcut), `opal_fit()`, `opal_mcmc()`, `opal_jitter()` /
  `opal_multistart()`, `opal_project()` (via `.opal_projection_input()`),
  `opal_attach_fit()`, `opal_profile()` (once, before any point),
  `opal_read(rebuild = TRUE)` for unbuilt, built and fitted stored objects
  (the explicit check is needed for the built ones, which go to
  `opal_rtmb()`), and legacy fits in `opal_read()` / `opal_from_fit()` /
  `opal_save()`. The inspection paths (`opal_rtmb()`, `opal_report()`,
  `opal_diagnose()`, `opal_check()`, `summary()`, `plot_*()` via
  `.opal_build(catch = FALSE)`, `project_selectivity()`) do not.
- Message split by value: NA/NaN/+Inf and -Inf groups, order, singular and
  plural, five-cell truncation per group; remedy text per holder.
- `max_relative_catch_error`: negative-changes-fleet cells compared with 0.
- Recovery snippets: ran the printed code for `list(p = TRUE, prof = ...)`,
  `list(intern = TRUE, inter = TRUE, i = 1)`, `list(integrate = list(),
  intern = FALSE, ridge = TRUE)` (renamed to `ridge.correct`, kept values),
  `list(ADreport = TRUE, AD = TRUE)` and `list(prof = NULL, profile = ...)`;
  all build an `opal_obj` with the expected `makeadfun_args`. Ambiguous and
  exactly duplicated names keep their earlier errors.
- Rename: `dirichlet_multinomial_saturating` is gone from R, man, dev and
  tests; the reservation, `?weights`, `?opal_data_weights`, the default-preset
  comment, CONFIG-SPEC §5 and §9.5 agree that `dirichlet_multinomial` is the
  saturating form (CompError 2) and the linear form (CompError 1) is
  reserved; the effective-n formulas match the two parameterisations.
- `opal_bounds_layout` for wrong length and wrong order (classed, raised at
  build); `opal_from_legacy()` random flag on a fixed row only.
- Tests fail when their change is reverted: reverting the
  `opal_read(rebuild = TRUE)` check fails `test-spec-338-catch.R:149`
  (built and fitted cases), reverting the negative-changes-fleet comparison
  fails lines 231-232. The new spec files take about 25 s together
  (`_test-times.csv`), none over 11 s.
- Full suite at dd4c5f7: `devtools::test()` with `NOT_CRAN=true` and
  `OPAL_SOURCE_ROOT` set: no failures, 11 skips (benchmark and extended tiers,
  gated by `OPAL_BENCHMARK` / `OPAL_EXTENDED_TESTS`).

## Fix check (fork `tmp-338-round2-fixes` at d8ed699, one commit on dd4c5f7)

Verdict: **ready**.

- **S1 fixed (verified).** The legacy remedy now says the estimates cannot
  be kept, and gives `obj <- opal_obj(x$data, x$parameters, x$map, random =
  x$random, bounds = x$bounds, control = x$control, makeadfun_args =
  x$makeadfun_args, metadata = x$provenance$metadata)` followed by
  `opal_fit(obj)`. I tested it on legacy fits actually optimised with `-Inf`
  (30 nlminb iterations, `opal_fit(data, obj, opt)`, `save_opal_fit()`):
  opakapaka with its map (cell `[3, 1, 1]`), and the small helper model with
  random effects (`rdev_y`). For each I took the snippet from the
  `opal_read()` message, set the cell to 0 and ran the snippet as printed;
  both build an `opal_obj`, and `opal_fit(obj)` converges (opakapaka
  objective 1862.32, against 1847.26 with `-Inf`).
- **S2 fixed (verified).** The check now runs after the default-parameter
  reset; my baseline reproduction updates and builds. Supplied parameters of
  the wrong length are still refused.
- **S3 fixed (verified).** `cpu_models` comes from the previous
  `cpu_models` (or `cpu`) plus the run's CPU for a subset run, and from the
  run alone for a full run. My reproduction gives `"Intel"`. A full run with
  no CPU drops a stale entry.
- **Mutations.** Reverting each of the three fixes to dd4c5f7 makes the new
  tests fail: S1 at `test-cleanup-338.R:97-108`, S3 at 153 and 156, S2 with
  an error at 169.
- **Nits.** N1 is fixed: each inert name now lists only the arguments it is
  a prefix of (`inter` -> `intern`; snippets re-run for the five argument
  sets above, all build). N3, N4, N5 and N6 (the grid wording and the
  second `bounds_layout` text) are fixed. N2 is kept by ruling. N7 is
  unchanged.
- **Small follow-ups (not blocking).** (a) `?opal_io`'s version of the legacy
  remedy leaves out `makeadfun_args` and `metadata`, which the error message
  gives. (b) When the error comes from `opal_read(file)`, the message's `x`
  is the fit returned by `readRDS(file)`, and the message does not say so.
- **Full suite** on d8ed699, which already contains dev 361e3e9 (so the
  merge is the branch itself): `devtools::test()` with `NOT_CRAN=true` and
  `OPAL_SOURCE_ROOT` set gives no failures and 11 skips (benchmark and
  extended tiers).
- **R CMD check** (`R CMD build --no-build-vignettes`, `R CMD check
  --no-manual --ignore-vignettes`, `_R_CHECK_FORCE_SUGGESTS_=false`): 0
  errors, 0 warnings, 2 notes. Neither note comes from #338. One is hidden
  `.git` and `.renvignore`: `.git` is from building out of a git worktree,
  and `.renvignore` is a file already on dev. The other is undefined `head`
  and `tail` in the composition functions, which predates #338 on dev
  (1f80f58); #338 touches neither function.

## Gemini fix check (rebase `tmp-338-rebased` d119a15 on dev 8ee5dd9; fixes `tmp-338-gemini-fixes` f0f92f7)

Verdict: **not ready, one should-fix (F1, a few lines)**. Every triaged item
is fixed and tested; F1 is a regression the DQ3 fix introduces.

### Rebase

`git range-diff` against d8ed699: every #338 commit is unchanged except
7710955 -> 9c58dfd, the one with the conflict. In `.opal_model_input()`
(`R/plots.R`), #342's `meta <- .opal_plot_meta(data)` and its `meta` return
are kept, and the build is `.opal_build(data, catch = FALSE)`. d119a15 adds a
test, which I read: it stores a configured object with `-Inf` catch and a
build record of the `-Inf` data, and checks that `opal_build()` refuses and
`plot_cpue`, `plot_biomass_spawning` and `plot_recruitment` draw. That is
sound.

### Items (verified unless marked)

- **B1:** fixed. With a random flag on a fixed `rdev_y` row and a non-default
  bound, the adapter returns bounds for every fixed-effect element, and
  `opal_build()` succeeds (the test now builds). `is_random` is decided once,
  before the bounds branch.
- **B2:** fixed. On `wcpo_bet` (no `n_index`), a `log_cpue_q` of length 0 or 2
  is refused with `opal_obj_index_q_length`, and the message reads "the model
  has 1 index (`data$n_index` is not set)". `.opal_index_count()` follows
  `get_lambdas()` (`max(c(n_index, index, 1L))`).
- **S1:** fixed. The baseline defaults on data cut to one index now build with
  one q, whose gradient is not zero (-3.1e-5). Supplied parameters are checked
  as before: `opal_baseline_parameters` on that data is refused. Side effect
  (nit F2 below): default parameters plus a supplied map of the bundled
  length now stop with a bare "Invalid map for `log_cpue_q`".
- **S2:** fixed. Upper bounds with reversed names raise `opal_bounds_layout`;
  unnamed upper bounds still build.
- **S3:** fixed. `test-cleanup-338.R`'s `_test-times.csv` row is now
  8.9 s for 82 expectations. The baseline-build test is in the extended tier
  (`skip_unless_extended()`), and the other tests use `small_opal_object()`
  and opakapaka. The spec rows were refreshed too.
- **S4:** fixed. A first run gets `measurement_runs = list(run)` and
  `cpu_models`.
- **N1-N5:** fixed. N1: no empty "()" with 0 estimated parameters. N2: the
  comment above `.opal_catch_remedies` is current. N3: `bounds_layout`
  wording in `?opal_build`, `?opal_obj` and CONFIG-SPEC. N4: "once those are
  dropped" for several targets. N5: the unused local is removed.
- **DQ1:** fixed. On an unbuilt object `plot_catch()` refuses NA and +Inf with
  `opal_data_catch_invalid`, and `-Inf` goes through (d119a15's test and the
  DQ1 test).
- **DQ2:** fixed. Both legacy remedies say `x$parameters` are the estimates
  under the invalid catch.
- **DQ3:** done. `list(r = TRUE, ri = FALSE)` is refused at `opal_obj()`.
  `list(ridge.correct = TRUE, r = FALSE)` is accepted, correctly: `r` then
  matches no formal and goes to `...`. On the class: every other
  `makeadfun_args` error in the same validator (ambiguous name, reserved
  names, unsupported arguments) is an unclassed `stop()`, so there is no
  existing class to reuse. Unclassed is consistent; a shared class for all of
  them would be a later, separate change.
- **DQ5:** documented in `dev/update-benchmark-baseline.R`.

### New findings

**F1 (should-fix, verified).** The DQ3 check runs in object validation, so a
stored object or legacy fit whose `makeadfun_args` hold two abbreviations of
one supported argument can no longer be read. `opal_read()` and
`opal_from_fit()` stop with the unclassed "names `ridge.correct` more than
once" error and give no recovery advice. On tmp-338-rebased the same
`opal_obj` file (`list(r = TRUE, ri = FALSE)`) reads, and `summary()` works;
only the build fails. This goes against the PR's rule that inspection keeps
working on a stored object. When the file also holds an unsupported entry
(`list(r = TRUE, ri = FALSE, intern = TRUE)`), the existing advice names
the duplicate, and its snippet runs. Fix: in `.opal_read_check_args()`, also
give the advice when there are duplicates (`again`) and no unsupported entry.
Or run the duplicate check only in `opal_obj()` and `opal_update()`, not in
`validate_opal_obj()`, which leaves the build to refuse it. Test: a stored
file and a legacy fit with `list(r = TRUE, ri = FALSE)`.

**F2 (nit, verified).** `opal_build(opal_obj(d, map = opal_baseline_map, model
= "baseline"))`, with `d` cut to one index, stops with "Invalid map for
`log_cpue_q`.": the default q was sized to 1 but the supplied map has 4
levels. Supplying a map with default parameters is unusual. A message saying
that the default `log_cpue_q` was sized to the index count would explain it.

### Mutations

I put all seven fixes back to their pre-fix code in one copy: B1 (the rebased
`opal-legacy.R`), B2 (NULL `n_index` skipped), S1 (no default sizing), S2
(lower names only), S4 (`return(run)`), DQ1 (`catch = FALSE` skips all) and
DQ3 (no duplicate check). The default tier then fails the B1, B2, S2, S4,
DQ1 and DQ3 tests, plus the spec test "C: log_cpue_q ... every bundled model"
and the older subset-metadata test. The S1 test is extended-only; it fails
with `OPAL_EXTENDED_TESTS=true`.

### Gemini's reproductions

I had the triaged descriptions only, not Gemini's scripts. I rebuilt each from
its description: B1 (flag on a fixed rdev row plus a non-default bound, then
build), B2 (wcpo_bet with q of length 0 and 2), S1 (baseline defaults on
one-index data: q count and gradient), S2 (reversed upper names) and DQ1 (NA,
+Inf and -Inf through `plot_catch()`). All behave as the rulings say.

### Suite and check (f0f92f7, which contains dev 8ee5dd9)

- **Full suite with the extended tier** (`NOT_CRAN=true`,
  `OPAL_EXTENDED_TESTS=true`, `OPAL_SOURCE_ROOT` set): no failures, 5 skips
  (benchmark 1, self-tests 2, the R CMD check-only fresh-process test 1, and
  one wcpo_bet data skip).
- **R CMD check** (no vignettes, no manual): 0 errors, 0 warnings, 2 notes,
  as before. One is hidden `.git` (my worktree) and `.renvignore` (on dev).
  The other is undefined `head`/`tail` in the composition functions, which
  predates #338 (dev 1f80f58).

## Final check (fork `tmp-338-final` 069be83, one commit on f0f92f7)

Verdict: **ready**.

- **F1:** fixed. A stored `opal_obj` file with `makeadfun_args = list(r =
  TRUE, ri = FALSE)` now reads with a warning carrying the recovery advice
  ("The file reads, but its runtime cannot be built"), and the advice's
  snippet runs (it gives `list(ridge.correct = TRUE)`). `summary()`,
  `opal_save()`, `opal_update(metadata = )` and `opal_update(data = )` (the
  stored arguments are not re-checked) work. Paths that need a runtime
  (`opal_build()`, `opal_read(rebuild = TRUE)`, `opal_report()`,
  `opal_diagnose()`, `plot_cpue()`) fail inside MakeADFun, as on
  tmp-338-rebased before DQ3. New duplicates are still refused by `opal_obj()`
  and `opal_update(makeadfun_args = )`. A legacy fit warns with the advice,
  then fails at conversion.
- **Callers:** `.opal_check_makeadfun_duplicates()` is called only from
  `opal_obj()` (unless the skip flag is set) and from `opal_update()` (only
  when `makeadfun_args` is supplied). Object validation no longer checks
  duplicates. The only internal `opal_obj()` calls are the legacy conversion
  (under the flag) and the setup route (new arguments). No inspection path is
  blocked by the check. The flag is restored with `on.exit()` and is NULL
  after a failed conversion.
- **F2:** fixed. Default parameters with a supplied bundled map, on data cut
  to one index, now raise `opal_obj_index_q_length` naming `map$log_cpue_q`
  and the three ways out.
- **Mutations:**
  - Read path stops instead of warning: the F1 test fails.
  - F2 map check removed: the F2 test fails.
  - `opal_obj()` duplicate check removed: the DQ3 test fails.
  - Skip flag never set: nothing fails.
- **Nit:** the `.opal_dup_state` skip flag is unreachable in practice.
  `.opal_from_fit()` builds the runtime with `opal_fit_object()` before its
  internal `opal_obj()` call, and that build already fails on duplicates. The
  package-level flag could be dropped; harmless if kept.
- **Full suite** with the extended tier: no failures, 5 skips (as before).
- **R CMD check** (no vignettes, no manual): 0 errors, 0 warnings, the same 2
  notes, both from dev or my worktree, not #338.
