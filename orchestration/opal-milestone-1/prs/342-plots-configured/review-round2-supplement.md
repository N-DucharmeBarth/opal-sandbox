# #342 round 2 (Opus stand-in for Gemini): changes to the round 1 prompt

Use `gemini-review-prompt.md` in this folder, with these changes. Where they differ, this file wins.

* Branch head: fork `342-plots-configured` at `dc67867` (PR 344).
* Behaviour now (decided by the project lead; report code that does not implement it, not the decisions):
  * plot_cpue() panels are one per index and month of the year, over the union of all models' index names and calendar times, in any order; a model without an index has no line in that index's panels. Models with different dt stop (opal_plot_dt_mismatch). When a model's differently named indices split the year, they are mapped onto the first model's index by month, with an opal_plot_series_mapped message.
  * Relative scaling (relative = NULL) is per (model, index, season) panel.
  * Units: recruitment and numbers use the configuration's count_units (e.g. millions of fish from 1000s), catch of numbers fleets is labelled with the count unit, spawning output with the mass unit; 0.2.0 models keep "model units".
  * The plot record on opal_obj is a few scalars and short vectors built from the configuration (no table, no adapter attribute); the calendar is derived when plotting.
* Already found and fixed (do not repeat), besides round 1's list: Gemini round 1's units error in recruitment (1000x), calendar misalignment across models, panels split by catchability version, memory regression of the record, NEWS placement, test-times row, cached test objects, catch unit labels, partial year overlap, order-dependent unmatched errors, silent split-year mapping, 0.2.0 later-model observations missing.
* Output: `review-round2.md` in this folder on sandbox branch `claude/opal-milestone-1-342-round2`.
