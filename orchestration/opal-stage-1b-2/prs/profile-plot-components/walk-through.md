# Walk-through for the merge of profile-plot-components (head 4cf2b606)

- **What:** `plot_opal_profile()` shows a profile by component (`type = "components"`) and, on the new engine, by fishery, index and prior (`type = "fleets"`); the points are joined by lines; the numbers are in a new table of the profile.
- **Why:** decided by the user on 2027-01-01: which data determine a parameter, and which disagree; like r4ss's PinerPlot.
- **Not:** no result changes. By fishery works on the new engine only.
- **Checked:** reviewer three times, Gemini (all points fixed but one: colours stay the same in all panels), 56,778 checks; the parts add up to the component and the objective.
- **Could go wrong:** the default plot looks different (a line and the mark of the estimate); `line = FALSE` takes the line away.
- **Docs:** help with credit to r4ss, example, the article on assessment tools, NEWS.
- Closes nothing; part of #301. Open after 450.
