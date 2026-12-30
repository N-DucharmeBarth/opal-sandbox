You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-427 && cd opal-review-427
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-427-setup-gaps
  git checkout --detach 2650f012
  git diff 2085bf64...2650f012     # the change
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it (R/opal-setup.R, R/opal-structure.R), plus the rows of dev/CONFIG-SPEC.md that the branch changes. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "opal-setup|opal-structure|start-messages|engine-messages|informing|369")'
and reproduce any claim you make.

What the branch does (issue #427): `opal_setup()` checks a model configuration (tables made by opal's functions, or edited by hand) and turns it into engine inputs. The branch closes six gaps: mistakes that passed or ended in a plain R error.

Intended (report code that does not do this, not the decision itself):
1. A fleet fitted with a Dirichlet or Dirichlet-multinomial needs its theta row (error `setup_dispersion_missing`, also for imports of 0.2.0 inputs without `log_lf_tau` or `log_wf_tau`). Before, theta was 1 without a word.
2. At weight 0 no row is needed. With `engine = "0.2.0"` a message says so, because `opal_update()` can raise the weight later.
3. Refused as well: a version on a parameter without versions; a fleet or index parameter without a target; two `timing` rows with one key; `length_weight_a` or `length_weight_b` of 0 or below, also where weight does not enter the fit; names that are not valid text in the session's encoding, also where a small model would have run.
4. Observed composition bins narrower than the model's give one message on both engines, for fitted fleets only. 0.2.0's own warning then never comes from `opal_setup()`, but still from `prep_lf_data()` and `prep_wf_data()`.
5. A sound configuration gives the same data and inputs as before.

Look for (examples, not a checklist):
- a sound configuration that is newly refused: seasons, pulses of catch, movement, several samples, fleets that are not used, imports, saved configurations, tables from CSV files or tibbles;
- a mistake of these kinds that still passes, is reported twice, or hides another problem;
- printed commands that do not work as copied, or change more than they say (other fleets' rows, start values, bounds, priors, weights);
- messages that are false, missing, or different between the engines;
- tests that would pass with the code they test reverted or changed, and existing tests that the branch loosened.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
