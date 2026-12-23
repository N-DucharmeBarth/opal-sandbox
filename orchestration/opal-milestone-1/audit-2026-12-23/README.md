# What fell through the cracks: combined list, 2026-12-23

Sources: `milestone-lists.md` (L1 to L29, W1 to W3) and `older-jobs.md` (J1 to J10). A row is removed when its home holds it. The user agreed to the plan on 2026-12-23. Posted 2026-12-23: group A is #379, B #380, C #381, E comments on #299, #301, #305, #306, #309, #311, #312, #316 and #365; DESIGN rows: fork `tmp-design-audit-rows` ce8436a8, to go in with `main-into-dev-0.2.4`.

| Group | Items | Proposed home |
| --- | --- | --- |
| A. Can change results today, without a message | W1/L1 `init_from()` drops a fit's initial F and initial deviations (reproduced). W2 `initial_state(deviations = TRUE)` writes fixed zeros with bias adjustment 1 (reproduced). L2 default priors stay at the old start after `init` changes. L3 other growth options drop the bundled SC22 map and bounds. W3 article: "no adjustment (all ones)" | one new small issue, stage 1a, before 0.2.9001 |
| B. A wrong option | J1 `tails = "truncate"`: observed fish outside the range are pooled, predicted ones dropped (confirmed in the code and CONFIG-SPEC 5.10) | new small issue, stage 1b with #300; a warning in the help |
| C. Everyday use of the interface | L6 age-specific K in `biology()`. L11 bias ramp in calendar years. L12 `share`, `initial_f`, units and `growth_age_offset` arguments. L13 filter in `summary(cfg)`. L14 one value per version and slot. L23 rename a fleet. L15 advise a multistart (help only) | one new issue, after stage 1b, no milestone |
| D. Roadmap and open questions | L4 new year of data into an existing configuration. L5 reference-point settings. L7 growth as mean length at age. L8 Francis and McAllister-Ianelli weights. L9 sum-to-zero and early/main/forecast deviations. L10 minimum sample size and tail compression. L16 other stock-recruit forms. L22 settings of partitioned compositions. L24 multi-region timing experiment. J2 age of fish that settle within a step. J4 movement rates and order. J9 MULTIFAN-CL recruitment polynomials. #378 | rows in DESIGN sections 8.2 and 11 |
| E. Belongs to an open issue that does not say so | L17, L19 -> #311. L18, bounds check on draws, priors for steepness and others -> #365. L20 -> #309. L21 -> #316. J3 weights for random-effect fits, OSA for small samples -> #312. J5 -> #309. J6 -> #312. J7 random-effect benchmark -> #306. J8 -> #305, #299. J10 -> #301 | comments |
| F. Housekeeping | L25 `bet_fit` benchmark (baseline refresh). L26 outdated sentences in CONFIG-SPEC (next docs PR). L27 CI re-rendering. L29 epo-bet converter month | OPEN-ITEMS |
| Dropped | L28 length checks of the 0.2.0 call form (goes with #309) | |

Not lost: #134 (selectivity time blocks) waits for stage 5 and #142 (SS3 to opal tool) for stage 4, as planned in `milestone-draft.md`.
