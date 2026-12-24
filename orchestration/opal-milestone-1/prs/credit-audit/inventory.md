# Credit inventory, opal `dev` 59bd47ab (2026-12-24)

For proposing the scope of a credit audit; not the audit. Covers `R/`, `man/` (generated from `R/`), `vignettes/`, `dev/`, `inst/`. Read by search and by reading the parts that looked borrowed, not line by line.

**Rule applied.** "Credited" means the help, a code comment or `dev/DESIGN.md` names the source; where only `dev/ENGINE-SPEC.md` section 14 does, the row says so and counts as not credited. `.github/CONTRIBUTING.md` ("Credit for borrowed work") asks for more than "credited" here: repository, file and version for code; `@references` for equations.

**Code** column: *followed* = copied or closely followed; *formula* = a published method written anew; *design* = an idea.

**Sources read** (on GitHub, 2026-12-24): `check_estimability.R`, `fit_tmb.R` and `DESCRIPTION` of TMBhelper (kaskr/TMB_contrib_R, GPL-3); the RTMB introduction vignette (GPL >= 2); kaskr/adcomp issue 7; `SS_selex.tpl`, part of `SS_biofxn.tpl` and `LICENSE` of nmfs-ost/ss3-source-code (CC0 1.0); `nmfs_cols.R` of nmfs-ost/nmfspalette. **Not readable:** quantifish/sbt (404: private or moved), so nothing about it is verified. No commit hashes were recorded for these reads.

Counts: **A** not credited, sure: 8. **B** not credited, to check: 18. **C** credited: 21.

## A. Not credited, and sure

| # | What | Where | Source | Code | Credit now | Note |
|---|---|---|---|---|---|---|
| 1 | `check_estimability()` | `R/functions.R:23` | TMBhelper, `check_estimability.R`, James Thorson. **GPL-3** | followed, near verbatim (title text, eigenvalue test, 0.1 rule, message) | none | Licence allows use; author and notice missing. Sure |
| 2 | `extract_fixed()` | `R/functions.R:66` | TMBhelper (`TMBhelper:::extract_fixed`, which the function above calls). GPL-3 | followed | none | Sure of the origin; its body in TMBhelper was not read |
| 3 | `cmb()` | `R/functions.R:8` | RTMB introduction vignette, same line. GPL >= 2 | followed, verbatim | none | Its `@param d` ("natural mortality at the reference size") is also wrong |
| 4 | `get_bias_adj_vector()`: bias-adjustment ramp | `R/recruitment.R:78` | Methot and Taylor (2011); Stock Synthesis | formula | none in its help (`methot_taylor_ramp()` cites both) | Sure |
| 5 | Beverton-Holt with steepness; `-sigma_r^2/2` correction | `R/recruitment.R:60`; `R/dynamics.R:25,98` | Beverton and Holt (1957); Mace and Doonan (1988) | formula | ENGINE-SPEC 14 only | Sure. The help of `get_recruitment()` says "with depensation"; there is none |
| 6 | One-step-ahead residuals | `R/opal-residuals.R:14,242` | Thygesen et al. (2017); Trijoulet et al. (2023) | formula | ENGINE-SPEC 14 only; `?opal_osa` names no paper | Sure |
| 7 | Rank-normalised R-hat and ESS, thresholds 1.01 and 100 | `R/opal-lifecycle.R:866,949` | Vehtari et al. (2021), through `posterior` | formula | none | Sure |
| 8 | NUTS with a sparse metric | `R/opal-mcmc.R:101` | SparseNUTS (Monnahan) | dependency | package named; no paper or author | Sure the paper is not cited |

## B. Not credited, to be checked

