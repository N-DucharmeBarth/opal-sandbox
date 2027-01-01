# Random effects: average over catchability too when it is uncentred

For the new engine, after #302 and before the uncentred form becomes the default (#306).

#302 gives catchability q two forms: `"centred"` (relative to the mean of the index's predictions, as today) and `"uncentred"` (the index over the vulnerable stock). In a penalised fit both give the same estimates. With random effects (Laplace approximation) they do not, because the mean of the predictions depends on the deviations that are integrated out. Uncentred q is held at one value during the integral although it is uncertain and tied to stock size; that favours large stocks, as maximum likelihood does against REML.

Simulations of small models with a known truth, error of log B0 (RMSE):

| Design | Centred | Uncentred | q integrated too |
| --- | --- | --- | --- |
| Index of 25 years | 0.304 | 0.313 | 0.304 |
| Two indices | 0.333 | 0.347 | 0.333 |
| Index of the last 15 years, first study | 0.327 | 0.461 | 0.327 |
| Index of the last 15 years, second study | 0.311 | 0.665 | 0.310 |

A few data sets make much of the two large numbers; the median error is larger too (0.070, 0.104, 0.070 in the first study). On Opakapaka B0 differs by 0.05%. Joint MCMC with a flat prior on log q is the same in both forms.

**Decided by the project lead, 2026-12-31:** with random effects, opal averages over uncentred q by default, with a setting to switch it off. Both forms stay available.

**Proposed**

* A setting that holds for both forms. Default: on for `"uncentred"`, off for `"centred"`, whose results then stay as they are. It acts only when other random effects are estimated. Penalised fits never use it.
* The estimates, tables, profiles, `init_from()` and saved fits show q with its standard error as before, and say that it was integrated.
* To settle: bounds on q have no effect when it is integrated (say so, or refuse bounds that the user set); a fixed or shared q; seasons and blocks; a profile over q; phases; `opal_compare()` between fits with and without it, whose objectives are not comparable; `simulate()` with a prior on q (#361).
* MCMC: `laplace = TRUE` follows the setting, joint sampling is not affected.

**Done when**

* B0 and its standard error are the same in both forms, integrated and without a prior on q, in a small model and on Opakapaka.
* The simulations above are repeated with opal itself, also with an estimated `sigma_r`.
* Existing fits with the centred form do not change, to the last bit.
* The help explains in plain words what the setting does and when it matters, with an example.
