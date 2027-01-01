# Rulings on the review of #361 with #373, 2026-12-31

## Part 1 (7cc164fc): nothing blocking; map, density and `simulate()` are right

| Finding | Ruling |
| --- | --- |
| 1 `opal_compare()` counts rows, not what the density counts | Fix on `deviation_terms`: a note when deviations are fixed in one fit only; none for one deviation per year against steps shared by year |
| 2 part 1 alone advises b = 1/m under the default preset | Both parts become **one** pull request (`tmp-361-bias-adjustment`), so that no state of `dev` gives the wrong advice; the user has many pull requests waiting |
| 3 merge with the names | Whoever is second; the names go first (frozen for Gemini). `.opal_rows_named()` and `.opal_profile_estimate()` look in `also`; tests of a year and of its steps by name in the three functions |
| Nits, two mistakes no test notices | Yes |

## Part 2 (e12cd39d): nothing blocking; the rule for b, the formula, MCMC and `init_from()` are right

| Finding | Ruling |
| --- | --- |
| 1 weight above 0 and a normal prior on random or sampled deviations: b stays 1 | Fix with the general form, `b = 1 / (lambda * count + (sigma_r / s)^2)`: the variance of the whole density, for every weight, 0 included. Under the default preset `setup_prior_random` (import branch) refuses the case with a weight above 0; the legacy preset has it |
| 2 `init_from()` takes b from a random fit into a penalised configuration | Fix: b only from a fit that penalised the deviations, into a configuration that does; else the configuration keeps its own, said once |
| 3 weight 0 with a prior and `sigma_r` estimated | An error: nothing informs `sigma_r` then |
| 4 `opal_compare()` | With part 1, finding 1 |
| Question: does "keep" spare a ramp that the user typed in? | Yes *(proposed)*: rows of the bias adjustment with origin "user" are kept under `fixed = "keep"`, with a message; `"replace"` takes the fit's |
| Draft: +4.4% on Opakapaka holds with random initial deviations too; recruitment alone +2.6% | Say both |
| Nits, four cuts, mistakes no test notices | Yes |

## Second look at ceb56a25 (2027-01-01, UTC)

`init_from(fixed = "keep")` and a bias adjustment: decided per block, whatever the origin: that of `cfg` is kept when any of its values is other than 0 and 1, else the fit's is taken *(proposed)*. Tests for the three mistakes that none noticed. The count of 67,805 checks could not be reproduced (55,161): worker finds out why.
