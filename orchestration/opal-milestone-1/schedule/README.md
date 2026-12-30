# Schedule (agreed 2026-12-22)

User decision 2026-12-22: wave 3 wrapped up in the next few days, maintenance between Christmas and New Year, 1a by the first or second week of January, 1b by the end of February. Two changes make it fit: the 1b specification work (#296, #297, #307, decisions #293-#295) starts now, in parallel with maintenance; Gemini (one slot at a time) reviews code PRs that change the engine or user-facing behaviour, while documentation-only and test-only PRs get the Opus stand-in round. Copilot reviews again from 1 January.

| Group | Dates | Milestone due |
| --- | --- | --- |
| Wave 3 wrap-up: Gemini on #354, #353, #355; merges | 22-24 Dec | |
| 0.2.4 maintenance (#356-#359, #338, #349) and release | 23-31 Dec | 0.2.4: 31 Dec |
| 1b step 1, specification (#296, #293-#295, #297, #307) | 23 Dec - 13 Jan | |
| New 1a wave (#348, #320, design amendments) | 2-15 Jan | stage 1a: 15 Jan |
| 1b step 2, engine (#298, #299 with #351, #300; #281) | 11-29 Jan | |
| 1b step 3, around the engine (#301, #302-#304, #308, #310-#312, #352, #316, #314) | 25 Jan - 12 Feb | |
| 1b step 4, swap (#309, then #306, #340) | 15-26 Feb | stage 1b: 26 Feb |

Cut first if 1b slips: the deviation window (N1b), #314 as written. #305 leaves 1b (decision 2). Held 1b issues (deviation map, deviation window, opal_simulate(), min_age, zero cells) get dates when posted.

`dates.tsv`: per-issue dates. `set-dates.sh`: milestone due dates, #305 out of 1b, Start date / Target date on project 1 (creates the fields and adds missing issues).

**Changed 2026-12-22 (user):** #348 starts when PRs 372, 374 and 376 are merged and #320 when #348 is merged, whatever the dates above and in `dates.tsv` say. The handover to a new orchestrator stays after the 0.2.4 release.
