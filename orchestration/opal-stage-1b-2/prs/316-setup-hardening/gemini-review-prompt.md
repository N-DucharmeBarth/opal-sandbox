You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-316 && cd opal-review-316
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 316-setup-hardening
  git checkout --detach 4dac4085
  git diff ca85ff29...4dac4085     # the change
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/CONFIG-SPEC.md section 9 (rules and error table) and dev/DESIGN.md §2 and §5-7. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "opal-setup|opal-config|structure|names|composition")'
and reproduce any claim you make.

What the branch does (issue #316): `opal_setup()` reports all problems of a phase together in the format and structure phases, for composition bins and for duplicated keys, where it stopped at the first one. Index observation terms are checked for every index. The parameters of a data component are one list (`parameters` in `.opal_likelihood_components`). Some inputs that ended in a plain R error now give a classed one. Names with accents, as `read.csv()` gives them, work. The fuzz test has targeted single and paired edits on both presets.

Intended (report code that does not do this, not the decision itself):
1. One mistake is one problem: a check that needs what an earlier one found broken is not made.
2. A problem on its own keeps its class and its text, apart from the behaviour changes listed in the pull request: index term rows, a target on a setting, NA in `tails`, `distribution`, `add_to_comp`, an element index and `timing$process`.
3. `opal_config()` still stops at the first problem.
4. No configuration that is valid and runs today is refused. The one new refusal is a model for the new engine only that has index term rows for some indices and not for all.
5. Labels shared between quantities (item 4 of the issue) wait for #309.

Already found and fixed: one mistake reported many times (four cases); accented names from `read.csv()`.

Look for (examples, not a checklist):
- a valid configuration that is refused now, or an invalid one that now passes because a check is skipped after another problem;
- one mistake that gives two problems, or two independent mistakes of which one is hidden;
- plain R errors that remain: zero-row tables, missing or extra columns, factors, list columns, NA keys, duplicated keys that are NA, tibbles and data.tables;
- the set of parameters switched off for unused data, compared with before, for each data component;
- messages against the code and the table in CONFIG-SPEC; Windows and non-UTF-8 sessions;
- tests that would pass with the change reverted; what the fuzz test cannot reach.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
