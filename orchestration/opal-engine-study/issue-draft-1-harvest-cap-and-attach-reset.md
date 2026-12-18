Dynamics: posfun() harvest cap discards its capped value; the final attach of a random-effect fit restarts the random effects at 0

Bug (both). Found by the engine study for #340 Part A. No stored or bundled fit is affected today; large random-effect fits fail.

## Problem

### 1. The harvest-rate cap adds a penalty but does not cap

`do_dynamics()` (`R/dynamics.R:281`) and `get_harvest_rate()` (`R/dynamics.R:397`) call `tmp <- posfun(1 - sum_F, eps)` and use only `tmp$penalty`; `tmp$new`, the smoothed positive value, is discarded. Harvest rates, the catch prediction and the survivors `(1 - hrate)` all use the uncapped rates. When the catch demands more than the stock, harvest rates pass 1, numbers at age go negative and the objective is NaN, instead of a large finite penalty that steers the optimiser (or the inner Newton step) back.

Measured (sandbox, opal dev 8ee5dd9; 361e3e9 gives identical numbers):

| case | objective | largest harvest rate | negative numbers at age |
| --- | --- | --- | --- |
| bundled opaka, `log_B0` lowered by 1 | NaN | 3.97 | 360 |
| bundled opaka, `log_B0` lowered by 3 | NaN | 19.9 | 1373 |
| io-yft (Indian Ocean yellowfin, 256 recruitment deviations) at its Laplace optimum, deviations at 0 | NaN | 6.66 | 701 |

### 2. The final attach of `opal_fit()` restarts the random effects at their configured values

`opal_fit()` optimises on one runtime and then attaches the result with `opal_attach_fit()` (`R/opal-lifecycle.R:432` via `.opal_optimise_attach()`), which builds a new runtime with `.opal_refit_runtime()` (`:131`, `:176`) whose random effects start at the configured values (0) and evaluates the objective at `opt$par`. That independence is deliberate and tested (#261). On io-yft, from deviations of 0 at the optimum, the dynamics hit problem 1 and the inner solve starts at NaN: `opal_attach_fit()` errors ("non-finite objective at `opt$par`") after 188 s. From the fitted modes the same objective is 12429.26447 in 4.5 s. This is how a 3.8 h random-effect fit of io-yft failed at its last step.

On bundled opaka the attach succeeds from 0 (0.6 s extra). With problem 1 fixed the io-yft attach from 0 also succeeds, but slowly (372 s and more under load, against 4.5 s from the modes).

## Effect on existing fits: none

The fix below changes no objective of 25 bundled and case-study fits (difference exactly 0): bundled opaka, `io_yft_data` C2 and its stored fits, `io_yft_age_sf_fit`, `opal_baseline` (WCPO bigeye), and the sandbox's EPO bigeye, NPO swordfish (both variants), NPO blue shark and SW Pacific albacore fits. Their largest harvest rate is 0.42; none has a negative number at age. No golden or snapshot value changes.

## Proposal

1. A new `cap_harvest_rate()` after `posfun()` in both functions (listed in `opal_globals()`). Per age, `h_a = colSums(h_rate_fa)`; the fishery rates are multiplied by `1 - excess / h_a`, with `excess` a smooth (posfun-style) function of `1 - h_a` plus a floor. Properties:
   * exactly 1 in double precision where `1 - h_a` exceeds about 0.04, so slack fits are bit-identical;
   * capped total at most 1 - 6.9e-4 for any demand (tested to 1e11);
   * no branch on parameters; finite gradient;
   * the floor is needed because posfun's own `new` underflows to 0 for `1 - h_a` below about -0.7.
   The cap is per age, on the summed harvest rate, not on `sum F`: selectivities are not normalised to a maximum of 1, and one stored fit (NPO blue shark O2) has `sum F` = 1.001 with a largest per-age rate of 0.12; a `sum F` cap moved it by 1.5e-4. The penalty is unchanged.
2. `opal_fit()`'s final attach retries once from the optimised runtime's modes when the attach from the configured start errors (internal `.opal_attach_fit(random_start =)`; public `opal_attach_fit()` unchanged). A successful attach is unchanged, so the #261 independence and its test hold. Starting from the modes always would be faster but makes the attached state depend on the fit's path (`last_par_best` differs in the 13th digit) and is not proposed.

Patches (sandbox branch `claude/opal-engine-study-engine-bugs`, `orchestration/opal-engine-study/b-engine-bugs/patches/`, `git format-patch` against 8ee5dd9) with tests `test-harvest-cap.R` (17 expectations; 6 fail on dev) and `test-attach-random-start.R` (9).

## Cost (to decide)

The cap adds about 8 vector operations per age and season: tape +49% on opaka (74,009 -> 110,311), +28% on the age-based io-yft fit (899,982 -> 1,154,144, close to the 1.2e6 gate in `test-atomic-matmul.R`), +9.6% on WCPO bigeye. Gradient time +5-25% (measured under load; indicative). The benchmark smoke A/B on the PR is the measurement; the PR text needs a `Performance rationale:` line and the `performance-accepted` label if a gate trips. Whether a robustness fix that changes no current fit is worth that cost, or a cheaper cap that gives up bit-identity of slack fits is preferred, is a maintainer decision.

## Decisions for the user (before the PR)

1. **Cost.** Choose one of:
   * (a) the proposed per-age cap, with tape +10-49% and gradient time +5-25%, and slack fits bit-identical;
   * (b) a cheaper cap that gives up bit-identity of slack fits, with tape and timing to be measured;
   * (c) no cap change now: fix only the attach retry, and document that the cap is a penalty, not a cap. Random-effect fits then still fail where the attach start overshoots, until the retry catches it.
2. **NEWS wording.** The two entries in the Acceptance section, as drafted or edited.
3. **Model contract.** Keep v6 (no stored fit changes; the model changes only where the cap binds, where it was NaN before) or bump it.

## Acceptance

* `do_dynamics()` and `get_harvest_rate()`: no harvest rate at or above 1 and no negative number at age for any parameter value; finite objective and gradient where the catch exceeds the stock (opaka with `log_B0` lowered by 1 to 3; io-yft at its optimum with deviations at 0).
* Objective unchanged to the last bit at every bundled fit and stored optimum where the cap is slack.
* A random-effect `opal_fit()` whose attach from the configured start fails completes from the fitted modes; the #261 test stays green.
* Full test suite green (the sandbox ran the full suite on the penultimate variant, 1169 tests, 0 failures; the affected 14 files on the final patch, 107 tests, 0 failures).
* NEWS: "`do_dynamics()` and `get_harvest_rate()` now hold each age's harvest rate below 1 (they added `posfun()`'s penalty but discarded its capped value). Fits whose catch never exceeds the stock are unchanged to the last bit; where it did, harvest rates above 1 and negative numbers at age gave a non-finite objective and now give a finite penalty." and "`opal_fit()` retries its final attach from the fitted random effects if the attach from the configured start fails." Whether the cap counts as a model-contract change (v6 kept) is for sign-off; no stored fit changes.

Sources: sandbox branch `claude/opal-engine-study-engine-bugs`, `orchestration/opal-engine-study/b-engine-bugs/` (`results.md`; scripts `01`-`07`; outputs named by script and library); the io-yft attach failure also in `claude/opal-milestone-1-engine-validation`, `orchestration/opal-milestone-1/prototypes/engine-validation/results.md` (Task 2).
