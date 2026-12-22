# comment on #358

Decided 2026-12-22: the default of an absent `init_bias_adj_a` stays 0 in 0.2.x.

* The correct value depends on how the deviations are estimated: 1 for random effects and MCMC, and `1 - SE^2 / sigma_R^2` for penalised fits. Data say little about the initial ages, so for a penalised fit it should be close to 0.
* The issue says that no stored fit would change. That is wrong: the bundled `io_yft_age_sf_fit` has fixed initial deviations and no vector, and a default of 1 lowers its initial numbers by 16%.

This issue now covers only the message: opal says when initial deviations are estimated and `init_bias_adj_a` is absent. The warning of #359 also covers random-effect and MCMC fits without the vector. The rule by estimation mode comes with contract v7 (#361).
