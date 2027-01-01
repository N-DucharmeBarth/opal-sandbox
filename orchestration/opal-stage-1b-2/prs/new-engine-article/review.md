# The article on the new engine: part (b) of the review

2027-01-01. Article: `vignettes/new-engine.qmd` at 3e70977a (fork branch
`tmp-new-engine-article`), and its rendered page `new-engine.html` on
`claude/opal-1b-orchestrator-2`. The R code of that branch is the same as the one I used
for part (a). I read the source once from top to bottom as the user of the brief, then ran
every chunk (`knitr::purl()`, then `source()` with messages on, against the branch
installed with its cache), then measured the rendered page in a browser at widths of 1280
and 1000 pixels. Nothing was changed in opal.

## In short

The article is honest, in the right order, and every chunk runs (93 s for all of them
here, no error). The numbers in the text agree with what the chunks give. Statistical
performance comes before stock status, and the limits are said plainly, at the top and at
the end. It does make me want to try opal.

It is too long for a first reading: 4,200 words, 32 code blocks and 6 figures, about 18
screens. Three things cost the reader most:

1. **The section on the two engines is for another reader.** "The same results as today's
   engine" and "New defaults give new results" answer the question of someone who has a
   model in opal 0.2.0. They sit in the middle of the first assessment, between the
   estimates and the profile, and bring a second model with other names (`fleet_3`).
2. **The messages that the text tells the reader to read cannot be read on the page.** They
   are single lines up to 5,000 pixels wider than the column.
3. **Three detours show code that will be wrong or needless within a month**, in the part
   where a new user decides whether opal is simple.

## First reading: where I lost the thread

In order. The question is what I would have asked.

| Where | What stopped me | Question |
| --- | --- | --- |
| "Data as plain tables", the chunk | The title promises plain tables; the code is `opaka_data$catch_obs_ysf[, 1, 1:2]`, `c("cpue", "survey")[index]`, `fleet[fishery]`. No table is shown | What do the three tables look like? Which columns must mine have? |
| "These data come from a simulation project ... an SS3 model *expects*" | A first assessment on data without observation error | Why this stock? (A half sentence: it is small and bundled.) |
| `biology()` | `A1 = 0, A2 = 43`, a comment "cm at ages 0 and 43" | Where do the values come from? Are they those of the SS3 model? |
| "One addition helps later" | `cfg$outputs[c(1, 1), ]`, then three columns overwritten | Why row 1 twice? What is `origin`? What is vulnerable biomass? Why must I ask for it before the fit? |
| First fit | The text says "Read such messages before any result", and the message on the page runs out of the right edge | What does it say after "at its upper bound (8103"? |
| "The function that the message names does not work on the new engine yet" | A message that advises what cannot be done | Then what do I do about the bias adjustment? (The answer comes ten screens later.) |
| "Three changes" | Three changes and two fits in one chunk; `vary(..., by = by_mirror())` without a word; the configuration is called `dome` and the fit of it `fit` | Which object is the model from here on? |
| "so we keep it" | Judged on `delta` alone | Is an objective with other priors comparable? (opal itself says not quite: see "Evidence".) |
| Index fit, the chunk | Four ideas in eight lines: rows of `outputs`, a merge, catchability "relative to the mean", `ave()` | Is every figure of a fit this much work? |
| "The next section shows a composition plot by a detour" | The next section is "Estimates"; the plot is two sections on | Where is it? |
| The names table | Column `place` | What is a place? |
| "The same results as today's engine" | A new model, a timing of gradients, `opal_rtmb(x, fresh = TRUE)` | Why am I reading this now? I have no old model |
| Figure 3 | The lengths of `fleet_3` in the quickstart model | Is this the fit of *my* model? (No.) |
| "New defaults give new results" | B0 8% higher on the new engine | Which one is right? Is that shown? |
| Profile | `newton_steps = 3`, elsewhere 5 | Why 3? |
| `opal_grid(fit, scenarios)` | The fit is given, and the scenarios are made from `dome` | What is the fit for? |
| "MCMC needs the adjustment of 1 that the model has" | The bias adjustment was never explained | What is adjusted, and why is 1 right here and wrong for the fit? |
| Status table | "Depletion at the start of 2023" | The catch runs to the end of 2023 and the outputs have the start of 2024 (0.72, SE 0.039). Why the year before? |
| The end | A list of what does not work, and an invitation to report | What do I read or do next? How do I save this? |

