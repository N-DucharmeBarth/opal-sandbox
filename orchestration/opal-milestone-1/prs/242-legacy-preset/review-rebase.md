# #242 legacy preset and adapter: review of the rebased branch

Branch `tmp-242-rebase` (fork) at dd71442, base `upstream/dev` 6e7878b
(contains #244 verbs, PR 282, and #274). Commits: e02a4df (work, rebased
83b386f), 4221011 (pre-PR review fixes, rebased 7a1e288), dd71442 (verbs
interaction, prior lambda 0). Worker notes: sandbox
`claude/opal-milestone-1-242-legacy-preset` @ cad2b76. Earlier review:
`review.md` (83b386f); its findings are not repeated. Reviewer session
2026-12-14, R 4.6.2, NOT_CRAN=true. Report only; nothing pushed to the fork.

Counts: **2 blocking, 2 should-fix, 4 nits, 2 design questions.**

Line numbers are `R/opal-legacy.R` at dd71442 unless stated.

## Blocking

### B1. The record's layout renames list elements by position when the set of elements changed (verified)

`.opal_legacy_apply_shape()` (`:684-718`) reorders a list by the recorded
names only when they are `setequal`, but then applies the recorded
attributes, names included, whenever the length matches (`:703`), and
applies the children's shapes by position. When a verb sequence replaces
one element by another (same count, different set), every element gets the
name of whatever was at its position in the source.

* Data list (top level). Opakapaka quickstart with `data$priors <- NULL`
  and `data$lambdas <- list(rec = 0.5)` (identity round trip holds). Then
  `weights(cfg, "recruitment", lambda = 1)` (lambdas no longer written) and
  `priors(cfg, "B0", prior = "lognormal", par1 = exp(log_B0), par2 = 1)`
  (priors now written): the adapter's data list has 66 fields as the
  source, and 38 of them carry the wrong name (`years`, `catch_obs_ysf`,
  `cpue_data`, every `lf_*` field, ...); `priors` is gone and `lambdas`
  holds `removal_switch_f` (`int [1:3] 0 0 0`). `MakeADFun` stops with
  "`lambdas` must be a named list".
* Prior list. Opakapaka as imported: `priors(cfg, "B0", prior = "none")`
  then `priors(cfg, "sigma_r", prior = "lognormal", par1 = 0.6, par2 = 0.2)`
  (9 priors before and after): the adapter's prior names are the source's
  (`log_B0, log_cpue_q, par_sel, ...`) while the entries' `index` point at
  `log_sigma_r, log_cpue_q, log_lf_tau, ..., par_sel`. The engine stops
  with "Prior name and parameter index disagree in prior 1."

Both reproductions end in an engine error, so the user sees a failure, not
a wrong model; but the adapter writes a corrupted list, and nothing stops a
renamed element from passing the engine's checks in another combination
(two scalars, or two vectors of one length, exchanging names). The same
code shapes the parameter list (`:863`), whose element set also follows the
table (composition dispersion rows come and go with `weights()`). This is
the verbs' main path into the record (spec §8.4 paragraph added in
dd71442), and it is untested: the verb test edits values but never changes
which fields or priors exist.

Fix: in `.opal_legacy_apply_shape()`, restore list attributes and children
only by name: when the names are not `setequal`, apply each child's shape
to the element of the same name (if any) and keep the current names; never
assign `attrs$names` to a list whose names differ. Test both reproductions
(identity still holds for the four models).

### B2. The recompute path writes `first_yr_catch` in step units next to the source's calendar `first_yr` (verified)

`.opal_adapter_data()` sets `data$first_yr <- 1` and
`first_yr_catch <- first_catch_step + first_yr - 1` (`:1167-1170`). The
record then restores the source's `first_yr` (`:848`), but
`first_yr_catch` is only right when it comes from the record's `values`
entry (hash unchanged). After any edit covered by the `values` hash (every
`parameter_values()`, `priors()`, `form()`, `vary()` and many settings),
a source whose `first_yr` is a calendar year gets
`first_yr_catch = first_catch_step`, and the engine's
`fy <- first_yr_catch - first_yr + 1` (`R/dynamics.R:234`) goes negative:
catch is removed from step 1.

