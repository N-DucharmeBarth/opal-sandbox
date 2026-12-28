# Review of the pre-release 0.2.9001

Branch `pre-release-0.2.9001` at 991b2828, base 4a95fe00, compared with v0.2.4 (both installed in own libraries). 2026-12-25.

**Verdict: go after the text fixes S1 to S6.** Nothing blocking. No change in `R/` is needed for this pre-release.

## Should fix (text)

**S1. Random effects on the yellowfin model need more than 14 GB of memory, and no user text says so.** `vignettes/io-yft-new-interface.qmd` says that random effects on the whole deviation vector run. With the configuration of the NEWS example's first step and `random = TRUE` on the 256 deviations, `opal_build()` stopped at a 14 GB limit with "Taping the Hessian of the random effects failed" (an earlier run without the limit was killed for lack of memory). With the TMB option that PR 408's script uses, it was built with a peak of 1.4 GB in about 2.5 minutes. NEWS, "Known problems", and the same in the article:

> - Models with many random effects, such as 256 quarterly recruitment deviations, can need more than 14 GB of memory. Run `TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")` after `library(opal)`; the yellowfin model then needs about 1.5 GB.

**S2. NEWS, "Outputs and plots": the dotted line is not the mean.** It is the unfished recruitment `R0` (`R/plots.R` line 740; it was dashed in 0.2.4).

