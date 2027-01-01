# For the project lead: what waits for you

Kept up to date while you are away (from 2027-01-01, 8:50 in Hawaii). Three lists: commands to run, Gemini reviews to start, decisions to go through together. The newest state wins; what is done goes out.

## 1. Commands

None now. Merges of 451, 442, 452, 453, 454 follow when their checks are read.

## 2. Gemini reviews to start

* #311, first part (fit to the data): `prs/311-tables-plots/gemini-review-prompt.md`, frozen at fd8fcae3.
* #312, residuals: `prs/312-osa/gemini-review-prompt.md`, frozen at 494a7946.
* Coming: #311 part 2 with the recruitment trend.

## 3. Decisions

Answered on 2027-01-01: fast residuals as the default with random effects; 95% bars in `plot_cpue()`, with the extra SD told apart; recruitment trend plot with both panels; `plot_mean_size()` and `get_mean_size_fit()`.

1. **MSY on the new engine (#312)**, decided: average over years that the user gives, default the last year. Left: do the years also apply to selectivity and biology that change over time (recommended), or only to the mix of fleets; and the scope: everything that the engine runs, with two sexes and seasons (recommended; blue shark needs it), or one sex as today.
