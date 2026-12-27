<!-- HOLD: run after #300 is merged; the commits are updated then. Delete this line. -->
You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-length && cd opal-review-length
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 300-likelihoods 417-length-within-age
  git checkout --detach 5bed7733
  git diff d8becfe0...5bed7733     # the change
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/ENGINE-SPEC.md rule R58, sections 3.3 to 6 and rules R4, R15, R26-R30, R50, R51, and dev/DESIGN.md §5.5 and §5.6. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "length-within-age|engine|spec-299|spec-300")'
and reproduce any claim you make.

The base is the branch of issue #300, which is reviewed on its own: review only the difference.

What the branch does (issue #417, rule R58): with selectivity by length, the new engine averaged the curve over the lengths of each age, and gave the fish taken the lengths and weight of all fish of that age. Under the default preset they now have those of the selected fish, as in Stock Synthesis. With key[l, a], curve s[l], weight at length w[l]:
  selectivity at age (numbers taken, cap, index in numbers):  sum_l key s          (unchanged)
  selected weight at age (catch and index in weight):          sum_l key s w        (was that mean times W[a])
  composition of N at age:                                     s[l] * sum_a key N   (was sum_a key sel N)
The legacy preset keeps the average (`options$length_within_age`). The 0.2.0 engine is not touched, and users do not reach the new engine yet.

Intended (made by the project lead, or proposed in the specification; report code that does not do this, and say so as a design question if you disagree):
1. Default preset only, no user setting. A curve for whole ages is selectivity by age.
2. The harvest cap and its penalty still read the largest rate at age, not the share taken of a length.
3. The survivors keep the length distribution of their age.
4. (proposed) A model with a weight at age W and a length-weight relationship: selected weight times W[a] / sum_l key w, so a fleet that takes all lengths alike has catch of weight W. A weight given at length is used as it is. With W only, the average weight stays; setup says so from #301 on.
5. In stage 1b one selectivity version serves all partitions, so the curve multiplies after the sum over partitions.

Already found and fixed: NaN when an age class has no fish on the length bins and W is given; tests that missed a second version of growth, its SD or weight, and catch before selectivity under the cap.

Look for (examples, not a checklist):
- the formulas themselves: work a small case by hand; is anything counted twice, left out, or dependent on units (kg or t) or on the constant 1e-30?
- catch-weighted samples over several pulses with different biology or with the cap acting; samples in steps without catch; weight compositions through rebinning; tail pooling and truncation; the Dirichlet-multinomial;
- residuals and simulation, also with random effects; gradients with growth, its SD, the length-weight relationship or selectivity estimated, against differences;
- AD: branches on taped values, lost dimensions, values that are plain on one tape and taped on another;
- the legacy preset must give the same objective and gradient as the base;
- statements in ENGINE-SPEC that contradict each other or the code; code longer or harder to read than needed (R51);
- tests that would pass with a mistake in the code.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
