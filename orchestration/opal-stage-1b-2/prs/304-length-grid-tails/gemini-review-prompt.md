You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-304 && cd opal-review-304
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-304-length-grid-tails
  git checkout --detach fda19068
  git diff c8b95748...fda19068     # the change
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it (R/engine-curves.R, R/opal-config.R, R/opal-names.R, R/opal-setup.R, R/opal-verbs.R), and section 9.1 of dev/ENGINE-SPEC.md. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "length-grid-tails|length-within-age|engine-curves|setup-catalogue|config-summary")'
and reproduce any claim you make.

What the branch does (issue #304): lengths at age are normally distributed, so some fish of an age are shorter than the first length bin or longer than the last. The new setting `length_grid_tails` says what becomes of them: `"renormalise"` (as opal 0.2.0: each age is cut at the bins and rescaled to 1) or `"accumulate"` (as Stock Synthesis: they count in the first and last bin). `setting(cfg, "length_grid_tails", "accumulate")`, then `opal_setup(cfg, engine = "event_walk")`.

Intended (report code that does not do this, not the decision itself):
1. Both presets give `"renormalise"` for now, and nothing changes for a model that does not set it, to the last bit. The project lead decided that the default preset gets `"accumulate"` when the new engine becomes the default, and that both values stay available.
2. The old engine (0.2.0) does not run `"accumulate"`: setup stops and names the new engine.
3. A fish counted in an end bin has the weight, maturity and selectivity of the middle of that bin, as in Stock Synthesis.
4. No message for a grid that starts too high: the two values hardly differ there.
5. A default fecundity at age (written by `opal_config()` when a model has as many length bins as ages) is calculated again by `setting()`; one that the user gave or edited stays. After a direct edit of `cfg$settings`, `opal_setup()` says that it is out of date.
6. An object of the new engine saved before this change stops with an error that says how to set it up again.

Look for (examples, not a checklist):
- a place that uses length at age and does not follow the setting, or follows it by another rule than the rest: selectivity, selected weight, weight, maturity, spawning potential and natural mortality at length, length and weight compositions, the start of B0, several growth versions or partitions, estimated growth;
- wrong values, or a jump, NaN or wrong gradient, when nearly all fish of an age lie beyond one end, with uneven bins, one bin, or a very small or large SD;
- a fecundity that is recalculated though it is the user's, or left on the old rule without a message;
- messages that are false, missing, come for a sound model, or whose printed call does not work as copied;
- `"accumulate"` reaching the old engine, an import or a saved configuration without a word;
- tests that would pass with the code they test reverted or changed, and existing tests that the branch loosened.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
