# For the project lead: what waits for you

Kept up to date while you are away (from 2027-01-01, 8:50 in Hawaii). Three lists: commands to run, Gemini reviews to start, decisions to go through together. The newest state wins; what is done goes out.

## 1. Commands

None now (the orchestrator merges opal-sandbox pull 43 when green: your word of 2027-01-02). 452, 453, 454 (and 455 to 458) follow when their checks are read.

## 2. Gemini reviews

* #311 part 1 and #312 residuals: received 2027-01-02. Running: #311 part 2 with the trend; MSY.

## 3. Decisions

Answered on 2027-01-01: fast residuals as the default with random effects; 95% bars in `plot_cpue()`, with the extra SD told apart; recruitment trend plot with both panels; `plot_mean_size()` and `get_mean_size_fit()`.

1. **Opakapaka example (#433), size of the index error:** SD 0.1, as the model assumes (recommended), or 0.2 and 0.15, as in the earlier data?
2. **The same:** do you still have the SS3 run without platoons for today's data (`opaka_truth$em_no_platoon` is empty)?

Answered on 2027-01-02: the one-page report has no size of the stock; the peak-memory check in two steps is adopted; selectivities within a period of MSY are averaged with the harvest rates as weights.
