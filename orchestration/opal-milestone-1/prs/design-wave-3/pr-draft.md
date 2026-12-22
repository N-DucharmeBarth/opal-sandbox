# DESIGN.md and CONTRIBUTING: decisions of milestone 1 wave 3 and the stage 1b plan

Documentation only: no code, test or model output changes. It records decisions the project lead made between 2026-12-10 and 2026-12-22 that were only in issues and working notes, and brings the roadmap up to date.

## What changes in `dev/DESIGN.md`

* **Section 1**: section 9 lists what has been decided. The rest is the target design, and text marked *(proposed)* has not been agreed yet.
* **Section 2**: the engine is held to a stricter readability standard than the rest of the package (principle 2). A new principle 4 puts data, fits and diagnostics before stock status.
* **Section 4**: opal as of 0.2.3, and the interface on `dev`.
* **Section 5**: what the stage 1b loop must serve, the recruitment deviation map, infeasible catch, bias adjustment by estimation mode, phased random effects, priors and bounds under MCMC, the form registry, and one function per likelihood for fitting, simulation and residuals. The `sdreport` cost is corrected: a fixed 10-17 s re-tape plus about 2 ms per reported value.
* **Section 6**: exactness is also checked on reported quantities (invariant 4, proposed). Every model can simulate its observations and give one-step-ahead residuals (new invariant 13).
* **Section 7**: no fixed number of parameters per form; the joint likelihood stays a pure function of one parameter vector.
* **Section 8**: the contents of stage 1b, including what moves in from stages 2, 3, 4 and 7. Cubic splines (#305) stay out. Agreed dates: 0.2.4 by 31 December 2026, stage 1a by 15 January 2027, stage 1b by 26 February 2027.
* **Section 9**: the decisions up to 2026-12-22, among them the harvest-rate cap, the composition floor, the Dirichlet-multinomial fitted to unrounded data with the floor on the predictions only (a difference from Stock Synthesis), one function per likelihood, and the bias adjustment of fixed deviations.
* **Section 11**: new open questions, including those from the stage 1b specification (#296), and the selectivity question marked as answered by #337.

## What changes in `CONTRIBUTING.md`

* Engine readability, and a reason in the pull request when engine code gets longer or harder to follow.
* Simulation and residuals for every model.
* Reported quantities in tests that compare two versions of engine code.
* Credit for borrowed code, equations and design ideas.
* The shared plot style.
* Article order, and where replication articles go.

## Please check

1. **Approval needed: reported quantities in tests.** Two changes need your explicit approval. Invariant 4 (and principle 2) would check exactness on reported quantities as well as on the objective and gradient; this is marked as proposed (#307). The new test rule in `CONTRIBUTING.md` asks the same of contributors and takes effect when this merges. The reason: in the engine study a bug moved dynamic depletion by up to 96% while every objective test passed.
2. **Continuous F.** Section 9 keeps it as the planned default, as decided on 2026-12-10. The engine study proposes to decide at stage 10 instead, because a Laplace fit did not finish in 45 minutes. That is in section 11 as a question.
3. **The harvest-rate cap (#351).** Decided: it limits the largest harvest rate at age, summed over fleets. What the penalty for infeasible catch reads, its scale and the sharpness of the cap are still open (section 11).
4. **Text marked *(proposed)*** in sections 2, 5.1, 5.3, 5.4, 5.6, 5.7, 5.8, 6 and 8.1. If you agree with it, the marks can go.
5. **Coarser catch.** The row said "split equally across steps". It now says "by month share", the later rule of #239.
6. **Two additions beyond the listed proposals**: the pure-function rule for the joint likelihood (section 7), and the plot style in `CONTRIBUTING.md`.

A consistency review of the whole document, together with the draft engine specification (#296), found 18 conflicts and gaps. Those in this document are corrected; what needs a later decision is in section 11.

`dev/CONFIG-SPEC.md` is not changed here, because #354 edits it. Some decisions still have to be written there.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
