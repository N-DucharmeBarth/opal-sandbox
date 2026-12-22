You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request: N-DucharmeBarth-NOAA/opal#353. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-353 && cd opal-review-353
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 337-followup
  git diff origin/dev...fork/337-followup     # the change (head 76106542, base b69f483)
  git checkout fork/337-followup
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/DESIGN.md §2 and §5-7 and dev/CONFIG-SPEC.md. Read the PR description on GitHub only after you have written your own findings. If R is available, run devtools::test(filter = "selectivity-units|opal-compare|io-yft-new-interface") and render the two changed articles, and reproduce any claim you make.

What the PR does: issue #337. Selectivity parameters by name and in natural units, completed. The object made by opal_obj(opal_setup(cfg)) records each fleet's active selectivity version and the length units. opal_estimates(fit, cfg = NULL) then names selectivity parameters by version and slot in natural units from the fit alone; without the record (older fits, data-list fits) it falls back to engine names, not an error. summary() names a selectivity parameter at its bound by version and slot (at_bounds_labelled); opal_compare(parameters = TRUE) adds largest_diff_label. CONFIG-SPEC 5.12a updated. Two articles reordered (text moves only): data fits before stock status.

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them):
1. The record stores only the version map and length units; forms, bases and grids are read from the engine's data, not stored again.
2. Without the record and without cfg, engine names and values with no unit are returned, not an error.
3. largest_diff_label is always present (schema depends on arguments only) and NA when not applicable; differences stay on the engine scale.
4. Article changes are moves only; no number in them changes.

Review areas (examples, not a checklist): other ways objects reach the changed code (legacy import with opal_from_legacy(), stored fits read with opal_read(), fits made from a data list, age-based selectivity); shape and size edge cases (one fleet, one season, one step, empty tables, NA); other readers of anything changed (summary(), print methods, opal_compare(), opal_multistart(), plots, vignettes); tests that skip in a plain local run or on CRAN, or that would still pass if the change were reverted; Windows paths and quoting; documentation and NEWS against behaviour. Specific to this PR:
- the record against fits saved before this change, legacy-imported fits and age-selectivity fits; a cfg that disagrees with the fit;
- the label lookup when several versions of a fleet's selectivity exist, or a fleet mirrors another;
- the extended-tier test that now reads chunk r-cpue of the article.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
