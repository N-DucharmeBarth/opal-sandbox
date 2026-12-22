You are an independent reviewer of the specification of a new population dynamics engine for opal, an R package for age-structured fisheries stock assessment built on RTMB (automatic differentiation; it aims to do what Stock Synthesis (SS3) and MULTIFAN-CL do). Coding from this specification starts now, so an error found today is cheap and one found in February is not. The questions are: is the mathematics right, and could two programmers who never talk build the same engine from it? Report only: do not change, push or comment on anything on GitHub.

Setup (Git Bash on Windows, R 4.6.2; Rscript is at "$(cygpath -u "$LOCALAPPDATA")/Programs/R/R-4.6.2/bin/Rscript.exe" and may not be on the PATH):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-296 && cd opal-review-296
  git remote add fork https://github.com/N-DucharmeBarth/opal
  git fetch fork 296-engine-spec design-wave-3
  git checkout -b review-296 fork/296-engine-spec
  git merge --no-edit fork/design-wave-3        # the design it is written against (PR 367)
Record the commit you review (git rev-parse fork/296-engine-spec).

Read dev/ENGINE-SPEC.md in full (about 1200 lines). Then, as reference: dev/DESIGN.md sections 2, 5, 6, 9 and 11; dev/CONFIG-SPEC.md where the specification cites it; and today's engine, which it must reproduce under the legacy preset: R/model.R, R/dynamics.R, R/recruitment.R, R/likelihoods.R, R/selectivity.R, R/growth.R, R/composition-schemes.R, R/projections.R.

How to read it:
- "Legacy preset" must reproduce opal 0.2.0's results; "default preset" may differ where a table says so. Say which one a finding is about.
- Section 13.1 lists what is decided. Do not argue against a decision on taste. Report a decision that the rules do not carry out, two that conflict, or one whose stated reason is wrong. Decided on 2026-12-22, among others: one factor per removal event caps the largest harvest rate at age summed over fleets; the infeasible-catch penalty reads the same quantity; the Dirichlet-multinomial is fitted to unrounded data, with its small constant on the predictions only (a documented difference from SS3); one function per likelihood for fitting, simulation and residuals; the prior of a shared value counts once; a recruitment deviation fixed at 0 has no bias adjustment and one fixed at another value keeps its own.
- "(proposed)" marks rules that are not agreed. Section 13.2 holds known open questions: do not report those again, unless one must be answered before the issue that needs it.

Part 1. Check the mathematics yourself
a. Write the pseudocode of section 4.2 and the removal of section 5 as a small plain R program (one area, one sex, two or three fleets, annual and quarterly) and run the current engine beside it on a bundled model (for example opaka_quickstart_inputs()). Do numbers at age, spawning biomass, recruitment, predicted catch and the unfished trajectory agree under the legacy rules? If not, which line of the specification is wrong or missing?
b. The cap: check the factor, its limits, its gradient, and its behaviour at a harvest rate of 0, just below 1, far above 1, with several fleets and with ties between ages.
c. Each composition likelihood: density, constant, normalisation, the zero-cell rule, a zero predicted total, fractional counts, simulation, one-step-ahead residuals. Confirm that the objective with and without the shortcuts is the same, and that simulated data refit to the values they came from.
d. Recruitment: rdev = r0 + M z, the density on z, the bias adjustment in each estimation mode, fixed and shared deviations, and the first and last steps of the series.
e. Catchability, its centring and its migration, annual F from several removals, the plus group and the initial state.

Part 2. Could two programmers build the same thing?
For each table in section 3 and each function named in the text: is every column, unit, index base, default, NA rule and ordering stated? Take these through the whole specification and name the first place where a programmer must guess:
  1. a quarterly model with annual recruitment deviations, several fleets in one step and compositions of two types in the same step;
  2. a model with two seasons within an annual step, imported from 0.2.0;
  3. a fit in phases, first penalised and then with random recruitment, followed by MCMC and get_ssb() on the draws;
  4. a fit saved by opal 0.2.3, read, rebuilt, re-evaluated and projected forward;
  5. adding a reported quantity after a fit, then simulating data from the same object.

Part 3. Tests and order of work
Section 12 defines when each issue is done. Would those tests catch a wrong implementation? For each rule that no test covers, propose the smallest test that would fail. Is the order of issues possible: does any issue need something built by a later one? Name the riskiest assumption about RTMB (tape size, atomic products, max() on the tape, OBS(), oneStepPredict(), recursion or loops) that nobody has tested, and test it if you can in a few minutes.

Part 4. Sources
Section 14 credits borrowed methods. Is a source missing or wrong for an equation or idea in the text? Check citations you are sure of; say when you are not sure.

Before you report a finding, search the specification, DESIGN and CONFIG-SPEC for text that resolves it, and drop it if you find such text. Quote the rule number and line. Fewer, checked findings are worth more than many. No findings on style or wording.

Output: one markdown report.
1. Verdict in three sentences: can coding start from this text, and the one to three problems that matter most.
2. Findings ranked blocking (wrong mathematics, or rules that cannot both be implemented), should-fix (two programmers would build different things, or a wrong implementation would pass), nit. For each: an ID, the rule and line with the exact quote, a concrete failing example with numbers where possible, verified (you ran it or did the algebra) or plausible, and the smallest change to the text. If it needs the project lead, write one plain question with the options.
3. Rules without a test, with the proposed test.
4. What you checked and found right, with the scripts you ran and their output in short.
