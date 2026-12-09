# Title
Environment for #17: R 4.6.2, opal 0.2.0 (`02a0ad2`) in renv.lock, tests.yaml and install-r-opal.sh

# Body
Part of #17 (PR 1 of 7).

* `renv.lock`: R 4.6.2, opal `02a0ad2ffcbdee4dafcd811474ed40319cb2b430` (0.2.0), packages at the
  versions of opal's `renv.lock` at that SHA plus the sandbox extras (r4ss 1.56.0, data.table, yaml, ...).
  `FLCore`, `FLR4MFCL`, `frqit`, `httpgd` keep their earlier pins; unused packages dropped.
* `.github/workflows/tests.yaml`: `r-version: "4.6.2"`, `opal@02a0ad2...` instead of `release` / `@dev`.
* `shared/setup/install-r-opal.sh`: `OPAL_REF` defaults to the same SHA.
* `shared/ss3-to-opal/opal-contract.R`: `check_opal_contract(x, path)` errors with a refit message
  unless a fit read with `opal_read()` has `model$scientific_version == "opal_model_contract_v6"`;
  `tests/testthat/test-opal-contract.r`.

Verified: `tests/testthat/` under R 4.6.2 + opal 0.2.0 built by the install script: no failures
(FLR4MFCL-dependent tests skipped locally; they run in CI).

# NEWS text
Environment: R 4.6.2 and opal 0.2.0 (`02a0ad2`) pinned in `renv.lock`, `tests.yaml` and
`shared/setup/install-r-opal.sh`; `check_opal_contract()` checks stored fits are opal model contract v6.
