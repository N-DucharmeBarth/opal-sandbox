# #320, final run: the case studies on the finished stage 1a interface (brief, 2026-12-23)

The first run (`summary.md`, `<case-study>/report.md`, opal 12864ad3) replicated every fit that stage 1a can express. Since then `dev` got #337, #347, #350, #356 to #359, #368, #297, #369, #380's warning and #348. Read `brief.md` (the rules stay; its frictions list is out of date), `summary.md`, `CLAUDE.md`, `issue-draft-23-case-study-replication.md`, and the 0.2.4 and `dev` changes in opal's CONFIG-SPEC section 9 and help.

One session does all of it; run case studies side by side where memory allows (4 cores, 16 GB).

## Part A: rerun (sandbox)
1. Opal `dev` 59bd47ab in a private library. Rerun every script under `replication/*/scripts` on it, changed only where the interface changed (list each change and why). Same comparisons: legacy round trip `identical()`, objective and gradient at the stored estimates, refits, derived series, check status, OSA, one simulated refit.
2. **Old against new**: a table per case study with the first run's figures beside these. Any difference is explained, or it is a finding.
3. **New since then**: read results with `opal_estimates()`, `summary()`, `plot_composition()` and the OSA tables, by name. Are names, units, years and values right for each case study (compare with SS3's or MFCL's own output where it exists)? This is the first real use of #348. Which messages and warnings appear for these real models (rounding, tails, compositions without catch, bias adjustment, starts): is each true and useful, and does a correct model stay quiet?
4. The verb-built models of the first run needed workarounds (`summary.md`, "Frictions met"; `handover-review/report-part1.md` section 2). Which are gone, which remain? For each that remains: the issue that covers it (search opal's issues with `gh api`, read only), else a short issue draft `issue-draft-<topic>.md`.
5. When #379 is merged the parent asks for a short second pass (only what `init_from()`, bias adjustments and moved priors touch). Keep the set-up ready for it.

## Part B: the article (opal PR)
`vignettes/io-yft-new-interface.qmd` shows the fit by name: `opal_estimates()` and `plot_composition(fishery = "<name>")`, with short text; diagnostics before stock status (CONTRIBUTING). Replace what it did by hand for this. No refit in the article: it reads its cache. Render it and look at every figure; check numbers in the text against the fit. Fork branch `320-article-named-outputs` from `upstream/dev`; the PR text says that it closes #320, with the replication result in a few lines. Do not push it as final before part A is finished.

## Output
* `replication/<case-study>/report.md`: a new first section "Final run" (keep the first run below); scripts, tables, few figures.
* `replication/summary.md`: rewritten for the final run, first page readable by the project lead: does stage 1a replicate the case studies, what cannot it express yet and which stage or issue adds it, what is awkward.
* `prs/320-article/pr-draft.md` (first line `# <title>`; headings of the template) and notes.
* Sandbox branch `claude/opal-milestone-1-320-final`. No file over 1 MB; no change to the case studies themselves.

A wrong number, a wrong name or a misleading message is a finding for me at once (one message), not something to work around. Otherwise one message when done: result per case study, findings, remaining gaps, PR branch head.
