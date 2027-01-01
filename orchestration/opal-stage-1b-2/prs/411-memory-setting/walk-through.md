# Walk-through for the merge of 411-memory-setting (head d3b08846)

- **What:** `options(opal.save_memory = FALSE)` switches off the memory saving of models with random effects on the new engine; a message gives the memory a fit needs; both engines say what helps when memory runs out.
- **Why:** saving is always on; a long MCMC run with random effects can be about a fifth faster without it, for about four to five times the memory.
- **Not:** no result changes; nothing changes by default; today's engine only gets a clearer error.
- **Checked:** reviewer three times, Gemini (nine points) and Copilot (nine comments), all triaged, 55,349 checks; a real shortage of memory on both engines.
- **Could go wrong:** someone switches it off for a large model; the message warns above 4 GB, but the estimate rests on two models.
- **Docs:** help of `opal_fit()` and `opal_mcmc()`, both specifications, NEWS.
- **Closes** #411. Open after 441.
