# For the project lead: what waits for you

Kept up to date while you are away (from 2027-01-01, 8:50 in Hawaii). Three lists: commands to run, Gemini reviews to start, decisions to go through together. The newest state wins; what is done goes out.

## 1. Commands

None now. 452, 453, 454 (and 455 to 458) follow when their checks are read.

## 2. Gemini reviews

* #311 part 1 and #312 residuals: received 2027-01-02. Running: #311 part 2 with the trend; MSY.

## 3. Decisions

Answered on 2027-01-01: fast residuals as the default with random effects; 95% bars in `plot_cpue()`, with the extra SD told apart; recruitment trend plot with both panels; `plot_mean_size()` and `get_mean_size_fit()`.

1. **Case studies:** in three steps (trial on 0.2.9003 with blue shark; the others on 0.2.9005; final rerun on 0.3.0), as recommended, or only on 0.3.0?
2. **Opakapaka example (#433), index data:** today's with error drawn by a script (recommended), or the data set that opal had until May 2026? Why was that one replaced (commit 3aeb0e19, "update paka case study")?
3. **The same, size of the error:** SD 0.1, as the model assumes (recommended), or 0.2 and 0.15, as in the earlier data?
4. **The same:** do you still have the SS3 run without platoons for today's data (`opaka_truth$em_no_platoon` is empty)?

Answered on 2027-01-02: the one-page report has no size of the stock; the peak-memory check in two steps is adopted; selectivities within a period of MSY are averaged with the harvest rates as weights.
