You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-302 && cd opal-review-302
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-302-catchability-unit 301-rdev-est
  git checkout --detach 9c4168d6
  git diff 4baf5353 9c4168d6     # the change; 4baf5353 is pull request 440, not under review
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/DESIGN.md sections 2 and 5 to 8, dev/ENGINE-SPEC.md section 8 (with 6 for the index and 9.1, 9.2), and dev/CONFIG-SPEC.md sections 5.2 and 5.12. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "catchability|setup-catalogue|engine-walk|compare|init-from|names-v7")'
and reproduce any claim you make.

What the branch does (issue #302): the setting `catchability_unit`. Under `"centred"` (as in opal 0.2.0) q is relative to the mean of the index's predictions. Under `"uncentred"` the index is q times what it sees. With starts, bounds, prior, conversion by `setting()`, `config_format` 3, `opal_catchability()` on the new engine and messages.

Intended (report code that does not do this, not the decision itself):
1. Both presets keep `"centred"` for now. Existing models, imports and stored fits give the same results on both engines, to the last bit. A stored configuration always stays centred.
2. `"uncentred"` runs on the new engine only; the engine of 0.2.0 refuses it and says so.
3. Both units are the same model at the same estimates (less the prior on q); `setting()` converts starts, bounds and prior, in both directions. A fixed q is refused; a shared one is converted at the mean.
4. The default start of the uncentred q comes from the unfished stock; bounds 0.001 to 1000 times the start; default prior lognormal with SD 5, decided by the project lead. A user's own prior keeps its SD.
5. Hyperstability omega under `"uncentred"` works relative to the unfished stock: log pred = log q + log V0 + omega log(V / V0), with one constant V0 for each index (unfished equilibrium, selectivity and weight of the first record in use). Decided by the project lead, on the condition that the estimated results do not change. With omega 1 it is q V to the last bit.
6. One q for an index in weight and one in numbers is an error under `"uncentred"`.

Known, no need to report: with a q that is fixed or shared, omega other than 1 depends on the reference; a fit can end in another optimum from the default start in either unit; Stock Synthesis has no reference stock in its power function.

Look for (examples, not a checklist):
- a conversion that changes the model or loses something: several indices, blocks, shared labels, creep, extra SD, index in numbers, unused rows, one observation, steps within a year, partitions;
- a default prior or bound taken for a user's, or the other way round;
- a start, bound or prior that is out of date after an edit, `init_from()`, `form()`, `vary()` or `opal_update()`, without a message;
- V0 with the wrong record, unit, selectivity or weight;
- any change for a model that stays centred;
- messages that are false or whose call does not work when copied; help that an assessment scientist would misread: what q means, when to switch;
- code that could be simpler without another result;
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
