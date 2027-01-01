# Follow-ups of Copilot's review of `dev` after #441: notes

Branch `tmp-301-followups` on the fork, from `dev` 864ed2ce. Points 1, 2, 3, 6 and 7 of pull 446, all true.

| | Where | How it was reproduced |
|---|---|---|
| 1 | `.opal_check_draws_owner()` | Edited samples and a single bias adjustment were taken |
| 2 | `.opal_check_engine_inputs()` | `opal_posterior()` and `opal_check("mcmc")` ran on an object with contract v8; `opal_diagnose()` already stopped |
| 3 | `.opal_with_present_names()` | Target and partition "rdev_y" in a stored summary came back as "rdev_est" |
| 6 | `opal_derived()` | The summary of the former table came back |
| 7 | `.opal_grid_check_directory()` | By reading the code: the session runs as root, for whom every folder can be written. The tests replace `.opal_can_write()` |

* Draws of 0.2.0's class `opal_fit` have no checksum and are taken as before. On the new engine stored draws without one are refused.
* For #361, which samples with other bias adjustments: these have to be set before the checksum is made, not in `x$mcmc` afterwards.
* The branch merges with `tmp-mcmc-check-standards` without a conflict (tried with `git merge-tree`); the tests were not run on the two together.

**Verified at c1c0c861:** whole suite in CI's library layout, 216 files, 55,212 passed, 0 failed, 42 skipped; `R CMD check` without vignettes and tests: the 2 known notes.

**Review** (`review.md`, c5ac15f on `claude/opal-301-c3-review-a`): nothing has to change. Its N1 is done: the error also says "or does not say for which". It tried point 7 in a folder that is really read-only.

**0464cfb6 merged (pull request 447), head 91d7a850:** one conflict, in `opal_derived()`; both changes kept. Whole suite in CI's library layout, 217 files, 55,618 passed, 0 failed, 42 skipped; `R CMD check` without vignettes and tests: the 2 known notes.
