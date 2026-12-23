# comment on #351

**Update from the engine study's phase 3 (2026-12-20; built inside opal behind options, development version b69f483b).**

**Recommended form: a scalar cap on fishing mortality.** One factor per step scales every fishery's rate so that the largest harvest rate at age stays below 1; the penalty is unchanged.

* Slack: objective bit-identical on Opakapaka, the bundled IO yellowfin data and WCPO bigeye; an IO yellowfin Laplace fit is unchanged (objective 14393.15 with and without).
* Infeasible catch: a finite objective and gradient, largest rate 0.9993, no negative numbers.
* Cost against the same tape-lean loop without a cap: +0.5% (WCPO), +1.8% (Opakapaka), +2.6% (IO yellowfin). Within the 5% target.
* With selectivity that varies by step the cap needs each fishery's largest selectivity in each step, which cost +15-17% as first written. Replacing it by a bound computed from the data, in R, brings that to **+3.2% on IO yellowfin and +0.7% on WCPO**, still exact when slack.
* It reads one step's numbers only, so it does not change the sparsity of the inner Hessian under random states.
* The per-age forms, the earlier candidate among them, cost +3% to +57% of tape and are not recommended.

**Against this issue's four design choices and its acceptance.**

1. What is capped: the largest total harvest rate at age, not `sum F`, as choice 1 asks. Slack exactness was checked on Opakapaka, IO yellowfin and WCPO bigeye; NPO blue shark O2, the case choice 1 names (`sum F` 1.001 with a largest rate at age of 0.12), was not run and should be a test.
2. Residual stock: the largest capped rate was 0.9993.
3. Bit-identity: kept, within the 5% target, so the cheaper rounding-level alternative of choice 3 is not needed.
4. Baranov: built beside it with a smooth bound on F and a penalty; the two are decided together in the engine core.

Acceptance: the first and third points are met; the tape target is met on IO yellowfin (+2.6%, +3.2% with per-step selectivity) and Opakapaka (+1.8%), measured by the study's scripts, not yet by the benchmark.

**Still open.**

* The penalty's scale. With infeasible catch the objective is finite but very large (about 4e6 to 1e24), because the penalty is on the uncapped demand while the capped stock keeps shrinking. A compressed penalty was not tried. It is settled inside this issue, with no number fixed in advance. Whether the penalty stays on `sum F` or moves to the capped quantity (choice 1's last sentence) is part of the same decision: on blue shark O2 the `sum F` penalty is 0.0075 at the optimum of a fit that is nowhere near the limit.
* It caps the largest rate at age: where it binds, ages below the bound are scaled too.
* The original failure point (largest rate 6.66 on the study's IO yellowfin model) was not rerun; the infeasible points here were made by lowering log B0.
* The cap was not run through an inner solve started from an infeasible state.

**Acceptance for the penalty scale: an MCMC test.** Kim (2026, doi:10.1016/j.fishres.2026.107890) compares four treatments of infeasible catch in a state-space surplus production model under NUTS. The one closest to this cap keeps the observed catch and adds a smooth hinge on the harvest rate (threshold 0.999) with a normal penalty on the excess (SD 0.01). It and a smooth catch cap were the most stable, with the centred parametrisation; hard rules gave more divergences and larger calibration errors. A large effective sample size did not go with good calibration, so R-hat and effective sample size are not enough. The test therefore has these parts:

* At least two penalty scales: the present `sum(excess^2) / 0.001`, and Kim's, `excess^2 / (2 * 0.01^2)`, about 5 times stronger on the same excess.
* Without optimiser bounds, on Opakapaka, with priors wide enough that some draws reach infeasible catch:
  * a **prior-only run** (no data likelihood; cap and penalty on), comparing the realised prior with the stated one for the parameters, B0 and depletion;
  * **simulation-based calibration**: true values drawn from that realised prior (the penalty is part of the density, so the stated prior is the wrong reference), data simulated, the model refitted, and the ranks of B0, terminal biomass, depletion and harvest rate checked for uniformity;
  * **divergences** and tree-depth saturation, and the share of draws with infeasible catch.
* One run on a larger model whose draws reach infeasible catch stays finite, with the same counts reported.
* The scale is chosen from these results, and the numbers go in the pull request. Any penalty change keeps slack fits unchanged or goes through the numerical-change protocol.

The test calls the sampler directly without bounds; the change of `opal_mcmc()`'s own defaults is {{D4}}, scheduled after this issue.

**Where it lands.** With the stage 1b engine core (#299), the bound built by setup (#298). Milestone: "Stage 1b: new engine". Stage 1a's visible effect is covered by #350 (attach retry) and #347 (a start that is not finite names its cause).
