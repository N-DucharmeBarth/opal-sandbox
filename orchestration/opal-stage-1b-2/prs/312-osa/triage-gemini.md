# Triage of the Gemini review of 494a7946 (`gemini-review.md`), 2027-01-02

Fixes on `tmp-312-checkpoints` (30bdc717, which already has B1, B2 and the reviewer's points). B3, SF1 and SF3 read in the code by the orchestrator: true. Reproduce each before the fix; say so if one is not true.

| Point | Ruling |
| --- | --- |
| B1 random effect without a distribution, fast residuals | Already fixed (our reviewer had it). Keep both of Gemini's cases as tests |
| B2 printed call fails with gap years | `years` fixed already. New: the window comes from the index rows that are in the fit; no such rows, then the call without `types` and `years` |
| B3 `seed = NULL` leaves one of a million states | Fix as proposed: one `.opal_with_seed()` around both, chain seeds from the caller's stream, the stream restored after the chains, a new seed for the second try |
| SF1 the precision is never used, dense metric by finite differences | Fix, sparse metric without the benchmark run. Say how the time changes for Opakapaka, IO yellowfin and WCPO bigeye, and whether it settles as often. If sparse is not better anywhere, drop `precision` instead of keeping it unused |
| SF2 shared deviations | Known, waits for #361; comes with the merge of `dev` after 452. One row per drawn value |
| SF3 "last 20 years" from the calculated ones | The end is that of the index in the fit |
| SF4 expected time | Fix 1 and 2; 3 if simple, else a comment |
| SF5 help on `predicted` | Fix |
| SF6 catchability versions as data sets | The version in the name, as in `opal_data_weights()` |
| SF7 plot without any residual | A clear error that names the reasons |
| SF8 two weak tests | Fix |
| N1 to N4 | All; N1 with the time it saves |
| Question 1, one observation for one catchability, fast | Yes: "informs catchability" there too; such a residual is noise and says nothing of the fit |
| Question 2, lambda of the Dirichlet types | One sentence in the help under Weights |
| Question 3, several partial runs | `directory` may do it already: parts calculated in several sessions in one folder, then the whole call reads them. If the numbers are the same, describe it in the help with an example and test it; if not, say why |
