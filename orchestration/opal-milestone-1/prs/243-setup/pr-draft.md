## opal_setup(): validation and the engine inputs (#243)

Closes #243. Milestone "Configuration contract and stage 1a" (dev/DESIGN.md §5.7, §2 principle 3, §8.1 stage 1a).

`opal_setup(cfg)` checks a configuration in plain R and reports problems in the user's terms (tables, rows, fleets, indices; never array positions), then writes the 0.2.0 engine's inputs through the adapter. `opal_obj(setup, control, makeadfun_args, metadata)` builds the model from it; `opal_obj()`'s 0.2.0 form is unchanged.

### What changes

* **`opal_setup()`** (`R/opal-setup.R`). Checks run in phases: format (configuration format, tables, settings, calendar, integer codes), structure (`.opal_check_structure()`), references (parameters, likelihood and phases rows), row counts (per-step, per-age, per-bin and per-slot counts; stale split catch rows; catch shares; biology present), values (init, bounds, transforms, shares, priors), likelihood and bins (options, `min_size`/`max_size` on the grid, `.opal_composition_mapping()`, unit conversions, large multinomial samples), phases, engine (section 9.5) and inputs (the adapter), then diagnostics (grid shorter than the largest fish, defaults in use). **Every error of a phase is collected** into one `opal_setup_errors` condition that carries each problem's class, the problems table and the messages so far; later phases do not run. Limits in this version, left for stage 1b: the format and structure phases stop at their first problem (their checks are shared with `opal_config()`'s round trip), `setup_bins` reports the first failing composition sample and `setup_duplicate` the first duplicated key of each table (#241's helpers). An ordinary R error in a check after problems were found in its phase is reported with them (`setup_errors`, "A later check of this phase could not run ..."), not instead of them. Messages and warnings are recorded in `setup$messages`, which `print()` shows (gap A13).
* **Stage checks** (`R/opal-setup-stage.R`): every section 9.5 id, plus the stage 1a reservations (R1-R13, R15), each rejected with the stage that adds it, never a format error.
* **Form registry** (`R/opal-forms.R`): one entry per (quantity, form): parameters, slot count (or "options" for splines, whose knots set it), option rows, estimated slots, the stage it runs from. Setup's slot-count and stage checks and the structure check's forms read it. The verbs' defaults, #246's defaults and the adapter's form map keep their lists in this PR (a test checks they agree); moving them onto the registry is proposed as the first task of stage 1b.
* **`opal_obj()`** dispatches on an `opal_setup` first argument; `parameters`, `map`, `random`, `bounds` or `phases` given with it is `setup_argument`.
* **Structure check** (`R/opal-structure.R`): reads quantities and forms from the registry, accepts the reserved output names and `version_map` step 0 (R12), so setup reports them by stage; the verbs keep `.opal_quantities` and do not accept reserved forms.
* **Spec** (`dev/CONFIG-SPEC.md`): §6.1 `opal_setup()`/`opal_obj(setup, ...)`, §9.4 and §9.5 new rows, reservation text (§5.5-5.10, 5.12, 7.2: R1, R3, R5-R7, R9-R13, R15; D6, C1, C10; saturating DM name), §10 Q4 answered (stale split rows rejected).

* **Checks added in the review rounds** (pre-PR review, Copilot C1-C21): observation timing rows present and at their current step; required parameters of each form in use; split catch shares; estimated rows of 0.2.0's fixed inputs; phase schedules within a share group and in the last phase; log-scale values (0 only where the engine takes -Inf, `index_extra_sd`); composition `var_adjust`/`add_to_comp` and weight `min_size`/`max_size`; malformed `phases` rows; reserved content (recruitment shares by version, per-year deviations, movement by area) reaching its stage message. The adapter skips the reserved quantities when resolving population versions, so a retention version with form "none" is a no-op (identity round trips unchanged).
* **Fuzz test** (`tests/testthat/test-opal-setup-fuzz.R`): 240 random single edits of the bundled configurations (seed 243) plus 15 pinned cases (edits include dropping every row of a required input, element index 2, interval ends and fraction 1). Property: a classed `opal_*` error, or a setup whose model builds with a finite objective and gradient and loses no catch; an unclassed error or a safety-net problem is a finding. No known failures. About 1-2 minutes (`OPAL_FUZZ_ALL=true` also builds the large models; `OPAL_FUZZ_N`, `OPAL_FUZZ_SEED` widen it, and the pinned cases are then left out). Also run with 1200 cases (seed 7): no findings.
* **CI**: `R-CMD-check.yaml` and `test-coverage.yaml` set `OPAL_SOURCE_ROOT` to the checkout, so the catalogue test (which reads `dev/CONFIG-SPEC.md` and `R/`, not in the built package) runs in R CMD check and coverage; set but wrong is a failure.

* **Checks added in the Copilot re-review round** (R1-R16): catch, index and composition fractions and interval ends are validated before their stage (`setup_fraction`); every observed index and composition fleet needs a likelihood row (`use = FALSE` leaves it out on purpose); the recruitment deviation series, fecundity and the index observation terms (`index_extra_sd`, `index_hyperstability`; found by the fuzz test) are required; single-value parameters have one row, element 1; a timing row needs its step, and a step on an observation outside the calendar is rejected; natural mortality at the terminal age must be positive, growth reference ages must differ and Richards' exponent be nonzero; a phase with no free element is `setup_phases`; weight samples keep their overlap check with a weight grid; `var_adjust`, `add_to_comp` and `tails` are checked on every composition row; a weight version satisfies the length-weight requirement; and a fixed `initial_f = 0` (unfished equilibrium) is allowed again. One share label on estimated rows of age and length selectivity (both `par_sel` in 0.2.0) is rejected as `setup_share_conflict` rather than namespaced, because renaming labels would change the adapter's map levels.

### New message ids

`setup_argument`, `setup_errors`, `setup_config_format`, `setup_phase_table` (A14), `setup_version_no_data` (W), `setup_catchability_centred`, `setup_defaults`, `setup_composition_n`, `stage_age_data`, `stage_retention`, `stage_distribution`, `stage_vector_basis`.

### Verification

* `opal_setup(opal_from_legacy(...))` gives `identical()` data, parameter list and map for opal_baseline, opakapaka, wcpo_bet and io_yft, and `identical()` `fn` and `gr` to `opal_obj()` on the source lists (wcpo_bet's bundled list does not run as given; its identity of inputs is the check).
* One test per §9.4/§9.5 id; `test-opal-setup-catalogue.R` reads the spec and checks both directions (every catalogued id tested; every `setup_`/`stage_` id in `R/` catalogued).
* Each review and Copilot fix has a test that fails without it (C1-C21 and R1-R15 tests are named after the comments).
* Full suite from source with `NOT_CRAN=true` and `OPAL_SOURCE_ROOT` set: 985 results, 0 failures, 0 errors, 5 skips (fork `243-setup` at 45d5567). `R CMD check`: 2 NOTEs, both pre-existing; tests 0 failures. The catalogue test runs from the source tree, and in CI through `OPAL_SOURCE_ROOT`; the fuzz test runs in CI (setup-r sets `NOT_CRAN=true`).
* Default preset on `io_yft_obs` with `biology()`: setup and a finite objective (smoke test).

### NEWS

```
* `opal_setup()` checks a configuration and builds the model's inputs:
  `opal_obj(opal_setup(cfg))`. Problems are reported in the configuration's
  terms (tables, rows, fleets and indices), every problem of a check phase
  at once, and rows that a later stage of the engine runs (catch methods,
  timing, partitions, reserved forms such as splines) are kept and
  reported with that stage. Messages issued during setup are kept in the
  result and shown by `print()`. A fuzz test of random configuration edits
  checks that setup either reports a classed problem or builds a valid
  model (#243).
```

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HY3uKWGG2SsMPWhvQ
