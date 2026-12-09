# PR 7 (wrap-up) notes

Branch `claude/sandbox-17-wrapup` from `origin/claude/sandbox-17-env` (`d74bb66`; PR #23 not yet on main).
R 4.6.2, opal 0.2.0 `02a0ad2` (install script, ~30 min).

## wcpo-bet (no opal model; scripts use R, r4ss, data.table, FLR4MFCL, frqit)

FLR4MFCL and frqit are not in `install-r-opal.sh`; installed here from
`git clone` of PacificCommunity/ofp-sam-flr4mfcl, ofp-sam-frqit, flr/FLCore and
cran/iterators (`R CMD INSTALL`; all built on R 4.6.2). Scripts run in a scratch worktree,
outputs compared with the committed files; no repository change was needed.

| script | result |
| --- | --- |
| `rtmb/00-prep-data-for-rtmb.r` | runs; the four csv files equal the committed ones apart from CRLF line endings |
| `ss3/01-make-baseline-ss3-model.r` | runs with `run()` stubbed (ss3_win.exe is a Windows binary); input files differ only in the "file write time" comment |
| `ss3/02-fix-sel.r` | same as 01 |
| `ss3/00-compare-biomass.r` | runs from the project root (needs relative paths); the three `wcpo_bet_xmodel_*.rds` are `all.equal()` to the committed ones |
| `ss3/00-run-ss3-html.r` | `SS_output()` and all plots run; ends with `browseURL()` error (no browser in the container) |
| `ss3/xx-*` | not run (superseded variants) |

CompReport.sso is missing, as the README says (composition tests skipped).

## simulations

* `simulations/timing/01-om-inputs.r` read the v5 `opal-export/.../io_yft_c2_fit.rds`, which
  opal 0.2.0 cannot `opal_read()`. opal's own installed `io_yft_*` fits at `02a0ad2` contain no C2 fit
  (only `io_yft_age_sf_fit.rds`, bridge, multistart, vignette cache), so it now reads the v6 workflow fit
  `case-studies/io-yft/vignettes/data/io-yft-workflow-fit.rds` (fit C2, script 05; v6 after PR #24, v5 before)
  and calls `check_opal_contract()`. **Depends on PR #24 (io-yft) being merged**; on a v5 file it fails with
  opal's read error. `opal-export/` untouched.
* Tested in a scratch merge of this branch with `origin/claude/sandbox-17-io-yft`: runs; `om-inputs.rds`
  differs from the committed one by <= 2.3e-8 relative (rdev_y, par_sel) and B0 4095647 -> 4095646 t.
  The committed `om-inputs.rds` and downstream simulation results are not regenerated.
* grep of `simulations/` and `shared/` for `opal_read()` / `read_opal_fit()`: only that one use.
  `simulations/selectivity/01-om-inputs.r` loads only an `.rda` (data), no fit.

## Docs

README.md and CLAUDE.md: versions, `check_opal_contract()`, `opal_sha`. NEWS.md: one entry
combining the PR drafts of env, io-yft, epo-bet, npo-bsh, npo-swo, swpo-alb and this PR.

## Verification

`tests/testthat/`: 133 expectations, 0 failures, 0 skipped (with FLR4MFCL installed; CompReport tests
skip as before).
