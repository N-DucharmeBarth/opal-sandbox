# #300 likelihoods: design note (brief, 2026-12-24)

**No package code.** The branches below #300 are not merged and Gemini has not reviewed #298 part 2 and #299 yet. This phase makes a design note, `design.md` in this folder. Code starts when the parent session says so. Statistics come before speed (R55, user); test integrity comes first (user); a choice that changes results or accuracy is the user's: write it as a question with a default, never decide it in the text.

## Read

* `dev/ENGINE-SPEC.md` at `299-engine-core` (6985d453; worktree `/home/user/opal-299r`): sections 3.4, 3.5, 4.2, 6, 7, 8, 11 and 12 (#300 row), 13; R7, R17, R18, R25, R30 to R36, R46, R52, R54 to R57. `dev/DESIGN.md` 2, 5.6, 5.8, 6, 7, 9 and the invariants; `dev/CONFIG-SPEC.md` for the likelihood, parameters and prior tables.
* The tables that #300 reads: `R/engine-records.R`, and what the engine returns: `R/engine-walk.R`.
* 0.2.0: `R/likelihoods.R`, the priors, the recruitment and penalty terms, `opal_osa()`, `simulate()`; what `opal_obj()` adds up.
* `STATUS.md`: every line that names #300. `issue-draft-08-likelihoods-golden.md`.
* On branch `claude/opal-milestone-1-orchestrator` (`git show origin/claude/opal-milestone-1-orchestrator:<path>`), under `orchestration/opal-milestone-1/`: `prs/osa-random-effects/` (all, above all `gemini-triage.md` and the check scripts), `issue-draft-41-osa-random-effects.md`, `issue-draft-35-simulate-random-effects.md`, `prs/credit-audit/inventory.md`. The #393 work gives residuals of 0.2.4: what of it does the new engine take over, and what follows by itself from one function per likelihood?
* `orchestration/opal-engine-study/` (phase 3 d, z-zero-cell) and `orchestration/opal-0.2.4-maintenance/` where they bear on compositions, Dirichlet and residuals.

## The note

1. **Decisions.** A table of every decision the user has taken that bears on #300, with date, where it stands (rule and section), and what it asks of the code: `tails` (#380), unrounded Dirichlet-multinomial, `add_to_comp` per likelihood and side, `n_cap` with `var_adjust` and their order, priors of shared values (R57), one function per likelihood, the bias adjustment of fixed deviations, objective unchanged with an optional function (#377), empty bins (open). Compare the text of ENGINE-SPEC with the STATUS entries: where they differ or a decision is missing, say so.
2. **Each term of the objective:** index (every distribution), length and weight compositions (every distribution), recruitment and initial deviations, priors, penalties. For each: the equation; on which scale the parameter is and with which Jacobian, if any; which constants are kept (is the value comparable between likelihoods, AIC, `n` changes?); what the observation is (unrounded, scaled, whole fish); what each preset does; the 0.2.0 function and any difference; the source (paper and equation, credit).
3. **One function in three uses** (R7): fit, simulation, one-step-ahead residuals. The signature; what marks observations; how a user's own form would fit (#384).
4. **Residuals, from the start** (#393): the support in units (fish, or scaled fractions with non-integer n: what then is the residual?), exact sums over the support and no density over the reals; which method for which distribution, with and without random effects, with reasons and cost. Not `method = "cdf"`: it is wrong for a small observation error beside the random effect. Bins with zero, `tails`, the last bin, n below 0.5, the largest count of a sample.
5. **Simulation** (R52, #363): draw from the density as fitted, no constant added again; whole fish; `var_adjust` and `n_cap`; lambdas (open question of #363); random effects.
6. **Numerics on the tape:** log of a small probability, `lgamma` at large n, empty accumulators, a sample whose fleet has no catch, the normalisation; when a term may be left out (R30: an optimised form equals the plain one).
7. **Which tables or engine outputs lack something** that #300 needs. This matters now, while #298 part 2 and #299 are open.
8. **Tests:** the list of cases a separate author works out by hand (they start in parallel from the specification), and the mutations.
9. **Cost:** what R30's timing on the bundled models has to compare.
10. **Questions for the user:** each with a small worked example with numbers, what changes in results, and a default. Questions that the specification answers do not belong here. The one known: the Dirichlet with empty bins (default: a setup message that advises pooled tails, likelihood unchanged).

You may write throw-away R in the scratch directory to check an equation or a claim with the locked package versions (`/opt/renv46`); say which claims you ran. Not longer than needed: about 300 lines; a fisheries scientist should be able to read sections 1, 2 and 10.
