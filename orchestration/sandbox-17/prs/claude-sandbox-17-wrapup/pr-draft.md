# Title
Wrap-up for #17: wcpo-bet check, timing simulation reads a v6 fit, versions in README/CLAUDE.md, NEWS entry

# Body
Part of #17 (PR 7 of 7). Based on `claude/sandbox-17-env` (PR #23); merge #23 first, and #24 (io-yft) before
the timing script is run.

* wcpo-bet scripts re-run under R 4.6.2 (rtmb 00, ss3 00-compare-biomass, 00-run-ss3-html, 01, 02; SS3 runs
  stubbed): no changes needed; outputs equal the committed ones (CRLF and write-time comments aside).
  FLR4MFCL/frqit were installed from git clones for this check.
* `simulations/timing/01-om-inputs.r` reads the contract v6 io-yft workflow fit instead of the v5
  `opal-export/` snapshot (opal 0.2.0 cannot read it) and checks it with `check_opal_contract()`; needs #24.
  `om-inputs.rds` reproduces to <= 2.3e-8; not regenerated.
* `README.md`, `CLAUDE.md`: R 4.6.2, opal 0.2.0 (`02a0ad2`), `check_opal_contract()`, `opal_sha`.
* `NEWS.md`: one entry for #17, including the decisions (npo-bsh O2 kept from SS3's curves; swpo-alb lower
  O4-fix minimum is the headline).

Verified: `tests/testthat/` 0 failures.

Closes #17 once all seven PRs are merged.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2K2buP8VxtA2q41Gqy

# NEWS text
See the entry at the top of NEWS.md.
