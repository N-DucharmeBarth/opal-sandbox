# Triage of the Gemini review of #369 (21607e32), top-level orchestrator, 2026-12-23

| Finding | Verdict |
| --- | --- |
| 1 printed theta call fails or skips a fleet (rows absent, partly absent, shared with a fleet not named) | accept, blocking. The shared case is the reviewer's exception B; fix all three. Prefer a call that works (`weights(..., distribution = )` first where rows are missing; all fleets that share as `target`) |
| 2 short or NA `removal_switch_f` hides the message or gives a `split()` warning | accept |
| 3 message although `n_lf`/`n_wf` is 0 | accept: use the same condition as `.opal_composition_samples()` |
| 4 import without `log_wf_tau`: theta advice missing | accept |
| 5.1 `addtocomp` missing from an old list | accept as one sentence in the comment and CONFIG-SPEC; no guessing of the constant |
| 5.2 tolerance 1e-8 | keep; the comment gives the number |
| 5.3 NEWS | rejected: NEWS entries of 0.2.4 are in the PR text and go in with the release |
| 6 two digits (5% shown for 5.04%) | accept |
| 7 `skip_on_cran()` | accept where the test is fast |
| 8 "fitted fisheries with samples" | accept |
| 9 CONFIG-SPEC on bins | accept |
| Question 1, combining bins with the size still scaled down | the text says that combining bins helps but does not cure it while the sizes stay scaled down (Gemini: SD 5% too small instead of 14%), and that `var_adjust` belongs to the multinomial |
| Question 1, median over a fleet with small early and large late samples | **for the user**: name a fleet when at least a quarter of its samples lose more than 5%, instead of half. On io_yft and opal_baseline (25 fleet and type pairs) both rules name the same fleets (`median-or-quarter.R`) |
| Question 2, print the `weights(..., var_adjust = 1, n_cap = NA)` call | accept: one remedy alone does not help or makes it worse (theta fixed at 1 with full sizes: SD 37% too large) |
| Question 3, groups | noted for stage 11a |
