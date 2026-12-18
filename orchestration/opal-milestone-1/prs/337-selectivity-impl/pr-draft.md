# Selectivity by slot name and in natural units (#337 step b)

## What this changes

Implements `dev/CONFIG-SPEC.md` section 5.12a (merged in PR 343). Closes #337 except the parts that wait for #342 (last section).

The `selectivity` rows of the `parameters` table now hold each slot's **natural value**: a length in `length_units` or an age in years (`l50`, `peak`, widths, offsets), a shape, or a probability (`plateau_fraction`, `start`, `end`), on the version's grid. `opal_setup()` converts them to the engine's six `par_sel` slots. The engine and a fitted `par_sel` are unchanged.

* **Registry and conversions.** Slot names and kinds are in the form registry (`R/opal-forms.R`); the conversions, grids, clamp rule, setup checks and the text of `summary()` are in one new file, `R/opal-selectivity-units.R`.
* **Configuration.** `config_format` is 2. `opal_config()` and `form()` write natural starts, the engine's bounds converted exactly, and default priors per slot kind (a location: normal, SD two grid SDs; a width, offset or shape: lognormal; a probability: logit-normal). The `logit` transform and the `"logitnormal"` prior are enabled for `plateau_fraction`, `start` and `end`; Student and beta are rejected on selectivity. Without a length grid (or, for age selectivity, `n_age`) no natural values exist: no rows are written, with a message.
* **Verbs.** `parameter_values()` and `priors()` take `slot =` (a name or a vector of names, matched in the order given; duplicates, unknown names and `slot` together with `index` are errors).
* **Setup.** Bounds convert exactly: infinite bounds stay infinite, and the engine's default bounds are recognised (tolerance 1e-12) with an `init` clamped into them after conversion. New messages: `setup_selectivity_value`, `_no_grid`, `_grid` (errors) and `_plateau`, `_outside_grid`, `_implausible_width` (messages); `setup_share_conflict` has a new trigger (below). The "not raised yet" markers are removed from the catalogue and the ids registered in `test-opal-setup-catalogue.R`.
* **Import.** `opal_from_legacy()` and `init_from()` write natural values and apply the clamp rule (`config_selectivity_clamped`). The legacy record keeps the exact engine values, so an unedited import is still bit for bit.
* **Outputs.** `summary()` of a configuration lists each version's slots by name with value, unit, prior and a star on estimated ones, then `L95`, `peak2` or the descending limb's L50. New `opal_estimates(fit, cfg, sdreport = NULL)` reports estimated slots in natural units with delta-method standard errors, one row per estimated element.
* **Articles.** The IO yellowfin user article fixes `descending_width` by name, prints the slots with `summary()` and notes that the default location prior is wide (114 cm) until the default-priors work. The developer article (`dev/vignettes/io-yft-matches-0.2.0.qmd`) keeps 0.2.0's engine priors and writes them per slot kind through the package's internal conversion. The article cache holds engine fits and is unchanged.

### Behaviour changes users will notice

