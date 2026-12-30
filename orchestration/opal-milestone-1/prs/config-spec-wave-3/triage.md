# Triage, PR 376 (fixes wait for the Gemini report, then go in one push)

| Finding | Verdict |
| --- | --- |
| B1 joiners "up to 0.0016" | accept; reproduced (`joiner-size.R`, the reviewer's example gives 0.0047). Peak in the middle of the ages: median 0.0004 to 0.003, 95% below 0.006, largest 0.015. Peak in the last 10% of ages: no bound, the form itself breaks down there. DESIGN section 9 says "up to 0.002": corrected in the same PR |
| S1 "no id" sentence | accept |
| S2 `init_bias_adj_default` | accept; confirmed on `dev` (#358) |
| S3 `attach_eval_error` | accept after a look at the code |
| S4 incomplete decided list | accept: opening sentence plus the first three additions |
| S5 MCMC row | accept |
| S6 double Richards names | accept |
| Nits | accept all; the ENGINE-SPEC one goes to #296 |
| Merge order | 375 before 376 |

# Gemini review (same head)

It found B1, B2, B3, S1, S2 and N1 of the Claude review again, and more:

| Finding | Verdict |
| --- | --- |
| B1 conditions | accept; the sentence points to the other tables, which have the #357 and #359 ids since their merge |
| B2 double Richards names | accept |
| B3 joiners | accept; reproduced: 0.036 on `io_yft_age_sf_fit`, 13 of 16 fleets above 0.002; `opal_baseline` 0.0019 (cm, mm) and 0.042 (cm, inches) at the package's parameters. New: length-based curves with a limb narrower than a bin |
| B4 bias adjustment | accept. The 1/m of legacy shared deviations is an error in ENGINE-SPEC R35/R36: sent to the 1b orchestrator |
| B5 no-catch samples | accept; new. #298 added |
| S1 `share` | fixed by PR 375, not here (same lines) |
| S2 q prior, cap | q prior in DESIGN fixed by PR 375; the rest accepted |
| N1 | accept |
| Question 1 | with B4 |
| Question 2 joiners decision | told to the user with the new number |
| Question 3 class of the second attach error, 4 `opal_condition` on `*_at_bounds` | small code issues, after 0.2.4 (OPEN-ITEMS) |
| Question 5 catalogue test over all ids | with #348 |

Fixes: bb07c6bf on `tmp-376-review-fixes` (rebased on dev 1e212697).
Fix check: go; four wording points taken. PR branch moved to af6b54eb.
