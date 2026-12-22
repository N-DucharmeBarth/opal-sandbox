# #242 legacy preset and adapter: review of the second fix commit

Fork branch `tmp-242-review3-fixes` at ae6861b, one commit on dd71442
(`tmp-242-rebase`, on upstream `dev` 6e7878b). Answers
`review-rebase.md` (B1, B2, S1, S2, N1-N4, D1). Worker notes: sandbox
`claude/opal-milestone-1-242-legacy-preset` @ de5f2b8. Reviewer session
2026-12-14, R 4.6.2, NOT_CRAN=true. Report only; nothing pushed to the fork.

Counts: **0 blocking, 0 should-fix, 5 nits, 0 design questions.**

Line numbers are `R/opal-legacy.R` at ae6861b unless stated.

## A. The earlier findings

| Finding | Answer | Verdict |
|---|---|---|
| B1 positional names | `.opal_legacy_apply_shape()` (`:684-728`): a named list whose element set or count changed (or with duplicate recorded names) is shaped element by element through `match(nm, rec_names)`, keeping its current names and attributes; the `x[rec_names]` reorder and attribute restore only when the sets are equal; an unnamed list only by position and only when the lengths agree; a named list against an unnamed record is left alone | fixed. Both reproductions of the review are in the test (data list: other 64 fields `identical()` to the source, finite objective; priors: each `index` names its parameter) |
| B2 `first_yr_catch` | after the record's `first_yr` is restored, `first_yr_catch <- first_catch_step + first_yr - 1` (`:864-871`), on both paths | fixed. Test: calendar source (1949/1953), B0 edited, `first_yr_catch` 1953 and objective `identical()` to the source data's at the same parameters. The values path recomputes the same number (round trips still `identical()`, the integer type restored by the layout) |
| S1 multinomial | `.opal_adapter_parameter_table()` (`:1059-1074`) adds fixed rows (init 1, 0 on the log scale, prior "none") for fleets without a `length_comp_theta`/`weight_comp_theta` row when compositions of that type exist; used by both the parameter list and the priors | fixed. Checked also: `opal_baseline` weight compositions multinomial (15 fixed `log_wf_tau`, finite objective), io_yft length compositions multinomial (finite) |
| S2 cpue columns | restored only under the new `columns$cpue_hash` (indices table, fleet names, index timing, catchability `version_map`), else from the tables | fixed (see N2 for a side effect) |
| N1 | §8.3 priors row sentence on `opal_mcmc()`'s tempering warning | done |
| N2 | §8.4 sentence: `form`, `length_time`, `biology_timing` equivalent at fraction 0 | done |
| N3 | `stage_random_effects` when some estimated rows only are random (`:1151-1157`), spec §8.3 text, test | done (N3 below for flags on fixed rows) |
| N4 | `?init_from` details: call it before adding versions | done |
| D1 | `verb_phase_table` message in `parameter_values()` (`R/opal-verbs.R:886-895`), spec §9.3 row, test | done; `cfg$phases` is a required table, so `nrow()` is always defined |

**Each new test fails on dd71442.** The ae6861b test file run against the
dd71442 package (worktree of `tmp-242-rebase`, test file copied in): the
six new `test_that` blocks fail (B1 3 failures + error, B2 2, S1 error,
S2 2, N3 1, D1 1); all earlier blocks pass.

**Still hold at ae6861b.** `test-opal-legacy.R` (four `identical()` round
trips included) and `test-golden-opaka.R`: 0 failures, 0 errors, 0
warnings, 0 skips. `test-opal-verbs.R`, `test-opal-config.R`,
`test-config-parameters.R`: 0 failures.

### The S1 deviation (objective less the prior terms of removed elements)

