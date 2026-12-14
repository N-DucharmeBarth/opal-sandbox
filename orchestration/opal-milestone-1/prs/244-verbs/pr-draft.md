Title: Configuration verbs (timing(), vary(), form(), weights(), priors(), parameter_values(), setting(), ...)

## What this changes

Closes #244 (milestone "Configuration contract and stage 1a").

The configuration verbs of `dev/CONFIG-SPEC.md` §6.2, with the scope the
project lead added on #244. Each verb takes an `opal_config` first and
returns it, holds no state, and only writes configuration-table rows
(DESIGN.md principle 1, invariant 10). For every verb a test shows that the
verb and the equivalent direct table edit give `identical()`
configurations. Each verb's help page lists the rows it writes and has an
example. Options today's engine cannot run are written as rows;
`opal_setup()` (#243) rejects them with the stage that adds them.

Rows a verb writes or changes get `origin = "user"`. So that a direct edit
can reproduce a verb exactly, rows are placed by one rule (§6.2): replaced
rows give way to the new rows at the first replaced row's position; new
rows go after the last row of the same kind; row names are reset.

**Verbs** (new files `R/opal-verbs.R`, `R/opal-verbs-form.R`,
`R/opal-verbs-vary.R`):

* `timing(cfg, process, target, fraction, steps, fraction_end, share)`:
  catch pulses and intervals, observation, spawning and movement fractions
  (`timing`). Catch split rows (data rows spanning several steps) keep
  their shares.
* `recruitment(cfg, pool, delay, fraction, group, share, deviations)`: the
  spawning-to-settlement link (`recruitment`); a new deviation map rewrites
  the recruitment deviation and bias-adjustment rows.
* `spawning(cfg, pool, group, fraction, output, share)`: `spawning` rows,
  the pool's spawning fraction, and a new pool's stock-recruit version.
* `form(cfg, quantity, target, form, basis)` (new in the spec): the form
  of the versions a target uses, and the form's default parameter rows.
  Selectivity: slots 1-6 at 0, estimated logistic 1-2, double normal 1-4,
  double Richards 1, 2, 4, 5; the double normal's fixed slots 5-6 start at
  -9 with bounds -10 to 7 (the estimated slots keep -7 to 7). `"fixed"`
  writes `selectivity_at_age` (per age class) or the new
  `selectivity_at_length` (per model length bin) rows. A form on one
  selectivity component switches the other, when active, to `"none"` for
  the target and every fleet sharing the changed version (one active
  component in stage 1a; a fleet whose other component is itself shared
  gets its own `"none"` version). Catchability `"estimated"`/`"analytic"`.
  Growth and growth variability keep the rows every form shares and write
  the new form's own rows with opal 0.2.0's `get_parameters()` starting
  rules, from the version's own rows (growth inputs of a growth-variability
  version from the growth version of the same name). A form the version
  already has resets the form's rows (selectivity and catchability: all
  rows; growth and growth variability: the form's own rows that have a
  default), with a message when there is something to reset. Mirrored or
  varied targets change every version they use, with a message.
* `vary(cfg, quantity, target, by)` with `by_blocks()`, `by_seasons()`,
  `by_devs()`, `by_mirror()` and `by_partitions()`: versions and
  `version_map` patterns (e.g. `vary(cfg, "catchability", "llcpue", by =
  by_seasons())`, four quarterly versions). A selectivity mirror keeps one
  active component per fleet, as `form()` does.
* `process_error(cfg, quantity, type, effect, sigma)`: deviations on every
  version of a quantity, or survival deviations.
* `initial_state(cfg, method, initial_f, deviations, depletion)`: the
  setting and the initial F, deviation and depletion rows.
* `partition(cfg, sex, areas, morphs)` and `move(cfg, from, to, fraction,
  by)`: partitions, their groups, and movement rows. `partition()` refuses
  levels whose names, joined with `"_"`, give the same partition twice.
* `weights(cfg, component, target, group, ...)`: the S3 method
  `weights.opal_config()` of `stats::weights()` (masks nothing). Writes
  `lambda`, `use`, `distribution`, `var_adjust`, `n_cap` and (new in the
  spec) `add_to_comp`, `min_size`, `max_size`, `tails`, `form` and
  `length_time`; a Dirichlet distribution adds the fleet's
  `composition_dispersion` row, multinomial removes it.
* `priors(cfg, parameter, ..., prior, par1, par2, lambda, index, quantity,
  group)`: prior columns of matched parameter rows; `par1 = "init"`
  centres each prior on its start value, and vectors give one value per
  matched row; `quantity` tells the two selectivity components apart.
* `parameter_values(cfg, parameter, ..., init, lower, upper, estimate,
  phase, index, quantity, group)` (new in the spec): start values, bounds,
  estimation and phases of matched parameter rows.
