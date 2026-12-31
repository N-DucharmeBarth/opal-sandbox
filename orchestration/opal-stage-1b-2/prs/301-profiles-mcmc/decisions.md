# Part C of #301: rulings on the plan (orchestrator, 2026-12-31) *(all proposed)*

1. **Order:** C3 (MCMC) does not wait for #361. The warning on b below 1 for sampled deviations stays until then, and the draws store the b they were sampled with.
2. **Profile points** are stored without `config` and `engine_inputs`; `opal_derived()` puts them back. The stored point says what is pinned, inside its identity. A point given to the user is a whole object that `opal_report()`, `opal_check()` and `opal_estimates()` can read.
3. **Grid scenarios:** configurations only.
4. **Benchmark harness on the new engine:** a pull request of its own, after C2, because it changes the workflows and the baselines.
5. In all three: no outputs with standard errors for every start (#303); points with nothing free are evaluated; gate labels as in OPEN-ITEMS (`get_cor_pairs` #310, `plot_composition` #311).
6. Reviews as for the other parts of #301: usual review, design and breaking review, then Gemini.
