You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-301n && cd opal-review-301n
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-301-names
  git checkout --detach 07e09f3d
  git diff c8b95748...07e09f3d     # the change
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/DESIGN.md sections 2, 6 and 7, in dev/ENGINE-SPEC.md rules R5, R33, R49, R51 and R59 to R61, and dev/CONFIG-SPEC.md section 5.12a. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "names-v7|compare-v7|opal-compare|spec-301-estimates|spec-379|opal-gate")'
and reproduce any claim you make.

What the branch does (fourth step of issue #301): for a model set up with `opal_setup(cfg, engine = "event_walk")`, four more functions work: `opal_estimates()` (estimates by the names of the configuration), `opal_data_weights()`, `opal_compare()` (also between the two engines) and `init_from()` (start values from a fit).

Intended (report code that does not do this, not the decision itself):
1. The default stays the engine of 0.2.0, and no result changes there. Exceptions: `init_from()` places values by name, no longer by position, when the configuration's fleets, years or length bins are not those of the fit; a message names fixed values that it replaces; estimates at a bound are named by their label.
2. `opal_compare()`, when a fit of the new engine is among the fits: the difference of the objective (`delta`) is given without a note when nothing that enters the objective differs; with a note that names it when catches, a fixed `sigma_r`, the bias adjustment, priors, weights, sample sizes, SDs, the number of deviations or the rule of the penalty differ; it is NA, with the reason, when the observations, their distribution, the form or size of its constant, or the random effects differ. Decided by the project lead.
3. The Dirichlet-multinomial of 0.2.0 and of the legacy preset has whole fish only, so at another sample size proportions that differ by no more than the rounding count as the same; the note then says that the observations may differ within that rounding.
4. The two engines are expected to agree only with the legacy preset.
5. `init_from()` stops for a bare parameter list of a fit of the new engine; it does not take over that fit's bias adjustment, and says so (#373).
6. The engine's own name `rdev_y` becomes `rdev_est` in the next pull request; `.opal_former_names` is for that and is empty now.

Known, no need to report: the mark that recognises such a list is lost by `[`, `c()` and `lapply()`; `init_from()` can write a start value outside the bounds of the configuration, where `opal_setup()` then stops; setup refuses partitions and several versions over time until later steps.

Look for (examples, not a checklist):
- an estimate, standard error, bound, unit or data weight under the wrong name, or on the wrong scale: names that contain each other or `:` and `[`, rows in another order, shared and fixed values, reference ages, several steps a year, random effects;
- a comparison that gives a number without a note although something differs, a note that is false, or NA for fits of the same data; a missing quantity shown as 0;
- a start value in the wrong row, or lost, without a message; both engines, both ways;
- any other difference with the default engine before and after the branch, stored fits included;
- messages that are false or whose call does not work when copied;
- code that could be simpler without another result (the branch adds about 1,200 lines to R/);
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
