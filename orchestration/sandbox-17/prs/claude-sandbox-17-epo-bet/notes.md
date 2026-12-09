# Notes: epo-bet (sandbox #17, PR 3)

* Runs: refit log /tmp/epo-refit2.log (session-local). Refit ~8 min total
  (O1 66 s, O2 7 fits ~80 s each, noComp 48 s). Whole 02 script ~12 min.
* `opal_sha` came from env `OPAL_SHA` (`RemoteSha` is empty for the git-clone
  install).
* Stored fits are read with `readRDS` (not `opal_read`); `check_opal_contract()`
  is called on the O1/O2 objects when reused (they carry
  `$model$scientific_version`, v6).
* First (single-start) refit gave O2 6180.923; `opal_multistart()` run on the
  stored fit confirmed 6169.818 as the best of eight starts (log not kept; the
  table is in pr-draft.md). The script's own jitter loop (`include_start = FALSE`,
  `jit[nm]` as one-element named list for `opal_fit(start=)`) replaces it.
* Old O2 had no Hessian and gradient 5.4e-2; the new best has gradient 0.2
  (polish step rejected). Choosing the fit with the lowest gradient on the same
  ridge (jitter_5, 3.1e-3, 6169.818033) is an alternative; left at lowest
  objective.
* Tests run: test-epo-bet-ss3-bridge.r, test-ss3-to-opal-epo-bet.r (pass).
* `.quarto/` is ignored; HTML/PDF rendered from /tmp cwd with quarto from
  /opt/renv46.
