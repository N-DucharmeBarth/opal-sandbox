# Response to the review of the albacore bridge (2026-12-25)

| # | Finding | What we did |
|---|---|---|
| 1 | O3 differs from SS3 also through opal's harvest limit | Confirmed with our own runs (O3a, 53.5 kt). Both causes and their sizes are in the report and README |
| 2 | The low solutions of step 06 leave out catch | Confirmed. The penalty weight is 1,000 from step 06 on; 24 new random starts record the share of catch taken: 23 return, one ends at 23.0 kt, 1.25 units worse. Text rewritten |
| 3 | SS3's limit is per fleet and per age | Corrected in the report and script 04 |
| 4 | Step 07 made two changes | The weight moved to step 06, where it changes nothing. A run of step 07 with weight 1 (42.2 kt) is stored and reported |
| 5 | SE of SSB0 in step 07 | Explained under the table |
| 6 | O3's selectivity is a spike | Corrected, with the widths |
| 7 | Parameters on bounds in O1 | Corrected |
| 8 | opal withholds the standard errors | Said in the table and the text; the band of O3 is removed |
| 9 | Tests compare the cache with itself | They now read SS3's report and the stored fits, and cover O3, O3a and the harvest limit |
| 10-16 | Minor | Corrected |
| 17 | Comment in the test file | Corrected |
| 18 | Layout | O0 is no longer in Figure 7; white areas in the PDF left as they are |

Not done: Windows support for `mclapply()` ("Not checked" in the review).
