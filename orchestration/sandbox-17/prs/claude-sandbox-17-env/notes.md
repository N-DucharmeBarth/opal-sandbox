# PR 1: environment (`claude/sandbox-17-env`)

* Base `origin/main`. opal `02a0ad2ffcbdee4dafcd811474ed40319cb2b430` (0.2.0, tag v0.2.0), R 4.6.2.
* `renv.lock`: made with `renv::snapshot(type = "all", force = TRUE)` of the library built by
  `OPAL_REF=02a0ad2... bash shared/setup/install-r-opal.sh` (opal's `renv.lock` at that SHA plus the
  sandbox extras the script installs), then edited: `opal` and `r4ss` recorded as GitHub (the script
  installs them from `git clone`, so renv saw "unknown"; r4ss `c5d7e20`, 1.56.0), `SparseNUTS` and
  `StanEstimators` take opal's locked entries (the clone installed StanEstimators 0.4.0; opal locks 0.3.1; the lock keeps opal's pin), and `FLCore`, `FLR4MFCL`, `frqit`, `httpgd` copied unchanged from
  the old lock (not installed by the script, so not re-resolved; CI installs FLR4MFCL/FLCore from
  GitHub unpinned). Editor/tooling and unused-statistics packages in the old lock (lavaan, mlVAR,
  lintr, ...) are dropped: nothing in the sandbox loads them.
* `tests.yaml`: `r-version: "4.6.2"`, `opal@02a0ad2...`. `install-r-opal.sh`: default `OPAL_REF` the same SHA.
* Helper: `check_opal_contract()` in `shared/ss3-to-opal/opal-contract.R`; test `tests/testthat/test-opal-contract.r`.
  Not yet called by any script (later PRs add it where they `opal_read()`).
* Tests under R 4.6.2 + opal 0.2.0: all pass. Skipped: FLR4MFCL-dependent extractor tests (package not
  installed by the script) and two SS3 tests needing `CompReport.sso`. Warnings: r4ss 3.24 deprecations
  in the io-yft converter test. No failure from old caches.
