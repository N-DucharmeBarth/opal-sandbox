# opal 0.2.1 maintenance: status

Brief: `README.md`. Branch `claude/opal-0.2.1-maintenance-orchestrator`.
Orchestrator: session_01DnfY2JCC64RvWvCwhH8Yjq (Opus).

Upstream heads (2026-12-12): `main` 34e7515 (v0.2.0 02a0ad2 + docs #229-#231),
`dev` 1295532 (main + 34 commits of milestone 1: opal_data, units,
plot.opal_data, CONFIG-SPEC, DESIGN; no overlap with the files below).

Issue texts: the seven `opal-patches/release-0.2.0/issue-draft-*.md` are the
posted bodies verbatim (checked against the reader's copy); #232 is in
`issue-draft-232-random-effects-reevaluation.md`. All eight open, no comments.

## PRs (grouping approved by the user 2026-12-12)

| Order | PR (branch) | Issues | Files | Worker | Design note (DESIGN §2/6/7) |
|---|---|---|---|---|---|
| 1 | `232-random-effects-reevaluation` (PR #260) | #232 | R/opal-object.R, R/opal-fit.R | Opus | fits; runtime must not depend on evaluation history (stage 1b random effects) |
| 2 | `222-224-cessation-growth` | #222, #224 | R/parameters.R, tests | Opus | numeric default change for cessation+SD-linear: NEWS, check EPO bigeye case study |
| 3 | `221-pooled-composition-bins` | #221 | R/opal-posterior.R, R/opal-residuals.R | Opus | plots only; likelihood unaffected (to confirm) |
| 4 | `226-elapsed-shape` | #226 | R/opal-compare.R, R/opal-phases.R | Sonnet | fits |
| 5 | `220-225-227-ci-dev-article` | #220, #225, #227 | render-rmarkdown.yaml, data-raw/, vignettes/opakapaka-fit-review.qmd | Sonnet | fits (no package code) |

Reviewers: Opus for 1-3, Sonnet for 4-5.

## Release (decided by the user 2026-12-12)
 PRs into `dev` (full CI, including benchmark/selftest, which run
only for PRs into dev/main); at the end a `release-0.2.1` branch from `main`
with the fix merges cherry-picked plus version and NEWS, PR into `main`, tag
v0.2.1, then `main` merged into `dev`.

## Log
* 2026-12-12: brief written by the milestone 1 wave 2 orchestrator at the user's request.
* 2026-12-12: orchestrator started; reader (haiku) read #220-#232 and milestone 2, archived (~$0.03). Plan proposed to the user.
* 2026-12-12: user approved the five-PR grouping and the release plan (PRs into dev; release-0.2.1 from main with cherry-picks). Started `Worker: opal 0.2.1 maintenance; #232 implement` (opus, session_01DnfY2JTqvKz4wZWykp3uv2; fork branch 232-random-effects-reevaluation; sandbox branch claude/opal-0.2.1-maintenance-232).
* 2026-12-12: #232 worker ready: 232-random-effects-reevaluation @ c0cab64 on dev 1295532 (reset random-effect runtime's last.par/last.par.best/value.best to the start after the check-time evaluation in .opal_obj_make_runtime() and opal_build(); NaN at attach reported as inner failure; 3 tests fail when reverted; tests 0 failures, check 2 pre-existing NOTEs; cherry-picks onto main 34e7515). Open question: refit of an already-fitted RE object via the stored-fit branch. Notes on claude/opal-0.2.1-maintenance-232 (3cc027e). Started `Worker: opal 0.2.1 maintenance; #232 pre-PR review` (opus, session_01DnfY2JMxTUX31iQzHjvUr8; sandbox branch claude/opal-0.2.1-maintenance-232-review). Worker kept alive as fixer.
* 2026-12-12: #232 pre-PR review (archived, ~$3.50): 0 blocking, S1 (unfitted random-effect reports/plots/MCMC start now at configured random effects: PR text + NEWS), nits N1 (error keyed on env$.random names; use length(env$random), soften wording), N2 (stale comment R/opal-phases.R:281-287), N3 (test ~57 s), N4 (end-to-end path by repro.R only). Reset verified against TMB source; new tests fail on base; cherry-pick onto main passes. All findings checked and sent to the #232 worker in one round. Worker's open question -> follow-up issue draft `issue-draft-refit-random-effects-inner-start.md` (to post with the PR). Review copied to prs/232-random-effects-reevaluation/review.md.
* 2026-12-12: #232 review round 1 applied: head ab5e948 (c0cab64 + 1), dev 1295532; diff checked by the orchestrator (message on active random effects, softened wording, phase comment, PR text/NEWS S1). Tests: RE file 7/7, full suite 0 failures. Notes/draft copied here. Open-PR and follow-up issue commands sent to the user.
* 2026-12-12: user opened PR #260 (#232) and posted follow-up issue #261 (refit inner start), which the user put in the 0.2.1 maintenance milestone: plan it as a PR after #260 merges (same code; Opus). Gemini review prompt given to the user.
