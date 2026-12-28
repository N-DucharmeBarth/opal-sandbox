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

## Shared container
Workers and reviewers of this wave run as subagents of the orchestrator session (it is at the session-creation depth limit), in one container.
* Use only your own checkout (named in your prompt). Do not touch another worktree, `/home/user/opal` or the sandbox's git state (no commit, checkout or stash there): write your notes files and leave the committing to the orchestrator.
* `/opt/renv46` is shared: never install into it. Use `devtools::load_all()`, or install opal into your own library (e.g. `/tmp/lib-<letter>`) and set `R_LIBS`.

## Statistical correctness (user principle, 2026-12-22; binding for workers and reviewers)
"Statistical correctness should override computational gains unless explicitly over-ruled." If a shortcut or approximation is not exactly equivalent, the PR text says so and gives the size of the effect, and the user decides. Reviewers check for unstated ones. Home: DESIGN §2 and CONTRIBUTING (opal PR 367).
* The scratchpad is shared: work in your own subdirectory, never at its root.

## Credit for borrowed work (user rule, 2026-12-22; binding for workers and reviewers)
* Credit code, equations and design ideas taken from another source (repository, paper, manual, platform) where they are used and in the PR text: the original source and the place where it was found. Reviewers check it.
* Full text: "Credit for borrowed work" in opal's `.github/CONTRIBUTING.md` (merged with #367).

## Before any review (user decision, 2026-12-22)
* Run the memory cases when the change affects building or fitting, and the extended tests (`OPAL_EXTENDED_TESTS=true`) of the files your change can affect, and put the numbers in `notes.md`.
