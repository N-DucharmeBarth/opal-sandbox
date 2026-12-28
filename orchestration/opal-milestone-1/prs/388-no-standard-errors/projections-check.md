# `project_dynamics()` and `get_cor_pairs()`: invalid uncertainty? (#388)

opal `dev` 59bd47ab. Report only; nothing in opal changed.

**Conclusion: a defect, in both.** With a parameter at a bound, both use the
Hessian as if the parameter were free, and say nothing. With a Hessian that is
not positive definite, `project_dynamics()` returns nothing (good) but can stop
with a bare matrix error, and `get_cor_pairs()` returns a table of `NA` rows.

## Held at a bound

Opakapaka quickstart. Bound one SE below the estimate, so it binds. **A** is
the fit with the bound, **B** the same model refitted with the parameter fixed
at that value (same optimum, objectives equal). 2000 draws, projection years
1, 3 and 5, same future inputs, no future recruitment noise. Two seeds of one
model differ by 2-3% in SD and up to 0.5% in the median.

| Held | Draws beyond the bound | Biomass SD, A / B (years 1, 3, 5) | Median, A vs B | `get_cor_pairs()` above 0.9: A; B |
| --- | --- | --- | --- | --- |
| `log_B0` | 48% | **1.65, 1.58, 1.78** | -0.3% at most | none; none |
| first logistic slope, `par_sel[1, 2]` | 49% | 1.00, 1.00, 1.00 | -0.1% at most | **`par_sel1~par_sel2` -0.95**; none |
| `log_cpue_q[2]` | 49% | 1.00, 1.00, 1.00 | -0.2% at most | none; none |
| all three | 48%, 49%, 49% | **1.58, 1.53, 1.72** | -0.1% at most | **`par_sel1~par_sel2` -0.94**; none |
| control: the unbounded fit against the same parameters fixed at their estimates | - | `log_B0` 1.67, 1.60, 1.81; slope, `q` 1.00; all three 1.59, 1.54, 1.74 | -0.3% at most | none; none |

* A's spread is that of a model where the held parameter is **free**: with
  `log_B0` held, SD 113, 144, 162 against 119, 151, 171 for the unbounded fit
  and 69, 91, 91 for B.
* About half the draws are on the far side of the bound, values the fit was
  told are not allowed. Nothing truncates them.
* How much it matters depends on the parameter: large for `log_B0`, nothing
  seen in biomass for the slope or `q`, which hardly move it. The median did
  not move in any case here.
* `get_cor_pairs()` reports a pair that involves the held slope and is not
  there once it is fixed (at the same point B has none above 0.9).
* Through the object: `opal_fit()` with the bound passes its check with the
  `opal_converged_at_bounds` warning, which itself says Hessian-based
  uncertainty for the parameter is unreliable; `opal_project(uncertainty =
  "mvn")` on that fit then says nothing.

## Not positive definite

| Case | `project_dynamics()` | `get_cor_pairs()` |
| --- | --- | --- |
| singular (one row and column of the Hessian set to 0, constructed) | stops: "Hessian is singular ... Run check_estimability()" | stops with the same advice |
| indefinite (quickstart at a point off the optimum, 32 negative eigenvalues) | stops: "the leading minor of order 4 is not positive" (from `chol()`) | **returns rows of `NA`** (about 100), with the warning "diag(V) had non-positive or NA entries" |

A nearly flat Hessian whose smallest eigenvalue is just above or below zero
(the #388 review's cases) was not run.

## Other users of the covariance (search of `R/`, `vignettes/`, `dev/vignettes/`)

| Place | Same question? |
| --- | --- |
| `project_dynamics()`, so also `opal_project(uncertainty = "mvn")` | yes, above |
| `get_cor_pairs()` | yes, above |
| `opal_estimates()` | #388 (PR 394) |
| `RTMB::sdreport()` called directly in `dev/vignettes/` (`opakapaka`, `projections`, `projections_opakapaka`) | yes if their fit had a held parameter; not opal's code |
| `opal_bias_adjust()`, `methot_taylor_ramp()` | no: they leave a held deviation out of the Hessian and test positive definiteness (read, not run) |
| `check_estimability()` | uses the Hessian to diagnose, gives no uncertainty |
| MCMC (`opal_mcmc()`, `uncertainty = "mcmc"`, `project_rec_devs()`, `project_selectivity()`) | no covariance from the fit (read, not run) |

## Proposal

Follow #388's rule, with the same tests and words as `opal_estimates()`:

1. `project_dynamics(uncertainty = "mvn")`: if any parameter is held at a bound,
   or the Hessian is not positive definite, stop with a classed error that names
   them and the ways out (fix the parameter at the bound and take it out of the
   bounds, or use MCMC).
2. `get_cor_pairs()`: the same error. It takes only an RTMB objective, so it
   does not know the bounds: give it a `bounds` argument, or accept an
   `opal_obj`.
3. The legacy data-list form of `project_dynamics()` has no bounds either; only
   the positive-definite test can apply there, unless bounds can be passed.

The alternative for 1 is to hold those parameters fixed and draw the others
given that (which is B, and is valid). It loses less, but it is a different
rule from #388's, so it is the user's choice.

## Limits and a side finding

* One small model, bounds made to bind, multivariate normal draws only. With
  future recruitment noise the SD ratio of projected biomass would be smaller.
  Draws are not the same numbers in A and B (their dimensions differ); the
  seed-to-seed row is the yardstick.
* **The quickstart's default start ends in a local minimum:** objective
  1832.412 (slope -2.18), while a start with slope -2.76 reaches 1831.669; both
  pass `opal_check()`. The study uses the lower one.

Scripts: `study/projections/` (`projections-check.R` for the first table,
`nonpd-check.R` for the second and the object path; run there with `OPAL_LIB`
pointing at a library with opal 59bd47ab).
