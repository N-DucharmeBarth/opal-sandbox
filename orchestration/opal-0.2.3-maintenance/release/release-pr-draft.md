# Title

opal 0.2.3: maintenance release

# Body

<!-- claude-projects-attribution: {"github_login":"N-DucharmeBarth"} -->
_Requested by **Nicholas** · [project thread](https://claude.ai/code/project/chan_0121rmURzPv1fnme9m4LE8jm?thread=cmsg_0121rmURzPv1fnme9m4LE8jmLFKmUDyBzMQ9qWNT4u78io)_

## What this changes

Bug-fix release on top of 0.2.2 (`main` = v0.2.2, b9c12b4). The model contract stays `opal_model_contract_v6`: **fits saved with 0.2.0, 0.2.1 or 0.2.2 read unchanged**, and no fitted value changes. The branch is `main` plus the two merged fix PRs below, cherry-picked from `dev` with `git cherry-pick -m 1 -x`, one release-only commit and the release commit (version 0.2.3, NEWS, README). Milestone: "0.2.3 maintenance". No stage 1a code is included.

| PR | Issue | What |
|---|---|---|
| #330 | #322 | Invalid observed catch is reported as its own item (`invalid_catch`, check `catch_observations_valid`) instead of `max_relative_catch_error = Inf`; a negative catch (MFCL's -1) is removed as zero and only warns; NA, NaN or infinite catch is rejected by `opal_obj()`/`opal_update(data = )` with class `opal_data_catch_invalid` |
| #331 | #328 | Failure-path messages of `opal_check()`, `opal_read()` and `opal_mcmc()` are accurate; completes the 0.2.2 NEWS entry for #284 |

Release-only commit (45c3bfa): the `opal_data_catch_invalid` error is raised with dev's class vector (`opal_data_catch_invalid`, `opal_condition`, `error`, `condition`) without `R/conditions.R`, which is stage 1a; the bundled-model tests use `opal_baseline` through `opal_obj()` (it still holds MFCL's -1 on `main`). The `dev/CONFIG-SPEC.md` hunk of #330 is dropped (file absent on `main`).

## NEWS

See the `# opal 0.2.3` section of `NEWS.md`.

## Verification

- `R CMD check --no-manual --ignore-vignettes` (R 4.6.2, `NOT_CRAN=true`): 0 errors, 0 warnings, 2 NOTEs already on `main`; suite FAIL 0, WARN 32, SKIP 7, PASS 5560.
- `roxygenise()` leaves NAMESPACE and `man/` unchanged.
- Opus over-arching release review: 0 blocking; its two should-fix items were wording (NEWS on `-Inf` and legacy `opal_read()`, fixed in b3f880a; the `R/opal-io.R` note below).
- Extdata fits and a fit saved with 0.2.2 read; its refit gives the same objective (1832.41212838113).
- The PR diffs are identical to `dev`'s except the items above, and `R/opal-io.R`, which is dev's file: PR 331 plus the `eb25e1d` (#321) bundled-alias guard that PR 331's hunk is built on. On 0.2.x the guard only drops a non-bundled `model` label from `opal_read()`'s recovery example, which is harmless because the example always passes `parameters`.

## Follow-up steps

1. Merge with a merge commit when CI is green.
2. Tag `v0.2.3` on the merge commit (pin the SHA) and create the GitHub release.
3. Merge `main` into `dev` (expect conflicts only where the release-only commit differs: `R/opal-validation.R`, `R/get-data.R`, `test-biological-validation.R`; keep `dev`'s side).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output

## Checklist

- [x] `R CMD check` passes locally
- [x] Tests for each fix
- [x] Backward compatibility documented in NEWS
- [x] Roxygen documentation regenerated (no change)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2F8CtebK8mKDkRUrBG
