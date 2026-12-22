# CONFIG-SPEC: selectivity by name and in natural units (#337, step a)

Documentation only: `dev/CONFIG-SPEC.md`. No R code, no numbers change.

Part of #337 (milestone "Configuration contract and stage 1a"), step (a), the specification. Step (b), the implementation, follows once this is merged.

## What section 5.12a specifies

* For the logistic, double normal and double Richards forms: a **name, natural unit and conversion** for each of the six engine slots (lengths in `length_units`, ages in years, shapes, probabilities), computed on the version's grid, including the `len_mid` scaling and ages with `dt < 1`. The engine and `par_sel` do not change.
* **Bounds** in natural units (today's engine bounds converted, so the search space and objective are unchanged).
* **Priors**: "the prior is evaluated on the estimation scale; the user gives its centre in natural units (converted exactly) and its spread on the estimation scale, so no Jacobian term arises." A per-slot table of prior types (`normal`, `lognormal`, new `logitnormal`) and defaults that reproduce today's objective, including the priors on unused and fixed slots.
* **Verbs**: `slot =` next to `index =` in `parameter_values()` and `priors()`, its errors, and names in `print()`, `summary()`, setup messages and (step b) fit outputs.
* The **data-derived starts** in natural units (equal to today's engine starts), `init_from()` and the adapter, edge cases (a location outside the grid, a peak near the top of the grid, the double normal's equal-spacing requirement, `dt < 1`), engine values that do not invert (range and clamp rule), a plausibility guard for widths, the contract handling (`config_format` 2; no model contract bump) and the DESIGN §2, 6, 7 check.
* New messages (section 9): `setup_selectivity_value`, `setup_selectivity_plateau`, `setup_selectivity_outside_grid`, `setup_selectivity_grid`, `setup_selectivity_implausible_width`, `config_selectivity_clamped`, and the format-1 text of `setup_config_format`.

## Decisions (project lead, 2026-12-18)

1. Bump `config_format` only; no model contract v7 (stored fits hold no configuration tables).
2. Keep today's default priors (SD 2 on the slot, centred on the data-derived start). Any change of default is its own PR with refits.
3. Enable the `logit` transform with a `logitnormal` prior for `plateau_fraction`, `start`, `end` only.
4. The double normal width is the half-width at half height.
5. The logistic's second slot is `l95_minus_l50`.

## Checks

`spec-check.R` (sandbox, `orchestration/opal-milestone-1/prs/337-selectivity-natural-units/`; not package code) round-trips every slot natural -> engine -> natural on the IO yellowfin grid, a 2 cm grid, a non-uniform length grid (logistic, Richards) and age grids with `dt` 0.25 and 0.5:

* maximum round-trip error 8.9e-16; engine curve checks within 3.7e-4 (the raw-Gaussian offsets); `double_richards_natural()` recovers the Richards natural values;
* the data-derived starts in natural units round trip to today's engine starts (0 to 4e-16);
* logit slots: 4.6e-14 at 7, 2.2e-10 at 15; the clamp and the prior term of a -999 sentinel; the plateau-near-the-top and width-guard examples on the IO grid;
* IO yellowfin numbers behind the decisions: grid SD 57.0 cm, so the default SD 2 on a location is 114.0 cm; double normal half-width vs Gaussian SD 1.177.

## Catalogue test

`tests/testthat/test-opal-setup-catalogue.R` requires every section 9.4 id to be tested unless its row says "from stage N". The seven new ids (`setup_selectivity_value`, `_no_grid`, `_plateau`, `_implausible_width`, `_outside_grid`, `_grid`, `config_selectivity_clamped`) carry "(from stage 1a, #337 step b; not raised yet)" in their Condition cell. Step (b) removes the markers and registers the ids in `setup_catalogue_tested` with their tests. The test itself is unchanged and passes with this branch.

## Reviews

* An independent Opus spec review: 0 blocking, 7 should-fix, 8 nits, 4 design questions; the conversions and the objective-identity argument were confirmed independently. All were addressed (peak near the grid top is a message; priors kept on unused and fixed slots; `logitnormal`; no `opal_config_upgrade()`; distinct Richards width names; the clamp rule; fit outputs in natural units; deviation scale, the six fixed slots, independence from the engine's scaling).
* A fix check: go, after two text fixes (R11 for `logit`; the clamp covers the prior centre and bounds), made.
* A Gemini review (user-run): 5 blocking, 7 should-fix, 4 nits, 4 design questions, all verified numerically and applied (no-grid rule, fit outputs, infinite bounds, tolerance at the default bounds, selectivity prior types, singularities and the log-row upper clamp, and more).

## Step (b)

Implements the registry conversions, the verbs, `opal_setup()` conversion and messages, `init_from()` and the adapter, summaries, fit outputs, the IO yellowfin article and the NEWS entries. The list of places that read or write selectivity slots (for sizing) is in the sandbox `notes.md` next to the script.
