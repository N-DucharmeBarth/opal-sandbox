# Gemini review of the cleanup PR (338-milestone-1-cleanup aa5c986): condensed and triaged (2026-12-18)

Run by the user on Windows, R 4.6.2: 13,153 pass; one unrelated Windows failure (test-test-times-report.R:292, renv autoloader in a subprocess).

| Id | Finding (verified by Gemini) | Triage |
| --- | --- | --- |
| B1 | opal-legacy.R:1305-1323: a random flag on a fixed rdev row (ignored when estimated rows exist) still skips the bounds of the whole parameter, so with any non-default bound the bounds have 52 values for 126 parameters and opal_build() fails with opal_bounds_layout; the test never built | accept: decide is_random once (flags on estimated rows only) before the bounds branch; test with a non-default bound and opal_build() |
| B2 | .opal_validate_index_q_length() skips data lists with no n_index and no cpue_data$index (wcpo_bet_data, small_opal_object()): length-0 log_cpue_q crashes in C++, extra values have zero gradient; "1 indices" wording | accept: NULL n_index means 1 as the engine does; invalid non-NULL values left to get_lambdas(); grammar; add wcpo_bet to the spec test cases |
| S1 | opal_build() resolves default parameters without the q-length check: bundled baseline defaults (4 q) on data cut to one index build with 3 phantom zero-gradient q; the round 2 test passed for the wrong reason | accept, ruling: default-origin parameters are sized to the data (log_cpue_q to the engine's index count, recycling the first value); supplied parameters are checked as now. The round 2 case then builds a consistent object; the test asserts length(log_cpue_q) equals the index count and that every q has a non-zero gradient |
| S2 | .opal_normalize_bounds() checks names(bounds$lower) but not names(bounds$upper): reversed upper bounds give a misleading error or are silently relabelled | accept: check both, opal_bounds_layout |
| S3 | test-cleanup-338.R takes ~57 s (a full opaka fit, two baseline builds) while _test-times.csv says 1.85 s | accept: small_opal_object() / opaka instead; refresh the row |
| S4 | benchmark_updated_metadata(NULL, run) omits cpu_models and measurement_runs | accept |
| N1-N5 | empty "()" with 0 estimated parameters; stale comment above .opal_catch_remedies; bounds_layout doc wording in ?opal_build and CONFIG-SPEC; plural wording for an inert prefix matching several arguments; unused local in a spec test | accept all |
| DQ1 | catch = FALSE also skips NA/NaN/+Inf, which can never be evaluated: plots of an unbuilt object with them fail with bare engine errors | accept: catch = FALSE exempts only -Inf; NA/NaN/+Inf still raise opal_data_catch_invalid |
| DQ2 | the legacy remedy starts from x$parameters, the estimates under the invalid catch | accept: add "(or your starting parameters)" to the snippet text |
| DQ3 | duplicate supported abbreviations in makeadfun_args (r and ri) pass opal_obj() and fail inside MakeADFun at build | accept if cheap: reject at opal_obj() with the existing classed error; else backlog |
| DQ4 | length checks for log_cpue_tau, log_cpue_omega, cpue_creep | backlog |
| DQ5 | cpu_models keeps an older CPU after repeated subset runs | accepted as an upper-bound provenance list; document in the script |

Source split: Gemini found 2 blocking after the v2 pre-PR review (0 blocking), its fix check, the Opus stand-in round (0 blocking) and its fix check. B1 is in code the PR added from a held nit (#242 N3); B2 is the bundled wcpo_bet layout that the spec tests left out of their cases.
