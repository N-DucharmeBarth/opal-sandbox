# PR 330 (#322) Gemini review triage (orchestrator, 2026-12-17)

Reviewed head a608de3 (pre-rebase). Full report pasted by the user in the project thread.

| Id | Finding | Decision |
| --- | --- | --- |
| S1 | logical all-NA array (`array(NA, dim)`) skips the catch checks (`is.numeric()` guard) | fix: any non-numeric or logical catch array is checked; all-NA logical gives `data_catch_invalid` in opal_obj/opal_update and fails `catch_observations_valid` |
| S2 | several warning kinds glued together by `warning(vec)` | fix: one warning per message |
| S3 | all-negative catch (engine-identical to zeros) fails `catch_reconstruction` with Inf | fix: reconstruction compares negative cells of kind `negative` against target 0 (also catches a positive or NaN prediction there); Inf only when no cell is checkable; test with NA for the Inf fallback |
| N1 | -Inf not tested; docs say "Inf" | fix: tests over c(NA, NaN, Inf, -Inf); docs "infinite" |
| N2 | singular/plural fleet wording; cell format differs between warning and error | fix both |
| N3 | ?opal_obj/?opal_update do not mention the error class; invalid_catch year/season are 1-based indices | fix docs |
| N4 | per-draw recompute; data.frame without stringsAsFactors | add stringsAsFactors = FALSE; per-draw recompute left (cheap, data-only) |
| DQ1 | partitioned catch arrays | note for stage 1b; no change |
| DQ2 | catch likelihood: NA (unobserved) differs from 0 | note for stage 1b (catch likelihood): the advice "set to 0" and the NA rejection apply to conditioned catch only |
