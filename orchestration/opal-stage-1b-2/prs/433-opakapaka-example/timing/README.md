# Opakapaka: catch in the middle of the year (trial of the orchestrator, 2027-01-02)

The project lead's idea: the difference to SS3 could come from the timing of catch and biology, or from the F method. In opal all catch is taken at the start of a step, by a harvest rate; pulses within a step are stage 6, continuous F stage 10. The engine itself can already take a removal at another time, so this was tried on today's example (library of #311 part 1, early head): `half()` in `tim3.R` moves each removal to 0.5 and splits the survival. Checks: unfished stock unchanged (1e-15), the limit at time 0 is today's model (2e-10).

| | catch at the start | catch mid-year |
|---|---|---|
| same parameters, spawning output mid-year / start, 1968, 1990, 2008, 2023 | 1 | 0.975, 0.886, 0.896, 0.953 |
| refitted, average rule: B0; spawning output over SS3's fit (`em`), over the truth (`om`) | 4,499; 1.05; 0.97 | 4,812; 1.12; 1.03 |
| refitted, rule of #417 ("selected"): the same | 4,757; 1.14; 1.05 | 5,088; 1.21; 1.12 |

Ratios are means over 1949 to 2023. Objectives of the two timings differ by less than 0.1, so these data cannot tell them apart. Gradients of the refits: up to 0.016, without final Newton steps.

**So the timing of the catch matters (about 7% after a refit), but by itself it widens the gap.** Not tried: growth, weight and selectivity at length in the middle of the year, indices in the middle of the year, continuous F. All of SS3's are there, and could work the other way. Albacore and bigeye agreed with SS3 because their SS3 models had been bridged to opal's catch timing first; Opakapaka's has not.
