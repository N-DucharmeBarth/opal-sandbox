# Brief: stage 1a clean-up (tests and two condition classes)

User decision 2026-12-23: one small PR, beside #379, #320 and the 0.2.4 release. **It changes no model result and delays none of them.** Read first: `CLAUDE.md`, `opal-patches/ORCHESTRATION.md` (worker rules), opal's `.github/CONTRIBUTING.md` (test times).

Fork `N-DucharmeBarth/opal`, branch `stage-1a-cleanup` from `upstream/dev` 59bd47ab or later. Never write to upstream, open no PR. One commit per part.

**1. Slow test files** (seconds in CI; the aim is under 60 s per file)

| File | Seconds |
| --- | --- |
| `test-selectivity-units.R` | 189 |
| `test-setup-start-messages.R` | 109 to 133 |
| `test-truncate-tails.R` | 80 |

* Profile first; say where the time goes. Then share fitted or built objects within a file, use stored fits, or use a smaller model where the expectation does not depend on the size.
* **Do not lose a check.** Keep every expectation and its tolerance; no new `skip`, no move to the extended tests. Splitting a file only hides the time: use it only if nothing else helps, and say so. If an expectation is a true duplicate, list it in the notes and leave it in.
* Show for each file: expectations before and after (same or more), seconds before and after on the same machine. Show that a shortened test still fails when it should: break the code it guards once (locally, not pushed) for each test whose set-up you changed materially.
* A shared object must not carry state from one test to the next.

**2. Test-time table** `tests/testthat/_test-times.csv` (1,318 s, old): refresh from the `test-times` artifact of the newest `dev` push run on upstream, header lines kept, run ID and date updated. Use the artifact's values unchanged, also for the three files of part 1 (they will read as faster); say so in the PR text. Your session cannot read upstream: I put the artifact in this folder as `test-times-dev.csv` on `claude/opal-milestone-1-orchestrator` (fetch that branch when you reach this part) and message you if it cannot be had; then leave the table alone. Do not type in local times.

**3. Two conditions without a class**
* The error when the second attach of a random-effects fit also fails.
* The `*_at_bounds` warnings, which lack `opal_condition`.

Give them classes as the neighbouring conditions have (`.opal_abort()` and its warning counterpart; the ids listed where the others are, help and `dev/CONFIG-SPEC.md` included). Message text, and when they appear, stay the same. Existing classes stay. Test each. PR #379 (`tmp-379-on-dev`) also changes `R/opal-setup.R`, `test-opal-setup-catalogue.R` and `CONFIG-SPEC.md`: keep edits there minimal; this branch is the one that is rebased.

**4. Check only: residuals with empty last bins.** `opal_osa()` for the Dirichlet-multinomial is fine on the example model with random effects. The stand-alone test `prs/design-wave-3/dm-obs-residuals-test.R` had a non-finite residual in the last bin with fish when the bins after it were empty. Try `opal_osa()` in the package with such samples, with and without `random = "rdev_y"`. Compare with the multinomial. Do not fix anything here: write what happens, with a short script, in `notes.md`; I turn a real defect into an issue.

**Not in this PR:** the benchmark baseline and its bigeye case, credits, anything under `release-0.2.4`.

**Checks:** affected files as you go, then the full suite once in parallel parts (three at a time ran out of memory for #379's worker; use two) and R CMD check. NEWS entry only for part 3.

**Deliver** in this folder on your sandbox branch: `notes.md` and `pr-draft.md` (first line `# <title>`, blank line, body with the headings of the repository's template, no issue to close, attribution lines from your own session, no model names). One final message to the parent: head, table of times and expectations, counts, result of part 4, open points. Message earlier only if blocked.

## Test integrity comes first (user, 2026-12-23)

"It is important that test integrity is not degraded." Speed is second: if a file cannot be made faster without weakening a check, leave it slow and say so.

* No expectation removed, loosened, skipped or made conditional; no tolerance widened; no real fit replaced by a stored one where the test is about fitting, and no smaller model where the size, the data types or the number of fleets is what is tested.
* `notes.md` has a table with one row per changed test: what it guards, what changed in its set-up, the deliberate break used, and that both the old and the new version fail on it.
* Add one or two sentences with this rule to the test-times section of `.github/CONTRIBUTING.md`, in the commit of part 1.
* A separate reviewer repeats a sample of the breaks before the PR is offered.
