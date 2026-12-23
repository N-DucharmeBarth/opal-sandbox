# CONFIG-SPEC: decisions of wave 3 and the conditions of fitting and plotting

<<<<<<< HEAD
Documentation only: `dev/CONFIG-SPEC.md` and one row of `dev/DESIGN.md`. No code, test or model output changes. **Merge after #375**, whose `dev/ENGINE-SPEC.md` this text cites.

* **Section 9**: a table of the 16 condition ids that are raised after setup (attaching a fit, initial bias adjustment, parameters at bounds, catchability, plots). They were in the code but not in the catalogue.
* **Section 10**: the decided changes for the new engine that affect the tables of this specification, with the issue that makes each. Among them: the composition constant in proportion units (#352); the Dirichlet-multinomial fitted to unrounded data with its constant on the predictions only, which differs from Stock Synthesis (#300); one prior per shared value (#300); the default prior on the uncentred catchability (#302); the harvest-rate cap and its penalty (#351); the deviation map and the bias adjustment (#361); samples without catch (#298, #300).
* **Double normal joiners** (section 10 and DESIGN section 9): they stay as they are until stage 5, with corrected figures. An age-based curve differs by up to 0.036 between ages in quarters and in years on the bundled IO yellowfin age-based fit, not by 0.0016.
* **Section 5.12a**: `a50` names for age-based selectivity, also for the double Richards form, marked as decided for #348 and not in this version.
* **Appendix A**: the measured cost of `sdreport()` (10 to 17 s plus about 2 ms per value), and MCMC without optimiser bounds after stage 1b (#365).

Reviewed by Claude and by Gemini; all findings are answered. The catalogue and specification tests pass.
=======
Documentation only: `dev/CONFIG-SPEC.md`. No code, test or model output changes.

* **Section 9**: a table of the 15 condition ids that are raised after setup (attaching a fit, parameters at bounds, catchability, plots). They were in the code but not in the catalogue.
* **Section 10**: the changes decided for the new engine, one line each with the issue that makes them. Among them: the Dirichlet-multinomial fitted to unrounded data with its constant on the predictions only, which differs from Stock Synthesis (#300); one prior per shared value (#300); the default prior on the uncentred catchability (#302); the harvest-rate cap and its penalty (#351); the deviation map and the bias adjustment (#361). The entry on the double normal's joiners says what was measured and that stage 5 looks at it again.
* **Section 5.12a**: `a50` names for age-based selectivity, marked as decided for #348 and not in this version.
* **Appendix A**: the measured cost of `sdreport()` (10 to 17 s plus about 2 ms per value, not 0.06 s per value), and MCMC without optimiser bounds (#365).

The text marks what is decided but not built, so nothing here describes behaviour that a user cannot find. `test-opal-setup-catalogue.R` passes. The branch merges without conflict with #356, #357, #359 and #296.
>>>>>>> origin/main

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
