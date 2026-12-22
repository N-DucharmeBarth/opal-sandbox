# Triage: Gemini review of ENGINE-SPEC (14d5618c), 2026-12-22

By the top-level orchestrator. "Checked" means I ran it (`check-b1-b2.R`, or on the bundled Opakapaka model).

| ID | Verdict | What to do |
|---|---|---|
| B1 | Accept, checked: `simulate()` stops when a random vector is used before its density | Density of z and of the initial-age deviations before the walk (4.2) |
| B2 | Accept, checked: the cap is -205 at a rate of 0 with sharpness 20, and off by 3e-5 at a rate of 1e-13 with sharpness 1000 | Reciprocal form. State that its values near the limit differ slightly from the present form, and repeat the tape measurement |
| B3 | Accept. User decides the legacy rule for simulated data and residuals; recommended: the new rules under both presets. Checked: opal today simulates 34 fish for a sample of 34.99997 | R7, R56, #309, #312, R49 |
| B4 | Accept the problem. The constant stays on both sides for the Dirichlet (user decision). The 1b orchestrator proposes the simulation rule; to the user only if there is a real choice | R54, #363 |
| B5 | Accept | Execution order in section 12 |
| S1, S2 | Accept | Flat observation vectors marked once; full densities with constants written out |
| S3 to S7 | Accept after checking against the code; keep each fix short | R6, R9, R33 to R35, R44 to R48, #281, #303, #363, R23, R42 |
| N1 | Accept | |
| N2 | Accept 1 to 3 after checking each source. 4: Kim (2026) is correct, the user supplied the paper | section 14 |
| Section 3.1 | Accept: 16 rules without a test, add the tests to section 12 | |
