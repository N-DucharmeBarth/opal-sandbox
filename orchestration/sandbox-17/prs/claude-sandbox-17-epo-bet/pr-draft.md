# sandbox #17 (3/7): epo-bet refitted under opal 0.2.0 (`02a0ad2`) and R 4.6.2

## Summary

* `EPO_BET_REFIT=true` run of `case-studies/epo-bet/scripts/02-convert-fit-epo-bet-opal.r`
  under R 4.6.2 and opal 0.2.0 (`02a0ad2ffcbdee4dafcd811474ed40319cb2b430`,
  contract v6). The stored fits were v5 (opal 0.1.2) and are now v6. The SS3
  bridge (01) is not re-run.
* Caches record R 4.6.2, opal 0.2.0 and `opal_sha` (`RemoteSha`, else
  `OPAL_SHA`, as in io-yft). Script 02 calls `check_opal_contract()` (PR 1)
  on stored fits it reuses.
* Issue comment 3: the "objective larger than the sum of the weighted terms"
  bullet is removed from the README; the `unreported` column is replaced by
  `stopifnot(abs(unreported) < 1e-6)` (passes for every fit); the fits table,
  its caption and the limitations bullet in the vignette are updated.
* **O2 is now fitted from the default start and six jittered starts**
  (`opal_jitter(scale = 0.05, seed = 11)`), keeping the lowest objective;
  every end point is stored in the cache (`o2_starts`) and described in the
  vignette. The single default-start fit lands on a worse point (below).
* Vignette re-rendered (HTML + PDF/typst). Tests `test-epo-bet-ss3-bridge.r`
  and `test-ss3-to-opal-epo-bet.r` pass.

## Old vs new

Old: opal 0.1.2, R 4.5.3. New: opal 0.2.0, R 4.6.2. Max gradient is after the
Newton polish. F final is the largest harvest rate at age in the last
quarter (`hrate_ysa`).

| Fit | Objective old | Objective new | Rel. change | Max grad old → new | `opal_check()` old → new | B0 new (rel. change) | SB/SB0 final old → new | F final | Elapsed old → new (s) |
|---|---|---|---|---|---|---|---|---|---|
| O0 | 6520.792841 | 6520.792841 | 0 | – | – | 374,298 (0) | 0.34231 → 0.34231 | – | – |
| O1 | 6369.846729 | 6369.846729 | 0 | 1.9e-11 → 3.1e-11 | pass → pass | 427,626 (-1.8e-15) | 0.33342 → 0.33342 | 0.026129 (same) | 292 → 66 |
| O2 | 6169.838655 | 6169.817980 | -3.4e-6 | 5.4e-2 → 2.0e-1 | fail → fail | 451,135 (+4.2e-5) | 0.35404 → 0.35403 | 0.027747 (old estimates: 0.027736) | 3141 → 76 (best fit; 7 fits: 65-87 each) |
| O1-noComp | -6.538201 | -6.538201 | -1.7e-14 | 3.6e-9 → 5.0e-9 | pass → pass | 382,806 (1.9e-13) | 0.29729 → 0.29729 | – | 83 → 48 |

Opal-vs-SS3 tables (SS3 B0 374,298, SB/SB0 0.2486): O0, O1 and O1-noComp
are unchanged to 1e-12 relative, so every opal-vs-SS3 number in the vignette
for them is unchanged. O2's B0 is 20.5% above SS3's (was 20.5%), depletion
0.3540 (was 0.3540). The catch-timing replays, the conversion checks,
growth fit and seed checks are equal (`all.equal` at 1e-6) to the old cache.
Reported `lp_lf` is about 2.3-2.4k higher than the old cache's in every fit
with compositions (O1 4032.6 → 6335.0): opal#155 (0.1.3) reports unrounded
fractional counts. `lp_cpue` and `lp_rec` are unchanged. The objective is
now equal to the sum of the weighted reported terms (asserted to 1e-6; it
differed by 2,302 for O1 under 0.1.2).

## Explaining changes beyond 1e-6

* **O0, O1, O1-noComp**: no change (≤ 2e-14).
* **O2: the single default-start refit landed on a worse point.** Fit from
  O1's estimates under 0.2.0 / R 4.6.2 it stops at 6180.923 (B0 389,083;
  `nlminb` "false convergence (8)"), 11.1 above the old fit. Before
  accepting it, `opal_multistart()` (seven fits from `opal_jitter()` starts
  plus the old estimates) found: 6169.818 from three starts (B0 451,024-451,140),
  6169.839 from the old estimates, 6169.991 and 6170.314 on the same ridge,
  and 6180.922 only from the default start. The script now fits O2 from the
  default and six jittered starts and keeps the lowest objective
  (6169.817980, 2.1e-2 below the old fit; a slightly different point on the same
  flat ridge, so -3.4e-6 relative in the objective and +4.2e-5 in B0). O2
  fails `opal_check()` as the old fit did (its Hessian is not positive
  definite; the best fit's gradient is 0.2, others on the ridge reach
  3e-3): it is shown "for completeness only" in the vignette, as before.
  The cause of the shift is the optimizer path (R 4.6.2 `nlminb()`, #170;
  atomic matmul, #172), not the model.
* **Elapsed** is 4-40x shorter (O2 3141 → 76 s per fit): opal#172's atomic
  matmul and RTMB 2.0.

## NEWS text (for PR 7)

* epo-bet case study rebuilt under opal 0.2.0 (`02a0ad2`) and R 4.6.2: O0, O1
  and O1-noComp reproduce the 0.1.2 fits (≤ 2e-14 relative); O2 is fitted from
  jittered starts because the default start stops 11 objective units above
  the ridge's optimum; the objective now equals the sum of reported terms
  (opal#155), and the "unreported" gap is removed.
