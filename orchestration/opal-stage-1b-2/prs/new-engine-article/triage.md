# Rulings on the review of the article (`review.md`), 2027-01-01

| Point | Ruling |
| --- | --- |
| 1 too long | Yes: both sections on today's engine and figure 3 go to a short second article, "Moving a model of opal 0.2.0 to the new engine"; two sentences and a link stay. The project lead is told |
| 2 cut-off text | Yes: messages and code wrap, no code line over 80 characters |
| 3 tables | Yes, `head()` of the three |
| 4 detours | Yes: index figure with folded code and `opal_update(outputs = )`, lengths of the other engine out, the gap said plainly. When #311's first part is merged, its plots replace both |
| 5 Stock Synthesis | One honest paragraph in the second article: the data come from an SS3 simulation, this model is no copy of an SS3 model, the two series with their ratio, and no conclusion from one data set. "As in SS3" for the rule only with opal pull 425's comparison at SS3's own estimates |
| 6 caveat of `opal_compare()` | Yes, show `what = "objective"` |
| 7 "Where next" | Yes, with saving and reading |
| 8 | Yes, all; `runs()` must fail on any other error |
| Wordings | Take them unless a sentence becomes wrong |

## The project lead's reading, 2027-01-01

* **Both articles stay two; the second is fine.** *(decided)*
* **Both are finished only when #311 and #312 are done** *(decided)*, with their plots and residuals in them.
* First article: the sentence "Only now, with fits, profile and sampler checked, do we look at the stock" goes: awkward and not needed. The order of the sections says it.
* First article: better words to tell opal's penalised fit from the MCMC. *(proposed)*, for both articles and the legends:
  * **penalised MLE**: the one set of values with the best objective (likelihood, priors and penalties), with standard errors from a normal approximation; "opal_fit()" gives it;
  * **MCMC posterior**: many sets of values in proportion to their probability; "draws" for the sets, "posterior median" and "95% interval" for the summary; "opal_mcmc()" gives it;
  * both are estimates of the **same model**: said once, in two sentences, where MCMC begins;
  * not any more: "the fit" alone where both are around, "the sampler" for a result, "MCMC" as the name of an estimate. Heading "Does the sampler agree with the fit?" becomes "Do the penalised MLE and the posterior agree?". Legend and table: "Penalised MLE", "MCMC posterior".
  * With recruitment deviations as random effects it is a maximum likelihood fit (Laplace), not a penalised one: one sentence in "Where next".
* The same words in help pages and messages: with #306, one list of terms.
