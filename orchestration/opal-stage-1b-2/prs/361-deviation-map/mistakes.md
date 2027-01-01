# Mistakes on purpose

Each was made in a copy of the branch, which was installed; `checks/mistakes.txt` is the script with the exact changes.
All are noticed. Two were not at first: M8 (no test asked for a false message) and B13 (its test left out the part that
mattered when the tuning gave no answer). The new test for B13 found a real slip: a tuned object had its map in another
order than the object of its own configuration.

* M1 a shared deviation reads its own element: `deviation-map`,  4 of 19 tests fail
* M2 years counted from the first step, not by year: `deviation-map`,  5 of 19 tests fail
* M3 fixed deviations stay in the density: `deviation-map`,  2 of 19 tests fail
* M4 legacy counts a shared deviation once: `deviation-map`,  4 of 19 tests fail
* M5 simulated SD without the count: `deviation-map`,  1 of 19 tests fail
* M6 shared elements not filled after a draw: `deviation-map`,  1 of 19 tests fail
* M7 a step of a year is no name: `deviation-map`,  1 of 19 tests fail
* M9 different init accepted: `deviation-map`,  1 of 19 tests fail
* M10 lambda left out of the density: `deviation-map`,  1 of 19 tests fail
* M8 init_from: years not put on steps: `deviation-map`,  1 of 19 tests fail
* B1 b does not follow the weight: `bias-adjustment-v7`,  2 of 13 tests fail
* B2 b ignores the legacy count: `bias-adjustment-v7`,  2 of 13 tests fail
* B3 random initial ages follow the recruitment mode: `bias-adjustment-v7`,  1 of 13 tests fail
* B4 a deviation fixed at 0 keeps its b: `bias-adjustment-v7`,  2 of 13 tests fail
* B6 draws keep the b of the fit: `bias-adjustment-v7`,  1 of 13 tests fail
* B7 draws stored with the b of the fit: `bias-adjustment-v7`,  1 of 13 tests fail
* B8 a bound gives b = 0: `bias-adjustment-v7-fits`,  1 of 9 tests fail
* B9 formula from 1 whatever the variance: `bias-adjustment-v7`,  1 of 13 tests fail
* B9 formula from 1 whatever the variance: `bias-adjustment-v7-fits`,  2 of 9 tests fail
* B10 the adjusted rows are not written: `bias-adjustment-v7-fits`,  3 of 9 tests fail
* B11 tuning counts every copy: `bias-adjustment-v7-fits`,  1 of 9 tests fail
* B12 ss3 without the weight on b: `bias-adjustment-v7-fits`,  1 of 9 tests fail
* B14 init_from takes b of a deviation held at 0: `bias-adjustment-v7`,  1 of 13 tests fail
* B15 no Jacobian on the standard scale: `bias-adjustment-v7`,  1 of 13 tests fail
* B16 weight 0 sampled without a word: `bias-adjustment-v7`,  1 of 13 tests fail
* B17 the ramp set aside is not said: `bias-adjustment-v7`,  1 of 13 tests fail
* B5 a point of a profile uses its own map: `bias-adjustment-v7-fits`,  1 of 9 tests fail
* B13 tuned sigma_r stays estimated in the configuration: `bias-adjustment-v7-fits`,  1 of 10 tests fail
