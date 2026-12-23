You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request: the branch 369-dm-rounding-message of N-DucharmeBarth/opal, opened against N-DucharmeBarth-NOAA/opal `dev`. Report only; do not change the branch.

Setup (in a terminal). Use R 4.6.2 (the version opal's CI and the sandbox use).
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-369 && cd opal-review-369
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 369-dm-rounding-message
  git diff origin/dev...fork/369-dm-rounding-message     # the change (head 21607e32, base 1e212697)
  git checkout fork/369-dm-rounding-message
Read the diff in full and the code around it, plus dev/DESIGN.md §2 and §5-7 and dev/CONFIG-SPEC.md. Read the PR description on GitHub only after you have written your own findings. If R is available, run devtools::test(filter = "dm-rounding|setup-start-messages|prep-lf|prep-wf|composition-schemes|opal-legacy|opal-setup-catalogue"), and reproduce any claim you make.

What the PR does: issue #369. The Dirichlet-multinomial likelihood reads compositions as whole counts, made by rounding each sample's size and proportions. In small samples this empties bins that hold fish, so the fitted distribution can be too narrow, and a sample whose size rounds to 0 is left out. The PR adds one message per component (lengths, weights) that names the affected fleets and the ways out. It comes from opal_setup(), and from prep_lf_data() and prep_wf_data() when they are called directly.

Intended design decisions (do not report them as bugs, but do report code that does not implement them):
1. No result changes: data list, objective, gradient and stored values are as before. Nothing that prepares, builds, fits or loads today may stop: where a data list lacks the fields the check needs, there is no message.
2. A fleet is named when the median over its fitted samples of the share of a sample's fish in emptied bins is above 5%, or when a sample's size rounds to 0. The 5% limit is the project lead's decision; evidence that it misleads is welcome as a design question.
3. The share is measured on the bins the likelihood reads (tails pooled, native bins where the model uses them), with `addtocomp` taken out again.
4. A fleet with use = TRUE and lambda 0 is still named, as for the package's other messages.
5. The message says only what applies, and every call it prints runs as printed and does what the message says.
6. No message for the multinomial or the Dirichlet, or from opal_obj() on a data list whose switch was changed by hand.
7. Project principle: statistical correctness overrides computational gains unless explicitly over-ruled. Report any approximation the PR does not state.

Review areas (examples, not a checklist): other ways data reach the check (legacy imports, data lists from older versions, edited imports, opal_from_fit(), init_from(), opal_update()); shape and size edge cases (one fleet, one sample, one bin, no composition data, a removed fleet, several seasons, two bin schemes, very large and very small sizes, NA); fleet names with quotes, spaces or backslashes; tests that skip in a plain local run or on CRAN, or that would still pass if the change were reverted; documentation and NEWS against behaviour. Specific to this PR:
- the share lost, by your own calculation from the raw data;
- whether each way out helps: sample sizes and var_adjust, freeing theta where it is fixed, combining bins, the multinomial;
- the message given twice, missing, or given when it should not be;
- the tryCatch() around the check: does it hide a case where the message is due?

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
