# Release plan, opal 0.2.4

Milestone "0.2.4 maintenance" (6), due 2026-12-31. Base: `upstream/main` 898a3853 (0.2.3). Contract stays v6.

## Content

| Source | Issues | How it goes to `main` |
| --- | --- | --- |
| PR 370 | #356, #358 | cherry-pick `-m 1 -x`; adapt the message |
| PR 372 | #357, #349 | cherry-pick with conflicts; import and setup parts stay on dev |
| PR 374 | #359, #368 | cherry-pick with one conflict; `opal_setup()` messages stay on dev |
| #369 | #369 | the direct-call message only, by hand where the code differs |
| PR 346 | #338 | its three points by hand (that PR is mostly stage 1a) |

Not in it: everything from stage 1a (`opal_setup()`, `opal_config()`, imports), PRs 353, 354, 355, 367, 371.

## Order

1. #369 merges into dev.
2. One worker (Opus: many conflicts, and a clean cherry-pick can still break `main`) makes `release-0.2.4` on the fork:
   cherry-picks in the order 370, 372, 374, 369; one release-only commit (`R/conditions.R`, adapted messages, tests that do not need stage 1a); one commit for #338.
3. Also in the release-only commit: the `opal_check()` wording on shared deviations (1/m); the help sentence on `simulate()`; removal of 0.2.3's old rounding text, which #369 replaces.
4. Checks: a search for dev-only functions in R, man, tests and NAMESPACE; full suite with the extended tests; R CMD check; stored 0.2.0-0.2.3 fits read; objectives and gradients of the bundled models identical to 0.2.3; every model that builds and fits on 0.2.3 still does.
5. The version commit (plan confirmed by the parent, 2026-12-22): DESCRIPTION 0.2.4, NEWS, README.
6. Opus review of the whole release, Gemini review, one fix check by the same reviewer.
7. The user opens and merges the release PR, and creates the release.
8. `main-into-dev-0.2.4`: a merge branch from me (version, NEWS; dev's code wins in conflicts; 1/m wording and `simulate()` help also on dev; `_test-times.csv` rows of the new files). One Claude review, no Gemini unless code changes.

   The list of accepted checksums and `test-model-signature.R` go to dev as they are: dev's `opal_model()` has the same checksum (checked at 1e212697 and b2fa93c0; check again after #369).
   #369 on dev: the multinomial way out of a direct call must also say that tau is fixed in the map (T1 in `review-triage.md`); check the same for `opal_setup()`.
   Expected conflict: `.opal_build(catch = )` is `warn = ` on main since fcd9bf4d.
   Versions (user, 2026-12-23), in the same branch:
   * DESCRIPTION 0.2.9000 (not 0.2.4), and a development heading in dev's NEWS above 0.2.4.
   * DESIGN 8.3: a row for the pre-release 0.2.9001 (tag v0.2.9001, from dev, when #320 merges). DESIGN 9: the decision and its reason (several defaults of the new interface change with stage 1b, so results would change twice for users of main; saved fits must show which opal made them).
   * CONTRIBUTING: one sentence on the version scheme.
   * Cherry-pick ce8436a8 from fork branch `tmp-design-audit-rows` (DESIGN 8.2 rows and section 11 questions; text only).
   * Check that nothing expects dev to have main's version: tests, workflows, stored objects, renv, benchmark baselines, the reference harness, pkgdown's development mode. First look at dev b2fa93c0 (2026-12-23), by search only: `_pkgdown.yml` sets `mode: release`, so the site does not depend on the version; no test or workflow names dev's own version; README names the current release (0.2.3 -> 0.2.4). To test: `R/opal-fit.R:973` compares a saved fit's opal version with the running one, so check what bundled fits say under 0.2.9000.

## What the user does

1. Open and merge #369's PR.
2. Run the Gemini review of the release.
3. Open the release PR from the command I give, wait for CI, merge with a merge commit.
4. Create the release `v0.2.4` on that merge commit (command given).
5. Open and merge the PR `main-into-dev-0.2.4`.
6. Close milestone 6.

## Decisions for the user

* **`simulate()` and sample sizes that are not whole** (`simulate-sample-sizes.md`): recommended is a sentence in the help in 0.2.4 and the rule itself in #300 / #363.
* **The 5% limit of #369's message**: evidence comes with its PR.

* **Estimated sigma_R in a penalised fit** (from the parent): opal's penalty uses the full number of deviations times log(sigma_R), SS3 the sum of b (SS_popdyn.tpl:62, SS_objfunc.tpl:759), so opal's sigma_R comes out too low. Issue #377. The help of `methot_taylor_ramp()` (which already says that such a fit estimates sigma_R poorly) and of `opal_bias_adjust()` gives the direction: a penalised fit underestimates sigma_R when it is estimated, so fix it where you can. Check the claim on a model before writing it.

* **`tails = "truncate"`** (from the parent, agreed): a warning in the help of `prep_lf_data()` and `prep_wf_data()` that it pools observed fish outside the size range into the end bins but drops the predicted ones, so the end bins compare different things; `"accumulate"`, the default, is not affected. Check it in the code before writing it.

The help sentences go in one separate commit, so that they are easy to change or drop.

## Risks

* `main` lacks `R/conditions.R`: ported code installs and then fails when a message is due. Hence the search and the tests on `main` in step 4.
* The time to 31 December depends mostly on steps 1, 6 and 7.
