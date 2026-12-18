# Selectivity by slot name and in natural units (#337 step b)

## What this changes

Implements `dev/CONFIG-SPEC.md` section 5.12a (merged in PR 343). Closes #337 except the parts that wait for #342 (below).

The `selectivity` rows of the `parameters` table now hold each slot's **natural value**: a length in `length_units` or an age in years (`l50`, `peak`, widths, offsets), a shape, or a probability (`plateau_fraction`, `start`, `end`), on the version's grid. `opal_setup()` converts them to the engine's six `par_sel` slots. The engine and a fitted `par_sel` are unchanged.

* **Registry and conversions.** Slot names and kinds are in the form registry (`R/opal-forms.R`); the conversions, grids, clamp rule and setup checks are in one new file, `R/opal-selectivity-units.R`.
* **Configuration.** `config_format` is 2; format 1 is rejected with the rebuild message (`setup_config_format`). `opal_config()` and `form()` write natural starts, the engine's bounds converted exactly, and the default priors per slot kind (a location: normal, SD two grid SDs; a width, offset or shape: lognormal; a probability: logit-normal). Without a length grid (or, for age selectivity, `n_age`) no natural values exist: no rows are written, with a message. The `logit` transform and the `"logitnormal"` prior are enabled for `plateau_fraction`, `start` and `end`; Student and beta are rejected on selectivity.
* **Verbs.** `parameter_values()` and `priors()` take `slot =` (a name or a vector of names, matched in the order given; duplicates, unknown names and `slot` with `index` are errors).
* **Setup.** Bounds convert exactly (infinite bounds stay infinite; the engine's default bounds are recognised with a tolerance of 1e-12 and an `init` is clamped into the engine bounds after conversion). New messages: `setup_selectivity_value`, `_no_grid`, `_grid` (errors) and `_plateau`, `_outside_grid`, `_implausible_width` (messages). The markers "not raised yet" are removed from the catalogue and the ids are registered in `test-opal-setup-catalogue.R`.
* **Import.** `opal_from_legacy()` and `init_from()` write natural values and apply the clamp rule (`config_selectivity_clamped`: `init`, finite bounds and the prior centre together for the adapter, `init` only for `init_from()`). The legacy record keeps the exact engine values, so an unedited import is still bit for bit.
* **Outputs.** `summary()` of a configuration lists each version's slots by name with value, unit, prior and a star on estimated ones, then `L95`, `peak2` or the descending limb's L50. New `opal_estimates(fit, cfg, sdreport = NULL)` reports estimated slots in natural units with delta-method standard errors.
* **Articles.** The IO yellowfin user article (`vignettes/io-yft-new-interface.qmd`) fixes `descending_width` by name. The developer article (`dev/vignettes/io-yft-matches-0.2.0.qmd`) keeps 0.2.0's engine priors and writes them per slot kind through the package's internal conversion. The article cache holds engine fits and is unchanged.

**Not in this PR** (waits for #342, which keeps the minimum metadata under `configuration$setup` of `opal_obj(opal_setup())`): `opal_estimates(fit, cfg = NULL)` reading that metadata, the `opal_compare()` relabel and the slot names in `summary.opal_obj()`. `opal_estimates()` takes `cfg` explicitly until then.

## Numerical impact

- [x] No change to model output

A configuration in natural units has the objective of the engine-slot configuration it converts to, priors included:

* `opakapaka` and `io_yft` (bundled 0.2.0 models, legacy record dropped so the engine inputs come from the natural-unit tables): `par_sel` equals the source to 2e-16 (opakapaka) and 9e-16 (io_yft); the priors are identical; the objective at the start equals the source's to 1e-10 relative (`test-opal-setup.R`).
* `opal_baseline` (bundled SC22 bigeye): objective identity as above. `wcpo_bet`: `par_sel`, bounds and priors recomputed from the tables equal the source (`test-opal-legacy.R`); its bundled data list is not a runnable model as given, so no objective is evaluated, as in the existing tests.
* `io_yft_config` (`opal_config()` default preset): objective 18391.85, equal to dev's.
* `init_from()` on the bundled fits (the opakapaka quickstart fit; fit C2 of the IO yellowfin article) reproduces their stored objectives to 1e-10 relative from the tables.
* The extended developer article (`test-io-yft-matches-0.2.0.R`) reproduces fit C2's objective to 1e-8 absolute with the priors written by slot kind.
* Round trips natural → engine → natural for every slot of every form on the IO yellowfin 5 cm grid, a 2 cm grid with an offset, a non-uniform length grid (logistic and double Richards) and age grids with `dt` 0.25 and 0.5: worst error 1e-14 (`test-selectivity-units.R`).

Timing and memory against dev 361e3e9 (rebased; `bench::mark` medians of 5 runs for opaka and 2 for io_yft, two rounds interleaved with dev in separate processes; the CI harness itself was not run here, and the machine's noise is about 15%):

| case | dev (round 1, 2) | this branch (round 1, 2) |
|---|---|---|
| opaka setup, s | 0.197, 0.182 | 0.178, 0.188 |
| opaka setup, MB | 14.72 | 14.87 (+1.0%) |
| opaka obj / build, MB | 2.31 / 172.38 | 2.31 / 172.38 |
| io_yft setup, s | 6.30, 6.28 | 6.59, 6.93 |
| io_yft setup, MB | 1645.04 | 1645.76 (+0.04%) |
| io_yft obj / build, MB | 9.59 / 36618.53 | 9.59 / 36618.53 |
| io_yft build, s | 15.84, 15.95 | 15.27, 16.40 |

Five interleaved rounds of io_yft `opal_setup()` (median of 3 calls each, seconds): dev 6.77, 6.85, 6.09, 7.08, 8.23 (median 6.85); branch 7.89, 6.78, 6.97, 7.11, 7.82 (median 7.11, +3.8%, inside the round-to-round spread of about 30%). An `Rprof` of one branch call (7.76 s) puts all the selectivity conversion code (`.opal_adapter_selectivity*`, `.opal_sel_*`) at about 0.03 s (0.4%), so no grid cache is needed.

## Checklist

- [x] `devtools::check()` passes locally: `R CMD check` with the full test suite (vignettes skipped, `quarto` not installed in the session) gives 0 errors, 0 warnings and 2 notes, and was rerun on the rebased head ec833ff with the same result (the full suite alone: 0 failures, 11 skips) (the hidden `.renvignore`; `head` and `tail` without an import in the composition code), none from this change. The extended tests of `test-io-yft-new-interface-*.R` and `test-io-yft-matches-0.2.0.R` pass with `OPAL_EXTENDED_TESTS=true`.
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded: no output changes; assertions that compared recomputed `par_sel` bit for bit use 1e-12, as 5.12a says natural → engine round-trips to rounding of the slot, and two tests of a configuration with no length grid expect no selectivity rows (B1)
- [x] Backward compatibility considered, and any breaking change documented: a stored `opal_config` of format 1 must be rebuilt (`opal_config()`, then `init_from()` a fit); stored fits and model contract v6 are unaffected
- [x] Roxygen documentation regenerated if signatures changed

## NEWS

Under a new `# opal (development version)` heading (stage 1a, configuration contract):

```
## Configuration (stage 1a)

- Selectivity is written by slot name and in natural units (#337, CONFIG-SPEC
  5.12a). The `selectivity` rows of `cfg$parameters` hold a length (in
  `length_units`) or an age (in years) for `l50`, `peak` and the widths, a
  shape, or a probability for `plateau_fraction`, `start` and `end`;
  `opal_setup()` converts them to the engine's slots, so values no longer
  depend on the grid's mean and SD. The engine, `par_sel` and fits saved
  with 0.2.0 to 0.2.3 are unchanged; model contract v6 stays.
- `parameter_values()` and `priors()` take `slot =` (for example
  `slot = "peak"`), and `priors()` takes `"logitnormal"`, a probability on
  its logit scale. Student and beta priors are reserved for selectivity.
- `config_format` is 2. A configuration made by an earlier development build
  is rejected by `opal_setup()` with `setup_config_format`; rebuild it with
  `opal_config()` and `init_from()`.
- `opal_setup()` reports selectivity values it cannot convert or that the
  grid cannot inform (`setup_selectivity_value`, `_no_grid`, `_grid`,
  `_plateau`, `_outside_grid`, `_implausible_width`); `init_from()` and
  `opal_from_legacy()` report engine values beyond what a natural unit can
  express (`config_selectivity_clamped`).
- `summary()` of a configuration lists the selectivity slots by name; the new
  `opal_estimates()` reports estimated slots of a fit in natural units with
  delta-method standard errors.
```
