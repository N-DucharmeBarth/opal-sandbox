You are an independent reviewer of a maintenance release of the R package opal (fisheries stock assessment, RTMB). Review the release branch. Report only; do not change it.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-326 && cd opal-review-326
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork release-0.2.2
  git log --oneline origin/main..fork/release-0.2.2    # PR 326: main (v0.2.1, e02006d) + 9 commits, head 966edd0
  git diff origin/main...fork/release-0.2.2
  git checkout fork/release-0.2.2
If R is available, run the full suite with NOT_CRAN=true and R CMD check --no-manual on a build, and reproduce any claim you make.

How the branch was made: main plus the five merged fix PRs, cherry-picked from dev with `git cherry-pick -m 1 -x`:
* #283: #274, the start-check Newton dropout and the BLAS diagnosis;
* #286: #279, the start check run once;
* #290: #270, the runtime cache, default 4;
* #292: #288, accepting convergence at bounds with a warning;
* #315: #284, the BLAS probe on more failure paths.
Then:
* the release commit e0cba6f: version 0.2.2, NEWS and README;
* b5898ce, release only: the at-bounds advice no longer names parameter_values(), which is unreleased stage 1a work on dev;
* dd3016b, the cherry-pick of dev PR #325: a failed check's status reads "check failed";
* 966edd0: NEWS corrections from the release review.

Intended (do not report as bugs, but do report code that does not implement them):
1. The model contract stays opal_model_contract_v6. Fits saved with 0.2.0 or 0.2.1 read unchanged, and no fitted value changes.
2. opal_check() status values: "converged", "converged at bounds", "check failed".
3. Nothing from dev's stage 1a work (opal_config(), opal_setup(), verbs, legacy preset, parameter_values()) is in the release. A leak of any of it is a finding.
4. The bundled WCPO bigeye fixture still fails opal_check() in 0.2.2 (MFCL's -1 missing-catch code). It is replaced on dev in #321, and the biology check is hardened in 0.2.3 (#322).

Already found and fixed by the release review (do not repeat):
* the parameter_values() leak;
* the "not converged" label;
* NEWS wording on positive_hessian;
* re-running opal_check() on 0.2.1-stored fits;
* the #279 and #288 NEWS details.

Review areas (examples, not a checklist):
1. Completeness: every change in the five cherry-picks is present, and each conflict resolution matches dev. Compare each cherry-pick with its dev merge commit (`git show -m --first-parent <merge>`).
2. Leaks: anything on the branch that exists only because of dev's stage 1a (grep R/, man/, NAMESPACE, tests/, vignettes/ against v0.2.1).
3. NEWS.md 0.2.2 against the code: every entry true, every user-visible change listed, issue numbers right.
4. Backward compatibility: 0.2.1-saved fits read and refit unchanged; argument defaults and return shapes of opal_check(), opal_fit() and summary() as before, apart from the documented changes.
5. Tests: no weakened assertions, no new skips, nothing that only passes with dev's code.

Output: a markdown report. Findings ranked blocking / should-fix / nit. Each finding: file:line, a concrete failing input or command and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
