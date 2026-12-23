# Proposed refreshes: the #340 comment (engine draft 3) and a comment on #351

From the handover review, part 2 (2026-12-20). Draft 3 is
`orchestration/opal-engine-study/issue-draft-3-comment-340.md` on
`claude/opal-engine-study` (final 2026-12-19, not posted). It was written
before phase 3 and before the engine report's fact-check. The changes below
are sentence-level: `-` is the sentence as it stands, `+` its replacement;
a `+` alone is an insertion after the sentence quoted above it. Every
number is from the engine report (`engine-study-plan.md`,
`claude/opal-engine-study-plan` a1e266d), with its section.

## A. Draft 3, the comment on #340

### A1. Opening: say which engines and which io-yft

```diff
- Results of the sandbox engine study (opal 361e3e9; io-yft with 256 recruitment deviations as random effects, plus opakapaka, EPO bigeye, NPO swordfish and WCPO bigeye).
+ Results of the sandbox engine study (opal 361e3e9 and b69f483b; io-yft with 256 recruitment deviations as random effects, plus opakapaka, EPO bigeye, NPO swordfish and WCPO bigeye). Phase 3 used the `io_yft_data` bundled with opal, a different data set from the study's io-yft model, so its fits and iteration counts are quoted separately.
```

Report, "Models" and "Engines".

### A2. The cap is no longer only a design item

```diff
- The attach retry is #350 (milestone 1); the harvest cap is #351 (stage 1b design item).
+ The attach retry is #350 (milestone 1); the harvest cap is #351, for which a scalar cap on fishing mortality has since been measured inside opal: bit-identical when slack and finite where the present code gives NaN (stage 1b).
```

Report §3.1.

### A3. Item 3: the driver's gain depends on the model

```diff
- io-yft 133 -> 13 iterations (4764 -> 493 s); opakapaka 60 -> 14; NPO swordfish no gain (flat objective);
+ io-yft 133 -> 13 iterations (4764 -> 493 s) on the study's model and 186 -> 86 (96.8 -> 31.7 min) on the bundled io-yft data; opakapaka 60 -> 14; NPO swordfish no gain (flat objective);
```

Insertion at the end of item 3:

```diff
  The final-gradient check must therefore also detect an inconsistent gradient and restart.
+ The driver can also stop at a different point from the default one: 6.5e-5 apart in objective on the bundled io-yft data, and 5.5e-3 apart on WCPO bigeye with one deviation per year (B0 0.9% lower, one selectivity parameter off its bound). No Laplace fit of the phase 3 comparison reached a maximum gradient below 1e-3, with either driver, so the check is needed whatever the driver.
```

Report item 5, §4.6.

### A4. A seventh item: the identifiability diagnostic

Insertion after item 5 (the MCMC item), renumbering "The terminal
deviations" to 7:

```diff
+ 6. **An identifiability diagnostic.** Report the inner Hessian's smallest eigenvalues and each deviation's data curvature (its inner-Hessian diagonal minus 1/sigma_R^2). On WCPO bigeye the data curvature of some contrasts between adjacent quarters is negative, so only the prior keeps the inner problem well posed, and only below a sigma_R of about 0.75-0.8. One steady inner Hessian and a 268 x 268 eigen-decomposition would have named this in minutes (estimated).
```

Report item 7, §5.3.

### A5. The terminal deviations: a rule now exists

```diff
- 6. **The terminal deviations** are informed mainly by the prior; the study did not measure their effect. To settle in the PR whether they stay random with the rest or are fixed at 0.
+ 7. **The terminal deviations** are informed mainly by the prior. Data curvature is below 1 only at the ends of the series; a count rule (cohorts seen by 20 or fewer composition observations at selectivity above 0.1) gives a terminal window of 6 quarters on WCPO bigeye and 7 on io-yft. The treatments (fixed at 0 with b = 0, tied to a neighbour, left with the prior) were not compared as refits: only "last 8 at 0" was fitted. That comparison belongs to the stage 1b deviation-map work, not to Part A; in Part A they stay random with the rest.
```

Report §5.3, §5.7, §6.

### A6. Measured costs: add the end-to-end times

```diff
  **Measured costs on io-yft for planning**: penalised fit 95 s; Laplace fit with items 1-3 about 8 min; corrected SEs about 2 min (sdreport about 50 min); NUTS (dense metric from the fitted Hessian, 4 x 1500, adapt_delta 0.9) 87 min on 4 cores.
+ On the bundled io-yft data, whole Laplace fits with sigma_R estimated took 96.8 min with the default driver and 31.7 min with the fast one on the development version, and 13.1 min with the stage 1b tape changes as well (single runs, two or three jobs at once).
```

Report §4.6.

### A7. Scale: what "a sparser formulation" turned out to be, and what WCPO needs

```diff
- The zero-cell skip cuts the constant, not the order; larger models need a sparser formulation (stage 1b).
+ The zero-cell skip cuts the constant, not the order. At 300-400 steps with recruitment as the only random process the dense form is affordable (one outer iteration about 50-100 s, estimated). Models with several random processes per step would need a sparser formulation: numbers at age as random states work inside opal with known catch and keep the inner Hessian banded, but the Hessian build's memory stops that at about 192 of io-yft's 256 steps on 15 GB, so it is an option behind a gate, not part of stage 1b.
```

