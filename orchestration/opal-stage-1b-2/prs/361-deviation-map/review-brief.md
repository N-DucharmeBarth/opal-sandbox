# #361 with #373: review, brief for the reviewer

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. Report only: change no code of opal and push nothing to its repositories.

**What.** Fork `https://github.com/N-DucharmeBarth/opal`, two stacked branches on f45de1b1 (`301-profiles-grid-mcmc`):
1. `tmp-361-deviation-map`, 7cc164fc: recruitment and initial deviations by step, by year, fixed and shared; the density counts each estimate once; simulation; names.
2. `tmp-361-bias-adjustment`, e12cd39d (holds part 1): the bias adjustment b by the way of estimating (penalised, random, sampled), weights, `opal_bias_adjust()`, `methot_taylor_ramp()` and `opal_tune_sigma_r()` on the new engine, `init_from(fixed = "keep", "replace")`.

**Read.** `CLAUDE.md`; `opal-patches/ORCHESTRATION.md`; in this folder `issues.md`, `brief.md`, `decisions.md`, `notes.md`, `mistakes.md`, both drafts; `../361-shared-deviations/report.md` and `decisions.md` (derivation, study, what the project lead decided). In opal: `dev/ENGINE-SPEC.md` 6 (end), 7, 11 to 13; `dev/CONFIG-SPEC.md` 5.3, 5.12; `dev/DESIGN.md` 5.4, 6, 7.

## Part 1

1. **Objective by hand.** A small model of your own in plain R or RTMB, not opal's code: per year on quarters, shared at the end, fixed at 0 and at another value, initial ages shared, weights, estimated `sigma_r`; default and legacy preset. Value and gradient; penalised, Laplace, sampled.
2. `simulate()`: SD and correlation of what is drawn; the mean of recruitment on the curve; fixed ones not redrawn.
3. The estimates seen by the optimiser, the Hessian of the random effects, MCMC, `opal_estimates()`, profiles, jitter, `init_from()`, `opal_compare()`, save and read: each shared value once, right names and years ("2003" for a whole year), nothing lost.
4. Existing models: identical to the last bit, except the constant of io_yft on the default preset: is that right?

## Part 2

5. **b.** Work out for a linear case and for one real model what b has to be in each way of estimating, with ramp, weight, shared and fixed deviations; mean recruitment on the curve. Random and sampled: the full variance; a ramp set aside, said once. Phases, profiles and attached draws: which b, and is it recorded?
6. `opal_mcmc()` samples another tape than the fit when b differs: right density, right starts, draws evaluated with their own b afterwards (`opal_posterior()`, check, `opal_update()`, save and read, grid).
7. `opal_bias_adjust()` and `opal_tune_sigma_r()` on both engines: same result for Opakapaka; shared deviations; a deviation at its bound (SE as if it were not there *(proposed)*); a tuned model written into the configuration, set up again, gives the same fit.
8. **`init_from()`:** both options on both engines, for a fit and a parameter list; the message with both numbers; the examples in the help run and show what they say; who inside opal, the vignettes and this sandbox's converter relied on the old default?
9. The *(proposed)* points of `notes.md`, 1 to 10: do you agree with each? A line each for the project lead.
10. What changes for users: Laplace fits and MCMC with a ramp (B0 +4.4% on Opakapaka, +7.8% on io_yft): is it said where they will see it?

## Both

At least 12 mistakes on purpose in each part. Simpler? At most six cuts, each with its lines. Conflicts and sense with `tmp-301-parameter-names` (189eafda: `also`), `tmp-360-min-age` (991d1649) and `tmp-302-catchability-unit`. Messages, help, drafts and NEWS: true, plain, each printed call right when copied.

**How.** Set up R as `CLAUDE.md` says. Runs of a few minutes at most, at most 3 side by side. Rank the findings: blocking, should fix, nit, question of design; each with the input that shows it and what you ran. Say what you did not check. Send part 1 when it is ready, without waiting for part 2. Write `review.md` in this folder on your own branch `claude/opal-361-review`, commit and push there, and send me at most 18 lines for each part with `send_message`. Keep the session for the check of the fixes. No model names in files or commits, apart from the attribution lines of your own instructions; no personal data of the user to any outside service.
