You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-301i && cd opal-review-301i
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-301-import 301-profiles-grid-mcmc
  git checkout --detach 67ff9d03
  git diff f45de1b1 67ff9d03     # the change; f45de1b1 is another pull request, not under review
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus in dev/ENGINE-SPEC.md sections 5 to 8 with rules R54 and R58, and the table of messages in dev/CONFIG-SPEC.md. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "messages-v7|setup-catalogue|engine-walk|make-tape|opal-legacy")'
and reproduce any claim you make.

What the branch does (last part of issue #301): `opal_from_legacy()` and `opal_setup()` say what they left unsaid, and refuse one wrong model.

Intended (report code that does not do this, not the decision itself):
1. No model that ran gives other results, on either engine.
2. `opal_from_legacy()` names catches below 0, which it leaves out (`legacy_catch_negative`), and an index with creep whose rows are not in order of time, where the two engines differ (`legacy_creep_order`).
3. On the new engine under the default preset, a prior on recruitment or initial deviations that are random effects is an error (`setup_prior_random`), but only when these deviations have a density of their own (their weight is not 0). Other random effects may have a prior.
4. With weight at age only and selectivity at length, a message says that the selected fish of an age get the mean weight of the age (`setup_weight_of_selected`), only where the fleet's selection changes the mean length of a class by more than 1%.
5. A message says how much spawning output of the youngest age class is left out; set-up stops when no other class spawns.
6. Weight samples that are not used need no length-weight relationship.
7. For models without random effects the engine of 0.2.0 gives RTMB `random = NULL` instead of an empty vector: same results, no second tape.

Known, no need to report: the bundled `wcpo_bet` has a catch of -1 and gives the message of point 2; handlers for the engine of 0.2.0 stay until it is removed.

Look for (examples, not a checklist):
- a sound model that is refused, or gets a false message: held and shared deviations, several fleets, versions and partitions, both presets, imports;
- a wrong model that still passes without a word;
- any difference on the engine of 0.2.0 from point 7: `makeadfun_args`, multistart, MCMC, stored objects;
- messages that are false or whose call does not work when copied;
- code that could be simpler without another result;
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