| # | What | Where | Looks like | Why not sure |
|---|---|---|---|---|
| 9 | (Origin confirmed by the user 2026-12-24: ported by D. Webber from his own package) **Core model inherited from `sbt`**: population walk, initial state, harvest rate from catch, likelihoods, priors, selectivity, plots of the first version | `R/dynamics.R`, `R/likelihoods.R`, `R/priors.R`, `R/selectivity.R`, `R/recruitment.R` | quantifish/`sbt` (CCSBT) | README and ENGINE-SPEC 14 say opal "builds on" it; no file says which code, and its **licence is unknown**. First commits of these files are by D. Webber, an `aut` of opal |
| 10 | CPUE likelihood: centred catchability, power, effort creep, extra SD | `R/likelihoods.R:31-92` | `sbt`; extra SD and power as in SS3 | no comment; cannot read `sbt` |
| 11 | Normal age-length key from mean and SD at age | `R/selectivity.R:256` `get_pla()` | SS3 (`SS_ALK.tpl`), MULTIFAN-CL (Fournier et al. 1990) | standard; which one it followed is not recorded |
| 12 | Logistic selectivity with `log(19)` and a 95% width | `R/selectivity.R:14` | SS3 pattern 1 / common form | common parametrisation |
| 13 | Newton steps after `nlminb`; repeated passes | `R/opal-lifecycle.R:452`; `opal_fit(n_passes, newton_steps)` | TMBhelper `fit_tmb()` (`newtonsteps`, `loopnum`) | same idea; opal's code is different (exact Hessian, bounds) |
| 14 | Jittered starts | `R/opal-multistart.R:58` | SS3 jitter; `r4ss::jitter()` | the name and use; code is opal's |
| 15 | SDNR with a chi-square interval | `R/opal-residuals.R:163` | Francis (2011) | textbook interval too |
| 16 | Linear area rebinning | `R/rebin.R:32` | SS3 generalized size composition, or MULTIFAN-CL | no comment; written by a coding agent |
| 17 | Integer rounding that keeps the sample size | `R/prep-lf.R:2` | largest-remainder (Hamilton) method | generic |
| 18 | Variance adjustment and add-to-composition in data preparation | `R/prep-lf.R` (`lf_var_adjust`, `lf_addtocomp`), `R/prep-wf.R` | SS3 (`var_adjust`, `addtocomp`) | DESIGN credits the likelihood form (row 37); the help of these functions does not |
| 19 | Equilibrium MSY with fleet weights | `R/opal-reference-points.R:32` | standard per-recruit and Beverton-Holt theory | no single source |
| 20 | Verbs for time-varying and shared quantities: blocks, deviations, mirroring | `R/opal-verbs-vary.R:44-183` | SS3's blocks, devs and mirrors | README: "draws on design elements from SS3, MULTIFAN-CL, WHAM, SPoRC, and CASAL2", not which |
| 21 | Process error on numbers at age, `process_error(cfg, "survival")` | `R/opal-verbs.R:1796` | SAM, WHAM | looks like; CONFIG-SPEC names neither |
| 22 | Configuration as long tables and verbs; form registry | `R/opal-config.R`, `R/opal-verbs*.R`, `R/opal-forms.R` | possibly CASAL2 or SPoRC input design | looks like only; may be opal's own |
| 23 | Plot palette | `R/plot-style.R:7-9` | NOAA Fisheries brand colours | `#001743` and `#0085CA` are in nmfspalette (US government work); the other ten are not |
| 24 | Opakapaka data and its SS3 model | `R/data.R:440-830` | the PIFSC deepwater bottomfish assessment | "SS3" is named, the assessment and its authors are not |
| 25 | WCPO bigeye data and baseline | `R/data.R:98-440` | SPC's assessment; WCPFC SC22 | "SC22 diagnostic model" is named, its authors are not |
| 26 | Bundled diagnostics and plot set (fits, residuals, depletion) | `R/plots.R` | `sbt`, r4ss, ss3diags | looks like a common set; nothing identified as copied |

## C. Credited

