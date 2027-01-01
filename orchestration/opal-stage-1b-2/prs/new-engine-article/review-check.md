# Check of the revised articles against the review and its rulings

2027-01-01. Source: fork branch `tmp-new-engine-article` at 2db85da5
(`vignettes/new-engine.qmd`, `vignettes/moving-to-new-engine.qmd`, the note in the other
articles). Pages: `new-engine.html` and `moving-to-new-engine.html` at f9c1e7a of
`claude/opal-new-engine-article`. Rulings: `triage.md`. I read both sources, ran every
chunk of both (60 s and 16 s, no error; the R code of the branch is unchanged, so the
library of part (b) served), and measured both pages at 1280 and 1000 pixels.

## Rulings: all carried out

| Ruling | Found |
| --- | --- |
| 1 second article | Done. Both sections and figure 3 are in "Moving a model of opal 0.2.0 to the new engine" (830 words, four screens), which reads well on its own and ends with "How to move". The timing of gradients is gone, rightly |
| 2 cut-off text | Done. No block is wider than its column at either width; the messages of `opal_config()` and the warning of the first fit can now be read whole. Four shown code lines are still 84 to 87 characters (`new-engine.qmd` lines 289, 316, 424, 535); they wrap and lose nothing |
| 3 tables | Done; the rows with fish are the right choice |
| 4 detours | Done. The index figure has folded code and asks for its outputs after the fit; no `outputs` chunk in the model section; figure 3 is out and the gap is said in the warning box and in "Is it a good fit?" |
| 5 Stock Synthesis | Done, and better than I asked: the figure of the four series, the ratios, and the plain sentence that the engine of 0.2.0 is nearer here and why that decides nothing. "Like SS3" is gone from the rule; the comparison of opal pull 425 is given with its numbers, which agree with `prs/417-length-within-age/pr-draft.md` |
| 6 caveat of `opal_compare()` | Done: the terms are shown, and the text gives lengths 49, indices 8, priors under 1, each guarded by `stopifnot()` |
| 7 "Where next" | Done. Both calls run as written: `opal_multistart(fit, opal_jitter(fit, 10))` and `opal_save()` / `opal_read()` of the sampled object |
| 8 small points | Done: the pointer, the names (`cfg_dome`, `fit_dome`, `fit <- fit_dome`), the end of 2023, `runs()` says "error", B0 by label, biomass before depletion, one form of the chain |
| Wordings | Taken. The four that were left are right to leave: see below |

The numbers in both texts agree with my run (B0 4,559 against 4,218, 8%; ratios 1.06 and
1.15 for the new engine, 0.98 and 1.06 for the old; standard error 4 to 6%).

On the wording that was not taken: the worker is right and my sentence was wrong. The
model has an adjustment of 1, the full one, and that is what MCMC needs. The other three
(no "stays valid" in the note, no "fifteen minutes", rows with fish) are also right.

## What is left

1. **The first article is hardly shorter.** 3,860 words against 4,210, and 15,000 pixels
   against 16,000: 8% and 6%, where I had expected a third. The move took out about 15%;
   the first rows of the tables, the wrapped messages and "Where next" put most of it
   back, all of them worth their place. "The model" is now 3,500 pixels, four screens
   before the first fit. Three folds would take about 1,500 pixels more without losing a
   word of text:
   * the chunk that fills the three tables (the text already says that it "only takes the
     bundled values apart"), keeping the rows of `head()`;
   * the code of the status figure (440 pixels) and of the status table (350);
   * either the five messages of `opal_config()` (550) or `summary(cfg)` (670) folded as
     output; I would keep the summary open.
   This is a matter of taste, not a fault.
2. **A reader who skips the folded chunk cannot go on.** The folded code of the index
   figure is where `fit` gets its outputs (`opal_update()`); the status figure then calls
   `opal_derived(fit, "outputs")`. Someone who copies the visible chunks only gets the
   error of part (a), finding 4, there. It goes away with the usability fixes (the
   comment at line 556 has it); until then one half sentence in the summary of the fold
   would do: "... (also needed for the figures further down)".
3. **"How to move", step 2, can be one line.** "Save your own data as the tables of
   `opal_data()`" is the hardest step, and the import has done it: `imported$data` is an
   `opal_data` object (checked). Suggested: "2. Build the model again with
   `opal_config(imported$data, ...)`: the import has put your data into the tables of
   `opal_data()`. Give the biology with `biology()`, as in ...".
4. **One sentence in the second article says little**: "The reason for the new rule is
   what a selectivity by length means." Suggested: "The new rule is what a selectivity by
   length says: within an age the longer fish are caught more."
5. Optional, at "Does the sampler agree": "The sampler uses the model as it is, which is
   right for MCMC" is correct but leaves the why. Perhaps: "The sampler needs no such
   step: it averages over the recruitment deviations, for which the model as it is has
   the right adjustment."
6. Still open from part (b): that `adapt_delta = 0.95` as an argument of `opal_mcmc()` has
   an effect, and not only runs.

Nothing here stands in the way of the pre-release.
