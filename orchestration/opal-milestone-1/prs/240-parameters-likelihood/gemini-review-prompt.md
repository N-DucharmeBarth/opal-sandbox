You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-240 && cd opal-review-240
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 240-parameters-likelihood
  git diff origin/dev...fork/240-parameters-likelihood     # the change (3 commits, head 8f95028, base 64f8e09)
  git checkout fork/240-parameters-likelihood
Read the diff in full, plus dev/CONFIG-SPEC.md §5.2, §5.9, §5.10, §5.12, §7.2, §8.3, §9, §10 and dev/DESIGN.md §5-7, §9 as changed on the branch. If R is available, run devtools::test(filter = "opal-config|config-parameters|config-likelihood") and reproduce any claim you make.

What the PR does: issue #240. opal_config() now writes the `parameters`, `likelihood` and `phases` configuration tables with defaults (R/config-parameters.R, R/config-likelihood.R), and provides internal converters between table units and the engine scale (a registry of parameters per spec §5.12: engine name, transform, time scaling, bounds; prior conversion) for the later adapter (#242) and setup (#243). A test helper converts each bundled 0.2.0 model (parameters, map, bounds, priors, lambdas) into rows and back.

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them):
1. opal_config() writes only rows whose defaults come from the data's structure: per index catchability (estimated) and the index observation terms (index_creep 0, index_extra_sd 0, index_hyperstability 1, fixed; quantity index_observation, unversioned, target = index name); per step recruitment deviations (0, estimated, -5 to 5) and bias adjustment (1, fixed). Biology, growth, stock-recruit and selectivity parameters come later (#246); initial state from a verb (#244).
2. Composition dispersion rows are written only when a Dirichlet-type distribution needs them (none under the default multinomial).
3. Likelihood rows keyed by (component, target, group), group "all", so partitions need no layout change; min_size/max_size NA mean the grid ends.
4. Every row has an `origin` column ("default", "data", "preset", "user").
5. No default priors in the default preset (0.2.0's get_priors() stays with the legacy preset).
6. The Baranov setting is named catch_newton_steps (opal_fit(newton_steps) is a different, released argument).
7. Map levels rebuild in numeric order when every label is a whole number, else first appearance (spec §8.3), reproducing all bundled maps.
8. Condition ids marked "from stage n" in spec §9 cannot fire on today's engine and are exempt from the every-message-tested rule.

Review areas (examples, not a checklist):
1. Bugs: unit and time-step scaling (dt = 1 vs 0.25), transforms and bounds at the engine scale (log parameters at 0 or infinite bounds), prior conversion for every prior type and transform, vector inputs, zero-row tables, one fleet or index.
2. Consistency: the registry against get_bounds(), get_priors() and the engine's parameter names; spec text vs code.
3. Downstream: nothing in the 0.2.0 fit path should change; opal_config() objects round-trip; interaction with the parallel #241 (structure tables) which edits the same opal_config() function.
4. Tests: each test fails when the code it covers is changed (try mutants); no weakened assertions or leaks.
5. Forward compatibility (design questions, never blocking): sex/area-specific rows, versioned quantities, later engines.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