| # | What | Where | Source | Code | Credit now (place) | Gap against CONTRIBUTING |
|---|---|---|---|---|---|---|
| 27 | Double-normal selectivity | `R/selectivity.R:189-235` | SS3 `SS_selex.tpl`, case 24. CC0 | **followed** closely (same names, joins, `startbin` block) | help title "SS3 pattern 24"; `R/opal-forms.R:108` cites Methot and Wetzel | says which pattern, not that the code was followed; no file or commit; no `@references`. Not known whether it came through `sbt` |
| 28 | Age-specific K and the plus-group length | `R/growth.R:222-256` | SS3 `SS_biofxn.tpl`. CC0 | **followed** (`exp(-0.2)` weights) | `?get_growth` (manual, `SS3trial.tpl` at d0da9a5); comment line 228 | none of substance |
| 29 | `posfun()`: smooth lower limit | `R/functions.R:90` | ADMB `posfun`; `eps * logspace_add(x/eps, 0)` as posted by fishfollower in adcomp#7 | **followed** (one line) | `?posfun` links adcomp#7; ENGINE-SPEC 14 names ADMB | author of the form not named |
| 30 | Dirichlet-multinomial for OSA | `R/osa-distributions.R:6` | RTMB's multinomial OSA factorisation. GPL >= 2 | **followed** in structure | comment lines 1-4 | no file or version |
| 31 | Schnute and Richards growth | `R/growth.R:259` | Schnute (1981); Richards (1959); SS3 manual | formula | `?get_growth`, comment line 258 | none |
| 32 | Growth cessation | `R/growth.R:268` | Maunder et al. (2018) | formula | `?get_growth` `@references` | none |
| 33 | CV and SD of length at age | `R/growth.R:475` | SS3 `CV_Growth_Pattern` 0 and 2 | design and formula | help and `R/model.R:152` | none |
| 34 | Double Richards selectivity | `R/selectivity.R:83` | Maunder (2025), unpublished note | formula | `@references` | permission for an unpublished note: not recorded |
| 35 | Recruitment bias adjustment from standard errors | `R/bias-adjustment.R` | Methot and Taylor (2011) | formula | `?methot_taylor_ramp`, comments | none |
| 36 | Fitting the ramp | `R/bias-adjustment.R:46` | as `r4ss::SS_fitbiasramp()` | formula, "opal's own code" | comment line 36, help | none |
| 37 | Constant added to observed and predicted compositions | `R/likelihoods.R:217` | SS3 `addtocomp` | design | DESIGN decision 2026-12-22 | not in `?get_length_like` |
| 38 | Dirichlet-multinomial forms and effective n | `R/likelihoods.R:244`, `R/opal-data-weights.R` | Thorson et al. (2017); SS3 `CompError` | formula | DESIGN decision 2026-12-17; `?opal_data_weights`; vignette | no paper in the help of the likelihood |
| 39 | `var_adjust` and likelihood lambdas | `R/lambdas.R`, `R/config-likelihood.R` | SS3 | design | DESIGN §5 table; `assessment-tools.qmd` | none |
| 40 | Sample-size cap | `R/prep-lf.R:72`, `R/prep-wf.R:38` | MULTIFAN-CL | design | `@param` | none |
| 41 | Conversion of SS3 selectivity parameters | `R/selectivity.R:404-540` | SS3 conventions | design | help | none |
| 42 | Cumulative estimation phases | `R/opal-phases.R`, `R/opal-object.R:371` | ADMB phases | design | help says "ADMB-style" | none |
| 43 | Fit accepted at bounds | `R/opal-lifecycle.R:893-975` | SS3 practice | design | help and comments | none |
| 44 | Recruitment deviation indexed by spawning step | engine | SS3, MULTIFAN-CL | design | DESIGN decision 2026-12-20 | none |
| 45 | Continuous F (planned, not in code) | `dev/DESIGN.md` §5 | Baranov; SS3's hybrid method | design | DESIGN; ENGINE-SPEC 14 (Kim 2026 for the hinge) | none yet |
| 46 | IO yellowfin data and SS3 model | `R/data-io-yft.R`, vignettes | Goethel et al. (2024); M.N. Maunder; IATTC | data | help `@source`, article | none |
| 47 | Plot colour scale "turbo" | `R/plot-style.R:16` | Google Turbo through viridisLite | dependency | comment | none |

## Suggested scope

1. **Fix now (small PR):** rows 1-3 (named credit and GPL-3 notice for the TMBhelper functions; all three are used by the fit), 4-8 (`@references`).
2. **Ask a person:** row 9, what came from `sbt` and under what licence (D. Webber can say; Quantifish holds the answer). Rows 20-22, which design elements came from which platform. Rows 24-25, how the assessment teams want to be credited.
3. **Audit proper:** rows 27-30 to the CONTRIBUTING standard (file and version), then rows 10-19.
