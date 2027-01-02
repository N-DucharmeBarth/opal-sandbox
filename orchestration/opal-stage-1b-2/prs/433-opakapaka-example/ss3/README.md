# The SS3 runs behind the bundled Opakapaka example

From the project lead, 2027-01-02: folder `HRF_SQ_25_yrfwd/1` of 26 May 2026, the day before opal's commit 3aeb0e19. `em` is the estimation model, `om` the operating model; inputs, `ss.par`, `Report.sso` and the echoed files are kept here, without the program.

**They are the runs in `opaka_truth`:** spawning biomass and all 107 index rows equal in both (difference 0).

| | `em` | `om` |
|---|---|---|
| Growth platoons | 1 (none) | 1 (none) |
| F method | 3, hybrid: continuous F | 2, F as parameters: continuous F |
| Fishery samples | over the whole season | the same |
| Commercial index | month 7 | month 7 |
| Survey index | month 1 | month 1 |
| Spawning | month 1 | month 1 |
| SE of the indices | **0.0001** | 0.1 |
| SE of the catch | 0.005 | 0.005 |
| Unfished spawning biomass | 4,786 | 4,721 |

Not like opal's example: continuous F instead of a catch at the start of the year; the commercial index in the middle of the year; and an index that `em` fits almost exactly, where opal assumes SD 0.1.