Correct. After `weights(distribution = "multinomial")` the configuration
has no dispersion parameter for those fleets (spec §6.2 removes the row),
and in this configuration a prior lives on a row; the adapter's filler
rows carry no prior (lambda-0 placeholders where other fleets keep one).
0.2.0 counts priors on fixed elements unless `prior_mapped_only`: verified
that with `prior_mapped_only = TRUE` (objective built through
`.opal_runtime_data()` as `opal_obj()` does) the objective after the call
equals the source's exactly (67624.49, difference 0), so the difference
under the default is exactly the source's prior terms on the fixed
`log_lf_tau` elements. They are constant in the estimated parameters:
estimates, Hessian and MCMC are unchanged; only the objective's level
(and comparisons of it with the source's) moves. Documented in the test
comment and the worker's notes only, not in the spec: N1.

### Sweep of positional or unhashed restores

Walked every record entry (`:779-806`) and its use in `.opal_adapter()`
(`:815-889`) and `.opal_adapter_parameters()`:

* `values` (parameters, map, bounds, random, phases and the data fields
  min_age, age_a, n_age, k_mult_ages, biology vectors, priors,
  growth_plus_group_adjust, growth/growth_sd_model, first_yr_catch,
  sel_type_f, sel_basis_f): every source of these fields is in
  `.opal_legacy_hash_values()` (parameters, phases, grid settings incl.
  `first_catch_step`, `growth_plus_group`, `prior_mapped_only`, versions,
  version_map, fleet and index names). `first_yr_catch` is now also
  recomputed after the restore.
* `derived` (lf_/wf_ fields, removal_switch_f, bin edges): hash covers
  compositions, fleets, composition likelihood rows, bin/edge settings,
  `composition_require_aligned`, length-weight rows.
* `catch` cells: positional, under a hash of catch, fleets, calendar
  settings and catch timing. `weights`: under its hash.
* `columns$first_yr`: unconditional, one scalar, now consistent with
  `first_yr_catch`; `first_year` is read-only.
* `columns$cpue`: now hashed.
* Map levels: only when `setequal`; map order: only when `setequal`;
  parameter list order: only when `setequal`.
* Layout: by name (B1). Remaining positional parts, all harmless: N4.

Edits tried for a silent no-op: direct edit of an index value, catch
value, fleet units (catch hash covers fleets; values recomputed from the
tables regardless), `setting(prior_mapped_only)` and back, random flags,
explicit phases (now messaged). None found.

## Nits

* **N1. The multinomial objective offset is not in the spec.** After
  `weights(distribution = "multinomial")` on an import the objective drops
  by the source's prior terms on the fixed dispersion elements (above).
  Add one sentence to §8.3's parameter row for `log_lf_tau`/`log_wf_tau`
  (fleets without a row are written as 0, fixed, with no prior) or to
  §8.5, so a user comparing objectives knows why. Verified.
* **N2. Any edit of an index value replaces the source's `cpue_data$year`
  convention.** `.opal_legacy_hash_cpue()` hashes the whole
  `cfg$data$indices` table, values and `sd_log` included, so an edit that
  keeps every row in place still drops the recorded columns. For io_yft
  the source's `year` is the step (81, 85, ...) and the tables give the
  calendar year (21, 22, ...): after `cfg$data$indices$value[1]` times
  (1 + 1e-12), all `year` values change (other three models: equal).
  Engine-unused, as §8.4 says; plots reading `cpue$year` move. Hashing only
  the key columns (`index`, `fleet`, `year`, `month`, `season`) would keep
  the source's columns whenever the row placement is unchanged. Verified.
* **N3. A random flag on a fixed row only is reported as "some elements".**
  `all(r$random[r$estimate])` (`:1152`): with `random = TRUE` on one fixed
  row of `recruitment_deviation` and the estimated rows not random, the
  adapter stops with `stage_random_effects` "Random effects on some
  elements ... only", although no estimated element is random. Testing
  `any(r$random[r$estimate])` before the check (ignore flags on fixed
  rows) would let it through as non-random. A parameter fixed throughout
  and flagged random still goes to `random` (MakeADFun runs, as 0.2.0).
  Verified; rare.
* **N4. "Never by position" in §8.4 is slightly broader than the code.**
  Unnamed lists (`lf_obs_data$obs`, `lf_scheme_edges`, `lf_rebin_s`) are
  shaped by position when the lengths agree, and atomic attributes
  (`dimnames` of `catch_obs_ysf`, `lf_obs_in`) are restored when the
  dimensions' product agrees. The dimnames are position labels
  ("1", "2", ...) and the lists derived fields, so nothing wrong results;
  "named elements are restored by name" would be exact. Verified by a
  walk of the four sources.
* **N5. The PR draft is not updated for ae6861b.** `pr-draft.md`
  (sandbox, last changed 4e55e57) does not mention the new
  `verb_phase_table` message in `parameter_values()` (a change to #244's
  verb, user-visible) nor `stage_random_effects` for partial random
  flags; the NEWS entry could add a clause for the message.

## B. General review of ae6861b

1. **Bugs**: none blocking. Edge cases run: calendar `first_yr` source,
   `prior_mapped_only = TRUE`, weight-composition multinomial on
   `opal_baseline`, io_yft multinomial, `wcpo_bet` (no length
   compositions: `weights()` errors as #244 specifies), random on a fully
   fixed parameter, random flag on a fixed row (N3), index value edits on
   all four models (N2).
2. **Consistency**: new abort uses `.opal_abort()` with a §9.5 id and
   the spec's "configuration is kept" phrasing; the new message uses
   `.opal_inform()` with a `verb_` id and is listed in §9.3; the filler rows
   use `.opal_parameter_rows()` with `origin = "preset"` like the import.
3. **Downstream**: `parameter_values()` is #244's exported verb; the
   message is informational only, all verb tests pass. The adapter is
   internal; no other caller. No contract, checksum or engine change.
   `man/init_from.Rd` regenerated consistently with the roxygen.
4. **Test integrity**: six new tests, each fails on dd71442 (above). No
   tolerances loosened, no expectations removed, no skips; S1's
   comparison is at 1e-12 against explicit `dnorm` terms; caches through
   `.opal_test_cache`, no option/env/RNG/file leaks. The S2 test checks
   `year` and (ts, month) pairs, not `metric` (always "cpue"; fine).
5. **Forward compatibility** (DESIGN §2, 6, 7, 8): the filler rows exist
   only in the adapter's view of the table (the configuration is not
   changed), which keeps the configuration free of 0.2.0 artefacts. No
   new design questions.

## Not run

Full `R CMD check` (worker reports 2 NOTEs as on dev, FAIL 0 at ae6861b);
`check_pkgdown()`.
