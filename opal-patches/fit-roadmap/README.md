# opal fitting roadmap: orchestrated work on #180, #184, #190, #171, #195

Plan for delivering thirteen opal issues as one PR each, worked in parallel
by Claude Code sessions. Sessions push PR branches to the user's fork
(`N-DucharmeBarth/opal`); the user opens each PR into
`N-DucharmeBarth-NOAA/opal@dev`, reviews and merges. Read `CLAUDE.md` first
for R set-up and GitHub access (its "fork workflow" is this plan's).
Commits go to the fork as branches, not as patch series.

## Repositories

| Repository | Role | Session access |
| --- | --- | --- |
| `N-DucharmeBarth-NOAA/opal` ("upstream") | Where PRs are opened, reviewed, merged | read (public) |
| `N-DucharmeBarth/opal` ("fork") | PR branches, throwaway run branches | push (`add_repo`, push) |
| `N-DucharmeBarth/opal-sandbox` (this repository) | Plan, `STATUS.md`, PR drafts and notes | push |

Rules for the fork:

* Sessions push only their own PR branches (names in the Sessions table)
  and `tmp-*` branches for hosted runs. They never push to the fork's `dev`
  or `main`, except the orchestrator's fast-forward sync below.
* Sessions never write to upstream: no PRs, comments, labels or workflow
  dispatches there. The user posts nothing written by Claude without
  reading it.
* The fork's `dev` mirrors upstream `dev` and never holds commits of its
  own. The orchestrator syncs it after every merge:
  `git fetch upstream dev && git push origin upstream/dev:refs/heads/dev`
  (fast-forward only; a refused push means something was committed there
  by mistake: stop and tell the user).
* Actions is enabled on the fork with opal's own workflows left on, so
  pushes to the fork run them there. Before every push to a PR branch:
  `git fetch origin` and, if the branch exists there,
  `git merge --ff-only origin/<branch>`, so nothing pushed to it (by the
  user or a workflow) is overwritten by `--force-with-lease`.
  `document.yaml` runs on any fork branch push touching `R/` and commits
  "Update documentation" if `man/`, `NAMESPACE` or `DESCRIPTION` differ
  from what roxygen makes. Such a commit means the local roxygen output
  differs from CI's: report it to the orchestrator rather than keep
  working around it. Each sync of the fork's `dev` runs R-CMD-check,
  test-coverage and pkgdown (deploying to the fork's `gh-pages`) in the
  fork; ignore those runs, the CI that counts is upstream's on the PR.
  Scheduled workflows do not run in forks; if any appear in the fork's
  Actions tab, tell the user.

Clone layout in every session:

```bash
git clone https://github.com/N-DucharmeBarth/opal /home/user/opal
git -C /home/user/opal remote add upstream https://github.com/N-DucharmeBarth-NOAA/opal
git -C /home/user/opal fetch upstream dev
```

Work always starts from `upstream/dev`.

## Starting point

* upstream `dev` at `f5698b4` (merge of #189); the fork's `dev` matches.
  #178 is done: `opal_fit()` has `newton_steps` and the bundled Opakapaka
  fit passes the gradient check. #178 is closed (2026-12-05).
* Issues, all open, posted 2026-12-04. Parents have no PR of their own; each
  is closed with its last sub-issue (see "Closing issues").
* opal's default branch is `main`, and every PR here targets `dev`, so
  GitHub's closing keywords in PR text never take effect. Issues are closed
  by the user when their PR merges into `dev` ("Closing issues").

| Parent | Sub-issues (one PR each) |
| --- | --- |
| — | #195 `opal_fit(verbose = )` |
| #190 multi-start | #193 `opal_fit(start = )`, `opal_jitter()`; #194 `opal_multistart()` |
| #171 IO yellowfin minima | #191 multi-start generator, reproducible fits; #192 article section |
| #180 optimisation diagnostics | #181 `opal_attach_fit(diagnostics = )`; #182 elapsed time; #183 gradient vector, KKT-masked gradient |
| #184 phased estimation | #185 store and validate `phases`; #186 fixed-effect phasing; #187 random effects in the last phase; #188 `opal_phases()`, vignette |

Not in this plan: #134 (selectivity time blocks; start it after #192 so the
stored IO yellowfin fits are not regenerated twice) and #142.

## Dependencies and merge order

```
                 #195 verbose ───────────────┬──────────────────┐
                                             ▼                  │
 Multi-start → IO YFT:  #193 start/jitter ─▶ #194 multistart ─▶ #191 IO YFT generator ─▶ #192 IO YFT article
                                                                │ (#191's results can inform #188's example)
                                                                ▼
 Diagnostics:           #181 attach diagnostics ─┬─▶ #182 elapsed time ◀── (#195)
                                                 └─▶ #183 gradient / bound-aware
                                                         │
 Phases:                #185 store/validate ─────────────┴─▶ #186 fixed-effect phases ─▶ #187 random effects ─▶ #188 helper + vignette
```

"Depends on" means merged into upstream `dev`, not just written.

| Wave | Issues | Unblocked by |
| --- | --- | --- |
| 1 | #195, #193, #181, #185 | nothing |
| 2 | #194, #182, #183 | #194 ← #193 + #195; #182 ← #181 + #195; #183 ← #181 |
| 3 | #191, #186 | #191 ← #194; #186 ← #182 + #183 + #185 |
| 4 | #192, #187 | #192 ← #191; #187 ← #186 |
| 5 | #188 | #186 (#187 for a random-effects example) |

**Merge order of the PRs that edit `.opal_optimise()` / `opal_fit()`:**
#195 → #193 → #183 → #182 → #194 → #186 → #187. Each is rebased onto
upstream `dev` after the one before it merges. #181 (`opal_attach_fit()`
only) and #185 (`opal_obj()` and validation only) can merge whenever they
are ready.

## Sessions

One orchestrator session, and one child session per track. A track's issues
run in sequence anyway, and a session per track keeps its R install (about
30 minutes per container, `shared/setup/install-r-opal.sh`) and its
knowledge of the code. At most two or three tracks are active at once: the
user reviews and merges every PR, and that is the limit.

| Track | Issues, in order | Starts | Sandbox branch (notes, drafts) | Fork PR branches |
| --- | --- | --- | --- | --- |
| A: fitting API | #195, #193, #194 | wave 1 | `claude/fit-track-a` | `195-fit-verbose`, `193-fit-start-jitter`, `194-multistart` |
| D: diagnostics | #181, #183, then #182 | wave 1 (#182 after #195 merges) | `claude/fit-track-d` | `181-attach-diagnostics`, `183-gradient-kkt`, `182-elapsed-time` |
| P: phases | #185, then #186, #187, #188 | wave 1 (#186 after #182, #183 merge) | `claude/fit-track-p` | `185-phases-store`, `186-phases-fixed`, `187-phases-random`, `188-phases-helper` |
| Y: IO yellowfin | #191, #192 | after #194 merges | `claude/fit-track-y` | `191-io-yft-multistart`, `192-io-yft-minima-article` |

Start A, D and P together; start Y when #194 merges (or when A finishes).
If a track's container is reclaimed while it waits for a merge, it
reinstalls R on resume; its pushed branches are unaffected.

### Roles

**User**: opens each PR from the fork into upstream `dev` (command below),
reviews, merges (merge commits, as for #189, so the fork's commit hashes
survive), and tells the orchestrator. If the user pushes edits to a PR
branch on GitHub before merging, they say so; the track pulls them before
any rebase.

**Orchestrator** (this repository, its own branch):
* Starts track sessions (`create_session`, `source_url` this repository,
  `source_revision` the orchestrator's pushed branch, `outcome_branch` the
  track's sandbox branch, the track prompt below). Each track needs the
  fork with push access and upstream with read access (`add_repo`).
* Keeps `opal-patches/fit-roadmap/STATUS.md` (one row per issue: state,
  fork branch and head commit, base commit, upstream PR, CI and benchmark
  results, notes) and pushes it after every change.
* Gates work on the dependency table: tells a track when its inputs have
  merged and it must rebase.
* Syncs the fork's `dev` after every merge (Rules for the fork, above).
* After every merge, gives the user the command that closes the PR's issue
  (and its parent, on the parent's last sub-issue), then checks with
  `gh api` that it is closed ("Closing issues").
* Before telling the user a branch is ready to open or merge: checks it
  contains the current upstream `dev` tip
  (`git merge-base --is-ancestor upstream/dev origin/<branch>`) and that
  its last pushed commit is the one the track reported.
* Writes one command block per step for the user (templates below), with
  real branch names and paths, never placeholders.
* Reads hosted results with `gh api` (runs, jobs, logs, artifacts) on both
  upstream (PR CI) and the fork (`tmp-*` runs), and records them in
  `STATUS.md` and the PR's notes.
* Checks tracks with `get_session` / `list_events`; a track that finished
  its turn may not send a message.

**Track session**: does the work for its issues in `/home/user/opal`,
verifies locally, pushes the PR branch to the fork and the notes and draft
to its sandbox branch, and reports to the orchestrator with `send_message`.
Never writes to upstream.

## Delivery of one PR

* **Fork branch** `<issue>-<topic>` (Sessions table), cut from
  `upstream/dev`, holding only the PR's commits.
* **Sandbox directory** `opal-patches/fit-roadmap/prs/<issue>-<topic>/` on
  the track's sandbox branch:
  * `notes.md`: base commit (full SHA of the upstream `dev` tip the branch
    sits on), head commit, what each commit does, what was verified
    locally (commands and results) and, later, hosted results (run ids,
    results).
  * `pr-draft.md`: the PR text, mirroring opal's PR template if it has one,
    with an `Issue: #<issue> (part of #<parent>)` line near the top (no
    closing keywords: they do nothing on a PR into `dev`), and the
    attribution footer from the session's instructions.
    Timing-sensitive PRs say whether the smoke A/B is expected to change.

Nothing from `opal-sandbox` goes into the opal branch.

### Local verification (every PR)

* `devtools::document()`, then `git diff --quiet -- man NAMESPACE`
  (`document.yaml` checks this).
* Tests: the new tests, plus the full `devtools::test()` when anything in
  `R/opal-fit.R`, `R/opal-lifecycle.R` or `R/opal-object.R` changed.
* `R CMD check --no-manual --ignore-vignettes` for PRs that add or change
  exported functions.
* Render every vignette the PR touches.
* The default path is unchanged where the issue says so: same `opt` and
  `fn`/`gr` evaluation counts for the Opakapaka quickstart fit as on the
  base commit (compare in one R session with both libraries, or record the
  base values first).
* The branch sits on the current upstream `dev` tip and the working tree is
  clean (`git status --porcelain` empty) when pushed.

### Hosted checks

* Opening the PR runs upstream CI on it: R-CMD-check, tests, document,
  pkgdown, test coverage, and **`benchmark.yaml`'s smoke timing A/B**
  (PR head merged into `dev` against the `dev` tip). No manual benchmark
  dispatch is needed. Fork PRs get a read-only `GITHUB_TOKEN`, which is all
  these workflows use; Codecov uploads tokenless.
* If upstream's Actions setting requires approval for fork PR workflows,
  the user clicks "Approve and run" once per PR.
* Expected for #195, #193, #194, #182, #183, #186, #187: counts unchanged
  (all defaults are unchanged behaviour). A deliberate change needs the
  `performance-accepted` label, applied by the user (a maintainer), and a
  `Performance rationale:` line in the PR text. No PR in this plan should
  need a baseline refresh; if one does (#191 changing `data/io_yft_*.rda`),
  follow #171's refresh steps in that PR.
* #191: the multi-start generator runs on a hosted runner, one thread,
  through a temporary push-triggered workflow on a throwaway fork branch
  (`tmp-191-io-yft-run`, as in #170). Actions must be enabled on the fork
  (Actions tab, once). The workflow is never part of the PR; delete the
  branch once its artifacts are saved. If an artifact download is refused
  in the session, the user runs `gh run download` and pushes the files to
  the track's sandbox branch.

## Rebase routine

After any merge into upstream `dev` that a track's open or pending branch
overlaps:

1. In `/home/user/opal`: `git fetch upstream dev`, `git fetch origin`,
   check out the PR branch, take any user edits
   (`git merge --ff-only origin/<branch>`), then `git rebase upstream/dev`.
   Commits already merged into `dev` keep their hashes (merge commits) and
   drop out of the rebase.
2. Resolve conflicts. `man/` is never merged by hand: regenerate with
   `devtools::document()`. NEWS.md and `_pkgdown.yml`: keep both entries.
3. Re-run the local verification above (full tests if `.opal_optimise()`
   changed), `git push --force-with-lease origin <branch>` (the open PR
   updates itself and CI reruns), update base and head commits in
   `notes.md`, push the sandbox branch, report.
4. The orchestrator re-checks that the branch contains the upstream `dev`
   tip before telling the user it is ready. If `dev` moves again before the
   merge, GitHub shows the PR as out of date; repeat from step 1 only if
   the new commits overlap or CI on the merge result fails.

A track may build on a sibling's unmerged branch to keep working (#194 on
#193: branch from `origin/193-fit-start-jitter`), but hands over only once
that branch has merged and its own branch is rebased onto upstream `dev`.

### Keeping collisions small

* **#195 refactors `.opal_optimise()` first**, with no change in behaviour:
  named steps (resolve the start; the pass loop, one record per pass; the
  Newton polish; attach and check). Later PRs then add code in different
  places rather than the same lines. Verified by identical `opt` and
  evaluation counts, and the PR's smoke A/B.
* **#186 is written against the merged #193, #195, #182 and #183**, not
  rebased across them: its phase loop has to combine `start`, `verbose`,
  the Newton polish and the per-pass records, which is design, not
  conflict resolution. Its tests cover those combinations.
* **IO yellowfin files are frozen while #191 is open:** no other PR
  touches `data-raw/generate-io-yft*`, `data-raw/io-yft-setup.R`,
  `inst/extdata/io_yft_*` or `data/io_yft_*`. Binary files cannot be
  merged; a conflict there means regenerating.

## Closing issues

An issue is closed when its PR merges into upstream `dev`, by the user (the
sessions cannot write to upstream). After each merge the orchestrator gives
one command, with the real issue and PR numbers, e.g. for #195 merged in
PR #196:

```bash
gh issue close 195 --repo N-DucharmeBarth-NOAA/opal --comment "Done in #196, merged into dev."
```

On a parent's last sub-issue, the same command closes the parent too:

```bash
gh issue close 194 --repo N-DucharmeBarth-NOAA/opal --comment "Done in #200, merged into dev." && gh issue close 190 --repo N-DucharmeBarth-NOAA/opal --comment "All sub-issues (#193, #194) merged into dev."
```

Parents and their last sub-issues: #190 with #194, #171 with #192, #180 with
#182, #184 with #188. "Closed" therefore means "on `dev`", not released on
`main`. `STATUS.md` shows each issue as in progress, PR open, merged into
`dev`, or closed; an issue merged but not yet closed is flagged there until
the orchestrator sees it closed.

## Where the records live

This plan, `CLAUDE.md` and the issue drafts are on `main` (merged from
`claude/admiring-lovelace-a02mj6`), so every new session reads the fork
workflow. While the work runs, `STATUS.md` lives on the orchestrator's
branch and each track's `prs/<branch>/` notes and drafts on its sandbox
branch, not on `main`. That is expected: the orchestrator merges the
tracks' sandbox branches into its own as series land, and the user merges
the orchestrator's branch into `main` at the end, or every so often to make
the board visible there. The orchestrator gives the command, e.g.:

```bash
gh pr create --repo N-DucharmeBarth/opal-sandbox --base main --head <orchestrator branch> --title "Fit roadmap: status and PR records" --body "STATUS.md and per-PR notes and drafts for opal #181-#195."
```

The sandbox's `tests.yaml` runs on such PRs; they touch no code, so it
should pass.

## User commands

Any terminal with `gh` logged in as the user's upstream account,
`N-DucharmeBarth-NOAA` (in a Codespace: `unset GITHUB_TOKEN`, then
`gh auth login`, GitHub.com, HTTPS, "Login with a web browser"). No opal
clone is needed. That account opens, merges and re-runs PRs and closes
issues on upstream, but has no write access to the fork
(`N-DucharmeBarth/opal`, the user's personal account):

* `gh pr create` therefore takes `--no-maintainer-edit`. By default it asks
  to let upstream maintainers push to the fork branch, which only an
  account with write access to the fork can grant ("Fork collab can't be
  granted by someone without permission"). The tracks push to the fork
  branch themselves, so the setting is not needed.
* Writes to the fork itself (deleting a `tmp-*` branch, "Sync fork") need
  the `N-DucharmeBarth` account: the fork's web pages logged in as it, or
  `gh auth login` as it and `gh auth switch` between the two.

Templates for the orchestrator. Fill in every name; each block is one
command the user can paste.

Open the PR (once per branch; the body comes from the track's sandbox
branch):

```bash
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/opal-patches/fit-roadmap/prs/195-fit-verbose/pr-draft.md?ref=claude/fit-track-a" > /tmp/pr-195.md && gh pr create --repo N-DucharmeBarth-NOAA/opal --base dev --head N-DucharmeBarth:195-fit-verbose --title "opal_fit(verbose = ): optional progress output while fitting (#195)" --body-file /tmp/pr-195.md --no-maintainer-edit
```

Sync the fork's `dev` (the orchestrator normally does this; the user can
press "Sync fork" on the fork's `dev` page instead):

```bash
gh repo sync N-DucharmeBarth/opal --branch dev
```

After a rebase there is nothing for the user to run: the PR updates when
the track force-pushes.

## Track session prompt

The orchestrator sends this, with the track's row from the Sessions table
and its notes below filled in:

> You are track <X> of the opal fitting roadmap. Read `CLAUDE.md` and
> `opal-patches/fit-roadmap/README.md` in this repository. Follow the
> "Repositories", "Delivery of one PR", "Rebase routine" and "Keeping
> collisions small" sections. Your issues, in order: <list>. Read each
> issue and its parent on GitHub (`gh api`) before starting it. Install R
> in the background first
> (`bash shared/setup/install-r-opal.sh > /tmp/install-r.log 2>&1`) and
> read the code while it runs. Attach the fork (`add_repo`
> N-DucharmeBarth/opal, push) and upstream (`add_repo`
> N-DucharmeBarth-NOAA/opal, read); set up `/home/user/opal` as in
> "Repositories" and work from `upstream/dev`. Push PR branches only to
> the fork, with the names <fork branches>, and notes and drafts only to
> <sandbox branch>. Never push to the fork's `dev` or `main`, and never
> write to upstream. When a branch is ready, or you are blocked, or a
> design choice belongs to the user, send the orchestrator
> (<orchestrator session id>) a short report: issue, fork branch and head
> commit, base SHA, what was verified, open questions. Wait for the
> orchestrator before starting an issue whose dependencies have not
> merged.

### Track notes

**A (#195, #193, #194)**
* #195 starts with the `.opal_optimise()` refactor (its own commit, no
  change in behaviour), then `verbose`. It measures per-pass elapsed time,
  which #182 later stores.
* #193: `opal_jitter(x, n = 7L, scale = 0.1, method = "uniform",
  seed = 174L)` must reproduce the benchmark harness's Opakapaka starts
  (`tests/testthat/helper-benchmark.R`); the harness itself is not
  changed.
* #194: one progress line per start at `verbose >= 1`.

**D (#181, #183, #182)**
* #181 and #183 do not wait for anything; #182 waits for #195 (it stores
  #195's timing rather than timing again).
* #183: `opal_check()` keeps gating on the raw max gradient; the masked
  value is reported only.

**P (#185, #186, #187, #188)**
* #185 does not change fitting and can merge early.
* #186 waits for #182 and #183 (and uses #193's `start`, #195's
  `verbose`); see "Keeping collisions small".
* #188's example model is the user's choice; #191's results help (ask the
  orchestrator to put the question to the user).

**Y (#191, #192)**
* Starts after #194 merges. The hosted run is the long step: set it up
  early on `tmp-191-io-yft-run` in the fork. IO yellowfin files are frozen
  for other tracks while #191 is open.
* #192 refits nothing: every figure comes from #191's saved optima.

## Before kickoff (user, once)

1. Done 2026-12-05: `N-DucharmeBarth/opal` is in the Claude GitHub App's
   repositories, so sessions can attach the fork with push access.
2. Done 2026-12-05: Actions enabled on the fork, opal's own workflows
   left enabled (see "Rules for the fork").
3. Optional: check upstream Settings → Actions → General → "Approval for
   running fork pull request workflows" (the default, first-time
   contributors only, needs no clicks for your PRs).

## Orchestrator kickoff

Once this branch has merged into `main`, start a new Claude Code session on
this repository (N-DucharmeBarth/opal-sandbox, `main`)
and send:

> Read `CLAUDE.md` and `opal-patches/fit-roadmap/README.md`, and act as
> the orchestrator it describes. First: attach the fork (`add_repo`
> N-DucharmeBarth/opal, push) and upstream (`add_repo`
> N-DucharmeBarth-NOAA/opal, read), set up a clone as in the plan's
> "Repositories" section, and check that the fork's `dev` matches upstream
> `dev`. Check the state of issues #181-#195 with `gh api`, create
> `opal-patches/fit-roadmap/STATUS.md` on your branch, and push. Then start
> tracks A, D and P as child sessions with the track prompt. Tell me what
> you started and when to expect the first branches.
