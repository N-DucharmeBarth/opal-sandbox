# #255 named units: worker notes

* Fork branch: `255-named-units` @ `810adad` (cc67ca2, plus 810adad: catch units required)
* Base: `upstream/dev` @ `6e4be08` (merge of #254 / #238)
* Worker: session_01DnfY2FB7WRxkYAQbVhm7f5
* PR text and NEWS entry: `pr-draft.md`

## Files

| File | What |
|---|---|
| `R/opal-units.R` (new) | `.opal_unit_catalogue` (unit, dimension, factor, base, description), helpers, exported `opal_units(dimension = NULL)` |
| `R/opal-data.R` | unit checks against the catalogue; `.opal_data_optional` (indices `cv`, compositions `bin_units`: stored only when given); `.opal_data_check_bin_units()`; generalised mixed-unit texts; roxygen (Units paragraph, example with t/kg and mm) |
| `tests/testthat/test-opal-units.R` (new) | catalogue, each unit name in each place, bin_units stored/absent, every new or extended message |
| `tests/testthat/test-opal-data.R` | two inputs changed from `"kg"` to `"kilo"` (kg is now valid); nothing else |
| `dev/CONFIG-SPEC.md` | §3 units, §3.1-3.4, §5.2 model-unit settings, §5.12 observation-unit conversion, §6.1, §8.2, §9.1 rewritten from the code, §9.4 `setup_units_converted`, §11 |
| `NAMESPACE`, `man/opal_units.Rd`, `man/opal_data.Rd`, `_pkgdown.yml` | roxygen output; `opal_units` in "Observation data" |

## Verification (once, before pushing; R 4.6.2)

* `devtools::test()`: full suite, 0 failures. The skips (4) and warnings
  are all in existing tests (benchmark, self-test, fresh-process,
  `test-likelihoods-schemes.R` and `test-prep-wf.R` scheme warnings,
  saved-fit runtime identity).
* `R CMD check --no-manual --ignore-vignettes --no-tests`: 2 NOTEs. Every
  check line and both NOTE texts are identical to the same check of
  `upstream/dev` 6e4be08 (hidden `.renvignore`; `head`/`tail` globals).
* `pkgdown::check_pkgdown()`: no problems (needs the `quarto` R package,
  installed with `install-from-mirrors.R <lock> quarto`).
* `identical()`: objects built from #238-style input with `upstream/dev` and
  with this branch (`pkgload::load_all()` of each) are identical for:
  `opal_baseline`, `wcpo_bet` (with `wcpo_bet_lf`/`wf`), `io_yft` and the
  Opakapaka quickstart via `legacy_observation_tables()`, plus a synthetic
  object with defaulted catch units, cv, a weight index, seasons, a sexed
  weight composition and a dropped empty sample.

## Verification at 810adad

* `devtools::test()`: 0 failures. `R CMD check` (same options): 2 NOTEs,
  check lines as at 6e4be08. `pkgdown::check_pkgdown()`: no problems.

## Decisions (early message; defaults taken, orchestrator to confirm)

1. Catalogue exported as `opal_units()`. Names are exact, with no aliases
   ("tonnes" and "KG" are `data_units`). It also lists `"weight"` (mass)
   and `"numbers"` (count) with factor NA.
2. `bin_units`: optional, stored after `count` only when the input has the
   column (all-NA included), so #238 objects stay `identical()`. NA means
   the model's units. `"weight"`/`"numbers"` are not bin units
   (`data_units`). Length samples take a length unit, weight samples a
   mass unit; one value per sample, NA mixed with a name included.
3. New ids: `data_units_dimension` (E) and `data_comp_bin_units_mixed`
   (E). `data_units` has two texts: catch/fleet/index, and bin units.
   `data_units_mixed` and `data_index_units_mixed` name the units with bare
   names ("both t and kg", "t, kg and lb"), so the weight/numbers texts and
   #238's regexes are unchanged. One name per fleet and per series: t and
   kg in one fleet is mixed. Different fleets may differ, "weight" next to
   "t" included.
4. Order of checks: unit names and dimension for fleets, catch and indices
   where #238 checked units. Compositions: after the duplicate check,
   before the bin checks (names, then mixing, then dimension).
5. Spec for #239: settings `length_units` "cm", `mass_units` "kg" (the
   length-weight output and weight bins), `count_units` "1000s" (recruitment).
   The model biomass unit is mass x count, so the defaults give t: catch in
   "t" is not converted. **Confirmed by the user.**
6. Spec for #243: §5.12 conversion table (catch mass to mass x count,
   catch count to count, bins to length/mass units; indices not converted,
   dimension only). The data object is never changed. §9.4
   `setup_units_converted` (M) is reserved.
7. Review follow-up "default catch units when messages are suppressed":
   **user decision: catch units are required** (810adad). A fleet with
   catch rows whose units are in neither `catch` nor `fleets` is
   `data_units_missing` (E): "No catch units given for fleet(s) {names};
   set `units` in `catch` or `fleets`: ..." (the accepted names). This
   replaces #238's unreleased `data_default_units` message, now gone from
   the code, tests and spec (§3.1, §3.2, §9.1). #238's `data_default_units`
   test became the `data_units_missing` test. No other #238 test or example
   relied on the default; #256's tests all give units. Raw input without
   catch units no longer validates. Stored objects always hold units for
   fisheries with catch, so they still re-validate, and the `identical()`
   checks below hold for every input that gives units (the bundled models).
8. Spec §3.1: NA units allowed for any fleet without catch rows (not only
   surveys); a survey's units are kept and unused. §3.4: sex is a closed
   set (female/male/NA) until sex partitions arrive (stage 11a). §3.4 also
   states the edge rules #238 implemented (`>= 0`, finite, finite plus
   group edge).
9. §9.1 is rewritten from the merged code with every text, including the
   alternative texts of an id, and #238's `data_month_range` wording ("not
   whole numbers in 1-12"). Ids added since the first draft are marked *.
   Nothing in 9.1 is left from the draft that the code does not raise.
10. §8.2: "positive entries" of `catch_obs_ysf`, with the -1 of
    `wcpo_bet_data`/`opal_baseline_data` step 265, fleet 12, which #242
    restores from the legacy record.

## For later issues

* #239: the three unit settings and `setup_setting` for a unit of the wrong
  dimension.
* #240: parameter rows are in the model's units (§5.2). §5.12's table
  still says "cm" and "kg" for growth and weight rows; when #240 makes
  units explicit, those read "`length_units`" and "`mass_units`".
* #243: conversion and `setup_units_converted`.
* #247: IO yellowfin long tables can carry `units = "t"` (if the
  catch is in tonnes) and `bin_units = "cm"`.
* #256 (user, via the orchestrator): once #256 merges, rebase onto
  `upstream/dev` and convert named mass catch units (t, kg, lb) to tonnes
  in `plot.opal_data(type = "catch")`, so those fleets stack in one
  "Catch (t)" panel, with a test. "weight", "numbers" and the count names
  stay as they are. #256 had not merged at 810adad.
