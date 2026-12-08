# #192 IO yellowfin multiple-minima article section: notes

* Fork branch: `N-DucharmeBarth/opal@192-io-yft-minima-article`
* Upstream PR: N-DucharmeBarth-NOAA/opal#212 (opened at `7d1b0c6`)
* Base: `2a41847` (upstream `dev`, merge of PR #211 = #188); first built on
  `c10b81e`.
* Head: `e6527040f6e3371bdac3875be950045dc019569a` (three commits:
  `31b0be5` the section, `7c31f3d` the wording change, `e652704` the
  Copilot fix). Earlier heads: `7d1b0c6` (on `c10b81e`; PR #212 opened at
  it), `31b0be5`, `7c31f3d`.
* Issue text from `opal-patches/io-yft-multiple-minima/issue-draft-Y2-article.md`
  and the parent `issue-draft-io-yft-multiple-minima.md` (#171); upstream
  `gh api` is refused in this session. Last sub-issue of #171.

## What the commit does

* `data-raw/generate-io-yft-vignette-cache.R`: reads
  `io_yft_multistart.rds` and reports each saved optimum once, at its saved
  parameters, with the existing `extract()` (no optimisation; each report
  first checks `fn(par)` against the saved objective within 1e-6): every
  minimum of LEN (1), AGE (2), AGE-SF (2), and AGE-SF-NP's refitted free
  fit (`jitter_7`) and its end points from `age_minimum_2` and `ss3`. The
  cache gains `multistart`: per-model `table`/`minima`, the comparison arm
  (`bridge`, tables), `np_free`, `hours`, `settings`, `machine`, and the
  eight reports (`optima`: B0, objective, weighted components,
  trajectory, rdev, selectivity at age, log_B0). The existing `models`,
  `bridge` and `inputs_fingerprint` are `all.equal()` to `c10b81e`'s.
  Cache 60 KB -> 120 KB; generator about 4 min (was about 1).
* `vignettes/io-yft-ss3-comparison.qmd`: new `# Multiple minima
  {#sec-minima}` after "How we got here", before "Stock status":
  * intro (why: R 4.5.2 vs 4.6.2 path; the starts; nothing refitted);
  * table of minima (LEN, AGE, AGE-SF: starts, starts reaching, objective,
    above lowest, B0 / SS3 B0, terminal depletion, check);
  * bullets: LEN one minimum; AGE two (the R 4.6.2 end point); AGE-SF two,
    the second from AGE's second minimum (the R 4.6.2 refit's optimum);
  * figure: objective above lowest vs B0 for every start, by model,
    coloured by minimum (code-1 fits grey);
  * text + figure: weighted components, second minus first, AGE and
    AGE-SF (length +10.7, priors +14.1 for AGE-SF; index, size comps,
    recruitment slightly better);
  * figures: AGE-SF's two minima vs SS3 and truth (SSB and depletion),
    recruitment deviations, selectivity at age; text: second minimum's
    SSB within 1.2% of SS3's on average vs 14.6% for the stored fit;
  * AGE-SF-NP: code-1 end points explained (flat directions without
    priors; only code 0 grouped; CPU-dependent; the generator refits the
    lowest free fit), table of its three end-point regions;
  * comparison arm: table of B0 and depletion per arm, fitting hours
    (0.32 vs 0.68), why they agree, what only the full multi-start shows.
* "Fit" section: mentions the multi-start, links the section; "Summary":
  the dependence on the optimum now points to the section (second AGE-SF
  minimum close to SS3). The repeated `compare()` helper moved into the
  section's values chunk (first use).
* `tests/testthat/test-io-yft-multistart.R`: new test that the cache's
  tables, `np_free`, comparison bridge and reports match
  `io_yft_multistart.rds` (objective and B0 of each minimum).
* NEWS entry (completes #171).

## Local verification (R 4.6.2)

* Cache regenerated in this container (reports only: CPU-independent up to
  rounding; every objective checked against the saved one).
* `devtools::document()`: no-op. Full `devtools::test()`: 0 failed,
  0 errors, 4 skipped, 4800 passed.
* `vignettes/io-yft-ss3-comparison.qmd` renders with the branch installed
  (`quarto render`, no warnings); section text and the four main figures
  checked by eye (LEN panel's y-axis given a minimum range of 0-1, since
  its starts differ by 1e-12). Cross-references kept off line starts
  (CLAUDE.md quarto caveat).
* `data/io_yft_*.rda` and the stored fits unchanged: no benchmark impact.

## Rebase onto `2a41847` (after #211 = #188)

* `dev` changed none of the IO yellowfin files, the article or the test
  (`git diff c10b81e 2a41847` of them: empty). Conflict in `NEWS.md` only;
  all entries kept, #192 on top. No regeneration.
* `document()` no-op; full `devtools::test()` 0 failed, 0 errors,
  4 skipped, 4821 passed; `io-yft-ss3-comparison.qmd` renders with the
  branch installed.

## Open questions for the user (conservative choices taken; accepted by
## the user when opening PR #212 as drafted)

1. Placement: a section of `io-yft-ss3-comparison.qmd` (issue draft's
   default), not a new article.
2. Trajectory, recruitment and selectivity figures show AGE-SF's two
   minima only (the article's model); AGE's two minima appear in the
   minima table, the objective-vs-B0 figure and the components figure.
3. Wording: "SS3's estimate is close to opal's second minimum, which opal's
   likelihood, priors included, ranks lower" (Section text) and the Summary
   bullet. The article draws no conclusion about which minimum is "right";
   both are compared with the truth in the trajectories figure.

## Wording change `7c31f3d` (user's request via the orchestrator)

Minima compared only as better or worse objective; "lower/higher" kept only
for quantities (B0, SSB). Changed:

* New first paragraph: "Here a fit's *objective* is the value `nlminb()`
  minimises: the negative log-likelihood, priors and penalties included. A
  smaller objective is a better fit, and a model's *best minimum* is the one
  with the smallest objective. The objective of the age-based fits has more
  than one minimum, ..." (was "The likelihood of the age-based fits has
  more than one minimum").
* "each model keeps its lowest-objective fit" -> "its best fit (smallest
  objective)".
* Minima table caption "its objective above the model's lowest" -> "how
  much worse its objective is than the model's best minimum"; column
  "Above lowest" -> "Objective worse than best by" (also in the AGE-SF-NP
  table, whose "Lowest start" -> "Best start in region").
* AGE: "reach the lower one; ... a second minimum 24.8 higher" -> "reach
  the best one; ... a second minimum whose objective is worse by 24.8".
* AGE-SF: "Every start near AGE's lower minimum ... reaches AGE-SF's lower
  minimum, the stored fit ... a second minimum 23.4 higher" -> "AGE's best
  minimum ... AGE-SF's best minimum, the stored fit ... a second minimum
  whose objective is worse by 23.4".
* Objective-vs-B0 figure: caption "objective above the model's lowest" ->
  "how much worse its objective is than the model's best end point (0 =
  best; lower is better)"; y axis "Objective above lowest" -> "Objective
  minus best (lower is better)".
* "The second minimum's likelihood is worse by" -> "At the second minimum
  the weighted objective components are worse by".
* "which opal's likelihood, priors included, ranks lower" -> "which opal's
  objective (priors included) rates worse".
* Components caption: "Weighted likelihood components at the second
  minimum minus those at the first ... Positive values are worse." ->
  "Weighted objective components at the second minimum minus those at the
  best minimum ... Positive values are worse at the second minimum."
* AGE-SF-NP: "refits the free fit with the lowest objective" -> "with the
  best (smallest) objective"; "stops at the worse optimum with the larger
  stock ...; started from AGE's second minimum, between the two" -> "stops
  at the optimum with the worst objective and the larger stock ...;
  started from AGE's second minimum, at an objective between the two".
* Arm comparison: "reach AGE's lower minimum" -> "reach AGE's best
  minimum".
* Summary: "which its likelihood ranks lower" -> "which opal's objective
  (priors included) rates worse".
* NEWS #192: "(the second AGE-SF minimum, 23.4 worse in objective, ...)" ->
  "(AGE-SF's second minimum, whose objective is worse by 23.4 than the
  best, ...)".
