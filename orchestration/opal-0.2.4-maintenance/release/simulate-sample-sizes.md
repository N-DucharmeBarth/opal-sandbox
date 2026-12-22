# simulate() cuts off the fraction of a multinomial sample size

`opal_rtmb(x)$simulate()` draws multinomial compositions through `RTMB::dmultinom()`, which passes the sum of the observed counts to `rmultinom()`. R's `rmultinom()` cuts the size to a whole number, so a sample of 34.99997 gives 34 fish. The likelihood of the fit uses the size as it is. The Dirichlet and the Dirichlet-multinomial are not concerned (the second is fitted to whole counts).

| Bundled data | Samples | Total size | Total simulated, cut (now) | If rounded | Samples simulated empty, now / if rounded |
| --- | --- | --- | --- | --- | --- |
| `opaka_quickstart` fit, lengths | 82 | 11,396.7 | -0.4% | 0.0% | 0 / 0 |
| `io_yft_data`, lengths | 1,114 | 8,964.4 | -5.1% | -0.4% | 0 / 0 |
| `opal_baseline`, lengths | 568 | 367.5 | -43.7% | -11.0% | 444 / 375 |
| `opal_baseline`, weights | 1,194 | 881.8 | -43.9% | -6.6% | 885 / 676 |

So simulated compositions carry less information than the model gives the real ones: little for Opakapaka, 5% for io_yft, and almost half for `opal_baseline`, whose median effective sample size is 0.2 to 0.4. Self-tests that refit simulated data overstate the uncertainty there.

Choices:
1. **0.2.4: say it in the help** (`?opal_build`, "Simulation"), with the sizes. No behaviour change. Recommended for the maintenance release.
2. Round to the nearest whole number, as the new engine will (#300, #363). Repairs Opakapaka and io_yft; `opal_baseline` still loses 7 to 11%.
3. Round up or down at random with the fraction as probability: the total is right on average for every model. Changes the random draws of a seed for sizes that are not whole.

For #300 / #363: plain rounding is not enough for models with effective sample sizes below 1; rule 3 is worth considering there.
