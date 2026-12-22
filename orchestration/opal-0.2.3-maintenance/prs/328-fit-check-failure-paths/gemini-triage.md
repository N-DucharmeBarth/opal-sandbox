# #328 Gemini review triage (orchestrator, 2026-12-17)

Reviewed head d2920ec. Full report pasted by the user in the project thread.

| Id | Finding | Decision |
| --- | --- | --- |
| B1 | pre-0.2.1 legacy opal_fit saved with intern = TRUE or integrate (which need random effects): TMB stripped the random block, parList() shifted later blocks and left NA, so stored `parameters` are wrong and the snippet fails in opal_obj() ("without NA values") | fix, honest-message option: when a legacy fit drops `intern` or `integrate` and has random effects (or any NA in stored parameters), do not offer `y$parameters`; the advice says the stored parameters of such fits are unreliable (layout shifted) and the snippet takes the user's own starting `parameters`, with the rest (data, map, random, bounds rule) as now. Do not reconstruct from opt$par. Test with a fixture built by a real RTMB::MakeADFun(random = "log_cpue_q", intern = TRUE) with an estimated block after log_cpue_q, and the same for integrate if TMB allows it cheaply |
| S2 | snippet keeps `model` only if it is exactly a bundled name; opal_obj() accepts aliases ("opal-baseline", "Baseline", "OPAKA") | fix: decide with the same normalisation as .resolve_bundled_model(), sharing one alias source (also DQ2) |
| S3 | .opal_read_check_args() runs on a raw legacy file before makeadfun_args name validation; `list(TRUE, intern = TRUE)` gives invalid snippet code instead of the old "non-empty, unique names" error | fix: return early unless a list; validate named list first |
| S4 | `listed` branch untested (n <= 5 never shows the pointer); stale or errored fit check in opal_mcmc() untested | fix: add the tests (7-row at_bounds, listed = FALSE; stale and errored validation$fit) |
| N5 | needless skip_if_not_installed("posterior"); trailing comma in capture_warnings() | fix |
| N6 | scope = "mcmc" errored metrics not pinned; comment names one class only | fix |
| DQ1 | v3 records from 0.2.2 keep NULL status until re-checked | intended (same as #322); one NEWS sentence |
| DQ2 | duplicated alias list | fixed with S2 |
| DQ3 | .opal_warn_tempered() before argument checks in opal_mcmc() | leave; out of scope |