Reproduced: opakapaka quickstart with `first_yr = 1949`, `first_yr_catch =
1953`, `last_yr`, `years` adjusted (identity holds). After an edit of `B0`
by 1e-12 relative: `first_yr_catch` 5 (source 1953), objective 67665.47
against 67798.12 for the source data at the same parameters (the quickstart
has positive catch in steps 1-4, which 0.2.0 ignores for this source).
The message says "Parameters changed since import", so the user believes
the inputs are the same model. Without positive catch before
`first_yr_catch` the objective is unchanged, but `first_yr_catch` is still
wrong for `R/plots.R:292`. All four bundled models have `first_yr = 1`,
which is why the recompute tests and the `setting(first_catch_step)` test
pass; `opal_example_inputs()` uses `first_yr = 2001` (not importable only
because of `n_season = 2`).

Fix: compute `first_yr_catch` after the record's `first_yr` is restored
(`first_catch_step + first_yr - 1` with the restored `first_yr`), or keep
`first_yr` out of the recomputation altogether. Test with a source with
`first_yr` a calendar year and catch before `first_yr_catch`.

## Should-fix

### S1. `weights(distribution = "multinomial")` makes an imported model unrunnable (verified)

`weights()` removes a fleet's `composition_dispersion` row when the
distribution is multinomial (#244, spec §6.2), even when the model already
was multinomial. 0.2.0 always has `log_lf_tau` (and `log_wf_tau`) with one
element per fleet, so the import writes a row per fleet, and the adapter
then stops: opakapaka, `weights(cfg, "length_composition", distribution =
"multinomial")` (rows 3 -> 1) gives `setup_parameter_value` "Parameter
'length_comp_theta' (target 'fleet_1', element 1) is missing from the
parameters table" (`:1070-1076`). Same for weight compositions and for a
fleet switched from Dirichlet back to multinomial. A wrongly rejected
configuration; the dd71442 test covers only the Dirichlet direction.

Fix: in the adapter, write `log_lf_tau`/`log_wf_tau` elements that have no
row as 0, fixed (NA map level), as 0.2.0's `get_map()` does; the objective
does not read them under multinomial. Test: the call above runs and, with
the record, is identical to the source (the `values` hash changes, so the
recompute path).

### S2. `cpue_data` year, month and metric are restored by position, unguarded (verified)

`record$columns$cpue` is written back whenever the row count matches
(`:853-858`), with no hash. When the rows are reordered or replaced, the
columns land on other observations. `vary(cfg, "catchability", <index>,
by_seasons())` (gap U1's case) on `opal_baseline` and `wcpo_bet`: the
split index's rows are ordered by 0.2.0 index, then step, and 264 of 268
`year` values and 200 of 268 `month` values no longer match their `ts`
(checked against the source's `ts -> year` pairs). The engine reads `ts`,
but `plot_cpue()`-style code reads `cpue$year` when present
(`R/plots.R:127`), and an edit of `cfg$data$indices` that keeps the row
count does the same. Spec §8.5 lists these as engine-unused record
entries, but they are user-visible.

Fix: restore them by key (`ts`, `fishery`, 0.2.0 `index` as in the source)
or under a hash of `data$indices` and the catchability `version_map` rows;
else write them from the tables (calendar year and the row's month).

## Nits

* N1. The lambda-0 placeholder (dd71442) gives the same objective as a
  configuration without those priors (0.2.0's `.opal_weight_likelihood()`
  sets zero-weight terms to exactly 0, so a placeholder outside the
  support cannot give NaN), but it marks the model as tempered:
  `.opal_lambda_tempered(data, include_prior = TRUE)` is TRUE after
  `form()` on opakapaka (FALSE for the source), so `opal_mcmc()` warns
  "Likelihood/prior lambdas other than 1 temper the posterior"
  (`R/opal-mcmc.R:92`) for a configuration with no tempering. Worth one
  sentence in the §8.3 priors row, or skip lambda-0 elements written by
  the adapter in that check.
* N2. Spec §9.5's `stage_composition_form` (`form` resolving to
  catch-weighted, `length_time = "pulse"`) and `stage_biology_timing`
  (`biology_timing = "interpolated"`) are not applied: `weights(form =
  "catch_weighted")`, `weights(length_time = "pulse")` and
  `setting("biology_timing", "interpolated")` pass the adapter (verified).
  With one pulse per fleet and step at fraction 0 (which the adapter
  enforces) these give 0.2.0's expectations, so the model is right; but the
  §8.4 paragraph added in dd71442 says rows this engine cannot run are
  rejected. Either reject, or say in that paragraph that they are
  equivalent at fraction 0.
* N3. `if (any(r$random)) random <- c(random, name)` (`:1108`): one row
  with `random = TRUE` makes the whole 0.2.0 parameter random (e.g. one
  element of `rdev_y` by a direct edit). This matches spec §8.3's wording
  ("the parameters with a row `random = TRUE`"), but a partial flag is
  silently widened; `stage_random_effects` or a message would be clearer.
  Plausible (read, not run).
* N4. `init_from()` on a configuration whose catchability already has more
  versions than the fit's `log_cpue_q` writes the fit's values to the first
  version only (`rep_len(splits$version, n)` in `.opal_legacy_slots()`);
  the other versions keep their `init`. `?init_from` cites "after adding a
  version of catchability"; say that `init_from()` is called before the
  change (as the example order implies). Plausible (read).

## Design questions (not blocking)

* D1. `parameter_values(phase = )` has no effect on an imported model with
  explicit phases: §5.14 says the `phases` table replaces
  `parameters.phase` when it has rows, so the edit is ignored without a
  message. This is #244's verb and spec, but the legacy import is what
  writes the explicit form; a `verb_*` message (or `opal_setup()` note)
  when `phase` is set while `phases` has rows would avoid a silent no-op.
* D2. U1 split of a series whose observations lie in one season:
  `vary(cfg, "catchability", "index_1", by_seasons())` on io_yft (index_1
  is one quarter's series) gives `n_index` 7, three of them 0.2.0 indices
  with no rows whose q is identified only by its prior. Correct for the
  configuration as written; #243 could warn about versions with no
  observations.

## A. The rebase

* `git range-diff 3efc6f8..7a1e288 6e7878b..4221011`: only context lines
  differ (NAMESPACE neighbours, `_pkgdown.yml` neighbours, a CONFIG-SPEC
  hunk header). `R/opal-legacy.R`, the tests and the man pages are
  identical to 7a1e288; the `R/opal-config.R` change is identical.
* CONFIG-SPEC: the +/- lines of `git diff 3efc6f8 7a1e288` and `git diff
  6e7878b 4221011` are identical (184 lines each); dd71442 adds the §8.3
  priors sentence and the §8.4 verbs paragraph. Nothing of dev's verb text
  (§6.2, §9.3) is changed.
* NAMESPACE at dd71442 against dev: only `export(init_from)` and
  `export(opal_from_legacy)` added, in roxygen's sorted order (dd71442
  moved `init_from` to its sorted place); every dev export kept.
* `_pkgdown.yml`: `opal_from_legacy` and `init_from` after
  `summary.opal_config` in "Configuration"; dev's "Configuration verbs"
  section intact. Both topics listed (checked by script; `check_pkgdown()`
  could not run, the `quarto` R package is missing here as for the worker).
* `git diff upstream/dev dd71442` touches only the 10 files of the PR;
  `R/opal-object.R`, `R/opal-fit.R`, engine files and #274's files are
  unchanged.

## B. Verbs and dd71442

Checked against the adapter and the hash coverage:

| Edit | Result |
|---|---|
| `form()`, `priors()`, `parameter_values()` values/bounds/estimate | recomputed (tests) |
| `priors()` changing which parameters carry a prior | B1 |
| any `values` edit with a calendar `first_yr` source | B2 |
| `weights()` lambda, var_adjust, Dirichlet | recomputed (tests) |
| `weights(distribution = "multinomial")` | S1 |
| `weights(form = , length_time = )`, `setting(biology_timing)` | accepted, equivalent (N2) |
| `vary(by_mirror())` selectivity | recomputed (tests) |
| `vary(by_seasons())` catchability (U1) | runs; S2 for engine-unused columns; D2 |
| `vary(by_blocks())`, `by_devs()`, `timing()` fraction > 0, `recruitment()`/`spawning()` other rows, `initial_state()` other methods, partitions | rejected with stage ids |
| `setting()`: `first_catch_step`, `growth_plus_group`, `prior_mapped_only`, edge tolerances, `composition_require_aligned` | in the hashes of the entries that read them; toggling `prior_mapped_only` and back restores the record silently (hash back to import) |
| `setting()`: calendar/grid settings | read-only (`verb_setting_read_only`) |
| `setting()`: `length_units`, `mass_units`, `count_units` | not hashed, but only read for rows with named units, which imports do not write; no effect |
| `parameter_values(phase = )` with explicit phases | ignored by spec (D1) |
| `init_from()` | exact: values round trip `identical()` (log_B0 and par_sel edited) |
| print, summary, `opal_config(cfg)` | keep `cfg$legacy`, do not show it |

No edit was found whose change is silently dropped while the record's hash
matches: every engine input restored from the record is guarded by a hash
that covers the rows it came from, except `cpue_data`'s year/month/metric
(S2), which are engine-unused. The two wrong-model paths found are B2
(recompute) and B1 (layout).

Prior lambda 0 (dd71442): the objective equals that of the configuration
(the test compares `evaluate_priors()` with the sum over the other fleets
at 1e-14, and zero weights give exact zeros in
`.opal_weight_likelihood()`). The four `identical()` round trips still
pass. With the fix reverted, the verb test errors (`setup_prior`), so the
test covers it.

## C. General review (all three commits)

* **Bugs**: B1, B2, S1, S2 above. Edge cases checked clean: a fleet with
  all compositions `use = FALSE` (`removal_switch_f` 1), -1 catch codes,
  `prior_mapped_only` toggles.
* **Consistency**: error ids as fixed by 4221011 (`legacy_argument`,
  `legacy_not_imported`, `legacy_calendar`) and listed in §9.6; message
  text as in the spec. N3, N4.
* **Downstream**: no caller outside the new file, its tests and the golden
  test (package, `dev/`, `data-raw/`, vignettes). #244's read-only setting
  messages already name `opal_from_legacy()`. `opal_mcmc()` tempering
  warning (N1). `R/plots.R` readers of `cpue$year` and `first_yr_catch`
  (S2, B2). No contract or checksum change; the engine is untouched.
* **Test integrity**: `test-opal-legacy.R` and `test-golden-opaka.R` at
  dd71442: 0 failures, 0 errors, 0 warnings, 0 skips (NOT_CRAN). The dd71442
  test fails with the prior fix reverted. No `options()`, environment, RNG
  or file leaks (cache through `.opal_test_cache`). Gaps: no test changes
  the set of data fields or priors (B1), no source with `first_yr` other
  than 1 (B2), no multinomial `weights()` call (S1), no check of the
  restored cpue columns after a split (S2).
* **Forward compatibility** (DESIGN §2, 6, 7, 8): the adapter is internal
  and temporary; no new public API is tied to positions beyond `init_from()`'s
  0.2.0 list form (D1 of the first review, documented). D1, D2 above.

## Earlier review's fixes (4221011): hold

* B1 (weights): the `weights` record entry and its test pass; edited
  likelihood lambdas reach `lambdas`.
* S1 (`init_from(opal_obj)` reads `fit$parameters`): as fixed; test passes.
* S2 (four tests): present and passing.
* N1-N7, D1, D2, D4: as described in the worker's notes (ids, spec rows,
  §8.4 rlang sentence, `?opal_from_legacy` silence note).

## Not run

Full `R CMD check` (the worker reports 2 NOTEs as on dev, tests FAIL 0 at
dd71442); `check_pkgdown()` (missing `quarto` R package).
