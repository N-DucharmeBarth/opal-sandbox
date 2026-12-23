# opal 0.2.4

Maintenance release (bug fixes) on top of 0.2.3. The model contract stays `opal_model_contract_v6`. No result changes, and nothing that 0.2.3 built, fitted or read is refused.

Fixes #338, #349, #356, #357, #358, #359, #368 and #369 on `main`. They are already merged on `dev`. It also adds the warning for the current engine from #380, which stays open.

## What this changes

| Content | Issues | From |
| --- | --- | --- |
| `simulate()` works with random recruitment and initial deviations; `opal_check()` says when `init_bias_adj_a` is missing | #356, #358 | PR 370 |
| Data lists without the length grid can be built; `include` in the `opal_osa()` table | #357, #349 | PR 372 |
| New `methot_taylor_ramp()` and `opal_bias_adjust()`; warnings on the bias adjustment and on compositions without catch | #359, #368 | PR 374 |
| Which fisheries Dirichlet-multinomial rounding affects, for direct `prep_lf_data()` / `prep_wf_data()` calls | #369 | PR 382 |
| A warning when `tails = "truncate"` meets fish outside the size range, for direct `prep_lf_data()` / `prep_wf_data()` calls | #380 (stays open) | branch `380-truncate-warning` |
| Messages on invalid catch, and recovery advice for stored objects | #338 | three points of PR 346, by hand |
| Help sentences: shared deviations (1/m), `sigma_R` in penalised fits, sample sizes in `simulate()` | #377 | this branch |

The first three are cherry-picks (`-m 1 -x`) with a release-only commit that adapts them to `main`: `main` has no `opal_setup()` or `opal_config()`, so their messages and tests are left out.

**Where `main` differs from `dev` on purpose.** `dev` stops with an error in these cases; `main` keeps what 0.2.3 did:

- A list that defines no length grid is accepted. The error comes when the model is built, where 0.2.3 failed too.
- Length vectors that are missing from the list but are variables in the workspace are still used, now with a warning.
- A stored object with `-Inf` catch still builds and fits, now with a warning. The refusal comes with 0.3.0.

**Stored fits.** #356 changed the text of `opal_model()`, and so its checksum, but not its results. `main` accepts the earlier checksum, so fits stored by earlier versions read without a warning about it. The checksum depends on the line ends of the system; both forms are accepted, but this was not tried on Windows itself.

**Known limits, unchanged from 0.2.3.** The Dirichlet-multinomial still rounds to whole counts; the new engine will not by default (#300). `tails = "truncate"` still drops predicted but not observed fish outside the bin limits; it now warns (#380). A penalised fit still underestimates `sigma_R` when it is estimated; the help says so (#377).

## Numerical impact

None. Against installed 0.2.3, at f06ac44b: objective, gradient and report of the bundled models, the stored fits, default fits, and 1,665 random or odd inputs to `prep_lf_data()` and `prep_wf_data()` are identical. The two commits after it add the `truncate` warning and the version; 3,000 further random inputs, and objective, gradient and report of Opakapaka, are identical before and after the warning. The only differences: data lists without a length grid now build, and `include` in the `opal_osa()` table (#349).

- [x] No change to model output
- [ ] Changes model output (described above)

## Verification

R 4.6.2, Linux.

- Full suite at 8012cb8d, with `NOT_CRAN=true` and the extended tests: 6,940 expectations passed, 0 failed, 4 skipped (two self-tests, a benchmark, and one that needs an installed package).
- R CMD check at 8012cb8d, with tests, without manual and vignettes: 0 errors, 0 warnings, and the 2 NOTEs of `main` (hidden files; `head` and `tail` not imported).
- One independent Claude review of the whole branch, with follow-up checks of every later change; every finding is fixed or answered. A Gemini review of the whole release: @GEMINI@.
- Not run: the self-tests, the benchmark (this pull request runs its smoke comparison), vignettes, Windows and macOS.

## Checklist

- [x] `devtools::check()` passes locally (as `R CMD check`, without manual and vignettes)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output changed)
- [x] Backward compatibility considered, and any breaking change documented (NEWS, "Scripts that stop at warnings")
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
