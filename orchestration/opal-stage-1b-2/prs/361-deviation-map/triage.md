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

## Gemini's review of f7174240 (`gemini-review.md`), 2027-01-01 (UTC)

Run again by the orchestrator: B1, B3, and the setup of B4: as reported.

| Finding | Ruling |
| --- | --- |
| B1 `init_from()` puts quarters of a 0.2.0 fit on later years of a model per year | **Fix, blocking**: as for named fits; steps of a year with one value give it to the year, others are named and left |
| B2 `opal_tune_sigma_r()` leaves phases in the configuration that `opal_setup()` refuses | Fix |
| B3 `simulate()` with a weight and a normal prior on random deviations | Fix, with one normal draw of the joint density for any weight. Also, from the review of the import (`../301-last-part/gemini-review.md`, 1): another random effect whose only density is a normal or lognormal prior is drawn from it; priors of fixed elements do not count; the error, where it stays, gives the true reason |
| B4 `sigma_r` estimated, with a prior on random or sampled deviations: b is that of the starting value | Refuse on the new engine, both presets, in `opal_setup()` and `opal_mcmc()`: two scales for one density, seldom meant. The error names both ways out (fix `sigma_r`, or take the prior off) |
| S1 deviations between annual, half-yearly and quarterly models | Fix |
| S2, S3, N1 to N3 | Fix |
| Question 1: b through the weights of M from stage 7 on | OPEN-ITEMS, stage 7 |
| Question 2: a prior mean other than 0 | Stays silent; the help of `priors()` says what it does |