## Running the chunks

* All run. The texts' inline numbers agree with the run: index residual SDs 0.018 and
  0.046; dome against logistic 62.9 with 2 more parameters; B0 4,559 t (SE 222), posterior
  median 4,532 (SD 228); B0 8% above the engine of 0.2.0; profile at 6,500 t lengths 16,
  indices 7; at 3,500 t recruitment 7; grid within 0.4; depletion 0.72 (0.64 to 0.79).
* **A caveat that the page hides.** `opal_compare(logistic = , dome = )` gives the message
  "A difference in the objective is not only a difference in fit for 'dome' (prior) ...".
  The chunk has `message: false`. The conclusion holds: of the 62.9, lengths are 49.2, the
  indices 8.4, recruitment 6.1, and the priors differ by 0.7 the other way
  (`what = "objective"`). The article should show that table, which is the evidence, and not
  only `delta`.
* **A warning of the optimiser that the page hides**: "NA/NaN function evaluation" in the
  fits of the imported model. Harmless here; one more reason to move that section.
* `adapt_delta = 0.95` as an argument of `opal_mcmc()` runs. I did not verify that it has
  an effect; SparseNUTS documents it under `control = list(adapt_delta = )`, which runs too.
  Worth one look by the worker of the MCMC check.
* The table at the end: `runs()` counts every error that is not a refusal as "runs"
  (`error = function(e) "runs"`). Today all rows say "stops", so the table is right. A
  function that fails for another reason would be listed as working; write "error" there.
* `opal_estimates(x)$estimate[1]` for B0 (twice) depends on the order of rows; the article
  has the better form two chunks earlier, `subset(estimates, label == "B0")`.

## Length, order and flow

The order of the main line is right and each step raises the next question: data, model,
fit, is it a good fit, what determines B0, what if steepness is other, does the sampler
agree, and only then the stock. Keep that.

What can go to another place:

| Part | Share of the page | Where |
| --- | --- | --- |
| "The same results as today's engine" with the timing and figure 3 | about a tenth | A short article of its own, "Moving a model of opal 0.2.0 to the new engine", or the developer article. In this one: two sentences and the link in the last section |
| "New defaults give new results" | about a twentieth | The same article. It is the most important thing there and is lost here |
| The names table of `opal_parameter_names()` | small | One sentence: "`opal_parameter_names(fit)` has the names inside the engine that some messages use." |
| The five messages of `opal_config()` | 5 very long lines | Keep, but wrapped (see below), or show `summary(cfg)` only and say that the messages list each default |

With these moved, and the detours folded (next section), the page is about 3,000 words
and the first screen of code a reader meets after the data is the fit.

Where a sentence is missing:

* After the data chunk: `head(catch, 3)`, `head(indices, 3)`, `head(lengths, 3)`. These six
  lines of output are what a reader with a stock of their own needs most from the article.
* Before "Three changes": "From here on `dome` is the configuration of the model we keep
  and `fit` its fit." Or name them `cfg_dome` and `fit_dome`.
* At the end, a section "Where next" of five lines: save and read (`opal_save()`,
  `opal_read()`), several starts (`opal_multistart()` with `opal_jitter()`), the tables and
  verbs ([Indian Ocean yellowfin](io-yft-new-interface.html)), recruitment deviations as
  random effects (one sentence and the call, once `parameter_values(random = )` is there),
  and the help of `opal_setup()` for the state of the engine. Saving is missing altogether,
  and a first assessment that is not saved is lost when R closes.

## The detours

