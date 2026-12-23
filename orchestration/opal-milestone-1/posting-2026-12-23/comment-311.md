From the audit of recorded follow-ups (2026-12-23), two points on plots of fitted models:

* **They assume one sex, one spawning pool and one area.** Blue shark (two sexes) needs panels or colours by partition, as `plot()` of `opal_data` already does by sex.
* **`plot_cpue()` uses one y-scale for all indices**, so a small index shows as a flat line. Free scales, or an argument.
