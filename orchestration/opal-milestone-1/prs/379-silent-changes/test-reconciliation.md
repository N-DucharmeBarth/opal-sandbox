# #379: reconciliation of the specification tests

Worker head `8c6d7bfc` (fork `379-silent-changes`), base `upstream/dev`
`b2fa93c0`. R 4.6.2.

## Run

* Specification tests (51, after the rulings): all pass on `8c6d7bfc`.
* Worker's `test-silent-changes.R` (11): all pass. It takes **67 s** on its own,
  above the 60 s limit per file (the baseline test is the slow part).

## Counts

| Category | Count |
| --- | --- |
| duplicate (specification tests dropped from the selection) | 16 |
| new (specification tests in the selection) | 35 |
| finding (failing tests, 5) | 5 |
| disagreement (with a ruling's wording) | 1 (finding A) |
| worker-only | 4 items |

## Duplicate

Covered by `test-silent-changes.R` with an equal or stronger assertion:

* `init_from()`: rows named when missing; the printed call removes the
  message; rows present silent; recruitment b from a parameter list.
* Verbs: b written by `initial_state()` and `recruitment()`;
  `estimate = FALSE` once; freeing keeps a ramp.
* Priors: lognormal moves twice; the printed `priors()` call; a normal
  (selectivity) prior; equal `init` silent; legacy or imported prior stays;
  `init_from()` moves none.
* Baseline: K multipliers message with 21 selectivity values; bundled layout
  silent.

## New (selection for the PR)

Commit `b2d53b80` on `tmp-379-spec-tests` (cherry-picks onto `8c6d7bfc`; all
pass; each file under 60 s alone):

* `helper-spec-379.R`
* `test-spec-379-init-from.R` (12): tolerance; partial rows; the printed calls
  run and keep the other rows, their b and the method; theta (both cases);
  index terms; selectivity slots; other elements placed as before; a fit
  rebuilt with the same objective, also with fixed non-zero initial deviations.
* `test-spec-379-bias-verbs.R` (7): element by element with mixed values;
  `years`; `init` alone; initial deviations through `parameter_values()`;
  phase and random; no rows added; imported configuration.
* `test-spec-379-bias-setup.R` (6): size at sigma_R; absent b rows; both kinds
  in one message with both printed calls run; silent cases; numbers at age
  recomputed by hand.
* `test-spec-379-priors.R` (4): every selectivity slot kind; several rows;
  five kinds of user prior; no `init`, no move.
* `test-spec-379-baseline-supplied.R` (1), `-baseline-growth.R` (2): one or
  both of map and bounds supplied; Richards and SD growth.
* `test-spec-379-unchanged.R` (3): imported models unchanged and silent.

## Findings

Failing tests in commit `4f8173ae` (`test-spec-379-findings*.R`).

* **D. The printed bundled-map call estimates the added parameters.**
  `opal_baseline_data` with `k_mult_ages = c(2, 3)`,
  `parameters <- get_parameters(data, "opal_baseline")`. The message's call
  passes `opal_baseline_map` cut to the parameters' names, so the new block has
  no map entry and is estimated: 2 `log_k_mult` (296 parameters, bundled 294),
  which `get_map()` would fix. Same for Richards (`richards_b` estimated) and
  SD growth (`log_SD1`, `log_SD2`). The call comes from the accepted design,
  whose check counted `par_sel` only.
* **E. The printed bundled-map call does not run with default parameters.**
  `data$growth_model <- "richards"`, `opal_obj(data, model = "baseline")`: the
  call uses `parameters`, which the user never made
  (`object 'parameters' not found`).
* **B. The printed `initial_state()` call drops bounds and phase** (ruling 13).
  `initial_state(cfg, initial_f = c(ll = 0.05))`, then
  `parameter_values(cfg, "initial_f", lower = 0.01, upper = 0.5, phase = 3)`,
  then a fit with F for `ll` and `ps`. After the printed call the `ll` row has
  bounds 1e-12 to 3 and no phase. `.opal_init_calls()` checks `estimate` and
  `prior` only.
* **A. `init_from()` with the model's own parameter list changes the model.**
  Recruitment deviations fixed, then `init = c(0.3, -0.2, 0.1, 0, 0, 0)` (b
  stays 0, as designed). `init_from(cfg, x$parameters)` places the same values
  but sets b to 1, the engine's default: objective 130.902 -> 130.987. With the
  `opal_obj` fit as `fit`, b stays 0. The code follows ruling 14 as worded
  ("or the engine's default"); **needs a ruling**. The test takes "no change of
  value, no change of b".
* **C. A fit's b is lost silently without b rows** (minor). `cfg` with
  `initial_deviation` rows at 0 and no `initial_bias_adjustment` rows; a fit
  with fixed 0.1 and b = 1. The values are placed, b stays absent (0) and
  nothing is said: objective 112.89 -> 112.51. `initial_state()` writes both
  sets of rows, so this needs an edited table.

## Worker's tests: what they assert

* The `opal_setup()` test runs a hard-coded string, not the call in the
  message, so it would pass with a wrong printed call.
* The kept-initial-F test checks the message's text only and never runs it.
* The baseline test counts `par_sel` only, which is why D passes it.
* The selectivity prior test has a `skip_if` (it did not skip here).

## Worker-only

* A prior moved through `slot = "l50"`.
* The stored opakapaka fit on its imported configuration is silent; the age
  class wording of the message.
* Updated expectation in `test-opal-verbs.R` (b = 0) and the
  `setup_bias_adjustment_fixed` entry in `test-opal-setup-catalogue.R`.