* **Natural units.** Selectivity `init`, `lower`, `upper` and priors in `cfg$parameters` are lengths, ages, widths, shapes and probabilities, no longer engine slots. A prior's centre is converted exactly and its spread by the slope of the conversion, so no Jacobian arises and the objective is unchanged.
* **`config_format` 2 and format 1.** A configuration of format 1 (built by an earlier development build; no release has `opal_config()`) is rejected by `opal_setup()` with `setup_config_format` and the rebuild message: rebuild it with `opal_config()`, then `init_from()` a fit if needed. Model contract v6 and stored fits are unaffected.
* **No grid, no rows.** A configuration with no length grid (no compositions and no `length_bins`) gets no selectivity rows; with `length_bins` (or `biology(n_age = )` for age selectivity) it does.
* **`opal_from_legacy()` and `len_mid`.** A hand-written 0.2.0 list whose `len_mid` is not the uniform grid of `len_bin_start`, `len_bin_width` and `n_len` is refused (`legacy_not_imported`), because natural values are converted on that grid. The bundled models are unaffected.
* **The share rule.** Selectivity rows sharing a `share` label must be of the same slot kind on the same grid, else `setup_share_conflict` names the slots: a shared estimate ties engine slots, so rows of different kinds would not keep the natural value written in each. Two locations, two widths or two double normal widths still share.
* **The clamp message.** `config_selectivity_clamped` reports engine values beyond what a natural unit can express (a sentinel of `-999`). When a clamped slot's prior is not centred on the sentinel it also says by how much the objective changes once the tables are recomputed (any edit of the configuration); an unedited import is exact through the legacy record.
* **Values the engine cannot take.** A finite natural value (or prior centre or spread) that is not finite on the engine's slot scale, such as a subnormal width, is a `setup_parameter_value` (or `setup_prior`) problem naming the slot, not an unclassed error in `opal_obj()`.
* **Partition groups.** Rows of a group other than `"all"` (stage 11a offsets) are not checked or described as natural values.
* **`opal_estimates()`.** It checks `cfg` against the fit (fleets, forms, bases, length bins, and the age classes the engine evaluates, `seq(min_age, length n_age)`) before computing standard errors; `sdreport = FALSE` skips them; the width guard looks at every version that uses an estimated element, shared ones included.
* **NA bounds.** Rows with an NA `lower` or `upper` are left to the existing bounds check, so setup reports only those problems and the later checks still run.
* **Messages name slots.** Setup problems, `form()` messages and `summary()` name the slot (`peak`, `descending_width`), and age versions show `A50`-style names in `summary()`.

## Numerical impact

- [x] No change to model output

A configuration in natural units has the objective of the engine-slot configuration it converts to, priors included:

* `opakapaka`, `io_yft` and `opal_baseline` (bundled 0.2.0 models, legacy record dropped so the engine inputs come from the natural-unit tables): `par_sel` equals the source to 9e-16, the priors are identical, and the objective at the start equals the source's to 1e-13 relative (`test-opal-setup.R`; io_yft and opal_baseline are in the extended tier, below). `wcpo_bet`: `par_sel`, bounds and priors recomputed from the tables equal the source (`test-opal-legacy.R`); its bundled data list is not a runnable model as given, so no objective is evaluated, as in the existing tests.
* `opal_config()` default preset on `io_yft_obs`: objective 18391.85, equal to dev's.
* `init_from()` on the bundled fits (the opakapaka quickstart fit; fit C2 of the IO yellowfin article) reproduces their stored objectives to 1e-13 relative from the tables.
* The extended developer article (`test-io-yft-matches-0.2.0.R`) reproduces fit C2's objective to 1e-8 absolute with the priors written by slot kind.
* Round trips natural → engine → natural for every slot of every form on the IO yellowfin 5 cm grid, a 2 cm grid with an offset, a non-uniform length grid (logistic and double Richards) and age grids with `dt` 0.25 and 0.5: worst error 1e-14 (`test-selectivity-units.R`). On logit slots the error grows with `|p|` (about 1e-16 / (1 - v) in the probability: 2e-14 at p = 5, 3e-13 at 8, 2e-10 at 15), as CONFIG-SPEC 5.12a says.

