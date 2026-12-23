# #377: does the b-weighted sigma_R penalty hold up in a full model? (brief, 2026-12-23)

A study in the sandbox. **No change to opal.** It decides whether #377 goes into the new engine (the project lead decides, from your numbers). Part 2 measures the bias of #380.

## Read first
`CLAUDE.md`; `opal-patches/ORCHESTRATION.md` ("Current rules"); the issue (`../../issue-draft-38-sigma-r-penalty.md`); the scripts here (`toy-sum-b.R`, `opakapaka-estimated-sigma-r.R`); opal's `?opal_bias_adjust`, `?methot_taylor_ramp`; `dev/ENGINE-SPEC.md` R33, R35, R36; SS3 source (nmfs-ost/ss3-source-code b2b0b03): `SS_popdyn.tpl` 10-62, `SS_objfunc.tpl` 750-815. Read `../../posting-2026-12-23/issue-truncate-tails.md` for part 2.

## Part 1: sigma_R
**Simulate** from fitted opal models with a known sigma_R: recruitment (and initial-age) deviations drawn from N(0, sigma_R) with the full adjustment (b = 1), so that mean recruitment equals the curve; then the observations, with the likelihood that is fitted. Catches stay as observed; say how many replicates become infeasible and what you do with them (dropping them can bias the comparison: report it).
* Models: Opakapaka first (fits in seconds); then the IO yellowfin penalised model with few replicates, if time allows.
* sigma_R 0.3, 0.6, 0.9; composition data as informative as in the model, and with a tenth of the sample size.

**Refit**, sigma_R estimated, with:
| | log(sigma_R) counted | b |
| --- | --- | --- |
| A | per deviation (opal today) | 1 |
| B | per deviation | Methot-Taylor, iterated until settled |
| C | sum of b (SS3; #377) | the same, iterated |
| D | none: sigma_R fixed at the truth | the same |
| E | Laplace, deviations random (the reference) | 1 |
| F | sigma_R set by `sqrt(var(dev) + mean(SE^2))` and iterated (Methot and Taylor 2011; as r4ss reports) | the same |

Initial-age deviations get the same treatment as the recruitment ones. b and sigma_R depend on each other: report the number of refits until settled, and cases that do not settle or collapse.

**Report** bias and RMSE (with Monte Carlo standard errors) of sigma_R, B0, final depletion and MSY where cheap; coverage of the 95% intervals; failures. Same seeds for all methods. Enough replicates that the Monte Carlo error is clearly smaller than the difference that matters (aim at 100 or more on Opakapaka; say what you reached).

**Answer**: is C better than A and B in a full model? Where does it fail? Is F as good and simpler? How far are all of them from E? What would you advise a user who wants to estimate sigma_R?

## Part 2: `tails = "truncate"` (#380), smaller
On one simulated length-composition model with 5%, 15% and 30% of the fish outside `min_size`/`max_size`: bias of selectivity, B0 and depletion with `"accumulate"`, `"truncate"` as today, and truncation on both sides (prepare the data without the tails and with the sample size of the fish inside).

## Rules
* Check the machinery before the long runs: with b = 1 everywhere C equals A; C's extra term equals SS3's formula by hand; a self-test at the truth with much data recovers the parameters.
* Use opal's `dev` (b2fa93c0 or later) unchanged. The weighted penalty is a wrapper around the objective and gradient, as in `opakapaka-estimated-sigma-r.R`.
* Do not tune a method until it wins. Report every run, also those that go against #377.
* Runs in parallel over the cores; save results per replicate, so a stopped run can continue; commit and push often. Scripts, a results table (csv) and one or two figures; no file over 1 MB.
* Credit Methot and Taylor (2011), Stock Synthesis and r4ss.
* Output: `results.md` here, first page readable by the project lead: the answer, one table, what is uncertain. Sandbox branch `claude/opal-milestone-1-377-study`.
