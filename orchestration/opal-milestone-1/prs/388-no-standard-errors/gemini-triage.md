# Gemini review of #388 (8b4d69cf): triage, 2026-12-24

| Finding | Verdict |
| --- | --- |
| B1 `ignore.parm.uncertainty = TRUE` shows 0 for fixed effects and hides a bad Hessian | accept, must fix: fixed effects `NA`; such an `sdreport` says nothing about the Hessian, so a current check or opal's own Hessian test decides. This is the one case where opal tests a given `sdreport` itself |
| B2 an `sdreport` of another fit is accepted | accept, must fix: names of fixed and random parameters, and the fixed parameter values where the object has them; a tighter tolerance, tested so that a true `sdreport` of the fit always passes (saved and read, random effects) |
| S1 bound printed on the engine's scale although `cfg` is given | accept: a wrong value to paste |
| S2 lower or upper when both bounds are equal | accept |
| S3 four cases where the printed advice fails | accept all four; run the printed text in the tests |
| S4 a failing Hessian is replaced silently by a numerical one | accept: no standard errors, with the reason; a check that ended in an error counts as not passed |
| S5 six rules without a test | accept in full (user: test integrity) |
| S6, N1, N2, N3 | accept |
| N4 NEWS | no: entries are in the PR draft and enter NEWS at the release |
| Q1 standard errors at a point that is not the optimum | **with the user**; numbers below |
| Q2 `summary()` gives only two of the reasons | accept if small: name every stored reason; else with #398 |
| Q3 print only the advice that fits the model | accept: the verb for a fit with a configuration, the map for one without. It also solves S1 in part |
| Q4 the Hessian is computed twice | not here; noted for #398 and #301 |
| Q5 a tiny positive curvature passes | noted: such a parameter shows a huge standard error; the report of #398 lists it |

## Q1: how far from the optimum are standard errors still right?

Opakapaka quickstart, stopped after n iterations; distance = largest Newton step in units of its standard error (`study-unconverged.R`).

| Fit | Largest gradient | `opal_check()` | Distance | Standard error against the right one |
| --- | --- | --- | --- | --- |
| 10 iterations | 47 | fails | 13 | 0.59 to 11.5 times |
| 20 | 38 | fails | 1.7 | 0.76 to 11 |
| 40 | 16 | fails | 0.086 | 0.98 to 1.07 |
| 60 | 0.62 | fails | 0.0076 | 0.996 to 1.00 |
| default `opal_fit()` | 0.0058 | fails | 0.00005 | 1.00 |
| with Newton steps | 9e-12 | passes | 1e-13 | 1 |

The gradient alone is a poor guide: the default fit fails the check although its standard errors are right. The distance needs no second Hessian.

**Decided by the user 2026-12-24:** no standard errors when the estimated distance is more than 0.1 standard errors, with a message to continue the fit; 0.1 is a starting point, to be tested on the other models first. Estimated against true distance on the quickstart: 13 and 8, 1.7 and 4, then equal (0.086, 0.0076, 0.00014, 0.00005).
