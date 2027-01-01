# Article: a first assessment on the new engine

**Decided by the project lead, 2027-01-01:** the pre-release 0.2.9003 gets one new article, so that the `dev` site stays useful and informative, and a short note at the top of the existing articles. The full refresh of these waits for #306. NEWS is filled in at the pre-release, by the orchestrator.

You work in a session of your own. Orchestrator: session_01DnfY2KUwgJr7JGMH87kaQa. Read `CLAUDE.md`, `opal-patches/ORCHESTRATION.md`; in opal (`dev`, fork `N-DucharmeBarth/opal`): `dev/DESIGN.md` sections 1 and 2, `.github/CONTRIBUTING.md` on vignettes, all articles in `vignettes/`, `_pkgdown.yml`, the help of the functions below.

## The article

`vignettes/new-engine.qmd` (working title "A first assessment on the new engine"), under "Assessment workflow", right after the quickstart. For an assessment scientist who knows Stock Synthesis or MULTIFAN-CL and a little R, and has not seen opal's new engine. What is the new engine, in three sentences, and how is it switched on (`engine = "event_walk"`)?

1. **The model.** The bundled Opakapaka data. If it can be done in about 40 lines, from plain tables with `opal_data()`, `biology()` and `opal_config()`; else with `opal_from_legacy()`, with a link to `io-yft-new-interface`, which explains the tables. Say what each step does and why.
2. **Fit and check,** `opal_setup(engine = "event_walk")`, `opal_obj()`, `opal_fit()`, `opal_check()`, `opal_estimates()`, `opal_parameter_names()`: what does a good fit look like, what does a message mean? Plots of fits that work on the new engine today; say which do not.
3. **The same as today's engine:** one table, estimates and objective, with the speed if it is measured in the article.
4. **What determines B0?** `opal_profile()` and `plot_opal_profile()` with `type = "components"` and `"fleets"`.
5. **A small grid** over steepness, `opal_compare()`.
6. **MCMC** and its check: R-hat, effective sample size of 400, divergences; what to do when it fails.
7. **Only then stock status:** spawning biomass and depletion with uncertainty, from the fit and the posterior.
8. **What does not work yet** on the new engine, as a table, with the issue: residuals and OSA (#312), plots (#311), projections (#310), and what will change before 0.3.0. Not for management advice.

**Rules.** Models are judged on their statistical performance first (DESIGN section 2). Plain words, short paragraphs, every number in the text calculated in the article or checked by a test. No claim that the article does not show. An awkward step is a finding: write it down for the orchestrator, do not talk around it.

**Time.** The pkgdown build renders the article: under 2 minutes in all. MCMC and whatever takes longer come from a cache with the script that makes it, as the other articles do; small files.

## The note

At the top of each existing article that uses today's engine, two sentences and a link: it uses the engine of opal 0.2.0, the present default; the new one is in "A first assessment on the new engine". Nothing else changes in them, and no cached result.

## Base and order

Start from `dev` (09672bb7). Three things the article uses are not merged yet: the import (pull 448), the profile plots (fork `profile-plot-components`, to come) and the MCMC check (fork `tmp-mcmc-check-standards`, a9cd67b6). Write against a merge of them in a throwaway branch and say which parts depend on which. Branch `tmp-new-engine-article`; pull request after these three are merged.

**First** send at most 10 lines: the outline with its figures, how the model is made, what comes from a cache, and the time. Then go on. **Then** the rendered article as HTML into this folder if it is under 2 MB (else the figures as PNG), the draft of the pull request, notes, and the list of awkward steps. Check the figures with your own eyes, also in a narrow window. Work without starting other agents. Push only to `tmp-*` in the fork and your own branch of the sandbox.
