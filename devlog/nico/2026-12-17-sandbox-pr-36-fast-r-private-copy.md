---
date: 2026-12-17
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [sandbox, setup]
issues: []
prs: [sandbox-36]
title: Sandbox PR 36 merged - fast R installer runs from a private copy of shared/setup
---

## What happened
* The #248 worker started `install-r-opal-fast.sh` in the background on sandbox main, then switched the same checkout to the orchestrator branch three seconds later.
* That branch predated the fast-install files, so `check-r-env.sh` vanished mid-download. The script fell back to the 40-minute full build, although the download and checksum had worked.
* The worker noticed and recovered from a worktree of `origin/main`; R was ready in about 90 s.
* Fix (PR 36): the installer copies `shared/setup` into its temporary directory first, and runs the check and any fallback from that copy. Tested with the original scripts deleted mid-run.

## Gotchas / lessons
* Orchestrator branches must merge sandbox main before every push. Workers branch their notes from them, so an old orchestrator branch strips newer shared files from the worker's checkout.
* Background jobs should not run from a checkout the session will switch.
