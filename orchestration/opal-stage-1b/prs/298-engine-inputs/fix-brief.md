# Fix brief: #298 part 1, after the pre-PR review and the test reconciliation

Work from `298-engine-inputs` a930e966 on a new fork branch `tmp-298-review-fixes`; do not move `298-engine-inputs`. Findings: `review.md`. Tests: `test-reconciliation.md` ("Decision").

| Finding | Decision |
|---|---|
| 1, K multipliers with `min_age` 0 | Take the fix. Rule in ENGINE-SPEC 3 at `version_values`: a multiplier's `index` counts from the model's first age. Correct `design.md` section 4 (`k_mult_ages`). A multiplier whose age is below 1 gets a classed setup error by name, in `.opal_setup_check_growth_ages()`; `opal_obj()` stopped there before, so no running model stops now. Tests with `min_age` 0: the curve against `get_growth()` on the adapter's data, the message's length, the error |
| 2, checks only the adapter makes | Fleet without selectivity: a setup check that always runs, same class and text as today. Catch timing: part 2; list it in `notes.md` |
| 3, unused versions | Take it; one helper for both functions |
| 4, sentences out of date | Take all; `setup_new_engine_only` goes with #301 |
| 5, allocation | Take both changes if the code stays as easy to read. Not `.opal_config_check()` |
| 6, PR text | Correct it for the final head, including the largest change that the rounding can make |
| Nits 1, 2, 3, 5, 6 | Take |
| Nits 4, 7 | Leave: 4 is as on the base, 7 belongs to stage 11a |
| Fitness for #301 (target and index per element of `bounds`) | Not now; a line in `notes.md` under "For other issues" |
| Questions 1 and 2 | With the user, before #300. Part 1 does not depend on them: keep the tables as they are |

**Tests.** Add S1, S3, S8, S9, S13, S20, S21 and S22 with the helpers they use, unchanged, as their own commit (`tests/testthat/test-spec-298-state.R`, from `origin/tmp-298-spec-tests` ff5c8a44). A test of yours that these make redundant may go; say which.

**Commits.** Fold fixes into the commits they belong to where that is simple, else one fix commit. Rebase nothing.

**Checks at the final head.** Full suite with extended tests, R CMD check, the four reference models, captures against e52c3cc4 with cases added for K multipliers with `min_age` 0 (both `setup_bins_grid_short` texts), the 8 memory cases, B7 and M3. Show that each new test fails without its fix.

Update `pr-draft.md`, `notes.md` and `gemini-review-prompt.md` (head SHA, design decisions). Final reply in 15 lines or fewer, with the head SHA and anything you did differently.
