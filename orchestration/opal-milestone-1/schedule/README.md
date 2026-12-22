# Schedule proposal (2026-12-22)

The order is the user's wave plan of 2026-12-20: wrap up wave 3, then the 0.2.4 maintenance wave, then a new 1a wave, then stage 1b. The stage 1b steps and their order are from the handover review part 2 (§6), shifted to start after milestone 1. Step 1 (specification only) overlaps the end of the 1a wave because it touches no package code.

| Group | Dates | Milestone due |
| --- | --- | --- |
| Wave 3 wrap-up: #353-#355 (Gemini, one at a time), merges, devlog | 22 Dec - 8 Jan | (milestone 1) |
| 0.2.4 maintenance: #356-#359, #338, #349; release | 4 Jan - 22 Jan | 0.2.4: 22 Jan |
| New 1a wave: #348, #320 (closes the milestone), DESIGN amendments PR | 18 Jan - 12 Feb | stage 1a: 12 Feb (was 26 Feb) |
| 1b step 1, contract: #296, #297, #307, #293-#295, #281 | 1 Feb - 26 Feb | |
| 1b step 2, engine: #298, #299 with #351, #300 | 22 Feb - 19 Mar | |
| 1b step 3, around the engine: #301, #352, #302-#304, #308, #310-#312, #314, #316 | 15 Mar - 9 Apr | |
| 1b step 4, swap: #309, then #306 and #340 | 12 Apr - 30 Apr | stage 1b: 30 Apr (was 26 Feb) |

Not dated yet: the held stage 1b issues (deviation map, deviation window, opal_simulate(), min_age, zero cells), which are posted with dates when 1b planning starts. Out of 1b (decision 2): #305 loses its milestone. MCMC without bounds and prior machinery have no milestone.

Per-issue dates: `dates.tsv`. `set-dates.sh` sets the three milestone due dates, removes #305 from stage 1b, and writes Start date / Target date on project 1. It creates those two date fields if the project lacks them, and adds an issue to the project if it is missing.