* `setting(cfg, name, value, target)` and `setting(cfg, name)` (new in the
  spec): change or read a setting. The calendar, age and grid settings and
  `preset` are read-only once set (rebuild with `opal_config()`); one with
  no row yet (e.g. `n_age`) may be set once. Other values are checked as
  setup checks them.

**`summary.opal_config()`** (`R/opal-config-summary.R`): per fleet the
selectivity component, form and versions and the fleets sharing them, and
the composition likelihood use and weights; per index its catchability and
likelihood; the number of estimated parameters (fixed and random effects
separately); non-default settings; the calendar and the length grid.

`dev/CONFIG-SPEC.md`: §6.2 (the rows each verb writes, the new verbs, row
placement) and §9.3 (texts as implemented; new ids `verb_value`,
`verb_unknown_setting`, `verb_no_rows`, `verb_setting_read_only`,
`verb_form_shared`, `verb_form_reset`, `verb_form_values`), §5.12
(`selectivity_at_length`) and §9.5 (`stage_selectivity_form`, stage 5). The pkgdown reference has a new
"Configuration verbs" section.

No numbers change: the engine, the scientific contract (v6) and every
bundled fit are unchanged; no existing function changes behaviour.

## Design questions (DESIGN.md §11, §2, §6, §7)

* **Verb names** (§11, "are `timing()`, `recruitment()` and `vary()` clear
  to users coming from SS3 and MULTIFAN-CL?"). Decided by the project lead
  in this PR: the `vary()` patterns are `by_blocks()`, `by_seasons()`,
  `by_devs()`, `by_mirror()` and `by_partitions()`, so they no longer
  collide with the verb `partition()`, the `partitions` table or the
  `seasons` data table. `timing()` and `form()` are generic words, easy to
  read in a pipeline; `setting()` reads beside the `settings` table.
* **`form()` estimate defaults.** opal 0.2.0's `get_map()` fixes every
  selectivity slot; the per-slot defaults above follow the scope comment.
  #246 replaces the start values through one hook (`.opal_form_defaults()`).
* **Fixed selectivity at length.** Decided in this PR: a new parameter
  `selectivity_at_length` (CONFIG-SPEC §5.12, the parameter registry;
  `index` the model length bin; no 0.2.0 field, runs from stage 5).
  `form(cfg, "selectivity_length", fleet, "fixed")` writes one row per
  model length bin (`init` 1, fixed), as `selectivity_at_age` per age class.
* **DESIGN.md §5.7** lists the verbs without `form()`,
  `parameter_values()`, `setting()` and `summary()`: an end-of-wave update.
* Movement rates (`move()`) are keyed by `group` (area moved from) and
  `index` (position of the area moved to among the areas of
  `partitions`); reordering the areas changes what a rate means. A `to`
  column (stage 11b) would be more robust (follow-up).
* Recruitment deviations are global rows; with several pools on different
  deviation maps, `recruitment()` for one pool rewrites them for all.
  Keying them by pool is a follow-up before stage 7.

## Verification

* `R CMD check --no-manual --ignore-vignettes` (R 4.6.2) at each commit,
  last at the head: 0 errors, 0 warnings, 2 NOTEs already on `dev` (the
  hidden `.renvignore`; `head`/`tail` in the composition files); tests OK.
  At the first commit: FAIL 0, PASS 9133, SKIP 16 (on-CRAN, benchmark and
  self-test skips), and the 7 files skipped on CRAN, run with
  `NOT_CRAN=true`: FAIL 0 (golden Opakapaka 97 passed).
* `tests/testthat/test-opal-verbs.R`: 41 tests, 210 expectations, 0
  failures: verb = direct edit (`identical()`) for every verb and pattern;
  messages; pipeline round trip through `opal_config()`; summary. Each
  review fix has a test that fails on the commit before it; single-line
  mutants of the verb code that the tests at first missed (12 in two
  reviews) are now killed.
* Examples of every new help page run.

## NEWS

```
* Configuration verbs (#244): `timing()`, `recruitment()`, `spawning()`,
  `form()`, `vary()` with `by_blocks()`, `by_seasons()`, `by_devs()`, `by_mirror()` and
  `by_partitions()`, `process_error()`, `initial_state()`, `partition()`,
  `move()`, `weights()` (an `opal_config` method of `stats::weights()`),
  `priors()`, `parameter_values()` and `setting()`. Each takes and returns
  an `opal_config`, writes only rows of its tables, and equals a direct
  edit of them (`dev/CONFIG-SPEC.md` section 6.2). `summary()` of an
  `opal_config` shows each fleet's selectivity, mirrors and weights, each
  index's catchability, the number of estimated parameters and the
  settings changed from the defaults.
```

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2F4jnTx2XRUrRXj4Dh
