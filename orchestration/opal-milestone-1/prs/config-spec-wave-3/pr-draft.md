# CONFIG-SPEC: decisions of wave 3 and the conditions of fitting and plotting

Documentation only: `dev/CONFIG-SPEC.md`. No code, test or model output changes.

* **Section 9**: a table of the 15 condition ids that are raised after setup (attaching a fit, parameters at bounds, catchability, plots). They were in the code but not in the catalogue.
* **Section 10**: the changes decided for the new engine, one line each with the issue that makes them. Among them: the Dirichlet-multinomial fitted to unrounded data with its constant on the predictions only, which differs from Stock Synthesis (#300); one prior per shared value (#300); the default prior on the uncentred catchability (#302); the harvest-rate cap and its penalty (#351); the deviation map and the bias adjustment (#361). The entry on the double normal's joiners says what was measured and that stage 5 looks at it again.
* **Section 5.12a**: `a50` names for age-based selectivity, marked as decided for #348 and not in this version.
* **Appendix A**: the measured cost of `sdreport()` (10 to 17 s plus about 2 ms per value, not 0.06 s per value), and MCMC without optimiser bounds (#365).

The text marks what is decided but not built, so nothing here describes behaviour that a user cannot find. `test-opal-setup-catalogue.R` passes. The branch merges without conflict with #356, #357, #359 and #296.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
