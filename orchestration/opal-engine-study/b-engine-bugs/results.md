# Worker B: engine bugs, posfun cap and the attach reset (2026-12-18)

Design study only. opal clone `/home/user/work-b/opal` (upstream, read-only; never pushed), local branch `b-fix` on `origin/dev` = **8ee5dd9** (merge of #344, 2026-12-18). The study's 361e3e9 (#341) is an ancestor; `R/dynamics.R` and `R/functions.R` are identical at both, and reproduction 1 gives identical numbers on both (`output/01-repro-posfun-opaka-lib-361.csv` = `-lib-dev.csv`). Installs: `lib-dev` (8ee5dd9), `lib-361`, `lib-fix` (the two patches). Every number below is **measured** unless marked estimated; the script and output that produce it are named. Timings were taken on a 4-core machine at load 3.5-4.5 (worker A's fits), so only ratios and the deterministic tape sizes are meaningful.

## Summary

| | Bug 1: posfun cap | Bug 2: attach reset |
| --- | --- | --- |
| Reproduced | yes, bundled opaka (`01`) and io-yft (`03`) | yes on io-yft (`03`); not on opaka (no failure, 0.6 s cost) |
| Where | `R/dynamics.R:281` (`do_dynamics()`), `:397` (`get_harvest_rate()`): `tmp <- posfun(...)`, only `tmp$penalty` is used, `tmp$new` is dropped | `R/opal-lifecycle.R:131` (`opal_attach_fit()` calls `.opal_refit_runtime(x)`, `:176`): runtime rebuilt at the configured random effects (rdev = 0) on purpose (#261/#279); `:432` `.opal_optimise_attach()` calls the public function and discards the optimised runtime's modes |
| Effect on stored optima | none: 25 bundled and case-study models, objective identical to the last bit (`05`) | none: random-effect fits succeed on bundled examples (opaka); only io-yft-size problems fail |
| Fix | `cap_harvest_rate()` (per-age rescale to 1 - kept) | `opal_fit()`'s final attach retries from the optimised runtime's modes if the fresh-start attach errors |
| Model change? | **No at any bundled or case-study optimum** (bit-identical). Yes where the cap binds (that is the point: NaN becomes a huge finite penalty). Needs a NEWS entry; user sign-off advisable because the cap's form is a design choice (below) | No (fit path only; successful attaches are bit-identical) |
| Tests | 17 new expectations: 6 fail on dev (the rest are controls), all pass with the fix | 9 new, pass |
| Tape cost | opaka +49%, WCPO bet +9.6%, io-yft age_sf +28% (`06`) | none |

## Bug 1: posfun cap

**What the code intends.** `posfun(x, eps)` (`R/functions.R:90`) returns `new` (a smooth positive version of `x`) and `penalty`. `do_dynamics()` computes `sum_F` over fisheries and calls `posfun(1 - sum_F)`; the intent (ADMB's `posfun`) is that `1 - sum_F` stays positive so no more than the whole stock is removed. Only the penalty is used. `hrate_ysfa`, `hrate_ysa`, the catch prediction and the survivors `(1 - hrate_ysa)` all use the uncapped rates, so they pass 1 and the numbers go negative; the likelihood then takes logs of non-positive values.

**Reproduction 1** (`scripts/01-repro-posfun-opaka.R`, `output/01-repro-posfun-opaka-lib-dev.csv`): opaka quickstart inputs, `log_B0` lowered by d, objective, largest `hrate_ysa`, count of negative `number_ysa`, `lp_penalty`:

| d | dev objective | max hrate | negative numbers | fix objective | fix max hrate | negatives |
| --- | --- | --- | --- | --- | --- | --- |
| 0, -0.5 | 67665.47, 68079.35 | 0.040, 0.085 | 0 | bit-identical | same | 0 |
| -1 | NaN | 3.97 | 360 | 4.8e20 (penalty) | 0.99931 | 0 |
| -1.5 | NaN | 1.80 | 864 | 9.4e20 | 0.99931 | 0 |
| -3 | NaN | 19.9 | 1373 | 1.5e21 | 0.99931 | 0 |

**Reproduction on io-yft** (`scripts/03-repro-io-yft-attach.R`, `output/03-io-yft-attach-lib-dev.log`): the study's Laplace optimum theta* (`02b-re-warm.rds`) with rdev = 0, joint objective, dynamics only (compositions and index switched off for the diagnostics): dev: NaN, max harvest rate 6.66, 701 negative numbers, min number -4.3e6, penalty 6.0e4 (the study measured 7.3 and 696 at its set-up). Fix: finite (4.7e24, all penalty), max harvest rate 0.9993, 0 negatives (`output/03-io-yft-attach-lib-fix.log`). At the conditional modes both give 12355.244 (joint) and max rate 0.272: the cap is slack there.

**Effect today** (`scripts/04-effect-stored-fits.R`, `05-compare-effect.R`, `output/05-effect-comparison.csv`). Joint objective with all deviations as stored, at each stored parameter set, dev vs fix. `max sum F` is the posfun argument's sum, recomputed from the report as `do_dynamics()` does.

| model | joint objective | max hrate | max sum F | negatives | fix minus dev |
| --- | --- | --- | --- | --- | --- |
| opaka quickstart fit (and its start) | 1832.412 | 0.097 | 0.098 | 0 | 0 |
| `io_yft_data` C2 (start); io-yft workflow and export C2 fits | 14920.569; 14406.585 | 0.128; 0.245 | 0.143; 0.269 | 0 | 0 |
| `io_yft_age_sf_fit` | 15601.987 | 0.186 | 0.194 | 0 | 0 |
| `opal_baseline` (WCPO bet, start) | 4087.164 | 0.419 | **0.958** | 0 | 0 |
| epo-bet O1, O2 | 6369.847, 6169.818 | 0.244, 0.280 | 0.303, 0.354 | 0 | 0 |
| npo-swo O1, O1-noLF, O1-noS6, O2, O2b, D | 2493.040 ... 2440.749 | 0.18-0.37 | 0.23-0.50 | 0 | 0 |
| npo-swo sexavg (same six) | 2495.663 ... 2443.449 | 0.12-0.28 | 0.16-0.34 | 0 | 0 |
| npo-bsh O1, **O2** | 1716.993, 1444.596 | 0.000, 0.120 | 0.000, **1.001** | 0 | 0 |
| swpo-alb O1, O1-mid | 6709.579, 5902.538 | 0.000, 0.360 | 0.000, 0.435 | 0 | 0 |

* No stored optimum has a harvest rate above 0.42 or a negative number. The fix changes none of the 25 objectives (difference exactly 0, not just small), so no stored fit or cache is affected.
* The cap is near its limit in two places. WCPO bet's start has `1 - sum F` = 0.042 (penalty 2e-39). **npo-bsh O2** has `sum F` = 1.001 and a posfun penalty of 0.0075 at its optimum, but its largest per-age harvest rate is only 0.12, because the selectivities are not normalised to a maximum of 1 (fleet maxima 0.07-0.81). This is why the fix caps the per-age rate `colSums(h_rate_fa)` and not `sum F`: a `sum F` cap would rescale a fit whose rates are far from 1 (my first version did, and moved npo-bsh O2 by 1.5e-4). The penalty still uses `sum F`, unchanged.
* Bundled random-effect examples do pass through the final attach with non-zero modes: `vignettes/phased-estimation.qmd` (opaka, `rdev_y` random) and `io-yft-new-interface.qmd`; any `opal_fit()` of a random-effect object ends in `opal_attach_fit()`. Opaka's modes range -0.82 to 0.88 (`output/02-attach-opaka-lib-dev.log`).

## Bug 2: attach resets the random effects

**What the code does.** `opal_fit()` optimises on one runtime, then `.opal_optimise_attach()` (`opal-lifecycle.R:432`) calls `opal_attach_fit()`, which builds a *new* runtime with `.opal_refit_runtime()` (random effects at the configured start, 0) and evaluates the objective at `opt$par` through the legacy constructor. This is documented and tested behaviour (#261: an attach or refit must not depend on the earlier fit; `test-random-effect-validation.R` "a refit optimises and attaches independently of the earlier fit" asserts `last_par_best` identical to a freshly built object's). The optimised runtime's modes are dropped.

**Reproduction** (`scripts/03-repro-io-yft-attach.R`, `output/03-io-yft-attach-lib-dev.log`, io-yft set up as the study did, theta* from `02b-re-warm.rds`, modes from `02b-re-warm-sd.rds`):
* Laplace objective at theta*, inner start rdev = 0: **NaN** (46.7 s); inner start at the stored modes: **12429.26447272** (4.5 s). Matches the validation run's 12429.26447 in 3.7 s.
* `opal_attach_fit(x, list(par = theta*, ...))` on the unfitted object: error "`obj` returned a non-finite objective at `opt$par` ... inner optimisation failed" after 188 s.
* Opaka (`scripts/02-repro-attach-opaka.R`): not a failure there. The 51 s random-effect fit gives 1863.909788272 from rdev = 0 and from the modes; the zero start costs 0.59 s on the first call.

**Cause.** On io-yft the failure is bug 1: from rdev = 0 at theta* the dynamics have harvest rates up to 6.7 and 701 negative numbers (above), so the inner Newton iteration starts in a region where the objective is NaN. With bug 1 fixed, the fresh start works: Laplace objective at theta* from rdev = 0 = 12429.26447 (`scripts/03b-io-yft-fresh-start-fix.R`: 372 s with the first variant of the cap and 1175 s with the floor-1e-3 variant, `output/03b-fresh-start-lib-fix-prevvariant.log`, at load 4; the run with the final floor was cut off by a container restart, so its time is not measured; from the modes: 4.5 s unloaded). So the reset is mostly a cost, and a failure only while bug 1 exists. Carrying the modes is still the robust fix when a fresh start fails or is slow.

## Fix (patches in `patches/`, base 8ee5dd9, `git am` checked on a clean worktree)

1. `0001`: `R/dynamics.R`, new `cap_harvest_rate()` called after `posfun()` in `do_dynamics()` and `get_harvest_rate()`; listed in `opal_globals()` (`R/model.R`). Per age, `h_a = colSums(h_rate_fa)`; `excess = eps * log(1 + exp(log(1 + floor) - (1 - h_a)/eps))` (= posfun's smoothed value plus a floor, minus `1 - h_a`; `eps = 0.001`, `floor = 1`); rates are multiplied by `1 - excess/(h_a + 1e-12)`. Properties (tests in `test-harvest-cap.R`): exactly 1 in double precision where `1 - h_a` exceeds about 0.04, so slack fits are bit-identical (the objective differences above are exactly 0); capped total at most 1 - 6.9e-4 however large the demand (checked to h_a = 1e11); no branch on the parameters (RTMB would bake a branch into the tape; comparison on AD values is refused); finite gradient. A floor is needed because posfun's own `new` underflows to 0 for `1 - h_a` below about -0.7, which would give a rate of exactly 1 and zero numbers. Choices that are design decisions: per-age rather than `sum F` (above); the 7e-4 residual stock; the penalty is unchanged.
2. `0002`: `R/opal-lifecycle.R`, internal `.opal_attach_fit(..., random_start = NULL)`; the public `opal_attach_fit()` calls it with no start (behaviour and documentation unchanged). `.opal_optimise_attach()` passes the optimised runtime's `last.par.best[random]`; if the fresh-start attach errors, it is retried once from those modes. A successful attach is unchanged, so the #261 test and bit-for-bit `last_par_best` stay. The alternative (modes first, always) is faster on io-yft but changes `last_par_best` in the 13th digit (a first version did, and failed that test: 14.40003196684969 0.00003422976594 vs ...632) and the attached state would then depend on the fit's path, against #261. Not recommended without the user's decision.

New tests: `test-harvest-cap.R` (17 expectations: capped total below 1 with no negative numbers in `do_dynamics()`, agreement with `get_harvest_rate()`, slack rates unchanged, per-age rather than `sum F`, finite gradient, bit-identity and bounds of `cap_harvest_rate()`), `test-attach-random-start.R` (9: fresh start first, then the modes only on failure; public function never retries; a successful attach does not depend on the offered start). On dev the cap file reports 6 failures and 8 passes (the file stops at the first error in two tests), and the attach file errors (`.opal_attach_fit` missing); both pass with the fix.

## Tests and timing

* **Test suite** (`scripts/07-run-tests.R`, default fast tests, installed `lib-fix`, serial; `output/07-tests-lib-fix.csv`): the full suite (86 files, 1169 tests, 0 failures, 41 skipped by the opt-in gates) passed on the penultimate variant of the cap (floor 1e-3; `output/07-tests-lib-fix-prevvariant.csv`). The final variant (floor 1, as in the patch) changed only the floor constant and the tests' bounds; the container restarted before its full run finished, so only the affected files were rerun on the final code: harvest, attach, model-weight-integration, random-effect-validation, atomic-matmul, golden, dynamics, opaka, lambdas (14 files, 107 tests, 0 failures; `output/07-tests-lib-fix-final-subset.csv`). The full suite on the final patch should be rerun in CI. An earlier variant of the cap failed three existing tests, all instructive and fixed: `test-atomic-matmul.R` (tape of the age-based io-yft fit must stay under 1.2e6 operations; a first, heavier cap gave 1,218,742), `test-model-weight-integration.R` (every function the model calls must be in `opal_globals()`), `test-random-effect-validation.R` (#261, above). No golden or snapshot value changed.
* **Tape size** (deterministic, `scripts/06-timing.R`, `output/06-timing-lib-*.csv`, RTMB `opstack_size`): opaka 74,009 -> 110,311 (+49%); WCPO bet 3,536,562 -> 3,875,067 (+9.6%); age-based io-yft 899,982 -> 1,154,144 (+28%, close to the 1.2e6 gate in `test-atomic-matmul.R`); io-yft C2 911,044 -> 1,165,222 (+28%). The cost is about 8 vector operations per age and season plus a multiply of the fishery-by-age array.
* **Gradient time** (measured, noisy at load 4): WCPO bet 24 -> 26 ms, io-yft age_sf 7 -> 9 ms, opaka 1 -> 1 ms; build time within load noise. Treat as +5-25%, not precisely; the CI smoke A/B on a fork PR is the right measurement. The `benchmark.yaml` smoke profile and instruction counts were not run locally (hours, shared machine); the tape sizes are the leading indicator for its instruction baseline, which would move by roughly the tape ratio for the AD parts.
* Attach cost is unchanged when the first attempt succeeds; a failing first attempt costs its own time (188 s on io-yft before the fix) before the retry.

## For the orchestrator to decide

1. Whether to propose bug 1 at all given zero effect on every stored fit: it is a robustness fix (NaN becomes a finite penalty, no negative numbers), with a tape cost of +10-50%. A cheaper variant is possible only by giving up bit-identity of slack fits.
2. Per-age cap (recommended, selectivities are not normalised) versus the `sum F` cap the code's penalty implies.
3. Attach: fallback (patch) versus modes-first (faster, breaks #261's bit-identity).
4. NEWS: bug 1 is a model change only where the cap binds (draft: "do_dynamics() and get_harvest_rate() now hold each age's harvest rate below 1 (they added posfun()'s penalty but discarded its capped value); fits whose catch never exceeds the stock are unchanged to the last bit; where it did, harvest rates above 1 and negative numbers-at-age gave a non-finite objective and now give a finite penalty"). Bug 2: "opal_fit() retries its final attach from the fitted random effects if the attach from the configured start fails". The user opens any PR; contract stays v6 only if sign-off agrees the cap is not a contract change (no stored fit changes).

## Files

`scripts/`: 00-common, 01 posfun repro (opaka), 02 attach on opaka, 03 io-yft repro (both bugs), 03b fresh start with the fix, 04 effect at stored fits, 05 comparison, 06 timing and tape, 07 test runner. `output/`: logs and csv named by script and library (`lib-dev` 8ee5dd9, `lib-361`, `lib-fix`). `patches/`: the two `git format-patch` files.
