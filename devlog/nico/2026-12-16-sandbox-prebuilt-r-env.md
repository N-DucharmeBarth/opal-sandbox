---
date: 2026-12-16
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [infrastructure, sandbox, r-environment, github-actions, cost]
issues: []
prs: []
title: Prebuilt R environment for sandbox sessions - 39 min install down to about 1 min
---

## What happened
* Every Claude session spent about 30-40 min running `shared/setup/install-r-opal.sh`: about 243 R packages compiled from source, because CRAN and GitHub HTTP are blocked. The conda step takes about 1.5 min.
* A Sonnet prototype (about $2-3) packed `/opt/renv46` (2.6 GB on disk) into a 768 MB zstd tarball.
* The `r-env-release` workflow on opal-sandbox builds it on `ubuntu-latest` (Ubuntu 24.04 with glibc 2.39, the same as the session containers). It publishes release `r-env-<date>-<hash of shared/setup/r-env-recipe.txt>` with the tarball and a checksum (first release: `r-env-20261216-9f46c2a4`, run 49748610598, 31 min).
* `shared/setup/install-r-opal-fast.sh` downloads, verifies, unpacks and checks it in about 65 s in a fresh session (R, opal, RTMB, TMB, r4ss, the Opakapaka quickstart objective, Quarto). On any failure it falls back to the full build.

## Decisions (and why)
* Claude sessions may not create or edit GitHub releases (HTTP 403 for this session type). Routing the upload through Actions was blocked by auto mode until the user approved it directly, in the session doing it: a relayed approval from another session was not enough.
* The release is public (the sandbox is public); it holds only open-source R packages.
* The tag is a hash of the recipe file, so a change to the install needs a recipe edit, which then triggers a rebuild on main or the branch.

## Gotchas / lessons
* Release asset downloads (release-assets.githubusercontent.com) work through the session proxy.
* The conda prefix is baked into text files: the tarball must unpack at `/opt/renv46`.
* The extra R packages resolve to their latest versions on rebuild, so two releases can differ slightly.

## Open threads
* Merge `claude/sandbox-prebuilt-r-env` to main (user), so CLAUDE.md points every session at the fast script.
