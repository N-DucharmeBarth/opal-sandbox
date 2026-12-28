# Independent check of the Gemini round (#296)

Head: `origin/tmp-296-gemini-fixes` 7f5e1dd5; compare with `origin/296-engine-spec` 14d5618c. The spec has also changed since your second review (R7, R29 to R31, R35, R54, R56, R57, section 14: user decisions of 2026-12-22, listed in 13.1), so read the changed rules in full, not only the diff. Records here: `gemini-review.md`, `gemini-triage.md`, `gemini-fixes.md`, `gemini-fixes/` (scripts and output), `../../STATUS.md` from 2026-12-22.

Use a detached worktree of your own. Do not push to the fork's branches.

Run, with your own code where it is quick (not the worker's scripts alone):

1. **B1**: density of a random vector before and after its use, `simulate()`; also with the initial-age deviations random, and with a deviation map with a fixed and a shared row.
2. **B2**: the reciprocal cap: between 0 and 1, `hmax * cap` rising and below 1, positive numbers, finite gradient and Hessian, for `eps` 0.001, 0.02 and 0.05 and `hmax` 0, 1e-17 to 1e200; the numbers quoted in R26 to R29.
3. **B4**: the rule for the Dirichlet with a true theta of 10 and another value, with full and empty tails; is "n x theta x p of about 0.01 or more in every bin" supported, and is the reason given right? The user decided that the constant stays on both sides: check that the text respects it. Is there a defensible alternative the user should choose between?
4. **S1, S2**: flat vectors marked once; the densities as written equal `RTMB::dmultinom()`, `RTMBdist::ddirmult()` on whole counts, and SS3's form on fractions; zero cells skipped give the same value and gradient.
5. **R35, R33, #373**: the b of fixed, shared, phase-held and profiled deviations. Look for a contradiction between R6, R9, R33 and R35, and with the user's decisions in 13.1.
6. **R48**: is "the fit is kept for its estimates and draws and marked" consistent with invariant 5 and with #309's test row?
7. **Section 12**: every rule has a test or an issue; the order of work has no forward dependency.
8. Consistency with DESIGN and CONFIG-SPEC at `upstream/dev` 2156b980; section 13.2 has only questions that are still open (B3, simulated data and residuals of legacy models, is with the user).
9. Readability: sentences a new reader cannot follow; text that repeats itself; anything marked decided that nobody decided.
10. Sources (section 14). The user's rule: original source and where it was found. The saturating Dirichlet-multinomial is credited to Candy (2008), CCAMLR Science 15, 115-138, on the strength of a search snippet; Thorson et al. (2017) describe two parameterisations and must stay credited. Web pages are blocked; search works.

Write `review-3.md` here (blocking, should-fix, nit; each with the line, evidence and the replacement text), your scripts in `review-3-checks/`. Pathspec commit in `/home/user/s1b` after `git pull --rebase --autostash origin claude/opal-stage-1b-orchestrator`; push to `claude/opal-stage-1b-orchestrator`. Final reply 15 lines or fewer. You are asked for the fix check afterwards.
