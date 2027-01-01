# For the project lead: what waits for you

Kept up to date while you are away (from 2027-01-01, 8:50 in Hawaii). Three lists: commands to run, Gemini reviews to start, decisions to go through together. The newest state wins; what is done goes out.

## 1. Commands

* Open the profile plots, the usability fixes and #361: `open-pr.sh` with plots, use, 361.

## 2. Gemini reviews to start

* #311, first part (fit to the data): `prs/311-tables-plots/gemini-review-prompt.md`, frozen at fd8fcae3.
* #312, residuals: `prs/312-osa/gemini-review-prompt.md`, frozen at 494a7946.
* Coming: #311 part 2 with the recruitment trend.

## 3. Decisions

Answered on 2027-01-01: fast residuals as the default with random effects; 95% bars in `plot_cpue()`, with the extra SD told apart; recruitment trend plot with both panels; `plot_mean_size()` and `get_mean_size_fit()`.

1. **Pre-release 0.2.9003:** wait for #311, #312 and the two articles, or go out without them?
2. **MSY on the new engine (#312), three choices:** (a) the mix of fleets: that of the last model year by default, weights still possible (recommended), or weights always given by the user, as today; (b) scope: everything that the engine runs, with two sexes and seasons (recommended; blue shark needs it), or one sex as today; (c) biology where it changes over time: last model year, `year =` chooses, as today (recommended).
3. **Recruitment trend plot:** a second reference line in the lower panel, the model with all deviations 0 (`prs/recruitment-trend/trend3.png`)?
