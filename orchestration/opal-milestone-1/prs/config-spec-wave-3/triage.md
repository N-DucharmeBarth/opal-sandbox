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
