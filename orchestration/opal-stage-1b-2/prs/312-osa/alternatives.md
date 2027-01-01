**Decided on 2027-01-01: A is the default, the exact ones are the recommended last step** (`decisions.md`). A is built with SparseNUTS.

# Residuals with random effects: faster ways (for a decision of the project lead)

B, C and D by every k-th sample are not built. Scripts: `study/`. Times on one core of a shared machine (up to twice as fast when it is free).

| | Opakapaka | IO yellowfin | WCPO bigeye | Right for | Weakness |
|---|---|---|---|---|---|
| Random effects, residuals | 75; 1,284 | 256; 24,831 | 268; 12,164 | | |
| **Exact one-step-ahead (built)** | 1 to 2 h, from parts | weeks (the 176 index values alone about 2 days) | weeks (the 268 index values alone about 2 weeks) | true model: standard normal, independent (Laplace error) | time |
| **A. One draw of the random effects given all data, then the fixed-effect residuals** | 10 s | 2 min | 22 min, measured on a loaded machine | true model: standard normal, independent | the draw has seen the data: blind to slow misfit that recruitment can take up; changes with the draw |
| B. Exact, Hessian kept between evaluations | 20 to 30 min, estimated | days, estimated | days, estimated | as exact | opal's own inner optimisation in place of TMB's |
| C. Exact on several cores | 2.6 times faster on 3, same numbers | the same factor | the same factor | as exact | 1.5 to 2 GB per process |
| D. Exact for a part (fleet, years, every k-th sample) | in proportion | 1% of the bins: hours | the same | as exact, for the part | says nothing of the rest |
| Random effects at their estimates | seconds | seconds | seconds | not right | uses the data twice: SDNR too small (0.91 for an index) |

## A: why it is right, and when

If the model is true, one draw of the random effects from their distribution given all data has, with the data, the joint distribution of the model. So the data have their usual distribution given the draw, and the fixed-effect residuals are standard normal and independent. That is not so for the mean or the mode. The idea of testing with such a draw: Waagepetersen (2006, abstract read); the full texts of this paper and of Thygesen et al. (2017) could not be opened from the session, so the argument here is derived and simulated, not quoted.

The derivation takes the fixed effects as known; here, as in the exact method, they are the true values.

**Small model** (12 years, one index, one fleet, 8 residuals per sample, sigma_R 0.6, true fixed effects). Share of data sets (%) in which a 5% test rejects: SDNR of the index; trend of the index residuals; SDNR of the compositions; size of the recruitment deviations.

| True data | Method | Index | Trend | Compositions | Deviations | Sets |
|---|---|---|---|---|---|---|
| the model is true | exact | 5.5 | 4.0 | 5.0 | - | 200 |
| | draw | 7.0 | 1.5 | 6.0 | 7.0 | 200 |
| | estimates | 6.0 | 1.5 | 4.0 | 22.0 | 200 |
| index error twice as large | exact | 91 | 29 | 1 | - | 100 |
| | draw | 83 | 29 | 7 | 4 | 100 |
| overdispersed compositions | exact | 3 | 6 | 84 | - | 100 |
| | draw | 5 | 8 | 82 | 7 | 100 |
| sigma_R 1.2, not 0.6 | exact | 9 | 9 | 3 | - | 100 |
| | draw | 7 | 4 | 6 | 22 | 100 |
| catchability grows 6% a year | exact | **65** | 18 | 6 | - | 100 |
| | draw | **14** | 9 | 5 | **33** | 100 |

With 100 sets a share is uncertain by up to 5, with 200 by 1.5 near 5%.

**The draw itself.** A draw from the Laplace approximation alone is not good enough: on Opakapaka the index SDNR is 0.47 (mean of 60 draws), with draws weighted by the model 0.32. A short MCMC of the random effects alone, the fixed effects held, gives 0.34 (SD between draws 0.06). It takes 0.015 s an iteration on Opakapaka and 0.13 s on IO yellowfin, and draws are independent after about 4 iterations. On WCPO bigeye (0.56 s) 126 iterations were not enough: the chain was still moving and accepted a third. SparseNUTS, which adapts its steps, settles there with two chains of 150 steps (R-hat 1.07, at least 100 effective draws).

**How much it changes with the draw** (SD between draws of the SDNR): index 0.06 on Opakapaka, 0.05 on IO yellowfin; compositions 0.01 and 0.002.

## B: where the time goes

An evaluation is an optimisation of the random effects, which already starts from the neighbouring point. Nearly all of its time is the Hessian of the random effects: on Opakapaka 0.06 s against 0.001 s for a gradient, on IO yellowfin 4.3 against 0.013. TMB calculates it in each step of the optimisation, three to four times per evaluation. With the Hessian of the neighbour, 6 gradients and one Hessian are enough: 0.076 s for 0.25 s on Opakapaka, at the same optimum (largest difference of an effect 2e-12). One Hessian per evaluation stays, so this alone does not make the large models possible.
