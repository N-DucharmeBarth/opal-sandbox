CI and article robustness: render all documents on an unusable diff base, validate the quickstart fit before replacing it, guard the multistart article (#220, #225, #227)

Closes #220
Closes #225
Closes #227

## Problem

* #220: `render-rmarkdown.yaml` renders the documents changed between
  `github.event.before` and `GITHUB_SHA`. After a force-push the old tip is
  not in the checkout, and a fallback base equal to `GITHUB_SHA` gives an
  empty diff, so changed documents were skipped silently.
* #225: `data-raw/generate-opaka-quickstart-fit.R` deleted the bundled fit
  before validating the new one.
* #227: `opakapaka-fit-review.qmd` assumed the multistart finds two minima
  and that both pass `opal_check()`; a platform that groups them differently
  would abort the render.

## Change

* `.github/workflows/render-rmarkdown.yaml`: when the base cannot be resolved
  (`git cat-file -e` fails, including no merge base for a new branch) or
  equals `GITHUB_SHA`, all `README.Rmd` and `vignettes/*.qmd` are rendered and
  the log says why. Normal pushes and new branches with changes behave as
  before (checkout already has `fetch-depth: 0`).
* `data-raw/generate-opaka-quickstart-fit.R`: saves to a tempfile, reads it
  back and runs `opal_check()` on it, then copies that validated file over the bundled one (stopping if the copy fails).
* `vignettes/opakapaka-fit-review.qmd`: the prose on the number of minima,
  starts per minimum, `opal_check()` outcomes and the bundled fit's minimum
  is generated from the result; `minimum_2` and `opal_compare()` are used
  only when two or more minima exist. Starts that did not converge and
  unchecked fits (`NA`) are reported rather than aborting. The rendered text is
  unchanged here.
* Also: `vignettes/phased-estimation.qmd`: the random-effect fit starts from
  the estimates of the fixed-effect fit above (deviations at 0), with two
  sentence on this being the recommended start for a Laplace fit. Context for
  #267, not a fix: the start check of this chunk failed on some hosted
  runners and could not be reproduced. The change is expected to make the
  start evaluation more robust; the numbers are unchanged here (Laplace
  objective 1863.91, sigma_R 0.304).

## Verification

* Workflow selection logic: tested on a scratch git repo for a normal push,
  a force-push with an unreachable before SHA, a new branch, a new branch at
  the dev tip and other edge cases (notes). The workflow itself was not run; it triggers on `push` only (no
  `workflow_dispatch`), so the render-all branch can be exercised only by a push.
* Generator run: the regenerated fit equals the bundled one except the
  package version, creation time and runtime id; not committed.
* Both articles render; `R CMD check --no-manual --ignore-vignettes` has no
  errors or warnings (same two notes as before). No package code changed.
* The commits cherry-pick cleanly onto `main` (34e7515).

## NEWS

No user-visible change (CI, a development script and articles).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JfHVh7jdKTLJEaqu3
