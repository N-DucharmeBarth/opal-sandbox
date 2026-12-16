# opal 0.2.2 maintenance (run by the milestone 1 wave 3 orchestrator)

Milestone "0.2.2 maintenance" on upstream: #274 (Newton dropout in the
random-effect start check, runner dependent; flaky CI), then #279 (redundant
start evaluations; read-time `makeadfun_args` error has no recovery helper),
then #270 (runtime cache eviction). One PR each, in that order, one worker at a
time (the same session for all three if its context stays small). All three
merged before milestone 1's #243 starts (overlap: `R/opal-object.R`,
`R/opal-fit.R`).

Issue texts: `issues.md` here (copied by the
orchestrator from a haiku reader). Background:
`../opal-0.2.1-maintenance/handoff-milestone-1.md` (0.2.1 behaviour to keep)
and branch `claude/opal-0.2.1-maintenance-orchestrator` (that job's STATUS.md,
notes of #260/#261/#267).

Fork branches `274-<topic>`, `279-<topic>`, `270-<topic>`; sandbox branch
`claude/opal-0.2.2-maintenance` (per PR `prs/<branch>/{notes,pr-draft}.md`).
Status rows live in `../opal-milestone-1/STATUS.md` (the orchestrator's memory).
NEWS entries go in each `pr-draft.md`, under a 0.2.2 heading; a release PR is
the user's decision later.
* #288 (opal_check() convergence at bounds, as SS3; draft orchestration/opal-milestone-1/issue-draft-20-converged-at-bounds.md): after #270; does not gate milestone 1's #243. #284 likewise.
* #284 (BLAS check on more failure paths; draft issue-draft-blas-check-wider.md): added before the 0.2.2 release (user, 2026-12-15); worker on Sonnet.

## Release plan (user, 2026-12-16)

After PR 315 (#284) merges, the 0.2.2 issues are: #274 (PR 283), #279 (286), #270 (290), #288 (292) and #284 (315). Steps, following 0.2.1 (devlog 2026-12-13):
1. Fork branch `release-0.2.2` = `main` (0.2.1) + the five merge commits, cherry-picked with `-m 1 -x`, in merge order. `dev` carries unreleased stage 1a work, which must not ship.
   * Conflicts are more likely than in 0.2.1, because these PRs were built on `dev` with stage 1a in it. Each resolution is listed and checked, and no stage 1a code may come along.
2. Version bump, NEWS 0.2.2 section from the PR drafts, README if needed.
3. **Over-arching review (user):** an independent Opus review of the whole release branch against `main`:
   * a full code review;
   * cross-PR interactions (cache #270 × start check #279 × bounds #288 × BLAS probe #284 × #274);
   * the contract sweep;
   * NEWS checked against the roxygen;
   * the full suite and R CMD check;
   * bundled-model fits compared with 0.2.1: only the intended changes.
   Round-1 fixes go on the release branch, followed by a second review if code changed.
4. The release PR into `main` (user opens); tag the PR's merge commit `v0.2.2`; then a PR merging `main` back into `dev`.