> recruitment is a solid line, with the unfished recruitment dotted (#342).

**S3. NEWS, "Not available yet": recruitment is missing, and some smaller items.** `opal_setup()` refuses recruitment deviations by year in a seasonal model, and recruitment with a delay ("until stage 7"). Many users will try the first. Also refused and not listed: length and age selectivity together for one fleet (seen in the code only), analytic catchability, a choice of outputs. Every item that is listed is really refused.

> - recruitment other than in every time step, for example one deviation for each year in a quarterly model;
> - length and age selectivity together for one fleet, catchability calculated analytically, and a choice of outputs;

**S4. `vignettes/quickstart.qmd`, "Sample and update", contradicts the first known problem.** It says that the sampler "uses the stored point" and "honours parameter bounds". With bounds the chains do not start there (#406, measured below). Add after that sentence:

> When the object has bounds, which is the default, the chains can start far from the stored point (#406); NEWS gives a way round.

`?opal_mcmc` (`init = "auto"` "uses the fitted point") and the README section "Sampling, saving, and updating" have the same gap. The help page can wait if `R/` is to stay untouched.

**S5. `vignettes/quickstart.qmd`, last paragraph.** The yellowfin article does not "reproduce a model that exists in the 0.2.0 form"; it says so itself and points to the developer article.

> walks through it from the defaults and then refines it towards a model fitted with 0.2.0.

**S6. `vignettes/io-yft-new-interface.qmd`, table "What stage 1a runs".**

- "a year starting after January with annual data": wrong, as known. Annual data with a start in April and in October were set up and built; the catch is split by month, with a warning for the incomplete first and last year. Delete it.
- "Catch-weighted composition forms": accepted and built when catch and observations are at the start of the step, where the forms are the same. Write "Catch-weighted composition forms together with other timing".

## Later (small)

- **NEWS, #406 way round.** It works as printed. `free` holds the samples but no fit ("Fit check: not run"). Add: "Keep `fit`: `free` holds the samples, not the fit."
- **NEWS, unknown `model`.** 0.2.4 ignored such a name, so it may have been used as a label. Add: "To label a model use `metadata = list(label = )`."
- **NEWS example.** `opal_estimates(fit)` prints 312 rows of 20 columns. Use `head(opal_estimates(fit))`. The whole script took 3 min 24 s here, with some extra printing; "a few minutes" is safer than "about two minutes".
- **NEWS, length grid, "always uses that grid".** One rare case is left: only `len_mid` is missing and `n_len` is text or does not fit the edges. The branch then reads `len_mid` from the workspace without a word (likelihood 129.335 instead of 129.364 in the example); 0.2.4 warns. This is `issue-draft-len-mid-workspace.md`. It is a wrong result without a message, so post the issue and fix it before 0.3.0.
- **False warning, code.** `opal_mcmc()` on the NEWS example warns "Likelihood/prior lambdas other than 1 temper the posterior", though all weights are at their defaults. `fishing_trol_2` has no compositions, so its unused `log_lf_tau` prior has lambda 0, and `.opal_lambda_tempered()` counts it. Any default configuration with a fleet without compositions would show it. Worth an issue.
- **README, "`dev` (the development version, currently the pre-release 0.2.9001)".** Untrue after the next merge into `dev`. Unless `dev` gets another number, `packageVersion("opal")` cannot tell a later `@dev` from the pre-release, although the README asks users to record it. Write "`dev` (the development version; the latest pre-release from it is 0.2.9001)", and decide the number `dev` has after the tag. DESIGN.md and CONTRIBUTING.md leave that open.
- **Release script.** (a) In a Codespace the automatic `GITHUB_TOKEN` hides the login, and `gh auth switch` does not help. Add to the message: "In a Codespace first run: unset GITHUB_TOKEN". (b) `prepare` does not notice placeholders left in `pr-draft.md` (`@ARTICLE@` and `@VERIFICATION@` are there now). Add a check such as `! grep -q '@[A-Z]*@' pr-$V.md`. (c) `pr-draft.md` must be pushed to the sandbox branch `claude/opal-0.2.4-orchestrator` first, because the script reads it from there.

## 1. NEWS against the code

**Comparison by script, v0.2.4 against the branch.** No export and no S3 method was removed. Changed arguments: `labels`, `relative`, `colours` (`plot_cpue`), `labels`, `colours` (`plot_recruitment`), `colours` (`plot_biomass_spawning`), and the text defaults of `prep_lf_data()` and `prep_wf_data()`. Changed data: only `opal_baseline*`. I ran about 90 calls on both versions (example inputs and quick start: fit, check, compare, multistart, jitter, profile, grid, OSA, MSY, projection, all `plot_*()`, `get_*()`, `prep_lf_data()`, save and read) and compared columns, printed text, warnings and errors. Every difference is in NEWS, except two extra fields in the `summary()` object (`at_bounds_labelled`, `failed_on`), which need no entry.

**"The same inputs give the same fit": right.** Optimiser results of the example and the quick start, and the full report of the quick start, are identical to the last digit.

**"Each version reads fits that the other saved": right, both ways.** Tried: quick start, the bundled bigeye model of each version, and legacy `save_opal_fit()` files. From the branch to 0.2.4 also `io_yft_data` and the configured model of the NEWS example. Read, rebuild, check, report, plots and refit work; the objective differs by 0. Legacy files from 0.2.9001 give a version warning in 0.2.4. `wcpo_bet_*` could not be fitted from its lists alone in either version (not finite at the start), so no saved fit of it was tried; its data are identical.

**Refusals, run on both versions.** As NEWS says: no grid (0.2.4 refuses too, but not with the variables in the workspace), long `log_cpue_q`, `makeadfun_args` twice, unknown `model`, `upper` in another order, unknown `lf_switch` and `do_rec_bias_ramp`, one selectivity form for several fisheries. In 0.2.4, `upper` in another order built without a word when all limits were wide. Stored `-Inf` catch was run in the review of the merge, not again; `wf_switch` was not run.

**Bigeye model: right.** 294 parameters, objective 4087.164, passes `opal_check()` with three selectivity parameters at bounds, so `opal_estimates()` gives no standard errors for it. The bounds differ if you build from the lists, and agree after the `opal_update()` in NEWS.

**Example as printed: runs, fit check passed**, 312 parameters, all standard errors given.

**#406.** Log posterior of the first draws, against the objective at the fit:

| Model | Objective | With bounds | With the way round |
| --- | --- | --- | --- |
| Yellowfin (NEWS example), 1 chain, 20 + 10 iterations | 12404 | -108286 | -12514 |
| Quick start, 2 chains, 150 + 50 iterations | 1832 | -8514 and -7261 | -1865 and -1873 |

So the problem is real, and the way round starts at the fitted values and needs no further step. These runs are far too short to converge, and all failed the MCMC check.

**Other statements tried and right:** `opal_from_legacy()` gives the same objective, and `init_from()` starts at the objective of the fit (differences 0); `opal_catchability()` and `opal_data_weights()` with a data list; the refusal of random effects by `opal_data_weights()`; no mix of configured and data-list models in one plot; the start error; `plot_hrate()` and `plot_initial_numbers()` fail on 0.2.4 for the quick start and work here; the type names of `convert_rtmb_selex_to_ss3()`; the deprecation warnings.

## 2. "Not available yet"

About 45 requests were given to `opal_setup()`. See S3. Accepted and built: catchability blocks, `double_richards`, Dirichlet, age selectivity alone, Richards growth, deviations of the initial numbers.

## 3. README, DESCRIPTION, workflow, site

README.md is exactly what README.Rmd gives. DESCRIPTION is right. The `release` trigger is gone, and the site is still built by pushes to `main` and `dev`; its mode comes from the branch, not from the version. No help page or article needs the new version. The remaining points are above.

## 4. Release script

Read in full, and the dry run with the stand-in was run (never against GitHub): all 19 cases end as they should, also when steps are repeated, the login is wrong, the head has moved, checks are red, the version is wrong or the notes are incomplete.

## 5. Articles

Read: `io-yft-new-interface`, `quickstart`, `assessment-tools`, and most of `io-yft-ss3-comparison`. Searched for outdated statements only: `seasonal-cpue-impact`, `projections`, `phased-estimation`, `opakapaka-fit-review`. Findings: S1, S4, S5, S6.

## Not checked

- Rendering of the articles and of the site; the full test suite; `R CMD check`.
- The script under Windows Git Bash, and with the real `gh`.
- MCMC long enough to converge; the way round with random effects.
- The numbers in PR 408's article (its text was read in part; it does compare the three kinds of fit, as NEWS says).
- Projections, `opal_grid_mcmc()` and posterior functions with real samples on both versions; plots were compared by their data and for four functions by eye.
- The new OSA behaviour with random effects, reviewed earlier.
