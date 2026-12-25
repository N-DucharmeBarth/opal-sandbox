# opal 0.2.9001: first pre-release, for trying the new interface

Prepares the pre-release 0.2.9001 from `dev`. It closes stage 1a: the new interface is complete enough for others to try and comment on. `main` stays at 0.2.4, and 0.2.4 stays the latest release on GitHub.

No change to the code in `R/`.

## What this changes

* **Version** 0.2.9001 in DESCRIPTION.
* **NEWS**: one section for a user who comes from 0.2.4. It says what the pre-release is, what is refused or looks different now, what is new (with an example), what was fixed, and the known problems (#406 first). It was written from the texts of all pull requests merged into `dev` since 0.2.0 and checked against the code.
* **README**: what a pre-release is, how to install it by its tag, how to go back, and that `main` stays at 0.2.4.
* **Documentation site**: a published release no longer starts a build. For 0.2.4 that build cancelled the one of the push and did not deploy itself, because its ref is the tag. The push to `dev` or `main` builds the site.
* **Articles**: two outdated statements corrected (a model year that starts after January does run with annual data; the yellowfin article refines a 0.2.0 model, it does not reproduce it), the start of the chains (#406), and the memory that models with many random effects need.

## After the merge

Tag `v0.2.9001` on the merge commit, marked as a pre-release and not as the latest release. The release notes are the NEWS section.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Verification

Run from a clean install (opal in an empty library, its dependencies at the locked versions), R 4.6.2, Linux, on `dev` with PRs 407 and 408. After these runs only text in `NEWS.md` changed (#409 and one known problem); no test or article reads it.

- Full suite with `NOT_CRAN=true` and the extended tests: 154 files, 42,373 expectations passed, 0 failed, 13 skipped.
- R CMD check, with tests, without manual and vignettes: 0 errors, 0 warnings, the 2 known NOTEs (hidden files; `head` and `tail` not imported); 41,611 expectations passed, 0 failed.
- All 8 articles render, 15 minutes together.
- The first example of the README runs as printed. A fit stored by 0.2.4 is read without a warning, with the same objective.
- NEWS against the code, by an independent reviewer: about 90 calls compared between 0.2.4 and this branch by script. No exported function was removed; the same inputs give identical fits; the example runs as printed; the way round for #406 was tried with short sampling and starts at the fitted values.
- Not run: the articles in `dev/vignettes/`. `bet.qmd` there does not render on `dev` (starting values outside the bounds, before the bounds are set); repair follows separately.

## Checklist

- [x] `devtools::check()` passes locally (as `R CMD check`, without manual and vignettes)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no model output changed)
- [x] Backward compatibility considered, and any breaking change documented (NEWS, "What to change or expect")
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
