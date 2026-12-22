# #243 opal_setup(): fuzz findings on 37cc2b9

Test: `tests/testthat/test-opal-setup-fuzz.R` on fork branch `tmp-243-fuzz` (0ab5361, one commit on `243-setup` 37cc2b9; no R/ change).
Opal 0.2.0 engine, R 4.6.2.

## What was run

* Starting points: `opal_from_legacy()` of opal_baseline, opakapaka, wcpo_bet, io_yft, and the default preset on io_yft_obs with `biology()`.
* One random edit per case to one of timing, versions, version_map, recruitment, spawning, parameters, likelihood, outputs, partitions, phases: drop row, NA cell, negate, zero, out of range (step beyond calendar, month 13, phase 0, ...), duplicate row, unknown key, flip estimate/random/use, swap transform, share to a fraction.
* Property: a classed condition (`opal_setup_errors` or any `opal_*`), or a setup whose `opal_obj()` builds with finite objective and gradient and whose engine catch equals the data's catch.
* Committed list: 240 random cases (seed 243; 94% opakapaka because the larger models cost 1-3 s a case and 20 s an objective) plus 7 pinned cases (P01-P07) from the exploratory run: 247 cases, 8 failing, 6 root-cause groups, 0 new beyond C1-C21. Runtime 95 s (known failures skipped; 1.6 min in `test_file`). With `OPAL_FUZZ_ALL=true` (known cases run, big models build): 2.1 min.
* Exploratory run, `OPAL_FUZZ_N=1500 OPAL_FUZZ_SEED=7` (not committed as a list): 11 findings, all in groups G1-G5 below. An earlier 300-case list (different weights) added G6.
* No NaN/Inf objective or gradient, no silent catch loss and no unclassed error outside the groups below in about 2000 cases. The random edits mostly hit existing checks (about 60% of cases end in a classed error; about 15% pass setup and build; the rest pass with inputs identical to the base). Catch-share edits were caught (`setup_catch_shares`), but note C4 (shares summing below 1 on fully covered rows) was not reached by a random edit, so the catch detector is untested against it.

## Root-cause groups

| Group | Edit | Outcome on 37cc2b9 | Overlap | Cases |
|---|---|---|---|---|
| G1 | index timing row, `step` set negative | unclassed error "values must be length 1, but FUN(X[[n]]) result is length 74" (wcpo_bet: 267) | **C2** (timing keys and calendar steps of observations are not validated) | F026, P01 (explore: F108, F1083, F181, F1361) |
| G2 | index timing row, `step` = 9999 (beyond the calendar) | setup passes; `opal_obj()` fails "CPUE indices must be positive integers" | **C2** | P02 (explore: F171, F521) |
| G3 | length_composition `var_adjust` = NA | unclassed "Variance adjustments must be finite and positive." from data preparation | **C19** | P03 (explore: F476, F1164, and earlier F008) |
| G4 | `parameters$index` = NA on any row (initial_bias_adjustment, natural_mortality, sex_ratio, selectivity seen) | unclassed "missing value where TRUE/FALSE needed" at the row-count check (`R/opal-setup.R:466`, `outside <- r$index < 1L | ...`) | **C13** (same line; Copilot names recruitment-deviation rows, the failure is for every parameter with one row per element) | P04, P05 (explore: F541, F1277, F1297, F244) |
| G5 | drop the only row of required input `growth_L2` | setup passes; `opal_obj()` fails "object 'log_L2' not found" | **C3** | P06 (explore: F858) |
| G6 | drop one row (`growth_ref_age_1`) of a vector parameter | unclassed "missing value where TRUE/FALSE needed" | **C3** (required-input check; may share G4's line 466 NA) | P07 (earlier list: F184) |

Fixing C13 (missing indices invalid) is expected to clear G4 and probably G6; C2 clears G1 and G2; C3 G5; C19 G3. Not hit by any random case, so nothing to report as new: C1, C4-C12, C14-C18, C20, C21 (all need more targeted edits than one random cell; the pinned list is the place to add them).

## Notes for the #243 worker

* `fuzz_known_failures` lists F026 and P01-P07 with reasons; each is skipped with a message. Remove an id when its fix lands, then run the file: `OPAL_FUZZ_ALL=true` runs the known cases anyway, `OPAL_FUZZ_RDS=<file>` saves every result with description and outcome.
* The fix commits on `tmp-243-copilot-fixes` change messages and may shift which random cases fail; the case list itself is fixed (`set.seed(243)`, table/kind draws independent of R/), so ids are stable unless `opal_config()` defaults change the base tables.
* To widen the search: `OPAL_FUZZ_N=1500 OPAL_FUZZ_SEED=7` (about 12 min).
* Not covered: the big models' objectives (default run builds only opakapaka and skips the large ones; `OPAL_FUZZ_ALL=true` builds them), settings edits, and edits to `cfg$data`. wcpo_bet is never built (pre-existing: its bundled list lacks `len_lower`).
