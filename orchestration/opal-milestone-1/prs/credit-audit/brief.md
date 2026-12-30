# Brief: credit for borrowed code and formulas (stage 1a, documentation only)

User, 2026-12-24: go ahead with `proposal.md` (points 1 and 2). Rules: opal's CONTRIBUTING, "Credit for borrowed work"; `inventory.md` rows 1 to 8, the SS3 double normal (group C), row 24, row 9.

Fork `N-DucharmeBarth/opal`, branch `credit-borrowed-work` from `upstream/dev`. Never write to upstream, open no PR. **No code changes: only roxygen, comments, README, `dev/DESIGN.md`, vignette text.**

1. `check_estimability()`, `extract_fixed()`: from TMBhelper (James Thorson, GPL-3): author, package, repository, file, and version or commit; what opal changed. Read `extract_fixed()`'s source first. `cmb()`: the RTMB introduction vignette, and correct its `@param d`.
2. Papers in `@references`, with where each is used: `get_bias_adj_vector()` (Methot and Taylor 2011); recruitment (Beverton and Holt 1957; steepness form) and correct "with depensation"; `opal_osa()` (Thygesen et al. 2017; Trijoulet et al. 2023); convergence measures (Vehtari et al. 2021, through `posterior`); `opal_mcmc()` (SparseNUTS and its authors).
3. `sel_double_normal()`: that the code follows Stock Synthesis (`SS_selex.tpl`, pattern 24, public domain CC0), with version or commit.
4. The Opakapaka data: the assessment and its authors.
5. README and DESIGN: "The first version of opal was ported by Darcy Webber from his package sbt (quantifish/sbt)." (confirmed by the user). The README sentence on SS3, MULTIFAN-CL, WHAM, SPoRC and CASAL2: say what came from which only where DESIGN or the code supports it; do not guess.

**Check every reference at its source** (title, authors in full, year, journal, pages, DOI); one that cannot be checked is left out and listed in the notes. Do not take details from memory. In the help, cite as the other help pages do.

`dev/DESIGN.md` also changes with 0.2.4's merge into `dev`: keep the edit to one or two lines. If a function's formula turns out to differ from the paper, or the help from the code, report it; do not change code.

**Checks:** documentation regenerated, code identical (compare the parsed functions before and after), `R CMD check`, links. The full suite is not needed when the code is identical; the tests that read help texts are.

**Deliver** in this folder on your sandbox branch: `notes.md` (one row per reference: where it was checked) and `pr-draft.md` (first line `# <title>`, blank line, template headings, no issue to close, attribution lines, no model names). One message to the parent at the end.
