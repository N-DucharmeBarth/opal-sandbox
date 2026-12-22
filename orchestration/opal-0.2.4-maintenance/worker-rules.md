# Rules for every worker of this wave

* Read CLAUDE.md, your brief, the issue text(s) it names, and opal's `dev/DESIGN.md` §5-7. No other history is needed.
* Base `upstream/dev` b69f483b. Push only your PR branch to `origin` (the fork); fixes after a review go on `tmp-*` branches. Never push `dev` or `main`, never write to upstream, never open a PR. `git fetch origin` before every push.
* R: `/opt/renv46` and the exports in CLAUDE.md; `R --no-init-file`. `NOT_CRAN=true`, `OPAL_SOURCE_ROOT` = your checkout. Run one R job at a time where you can.
* Each new test must fail with its fix reverted (check it). No skipped or weakened tests. New conditions use `.opal_abort()` / the package's classed style. Regenerate `man/` with roxygen; NAMESPACE by roxygen only.
* Do not edit `NEWS.md`; the NEWS entry goes in `pr-draft.md`. No model identifier in commits, code or PR text. Commit messages end with the attribution lines given in your prompt.
* PRs #353 (`337-followup`), #354 (`347-setup-start-messages`) and #355 (`350-attach-retry`) will merge soon: keep edits in `R/opal-object.R`, `R/opal-estimates.R`, `R/opal-lifecycle.R`, `R/opal-fit.R`, `dev/CONFIG-SPEC.md` minimal. Before reporting run `git merge-tree --write-tree <your head> origin/<each>` and record the result.
* Verify once before the push: touched test files, then the full suite, then `_R_CHECK_FORCE_SUGGESTS_=false R CMD check --no-manual --ignore-vignettes`.
* The fork's `document.yaml` may push an "Update documentation" commit to your branch: report it.
* Write `prs/<branch>/notes.md` (base, head, what changed, verification with real counts, decisions, conflicts, open questions) and `prs/<branch>/pr-draft.md` (line 1 `# title`, blank line, body: "Closes #n", Changes, Numerical impact, Verification, NEWS). Plain, short sentences. The body ends with the attribution lines in your prompt.
* Report once, briefly: branch, head, verification, open questions. Report failures as failures.
