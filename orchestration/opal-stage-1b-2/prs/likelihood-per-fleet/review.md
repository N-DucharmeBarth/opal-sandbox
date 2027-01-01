# A likelihood for each fleet: review

Head `tmp-likelihood-per-fleet` b9128926, compared with `usability-fixes` e12fc932. R 4.6.2, numbers from my own runs. Model of most checks: two fleets, both with length
**and** weight samples, default preset. **No blocking finding, 1 should fix, 5 nits.**

## Should fix

**1. Fleets that share a theta can now have different distributions, and nothing is said.** A theta is not the same quantity in the two: in the Dirichlet-multinomial the concentration is theta, in the
Dirichlet it is the sample size times theta. Until now set-up refused the mixture, so a shared theta always had one meaning. Input: default model,
`share = "s"` on both `length_comp_theta` rows, then `weights(cfg, "length_composition", target = "net", distribution = "dirichlet", add_to_comp = 1e-3)`. It sets up, fits, and passes
without a message:

| | net: theta, effective n | line: theta, effective n (200 fish) |
|---|---|---|
| both Dirichlet-multinomial, shared | 27.4, 25 | 27.4, 25 |
| net Dirichlet, each its own theta | 0.205, 42 | 30.3, 27 |
| **net Dirichlet, shared** | 0.399, 81 | **0.399, 1.4** |

The samples of 'line' practically leave the fit. `opal_setup()` should stop (`setup_share_conflict`) when rows of one theta that share a label belong to fleets in use with different distributions. A multinomial beside
them does no harm: its row is removed, and the other fleet keeps the theta (tried).

## Nits

2. A fleet that goes to the multinomial and back gets a new theta row: start 1, default prior, no `share`, estimated. An own start, prior or share of before is lost in silence. From the Dirichlet to the Dirichlet-multinomial and back they stay. One
   sentence in the help of `weights()`.
3. `cfg$likelihood$distribution[i] <- "multinomial"` by hand leaves the theta row. It is then estimated without data (18 parameters instead of 17, theta at its prior median 1), and no message comes, although the help offers this way
   of editing. So before this branch too, for all fleets at once; with one fleet it will be more common. `setup_dispersion_unused` could say it.
4. `init_from()` carries the theta of a Dirichlet fit (0.08) as the start of a Dirichlet-multinomial theta, and the other way round (13.3). Only a start, but the same mix of meanings as in 1; not new.
5. `opal_compare()` names the component, not the fleet, whose likelihood differs: "length composition and weight composition". For a mixed model the fleet is what the reader looks for.
6. The mixed test of weight compositions is missing, as the notes say. All of it held here (below), so it is only a test to add: the same table of options for `"weight_composition"`, and one fleet with another distribution for lengths than for weights.

## What held

* **Terms:** 12 random mixtures of the three distributions over two fleets and both types: each term `identical()` to that of the model with this distribution for all; gradient equal to differences. `n_cap`, `add_to_comp` and `tails` for the weights of one fleet change only that term.
* **Theta rows:** there and back, for one fleet and for all: the same rows and the same objective to 15 digits (the row moves to the end). Lengths and weights of a fleet do not touch each other.
* **`opal_compare()`:** unmixed against mixed, 'net' against 'line' multinomial, another constant for one fleet: no `delta`, in either order. Another cap for one fleet: `delta` with a note. Different only in a fleet with weight 0 or out of use: comparable, with a note on the prior of
  the additional theta, which is exactly the difference (1.612).
* **`init_from()`:** mixed to unmixed, unmixed to mixed, either to all multinomial. The calls run as printed, one for each component and distribution, and the values arrive.
* **Simulation** (400 draws): variance against the multinomial 1.01 and 0.98 (multinomial), 156 for 154 expected (Dirichlet-multinomial, theta 0.3), 3.24 for 3.28 (Dirichlet); sizes right; whole fish for the first two. Works with random recruitment.
* **Residuals:** of each fleet and type as in the model with its distribution for all. For one of the four only with the random numbers held fixed, because other samples use some of them.
* **Before:** a configuration, a set-up and a fit written by the base: same engine inputs, messages, identity and fit, to the last bit; `opal_read(rebuild = TRUE)` works.
* **0.2.0** refuses each of the four and names the new engine; `lambda` and `var_adjust` may differ; a fleet out of use does not count.

**Tests:** 8 files, four of them with the extended tests (`test-opal-setup.R`, `test-values-v7.R`, `test-engine-objective.R`, `test-engine-predict.R`): 4,169 checks, 0 failures. Not run: whole suite, the other extended files, `R CMD check`, articles; no mistakes on purpose
of my own; the example of the brief (Opakapaka from plain tables) was not repeated.
