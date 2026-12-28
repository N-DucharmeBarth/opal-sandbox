# Triage of Gemini's second look at #299 (parent, 2026-12-25 02:16Z)

Report: `gemini-review-b.md`; head 50122a44. Nothing blocking. No third Gemini review.

| Finding | Ruling |
| --- | --- |
| S1: the total penalty falls when a selectivity moves off the fish, for a catch above 14 times the fish within reach and a V below about 1e-23 | Reproduced (catch 2000 of 100 fish: 1,820,045 at s = 1e-25, 1,710,595 at 1e-27; gradient +49,260). Fix: a guard of 1e-40 in `.opal_whole_catch_rate()` only. Tried here: at a catch of 2000 the total then rises without a break to s = 1e-35 (2,078,853) and the gradient at 1e-26 is -40,750; a catch of 120 is unchanged to 40 in 1.5 million. The 1e-24 in the lost-catch term stays. Condition: the 150 starts recover at least as often as now. If not, keep 1e-24 and state the limit. In both cases say plainly in the code and in R29 what remains: with a selectivity of exactly 0 the total is 1,717,815, lower than on the fish when the catch is more than about 42 times the fish. Tests: Gemini's first example, and a catch of 2000 with s from 1 to 1e-35 never lower than before the step. |
| S2: a valid model refused because M at length is -4e-171 | Reproduced, and there is more behind it: with positive SDs (CV 0.1 and 0.1, or 0.05) the same model passes setup with **M = 0** at ages 1 and 2, where the user gave 0.2 at every length. These fish (5.5 and 32 cm) lie off the length grid (from 60 cm), the column of the age-length key sums to far less than the 1e-12 in `get_pla()`, and M becomes 0 without a word. Fix: where M is by length, setup stops when the share of an age class on the grid is so small that the 1e-12 matters (below 1e-9), and names the age, its mean length and the grid ("start the length bins lower, or give M by age"). Do not change `get_pla()`: it is 0.2.0's. The check of M below 0 stays for the rest, and a rounding value from a negative SD no longer reaches it. Tests: both models above, and one with the grid from 0. M by length does not exist in 0.2.0, so no legacy result changes. Say in the ENGINE-SPEC row on tails (#304) that weight and selectivity by length have the same limit. |
| N1: taped catch of 0 | Document: a catch on the tape is above 0. Note it for stage 9. |
| N2: messages of `.opal_check_removal()`, functions accepted | Accept. |
| N3: redundant guards | Accept, if it reads no worse. |
| N4: 23 changes that no test notices | Accept the tests, written our way; run Gemini's mutations again and give the count. |
| Question 1 | See S1. |
| Question 2: `missing` by area in stage 11b | One line in the ENGINE-SPEC row on the cap by area. |
