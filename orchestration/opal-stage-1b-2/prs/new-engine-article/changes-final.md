# The final version of both articles: what changed

Branch `tmp-new-engine-article-final`: `tmp-new-engine-article` bc581874 with 9be779aa (#311, #312, #398, MSY) and 622a6870 (#433). One conflict, in the print of an object and its help: the version of 9be779aa, which has all lines. To move the articles onto `dev`, take their files as `notes.md` describes, with `-final` in the name of the branch.

## First article

* **New, in place of the detours:** `opal_fit_summary()` (instead of three tables), `plot_cpue()`, `plot_composition()`, `plot_mean_size()`, `opal_osa()` with its table and quantile plot, `plot_recruitment_trend()`, `plot_prior_posterior()`. Each has one or two sentences "Look for". `opal_msy()` at the end, in one line and its print.
* **The bias adjustment** (#361 is merged): `opal_bias_adjust()` after the model is settled; B0 goes from 4,664 to 4,568 t. Profile, grid and status use that fit.
* **Growth was one year ahead** in my earlier version, the same fault as #433: ages from 0 in `biology()`, but the first age class of age 1. Now `opal_config(min_age = 0)`.
* **Data of #433:** SDs 0.2 and 0.15; the lines on indices without error are gone.
* **Words:** "penalised maximum likelihood fit" and "MCMC posterior" in text, heading, legend and table; "MLE" is gone.
* **Out:** the table of what does not work. Only projections are left; the page checks that they still stop.
* Links to the SS3 article in the data section and in "Where next".
* Length: 3,900 words with code and output (before: 3,500), 16,600 pixels (13,700), 10 figures (5). The added length is five figures with a sentence or two each.

## Second article

* One page now, 600 words (before: 870). The lengths drawn with the other engine are gone, since the new one has the plot. The section with the SS3 series is replaced by a link: its numbers changed with #433, and the SS3 article answers the question properly. The numbers of pull 425 are out too, because no number should be there that the page does not calculate; the link stays.
* B0 4,664 against 4,320 t, 8% as before; with the average selectivity of an age the new engine gives 4,320.
* Its model has all ages one year higher in place of `min_age = 0`, which the engine of 0.2.0 refuses. The B0 is the same.

## Checked

Both pages rendered with this opal installed (77 to 85 s and 25 s, four cores) and every figure looked at, at 1200 pixels; at 390 nothing overflows but some tables scroll. The script of the cache ran from start to end (8 minutes): smallest effective sample size 491, largest R-hat 1.008, no divergence. The HTML here has smaller figures and fewer colours than the site will have.

Not run: test suite and `R CMD check` on this merge; the other eight articles on the new data; a page built by pkgdown.

## Findings

1. **Attached draws are evaluated with the wrong bias adjustment, without a message.** `opal_attach_mcmc(x, list(samples = ...))`, where `x` comes from `opal_bias_adjust()`, takes the adjustment of the penalised fit. `opal_mcmc(x)` had sampled with the full one. Depletion at the end of 2023: 0.80 in place of 0.77 (median of 100 draws). An element `bias_adjustment` in the list is ignored, also silently. The error that refuses changed draws recommends this very list. *(proposed)* Take `bias_adjustment` from the list; without it use the full adjustment, as `opal_mcmc()` does, and say so. The article goes round it: it samples and attaches with the fit before the adjustment.
2. **The sampler is close to its limits** on this model: effective sample size 491 of 400 needed, R-hat 1.008 of 1.01. On another computer the script of the cache may need a longer warm-up.
3. `plot_cpue()` and `plot_mean_size()` give every panel the same years, so that a survey of seven years is a thin strip. Free x axes would help.
4. In the 1998 commercial sample 2 of 441 fish are 10 to 15 cm, where the model expects none: a residual of 6.7. The article uses it as the example of an outlier.

## After the review of cc5ae37b

All findings taken but two, as ruled: the profile by fleet and MSY stay, MSY with its dependence on steepness (187 t at 0.66, 230 t at 0.86, calculated by the page).

* **Yardsticks, all calculated by the page:** the range that chance gives the variances of the one page, the longest run in the index (7; at most 10 in 19 of 20 random series of 75), intervals that miss (6 of 75, 2 of 75), residuals above 3 (6 of 1,202 of the lengths, 2 expected; the review's 9 of 1,284 is another count: I did not trace it, mine is upper tail and lengths only).
* **Recruitment:** no trend found, which is no proof that there is none; the line misses changes in a part of the series. A sentence on the lower panel.
* **Fit and posterior:** B0 4,664 t (273) for the model that was sampled, 4,568 t (266) after the adjustment, posterior median 4,636 t (266). I left out the proposed "the adjustment exists to bring the first near the third": here the value before the adjustment is the nearer one.
* **theta at its bound:** the article's own text no longer speaks of one distribution for all. The printed warning is opal's and changes with the likelihood per fleet.
* "When the check fails" is folded; the comparison of fit and posterior is in "Stock status".
* Second article: how to fill `biology()` from the old lists, the map, and the first age; the two other rules that `opal_compare()` names.

Rendered in 82 s and 25 s. The draws did not change.
