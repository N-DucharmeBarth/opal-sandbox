# Walk-through for the merge of 302-catchability-unit (head 1c0b6fcf)

- **What:** the setting `catchability_unit`: `"centred"` (as today, relative to the mean prediction of the index) or `"uncentred"` (the index over the vulnerable stock), converted by `setting()`; `opal_catchability()` on the new engine.
- **Why:** a prior or a fixed value for a real q needs the uncentred form; one q shared by indices ties them to the stock only then.
- **Decided by the user:** default stays centred for now; prior SD 5; hyperstability relative to the unfished stock; averaging over q with random effects comes with #444.
- **Changes results in one case:** `form()` on a catchability split by blocks or seasons starts each part from its own years, on both engines (small model: B0 561.9 to 558.4).
- **Not:** the uncentred form on today's engine.
- **Checked:** reviewer four times, Gemini (17 points, all fixed), 55,511 checks, four bundled models identical to the last bit, simulations.
- **Could go wrong:** with random effects the two forms are two models until #444; the unit edited by hand in the table is not converted; models with many optima need several starts.
- **Docs:** help, both specifications, NEWS; no vignette.
- **Closes** #302. Opens after 445; conflicts with 442 (seven files): the second of the two merges dev.
