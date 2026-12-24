# Triage of the Gemini review of #299 (6985d453), 2026-12-24

The saved review has the user's local paths removed; nothing else is changed. Its own engine agrees with ours to 7e-16 on 60 random models, 0.2.0 to 3e-15, tape reuse exact. One blocking finding, in setup. No fit of today's opal is affected: nothing uses the engine before #301.

| Finding | Ruling |
| --- | --- |
| B1 `M = 0` passes setup when M is one value without a basis | accept: check M at the last age from the curves at the starting values, for every form. Also M below 0 or not finite. Say what `dev` does with the same configuration |
| S1 walk over some of the steps: `vulnerable` shifted, recruits 0 | accept: NA for what was not walked, never a shorter vector |
| S2 `.opal_catch_not_taken()` silent without history | accept (internal error) |
| S3 return of a catch method checked once, and not in its shape | accept: every event, dimensions and lengths. Measure the cost of building the tape before and after |
| S4 forms without parameters; matrices and wrong inner types | accept |
| S5 curves calculated again for each biology row | accept (R15); equality to the last bit with the present result, and tape length before and after |
| S6 36 breaks unnoticed | accept: Gemini's four tests after the separate author has checked every value by hand; `test-spec-299-cap.R` 326 to 344 get hand-calculated `V` and cap. Then all three mutation lists again. The ten with `biology = 1` matter most: one model in which growth, weight, spawning potential AND selectivity change between steps |
| N1, N3, N4, N5 | accept. N3: check each citation at its source; MULTIFAN-CL is Fournier, Hampton and Sibert (1998), as in PR 399 |
| N2 missing deviation row | accept: left out of the map, so 0; as R33 |
| D1 `scale` for a user's own rates and ages; D2 growth for length-dependent M without length bins | not in #299: to #305 and #384, with the examples of the review |
| D3 the two extra elements of `par` for forms with slots | write it in the header of `R/opal-forms.R` now |
| D4 double normal with its peak at the first bin | checked on `dev`: setup refuses it with a clear message, so no NaN reaches a user. But opal's own default start lands there when the largest catch at length is in the first bin, and then the default model does not set up. For #390 or #305: move the default start inside |

**Order.** Part 2 of #298 final, then this rebased on it, then the lost-catch penalty (#351) as its own commit. Reviewer on the changes, extended suite and R CMD check on the final head.