* PR draft updated to match. Text and labels only (no code paths changed;
  tests not re-run); the article re-renders cleanly.

## Copilot review on PR #212 (`extract()` and initial recruitment): real, fixed in `e652704`

* `extract()` (cache generator) sums `lp_rec_w` only for the weighted
  `recruitment` component; the multi-start tables (`nll_recruitment` in
  `generate-io-yft-fits.R`'s summariser) add `lp_init_rec_w`.
* `lp_init_rec_w` is 11.427161 at every reported optimum, so the new
  reports' recruitment was 11.43 below the tables' (e.g. AGE-SF minimum 1:
  136.0709 vs 147.4981; minimum 2: 135.7483 vs 147.1755), and their
  components did not add up to the objective.
* Fix (new reports only; `extract()` and the existing cache entries
  untouched): `report_optimum()` adds `sum(lp_init_rec_w)` and checks
  `sum(nll_w) == objective` within 1e-6 (largest gap now 2.4e-11). After:
  recruitment equals the tables' (147.4981, 147.1755, ...).
* The article is unaffected: it shows differences between minima, and the
  term is the same constant at every optimum. Differences before and after,
  identical to 4 decimals: AGE-SF (index, length, sizefreq, recruitment,
  prior) -0.342, 10.7161, -0.7689, -0.3226, 14.0895; AGE -0.5168, 10.172,
  0, 0.2661, 14.8379. Rendered sentence unchanged ("... recruitment
  (-0.3)").
* Checks: cache `models`, `bridge`, `inputs_fingerprint` `all.equal()` to
  `dev`'s; test extended (reports' recruitment = tables'; components sum to
  the objective); targeted tests (io-yft-multistart, atomic-matmul,
  opal-object) 0 failed, 468 passed; article re-rendered.
