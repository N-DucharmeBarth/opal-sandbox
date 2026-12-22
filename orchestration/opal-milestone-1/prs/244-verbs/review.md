# #244 verbs: pre-PR review

Branch `244-verbs` (fork N-DucharmeBarth/opal) at d81c6cf, base upstream
`dev` 3efc6f8 (merge base checked). Diff `upstream/dev...d81c6cf`: 27 files,
+4051/-28 (R/opal-verbs.R, R/opal-verbs-form.R, R/opal-verbs-vary.R,
R/opal-config-summary.R, tests/testthat/test-opal-verbs.R, Rd, NAMESPACE,
_pkgdown.yml, CONFIG-SPEC §6.2/§9.3, two roxygen paragraphs). Worker
records read: sandbox `claude/opal-milestone-1-244-verbs` @ 6488a4e
(notes.md, pr-draft.md), brief, issue draft, scope comment, gap-routing,
STATUS (#244 early-design line, 2026-12-13).

Environment: R 4.6.2 from `shared/setup/install-r-opal.sh`, opal loaded
with `pkgload::load_all()` from the d81c6cf checkout. Probes and the
mutant runner are described under "What was checked".

**Counts: 0 blocking, 5 should-fix, 8 nits, 7 design questions.**

## Blocking

None.

## Should-fix

### S1. `timing()` on catch multiplies split rows when called again (verified)

`R/opal-verbs.R`, `timing()`, the `steps = NULL` catch branch (`old <- tm[split, ]`;
`rows <- old[rep(seq_len(nrow(old)), each = k), ]`).

Every existing split row is expanded into `k` rows. Rows from an earlier
multi-pulse call are expanded again, so the result has rows with the same
key. With the test configuration (`ll`'s annual catch is split over four
quarters):

```r
a <- timing(cfg, "catch", "ll", fraction = c(0, 0.5), share = c(.5, .5))
b <- timing(a, "catch", "ll", fraction = 0.25)
```

`b$timing` then has 24 catch split rows for `ll`, two per (year, step) with the
same fraction 0.25 and share 0.125 each. The §5.4 key (`process`, `target`,
`step`, `year`, `month`, `season`, `fraction`) is duplicated, and
`.opal_check_keys()` on it gives `setup_duplicate` ("24 rows with the same
..."). Calling `timing()` once more with `k = 2` gives four rows per step.
The shares still add up, so the catch total survives, but the table breaks
its own key, and a direct edit following §6.2 ("split rows keep their shares
and take the new fractions") would not do this.

Fix: first collapse the target's split rows to one row per
(`year`, `month`, `season`, `step`) with `share` summed over the old pulses,
then expand by the new pulses. Add a test that calls `timing()` twice
(2 pulses, then 1) and checks against the direct edit plus key uniqueness.

### S2. `form()` on one selectivity component turns off the other component of every fleet sharing it (verified)

`R/opal-verbs-form.R`, `form()`, the "One selectivity component per fleet"
loop.

The loop sets every version of the *other* component that the target uses to
`"none"`. Mirrors share versions, so this also switches off the other fleets
that use that version, and no message says so: `verb_form_shared` is issued
only for the component being set.

```r
m <- vary(cfg, "selectivity_length", "ps", by = mirror("ll"))
f <- form(m, "selectivity_age", "ps", "logistic")
```

In `f`, the `selectivity_length` version `ll` has form `"none"`. `ll` uses it
too, and its age component is also `"none"`, so `ll` now has no active
selectivity. There is no message and no error; setup would then run `ll`
with neither component.

Fix: if the other component's version is used by any target besides `t`,
give `t` its own copy of that version (a version named after `t` with form
`"none"`, plus its `version_map` rows), or stop with a `verb_value` error
naming the sharing fleets. At the least, issue `verb_form_shared` for the
other component as well. Add a test.

### S3. `devs(effect = "fixed")` estimates the deviation SD; spec says estimated only for random effects (verified)

`R/opal-verbs.R`, `.opal_write_deviations()`: `estimate = is.null(sigma)`.

The CONFIG-SPEC §6.2 `devs()` row (this PR's own text) says the
`<quantity>_deviation_sd` row is "`init` 0.2, estimated for random effects".
`vary(cfg, "catchability", "cpue", by = devs())` (default `effect = "fixed"`)
writes the row with `estimate = TRUE`.

With fixed (penalised) deviations, an estimated SD lets the objective decrease
without bound as SD -> 0 with deviations at 0 (or the reverse), the usual
reason SS3 and 0.2.0 fix sigma for penalised deviations. The
`process_error()` row in §6.2 says "else `init` 0.2, estimated" without the
random-effect condition, so the two spec rows disagree. `process_error(...,
effect = "fixed")` also gives `estimate = TRUE` (verified).

Fix: `estimate = is.null(sigma) && effect == "random"` in
`.opal_write_deviations()`, and align the `process_error()` spec row. Test
both effects.

### S4. Several verbs have no verb-equals-direct-edit test; 9 of 24 mutants survive (verified)

The PR text says "verb = direct edit for every verb". `identical()` tests
exist for `timing()` (catch, observations, spawning), `recruitment()`,
`spawning()`, `weights()`, `priors()`, `parameter_values()`, `setting()`,
`initial_state()` (initial F, depletion), `partition()`, `move()`, `form()`
(double normal), and `vary()` with `seasons()` and `mirror()`. There are only
partial checks (some columns) for `blocks()`, `partitions()`, `devs()`,
`process_error()`, `form()` on growth and double Richards, and
`initial_state(deviations = )`.

I ran the test file (137 expectations) against single-line mutants. Killed:
blocks step NA, devs index, double normal estimate slots, recruitment
estimate and bias adjustment, spawning without version_map row, mirror
without dropping versions, seasons version names, summary shared_with, move
index, split-row share, survival version form, setting integer coercion,
partition order. **Surviving** (test file passes unchanged):

| Mutant | Line changed |
|---|---|
| `partitions()` rows get `step = 1` instead of NA | vary.R `map_rows(NA_integer_, by$groups, names)` |
| `partitions()` copies no version rows (versions and parameters) | vary.R `.opal_copy_version()` in the partitions branch |
| deviations always `random = TRUE` | verbs.R `.opal_write_deviations()` |
| deviation SD `init` 1 instead of 0.2 | verbs.R `sigma %||% 0.2` |
| double Richards: all six slots estimated | form.R `.opal_selectivity_forms` |
| `initial_bias_adjustment` rows at 0 | verbs.R `initial_state()` |
| growth `t50` start formula changed | form.R `growth_t50` |
| growth SD start without the reference length | form.R `growth_sd_1` |
| `timing(process = "index", steps = )` ignores `steps` | verbs.R observation branch |

(The tenth surviving mutant, the dispersion row without `group`, is
equivalent because the default group is `"all"`; not counted.)

Fix: add full `identical()` tests for `vary()` with `blocks()`,
`partitions()` and `devs()` (including `random` and the SD row),
`process_error()`, `form()` double Richards and growth (t50 and SD rows with
`n_age`/CV rows present), `initial_state(deviations = TRUE/values)`, and
`timing(process = "index", steps = )`.

### S5. `setting()` refuses `n_age` even when it is unset, and its remedies name functions not on `dev` (verified)

`R/opal-verbs.R`, `.opal_settings_read_only` and `setting()`.

`opal_config()` does not write `n_age` (`setting(cfg, "n_age")` is `NULL`).
`setting(cfg, "n_age", 10L)` is refused with "rebuild the configuration with
`biology(n_age = )`", but `biology()` (#246) does not exist on `dev` or at
d81c6cf. The weight-bin settings point to `opal_from_legacy()` (#242, not
merged). Until #246 merges, a user therefore cannot reach the verbs that need
`n_age` (`form("selectivity_age", form = "fixed")`,
`initial_state(deviations = TRUE)`) except by a direct `settings` edit, and
the message sends them to a function that does not exist. Read-only "after
creation" (U6) is about values that rows already depend on, and an unset
`n_age` has no dependent rows.

Fix: allow setting a read-only setting that has no row yet (or only
`n_age`), or word the remedy as available-later ("set by biology(), #246;
until then edit `cfg$settings`"). Also, `min_age`'s remedy
`opal_config(dt = )` reads oddly; say that `min_age` follows `dt`.

## Nits

* **N1** `move()` after `vary(cfg, "movement", by = seasons())` (verified):
  `move()` hard-codes version `"base"`. Since `"base"` was dropped by `vary()`,
  `move()` adds a new `"base"` version with no `version_map` row (the map
  already has movement rows) and puts the new pair's rate only there. The new
  pair then has no effect in the seasonal versions, and
  `.opal_check_structure()` passes. Write the rate into every movement
  version in use (as `.opal_write_deviations()` does), or refuse once
  movement varies. Movement cannot run before stage 11, hence a nit.
* **N2** `weights()` dispersion row placement (verified): the new
  `length_comp_theta` row goes at the end of `parameters`, not after the last
  `composition_dispersion` row as the §6.2 placement rule says. After
  `weights(ll, dirichlet)`, then `initial_state(depletion = )`, then
  `weights(ps, dirichlet)`, the `ps` row comes after `initial_depletion`.
  Pass `.opal_last_row(p$quantity == "composition_dispersion")`.
* **N3** `vary()` over an existing pattern (verified): `blocks()` after
  `seasons()` copies only `cpue_s1` (the first row), giving `cpue_s1_2001`
  and `cpue_s1_2002`, and silently drops the seasonal pattern. `blocks()` on a
  mirrored target names the new versions after the source (`ll_2001`), so a
  later `vary(..., "ll", blocks(2002))` fails with "a pattern whose versions
  do not exist yet ('ll_2001' ...)", which does not explain why. Prefer an
  error or message when the target already uses more than one version or
  shares one, and name new versions after the target.
* **N4** `summary()`'s "Estimated parameters" counts random effects
  (verified: 26 for `process_error(cfg, "catchability")`, of which 12 are
  random). Either exclude `random` rows or report them separately; the test
  asserts `sum(estimate)` and would need the same change.
* **N5** `initial_state(initial_f = c(ps = 0.2))` removes the other
  fisheries' `initial_f` rows (verified; this follows the spec's "each
  replaces its existing rows"). Worth a sentence in `?initial_state`, since
  naming one fishery looks like an update of that fishery only.
* **N6** `spawning()` for a new pool (verified) leaves the configuration
  invalid until `recruitment()` is called for it (`setup_reference`), and
  until a spawning `timing` row exists (`fraction` given), otherwise
  `setup_timing_missing`. Write the default spawning timing row (fraction 1,
  as `opal_config()`) for a new pool, and say in the help that
  `recruitment()` is needed too.
* **N7** Messages naming `biology()` (`verb_no_rows`, `verb_form_values`,
  the `initial_state()` deviations message) point to #246. That is fine if
  #246 lands in the same milestone, but the help pages should not present
  it as available.
* **N8** `form()` with the form a version already has resets its parameter
  rows to the defaults, losing user `init`/bounds/priors. This follows the
  spec ("replaced by the form's defaults"), but a no-op form call that wipes
  user values is a surprise; a message or keeping the rows when the form is
  unchanged would help (see DQ4).

## Design questions (DESIGN.md §2, 6, 7, 8, 11; never blocking)

* **DQ1 Verb names (§11).** I agree with the worker's PR text. `partitions()` (a
  pattern), `partition()` (a verb) and the `partitions` table; `seasons()` and
  the `seasons` data table; `setting()` and `settings`. The `by_blocks()` /
  `by_seasons()` / `by_partitions()` / `by_devs()` / `by_mirror()` option
  removes both collisions and reads well in `vary(by = by_seasons())`.
* **DQ2 Recruitment deviations per pool (§7 "spawning pools can be more than
  one").** `recruitment()` rewrites the global `recruitment_deviation` rows
  from one pool's map: with two pools on different maps, the last call wins
  and the other pool's `deviations` column no longer describes the rows.
  Keying deviation rows by pool (`target` = pool) now would avoid a later
  layout change.
* **DQ3 One active selectivity component (§7 "keeps a length component and an
  age component").** `form()` switching the other component to `"none"` is
  the stage 1a rule. Keep it in one place (it is) and drop it at stage 5,
  where it otherwise quietly prevents both components.
* **DQ4 `form()` as a reset.** Should `form(cfg, q, t, <current form>)` be a
  no-op? Today it is the only verb way to get the defaults back, which is
  useful but should be stated.
* **DQ5 Dirichlet dispersion fixed at 1.** The spec writes the theta row fixed
  (`init` 1). A user choosing Dirichlet usually wants theta estimated;
  confirm the default, or say in `?weights.opal_config` to follow with
  `parameter_values(..., estimate = TRUE)`.
* **DQ6 `move()` keys (§7 movement by age, sex, season; any number of areas).**
  The keys are `group` = area moved from and `index` = position of the area
  moved to among the areas of `partitions`. An index that depends on the
  order of `partitions` rows is fragile: re-running `partition()` with areas
  reordered silently changes what each rate means. The worker's suggestion of
  a `to` column (or an area name in `target`) would be more robust.
* **DQ7 Fixed selectivity at length.** The worker raised this; it needs a
  parameter name (`selectivity_at_length`) in §5.12 so that `form(...,
  "fixed")` on the length component is representable (§7, "converters write
  the configuration tables").

## Likely conflicts with #242 (R/opal-legacy.R, legacy preset)

#242 is not on the fork yet; these come from its sandbox notes.
* `_pkgdown.yml`: both append to the "Configuration" reference block after
  `opal_config_likelihood` (#244 adds `summary.opal_config` there, #242
  `opal_from_legacy`, `init_from`): a certain textual conflict, easy to
  resolve.
* `dev/CONFIG-SPEC.md`: #242 edits the end of §6.1 (`init_from()` row), and
  #244's §6.2 hunk starts three lines later, so a conflict is likely. §8.x
  versus §6.2/§9.3 otherwise do not overlap.
* `NAMESPACE`: regenerate with roxygen after the second merge.
* `R/opal-config.R`: #244 does not touch it, so no conflict. The interaction
  is benign: #242 sets origin `"preset"` and the verbs set `"user"`.
* `setting()` treats `preset` as read-only, which fits #242.

## What was checked and found clean

* Merge base is 3efc6f8 (= upstream `dev`); the diff touches no engine,
  fit, or saved-object code, and `R/opal-object.R`/`R/opal-fit.R` (0.2.2
  maintenance) are untouched.
* Test file `test-opal-verbs.R`: 137 pass at d81c6cf (matches the notes).
* Invariant 10 / principle 1: every verb only assigns configuration tables;
  none stores state, calls setup, or writes columns outside §5; read-only
  settings refused (`dt`, `length_bin_width` tested; `n_age` see S5);
  `setting()` validates through `.opal_check_settings()` and issues
  `config_catch_method_stage` for non-harvest-rate methods.
* `vary()`/`mirror()` rows against CONFIG-SPEC §5.5-5.6 and #241's
  `.opal_check_structure()`: version names, per-step `version_map` rows
  (`step` integer, group `"all"`), unused versions removed with their
  parameters, mirror self/loop detection (`verb_mirror_self` for self,
  reverse, and partial sharing). Mirror, seasons, partitions and devs
  outputs pass `.opal_check_structure()`. `partition()` after
  `partitions()` leaves stale group references, which setup reports clearly
  (`setup_reference`), so it is not reported as a finding.
* `weights()` Dirichlet rows against #240's registry: parameter
  `length_comp_theta`/`weight_comp_theta`, quantity
  `composition_dispersion`, `target` the fleet, `group` of the likelihood
  row, `init` 1, fixed; multinomial removes them (round trip identical).
  Distribution names come from `.opal_likelihood_components`.
* Accepted defaults (STATUS #244 early-design line) are all implemented as
  recorded: `parameter_values()`; form slots logistic 1-2, double normal
  1-4, double Richards 1, 2, 4, 5 with the `.opal_form_defaults()` hook;
  split rows kept; version naming; SD init 0.2; `spawning()` writes the
  pool's `stock_recruit` version named after the pool (§5.8); read-only
  list including `preset`; new `verb_*` ids in §9.3. The brief's "0.2.0
  `get_map()` estimate rules" was superseded by the accepted scope-comment
  slots, which is recorded.
* Exports: none of the 17 new names is exported by base, stats, utils,
  methods, dplyr, ggplot2, RTMB, tidyr, purrr, r4ss or data.table. `weights`
  is an S3 method of `stats::weights()` (importFrom added; masks nothing).
  No package, `dev/` or `data-raw/` code, and no sandbox script, defines or
  calls functions with these names (local `setting <-` helpers in
  `opal-config.R` and the summary are function-scoped and harmless).
* pkgdown: all 15 new Rd topics are in `_pkgdown.yml`.
* Messages: ids and texts match §9.3 as rewritten; error classes are tested
  for the main misuse cases.
* No leaks in the test file: no `options()`, env vars, RNG, files or
  `setwd()`; no `skip_*()`; nothing weakened elsewhere (only new tests).
* Saved-fit contract: unchanged (v6); no checksum, golden or `timing-ab`
  harness change, and no `opal_globals()` impact (verbs are not on the MCMC
  worker path).

Not rerun here: the full `R CMD check` and the on-CRAN-skipped files (the
worker reports 0 errors/warnings, FAIL 0). The diff changes no code those
tests exercise besides the `stats` import.
