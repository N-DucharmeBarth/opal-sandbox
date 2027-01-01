You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one small branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-profile && cd opal-review-profile
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-profile-plot-components 301-parameter-names
  git checkout --detach 98267f20
  git diff 0464cfb6 98267f20     # the change; 0464cfb6 is pull request 447, not under review
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "profile|parameter-names|data-weights")'
and reproduce any claim you make. Make some plots and look at them.

What the branch does: `plot_opal_profile()` gets two more views, and a stored profile gets a table of the terms of the objective by fleet. The idea is that of r4ss's `SSplotProfile()` and `PinerPlot()`; the code is opal's own.

Intended, decided by the project lead (report code that does not do this, not the decision itself):
1. `type = "total"` (the default), `"components"` (one line for each component of the objective) and `"fleets"` (one panel for each component that has fleets, with a line for each fleet or index and their sum).
2. The points can be connected by a line, as an option, in all views.
Ours: lines on by default, straight, broken at a value that was not fitted; points that fail opal's check are crosses; the fit's value is a dashed line; `"components"` and `"fleets"` show the change from each line's own lowest value, `"total"` the change from the fit; lines that change by less than `min_fraction` of the largest change in their panel are left out and named in the caption; each panel of `"fleets"` has its own axis; with random effects the part that the components leave is a line of its own; `"fleets"` needs the new engine.
3. What a profile fits, and its numbers, do not change.

Look for (examples, not a checklist):
- a term that belongs to another fleet, index, parameter or value; sums that do not match the component: weights, both presets, several indices on one fleet, a shared catchability, weight compositions, random effects;
- profiles stored by earlier versions; one value only; values that failed; an estimate outside the values;
- names and values that do not belong together with `names = "internal"`;
- a plot that misleads an assessment scientist: lines that look alike, a caption that is wrong, lines left out that matter;
- help that does not run or is not true;
- code that could be simpler without another result;
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
