# Notes: npo-swo (sandbox #17, PR 5)

* Runs: both variants ran in parallel on 4 cores. Logs are in the worker
  session's scratchpad (`refit-female.log`, `refit-sexavg.log`). Script 02
  took a few minutes per variant. The SS3 bridge (01) was not re-run.
* `opal_sha` comes from env `OPAL_SHA`: `RemoteSha` is empty for the
  git-clone install.
* Stored fits are read with `readRDS` (not `opal_read`).
  `check_opal_contract()` runs on every stored fit when they are reused
  (`!refit`). Checked on the new fits (pass) and on a copy marked v5 (stops
  with the refit message).
* The old caches were built with opal 0.1.3 (contract v6), so #155 is already
  in them: `lp_lf` is unchanged.
* No fit landed on a worse optimum, so `opal_multistart()` was not needed.
* `sel_fixed`: the same fixed parameters in both variants. Values of the
  "flat" ones move by up to 0.33 on opal's scale (female F8 col 2: -7.856 to
  -8.090), and in sexavg two flat parameters are found in the other order
  within one pass (eigenvalue order). These parameters are fixed because the
  likelihood is flat in them; O2b's objective agrees to 1.5e-9 relative.
* Tests: test-npo-swo-opal-cache.r, test-npo-swo-ss3-bridge.r and
  test-ss3-to-opal-npo-swo.r pass (no tolerance changes).
* quarto: the `typst-gather binary not found` warning is harmless (fallback);
  the PDF is built.
