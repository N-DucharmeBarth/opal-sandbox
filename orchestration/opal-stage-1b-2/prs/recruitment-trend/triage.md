# Rulings on the review of 2eb7eb88 (`review.md`), 2027-01-01

| Finding | Ruling |
| --- | --- |
| 1 "without deviations it would stay at 1" is false | True (checked: Opakapaka with all deviations 0 falls to 0.88 by the bias adjustment; I had told the project lead the wrong thing). **Decided by the project lead:** the line of the same model with all deviations 0 beside B0, the area between it and the line with the deviations shaded: `trend3.png`. One more numeric pass, no refit. From MCMC draws b is 1, and a well-estimated recruitment varies around B0: say so in the help. Initial deviations: part of the line, said in the help |
| 2 no valid standard errors | Caption and help say that all deviations count |
| 3 correlated recruitment | The reviewer's numbers in the help: 10, 17, 28, 40% at autocorrelation 0, 0.2, 0.4, 0.6 |
| 4 strip text | Shorter, or two lines |
| 5 mistakes that no test notices | A test for each |

Part 2 (`../311-tables-plots/review-2.md`): right; tests for the three unnoticed mistakes.
