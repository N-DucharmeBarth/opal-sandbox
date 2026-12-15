# #285 format reservations: pre-PR review

Reviewer session, 2026-12-15. Fork branch `285-format-reservations` at
f5374f0 (one commit), base upstream `dev` 11d5520. I read the worker's notes
and pr-draft at sandbox ba0e2be, the issue draft (19), the brief,
gap-routing ("From the 1a reservation review") and
`prototypes/reservations/report.md`. Line numbers refer to f5374f0.

**Counts: 0 blocking, 6 should-fix, 5 nits, 5 design questions.**

All four of the orchestrator's D5 conditions are met in the code. Two of
them are only partly tested or documented: (a) needs one sentence and
bounds in the test, and (b) has no test that checks q survives the round
trip, although I checked by hand that it does.

## Should-fix

### S1. No test checks q through the init_from() round trip (D5 condition b): verified that the code works, untested
`tests/testthat/test-opal-legacy.R:316-339`. The `init_from()` test checks
B0 and the recruitment deviation through `.opal_adapter(cfg2)`. For q it
checks only that the rows changed (`origin == "user"`), not that the adapter
gives back the fit's `log_cpue_q`. The test at :700-706 checks the
uncentring formula itself, not the round trip.
* Verified by hand that the behaviour is right. On opakapaka, with
  `start$log_cpue_q + 0.3`, `init_from()` followed by `.opal_adapter()`
  returns the same `log_cpue_q` exactly (difference 0). After a real
  `opal_fit()` of opakapaka, `init_from(cfg, fit)` followed by the adapter
  returns the fitted `log_cpue_q` to within 5e-17.
* Nothing else reports q in table units: `init_from()` is the only
  fit-to-table path, and `parameter_values()` does not read fits. So (b) is
  met in the code.
* Fix: in the `init_from()` test, add
  `expect_equal(out$parameters$log_cpue_q, start$log_cpue_q, tolerance = 1e-12)`
  with a q that differs from the source. Optionally add the same check
  after a real fit, as in the `opal_obj` test at :431.

### S2. Docs do not say converted bounds and prior medians are exact only at the conversion vector; the test does not check bounds (D5 condition a)
`dev/CONFIG-SPEC.md:893-919` and `R/config-parameters.R:294-300`.
* The spec says the conversion "holds at one parameter vector" and that a
  fixed q is fixed in the centred unit. Neither the spec nor `?opal_config_parameters`
  says the same of the bounds and the lognormal prior median. As the fit
  moves, the centred bounds and prior median no longer match the uncentred
  values the table states. So a q bound of 10 in the table is a bound of
  10 only at the start values.
* The test of an edited q (`test-opal-legacy.R:876-884`) checks the
  centred `init` and prior `par1` at the adapter's start values, but not the
  bounds.
* Fix: add one sentence in §5.12 and in the roxygen of `opal_config_parameters`:
  "The bounds and prior median are converted at the same vector, so they
  hold in the uncentred unit only there; during estimation they bound and
  centre the centred q." In that test, also set non-default q bounds and
  check `out$bounds` against `log(lower) + centre` and `log(upper) + centre`.

### S3. A non-finite centre leaves q unconverted with no message
`R/opal-catchability-unit.R:99`, `R/opal-legacy.R:1738`, spec :917-919.
* When the model cannot be evaluated at those values, q passes through
  unconverted, so the table holds the centred q under the uncentred label,
  or the reverse. Nothing tells the user.
* Bundled case: `wcpo_bet` imports q = 1 (centred) as the uncentred q.
  Stage 1b's engine, which does not centre, will then read it in the wrong
  unit. The adapter path behaves the same way for any edited configuration
  whose start values give negative numbers at age.
* Verified: the NaN at `wcpo_bet`'s bundled start values is not new. On
  `dev` 11d5520 the 0.2.0 objective at the bundled start is NaN as well,
  with a minimum `number_ysa` of -227838. This PR introduced no new NaN.
