# opal 0.2.4 maintenance: plan

Kickoff: `../opal-milestone-1/kickoff/maintenance-0.2.4.md`. Milestone "0.2.4 maintenance" (6), due 2026-12-31. Base: upstream `dev` b69f483b. Issue texts: `../opal-milestone-1/posting-2026-12-20/issue-*.md` and `../opal-milestone-1/issue-draft-33-osa-include-flag.md` (both also on this branch).

| PR | Issues | Fork branch | Files (main) | Order | Design note (DESIGN §2, 6, 7) |
| --- | --- | --- | --- | --- | --- |
| A | #356, #358 | `356-recruitment-deviations` | `R/model.R`, `R/dynamics.R` | now | fits; #356 leaves the objective unchanged; #358 changes it only for a data list with initial deviations and no `init_bias_adj_a` (no bundled or case-study model) |
| B | #357, #349 | `357-raw-inputs-osa-include` | `R/opal-object.R` (small), `R/get-data.R`, `R/opal-residuals.R` | now | fits; no objective change |
| C | #359 (0.2.x part) | `359-bias-adjustment` | new `R/bias-adjustment.R`, `R/opal-setup.R`, `R/opal-fit.R`, `R/opal-mcmc.R` | after A's head is reviewed | opt-in verb plus messages; the b = 1 reset is stage 1b (contract v7) |
| D | release 0.2.4 | `release-0.2.4`, then `main-into-dev-0.2.4` | main | after A-C merge | below |

#338 needs no dev PR: all five of its points merged into dev with #346 (checked at b69f483b: per-value catch message `R/opal-validation.R:214-218`, index-based snippet and `opal_from_fit()` advice `R/opal-io.R:36,154`, catch check on build/profile/rebuild, zero comparison `R/opal-validation.R:91`). They are not on `main` (0.2.3), so the release ports them.

## Decisions (orchestrator defaults)
* #357: fill the length grid when `len_bin_start`, `len_bin_width` and `n_len` are there; otherwise a classed error naming the missing fields and `prep_lf_data()`.
* #349: `include = FALSE` for a bin without a residual, keeping `reason`.
* #358: the absent default is 1, as for `bias_adj_y`.
* #359: a verb `opal_bias_adjust()` and the helper `methot_taylor_ramp()`, not an `opal_fit()` argument (keeps `opal_fit()` clear of a two-fit mode, and of #355).

## Release (as 0.2.3)
Branch from `upstream/main`; `git cherry-pick -m 1 -x` of the merge commits; one "Release-only" commit; port of #338's points from #346 (that PR is mostly stage 1a, so by hand, not by cherry-pick); release commit (version, NEWS, README); Opus over-arching review; release PR; `gh release create v0.2.4 --target <merge sha>`; `main-into-dev-0.2.4`. Setup messages are stage 1a and stay on dev. **The parent confirms this plan before the version bump.**

## Workflow per code PR
Worker (Sonnet; A and B are Opus, started before the correction) and spec-test author (Sonnet) in parallel -> reconciliation -> agreed spec tests as their own commit -> Opus pre-PR review (reviewer prompt v2, checks the reconciliation table) -> fixes on `tmp-*` -> fix check -> PR branch moves -> parent. No spec tests for #357.

## Gemini prompts (parent, 2026-12-22)
* Up to 3 Gemini reviews can run at once: hand each PR over when it is ready, without waiting for another.
* Every `gemini-review-prompt.md` has this in its setup lines: "Use R 4.6.2 (the version opal's CI and the sandbox use)".