| Detour | Helpful or off-putting | Suggestion |
| --- | --- | --- |
| Expected index by hand | The figure is the only view of a fit in the article and must stay. The code is off-putting, and it is built on the two things that the last section says will change (catchability relative to the mean, #302) or arrive (`plot_cpue()`, #311) | Keep the figure; fold its code (`#| code-fold: true`, `#| code-summary: "How this figure is made until plot_cpue() works on the new engine"`) |
| Rows copied into `outputs` before the fit | Off-putting, and early: it is the third code block of the model. It also hides that `opal_derived(fit, "outputs")` needs a step of its own (part (a), finding 4) | Ask for them after the fit, inside the folded chunk: `fit <- opal_update(fit, outputs = rbind(out, seen))`. I ran it: no refit, the same objective and the same values, 4 s with the fit. "One addition helps later" then goes from the model section |
| Lengths from the other engine | Off-putting, and it misleads: it is the fit of another model (the quickstart's, with deviations of the initial ages, under the legacy rules), so it says nothing about the model of this article, and a reader cannot do the same for a model under the default rules | Take it out of this article. Say the gap in one sentence, as the text already does well ("the largest gap of the new engine today"), with #311. It belongs in the article on moving a 0.2.0 model, where "the two fits are the same" is the point |

After the usability fixes the fourth detour goes too: `newton_steps = 5` is in six calls
and `3` in one, with two explaining sentences. When `opal_fit()` takes the last step by
itself, remove the argument everywhere and keep one sentence where the print of the fit
shows "Newton steps: ..., taken by opal".

## Code and output cut off at the right edge

Measured in the rendered page: the code column is 797 pixels at a window of 1280, which is
88 characters, and 611 pixels at 1000, which is 67.

* **Output.** Five blocks are far wider than the column: the messages of `opal_config()`
  (5,027 pixels too wide), the warning of the first fit (1,728), `summary(cfg)` (551), and
  the "Forms:" line of every printed object (524, three times). The first two are the
  texts that the article asks the reader to read. Fix: `code-overflow: wrap` under
  `format: html` for the page, or a knitr hook that wraps messages and warnings at 88
  (`strwrap()`); and for `summary(cfg)` and the object's print, `options(width = 85)`
  does not help because the lines are built by opal, so wrapping by the page is the way.
* **Code.** Eight lines are wider than 88 characters at 1280 and many more at 1000 (the
  comment after `growth = c(...)` by 69 pixels, two `col.names = ` lines by 69 and 43, the
  two fits of "Three changes" by 34, the comment on `draws` by 34, the `merge()` by 25).
  Fix: no code line over 80 characters; comments on a line of their own.

## Statements about Stock Synthesis: shown or only said?

| Statement | Shown? |
| --- | --- |
| "for readers who know Stock Synthesis (SS3) or MULTIFAN-CL" | Audience. MULTIFAN-CL does not come back; either drop it or say one thing for its users |
| The indices "are the values that an SS3 model *expects*, without observation error" | Said. Half shown later by the residual SDs of 0.018 and 0.046. `opaka_truth$em$cpue` has `Obs` equal to `Exp`: one line would show it, or a link to `?opaka_data` |
| "As in SS3, fix the parameter or change its bounds" (opal's warning) | Said, by opal; cannot be read on the page |
| "The new engine, like SS3, keeps this in the lengths and the weight of the catch" | Said. What is shown is opal against opal: 4,559 t, and 4,217 with the old rule against 4,218 on the old engine, which proves that this rule is the difference. That SS3 does the same is not shown |
| Fish beyond the length bins "counted in the last and first bin, as in SS3" | Said; a statement about a default to come, which is fair without a number |

None of the five is shown with a value of Stock Synthesis. For a reader who knows SS3,
and on data that an SS3 model made, that is the comparison they will look for. The
package has it: `opaka_truth` holds the spawning biomass of the SS3 operating and
estimation models. At the start of 1949 they are 4,198 and 3,610; the article's model has
4,559 on the new engine and 4,218 on the old one. Depletion in 2023 is 0.78 in the SS3
estimation model and 0.72 in the article. I do not know that the quantities are defined
alike (the article's biology is rounded and its selectivity its own), so I draw no
conclusion. But a reader who finds these numbers after reading "like SS3" will ask which
engine is nearer to SS3, and the article should answer before they do. Two ways:

* say in the data section that this model is not a copy of the SS3 model, so its biomass
  is not comparable with `opaka_truth`, and that comparisons with SS3 are in the
  [cross-model article](io-yft-ss3-comparison.html); and write "as SS3 does" only where a
  link supports it; or
* show one: the same length-selective fleet in SS3 and on both engines. That is a piece of
  work for the article on moving models, not for this one.

## Evidence and limits

* **Well done:** the stop in the hidden chunks when a sentence would no longer be true
  (`stopifnot()` before "the same", before the profile's text, before the MCMC draws). The
  warning box at the top. "This is the largest gap of the new engine today." The status
  section opening with "Only now".
* "so we keep it": show the terms (above).
* "It can matter much more where recruitment is poorly known": said only. Give the link to
  the help of `opal_bias_adjust()`, or cut the sentence.
* "real samples nearly always have some [extra scatter], because fish caught together are
  alike": fine as common knowledge; no change.
* "so B0 is not a result of its prior": supported by the figure, but the reader has to read
  an axis. Give the number, as for the other components: "the priors change by less than
  0.2".
* The status table: say why 2023 and not the start of 2024, or use the last value.

## Words, paragraphs, figures

Suggested wording, before and after.

1. *Opening.* Before: "An engine is the code that calculates the population model and its
   fit to the data. opal is getting a new one, which steps through the events of each year
   (spawning, catch, natural mortality, ageing) in their order, and on which seasons, sexes
   and areas will be built." After: "opal is getting a new engine: new code for the
   population model and its fit to the data. It is the base on which seasons, sexes and
   areas will be built. This article fits one stock on it, from three tables of data to a
   checked posterior, in about fifteen minutes of reading. You switch the new engine on in
   one place, `opal_setup(cfg, engine = "event_walk")`."
2. *Data.* Before: "With your own stock you would read these tables from files." After:
   "With your own stock you would read these tables from files; the first rows of each are
   shown below. The code that fills them here only takes the bundled values apart."
3. *First fit.* Before: "Read such messages before any result. The one on
   `length_comp_theta` says that a parameter stopped at the end of its allowed range. This
   parameter says how much more the length samples scatter than random samples of fish
   would. At its upper bound there is no extra scatter." After: "Read such messages before
   any result. The warning says that `length_comp_theta` of the commercial fishery stopped
   at its upper bound. This parameter measures how much more the length samples scatter
   than random samples of fish would, and at its upper bound the answer is: not at all."
4. *Bias adjustment.* Before: "The message on the bias adjustment is about recruitment.
   Below we compare the fit with MCMC, which does not have this problem. The function that
   the message names does not work on the new engine yet." After: "The other message is
   about recruitment. A fit that estimates a deviation for every year tends to put B0 too
   high unless the deviations are adjusted for it, and on the new engine the function that
   does so is not there yet (#361). MCMC does not need it, so below we check the fit's B0
   against the sampler's." Then, at the comparison, in place of "MCMC needs the adjustment
   of 1 that the model has": "For MCMC the model as it is, without such an adjustment, is
   the right one."
5. *The pointer.* Before: "The next section shows a composition plot by a detour." After
   (with figure 3 moved): cut. The paragraph then reads: "For a real stock you need plots
   of the fits to the lengths and of their residuals before you trust a model. The new
   engine does not give them yet (#311): this is its largest gap today."
6. *Profile.* Before: "`newton_steps` again brings each fit close enough to its minimum to
   pass the checks." After the fixes: cut.
7. *Grid.* Before: "A scenario is a changed copy of the configuration:" After: "A scenario
   is a changed copy of the configuration. `opal_grid()` fits each one; the fit it is given
   only passes on its settings."
8. *Names.* `dome` is a configuration and `fit` its fit, while `cfg` and `fit_logistic` are
   the other pair. Use `cfg_logistic`, `cfg_dome`, `fit_logistic`, `fit_dome`, and `fit`
   only after "so we keep it": `fit <- fit_dome`.
9. One form for the chain of calls. The first fit uses the pipe, the later ones
   `opal_fit(opal_obj(opal_setup(...)))`. Use the pipe throughout; it reads in the order
   in which the text explains the three functions, and it makes the lines short enough.

Figures: all can be read without the text, with three small points.

* Figure 2: add to the caption "The indices are simulated without observation error."
* Figure 6: the panels come in the order of the alphabet, depletion first. Put spawning
  biomass first (a factor for `panel`), as the text and the caption do. The red and blue
  lines lie on each other, which is the message; say so in the caption: "The two agree."
* Figure 3, if it stays anywhere: the strips say `fleet_3` twice in each panel.

## Does it make me want to try, and do I know what to do next?

Yes to the first. A model from three tables, a fit in seconds, a profile by fleet in one
call and a sampler check that says what to do are a strong case, and the page makes it.
The table of what to try when the MCMC check fails is the best part of the page; keep it
whole.

Not yet to the second: the page ends on what does not work. Add "Where next" (above), and
end on it.

## The note at the top of the other articles

"This article uses the engine of opal 0.2.0, which is the present default. The new engine
is shown in A first assessment on the new engine." It is short and true and does not
alarm. Two small points. A reader of the quickstart has not met the word "engine"; and
the note does not say whether what they are about to read stays valid. Suggested: "opal is
getting a new engine, the code that calculates the model. This article uses the present
one, which is the default; what it shows stays valid. For the new one see
[A first assessment on the new engine](new-engine.html)." The projections article could
add that projections do not work on the new engine yet, since its reader is the one who
would try.

## Which awkward steps of part (a) the article hides or works around

| Part (a) | In the article | After the fixes |
| --- | --- | --- |
| 1 default fit fails its check | Worked around: `newton_steps` in seven calls, two sentences | Remove the argument and the sentences |
| 2 the fit to the data cannot be seen | Said plainly, and worked around by two detours | Fold the first, move the second |
| 3 no verb for random effects | Hidden by leaving random effects out; not in the list at the end either | One sentence and the call in "Where next" |
| 4 `opal_update(fit, outputs = fit$config$outputs)` | Hidden: the rows added for the index make the table "not the default one", so the fit calculates the outputs. A reader who leaves that chunk out gets an error at `opal_derived(fit, "outputs")` | Gone when `opal_derived()` calculates them |
| 6 the setup advises `opal_bias_adjust()` | Said honestly in one sentence | Wording 4 above |
| 7 `opal_compare()` prints the optimiser | Worked around: six columns picked, `kable()`; the message with the caveat is hidden | Show `what = "objective"` once |
| 8 names of the bundled Opakapaka | Worked around: the tables are built by hand from `opaka_data`, which makes the "plain tables" chunk the least plain code of the page; the imported model with `fleet_3` comes back in the engine section | #433; until then show `head()` of the tables |
| 9 posterior parameters on the engine's scale | Avoided: B0 is read as spawning biomass in 1949 from `$reports`, with a comment | Could read `parameters` once the fix is in |
| 10 lines that say nothing | Hidden by `message: false`, which also hides the two messages that matter (compare, and the set-up of later fits) | Show messages where the text speaks of them |
| 14 profile of a fixed parameter | Done the right way: a grid over steepness | Nothing |
| 15 what to do after a failed MCMC check | The article supplies the table that the warning lacks | The warning can point to this section |

## Suggested changes, in order of effect

1. Move the two sections on the engines, with figure 3, to an article of their own; two sentences and a link stay.
2. Make output wrap in the page; no code line over 80 characters.
3. Show the first rows of the three tables.
4. Fold the code of the index figure and ask for its outputs after the fit; no `outputs` chunk in the model section.
5. Show the terms of the dome comparison; show messages where the text speaks of them.
6. Say how this model relates to the SS3 model behind the data, before a reader compares with `opaka_truth`.
7. A closing section "Where next", with saving.
8. Names of objects, one form of the chain of calls, the wordings above, the order of the panels in figure 6, the last year in the status table.
9. After the usability fixes: `newton_steps` out of every call.
