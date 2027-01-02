# Triage of the Gemini review of fd8fcae3 (`gemini-review.md`), 2027-01-02

B1 to B3, S1, S2, S6 and S7 read in the code by the orchestrator: as reported. All fixes go on `tmp-311-data-fit-fixes`; each with a test that fails before.

| Point | Ruling |
| --- | --- |
| B1 removed fleet with weight 0 shown on 0.2.0's engine | Fix as proposed |
| B2 sample without catch and weight 0: equal proportions drawn as a prediction, 0.2.0's engine | Fix: such samples are found whatever the weight |
| B3 y-axis from bars that are not drawn, several models | Fix: only drawn bars count |
| S1 `scale = "auto"` by step, help says year | Group by fleet and year, as the help and 0.2.0 |
| S2 two schemes of one bin with one midpoint | Tell them apart by the bins' own edges |
| S3 two observations in one step of a year | Time within the step counts, in both plots |
| S4 bar over open points | Points above the bars, white inside for weight 0; the key too. Look at the picture |
| S5 "NA" on the strip of samples of both sexes | "sexes combined" |
| S6 wrong example in the help | `get_mean_size_fit()` instead, and the links |
| S7 `cpue$se` reads `season` | `[["se"]]`; look for other `$` on user tables in the files of this change |
| N1 to N4 | All |
| Design 1, SD of a proportion above 1 | Keep the number, one sentence in the help: with an effective size below one fish it is the weight in the likelihood, not a spread that proportions can have |
| Design 2, samples without catch with `by = "sample"` | Yes: the caption says so, as in the sum |
| Design 3, lambda by record in the sum | Not followed: a weight is one per fleet and type in every configuration, so it cancels; a comment in the code says so |
