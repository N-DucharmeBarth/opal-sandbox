# #320 replication: simulation studies (simulations/timing, simulations/selectivity)

## Final run (2026-12-24)

Date 2026-12-24. opal `dev` 59bd47ab. Both scripts ran unchanged and their tables are identical to the first run's (`results/first-run/`). There are still no opal fits in these studies.

---

The first run (2026-12-18, opal 12864ad3) follows as it was written.

Date 2026-12-18. opal upstream `dev` 12864ad32d81 (0.2.3), R 4.6.2, installed from a clone into a private library (`OPAL_LIB`, default `/tmp/lib`). Scripts in `scripts/` (run `Rscript --no-init-file`, in order 01-02), tables in `results/`.

## Summary

* **The studies have no stored opal fits and fit no opal model.** Both run a hand-written RTMB model (`simulations/timing/R/timing-model.R`) as operating and estimation model. opal is used in one place: `timing/01-om-inputs.r` calls `opal_read()`, `check_opal_contract()` and `opal_rtmb()` on the io-yft C2 fit to take B0, h, sigma_r, recruitment deviations and C2's selectivity parameters. The brief's steps 1-3 (legacy round trip, refit, verb-built) therefore do not apply; the opal refit and OSA on simulated data are covered by the io-yft and npo-swo reports. By the orchestrator's decision the studies' own replicates (deterministic runs, simulation-estimation) were not rerun.
* Checked instead: **A** the input link, **B** that the studies' (start, start) convention is opal's, **E** the gaps.
* A: both `om-inputs.rds` regenerate; selectivity's is identical, timing's differs by at most 1.5e-7 (absolute) in C2-derived values.
* B: with opal's own selectivities and catch, the studies' model reproduces opal's C2 trajectory to 1.6e-6 relative (SSB, depletion), 3.5e-6 (numbers at age), 3e-11 (catch) and 1.5e-10 (index shape) once the recruitment bias correction is matched. The studies' constant -sigma^2/2 correction differs from C2's `bias_adj_y` ramp and moves SSB by up to 20%.
* No opal defect found; no issue draft.

## A. Input link (`01-input-link.R`, `results/01-input-link*.csv`)

`opal_read()` of `case-studies/io-yft/vignettes/data/io-yft-workflow-fit.rds` (C2, contract v6) and `check_opal_contract()` pass on 0.2.3. `01-om-inputs.r` of each study was rerun and its `om-inputs.rds` compared with the stored one (stored files restored afterwards).

| study | identical | result |
|---|---|---|
| selectivity | yes | `all.equal(tolerance = 0)` TRUE (it reads the stored timing inputs, not opal) |
| timing | no | 4 components differ, all values derived from C2's estimates |

Timing differences: `truth$log_B0` 3.0e-8 absolute (2.0e-9 relative), `truth$log_q` 4.5e-8, `truth$rdev_y` 2.5e-8 (relative 1.1e-6 on near-zero values), `truth$par_sel` 1.5e-7 (1.7e-7 relative). Everything not derived from the fit (data, M, spawning potential, catch groups, length-at-age) is identical. The stored inputs were written from C2 estimates that differ from the file's by ~1e-8; the repository history is a single commit, so the cause (a re-saved or re-polished fit, or the build) cannot be traced. The size is far below anything the studies' results depend on. Tolerance: 1e-6 relative.

## B. Convention cross-check (`02-convention-check.R`, `results/02-*.csv`)

Claim tested: the studies' (method "start", timing "start") is opal's convention. Inputs: C2's stored estimates; B0, h, sigma_r, recruitment deviations, M and spawning potential from the fit; the 20 selectivities at age from `opal_report()$sel_fya` (constant in time); catch from `data$catch_obs_ysf`, all 20 fisheries (the studies pool them into 3 groups; pooling is not under test). The studies' `dynamics()` runs on these and is compared with `opal_report()`.

| quantity | as studied (constant -sigma^2/2) | recruitment bias matched |
|---|---|---|
| spawning biomass, 257 values | max rel diff 0.195 | 1.6e-6 (6.6 on 4.1e6) |
| static depletion | 0.195 | 1.6e-6 |
| numbers at age, start of step | 0.261 | 3.5e-6 |
| recruits (age class 1) | 0.200 | 1.0e-7 |
| catch by fishery and step (16 fisheries with catch) | 3.1e-11 | 3.1e-11 |
| index shape: opal prediction / (N . sel at step start), per series | relative spread 6.8-8.8% | 1.3-1.7e-10 (constant: this is q) |
| B0, R0 | 0 | 0 |
| terminal depletion | opal 0.3403 vs studies 0.2676 | matches to 1.6e-6 |

