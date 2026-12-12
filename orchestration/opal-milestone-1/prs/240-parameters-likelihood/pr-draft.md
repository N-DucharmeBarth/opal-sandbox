Title: Parameters and likelihood tables with defaults from the data (opal_config())

## What this changes

Closes #240 (milestone "Configuration contract and stage 1a").

`opal_config()` now fills two of the configuration tables #239 created
empty: `cfg$parameters` (every estimated or fixed numeric input, one row per
element, in fishery-term units) and `cfg$likelihood` (the weight and options
of each data set). `cfg$phases` stays empty by default. The tables are
built in their own files, from one call in `opal_config()`.

* **`parameters` defaults** (`R/config-parameters.R`), all for partition
  group `"all"`:
  * per index series (version = the index name): `catchability` 1,
    estimated, bounds 0.001-10 (0.2.0's `get_bounds()` in table units);
    `index_creep` 0, `index_extra_sd` 0 and `index_hyperstability` 1,
    fixed (the values that switch each term off, as in 0.2.0);
  * per fleet with length (weight) compositions: `length_comp_theta`
    (`weight_comp_theta`) 1, fixed (used only by the Dirichlet
    likelihoods);
  * per step: `recruitment_deviation` 0, estimated, bounds -5 to 5, and
    `recruitment_bias_adjustment` 1, fixed.

  Stock-recruitment, biology, growth and selectivity rows come with
  `biology()` and the data-derived starting values (#246);
  `initial_f`/`initial_deviation` with `initial_state()` (#244).
* **`likelihood` defaults** (`R/config-likelihood.R`): one row per index
  series (lognormal), one per fleet with length compositions and one per
  fleet with weight compositions (multinomial, `var_adjust` 1, no cap,
  `add_to_comp` 1e-8, accumulated tails, form `"auto"`, lengths at the
  observation time), and one row each for the recruitment,
  initial-recruitment, prior and penalty terms; all used, weight 1. The
  table gains a key column `group` (partition group, default `"all"`), so
  per-sex composition weights need no layout change later.
  `min_size`/`max_size` `NA` mean the ends of the model's grid, so the rows
  hold when the grid changes.
* **Conversions for setup and import** (internal, for #242 and #243): the
  CONFIG-SPEC §5.12 registry of every parameter (0.2.0 name, estimation
  transform, `dt` scaling, 0.2.0 bounds), conversion of values and bounds
  between table units and the engine scale, and of priors (a lognormal
  prior on a log-transformed parameter is a normal prior on the estimation
  scale; others convert linearly or are not representable). No setup
  validation and no new condition ids: content checks are `opal_setup()`'s
  (#243).
* **Docs**: new help topics `?opal_config_parameters` and
  `?opal_config_likelihood` (columns, units, defaults, the planned verbs
  `priors()` and `weights()`), linked from `?opal_config`; both in the
  pkgdown "Configuration" section.
* **`dev/CONFIG-SPEC.md`**: §5.9 and §5.10 gain the default rows; §5.10
  the `group` key column; §5.9
  states that an unbounded log-transformed parameter has table bounds 0 and
  Inf; §5.10 that `min_size`/`max_size` NA are the grid ends; §6.1 who
  writes the parameters defaults (#240's structure rows, #246's values);
  §8.3 the recompute rule for map levels (numeric order when every label is
  a whole number, as in 0.2.0's maps: first-appearance order would reorder
  `par_sel`'s levels in `opakapaka` and `io_yft`, and with them `obj$par`).

**Representability.** A test builds the rows of every bundled model
(`opal_baseline`, `opakapaka`, `wcpo_bet`, `io_yft`) from its 0.2.0 lists:
every parameter, fixed data field (M, maturity, fecundity, sex ratio,
weight, spawning potential, length-weight, A1/A2, bias adjustments), map
entry, prior and default bound converts to table units and back bit for
bit, map levels rebuild, and the lambdas, switches, `var_adjust` and
removal switches are held by likelihood rows. `io_yft`'s quarterly
catchability is four catchability versions of the one series `llcpue`
(versions and the version map are #241's), and sex-specific rows fit by
partition group with no new columns. The helper is test-only; #242 can move
it into `opal_from_legacy()`.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

The engine, the model contract (v6) and every bundled fit are unchanged; the
new tables are not read by the engine until the adapter (#242) and
`opal_setup()` (#243).

## Checklist

- [x] `devtools::check()` passes locally
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no outputs changed)
- [x] Backward compatibility considered, and any breaking change documented (`opal_config()` objects gain rows in two tables that were empty)
- [x] Roxygen documentation regenerated if signatures changed

Verification: see the worker notes (sandbox
`orchestration/opal-milestone-1/prs/240-parameters-likelihood/notes.md`).

## NEWS entry

* `opal_config()` fills the `parameters` and `likelihood` tables with
  defaults from the data (#240): catchability per index series, composition
  dispersion per fleet, recruitment deviations per step, and one likelihood
  row per index series, per fleet's length and weight compositions and per
  recruitment, prior and penalty term. See `?opal_config_parameters` and
  `?opal_config_likelihood`.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2H1mVFcm4A9XHmfJXX
