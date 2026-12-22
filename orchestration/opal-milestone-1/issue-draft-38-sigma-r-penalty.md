## Problem

In a penalised fit that **estimates** `sigma_r`, opal's estimate comes out too low. A fit with `sigma_r` fixed, the default of a new configuration, is not affected.

The recruitment penalty is, up to a constant, the sum over the deviations of `dev^2 / (2 sigma_r^2) + log(sigma_r)`. The second term favours a small `sigma_r`, and opal counts it once per deviation. But a penalised fit pulls poorly informed deviations towards 0, so the estimates vary less than recruitment does. Counting each of them in full then drags `sigma_r` down, and with little information it can collapse.

Stock Synthesis multiplies `log(sigma_r)` by the sum of the bias adjustment values b instead of the number of deviations (`sd_offset_rec = sum(biasadj) * sd_offset`, `SS_popdyn.tpl` line 62; `recr_like = sd_offset_rec * log(sigmaR)`, `SS_objfunc.tpl` line 759; source at b2b0b03). A deviation that the data hardly inform has b near 0 and counts for little.

`opal_bias_adjust()` (#359) corrects mean recruitment, not this term.

## Evidence

Simulated deviations with a true `sigma_r` of 0.6, 60 years, 300 replicates (no population model):

| SE of the data on each deviation | opal's penalty | b-weighted, as SS3 |
| --- | --- | --- |
| 0.1 | 0.59 | 0.60 |
| 0.2 | 0.56 | 0.60 |
| 0.3 | 0.50 | 0.60 |

At an SE of 0.3, 13% of the replicates had no estimate above the lower limit under opal's penalty, and 3% under the other; they are left out of the means.

Opakapaka with `sigma_r` estimated: 0.21 with opal's penalty and 0.31 with the b-weighted one; B0 4,153 and 4,227. The truth is not known there, and only the recruitment deviations were weighted, not the initial-age ones.

Scripts: `orchestration/opal-milestone-1/prs/sigma-r-penalty/` in the sandbox.

## Proposal

For **penalised** fits under the **default preset** of the new engine: multiply `log(sigma_r)` by the sum of b over the estimated deviations, for recruitment and initial-age deviations alike.

* With random effects or MCMC, b is 1 and the full normal density is needed. Nothing changes.
* The legacy preset keeps its penalty, so earlier results are reproduced.
* With b = 1 everywhere the result is the same as today.
* The b values are data, so there is no extra cost in speed.
* 0.2.x is not changed. A sentence in the help says that a penalised fit underestimates `sigma_r` and advises to fix it.

## To settle first

1. **A check on a full model**, by simulation: simulate from a fitted model with a known `sigma_r`, refit with both penalties, and compare `sigma_r`, B0 and depletion. The change goes in only if it holds there.
2. **Number of refits.** b depends on `sigma_r` and the reverse. On Opakapaka `sigma_r` was 0.35 after one refit and 0.31 when settled, so the single refit that `opal_bias_adjust()` does by default is not enough when `sigma_r` is estimated. Proposed: a message that advises more refits in that case.
3. **Shared deviations.** One that several steps share counts once, with the b that #361 derives for it.
4. **The term is not a density** when b is below 1. Simulation of deviations keeps the full N(0, `sigma_r`), and the help says that objectives with different b are not comparable.

## Acceptance

* The simulation check above, reported in the PR.
* With b = 1, and with `sigma_r` fixed at any value, estimates are unchanged; with random effects the objective and gradient are unchanged.
* The legacy preset is unchanged, bit for bit.
* The new term equals SS3's formula on a small example.
* DESIGN, ENGINE-SPEC (R33, R35), the help and NEWS say how the term is weighted and credit Stock Synthesis (Methot and Wetzel 2013, doi:10.1016/j.fishres.2012.10.012) and Methot and Taylor (2011, doi:10.1139/f2011-092) for the bias adjustment.

Goes with #361; before #302, whose model tests should use it.
