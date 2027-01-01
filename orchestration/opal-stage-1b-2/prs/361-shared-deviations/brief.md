# Groundwork for #361: bias adjustment of shared and weighted recruitment deviations

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. The project lead said to start this on 2026-12-31.

**Goal.** A study: the formulas for the bias adjustment that #361 will build, derived and tested, before any code goes into opal. opal itself is not changed. The issue with its comments is in `issue.md`.

**Read.** `CLAUDE.md`; `opal-patches/ORCHESTRATION.md` (messages, principles); in opal's `dev`: `dev/ENGINE-SPEC.md` section 7 whole (R33 to R36) and the end of section 6 (lambda), rows on #361 in 11 to 13; `dev/DESIGN.md` 5.4; `R/bias-adjustment.R`, `R/tune-sigma-r.R`, `.opal_recruitment_multiplier()` in `R/engine-walk.R`. In the sandbox: `../377-tune-sigma-r/` (notes, triage, study: what went wrong with deviations at a bound), and `orchestration/opal-milestone-1/prs/` for #359 and `sigma-r-penalty`.

## Questions

1. **Shared deviations in penalised fits.** `rdev = M z`, z independent with SD `sigma_r`, each counted once. ENGINE-SPEC proposes `b = diag(M M') - diag(M Cov(z) M') / sigma_r^2`. Derive it, say what it assumes, and test it: does it give mean recruitment on the curve? For deviations by year in a quarterly model, and for two or three tied steps or ages at the end of a series.
2. **The initial-age deviations**, shared by several ages, in the same way.
3. **The legacy preset** counts a shared deviation once per step. Is there a right b for its penalised fits, or should the refusal of today stay there? One clear answer.
4. **Weights (lambda) on the deviations.** With random deviations their simulated SD is `sigma_r / sqrt(lambda)`, while the bias adjustment uses `sigma_r`: at lambda 0.25 and `sigma_r` 0.6 the simulated mean recruitment is 1.72 times the curve. **The project lead decides** whether the adjustment follows the weight or opal warns. Give the numbers for it: what each does to B0, depletion and mean recruitment, for penalised, Laplace and sampled deviations, and at lambda 0 and above 1. What do Stock Synthesis and other packages do? From their documentation or source, with the reference, not from memory.
5. **`opal_tune_sigma_r()`** with shared deviations: the formula of each method with a shared one counted once.
6. **Deviations at a bound** in a ramp or adjustment (b jumps between refits): does your formula help, and what is the simplest rule that does?

## How

* Test by simulation with known truth, and against a case that can be worked out exactly (a small linear or lognormal model where the answer is known in closed form or by integration). A formula that is only approximate: say how far off it is, and when.
* Use opal's engine where it can run the case (a deviation map can be put into the stored inputs by hand in a test, as the plan check did); else a small model in RTMB of your own. Models: a small one, Opakapaka, and one quarterly bundled model.
* Report the Monte Carlo error with every simulated number. Each script should finish in minutes; let long runs go side by side, at most 3 at once.
* Check that fits converged before you use them.
* A question whose answer changes a rule of the specification: give the present text, the proposed text and why.

**Where.** opal: a clone of `https://github.com/N-DucharmeBarth-NOAA/opal` at `dev` (a04317d4), read only; no push to any opal repository. **Nothing is ever written to `N-DucharmeBarth-NOAA/opal`.**
Sandbox: your own branch `claude/opal-361-shared-deviations`, files only in this folder: scripts and results in `study/`, the report in `report.md`. Commit and push often: the machine can go away.

**Send me** question 4 as soon as you trust its numbers (at most 15 lines), because a decision waits for it. **At the end** `report.md` (one page of answers first, then derivations and tables, references with DOI) and a message of at most 15 lines. Keep the session: the same one may build #361.
New decisions get *(proposed)*. No model names in files or commits, apart from the attribution lines of your own instructions. No personal data of the user to any outside service.
