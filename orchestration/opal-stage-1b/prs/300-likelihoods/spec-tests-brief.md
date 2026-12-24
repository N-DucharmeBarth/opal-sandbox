# #300 likelihoods: tests from the specification (brief, 2026-12-24)

You write the tests of the likelihoods of the new engine before any code exists, from the specification alone. User's rule: test integrity comes first. The tests of #298 had shared the code's own helpers, and wrong tables passed them all; yours must not depend on anything the code would share.

**Read:** `dev/ENGINE-SPEC.md` at `299-engine-core` (6985d453; worktree `/home/user/opal-299r`), sections 3.4, 3.5, 6, 7, 8, 11, 12 (#300 row) and 13, with the rules they name; `dev/CONFIG-SPEC.md` for the likelihood and parameter tables; the tables' columns in `R/engine-records.R` (names only). **Do not read** `R/likelihoods.R` or other 0.2.0 likelihood code for an expected value, and do not use a value from 0.2.0 as one.

**Work** in your own clone `/home/user/opal-300-spec` (`git clone --shared /home/user/opal-299 ...`, then fetch from https://github.com/N-DucharmeBarth/opal), branch `tmp-300-spec-tests` from 6985d453, pushed to the fork after every working step. The functions have no names yet: put every call to the code behind small wrappers in one helper file, and run the tests against your own stand-in in plain R (that file says so at the top; the stand-in is not the source of an expected value).

**Expected values:** arithmetic written in the test, with the working beside it (`lgamma`, `log` and sums are fine; `dmultinom`, `dnorm` as a second route where they apply). Cover:
1. Every component and every distribution, under both presets: index, length and weight compositions (multinomial, Dirichlet, Dirichlet-multinomial and what else section 6 names), recruitment and initial deviations with bias adjustment, priors (each form, on its scale; shared values, R57, both ways of sharing), penalties; lambda 0, 1 and 0.5; `use = FALSE`.
2. The data side: `n_cap` and `var_adjust` with their order, `add_to_comp` per likelihood and side, `tails` with fish outside the range (all three rules), unrounded and rounded counts, empty bins, a sample in one bin, n below 0.5, several samples per fleet and step.
3. **Every count of small cases:** for a sample of 1, 2 and 3 fish in 3 bins, the probabilities of all outcomes sum to 1 for each discrete likelihood; means and variances as the formulas say.
4. **Residuals:** for each likelihood, each count from 0 to n of a small sample against the exact range of the residual, worked out by summing the probabilities; all samples of one fish; all of equal size with one bin holding all; the largest count; the last bin. For the index: a small and a large observation error against the random effect (sd 0.02, 0.2, 0.5 and 2 beside a random effect with sd 1), against the exact normal answer.
5. **Simulation:** draws have the density as fitted (exact probabilities of a small case against frequencies, with a fixed seed and a bound that you justify), whole fish, no constant added again.
6. The objective is the sum of its terms; each term alone.
7. **Deliberate breaks:** for each output, at least one error put into your stand-in, which a test must notice. Keep the list in your report file.

If the specification does not say what a value should be, do not choose: list the question with your reading, and leave the test out or mark it. Report file: `spec-tests-report.md` in this folder (s1b), with the list of tests, the breaks and the questions. No extended suite.