**Timing and memory** of `opal_setup()` against dev 361e3e9 (medians; `bench::mark` on opaka, two rounds interleaved with dev in separate processes; the CI harness itself was not run here, and this machine's noise is about 15 to 30%):

| case | dev | this branch |
|---|---|---|
| opaka setup, s | 0.197, 0.182 | 0.178, 0.188 |
| opaka setup, MB | 14.72 | 14.87 (+1.0%) |
| opaka obj / build, MB | 2.31 / 172.38 | 2.31 / 172.38 |
| io_yft setup, MB | 1645.04 | 1645.76 (+0.04%) |
| io_yft obj / build, MB | 9.59 / 36618.53 | 9.59 / 36618.53 |
| io_yft build, s | 15.84, 15.95 | 15.27, 16.40 |
| io_yft setup, s, five interleaved rounds | 6.77, 6.85, 6.09, 7.08, 8.23 (median 6.85) | 7.89, 6.78, 6.97, 7.11, 7.82 (median 7.11, +3.8%) |

An `Rprof` of one branch `opal_setup()` call on io_yft (7.76 s) puts all the selectivity conversion code at about 0.03 s (0.4%), so no grid cache is needed. A reviewer's separate runs put io_yft setup at +7 to +8% on the median with a minimum ratio of 1.03 and 0.97; a CI timing A/B should confirm that it stays under the +10% gate. A reviewer's measurement on the merge with dev 8ee5dd9 (15 `bench::mark` iterations, alternating dev and branch) found setup time unchanged within about 10% noise and memory +2.6% on opakapaka (17.80 to 18.26 MB, legacy record), +1.0% from the tables, and +0.06% on io_yft. The branch itself was not re-measured by the author after the review fixes.

**Test time.** The natural-unit objective identity runs opakapaka in the default tier; io_yft and opal_baseline (about a minute more) are behind `OPAL_EXTENDED_TESTS` (`skip_unless_extended()`) and pass with it, and so is the io_yft half of the `init_from()` objective test in `test-opal-legacy.R` (it took the file from 157 s to 273 s on a Windows run). Locally `test-opal-setup.R` takes about 180 s, `test-opal-legacy.R` about 158 s and `test-selectivity-units.R` about 19 s (it now fits and reads real fits). `tests/testthat/_test-times.csv` has updated rows for `test-opal-setup.R`, `test-opal-legacy.R` and `test-selectivity-units.R` that are local R 4.6.2 measurements, not from a hosted run; refresh them from the PR's `test-times` artifact. Test-time rationale: the new default-tier tests are the opakapaka identity (a few seconds), the setup message and review-fix tests (about 20 s together) and the units file (19 s, of which about 15 s are the real-fit tests of `opal_estimates()`).

**Changed assertions.** Assertions that compared recomputed `par_sel` bit for bit use tolerance 1e-13 where the recomputed path is the one tested (5.12a: natural → engine round-trips to rounding of the slot); every assertion on a legacy-record path stays identical. Two tests of a configuration with no length grid expect no selectivity rows. The full list is in `orchestration/opal-milestone-1/prs/337-selectivity-impl/notes.md` (sandbox).

## Checklist

- [x] `devtools::check()` passes locally: `R CMD check` with the full test suite (vignettes skipped, `quarto` is not installed in the session) gives 0 errors, 0 warnings and 2 notes, run on the rebased head (the hidden `.renvignore`; `head` and `tail` without an import in the composition code), none from this change. The full suite on the head (rebased onto dev 8ee5dd9, #342 merged) gives 0 failures and 20 skips (the skips include #342's tests moved to the extended tier); the extended tier (`test-opal-setup.R`, `test-opal-legacy.R`, the IO yellowfin article tests and the developer article's objective test) passed with `OPAL_EXTENDED_TESTS=true` before the rebase (1780 expectations, 0 failures) and was not rerun on the rebased head.
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded: no output changes; see "Changed assertions"
- [x] Backward compatibility considered, and any breaking change documented: a stored `opal_config` of format 1 must be rebuilt; stored fits and model contract v6 are unaffected
- [x] Roxygen documentation regenerated if signatures changed

## Deferred to a follow-up on #342's metadata

#342 (merged) keeps the minimum metadata under `configuration$setup` of `opal_obj(opal_setup())`. These follow it and are not in this PR: `opal_estimates(fit, cfg = NULL)` reading that metadata (it takes `cfg` explicitly now, and checks it against the fit), the `opal_compare()` relabel, and the slot names in `summary.opal_obj()`.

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
  `opal_config()` and `init_from()`. A configuration with no length grid has
  no selectivity rows until it has one.
- Selectivity rows that share a `share` label must be of the same slot kind
  (`setup_share_conflict`); `opal_from_legacy()` refuses a list whose
  `len_mid` is not the uniform grid of its `len_bin_*` fields.
- `opal_setup()` reports selectivity values it cannot convert or that the
  grid cannot inform (`setup_selectivity_value`, `_no_grid`, `_grid`,
  `_plateau`, `_outside_grid`, `_implausible_width`); `init_from()` and
  `opal_from_legacy()` report engine values beyond what a natural unit can
  express (`config_selectivity_clamped`), with the objective change when a
  prior is centred elsewhere.
- `summary()` of a configuration lists the selectivity slots by name; the new
  `opal_estimates()` reports estimated slots of a fit in natural units with
  delta-method standard errors.
```

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HqzAMMrujJbtmLMiM
