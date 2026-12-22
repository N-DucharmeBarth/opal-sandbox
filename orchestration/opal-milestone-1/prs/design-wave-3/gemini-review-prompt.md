You are an independent reviewer of the design of opal, an R package for age-structured fisheries stock assessment built on RTMB (automatic differentiation; it aims to do what Stock Synthesis (SS3) and MULTIFAN-CL do). Review one documentation-only pull request, PR 367. The question is: is the design consistent with itself? Find statements that contradict each other, and design elements that cannot work together, even where each one reads well alone. Report only: do not change, push or comment on anything on GitHub.

Setup (Git Bash on Windows; needs git, and R 4.6.2 only if you want to check arithmetic):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-367 && cd opal-review-367
  git remote add fork https://github.com/N-DucharmeBarth/opal
  git fetch fork design-wave-3 296-engine-spec
  git checkout -b review-367 fork/design-wave-3
  git diff origin/dev...HEAD                                      # what the PR changes
  git show fork/296-engine-spec:dev/ENGINE-SPEC.md > ../ENGINE-SPEC.md   # specification of the next engine, not merged, written against this design

Read in this order:
1. dev/DESIGN.md in full (about 1200 lines), all of it, not only the diff. Contradictions between new text and old text are the main target.
2. .github/CONTRIBUTING.md and .github/copilot-instructions.md (rules for contributors).
3. dev/CONFIG-SPEC.md (the user interface, mostly built) and ../ENGINE-SPEC.md (the engine, to be built in January 2027), to test whether the design can be implemented as they describe.
4. R/ only to check a claim about what opal does today.

How to read the design:
- Text marked "(proposed)" is not agreed. A conflict between proposed and agreed text is a finding.
- Section 9 is the list of decisions made by the project lead. Do not argue against a decision on taste. Do report two decisions that conflict, a decision that another section contradicts or does not carry through, and a decision whose stated reason no longer holds.
- Section 11 holds open questions. An item listed as open that another section treats as settled, or the reverse, is a finding.
- Text about "today", 0.2.x, the legacy preset, the default preset and stage 1b or later describes different things. State which one each side of a conflict refers to, and check that it is a real conflict and not two different stages.

Part 1. Consistency of the text
a. Build a table of every statement on each topic below, with line numbers, and compare them: catch methods and the harvest-rate cap and its penalty; recruitment deviations and the bias adjustment; the composition floor, zero cells, rounding and effective sample sizes; selectivity versions, sharing, mirrors and priors; priors and bounds under a penalised fit, Laplace and MCMC; event order and fractions; the unfished trajectory; reported quantities and builds; contract and config_format versions.
b. Stage numbers, issue numbers, dates and dependencies: does every feature sit in one stage only, does nothing need something that is built in a later stage, and do sections 2, 5, 8, 9 and 11 agree? Are the dates in 8.3 possible given the dependencies?
c. Terms used with two meanings, or one thing with two names (for example harvest rate, F, exploitation rate; version, form, share, mirror; step, event, season; legacy and default preset).

Part 2. Do the design elements work together?
Take each scenario through the whole design, from data to configuration, setup, engine, estimation, reporting, simulation and residuals. Name the first place where two elements conflict or where the design does not say what happens.
  1. A quarterly tuna model with 15 or more fleets, time-varying selectivity, infeasible catch at some parameter values, first fitted as a penalised model and then sampled with NUTS without bounds.
  2. The same model with recruitment deviations integrated by Laplace, some deviations at the ends of the series fixed or tied, and the bias adjustment.
  3. An annual shark model with two sexes, ages from 0, spawning in one month, settlement months later in the next model year, and catch taken in several months.
  4. A two-area model with movement, one spawning pool per area, and an unfished trajectory for each.
  5. A model switched from "harvest_rate" to "pope" to "continuous", with nothing else changed (invariant 7).
  6. A legacy 0.2.0 fit read, rebuilt and re-reported under the new engine (invariants 4 and 5).
  7. Simulation and one-step-ahead residuals for a Dirichlet-multinomial fit with the composition floor.
  8. A state-space model, where numbers at age are random effects, through the harvest-rate cap, the record operator and the recruitment map.
Then test every invariant in section 6 against every process in section 5.6 and every principle in section 2: is there a pair that cannot both hold? Check for example "no parameter-dependent branching" against each cap, clamp, floor and solver; "exact legacy results" against each planned correction; "wrappers only write tables" against each verb and helper; "one survivorship calculation" against the initial-state options and the plus group.
These are examples, not a checklist. Look for conflicts that they do not name.

Part 3. Statistical soundness of the combinations
The project lead's rule is that statistical correctness comes before speed. Report combinations that would bias an estimate, count something twice (a prior, a penalty, data), give a likelihood that is not a proper density where one is needed (simulation, residuals, MCMC, Laplace), or make results depend on a unit or on an arbitrary setting. Give the algebra or a small number where you can, and check it in R if R is available.

Before you report a finding, search all four documents for text that resolves it, and drop it if you find such text. Quote both sides of every conflict exactly, with file and line. Do not report wording preferences, spelling or formatting. Fewer, checked findings are worth more than many.

Output: one markdown report.
1. A short verdict: is the design consistent enough to build the stage 1b engine on, yes or no, and the one to three problems that matter most.
2. Findings ranked:
   - blocking: two agreed elements that cannot both be implemented, or a statistical error;
   - should-fix: a contradiction or gap that would lead two implementers to build different things;
   - nit: a stale reference, number or date.
   For each: an ID, both quotes with file and line, why they conflict with a concrete example, whether it is verified (you checked the text, code or arithmetic) or plausible, and the smallest change that resolves it. If it needs a decision by the project lead, write the question in one plain sentence with the options.
3. Gaps: scenarios from Part 2 where the design is silent.
4. What you checked and found consistent, by topic and scenario, so that coverage is visible.
