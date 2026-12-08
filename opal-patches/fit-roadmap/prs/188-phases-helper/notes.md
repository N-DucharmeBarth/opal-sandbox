# 188-phases-helper: notes

* Issue: #188 (part of #184), from the sandbox drafts
  (`opal-patches/phased-estimation/issue-draft-P4-helper-vignette.md`,
  `issue-draft-phased-estimation.md`); upstream `gh api` is refused here.
* Fork branch: `188-phases-helper` (first cut from `187-phases-random`;
  rebased onto upstream `dev` after #208 merged, #187's commits dropped out)
* Upstream PR: #211 (opened at `3b3332c`)
* **Merged** into upstream `dev` as `2a41847` (merge commit, head `9ec7552`), 2026-12-06; #188 and #184 closed by the user.
* Base: `c10b81e1b9e2796f08a55c3dd3b59d7c866542db` = upstream `dev` tip (merge of #210, #191); previously `daa1723`
* Head: `9ec75526fc94358dbddd6f4f902da60ce4dfb5be` (four commits; previously `3f21bfa`, `3b3332c` on `daa1723`, `fe91a0b` on `f206f36`)

## Commits (own)

* `cb434cc` opal_phases(): phases from parameter names (#188) (was `c86b559`)
* `a9a6467` Phased Estimation article (#188) (was `813ee6f`)
* `3b3332c` Phased Estimation article: IO yellowfin AGE result (#188) (was `fe91a0b`) — the user's decision: one paragraph with the numbers stated (no cache, no extra files); article re-rendered, links to the IO yellowfin case study

## Decisions (user, via the orchestrator, 2026-12-05)

* `opal_phases(x, ...)` returns the validated cumulative list for
  `opal_update(x, phases = )`; needs resolved parameters and map (no
  build); errors: unknown names, non-whole or < 1 phases, a parameter fixed
  entirely by the map, and the phase validation (gaps; random effects not
  last).
* New article `vignettes/phased-estimation.qmd` under "Assessment
  workflow".
* Example model: the user first chose Opakapaka; the exploration below
  showed phasing does not help it, so the user asked for (1) the mechanics
  on Opakapaka with an honest framing and (2) an IO yellowfin AGE
  experiment to decide on a cached IO yellowfin section.

## Article (Opakapaka, fitted live; renders in ~2 min locally)

`opal_phases()`, summary, `opal_fit(verbose = 1)` per phase, one-phase vs
phased comparison, per-phase records with `par`/`active`, the explicit form
(holding `log_B0` again in phase 2), the two minima across phase plans with
`opal_multistart()`, and random effects (`rdev_y` random, `log_sigma_r`
freed alongside, one ~60 s fit) with the hyperparameter note as corrected
in #187. Rendered result of the multistart section (`opal_jitter(n = 7,
seed = 174)`, `newton_steps = 5`): one phase reaches the lower minimum
(1831.669) from 2 of 8 starts (jitters 1 and 2, as in #199); with
`par_sel` and `rdev_y` in phase 2 all 8 end at 1832.412; every fit passes
its checks. Counts in the text are computed inline from the fits.

## Opakapaka exploration (before the article)

* Jitters (scale 0.5, seed 1, 13 starts): one-phase and phased disagree on
  6 of 13, in both directions.
* `log_B0` start 10 / 12 / 14: one phase 1832.41 / 1831.67 / 1831.67;
  `par_sel` + `rdev_y` in phase 2: 1832.41 for all three; only `rdev_y`
  phased: like one phase. `log_B0` 6 or 7: both fail before a fit.
* The minima differ mainly in opt$par's 2nd `par_sel` element (matrix
  element [1, 2]; #199 calls it `par_sel[1]`): -2.18 vs -2.76.

## IO yellowfin experiments (read/fit only; files frozen for #191)

Settings: `io_yft_inputs()`, `io_yft_age_bounds()`, control eval/iter 1e4,
`newton_steps = 5`, `opal_check(gradient_tolerance = 1e-4)`.

First round (SS3's solution + `opal_jitter(n = 3, seed = 174)`):
* AGE: one phase reaches 14625.29 from 3 of 4 (jitter_2 → 14650.05);
  `par_sel` in phase 2 from 4 of 4; `par_sel` 2 + `rdev_y` 3 from 3 of 4.
* AGE-SF-NP (priors off): no fit passes the check under any plan (max
  gradient 0.007-1.04): unidentified parameters, not a phasing case.

Second round, AGE, SS3's solution + `opal_jitter(n = 12, seed = 174)`
(`io-yft-age-phasing.R`, table `io-yft-age-phasing.csv`):

| plan | at 14625.29 | at 14650.05 | other | check passes | conv 0 | median s |
| --- | --- | --- | --- | --- | --- | --- |
| one phase | 11 | 2 (jitters 2, 4) | 0 | 13 | 13 | 61.7 |
| `par_sel` in phase 2 | 12 | 0 | 1 (jitter_10: 14651.90) | 13 | 13 | 74.4 |

Phasing selectivity reaches the better minimum from one more start, and
finds a third minimum from another; it costs ~20% more time. Not a clear
improvement. (The container restarted during this run; the script resumed
from its saved rows.)

## Local verification (R 4.6.2, RTMB 2.0), head 813ee6f

* `devtools::document()`: man committed, then clean (`opal_phases.Rd`
  new; the family "See also" lists of the other workflow pages gain it).
* `test-opal-phases.R`: all pass, 0 warnings (opal_phases(): output shape,
  NA where the map fixes, same sets as hand-written, update keeps the
  identity; every error).
* Full `devtools::test()`: 533 test blocks, 4758 passed, 0 failed,
  0 errors, 4 skipped.
* `R CMD check --no-manual --ignore-vignettes --no-tests`: only the 2
  pre-existing NOTEs (examples run, incl. `opal_phases()`'s).
* vs `a01ff39`: default Opakapaka fit identical (opt, record incl.
  counts, identity); fixed-effect two-phase fit identical (opt, phase
  records minus elapsed).
* Vignette rendered with quarto (installed branch library): ~2 min; output
  checked against the text.

## Rebase onto daa1723 (#187 merged, 2026-12-05)

* Clean rebase (no conflicts; NEWS already had #187's entry from the
  merge). `man/` regenerated: no change.
* Full `devtools::test()`: 533 test blocks, 4758 passed, 0 failed,
  0 errors, 4 skipped.
* `R CMD check --no-manual --ignore-vignettes --no-tests`: only the 2
  pre-existing NOTEs.
* vs `daa1723`: default Opakapaka fit identical (opt, record incl.
  counts, identity); fixed-effect two-phase fit identical (opt, phase
  records minus elapsed).
* Article re-rendered with quarto against the installed branch: minima
  counts 2 of 8 (one phase) and 0 of 8 (phased), gap 0.743, IO yellowfin
  paragraph present, random-effects sigma_r 0.3037867.
* Force-pushed with lease (expected `fe91a0b`; no outside commits).
* PR #210 (#191) conflicts with dev in NEWS.md only: whichever of #188 /
  #210 merges second needs a NEWS rebase.

## Rebase onto c10b81e (#191 merged, 2026-12-05)

* Conflict in NEWS.md only (all entries kept, #188 first); `man/`
  unchanged.
* #191's changes do not touch what the article reads: it removed
  `io_yft_fit_polished()` from `data-raw/io-yft-setup.R`; `io_yft_inputs()`
  and `io_yft_age_bounds()` are unchanged, so the AGE inputs of the
  article's IO yellowfin paragraph (numbers from this track's own run) are
  the same. #191's NEWS agrees with them (AGE second minimum +24.8 in
  objective, B0 +12%: 14650.05 vs 14625.29). The case study still
  describes AGE. The article reads no IO yellowfin files.
* Full `devtools::test()`: 534 test blocks, 4795 passed, 0 failed,
  0 errors, 4 skipped. `R CMD check`: only the 2 pre-existing NOTEs.
  vs `c10b81e`: default and fixed-effect two-phase Opakapaka fits
  identical (opt, records minus elapsed, counts, identity).
* Article re-rendered: minima 2 of 8 (one phase) vs 0 of 8, gap 0.743,
  IO yellowfin paragraph, sigma_r 0.3037867.
* Force-pushed with lease (remote was `3b3332c`).

## Copilot review of PR #211 (9ec7552, 2026-12-06)

* Comment: the random-effects example starts from the bundled recruitment
  deviations, not the zeros the text describes. **Real**:
  `opaka_quickstart_inputs()$parameters$rdev_y` holds the SS3 reference
  model's deviations (`opaka_parameters$rdev_y`, from `ss.par`): 74 of 75
  non-zero, range -1.27 to 0.98. The text said "here zero recruitment
  deviations" and "the joint objective with zero deviations".
* Fix (new commit `9ec7552`, vignette only): `rdev_y` set to zero on a
  local copy of the parameters, with a sentence saying why. Effect in the
  rendered article: phase 1 objective 2011.277 -> 2168.929; final Laplace
  objective 1863.910 and sigma_r 0.3037867 unchanged.
* No R code changed, so no test or check rerun; article re-rendered
  (quarto, branch library at 3f21bfa's code). Pushed after fetch +
  ff-only (fast-forward).

## Open questions for the user

None.

## Hosted results

(pending)
