Legacy preset: import opal 0.2.0 models as configurations, and the temporary adapter (#242)

Closes #242. Part of milestone "Configuration contract and stage 1a"
(dev/DESIGN.md §5.7, §6 invariants 4 and 5, §8.1 stage 1a;
dev/CONFIG-SPEC.md section 8). Branch `242-legacy-preset` (head f3335dd)
on `dev` 6e7878b, after the configuration verbs (#244, PR 282).

## What changes

* `opal_from_legacy(data, calendar, parameters, map, bounds, random, phases)`
  (new, exported): turns an opal 0.2.0 model into an `opal_config` with
  the legacy preset. Observations become `opal_data()` tables in calendar
  time (fleets `"fleet_01"`, ..., indices `"index_1"`, ...); every value,
  bound, prior, map level, phase, random effect and likelihood weight
  becomes rows of the configuration tables in table units; the source's
  selectivity forms, growth form and biology vectors become `versions`
  rows. An internal record keeps the lists' layout (storage modes,
  attributes, engine-unused columns) and hash-guarded copies of the values
  and composition fields, so the round trip is bit-exact.
* The adapter (internal `.opal_adapter(cfg)`, removed in stage 1b) writes
  the 0.2.0 data list, parameter list, map, bounds, random effects and
  phases from a configuration. Every field is derived from the tables; the
  record's copies are used only while the rows they came from are
  unchanged (else `setup_legacy_recomputed`). It also writes
  * an index whose catchability versions differ by step (e.g. one longline
    series with a q per quarter) as separate 0.2.0 indices (gap U1);
  * a mirror written as `version_map` rows (two fleets, one selectivity
    version) as copies of the version's slots sharing map levels (gap A1).
* `init_from(cfg, fit)` (new, exported; gap A3): writes a fit's estimates
  into `parameters.init`.
* `opal_from_legacy(bounds = )` takes the bounds `opal_obj()` takes: over
  the fixed effects only (random effects excluded, as in `obj$par`); the
  adapter writes them the same way, and bounds set on a random effect are
  reported as unused (`setup_legacy_random_bounds`).
* What this engine cannot run is rejected with the stage that adds it,
  including spawning output other than spawning potential
  (`stage_spawning`) and a composition sample-size cap on some fleets only
  (`setup_likelihood`); a scalar likelihood term with `use = FALSE` gets
  weight 0.
* `opal_config(preset = "legacy")`: rows written as defaults have origin
  `"preset"` (rows set by the data keep `"data"`).
* The configuration verbs (#244) work on imported configurations: they
  keep the record, and what they change (forms, mirrors, priors, values,
  weights, settings) is recomputed by the adapter, or rejected with the
  stage that adds it (other timing, blocks, deviations, fixed selectivity).
* `parameter_values(phase = )` now says (message `verb_phase_table`) when
  `cfg$phases` has rows and so replaces the `phase` column, as after
  importing explicit 0.2.0 phases.
* `dev/CONFIG-SPEC.md` section 8 updated: element placement under
  versions and mirrors, map labels, the bounds/random/phases rule, the U1
  rule, rows for `wf_addtocomp`, `wf_tails`, `wf_edge_tol`, the composition
  cap, upper edges and `lf_allow_misaligned` (gap A11), the record's
  `catch` entry and hash coverage, and what is not imported (`n_season > 1`,
  `sel_fa_external`). §5.3: origin under the legacy preset; §6.1:
  `init_from()`.

No numerical change and no contract bump: the engine is untouched, and the
golden Opakapaka model built through `opal_from_legacy()` and the adapter
has the identical objective and gradient.

## Tests

* For `opal_baseline`, `opakapaka` (quickstart), `wcpo_bet` and `io_yft`:
  `identical()` between the source data list, parameter list and map and
  the adapter's output after `opal_from_legacy()`; with the record dropped,
  every field recomputed from the tables equals the source (CONFIG-SPEC 8.5
  exceptions only).
* Golden Opakapaka test (`test-golden-opaka.R`): the model built through
  the legacy path gives the identical objective and gradient at the
  reference start and MLE.
* The verbs on an imported model: `form()`, `priors()`,
  `parameter_values()`, `weights()`, `vary(by_mirror())` and `setting()`
  reach the 0.2.0 inputs; `timing()`, `by_blocks()` and `by_devs()` are
  rejected with their stage ids.
* Edits recompute with a message; bounds, random effects and both phase
  forms round-trip; the -1 missing-catch code; one series with quarterly
  catchability equals four series; mirrors; `init_from()`; message ids.

Verification on f3335dd: `R CMD check --no-manual --ignore-vignettes`
(NOT_CRAN): 2 NOTEs, as on `dev`; tests 0 failures (10246 passed); `check_pkgdown()`
not run here (the `quarto` R package is missing); both new topics are in
`_pkgdown.yml`.

## NEWS entry

```
* `opal_from_legacy()` imports an opal 0.2.0 model (data list, parameter
  list, map, bounds, random effects and phases) as an `opal_config()` with
  the legacy preset, and an internal adapter writes the 0.2.0 inputs back
  from a configuration, identical for the bundled models (#242).
  `init_from()` writes a fit's estimates into the parameters table. Under
  `opal_config(preset = "legacy")`, default rows have origin `"preset"`.
* `parameter_values()` says when its `phase` is replaced by the rows of
  `cfg$phases`.
```

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2ErvsNVb5xHwcjaoG3
