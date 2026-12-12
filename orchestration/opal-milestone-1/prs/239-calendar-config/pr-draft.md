Title: Calendar and opal_config() (model years, steps, data-row timing, settings)

## What this changes

Closes #239 (milestone "Configuration contract and stage 1a").

`opal_config(data, dt, catch_method, ...)` (new, exported) returns one
`opal_config` object holding every configuration table of
`dev/CONFIG-SPEC.md` section 5, with defaults from the data.

* **Calendar** (`cfg$calendar`, spec §5.1): one row per step (`step`,
  `year`, `step_in_year`, `t_start`, `dt`), derived from `first_year`,
  `last_year`, `dt` and `year_start_month`. A model year starts in
  `year_start_month` and is named by the calendar year it ends in.
  `first_year` and `last_year` default to the model years of the data.
* **Settings** (`cfg$settings`, §5.2): one row per setting, including
  `preset`; global settings take no target. The settings include the
  model's units (`length_units` "cm", `mass_units` "kg", `count_units`
  "1000s"; named units only). `n_age` (#246) and the bin settings
  (#241/#243) are added by their PRs.
* **Catch method**: `"harvest_rate"` (default, with
  `config_catch_method_default`), `"pope"` and `"continuous"`. Only
  `"harvest_rate"` runs on today's engine. The other two are kept, with a
  message naming the stage that adds them (`config_catch_method_stage`).
  `preset = "legacy"` with another method gives `config_legacy_method`.
* **Data-row timing** (§4.1-4.3, with the rules decided for #239):
  * a row covers months (its month, its season's months, or its year);
  * a season across the year end is named by the year it ends in, with
    its midpoint on the unwrapped months (Dec-Feb of 2001 is mid-January
    2001);
  * a catch row whose months span several steps or model years is split by
    month share (`config_catch_split`), and the shares are `timing` rows
    that can be edited;
  * indices and compositions go to the step that contains their midpoint.

  Split rows apply to their data row only and win over rows without a
  year. The internal `.opal_catch_steps()` resolves the catch per fleet and
  step, for #243. The default calendar starts in the model year of the
  earliest catch month (`config_years_extended`). To keep the data's first
  year, give `first_year`: a December part is then dropped, with
  `config_outside_calendar`.

  Catch rows with value 0 mean no catch: they set no model year, split or
  timing row.

  On this engine every fraction in `timing` is 0 (§5.13). The data-driven
  fractions and the catch-weighted pulse are computed by internal helpers,
  tested here, for stage 6.
* **Other tables** (`partitions`, `partition_groups`, `versions`,
  `version_map`, `recruitment`, `spawning`, `parameters`, `likelihood`,
  `outputs`, `phases`) are present with their columns and no rows, for
  #240 and #241.
* **Round trip**: `opal_config(cfg)` checks the structure (tables, columns,
  types, the data, the settings, and that the calendar matches the
  settings) and returns `cfg` unchanged (`identical()`).
* `print()` method.
* **Fleets with no data** (e.g. after empty composition samples were
  dropped) are kept, with a message (`config_fleet_no_data`).

`opal_data()` (#238) changes:

* A season must be one run of consecutive months, circularly
  (`data_seasons_noncontiguous`). Dec-Jan-Feb is consecutive.
* Seasons above the integer range are `data_season_range` (they were
  `data_seasons_uneven`).
* Overlapping times are now checked on calendar months: a Dec-Feb row of
  2001 covers December 2000. `data_time_overlap` names the clashing
  calendar month.

`plot.opal_data()` (#256) places rows with the same helper as the
configuration. Its December rule is unchanged, now as the rule rather than
a provisional one.

`dev/CONFIG-SPEC.md`:

* §3.5: consecutive seasons and year-end naming.
* §4.1-4.3: months of a row, exact steps, the split rule with the Dec-Feb
  example, observations at their midpoint.
* §5.4: `share` for split catch rows, and the catch rows `opal_config()`
  writes.
* §9.1 and §9.2: new ids and the updated texts.
* §11: #239's scope.

`dev/DESIGN.md` §11: the year-end seasons question now points to the spec.
`_pkgdown.yml`: new "Configuration" section.

New condition ids:

* `data_seasons_noncontiguous` (E)
* `config_argument` (E)
* `config_calendar` (E)
* `config_structure` (E)
* `config_catch_method_stage` (M)
* `config_fleet_no_data` (M)
* `config_years_extended` (M): the calendar starts before the data's first
  `year` because a catch row reaches into the previous model year

Implemented from the spec:

* `config_dt_default`, `config_dt`, `config_catch_method_default`,
  `config_catch_method`, `config_preset`, `config_legacy_method`,
  `config_year_start`, `config_outside_calendar` and `config_catch_split`;
* `setup_calendar` and `setup_setting` (from the round-trip check).

No numbers change: the engine, the model contract (v6) and every bundled
fit are untouched.

## Verification

See the worker notes (sandbox
`orchestration/opal-milestone-1/prs/239-calendar-config/notes.md`): full
test suite, `R CMD check`, `pkgdown::check_pkgdown()`.

## NEWS entry

```
* `opal_config()` creates the configuration of an assessment from its
  `opal_data()`: the calendar (model years named by the calendar year they
  end in, `year_start_month`, steps of `dt`), the settings including the
  model's units, the catch method, and the timing of each catch and
  observation row. Catch reported for periods longer than a step, or for a
  season across the year end, is split across the steps by month share,
  with shares in `cfg$timing` that can be edited. The other configuration
  tables are present, empty, for later versions. `opal_config(cfg)` returns
  a configuration unchanged after checking it (#239).
* `opal_data()`: a season must be consecutive months (December-February
  counts), and a season across the year end is named by the year it ends
  in; overlapping times are checked on calendar months (#239).
```

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2F5r1XVXnyUTaXGn3o
