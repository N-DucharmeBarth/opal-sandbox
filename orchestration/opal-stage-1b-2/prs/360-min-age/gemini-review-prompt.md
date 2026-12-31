You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-360 && cd opal-review-360
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-360-min-age
  git checkout --detach 991d1649
  git diff 925b6f48...991d1649     # the change
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/DESIGN.md sections 2 and 5 to 8, in dev/ENGINE-SPEC.md rules R43 and section 3.1, and in dev/CONFIG-SPEC.md sections 5.2, 5.3, 5.12 and 8. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "min-age|default-fecundity|growth|setup-catalogue|opal-legacy")'
and reproduce any claim you make.

What the branch does: (1) #360: `opal_config(min_age = 0)` makes the first age class age 0; the default stays one step. (2) #435: the default fecundity (the weight of the fish) has no value in the table (NA) and is calculated by `opal_setup()`. (3) Under the default preset the CV of length outside the two reference ages of growth is that of the nearest one.

Intended (report code that does not do this, not the decision itself):
1. A model with `min_age = 0` equals one with `min_age = dt` whose ages are all one step higher: growth and its reference ages, `growth_t50`, `growth_age_offset`, K multipliers, vectors at age, selectivity at age, names, tables. One exception: `growth_plus_group = "ss3_approximation"`.
2. `min_age = 0` runs on the new engine only; `opal_setup()` says so for the engine of 0.2.0.
3. A model imported with `opal_from_legacy()` keeps its growth, counted from one step, on both engines; the setting `growth_first_age` holds that, and a message comes whenever the ages shown start elsewhere, until the user has given both reference ages.
4. The default fecundity follows growth, length-weight, `length_grid_tails`, plus group and K multipliers however they are changed; one that was given, edited or imported never changes. With as many length bins as ages it is that of the starting growth.
5. The CV rule is that of Stock Synthesis (below the first reference age its CV, from the second on that of the second), decided by the project lead; for estimated CVs, all forms of growth, on both engines. The legacy preset, and so every import, keeps the straight line, with a warning when an SD is not above 0. `get_sd_at_age()` with `A1` and `A2` follows the new rule.
6. Mean lengths or SDs at age that are not above 0 at the starting values are an error under the default preset and a warning under the legacy preset.
7. For existing imported models the inputs of both engines do not change, to the last bit.

Known, no need to report: the bundled Opakapaka example is one year ahead in growth and gives the message of point 3 (corrected in #433); `opal_config()` can find a useless start for cessation growth.

Look for (examples, not a checklist):
- an age that does not follow `min_age`: annual, half-year and quarterly steps, outputs, estimates by name, `init_from()`, plots, compositions by age, plus group;
- a fecundity that is out of date, or lost: verbs in any order, direct edits, copies, saved configurations, some elements given and others not;
- the CV rule applied where it should not be or missing where it should: reference ages at, below or beyond the classes, K multipliers, several versions of growth, a data list used directly;
- any change for an existing model on either engine;
- messages that are false, that do not end, or whose call does not work when copied;
- code that could be simpler without another result;
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
