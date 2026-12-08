---
date: 2026-12-08
author: nico
agent: orchestrator
topics: [workflow, orchestration, github-access, fork, ci, benchmark, copilot, lessons]
issues: [172, 174, 200, 207]
prs: [196, 201, 207, 211, 218, 219]
title: Lessons from building the multi-session Claude workflow for opal (patch series to fork to orchestrator/workers)
---

## What happened
* 12-02/03: #172 and #174 were delivered as `git am` patch series from the sandbox (`opal-patches/172-atomic-matmul/`, `174-multistart-count-gate/`), applied by hand in a Codespace. Workable, but every change was a manual round trip.
* 12-04 to 12-07: the fit roadmap moved to the fork workflow (sessions push PR branches to `N-DucharmeBarth/opal`; the user opens PRs upstream) with one orchestrator and four long-lived tracks. It delivered, at over $250 in session cost (`2026-12-07` entry).
* 12-08: the 0.2.0 release ran the leaner version (`opal-patches/ORCHESTRATION.md`): short-lived workers, one report each, `STATUS.md` as memory. W1 cost ~$0.70.

## Decisions (and why)
* Fork + user-opened PRs: the Claude GitHub App cannot be installed on the `N-DucharmeBarth-NOAA` org, so no session can write upstream; the user stays the only writer there, which also keeps review in their hands.
* Commands handed to the user are paste-ready: real branch names, PR text fetched from the sandbox with `gh api ... contents/...?ref=<branch>`, `--no-maintainer-edit`, steps chained with `&&`.
* Issue and PR text are drafted in the sandbox (`issue-draft-*.md`, `pr-draft.md`) so workers never need upstream reads and the user posts only what they have read.

## Gotchas / lessons
* Access: a session cannot attach both `opal` repositories (same name). Upstream API reads need a separate session with upstream as its `source_url`; `add_repo` upstream read from elsewhere gives anonymous git only, every `gh api` is 403 (cost a wasted reader on #218).
* A session started from upstream cannot `add_repo` the sandbox either (the Copilot-dump session for #218 was refused), so verbatim review text must come from a reader's message or a user paste.
* User side: in a Codespace `unset GITHUB_TOKEN` and `gh auth login`, or re-runs and PR creation are refused. The user's `gh` login (`N-DucharmeBarth-NOAA`) cannot write to the fork: hence `--no-maintainer-edit`, and branch deletes on the fork need the `N-DucharmeBarth` account (a delete returned 404).
* Fork: Actions is on, and `document.yaml` can push "Update documentation" to a PR branch; always `git fetch` + `merge --ff-only` before `--force-with-lease`. The fork's `dev` only ever fast-forwards to upstream's.
* Hosted diagnosis: a throwaway `tmp-*` fork branch with a temporary push-triggered workflow found #200 (OpenBLAS 0.3.20 Cooperlake kernels break `chol()` on some Azure runners) in a few runs; never put such workflows in a PR.
* Benchmarks: `timing-ab` runs the HEAD harness against both libraries, so harness changes must cope with an older BASE (#218 failed because 0.1.1 lacks `io_yft_*` data; fixed in #219). A deliberate regression hook must be confined to the HEAD child and live only on throwaway branches.
* Artifacts redirect to Azure storage hosts the session network sometimes refuses; ask the user to `gh run download` and push the files.
* Copilot reviews found real bugs on most PRs (#206 map order, #211 article start values, five on #218): request them at PR open, and verify each claim against the code (#218's MCMC claim did not reproduce).
* Cost: cache reads dominate; long sessions and status-relay turns were the waste. Keep sessions short, messages final, NEWS out of feature PRs. Closing keywords do not fire on PRs into `dev`; close issues by hand.

## Open threads
* NEWS fragments (`news/<issue>.md`) for opal, which would remove the release-prep NEWS step.
* Whether the CI reader should stay a session or become user `gh pr checks` pastes by default.
