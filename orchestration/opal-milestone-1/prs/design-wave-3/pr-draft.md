# DESIGN.md and CONTRIBUTING: decisions of milestone 1 wave 3 and the stage 1b plan

Documentation only: no code, test or model output changes. It records decisions the project lead made between 2026-12-10 and 2026-12-22 that were only in issues and working notes, and brings the roadmap up to date.

## What changes in `dev/DESIGN.md`

* **Section 1**: text marked *(proposed)* is a working plan, not a decision. Section 9 lists what has been decided.
* **Section 2**: the engine is held to a stricter readability standard than the rest of the package (principle 2). A new principle 4 puts data, fits and diagnostics before stock status.
* **Section 4**: opal as of 0.2.3, and the interface on `dev`.
* **Section 5**: what the stage 1b loop must serve, the recruitment deviation map, infeasible catch, bias adjustment by estimation mode, phased random effects, priors and bounds under MCMC, the form registry, and builds for estimation or for the full likelihood. The `sdreport` cost is corrected: a fixed 10-17 s re-tape plus about 2 ms per reported value.
* **Section 6**: exactness is also checked on reported quantities (invariant 4). Every model can simulate its observations and give one-step-ahead residuals (new invariant 13).
* **Section 7**: no fixed number of parameters per form; the joint likelihood stays a pure function of one parameter vector.
* **Section 8**: the contents of stage 1b, including what moves in from stages 2, 3, 4 and 7. Cubic splines (#305) stay out. Agreed dates: 0.2.4 by 31 December 2026, stage 1a by 15 January 2027, stage 1b by 26 February 2027.
* **Section 9**: 32 new rows, and four existing rows updated.
* **Section 11**: new open questions, and the selectivity question marked as answered by #337.

## What changes in `CONTRIBUTING.md`

* Engine readability, and a reason in the pull request when engine code gets longer or harder to follow.
* Simulation and residuals for every model.
* Reported quantities in tests that compare two versions of engine code.
* The shared plot style.
* Article order, and where replication articles go.

## Please check

1. **Continuous F.** Section 9 keeps it as the planned default, as decided on 2026-12-10. The engine study proposes to decide at stage 10 instead, because a Laplace fit did not finish in 45 minutes. That is in section 11 as a question.
2. **The harvest-rate cap (#351).** The decisions are recorded: stage 1b, at most about 5% of the tape, penalty scale settled by an MCMC test. The form of the cap is marked as proposed. The review of #296 found that a cheap bound can bind although the catch can be taken, so what the cap bounds is an open question.
3. **Text marked *(proposed)*** in sections 5.1, 5.3, 5.4, 5.6 and 5.8. If you agree with it, the marks can go.
4. **Coarser catch.** The row said "split equally across steps". It now says "by month share", the later rule of #239.
5. **Two additions beyond the listed proposals**: the pure-function rule for the joint likelihood (section 7), and the plot style in `CONTRIBUTING.md`.

`dev/CONFIG-SPEC.md` is not changed here, because #353 and #354 edit it. Some decisions still have to be written there.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
