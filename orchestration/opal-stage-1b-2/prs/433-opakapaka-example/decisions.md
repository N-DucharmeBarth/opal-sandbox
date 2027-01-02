# #433: rulings on the plan (`plan.md`), 2027-01-02

* The plan is agreed: fixed copy of today's inputs for the comparisons, the golden reference and the benchmarks; order of work as in section 6.
* Bias ramp one year off: corrected with the growth (a mistake, B0 +0.8).
* **Project lead, 2027-01-02: today's index data with error drawn by a script (way B of the plan).**
* **Project lead, 2027-01-02: SD 0.2 for the long index and 0.15 for the survey**, in the data and as the SD that the model is given, so that the two agree. The seed stays the one fixed before (1949), whatever it gives.
* **`opaka_truth$em` of today is the run without platoons** (project lead, 2027-01-02: "the SS3 results included with opal were from runs that I modified to exclude the platoon effect"). The history agrees: commit 3aeb0e19 replaced the data, emptied `em_no_platoon`, took its line out of the article and has `platoon_frac <- c(1)`, "Asel2 for single platoon". So the empty element and its help go, and the help says that both runs are without platoons (for the operating model: the project lead's words; look for a sign in the data).
* **New question, because of that:** platoons do not explain why opal's spawning biomass with selectivity kept within an age (#417) is 1.15 times `em` (1.06 times `om`). Look at it at SS3's own estimates (they are in `dev/vignettes/opakapaka.qmd`, `parameters_ss3`, with SS3's selectivity at age): does the new engine give `em`'s spawning biomass and `Asel2` with today's rule, and where does the rest come from? A short study beside the plan, no change of the example for it.
* May start now, because no answer changes it: step 1 (fixed copy and helper) and step 2 (growth and ramp).
