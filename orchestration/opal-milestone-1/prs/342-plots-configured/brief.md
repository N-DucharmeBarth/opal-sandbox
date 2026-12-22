# #342 plots for configured models: worker brief (wave 3 orchestrator, 2026-12-18)

Issue: upstream #342; the text is in `../../issue-draft-31-plots-stage-1a-objects.md`.

Base: upstream `dev` 64258db or later.
* Fork branch: `342-plots-configured`.
* Sandbox branch: `claude/opal-milestone-1-342-plots-configured`.

PR 341 (#336) is open and edits `vignettes/io-yft-new-interface.qmd` (the weights chunk only). Edit only the plotting chunks and the text next to them. Whichever PR merges second gets rebased.

## Target (checkable)
1. Configured models (objects from `opal_setup()`; find how a fit or object knows it came from a configuration) plot with calendar time from the configuration's start year and `dt`, seasons from the configuration or observations, and fleet and index names in strips and legends. 0.2.0 objects plot exactly as before.
2. `plot_cpue()`: one panel per season (or per catchability version, if that reads better; justify the choice), named strips, and the predicted line drawn within each season.
3. Audit every exported `plot_*()` function. Fix the step-as-year and engine-number labels, or list what's left for stage 1b with a reason.
4. Article: one `plot_biomass_spawning(list(fit1, fit_r, c2), labels = c(...))` overlay. C2 is built from `io_yft_data`, `cache$c2$parameters` and `io_yft_map`, with no fit. Recruitment too, if it reads well. The CPUE plot shows the four quarters. Re-render, and run the article's default-tier tests.
5. Tests on a small configured model with seasons, covering the calendar axis, the season panels and named labels, plus a 0.2.0 object unchanged. Keep the test file fast (a few seconds).

## Rules
* Send a short early design message, then wait for my answer. Cover:
  * how a plot detects a configured model and where it gets time, seasons and names;
  * the plot_cpue faceting choice;
  * the audit list;
  * the files you will change.
* R set-up: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1` from sandbox main, in the background. Read this brief with `git show`, without switching that checkout.
* Push the PR branch only until the pre-PR review. After any review, fixes go to `tmp-*` fork branches only. Force-pushes may be blocked in your session: if one is refused, tell me, and I'll push it.
* Before reporting ready: run the full suite with NOT_CRAN=true and OPAL_SOURCE_ROOT set, and R CMD check (with tests). The NEWS entry goes in pr-draft.md only.
* No `code-review` skill. Report to the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) with send_message, and never quote external text.
