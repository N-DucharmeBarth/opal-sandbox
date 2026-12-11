Title: Named units in the observation tables (opal_units(), bin_units)

## What this changes

Closes #255 (milestone "Configuration contract and stage 1a").

Observations now name their units, so that the model can convert or report
a mismatch rather than be wrong by a silent constant factor.

* `opal_units()` (new, exported) lists the unit catalogue: a name, a
  dimension and a factor to a base unit. The names are mass `t`, `kg`,
  `lb`; count `n`, `1000s`; length `cm`, `mm`, `in`. The model-unit names
  `"weight"` and `"numbers"` are listed too, with factor `NA`.
* `opal_data()` accepts these names in `fleets$units` and `catch$units`
  (a mass or a count, one per fleet) and in `indices$units` (one per
  series; only the dimension matters to the fit). A catch in `t` and one in
  `kg` for different fleets validate.
* New optional column `compositions$bin_units`: the units of the bin edges,
  one per sample. Length samples take a length unit and weight samples a
  mass unit; `NA` means the model's units. It is stored, after `count`,
  only when given.
* `"weight"` and `"numbers"` stay valid and mean "already in the model's
  units", with no conversion. Every #238 object that gives its catch
  units stays valid and `identical()`, so there is no contract bump. `opal_data()` checks and
  stores names only; conversion is setup's job (#243).
* Catch units are required: a fleet with catch rows and no units in
  `catch` or `fleets` is now an error (`data_units_missing`, listing the
  accepted names), replacing #238's unreleased default of `"weight"`
  with a message (`data_default_units`, removed).
* Messages: new `data_units_dimension` (a unit of the wrong dimension) and
  `data_comp_bin_units_mixed` (more than one bin unit in a sample).
  `data_units` lists the catalogue. `data_units_mixed` and
  `data_index_units_mixed` name the units ("both t and kg"); their texts
  for weight and numbers are unchanged.
* `dev/CONFIG-SPEC.md`:
  * §3: the units catalogue and rules. §3.1-3.3: `units` columns, the
    required catch units, and NA units for fleets without catch rows.
    §3.4: `bin_units`, and the closed sex set until sex partitions arrive.
  * §5.2: the model's units declared once as settings, for #239:
    `length_units` `"cm"`, `mass_units` `"kg"`, `count_units` `"1000s"`.
  * §5.12: the conversion of observation units at setup, for #243.
  * §6.1: `...` in `opal_data()`'s signature, and `opal_units()`.
    §8.2: "positive entries" of `catch_obs_ysf`.
  * §9.1: rewritten from the code, with every id #238 added and the merged
    texts. §9.4: `setup_units_converted` reserved for #243. §11: #255.
* `_pkgdown.yml`: `opal_units` in "Observation data".

Two #238 tests used `"kg"` as an invalid unit; they now use `"kilo"`.
#238's `data_default_units` test became the `data_units_missing` test. No
other #238 test changed.

## Verification

See the worker notes (sandbox
`orchestration/opal-milestone-1/prs/255-named-units/notes.md`): full test
suite, `R CMD check`, `pkgdown::check_pkgdown()`, and `identical()` objects
from the bundled models' #238-style tables before and after.

## NEWS entry

* `opal_data()` accepts named units (#255): `t`, `kg`, `lb`, `n`, `1000s`
  for catch, fleet and index units, and a new optional
  `compositions$bin_units` (`cm`, `mm`, `in` for length bins; `t`, `kg`,
  `lb` for weight bins), checked for dimension and for one unit per fleet,
  series and sample. `"weight"` and `"numbers"` still mean the model's
  units. Catch units are required for every fleet with catch.
  `opal_units()` lists the catalogue.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2FB7WRxkYAQbVhm7f5
