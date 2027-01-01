# Decisions for #311

**Project lead, 2027-01-01: `plot_composition()` starts with the samples summed by fleet; the single samples are an option.** A line under the plot says that a misfit over time does not show there, and how to see it.

**Project lead, 2027-01-01: a plot over time of the mean length or weight, observed against expected,** one of them with quantile bars. They were open about which; they ask for the sense of it.
* *(proposed)* Observed: a point for the mean of each sample with a 95% interval. Expected: a line. The interval is that of the observed mean, because the data vary around the model's expectation: with the variance of length within the expected composition and the sample size as the likelihood sees it (`n` after cap and adjustment, and theta of the Dirichlet kinds), as in Francis (2011), method TA1.8.
* *(proposed)* An option shows the spread of the sizes too: quantiles (10, 50, 90%) of the observed composition and of the expected one, to see a misfit of the width that the mean hides.
* The numbers come from a table with a row per sample (fleet, when, observed and expected mean, SD of the mean, standardised residual, quantiles), which the mean size part of #312 then uses.
* Length from the middles of the sample's own bins; pooled end bins as in the likelihood; seasons and partitions in separate panels; samples of weight 0 are open points.

**Project lead, 2027-01-01: the tables are called `get_composition_fit()` and `get_index_fit()`.**

**Project lead, 2027-01-01: each index has its own y-axis in `plot_cpue()`;** the seasons of one index share one (#389). `scales =` changes it.

**Project lead, 2027-01-01: `plot_cpue()` shows 95% intervals, and tells the SD that was given from the estimated extra SD.** Build: a thick inner bar for the SD of the data, a thin outer one with the extra SD, only for an index that has one, named in the caption; both SDs are columns of `get_index_fit()` already.

**Project lead asks whether the plots and tables go into the new articles:** yes. `new-engine` takes `plot_composition()`, `plot_mean_size()`, `plot_cpue()` in place of the index by hand and the sentence on what is missing, in the pull request of whichever is merged second.

**Project lead, 2027-01-01: the plot of the mean size over time is right, and so are the names `plot_mean_size()` and `get_mean_size_fit()`.**
