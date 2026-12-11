## DESIGN.md: catch findings from the sandbox MCMC test

Records the results of the sandbox test of catch methods under NUTS
(December 2026) in `dev/DESIGN.md`. Documentation only.

* **§5.6 Catch**
  * `"continuous"`: the smooth cap is inactive where the catch can be taken,
    and under NUTS the solved catch was exact at every draw.
  * `"pope"`: the smooth harvest-rate cap misses infeasible catch silently,
    so unmet catch is reported as a diagnostic.
  * Estimated F: its priors must leave stock size to the data. A
    hierarchical prior on log F moved depletion by about 20% in the test.
* **§8.2**: the estimated-F row asks for priors on F that do not inform
  stock size.
* **§9**: the catch-method decision notes that three Newton steps kept the
  catch exact under NUTS, at the lowest cost per effective sample of the
  methods tested.
* **§11**
  * Catch: the MCMC parametrisation question is partly answered (dense
    metric; rescaling has no effect under it; non-centred F cannot use it).
  * Framework: new question on bounding logistic selectivity slopes, or
    giving them a default prior.

NEWS: none (`dev/DESIGN.md` is build-ignored).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KGAEkcxj9tCV8cPZ7
