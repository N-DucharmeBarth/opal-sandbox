---
date: 2027-01-02
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [example, opakapaka, ss3, selectivity, catch timing]
issues: [417, 433]
prs: []
title: The Opakapaka example is corrected, and its difference to SS3 is explained
---

## Decisions (and why)
* **User: the bundled Opakapaka example keeps today's data, with observation error added to the two indices by a script** (SD 0.2 for the long one, 0.15 for the survey, assumed the same by the model). The index values were SS3's expectations, so no example showed an ordinary index fit.
* Corrected with it: growth one year ahead (youngest fish 19.2 cm instead of 6.0), and a bias ramp one year off.
* User: `opaka_truth` holds SS3 runs without growth platoons already; the empty entry for such a run goes. The user gave the SS3 files (now in `orchestration/opal-stage-1b-2/prs/433-opakapaka-example/ss3/`).

## Learned
* opal's spawning biomass with the length curve kept within an age (#417) was 13 to 15% above SS3's estimate. The calculation is not the reason: at SS3's estimates opal is 2 to 3% above it, and each part is traced. Most is estimation: SS3's run had an index SE of 0.0001 and 25 more years of data, and is itself 7.5% below the truth.
* **The user's idea, timing of catch and biology, was right in part:** catch at the start of the year and sizes at the start of the year shift spawning biomass by 7 to 8% each, in opposite directions. Stages 6 and 10 should bring both together.
* The rule of #417 fits these data better by 86 to 110 units and, with SS3's timing, lands at 1.01 of the truth.

## Gotchas
* With that rule the example's default start ends 174 units above the best minimum: compare only multistart fits.
