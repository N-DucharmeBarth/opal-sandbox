You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-244 && cd opal-review-244
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 244-verbs
  git diff origin/dev...fork/244-verbs     # issue #244, PR 282: five commits on dev 3efc6f8 (head cf7ae9d, or later)
  git checkout fork/244-verbs
Read the diff in full, plus dev/CONFIG-SPEC.md §5 (tables), §6.2 (verbs) and §9.3 (messages) and dev/DESIGN.md §2, §5-7, §11 as changed on the branch. If R is available, run devtools::test(filter = "opal-verbs|opal-config") and reproduce any claim you make.

Also already fixed (do not repeat): five Copilot comments (form() on a mirrored age version leaving the other fleet with two active components; double-normal slots 5-6 starting outside their bounds; same-form reset keeping form-specific rows; version-blind input lookup for derived starts; partition() name collisions) and two further review rounds (by_mirror() one-component rule; same-form reset keeping rows without a derivable default; CONFIG-SPEC §9.5 stage row for fixed length selectivity). Since 87abef3 the vary() patterns are named by_blocks()/by_seasons()/by_devs()/by_mirror()/by_partitions() and selectivity_at_length exists (project lead's decisions).

Already found by a pre-PR review and fixed in 2ee7308 (do not repeat; do check sibling code for the same kind of bug): timing() on catch duplicating split rows when called twice; form() on one selectivity component switching off the other component of a version shared with a mirrored fleet; fixed-effect deviation SDs estimated; missing verb-equals-direct-edit tests (blocks, partitions, devs, process_error, double Richards, growth, initial_state deviations, index timing steps); setting() refusing an unset n_age; move() after vary() on movement; dispersion-row placement; vary() over an existing pattern; summary() counting random effects.

What the PR does: the configuration verbs: timing(), recruitment(), spawning(), form(), vary() with blocks()/seasons()/devs()/mirror()/partitions(), process_error(), initial_state(), partition(), move(), weights() (opal_config method), priors(), parameter_values(), setting() (setter and getter) and summary.opal_config(). Each takes and returns an opal_config, holds no state and only writes configuration-table rows.

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them):
1. Every verb is a wrapper: the same configuration must be reachable by a direct table edit, and a test shows identical() results for each verb. Rows a verb writes get origin = "user"; rows are placed by the one rule in §6.2.
2. Options the stage 1a engine cannot run are written as rows; opal_setup() (#243, not merged) rejects them later. Verbs do not reject them unless the spec says so.
3. form() replaces a version's parameter rows with the form's defaults (start values 0; estimated slots: logistic 1-2, double normal 1-4, double Richards 1, 2, 4, 5). In stage 1a a fleet has one active selectivity component, so setting one component sets the other to "none". Calling form() with the current form resets the rows (with a message).
4. vary() version names: blocks "{version}_{first year}", seasons "{version}_s{k}", partitions "{version}_{group}"; one version_map row per step or group; a replaced version is removed unless another target maps to it.
5. Deviations (devs(), process_error()): one deviation per version and step; SD row init 0.2, estimated only for random effects.
6. Calendar, age and grid settings (dt, first_year, last_year, year_start_month, n_age, min_age, length_bin_*, weight_bin_*) and preset are read-only once set; setting() refuses them with a message to rebuild.
7. weights() with a Dirichlet distribution adds the composition_dispersion row (theta fixed at 1, as 0.2.0); multinomial removes it.
8. Known follow-ups, not in this PR: recruitment deviation rows keyed by pool; move() keyed by area name rather than position.

Review areas (examples, not a checklist):
1. Bugs: verbs applied twice or in different orders; mirrored, varied and multi-version targets; NA and empty inputs; vectors per matched row in priors()/parameter_values(); unknown names; one fleet, one season, no indices or compositions.
2. Consistency: spec §6.2/§9.3 text vs code (arguments, rows, ids, messages); argument names and defaults across verbs; error style.
3. Downstream: nothing in the 0.2.0 fit path changes; opal_config() output unchanged when no verb is called; .opal_check_structure() and the settings check accept every verb's output.
4. Tests: each test fails when its code is changed (try mutants); no weakened assertions or leaks.
5. Forward compatibility (design questions, never blocking): partitions, several spawning pools, areas and movement, time-varying selectivity at stage 5.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
