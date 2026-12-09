---
date: 2026-12-09
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2GNPCVuE5LwauCmzan
topics: [docs, design, workflow, release, ci, review]
issues: [228]
prs: [229, 230, 231]
title: opal design document (dev/DESIGN.md) merged and released to main with the #228 docs
---

## What happened
* The user's `DESIGN.md` and opal patch went in as #230 (fork `design-doc`): `dev/DESIGN.md`, links from `.github/CONTRIBUTING.md` and `.github/copilot-instructions.md`, `.Rbuildignore`. Sonnet worker (~$0.45) and Sonnet pre-PR reviewer (~$0.56).
* One docs-only `dev` -> `main` (#231) carried #229 (#228 README/vignettes) and #230; `main` = `dev` = `34e7515`, no version change or tag. Record: `opal-patches/design-doc/STATUS.md`.
* Sandbox workflow now uses the design document: `ORCHESTRATION.md` §4a (planning design notes, worker reads §5-7, reviewer fifth area as design questions, end-of-wave DESIGN.md proposals) and a `CLAUDE.md` pointer.

## Decisions (and why)
* PR into `dev`, then a joint docs-only `dev` -> `main` with #229 (user's choice): keeps the dev-first flow and one `main` merge.
* Review fixes to the user's prose went to the user first: DESIGN.md claimed a recruitment "lag of zero or one step" that opal does not have (`R/dynamics.R:314`); copilot-instructions now says sections 2, 6, 7 for planning and 5-7 for implementing, as DESIGN.md §1 does.
* Small fixes made by the orchestrator directly instead of a fixer session.

## Gotchas / lessons
* pkgdown renders `.github/CONTRIBUTING.md` and `copilot-instructions.md` into the site, so a relative link to a non-site file (`../dev/DESIGN.md`) fails `dev/check-site-links.py`. Link such files by absolute GitHub URL. Neither the worker, the reviewer nor the orchestrator caught it; add it to docs-PR review checks.
* `phased-estimation.qmd` [random] (`random = "rdev_y"`) failed once with "Initial objective or gradient is not finite" on ubuntu-22.04 and passed on re-run: runner-dependent, possibly the #200 OpenBLAS issue in the Laplace path.
* Fast-forward `dev` to `main` without a clone: `gh api -X PATCH repos/N-DucharmeBarth-NOAA/opal/git/refs/heads/dev -f sha=<main sha> -F force=false`; it returns 422 if run before the `dev` -> `main` merge (harmless).

## Open threads
* Draft an issue if the `phased-estimation` [random] failure recurs.
* Branches `claude/opal-design-doc-orchestrator` and `claude/opal-228-orchestrator` still to go to sandbox `main` (ORCHESTRATION.md §4a, naming rule).
* End-of-wave DESIGN.md update proposals start with the next batch.
