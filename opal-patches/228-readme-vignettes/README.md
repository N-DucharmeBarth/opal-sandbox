# opal #228: README and vignettes for 0.2.0 (plan)

Issue: upstream #228 "Update README & vignettes/* to opal v 0.2.0"; text in
`issue-draft-228-readme-vignettes.md` (identical to the posted issue).
Orchestrator: session_01DnfY2KPXVpkcWTGaKZVgDu, branch
`claude/opal-228-orchestrator`; memory in `STATUS.md`.

Base: upstream `dev` = `main` = `02a0ad2` (`v0.2.0`); fork `dev` checked equal.

## PRs

| # | Branch (fork) | Into | Worker | Notes |
| --- | --- | --- | --- | --- |
| W1 | `228-readme-vignettes-0.2.0` | `dev` | Sonnet (docs, mechanical) | all issue items; notes/draft in `prs/228-readme-vignettes-0.2.0/` on `claude/opal-228-worker` |

One PR: every item is text and links in `README.Rmd`/`README.md`,
`vignettes/*.qmd` and `_pkgdown.yml`; splitting would only add review rounds.

## Defaults for the open points in the issue

* **Citation:** keep the SC22 paper, add one sentence saying which version it
  describes, and point to `citation("opal")` (generated from DESCRIPTION) for
  citing the software version. No `inst/CITATION` unless the user asks.
* **Badges:** add `main` R-CMD-check and pkgdown badges next to the `dev`
  ones (workflow badge URLs with `?branch=main`), and rewrite the sentence.
* **Release-site links:** `https://n-ducharmebarth-noaa.github.io/opal/articles/...`
  (pkgdown `development: mode: release, destination: dev`: `main` builds the
  root, `dev` builds `/dev/`).
* **NEWS:** no `NEWS.md` edit; a one-line documentation entry in `pr-draft.md`.

## Pre-PR review (pilot, user decision 2026-12-09)

Reviewer: Sonnet (docs PR), report only, on `228-readme-vignettes-0.2.0` @
`179a3d0`; writes `prs/228-readme-vignettes-0.2.0/review.md` to sandbox
branch `claude/opal-228-review`. Prompt: ORCHESTRATION.md "Reviewer prompt".
Fixes, if any, by a short Sonnet fixer session; the user opens the PR from
the final head.

## After the PR merges into `dev`

The release site (root) is built from `main`, so the README and articles reach
it only with a `dev` -> `main` merge. Default: a docs-only `dev` -> `main` PR
right after #228's PR merges (no version bump; DESCRIPTION stays 0.2.0, no new
tag), as with #218. The user decides when the PR is merged.

## Worker prompt (W1)

> You are the worker for opal issue #228 (branch `228-readme-vignettes-0.2.0`).
> Read `CLAUDE.md`, `opal-patches/ORCHESTRATION.md`,
> `opal-patches/228-readme-vignettes/README.md` and
> `opal-patches/228-readme-vignettes/issue-draft-228-readme-vignettes.md`.
> Install R in the background first (`CLAUDE.md`). Attach the fork
> (`add_repo` N-DucharmeBarth/opal, push), clone it to `/home/user/opal`, add
> upstream, and work from `upstream/dev` (`02a0ad2`). Do every checklist item
> of the issue, using the defaults in the plan; text and links only, no model
> code. Do not edit `NEWS.md`: put the NEWS line in `pr-draft.md`. Verify once:
> re-knit `README.md` (`devtools::build_readme()` or
> `rmarkdown::render("README.Rmd")`), `pkgdown::check_pkgdown()`, render the
> vignettes you changed (`quarto render vignettes/<file>.qmd`, or
> `pkgdown::build_article()`), `grep -rn "opal/dev/" README.Rmd README.md vignettes`
> (only the development-documentation link may remain), and
> `python3 dev/check-site-links.py` on a built site if feasible. Push only
> `228-readme-vignettes-0.2.0` to the fork (one commit if you can), and
> `prs/228-readme-vignettes-0.2.0/notes.md` (base, head, files, verification,
> decisions) and `pr-draft.md` (title, body mirroring opal's PR template,
> "Closes #228" is fine but note closing keywords do not fire into `dev`) to
> sandbox branch `claude/opal-228-worker`. Send the orchestrator
> (session_01DnfY2KPXVpkcWTGaKZVgDu) exactly one message when the branch is
> ready or you are blocked: branch, head SHA, base, files changed,
> verification results, open questions. At most one earlier message with
> design questions and the defaults you are proceeding with. Then stop.
>
> Approvals go through the orchestrator: act autonomously within this task.
> If a tool call is refused, needs a permission you lack, or anything needs
> the user's approval, do not wait on a prompt in your own session: send the
> orchestrator one message (what, why, the exact command) and continue with
> other work or stop; the orchestrator relays it to the user.
