`render-rmarkdown.yaml` decides which documents to render from `git diff --name-only "$BEFORE_SHA" "$GITHUB_SHA"`. After a force-push to `dev`, the previous tip (`github.event.before`) may no longer be reachable in the checkout. When the job then falls back to a merge base that equals `GITHUB_SHA`, the diff is empty and every changed `README.Rmd` / `vignettes/*.qmd` is silently skipped.

Found by the Copilot review of #218 (`.github/workflows/render-rmarkdown.yaml`, around line 58).

**Proposed fix:** when `BEFORE_SHA` cannot be resolved (`git cat-file -e "$BEFORE_SHA^{commit}"` fails), or the resulting diff base equals `GITHUB_SHA`, render all eligible documents instead of none, and say so in the log.

CI only; no effect on the package.