```diff
- for that model the limit is the iteration count, and a converged Laplace fit needs work on its flat selectivity directions first.
+ for that model the limit is identifiability, not cost: within-year recruitment contrasts that the data do not determine, and two flat selectivity parameters. One deviation per year (the stage 1b deviation map) lets the default driver run to a reproducible stopping point with sigma_R estimated (31.2 min with the stage 1b tape changes), with three selectivity parameters at bounds and an indefinite Hessian of the free parameters: a stopping point, not a verified optimum. Until the map exists, fix sigma_R or profile it over a few values, and check the inner Hessian's smallest eigenvalue at each.
```

Report summary points 2 and 3, §3.2, §4.6, §5.3, and the advice under
table 2.1.

### A8. Bias adjustment: no change

The last paragraph stands, with one sentence added (decided 2026-12-20:
the helper, the aligned default and a warning now; the reset to b = 1 with
contract v7): "The reset comes with the stage 1b deviation map; for the
Part A reference fits, b = 1 is set by hand and stated."

## B. A comment for #351 (harvest-rate cap)

The issue's "measured candidate fix" (a per-age cap, tape +9.6% to +49%) is
superseded. Proposed comment:

> **Update from the engine study's phase 3 (2026-12-20; built inside opal
> behind options, development version b69f483b).**
>
> **Recommended form: a scalar cap on fishing mortality.** One factor per
> step scales every fishery's rate so that the largest harvest rate at age
> stays below 1; the penalty is unchanged.
>
> * Slack: objective bit-identical on Opakapaka, the bundled IO yellowfin
>   data and WCPO bigeye; an IO yellowfin Laplace fit is unchanged
>   (objective 14393.15 with and without).
> * Infeasible catch: a finite objective and gradient, largest rate
>   0.9993, no negative numbers.
> * Cost against the same tape-lean loop without a cap: +0.5% (WCPO),
>   +1.8% (Opakapaka), +2.6% (IO yellowfin). Within the 5% target.
> * With selectivity that varies by step the cap needs each fishery's
>   largest selectivity in each step, which cost +15-17% as first written.
>   Replacing it by a bound computed from the data, in R, brings that to
>   **+3.2% on IO yellowfin and +0.7% on WCPO**, still exact when slack.
> * It reads one step's numbers only, so it does not change the sparsity of
>   the inner Hessian under random states.
> * The per-age forms, the earlier candidate among them, cost +3% to +57%
>   of tape and are not recommended.
>
> **Against this issue's four design choices and its acceptance.**
>
> 1. What is capped: the largest total harvest rate at age, not `sum F`, as
>    choice 1 asks. Slack exactness was checked on Opakapaka, IO yellowfin
>    and WCPO bigeye; NPO blue shark O2, the case choice 1 names (`sum F`
>    1.001 with a largest rate at age of 0.12), was not run and should be a
>    test.
> 2. Residual stock: the largest capped rate was 0.9993.
> 3. Bit-identity: kept, within the 5% target, so the cheaper rounding-level
>    alternative of choice 3 is not needed.
> 4. Baranov: built beside it with a smooth bound on F and a penalty; the
>    two are decided together in the engine core.
>
> Acceptance: the first and third points are met; the tape target is met on
> IO yellowfin (+2.6%, +3.2% with per-step selectivity) and Opakapaka
> (+1.8%), measured by the study's scripts, not yet by the benchmark.
>
> **Still open.**
>
> * The penalty's scale. With infeasible catch the objective is finite but
>   very large (about 4e6 to 1e24), because the penalty is on the uncapped
>   demand while the capped stock keeps shrinking. A compressed penalty was
>   not tried. It is settled inside this issue, with no number fixed in
>   advance. Whether the penalty stays on `sum F` or moves to the capped
>   quantity (choice 1's last sentence) is part of the same decision: on
>   blue shark O2 the `sum F` penalty is 0.0075 at the optimum of a fit
>   that is nowhere near the limit.
> * It caps the largest rate at age: where it binds, ages below the bound
>   are scaled too.
> * The original failure point (largest rate 6.66 on the study's IO
>   yellowfin model) was not rerun; the infeasible points here were made by
>   lowering log B0.
> * The cap was not run through an inner solve started from an infeasible
>   state.
>
> **Acceptance for the penalty scale.** An MCMC run without optimiser
> bounds, on a model whose draws reach infeasible catch, stays finite; its
> divergences and the share of draws with infeasible catch are reported.
> MCMC without optimiser bounds is scheduled after this issue.
>
> **Where it lands.** With the stage 1b engine core (#299), the bound built
> by setup (#298). Proposed milestone: "Stage 1b: new engine". Stage 1a's
> visible effect is covered by #350 (attach retry) and #347 (a start that
> is not finite names its cause).

Report §3.1, §4.5, item 13.
