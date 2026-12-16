---
date: 2026-12-16
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [sandbox, setup, ci]
issues: []
prs: [sandbox-35]
title: Sandbox PR 35 merged - prebuilt R environment is the default set-up
---

## What happened
* Sandbox PR 35 merged into main. `bash shared/setup/install-r-opal-fast.sh` installs the prebuilt `/opt/renv46` in about 1 min. The full build takes about 39 min and is the fallback.
* Copilot found 4 real problems, all fixed in 4fd90e8:
  * concurrent release builds of one recipe;
  * the fallback skipping temp-file cleanup (`exec`);
  * an exported `OPAL_REF` ignored by the fast path;
  * a working prefix from an older recipe being reused.
* The installer now records the recipe hash in `/opt/renv46/.r-env-recipe`.
* The `tests` job failed once in pak's dependency install (a downloaded archive could not be opened). A rerun of the failed job passed; it was not related to the change.

## Gotchas / lessons
* Worker briefs can now say just `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1`.
* The first fast install on an existing prefix re-downloads once, since older installs have no recipe marker.
