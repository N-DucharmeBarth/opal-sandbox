Title: Stage 1a configuration specification (dev/CONFIG-SPEC.md)

## What this changes

Issue: #237 (milestone "Configuration contract and stage 1a")

Adds `dev/CONFIG-SPEC.md`, the written specification of the stage 1a
interface, so that #238-#248 implement one design:

* the `opal_data()` tables (`fleets`, `catch`, `indices`, `compositions`,
  `seasons`) with columns, types, keys, NA rules and defaults, including
  generalised size compositions on their own bins and the reserved
  partition columns of #234;
* how calendar data become steps and fractions (#235): month and season
  midpoints, `year_start_month`, coarser and finer catch, event order at one
  instant, the biology interpolation switch, composition form and length time;
* the configuration tables (`calendar`, `settings`, `partitions`,
  `partition_groups`, `timing`, `versions`, `version_map`, `recruitment`,
  `spawning`, `parameters`, `likelihood`, `outputs`, `phases`), with the partition-group
  column of #233 and the catch-method settings of #236; parameters in
  fishery-term units (init, bounds and priors) with the engine conversion of
  each, selectivity in engine slots for now; defaults that
  follow the engine (`"harvest_rate"` in stage 1a, Pope from stage 6,
  continuous F from stage 10);
* signatures of `opal_data()`, `opal_config()`, `biology()`, `opal_setup()`,
  `opal_from_legacy()` and the verbs, and the rows each verb writes;
* string names for every 0.2.0 integer option code;
* the legacy preset and the adapter mapping for every field of the data
  list, parameter list and map of `opal_baseline`, `opakapaka` (quickstart
  inputs), `wcpo_bet` and `io_yft`, with the temporary legacy record that
  keeps the adapter's output `identical()` to the source lists, and a
  second test of the recompute path (tables only) with its known
  exceptions;
* the setup-message catalogue (ids, conditions, texts), including the
  "not available on this engine until stage N" messages;
* open questions, and an appendix of engine notes for stage 1b from the
  milestone prototypes.

Also `^dev/CONFIG-SPEC\.md$` in `.Rbuildignore`. `dev/DESIGN.md` is not
edited here; suggested pointer for the decisions PR (end of §5.7): "The
stage 1a specification of these tables, functions and messages is
`dev/CONFIG-SPEC.md`." 

## Numerical impact

Documentation only; no R code, data or tests change.

- [x] No change to model output

## Checks

* Every field of the four bundled models' data lists, parameter lists and
  maps (including `cpue_data` columns) is named in the adapter mapping
  (checked with a script against the installed package).
* The recompute path was run on the bundled models: compositions through
  `prep_lf_data()`/`prep_wf_data()` from long counts, and parameter values,
  prior means and `get_bounds()` values through table units and back (all
  bit-identical, selectivity kept in engine slots). The composition
  differences are listed in section 8.5.
* A pre-PR review (2 blocking, 12 should-fix, 8 nits, 5 design questions)
  was applied before opening.
* Reviewed against `dev/DESIGN.md` §2 (principles 1 and 3), §6 and §7.

## Decisions in schema form

| Decision | Where it lives in the specification |
|---|---|
| #233 flat partition axis, length one now | `partitions`, `partition_groups`; `group` columns in `version_map`, `recruitment`, `spawning`, `parameters`; `outputs.by_partition` |
| #233 no time dimension in the state | `outputs` (ADREPORT set), Appendix A |
| #234 v7 reserves sex, areas, morph, natal origin only | `partitions` columns; `fleets.area`, `compositions.sex`; no reserved data tables (`data_table_planned`) |
| #235.1 exact fractions; monthly interpolation grid; switch at `12*dt + 2`; user-settable | 4.5; `settings.biology_timing`, `biology_grid_months` |
| #235.2 `year_start_month`; year named by its end | `settings.year_start_month`; `calendar.year` |
| #235.3 equal seasons from January by default | `seasons` default, `data_seasons_default` |
| #235.4 coarser catch split equally, editable | `timing.share`, `config_catch_split` |
| #235.5 finer catch: one pulse at the catch-weighted month; monthly pulses; piecewise-constant F | `timing` catch rows (`fraction`, `fraction_end`, `share`); `config_catch_pulse_month`, `config_catch_spread` |
| #235.6 observation times; composition form and length time per fleet | `timing` observation rows keyed by data time; `likelihood.form`, `likelihood.length_time` |
| #235.7 ties; `f = 1` step boundary | 4.4 |
| #236 continuous F: 3 Newton steps, smooth cap, catch penalty | `settings.newton_steps`, `f_cap`, `catch_penalty_cv` |
| Default catch method follows the engine | `settings.catch_method`, 5.13, `config_catch_method_default` |
| Fishery-term units, converted by setup | `parameters` (`init`, bounds, priors), 5.12 |
| Catch weight-at-age at removal; mid-step under continuous F | 4.6 |
| ADREPORT set (0.2.0's four; per-partition opt-in) | `outputs` |
| DESIGN.md §9: weights in likelihood, prior lambdas in parameters | `likelihood.lambda`; `parameters.prior_lambda` |
| Invariants 9, 10 | section 7, `setup_integer_code`, `setup_option`; section 6.2 |

## Design questions for review

* `weights()` is specified as an S3 method of `stats::weights()`, so opal
  masks nothing.
* Selectivity stays in engine slots in stage 1a (its SS3-term conversion is
  not elementwise, not injective and not bit-exact); a fishery-term form
  comes with the stage 5 helper (section 10, question 2).
* Verb names remain DESIGN.md §11's open question; to be raised in #244.

No NEWS entry: the file is not part of the built package.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HmDAm9bvusWvSvfzV
