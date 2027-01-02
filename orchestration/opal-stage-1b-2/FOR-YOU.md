# For the project lead: what waits for you

Kept up to date while you are away (from 2027-01-01, 8:50 in Hawaii). Three lists: commands to run, Gemini reviews to start, decisions to go through together. The newest state wins; what is done goes out.

## 1. Commands

* Open three small ones: `open-pr.sh` with small, 390 and weights (f9904161, 20e31f0e, 25e26dbf).
* Your yes or no: the peak-memory check in two steps (`benchmark-heap-step` bb31cce5, key `heap`). False alarms under 0.1 instead of 11%; a rise of 35 MB caught in 93 instead of 78%, 25 MB in 57 instead of 59%, 15 MB in 7 instead of 36%. Recommended.
* Merge 442: all checks passed (read 2027-01-01, 13:58 Hawaii); command given. Closes #360 and #435. Then 452, 453, 454, one after the other.

## 2. Gemini reviews to start

* #311 part 1 and #312: started by you on 2027-01-01.
* #311 part 2 with the recruitment trend: `prs/recruitment-trend/gemini-review-prompt.md`, frozen at 9c628ef0.
* #312, MSY: `prs/312-msy/gemini-review-prompt.md`, frozen at 9df11db6.

## 3. Decisions

Answered on 2027-01-01: fast residuals as the default with random effects; 95% bars in `plot_cpue()`, with the extra SD told apart; recruitment trend plot with both panels; `plot_mean_size()` and `get_mean_size_fit()`.

1. **The one-page report of a fit (#398):** its name `opal_fit_summary()`, and whether the size of the stock stands on it (last) or not.

MSY is decided: periods given by the user for everything, two sexes and seasons right away.
