# Stage 1a clean-up: faster tests and two condition classes

## What this changes

No model result changes. Three slow test files run faster, the test-time table is refreshed, and two conditions that had no class get one.

**Tests.** Every expectation and tolerance is kept; a few are added.

* `test-selectivity-units.R`: the three tests that attach the stored age-selectivity fit share one attached fit.
* `test-setup-start-messages.R`: the io_yft start test runs to 1988 from the whole period's starting values (same step, rates and fleets; fewer values, so other non-finite counts). The two tests of the legacy baseline use the three or four samples around each fleet's median size (52 of 1762); the large-n message is word for word the one the whole tables give, and the rule also runs on the whole tables.
* New small tests: the large-n rule goes by the median against 1000, and a term with only some non-finite values is named.
* `test-truncate-tails.R`: the import test prepares five samples of each fishery (those with the most and the least fish below the range), so the same fisheries are named. It now also checks that the fleet it leaves out was named, and compares the shares on the whole tables.
* `CONTRIBUTING.md` says that test integrity comes before test speed.
* `tests/testthat/_test-times.csv` is the artifact of `dev` 59bd47ab (run 51455329780), values unchanged. It was measured before the change above, so the three files will read as faster.

Seconds on one machine (before, after): selectivity units 221, 65; setup start messages 134, about 80; truncate tails 68, 18. **The first two can still be above 60 s in CI**: their time is mostly taping two large models twice each, which the checks need.

**Conditions.** The error when the retried attach of a random-effect fit also fails now has class `opal_fit_attach_failed` (and `opal_condition`; it no longer has `simpleError`). The `converged_at_bounds` and `posterior_at_bounds` warnings also carry `opal_condition`. Message text and when they appear are unchanged. CONFIG-SPEC section 9 and the help list them; the catalogue test now also reads ids given to `.opal_condition()`.

NEWS entry:

* The error when a random-effect fit's retried attach also fails has class `opal_fit_attach_failed`; the `opal_converged_at_bounds` and `opal_posterior_at_bounds` warnings also have class `opal_condition`.

Test-time rationale: none needed if the report does not warn; the three files only get faster.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally (run as `R CMD check`, without vignettes and manual)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JTvPMKTm4Zuyi2Fb7
