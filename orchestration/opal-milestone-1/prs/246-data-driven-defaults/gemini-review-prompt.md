You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-246 && cd opal-review-246
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 246-data-driven-defaults
  git diff origin/dev...fork/246-data-driven-defaults     # issue #246: five commits on dev 11d5520 (head 3335003, or later)
  git checkout fork/246-data-driven-defaults
Read the diff in full: R/config-biology.R, R/config-defaults.R, R/opal-data-weights.R, R/config-parameters.R, R/opal-config.R, the verbs form() and weights(), and their tests. Also read dev/CONFIG-SPEC.md §5.2, 5.5, 5.9, 5.10, 6.1, 6.2, 9.2, 9.3 and 11, and dev/DESIGN.md §2 and §5-7, as changed on the branch. If R is available, run devtools::test() with NOT_CRAN=true and reproduce any claim you make.

What the PR does: opal_config(data, biology = biology(...)) builds a complete starting configuration from the observations plus a few biological inputs. biology() collects growth, M, maturity, length-weight, steepness and sigma_R. Rules fill the gaps, and each one is announced by a message with an id. Values derived from the data: B0 from catch, selectivity starts from pooled compositions, catchability from the index's geometric mean. The default preset gets default priors and Dirichlet-multinomial compositions. The new opal_data_weights(fit) reports each likelihood component's and each fleet's share of the objective, input and effective sample sizes, and theta. Every default is written as table rows (invariant 10). There is no engine change.

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them):
1. Default preset: every length and weight composition uses the Dirichlet-multinomial (linear, opal 0.2.0's), with log theta estimated per fleet from theta = 1.
2. One rule: under the default preset every composition dispersion row, plain Dirichlet and Dirichlet-multinomial alike, is estimated with the default prior (normal(0, 2) on log theta), whether opal_config() or weights() writes it. Under the legacy preset it is fixed at 1 with no prior, as in 0.2.0's get_map().
3. weights() writes only the rows it adds. An existing dispersion row, including a user's parameter_values() edit, is kept.
4. Default priors (default preset only): 0.2.0's prior types and SDs, centred on the starting values. Densities apply on the estimation scale with no Jacobian. Under the legacy preset there are no default priors, and default rows have origin "preset".
5. B0 is the spawning output of an unfished population whose total biomass is 20 times the largest annual catch. Without positive catch, B0 starts at 1 with no prior and a message says so.
6. Catchability starts are in today's centred unit. A separate PR (#285) makes the stored unit uncentred q, and whichever lands second adapts.
7. Under preset = "legacy", nothing here may change #242's guarantees: for the four bundled models, opal_from_legacy() and the adapter round trips stay identical().
8. The acceptance fits (PR text table) are expected outcomes, including WCPO bigeye run B failing a genuine harvest-penalty check.

Already found and fixed (do not repeat):
- opal_data_weights() ignoring lambdas and the initial-recruitment term;
- weights() with the same distribution resetting a user's estimate edit;
- a raw R error from opal_data_weights() on random-effect fits;
- the objective-guard test;
- growth-SD and cessation start rules (M1, M2);
- selectivity rows written without biology;
- form() and weights() writing priors different from opal_config()'s.

Known nits, held for a cleanup PR (do not repeat):
- stale "dispersion rows not written by default" roxygen text in R/config-parameters.R;
- no test of opal_data_weights()'s non-finite guard;
- message noise in tests;
- intermediate commits that are not self-consistent.

Review areas (examples, not a checklist):
1. Bugs: one fleet, one index, no compositions, weight compositions only, catch in numbers, no catch, n_season > 1, a vector-at-age input that does not match n_age, maturity by length vs age, cessation growth, random effects and phases in opal_data_weights().
2. Consistency: message ids and spec §9 text against the code; biology() argument checks against opal_config() and the verbs; one rule for each default, used the same way by opal_config(), form() and weights().
3. Downstream: the legacy preset, the verbs (#244), print(), vignettes and data-raw that call opal_config(); nothing in the 0.2.0 fit path changes.
4. Tests: each new test fails when its code is changed; no weakened assertions, leaks or new skips.
5. Forward compatibility (design questions, never blocking): the form registry, phased random effects, more than 6 selectivity parameters (splines), the saturating Dirichlet-multinomial reserved for #243, and the uncentred q of #285.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
