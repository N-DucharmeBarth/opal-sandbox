# Walk-through for the merge of 301-import, opal 448 (head d74459b3)

- **What:** importing an old model and setting it up on the new engine say what they left unsaid: catches below 0 that are dropped (fleet 12 of `wcpo_bet` in 2018), index rows with creep out of order of time, a prior on random deviations that would count them twice (an error), fleets whose catch is weighed with the mean weight of an age, spawning of the youngest age class.
- **Why:** the last messages of the design of #301; nothing should change or go missing without a word.
- **Changes results in one case:** today's engine, an index with creep that has several values in one step out of order of time. None of the four bundled models.
- **Checked:** reviewer, Gemini (all points triaged), about 55,300 checks; ten stored fits imported, the same objective to 5e-15; the memory check failed once because the branch had the old baseline: with dev merged +3.4%.
- **Could go wrong:** scripts that import a model with catches of -1 show a new message; a prior on random deviations stops at set-up, with the call that removes it.
- **Docs:** help of `weights()`, both specifications, NEWS; no vignette.
- Closes nothing; the last code part of #301 but the follow-ups (450).
