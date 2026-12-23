# Triage of the Gemini review of release 0.2.4 (8012cb8d), top-level orchestrator, 2026-12-23

No number differs from 0.2.3; the Windows checksums and files are right. All findings accepted. Fixes go on `release-0.2.4`; what `dev` shares comes back with `main-into-dev-0.2.4`.

| Finding | Ruling |
| --- | --- |
| 1 (blocking) a fractional step index stops `opal_fit()` | accept as proposed: read indices as the likelihood does, and the whole check may never stop a fit. A test with real bad input for **every** new check of the release that "only informs" (#358, #368, #369, #380, #357, #359): wrong types, fractions, NA, wrong lengths, missing fields |
| 2 `opal_bias_adjust()` on an old fit just outside a bound | accept |
| 3 all adjustments 0: vector not written, false note | accept: written whenever such deviations are estimated |
| 4 unclassed warning in `opal_read()` | accept: class `opal_makeadfun_args_duplicate`, in the NEWS list. Then check by script that every warning new since 0.2.3 has a class and is in the list |
| 5 workspace length grid on `rebuild = TRUE` | accept |
| 6 `$` matches a longer name | accept; look for the same in the other new checks |
| 7 combining weight bins needs `wf_upper_edge` | accept: said in the message for weights, with a test that follows it |
| 8 a prior with weight 0 is refused | accept |
| 9 fisheries with lambda 0 are named | accept, one rule for "fitted" in all these checks. On `dev` too (PR 386): with `main-into-dev-0.2.4`, not in the open PR |
| 10 wording on `-Inf` catch | accept |
| Question 1, shared random deviations with b above 1/m | accept: the existing warning also covers it, for integrated or sampled deviations only (mean recruitment 6.5 to 12.6% too low in the examples; correctness comes first). Not for penalised fits. If a bundled example or article gets it, report before adding |
| Question 2, `simulate()` of shared deviations | documented; right in the new engine (R35) |
| Question 3, ramp at a step on its bound | later, with #361; in `OPEN-ITEMS.md` |

## Notes of the 0.2.4 orchestrator

* The gap behind finding 1: the test replaced the inner function by an error, so everything after it was never tried with bad data. Hence real bad input for every new check, not only this one.
* "Fitted" is one rule for all new checks: `use` / removal switch as the likelihood reads it (`is.na(removed) | removed == 0`), and a lambda that is not 0.
* One commit per finding or group, so that what dev shares can be picked.
