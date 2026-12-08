Issue: #192 (part of #171); last sub-issue of #171

## What this changes

Adds a **"Multiple minima"** section to the IO yellowfin article
(`vignettes/io-yft-ss3-comparison.qmd`), after "How we got here". It shows
where #191's multi-start fits end and what separates the minima. Nothing is
refitted: every figure and table reports the optima saved in
`inst/extdata/io_yft_multistart.rds`.

* **Cache** (`data-raw/generate-io-yft-vignette-cache.R`): each saved
  optimum is reported once at its saved parameters (no optimisation; the
  objective is checked against the saved one): LEN's minimum, AGE's two,
  AGE-SF's two, and AGE-SF-NP's refitted free fit and its end points from
  AGE's second minimum and from SS3's solution. The cache gains the
  multi-start tables, the comparison with fitting the chain once, the
  fitting hours and these reports (spawning biomass and static depletion,
  recruitment deviations, selectivity at age, weighted likelihood
  components). Its existing entries are unchanged.
* **Article section**:
  * the objective defined once (negative log-likelihood, priors and
    penalties included; smaller is better; the best minimum has the
    smallest objective); minima are then compared only as better or worse;
  * a table of the minima of LEN, AGE and AGE-SF (starts reaching each,
    how much worse each objective is than the best, B0, terminal
    depletion, `opal_check()`);
  * objective minus the best against B0 for every start, coloured by
    minimum;
  * the weighted objective components that separate the two minima of AGE
    and of AGE-SF (at AGE-SF's second minimum, length compositions worse by
    10.7 and priors by 14.1; index, index size compositions and recruitment
    slightly better);
  * AGE-SF's two minima against SS3 and the simulated truth: spawning
    biomass and depletion, recruitment deviations, selectivity at age. The
    second minimum, reached only from AGE's second minimum (the R 4.6.2
    refit's optimum, #170), has an objective worse by 23.4, a B0 13% larger and a spawning biomass
    within 1.2% of SS3's on average, against 14.6% for the stored fit;
  * AGE-SF-NP: why most of its free fits stop with `nlminb()` code 1 (flat
    directions without priors) and form no minimum, which free fit the
    generator refits, and its three end-point regions;
  * the comparison with fitting the chain once (only AGE-SF multi-started):
    the same stored fits in 0.32 rather than 0.68 hours of fitting, because
    AGE's start from SS3's solution reaches AGE's best minimum; only the
    full multi-start shows AGE's second minimum.
* The "Fit" and "Summary" sections point to the new section.
* New test (`test-io-yft-multistart.R`): the cache's tables and reports
  match `io_yft_multistart.rds`.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

No model code, package data or stored fit changes. The article cache gains
entries; its existing entries are `all.equal()` to those on `dev`. No
benchmark impact; the smoke timing A/B is expected to be unchanged.

## Checklist

- [x] `devtools::check()` passes locally (full `devtools::test()`: 0 failed,
      0 errors, 4 skipped, 4800 passed; no R/ changes)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (no-op)

The article renders locally with the branch installed; pkgdown on the PR
renders it from the cache.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2FD3Ln4EcvysxqHucF
