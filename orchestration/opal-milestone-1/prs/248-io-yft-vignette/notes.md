# #248 notes (worker)

Base: upstream/dev b264781. Fork branch `248-io-yft-vignette` (not pushed yet). Sandbox branch `claude/opal-milestone-1-248-io-yft-vignette`.

## 2026-12-17 findings before the design message
* R set-up: run the fast install from a checkout of sandbox `main` and keep that checkout (a worktree at /home/user/sandbox-main): the script calls `shared/setup/check-r-env.sh` after the download, which the milestone branch lacks (it fell back to the 40 min build once).
* Part 1 prototype (biology: M 0.6, Schnute growth L1 22, L2 144, k 0.5, A1 0.25, A2 7, CV 0.1, maturity 75/100 cm, steepness 0.8): `opal_setup()` ~12 s, `opal_fit()` ~1.3 min, max gradient 0.0079 (fit check fails); a second `opal_fit()` on the fit gives 0.0008 and passes.
* No stored C2 (LEN) fit exists: `inst/extdata/io_yft_bridge.rds` has one summary row (B0 4095647, terminal depletion 0.307); only AGE-SF's fit is stored (`io_yft_age_sf_fit.rds`).
* C2 has no index size compositions (those are AGE-SF).
