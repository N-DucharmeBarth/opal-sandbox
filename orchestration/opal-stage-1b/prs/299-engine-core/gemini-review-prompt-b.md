You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). This is a short second review of one pull request branch: only what was added since your first review. Report only; do not change the branch.

Use R 4.6.2 (the version opal's CI and the sandbox use). On Windows, Rscript is usually not on the PATH; it is normally in C:\Program Files\R\R-4.6.2\bin. Find it first.

PowerShell:
  $rscript = "C:\Program Files\R\R-4.6.2\bin\Rscript.exe"
  if (-not (Test-Path $rscript)) { $rscript = (Get-ChildItem "C:\Program Files\R", "$env:LOCALAPPDATA\Programs\R" -Recurse -Filter Rscript.exe -ErrorAction SilentlyContinue | Where-Object FullName -like "*R-4.6.2*" | Select-Object -First 1).FullName }
  & $rscript --version

Git Bash:
  RSCRIPT="/c/Program Files/R/R-4.6.2/bin/Rscript.exe"
  [ -x "$RSCRIPT" ] || RSCRIPT="$(find "/c/Program Files/R" "$LOCALAPPDATA/Programs/R" -path '*R-4.6.2*' -name Rscript.exe 2>/dev/null | head -n 1)"
  "$RSCRIPT" --version

If neither finds R 4.6.2, say so in the report instead of using another version silently.

Setup (the same in both shells):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-299b
  cd opal-review-299b
  git remote add fork https://github.com/N-DucharmeBarth/opal
  git fetch fork 299-engine-core
  git checkout fork/299-engine-core
  git rev-parse HEAD             # must be 50122a449f4fd944775c77728121774dd00dee9a; stop and say so if it is not
  git diff fa5f15cb..HEAD        # what to review: 32 commits, about 2,000 lines, of which 400 in R/

fa5f15cb is the version you reviewed first (6985d453), moved unchanged onto the current dev and the final part 2 of #298. Everything before it is out of scope, unless a change in the range makes it wrong.

If packages are missing, restore the project's library as .github/CONTRIBUTING.md describes.

Run the tests of the change (several minutes). Set NOT_CRAN, because many tests are skipped without it.

PowerShell:
  $env:NOT_CRAN = "true"
  & $rscript -e "testthat::test_local(filter = '^(engine-.*|spec-299-.*|opal-setup|opal-setup-catalogue)$')"

Git Bash:
  NOT_CRAN=true "$RSCRIPT" -e "testthat::test_local(filter = '^(engine-.*|spec-299-.*|opal-setup|opal-setup-catalogue)\$')"

To compare with the version you reviewed, make a second folder with `git worktree add ../opal-before-299b fa5f15cb`, and load each with `pkgload::load_all()` in its own R process. For the memory commit alone, compare 50122a44 with its parent eb7f06df.

How to run the engine: `e <- opal:::.opal_engine_inputs(cfg)` makes its tables from a configuration, and `opal:::.opal_engine(e$parameters, e, keep_history = TRUE)` runs it. tests/testthat/helper-engine-inputs.R and helper-engine-walk.R have small models. The function of the catch alone is `opal:::.opal_harvest_rate_removal()`.

What is new:
A. The fixes of your first review's findings: B1, S1 to S6, N1 to N5, D3 (94e28b58 to a1cdeb0f). D1 and D2 went to other issues.
B. The penalty on lost catch (#351; 8b840f6e to eb7f06df), dev/ENGINE-SPEC.md R29 and R/engine-removal.R. Default preset only. For each removal event, and each fleet r with a catch above 0 whose fish within reach are V (in the unit of the catch):
     L = log((V + 1e-6) / (V + 1e-24));  lost_penalty = max(0, L - 1e-6)^2 / eps
   The penalty on a harvest rate that is too high now reads
     demand = hmax + sum_r catch * max(sel) * 1e-6 / ((V + 1e-24) * (V + 1e-6))
   in place of hmax. The cap still reads hmax.
C. The memory commit (50122a44): two loops in the check of shared elements of `opal_setup()` skip labels that have a single element.

Settled (do not report these as bugs, but do report code that does not implement them; the decisions of your first prompt also still hold):
1. That catch lost because a selectivity finds almost no fish is penalised under the default preset, and not under the legacy preset (the maintainer, 2026-12-24).
2. The log of the share found, not the share lost, which goes flat at 1. The size of the catch does not matter, only the share.
3. `demand` is a bound: equal to the exact rate for one fleet, never below it for several, and above it where a fleet that finds almost no fish fishes other ages than the largest rate. The exact rate would add over 20% to the tape of `io_yft`.
4. A catch that is both more than the fish and not found is charged for each of the two reasons. "No double penalty" means that neither term charges the other's loss: with an ordinary V the lost part is exactly 0 however large the catch, and with a small catch only the lost part acts, except for what `demand` adds when V is far below the catch.
5. At the threshold the value and the first derivative are continuous and the second derivative is not. The threshold is where L is 1e-6, a V of about 1.
6. The constants 1e-6, 1e-24 and `eps` = 0.001. That 1e-6 has no unit, so that a very small stock in large units can meet the message, is known and is open in #351; so is the scale of the penalty.
7. Six of 150 starts with a double Richards curve and almost no fish still do not recover the catch: a curve that has gone to exactly 0 with a derivative of 0 gets no push.
8. `lost_catch_penalty` is a penalty, by removal row. The catch that is lost is `catch_not_taken`: catch in the data minus catch taken, for either reason.
9. M below 0 or not finite is refused at every age, M of 0 at the last age.

What to attack (reproduce every claim; your own calculation in plain R, not the package's helpers):
1. The penalty at its threshold, from both sides: value and gradient continuous? Is the automatic gradient right there, and at an excess of exactly 0? Compare with central differences or with the formula in high precision (Rmpfr).
2. Exactly 0, value and gradient, when no catch is lost: in the four bundled models, and in random models with V from 1 upwards. Is the objective of a model that takes its catch the same, bit for bit, as at fa5f15cb under both presets? Gradients under the default preset may differ by about 1e-14, since the order of a sum changed.
3. No double penalty with the cap (settled point 4). Look for a feasible point (every fleet finds its fish, and hmax well below 1) with a penalty above rounding, and for a point where moving a selectivity OFF the fish lowers the total penalty. We checked this in a few cases only (a flat selectivity, 100 fish, catches of 120, 300 and 1,000); in 20,000 random events we checked only that `demand` is never below the exact rate.
4. The reported loss: is `catch_not_taken` equal to the catch in the data minus the catch at age that the model takes, summed with weight where the catch is in weight, for several fleets and events, in weight and in numbers, when the cap acts, when the fish are not found, and with both at once?
5. Extremes: V of 0, 1e-300, 1e-24, 1e-6; a catch of 0, very small, 1e6 times the stock; one age class; several partitions. All values and gradients finite? Does a tape made at one point give the values and gradients of a new tape at a distant one, across the threshold too?
6. The memory commit: same issues, texts, order and number as the parent for every table of shared elements, also with several faults at once, labels of one element, missing labels. Results of `opal_setup()` identical.
7. The fixes of your first review: is each finding really closed, and did a fix break something else? In particular the store of curves (S5: one calculation per version for all biology rows): can two different curves ever get the same key? And the check of M (B1): can it now stop a model that is right?
8. Mutations: break the lines of R/engine-removal.R, .opal_engine_biology_at(), the store of curves and the two loops one at a time, and run the tests above. For each change that no test notices, give the change and a hand-worked test that would.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean, what you did not run, and on which system and R version you ran it.