Findings:

1. **Removal and observation timing agree.** With the recruitment correction matched, catch is exact (3e-11) and the index is a constant multiple of start-of-step selected numbers (spread 1.5e-10), so opal's "start" removal, SSB at the start of the step and index at the start are what the studies call (start, start).
2. **Recruitment bias correction differs.** opal's C2 uses SS3's ramp `bias_adj_y` (0.12 early, 0.71 at the plateau, 0 at the end) in `exp(rdev - bias_adj_y * sigma^2/2)`, with SSB of the step being entered (verified to machine precision); the studies use a constant -sigma^2/2 (bias adjustment 1). That alone changes terminal depletion of the same deviations from 0.340 to 0.268. It does not affect the studies' own conclusions (OM and EM share it, deviations are redrawn) but it means their OM at C2's deviations is not C2. `recruitment_bias_adjustment` is a configuration table in the 1a spec (`bias_adj_y` unchanged), so the studies' choice is expressible; not exercised here.
3. **Residual 1.6e-6** is the initial state: opal starts from `init_F` = 1e-8 per fishery, the studies from an unfished state (numbers at step 1 differ by 3.5e-6 relative; it propagates unchanged).
4. opal's `dynamic_depletion_y` divides by a dynamic B0 (recruitment-deviation path without catch); the studies' depletion is SSB / B0 = opal's `static_depletion_y`. Compared accordingly.

## E. Gaps and mapping to stages

What the studies use that today's opal (`harvest_rate` only, annual or sub-annual single step, 0.2.x engine) cannot express as a setting. List only; nothing was worked around. Stages are `dev/DESIGN.md` section 8.3 (`CONFIG-SPEC` 5.13, 9.5).

| studies' feature | opal today | stage that adds it |
|---|---|---|
| `start`: catch removed at the start, then M | **is** `harvest_rate` (B, finding 1) | none |
| `pope_mid`: M half a step, one catch pulse, M half | not available | 6 (Pope pulses at an event fraction; fraction 0.5) |
| `baranov`: continuous F by fixed-point iteration | not available | prototype by April (decision in `issue-draft-04-baranov-scope.md`, option 3), full support at 10; opal's planned default solver is Baranov with 3 Newton steps, not the studies' 8-30 fixed-point iterations |
| `mid` biology timing: length-at-age and index at mid-step | not available (biology at one time per step) | 5 (biology versions by event fraction), 6 (observations at fractions); under continuous F, mid-step biology is the stage 10 default per CONFIG-SPEC |
| length-based and age-based selectivity bases | length-based double normal is C2's; age-based exists (F2_AGESF, io-yft report) | present in 0.2.x; not exercised here. A fishery with both bases at once (the studies' OM/EM crossing) is a per-fleet choice of `selectivity_length` or `selectivity_age`; not tested |
| fleet pooling (16 fisheries into 3 groups) | data preparation, not a model feature | none |
| constant -sigma^2/2 recruitment correction | `bias_adj_y` set to 1 | none (expressible; not exercised) |

The Baranov row agrees with `issue-draft-04-baranov-scope.md`: the studies' conclusion that Baranov and Pope timing differ in SSB is the evidence behind the decision that continuous F, not Pope pulses, is the planned default. The studies' fixed-point iteration (8-30 steps) is not opal's design (3 Newton steps with an F cap).

## Not run, and why

* The studies' deterministic and simulation-estimation scripts (02, 03): they run the studies' own RTMB model, not opal (orchestrator decision).
* Refit, OSA and simulation through opal for these studies: no opal model exists to refit; covered by the io-yft and npo-swo reports.

## Reproduce

```
Rscript --no-init-file orchestration/opal-milestone-1/replication/simulations/scripts/01-input-link.R
Rscript --no-init-file orchestration/opal-milestone-1/replication/simulations/scripts/02-convention-check.R
```
(`OPAL_LIB` set to a library with opal at 12864ad.)
