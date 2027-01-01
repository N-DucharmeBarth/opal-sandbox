# Rulings on the review of part 1 (1f7fc37d, `review.md`), 2027-01-01

| Finding | Ruling |
| --- | --- |
| 1 weights of the summed samples | By the effective sample size, which is their weight in the fit: that is what the project lead was told. Correct design.md |
| 2 samples compared with equal proportions | Left out of the sum, and the plot says how many and why; in `plot_mean_size()` drawn, but without an expected value that looks like a prediction |
| 3 same bins in the likelihood | Summed |
| 4 weight 0 | `plot_cpue()` with open points and the caption, like `plot_mean_size()`; `plot_composition()` names the fleets that it leaves out |
| 5 bars | 95% in both plots, with a caption that says so, on both engines. With `lambda` other than 1 the SD is that of the data as `simulate()` draws them (ENGINE-SPEC R49, R54, R56); where that has no meaning, no bar and a sentence. One function for this table and for #312: agree it with that session (session_01DnfY2GkGazF6ojDRRQzUqS) |
| 6 mistakes that no test notices | A test for each of the nine |
| Nits | As you see fit |
