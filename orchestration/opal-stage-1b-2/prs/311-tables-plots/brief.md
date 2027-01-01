# #311 (with #389, #398): tables and plots on the new engine

Started early, decided by the project lead on 2027-01-01. Orchestrator: session_01DnfY2KUwgJr7JGMH87kaQa. Critical line of stage 1b.

**Read:** `CLAUDE.md`, `opal-patches/ORCHESTRATION.md`; here `OPEN-ITEMS.md` (every line with #311, #389, #398, #303), `prs/301-object-workflow/design.md`, `prs/plan-check/report.md` (F2, F7, S1), `prs/new-engine-article/usability.md`; the issue in `orchestration/opal-milestone-1/handover-review/stage-1b-issues.md` and the drafts of #389 and #398 there. The live text with comments: ask the CI monitor, session_01DnfY2KB9boEqVvwdadVyGp (read only). In opal: `dev/DESIGN.md` 1, 2, 5 to 8, `dev/ENGINE-SPEC.md` 10, R25, R44, R45, R61, 13; `R/opal-gate.R`; the plots of today.

**Decided already:** the tables take the names `get_recruitment()` and `get_selectivity()`, today's two functions become internal (OPEN-ITEMS, 2026-12-30). Readable names and natural units are the default, internal ones an option. Fits and diagnostics come before stock status. `get_par_table()` goes with 0.3.0. No average F (stage 3). `get_cor_pairs()` belongs to #310.

**In this order, a pull request each:**
1. **The fit to the data.** The largest gap a new user meets: on the new engine nothing shows expected against observed. A table of observed and expected values of indices and of compositions (length and weight), with their uncertainty and sample sizes as they enter the likelihood; `plot_cpue()` and `plot_composition()` read it, with the arguments of #389. Same plot for both engines where the content is the same.
2. **`get_*()` tables** of R44 and the other plots (biomass with intervals from the outputs of #303, recruitment, catch, harvest rate, initial numbers, natural mortality), from the fit and from draws.
3. **#398:** the complete parameter table and the one-page fit report.

**Base.** `dev` (09672bb7) with `302-catchability-unit` (opal pull 449) and `360-min-age` (pull 442; its head with the new `dev` comes today, until then `tmp-360-min-age` 1aeef23e). They conflict in 7 files: session_01DnfY2KTmyX1Y4STRsU4tFS (#360) knows them; agree with that session who makes the merge that both use. Your pull requests open when both are in `dev`. The gate, `_pkgdown.yml` and `opal-sensitivity.R` change in other open branches too: keep to your rows.

**First, before code:** a design of at most two pages in `design.md`: the table of observed and expected values (columns, name), what each plot shows and from which table, what happens with partitions, steps and min_age 0, old against new plots, what needs a decision of the project lead (each as options with a recommendation). Send it in at most 15 lines and go on with part 1; what waits for an answer is marked *(proposed)*.

**Standards:** numbers against 0.2.0's engine after the stated aggregation and, where a rule changed, against a calculation by hand; a plot is tested through its data, and looked at by you in a narrow and a wide window, with 1, 3 and 25 fleets; missing years, one observation, weight 0, no compositions. No result changes. Tests that run about a minute per file, whole suite from the results, R CMD check. Notes, draft, walk-through in plain words and pictures here on your own branch `claude/opal-311-tables-plots`; code on `tmp-311-*` in the fork. No other agents. Messages: few, short, final.
