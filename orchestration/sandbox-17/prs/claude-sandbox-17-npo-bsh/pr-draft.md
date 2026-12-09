# sandbox #17 (4/7): npo-bsh refitted under opal 0.2.0 (`02a0ad2`) and R 4.6.2

## Summary

* `NPO_BSH_REFIT=true` run of `case-studies/npo-bsh/scripts/03-convert-fit-npo-bsh-opal.r`
  under R 4.6.2 and opal 0.2.0 (`02a0ad2ffcbdee4dafcd811474ed40319cb2b430`).
  The stored fits (`npo-bsh-opal-fits.rds`) were model contract v5 and are
  now v6. The SS3 bridge (01) and profile (02) were not re-run.
* The cache's `session` records R 4.6.2, opal 0.2.0 and `opal_sha`
  (`RemoteSha`, else env `OPAL_SHA`).
* Script 03 now: calls `check_opal_contract()` on stored fits it reuses (and on
  the new ones); asserts that each fit's objective equals the sum of its
  weighted reported terms (`abs(unreported) < 1e-6`); stores a multistart
  table for O2 (see below). Its fit lines are otherwise unchanged.
* Vignette re-rendered (HTML + PDF): names the opal commit, notes that the
  length NLL uses unrounded counts, and reports the O2 multistart.
* `case-studies/npo-bsh/README.md`: build versions and the refit switch.

## Old vs new

Old: opal 0.1.2, R 4.5.3. New: opal 0.2.0, R 4.6.2. "Max grad" and "check" are
after the Newton polish. Elapsed is the script's timing of the whole fit.

| Fit | Objective old | Objective new | Rel. change | Max grad old → new | `opal_check()` old → new | B0 old → new | SSB2020/B0 old → new | Elapsed old → new (s) |
|---|---|---|---|---|---|---|---|---|
| O0 (no fit) | 1761.337179 | 1761.337179 | 0 | – | – | 349,989 | 0.56552 → 0.56552 | – |
| O1 | 1716.993086 | 1716.993086 | -6e-12 | 5.4e-4 → 1.6e-3 | fail → fail | 3.585e9 → 3.585e9 (bound) | 1.03167 → 1.03167 | 12 → 6.5 |
| O2 | 1442.480871 | 1444.596284 | +1.5e-3 | 1.6e-1 → 2.4e-2 | fail → fail | 419,109 → 545,880 | 0.6728 → 0.7677 | 774 → 8.1 |
| O1-noLF | -31.618308 | -31.618308 | 0 | 5.7e-11 → 7.4e-11 | pass → pass | 336,369 → 336,369 | 0.53379 → 0.53379 | 6.1 → 4.7 |
| O1-mid | 1554.990300 | 1554.990300 | 0 | 4.8e-9 → 7.3e-9 | pass → pass | 319,522 → 319,522 | 0.54941 → 0.54941 | 11 → 6.1 |

SS3 B2e: B0 349,989, SSB2020/B0 0.5355. Positive Hessian: unchanged
(O1 yes, O2 no, O1-noLF and O1-mid yes). F final is not stored by this case study.

The conversion tables (structural checks, SS3 reconciliation, selectivity
seeds, starting selectivity, growth fit) are identical to the committed
cache. O0 (the opal-vs-SS3 bridge) is unchanged; the opal-vs-SS3 trajectories
of the fits change only where the fits did (O2). O1's spawning biomass differs
by 4e-7 relative to the old cache (the unconverged B0 at its bound).

### What changed and why

* **O1, O1-noLF, O1-mid: same optima** (objective within 1e-11 relative).
  O1 is the fit the vignette already says does not find an interior optimum
  (B0 runs to its bound); it still does not, with the same objective.
* **O2: +2.1 in the objective (+0.15%), different non-converged state.**
  O2 did not converge before (gradient 0.16) and does not now (0.024); the
  vignette says its estimates are not to be read. Under 0.1.2 it took 774 s to
  stop at the iteration/function limit; now nlminb stops after 8 s (the
  R 4.6.2 `nlminb()` path, opal#170), at a point with a higher objective.
  Following the issue, I tried `opal_multistart()` with `opal_jitter()`
  (8 starts, scale 0.1, seed 1; now part of script 03, stored in the cache):
  the objectives range 1423.0–1444.6 in six distinct places, none a verified optimum. The
  lowest (1423.0) has B0 217,722 and depletion 0.158. The vignette reports this
  and keeps the fit from SS3's curves as O2 (as before), because no start is a
  credible estimate. **Open question for the orchestrator/user:** adopt the
  multistart best as O2 instead? I did not, since O2 stays a "shown for
  completeness" fit and the best start has depletion 0.16 against SS3's 0.54.
* **Likelihood tables (#155).** Reported `lp_lf` is now the sum of unrounded
  multinomial terms: O1 1460.27 → 1729.10, O0 1515.22 → 1790.83, O2 1206.73 →
  1475.59 (objective unchanged). Under 0.1.2 O1's objective exceeded the sum of
  its weighted reported terms by 269.2; under 0.2.0 the gap is 0 (script 03 now asserts
  `abs(unreported) < 1e-6` for O1, O2, O1-noLF and O1-mid, and the run passed).
  The vignette's table shows the new Length NLL; no text relied on the gap.
  `lp_cpue` and `lp_rec` are unchanged to 4e-5 (O1) .
* The vignette's text is computed from the cache; only the table and the
  O2 paragraph differ in meaning.

## Verification

* `NPO_BSH_REFIT=true` run of script 03 completed (~2 min, twice); the
  second run (with the multistart) reproduced the first to the last digit.
* `tests/testthat/test-npo-bsh-ss3-bridge.r` and
  `tests/testthat/test-ss3-to-opal-npo-bsh.r`: 0 failures.
* `quarto render` of `npo-bsh-ss3-to-opal.qmd`: HTML + PDF.
* The stored fits are contract v6 (`check_opal_contract()` passes).

## NEWS text (for PR 7)

* npo-bsh: cache, stored fits (now model contract v6) and vignette rebuilt under
  R 4.6.2 and opal 0.2.0 (`02a0ad2`). O1, O1-noLF and O1-mid reproduce their
  optima (objective within 1e-11); O2, which never converged, stops 2.1 higher
  in 8 s instead of 774 s, and its jittered-start check (new in script 03) finds
  several minima. Reported `lp_lf` is ~18% higher (unrounded counts, opal#155)
  and the objective now equals the sum of its weighted reported terms (it
  exceeded it by 269 for O1 under 0.1.2).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HPHZ94YGBWM4BvRLU