* Fix: keep the fallback, but signal it, e.g. a message of class
  `legacy_catchability_unconverted`: "Catchability of {indices} is not
  converted between the uncentred and centred q: the 0.2.0 model is not
  finite at {the source's / the starting} values; the stored q is opal
  0.2.0's centred q." Add it to the spec §9 catalogue, and test it on
  `wcpo_bet`'s import.

### S4. The record path keeps the source's centred q after a data edit that moves the centre: verified
`R/opal-legacy.R:869`. `values_ok` depends only on
`.opal_legacy_hash_values()` (:755-762). That hash covers the parameters,
versions and grid, but not `data$catch` or the index values and rows, and
the centre depends on all of these.
* After editing catch, the adapter still passes the source's centred
  `log_cpue_q`, which no longer matches the stored uncentred q at the new
  values.
* Verified on opakapaka with catch × 1.2: the engine gets `-3.744, -6.234`,
  while the table q centred at the adapter's values is `-3.795, -6.262`.
  With catch × 3, index 1's centre is NaN, so S3 applies there too.
* On `dev`, the table q was the centred q, so the record held the same
  meaning. With D5 the stored q and the engine's start part company. The
  prior median is also applied at the source's centre.
* Fix (either):
  * Recompute the catchability rows when anything the centre reads changes,
    by hashing `cfg$data$catch`, `cfg$data$indices` and the catch timing
    into the q decision. The identity round trips are unaffected, because
    they make no edit.
  * Or state in §5.12 and §8.4 that the record's q applies while the
    parameter rows are unchanged, whatever the data.

  I prefer the first.

### S5. version_map row keys in messages no longer show the group
`R/opal-structure.R:734`. `.opal_row_key()` prints the first four columns.
With `month` after `step`, a `version_map` key in messages is now
`(quantity, target, step, month)`, and `group` is gone.
* Verified via the changed expectation at `test-opal-structure.R:369`. The
  key is now `(selectivity_length, ll, NA, NA)` where it used to be
  `(…, NA, all)`.
* Failure scenario: with partition-specific rows (group `female` and
  `male`), a `setup_duplicate` or `setup_reference` message names two
  different rows identically. In stage 1a `month` is always NA, so the
  fourth field carries no information.
* Fix: print the table's key columns. `.opal_check_keys()` already knows
  them, so pass `key` to `.opal_row_key()`. Alternatively, put `month`
  after `group`. Either way, restore the test expectation's `all`.

### S6. The new lookup test passes with the change reverted: verified
`tests/testthat/test-opal-structure.R:731-743`. With `is.na(vm$month) &`
removed from `.opal_version_lookup()` (`R/opal-structure.R:756`),
`test-opal-structure.R` still passes in full (mutation B below). The
`ll_march` row (step NA, group all) does not change the lookup's result.
* Fix: give the month row a step that the plain row also covers, or put it
  before the base row. Assert that no step resolves to `"ll_march"` and that
  the result equals `cfg`'s, and check that the assertion fails without the
  filter.

## Nits

* **N1. Extra tape cost.**
  * `test-opal-legacy.R` takes 135 s on `dev` and 375 s at head, same
    machine, run sequentially; that is +240 s, or 2.8x.
  * One `.opal_catchability_centre()` call costs about 1.4 s on opakapaka
    and 18-20 s each on opal_baseline, io_yft and wcpo_bet. It is a full
    `MakeADFun` tape (`R/opal-catchability-unit.R:41`).
  * `opal_from_legacy()` now pays one tape. `init_from()` with `log_cpue_q`
    pays one, or two when the configuration was edited: the adapter's own
    recompute plus its own call. That is up to about 40 s for io_yft.
  * Not blocking. Worth a line in the PR's "Performance" text, and a
    follow-up: compute the centre from a plain-R evaluation, or cache it by
    the hash of what it reads.
* **N2. Test only valid for one-season models.** The prediction check in
  the D5 test (`test-opal-legacy.R:852-866`) indexes
  `number_ysa[ts, 1, ]` and `sel_fya[f, ts, ]`, i.e. year = ts and season
  1. It is right for opakapaka and opal_baseline as bundled, which have
  one season in the engine, but would be wrong for a seasonal model. Use
  `y`/`s` as the helper does.
* **N3. Age limits are checked unevenly.** In the `outputs` check,
  `age_lower` must be finite, but `age_upper = Inf` is accepted. The spec
  says NA means "no limit". Either reject `Inf` or accept it in both
  columns and say so.
* **N4. Gaps until #243.** Movement rows' `target` (an area name) is not
  checked by the structure check; the parameters table has no target
  checks yet. `outputs` accepts a fleet target on population quantities
  such as `spawning_biomass`. Both belong to #243's setup, but its issue
  should list them.
* **N5. Helper's index count differs from the engine's.**
  `.opal_catchability_centre()` derives `n_index` from `index`,
  `n_index` and `length(log_cpue_q)`, but not from the lengths of
  `log_cpue_omega` or `cpue_creep`, which `get_cpue_like()` also uses.
  This is harmless for every source opal writes, but the helper should
  copy the engine's rule.

## Design questions (DESIGN.md §2, 6, 7, 8; not blocking)

* **DQ1. #246 coordination: neither PR owns the uncentred start rule.**
  * #246's spec text (`tmp-246-rebase` 3335003, §5.9) says the uncentred
    start `exp(mean(log index) - mean(log predicted vulnerable biomass at
    the start values))` is "written by the change that moves the unit",
    i.e. this PR.
  * This PR's §5.9 says "#246 derives the start from the data" (spec :772).
  * The notes' fallback is that whichever PR lands second writes it.
  * That rule needs the vulnerable biomass at the start values, which means
    a model evaluation (adapter plus tape) inside `opal_config()`. That is
    not the small rebase the notes describe, and it sits on the cost in N1.
  * If #246 lands first and #285 is rebased mechanically, #246's
    centred-unit start (the geometric mean of the index's values, far from 1
    for an unscaled index) and its scaled bounds are read as uncentred and
    centred again, so they come out wrong by `exp(centre)`.
  * Suggest the orchestrator name the owner now, and change one of the two
    spec sentences to match.
* **DQ2. A shared q reads as several stored values.** A q shared across
  indices (0.2.0 recycled q or mirror) is one centred engine element, but
  it is stored as several uncentred values, one per index, which differ by
  their centres. The adapter keeps the first row's value
  (`R/opal-catchability-unit.R:112-118`), so an edit to the second row is
  ignored. That was true on `dev` too, but now the rows look different
  while meaning one value. The same applies to a fixed q (§2 principle 3,
  setup messages in the user's terms). Agree with the worker's open
  question 1 that #243 should say so in a message.
* **DQ3. Default-preset start changes meaning.** The default-preset start
  for q changes from 1 (centred) to 1 (uncentred, converted at the start
  values). This is not invariant 4 (the legacy preset is unchanged) and
  needs no contract bump, but default-preset runs via the adapter start
  elsewhere. That is moot today: the default preset does not yet run
  through the adapter on `dev` or at head (`'length.out' must be of length
  1` on a minimal `opal_config()`). Note it in the PR's numerical-impact
  line, which it already half-does.
* **DQ4. The month validator reads a calendar month inside a step.**
  `version_map$month` (§7 time: "processes at any fraction of a step")
  stores a calendar month, while steps are defined by `dt` and
  `year_start_month`. A month that does not fall inside the step of a
  row with a non-NA step is accepted now. #243's `stage_versions` rejects
  any non-NA month, but stage 5's validator should check that the month
  lies in the step.
* **DQ5. The tape to compute the centre (§2 principle 2, §6 invariant 3).**
  The centre is computed by taping the full model. That is outside the
  objective's tape, so invariants hold, but it is the costliest way to get
  data-like quantities. Stage 1b removes it, so this is only a question of
  whether a cheaper interim is worth it (N1).

## The orchestrator's specific checks

1. **D5.**
   * (a) Partly met: S2.
   * (b) Met in the code, verified with a real fit; not tested: S1.
   * (c) Met and verified:
     * The four identity round trips pass `identical()`.
     * With a trace on `.opal_catchability_centre()`, `.opal_adapter()`
       on the unedited imported opakapaka, opal_baseline, io_yft and
       wcpo_bet calls it 0 times, and `log_cpue_q` is `identical()` to the
       source.
     * The golden Opakapaka test passes.
   * Shared-q collapse: correct, takes the first row's centred value (DQ2).
   * Non-finite fallback: should message (S3). The wcpo_bet NaN is
     pre-existing on `dev`.
   * Tape cost: N1.
2. **R1.**
   * `setting()` refuses `config_format` whether or not its row exists.
   * A configuration without it fails with `setup_setting` ("is missing").
   * No saved configurations exist to break:
     * opal's `data/` and `inst/extdata/` hold 0.2.0 lists and fits, not
       `opal_config` objects;
     * no vignette, `data-raw/` or `dev/` script builds one;
     * the sandbox's case studies, vignettes and scripts have no
       `opal_config()`, `opal_from_legacy()` or `init_from()` call (only
       devlog and orchestration text mention them).
3. **R2, R4, R8.**
   * `move()` is keyed by (`group`, `target`, `index` 1), and reordering
     the areas gives identical rows (tested).
   * `month` must be in 1-12, with `setup_reference`; the key includes it.
   * `outputs` checks targets against fleets and indices, checks the ages,
     and its key is (quantity, target, age_lower, age_upper).
   * Messages: S5. Validation gaps left for #243: N3, N4.
4. **Spec consistency.**
   * §5.2 (row and bump rule), §5.6, §5.9, §5.11, §5.12, §6.2, §7.2, §8.2,
     §8.5 and §9.3 match the code.
   * The catchability text needs S2's sentence.
   * The #246 coordination is inconsistent: DQ1.
5. **Tests fail with the change reverted.** Mutations applied to a copy of
   f5374f0, with the affected test file run in full:

| Mutation | Test file | Failing tests |
|---|---|---|
| A `move()` back to positional `index` and NA `target` | test-opal-verbs.R | 2 (partition/move; move N1) |
| B lookup reads month rows | test-opal-structure.R | **0** (S6) |
| C no month range check | test-opal-structure.R | 1 (#285 reservations) |
| D no outputs target and age checks | test-opal-structure.R | 1 (#285 reservations) |
| E `setting()` does not refuse `config_format` | test-opal-verbs.R | 1 (setting) |
| F no catchability rescale | test-opal-legacy.R | 3 (init_from; verbs edits; D5 test) |
| G `init_from()` does not uncentre | test-opal-legacy.R | 2 (init_from; recycled value) |

## Checked and found clean

* The centre helper matches `get_cpue_like()` line by line: creep multiplier, `ts` to year
  and season, units 1 = weight, `+ 1e-6`, omega exponent, the centre over
  each index's rows, and recycling of a length-1 q.
* The adapter's recompute builds priors after the rescale, so a lognormal
  prior median is centred and its SD is unchanged.
* The default-bounds check with relative 1e-12 applies only to
  `log_cpue_q`.
* `opal_from_legacy()` turns a short parameter list into `legacy_argument`
  (tested).
* All version_map writers write `month` NA: `opal_config()`/structure,
  `form()`, `vary()`, `spawning()`, `move()`, `process_error()`, and
  `opal_from_legacy()`'s extra rows.
* The verbs-versus-direct-edit `identical()` tests changed only by adding
  `month = NA_integer_` to hand-written rows. No assertion was weakened
  except the recompute path's `log_cpue_q`, which moved to `all.equal()`
  with tolerance 1e-12, or 1e-10 after an edited B0. That move follows
  from D5 and is in spec §8.5.
* No new `skip_*()`, no `options()` or environment changes, no files
  written. The tests leak nothing.
* `roxygen2::roxygenise()` on f5374f0 leaves the tree unchanged, so the
  man pages are current.
* R CMD check (`--no-manual --ignore-vignettes`, NOT_CRAN=true, built with
  `--no-build-vignettes`; vignettes not checked): Status 2 NOTEs (hidden files; R code possible problems, as on `dev`), tests `[ FAIL 0 | WARN 32 | SKIP 6 | PASS 10335 ]`, 964 s; matches the worker's numbers.
* Files the brief said to avoid are not touched: `R/config-defaults.R`,
  `R/opal-data-weights.R` and the 0.2.2 files (`opal-object.R`,
  `opal-fit.R`, `opal-lifecycle.R`, `opal-cache.R`).

## Addendum: head e500e67 (2026-12-15)

The orchestrator moved the target to e500e67: one commit on f5374f0 that
adds tests and docs for D5 conditions (a), (b) and (c), with no code
change. I reviewed `f5374f0..e500e67` and reran the checks on e500e67.

**Status of the findings at e500e67:**

* **S1 resolved.** `test-opal-legacy.R:917` takes the opakapaka MLE from
  `_reference/opaka-quickstart.rds` and first checks that the centre at the
  fit differs from the centre at the start (by more than 1e-3 per index).
  It then checks three things:
  * `init_from()` stores `exp(log_cpue_q - centre at the fit)`;
  * the adapter gives back the fitted `log_cpue_q` (1e-10);
  * a second `init_from()` changes nothing.

  This is the round-trip test condition (b) asked for.
* **S2 resolved for condition (a).**
  * Spec §5.12 (CONFIG-SPEC.md:917-922), `?opal_config_parameters` and
    `?opal_from_legacy` now say that the bounds and the prior median are
    exact only at the conversion vector.
  * `test-opal-legacy.R:891` checks the imported bounds and prior median at
    the source's vector, and that the adapter gives back the source's
    bounds (NULL) and prior medians.
  * Remaining nit: the test does not cover an edit that moves the
    conversion vector away from the source's (bounds after an edited B0).
    This is optional.
* **Condition (c) now has a test.** `test-opal-legacy.R:908` mocks
  `.opal_catchability_centre()` to stop and checks that the record path
  still reproduces opakapaka's data and parameters `identical()`.
* **S3, S4, S5 and S6 stand unchanged** (no code changed).
  * S4 relates to the new spec sentence "The record path (unchanged rows)
    does not run the conversion". That sentence is accurate, but after a
    catch or index edit the rows are unchanged while the centre moves, so
    the record's centred q no longer matches the stored uncentred q. Fix as
    in S4, or say so in that sentence.

**Each new test fails with the code it guards reverted.** Mutations on a
copy of e500e67, with `test-opal-legacy.R` run in full:

| Mutation | Failing tests |
|---|---|
| F no catchability rescale | 5, including both new tests on the conversion vector and the fit |
| G `init_from()` does not uncentre | 3, including the new fit round-trip test |
| H adapter converts even when the record applies (`!values_ok &&` removed) | 1: the new record-path test |

**Docs.**
* `roxygen2::roxygenise()` on e500e67 leaves the tree unchanged, so the
  two edited Rd files are current
* The new spec paragraph matches the code.

**Full suite and R CMD check on e500e67** (`--no-manual --ignore-vignettes`, NOT_CRAN=true): Status 2 NOTEs (the same two as on `dev`); tests `[ FAIL 0 | WARN 32 | SKIP 6 | PASS 10347 ]` (12 more than f5374f0); 994 s.

**Counts at e500e67: 0 blocking, 4 should-fix (S3-S6), 5 nits, 5 design
questions.** S1 and S2 are resolved.
