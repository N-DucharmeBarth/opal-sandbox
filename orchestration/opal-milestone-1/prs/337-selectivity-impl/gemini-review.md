# Gemini review of PR 345 (#337 step b) at 54a3d39: condensed and triaged (2026-12-18)

Run by the user. Full suite on Windows R 4.6.2: 12,789 pass, 2 unrelated Windows failures (test-test-times-report.R, `Rscript VAR=val`). Both IO yellowfin articles render. Objective identity verified on opakapaka, io_yft, opal_baseline.

| Id | Finding (verified by Gemini) | Triage |
| --- | --- | --- |
| B1 | opal_estimates() checks data$age_a, but opal_model() evaluates age selectivity on seq(min_age %||% 1, length n_age): silent 1-year shift when age_a is NULL and min_age differs; false opal_estimates_config on a fit built from the same cfg (legacy age_a 2:44 with min_age 1); unclassed crash when cfg has no n_age | accept: compare against the grid the engine evaluates; guard missing n_age/min_age with the classed error |
| B2 | width guard runs after de-duplication by engine_name: shared estimated slots read pre-fit cfg init (false or missed width messages; a version whose only estimated slot is shared is skipped); double_richards descending_offset > span says "flat" instead of "still rising" | accept: guard on the per-version table before de-duplication, fixed slots from the fit where available; one shared message helper with setup |
| B3 | finite but extreme natural values (init 5e-324 on a log slot, 1e308 location with s < 1; lognormal par1 5e-324; dnwidth par2 1e308) pass opal_setup() and give -Inf/Inf engine values: unclassed errors in opal_obj()/opal_rtmb(); breaks the setup fuzz property | accept: check the converted engine init and prior parameters are finite (all selectivity rows with a grid), setup_parameter_value / setup_prior |
| S1 | opal_estimates() never called in tests; empty-selectivity return before the cfg check; sdreport() run before validating cfg; sdreport = FALSE crashes unclassed; NaN warning leaks | accept all three parts; tests on opaka_quickstart_fit, single par_sel, double_richards, invalid cfg/sdreport |
| S2 | clamp message's objective-change figure ignores prior_mapped_only, lambdas$prior and clamped prior par1 | accept |
| S3 | test-opal-legacy.R still builds io_yft in the default tier (init_from objective); 272.8 s vs 157 s baseline | accept: io_yft half to the extended tier; refresh the _test-times row |
| S4 | config_format docs say 1 (R/opal-config.R, man, CONFIG-SPEC 5.2); spec rows for config_default_priors and verb_form_values lag the messages; 5.12a "Fit outputs" still says step (b) does what was deferred to #342; NEWS.md unchanged | accept 1 and 2; the "Fit outputs" text should say deferred to the #342 follow-up; NEWS: by convention in the PR text (pr-draft), no change |
| N1 | opal_from_legacy() unclassed subscript error when len_mid is present without bin scalars | accept |
| N2 | slot error lists "slots: ." for a form with no named slots | accept |
| N3 | age-selectivity data-derived starts shifted by dt - min_age (pre-existing, #246; visible now in natural years) | accept (small, and now user-visible) |
| N4 | "nearly still rising" wording; L95 vs A95 on age; "1 selectivity slots"; stale comment; surviving branch mutants in the double_richards/double_normal guards | accept |
| DQ1 | partition-group offset rows (group != "all", stage 11a) are checked as natural values | cheap now: restrict the natural-value checks, the describe and the width guards to group "all"; else route to 11a |
| DQ2 | parametric deviations by named slot (stage 5) | route (gap-routing, with the earlier D2) |
| DQ3 | 1b engine evaluating priors on each row's transform shifts lp_prior by a grid constant | route to 1b objective-equivalence checks |

Source split (wave stats): Gemini found 3 blocking that the v2 pre-PR review (0 blocking) and the Opus stand-in round (0 blocking) missed: all three are entry paths or extreme inputs (age grid from legacy data, shared slots in the estimates path, subnormal values).
