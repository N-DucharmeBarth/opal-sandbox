# opal fitting roadmap: orchestrated work on #180, #184, #190, #171, #195

Plan for delivering thirteen opal issues as one PR each, worked in parallel
by Claude Code sessions in this repository and applied by the user in an
opal Codespace. Read `CLAUDE.md` first: R set-up, and the opal workflow
(Claude reads opal but cannot push to it or comment on it; patches are
delivered with `git format-patch` through this repository).

## Starting point

* opal `dev` at `f5698b4` (merge of #189). #178 is done: `opal_fit()` has
  `newton_steps` and the bundled Opakapaka fit passes the gradient check.
  #178 stays open until `dev` merges into `main` (or the user closes it).
* Issues, all open, posted 2026-12-04. Parents have no PR of their own; each
  closes with its last sub-issue (`Closes #<parent>` in that PR's text takes
  effect once it reaches opal's default branch).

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

"Depends on" means merged into `dev`, not just written.

| Wave | Issues | Unblocked by |
| --- | --- | --- |
| 1 | #195, #193, #181, #185 | nothing |
| 2 | #194, #182, #183 | #194 ← #193 + #195; #182 ← #181 + #195; #183 ← #181 |
| 3 | #191, #186 | #191 ← #194; #186 ← #182 + #183 + #185 |
| 4 | #192, #187 | #192 ← #191; #187 ← #186 |
| 5 | #188 | #186 (#187 for a random-effects example) |

**Merge order of the PRs that edit `.opal_optimise()` / `opal_fit()`:**
#195 → #193 → #183 → #182 → #194 → #186 → #187. Each is rebased onto the one
before it after that one merges. #181 (`opal_attach_fit()` only) and #185
(`opal_obj()` and validation only) can merge whenever they are ready.

## Sessions

One orchestrator session, and one child session per track. A track's issues
run in sequence anyway, and a session per track keeps its R install (about
30 minutes per container, `shared/setup/install-r-opal.sh`) and its
knowledge of the code. At most two or three tracks are active at once: the
user applies and merges every PR, and that is the limit.

| Track | Issues, in order | Starts | Sandbox branch | opal PR branches |
| --- | --- | --- | --- | --- |
| A: fitting API | #195, #193, #194 | wave 1 | `claude/fit-track-a` | `195-fit-verbose`, `193-fit-start-jitter`, `194-multistart` |
| D: diagnostics | #181, #183, then #182 | wave 1 (#182 after #195 merges) | `claude/fit-track-d` | `181-attach-diagnostics`, `183-gradient-kkt`, `182-elapsed-time` |
| P: phases | #185, then #186, #187, #188 | wave 1 (#186 after #182, #183 merge) | `claude/fit-track-p` | `185-phases-store`, `186-phases-fixed`, `187-phases-random`, `188-phases-helper` |
| Y: IO yellowfin | #191, #192 | after #194 merges | `claude/fit-track-y` | `191-io-yft-multistart`, `192-io-yft-minima-article` |

Start A, D and P together; start Y when #194 merges (or when A finishes).
If a track's container is reclaimed while it waits for a merge, it
reinstalls R on resume.

### Roles

**User** (opal Codespace): runs the commands the orchestrator gives, opens
each PR into `dev`, reviews, merges (merge commits, as for #189), and tells
the orchestrator. Posts nothing written by Claude without reading it.

**Orchestrator** (this repository, its own branch):
* Starts track sessions (`create_session`, `source_url` this repository,
  `source_revision` the orchestrator's pushed branch, `outcome_branch` from
  the table, the track prompt below). Each track needs read access to opal
  (`add_repo` N-DucharmeBarth-NOAA/opal, read).
* Keeps `opal-patches/fit-roadmap/STATUS.md` (one row per issue: state,
  base commit, sandbox branch and commit, opal PR, hosted runs, notes) and
  pushes it after every change.
* Gates work on the dependency table: tells a track when its inputs have
  merged and it must rebase.
* Before giving the user any command: checks the series applies to the
  current `dev` tip (`git worktree add --detach <tmp> origin/dev`,
  `git am`, then compare with the track's tree: `git diff --quiet`).
  Needs git only, not R.
* Writes one command block per step for the Codespace (templates below),
  with real branch names and paths, never placeholders.
* Reads hosted results with `gh api` (runs, jobs, logs, artifacts) and
  records them in `STATUS.md` and in the series README.
* Checks tracks with `get_session` / `list_events`; a track that finished
  its turn may not send a message.

**Track session**: does the work for its issues in a local opal clone,
verifies locally, exports patch series here, pushes its branch, and reports
to the orchestrator with `send_message`. Never writes to GitHub
(opal or this repository's PRs/issues).

## Delivery of one PR

Directory `opal-patches/<issue>-<topic>/` on the track's branch (the topic
as in the opal PR branch name, e.g. `opal-patches/195-fit-verbose/`):

* `000N-*.patch`: `git format-patch` from the opal clone, `--binary` when
  the series has binary files (`.rds`, `.rda`).
* `README.md`: base commit (full SHA of the `dev` tip it applies to), what
  each patch does, what was verified locally (commands and results) and,
  later, on hosted runners (run ids, results).
* `pr-draft.md`: the PR text, mirroring opal's PR template if it has one,
  ending with `Closes #<issue>` (and `Closes #<parent>` on a parent's last
  sub-issue), and the attribution footer from the session's instructions.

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
* The series applies to a clean checkout of its base (`git worktree add
  --detach`, `git am`, `git diff --quiet` against the track's branch).

### Hosted checks

* PR CI (R-CMD-check, tests, document, pkgdown) runs when the user opens
  the PR.
* Benchmark smoke A/B, BASE = the base commit, for every PR that changes
  `.opal_optimise()` or `opal_fit()`: #195, #193, #194, #182, #183, #186,
  #187. Expected: counts unchanged (all defaults are unchanged behaviour).
  The user may cancel the `instructions` job (needed only for a baseline
  refresh). No PR in this plan should need a baseline refresh; if one does
  (#191 changing `data/io_yft_*.rda`), follow #171's refresh steps in that
  PR.
* #191: the multi-start generator runs on a hosted runner, one thread,
  through a temporary push-triggered workflow on a throwaway opal branch
  (as in #170). The workflow is never part of the PR. If an artifact
  download is refused, the user runs `gh run download` in the Codespace
  and pushes the files to the track's branch.

## Rebase routine

After any merge into `dev` that a track's open or pending series overlaps:

1. In the track's opal clone: `git fetch origin dev`, then
   `git rebase origin/dev`. Commits already on `dev` (applied with `git am`
   in the Codespace, so with other hashes) are dropped by content. If the
   user changed a PR on GitHub before merging it, rebase onto the merged
   state; the user tells the orchestrator about such edits.
2. Resolve conflicts. `man/` is never merged by hand: regenerate with
   `devtools::document()`. NEWS.md and `_pkgdown.yml`: keep both entries.
3. Re-run the local verification above (full tests if `.opal_optimise()`
   changed), re-export the series, update the base commit in the README,
   push, report.
4. The orchestrator re-checks the series against the current `dev` tip
   before giving the user the command. If `dev` moves between that check
   and the user's apply, `git am` fails, nothing is pushed (the commands
   chain with `&&`), and the routine starts again.

A track may build on a sibling's unmerged series to keep working (#194 on
#193), but hands over only once that series has merged.

### Keeping collisions small

* **#195 refactors `.opal_optimise()` first**, with no change in behaviour:
  named steps (resolve the start; the pass loop, one record per pass; the
  Newton polish; attach and check). Later PRs then add code in different
  places rather than the same lines. Verified by identical `opt` and
  evaluation counts, and the benchmark smoke A/B.
* **#186 is written against the merged #193, #195, #182 and #183**, not
  rebased across them: its phase loop has to combine `start`, `verbose`,
  the Newton polish and the per-pass records, which is design, not
  conflict resolution. Its tests cover those combinations.
* **IO yellowfin files are frozen while #191 is open:** no other PR
  touches `data-raw/generate-io-yft*`, `data-raw/io-yft-setup.R`,
  `inst/extdata/io_yft_*` or `data/io_yft_*`. Binary files cannot be
  merged; a conflict there means regenerating.

## Codespace commands

Codespace set-up, once per terminal: `unset GITHUB_TOKEN`, then
`gh auth login` (GitHub.com, HTTPS, "Login with a web browser"). Repeat it
if a push or `gh workflow run` is refused.

Templates for the orchestrator. Fill in every name; each block is one
command the user can paste. Each track has its own sandbox clone, under
`/tmp/opal-sandbox-<track>`.

Apply a series and push the opal branch (first time and after a rebase;
the branch is the user's own PR branch, so replacing it is safe once any
GitHub edits have been taken into the series):

```bash
sb=/tmp/opal-sandbox-a && { [ -d "$sb" ] || git clone -q https://github.com/N-DucharmeBarth/opal-sandbox "$sb"; } && git -C "$sb" fetch -q origin claude/fit-track-a && git -C "$sb" checkout -q --detach FETCH_HEAD && git fetch origin dev && git checkout -B 195-fit-verbose origin/dev && git am "$sb"/opal-patches/195-fit-verbose/*.patch && git push --force-with-lease -u origin 195-fit-verbose
```

Open the PR (once per branch):

```bash
gh pr create --repo N-DucharmeBarth-NOAA/opal --base dev --head 195-fit-verbose --title "opal_fit(verbose = ): optional progress output while fitting (#195)" --body-file /tmp/opal-sandbox-a/opal-patches/195-fit-verbose/pr-draft.md
```

Benchmark smoke A/B against the series' base commit:

```bash
gh workflow run benchmark.yaml --repo N-DucharmeBarth-NOAA/opal --ref 195-fit-verbose -f timing_profile=smoke -f base_ref=<full SHA of the base>
```

## Track session prompt

The orchestrator sends this, with the track's row from the Sessions table
and its notes below filled in:

> You are track <X> of the opal fitting roadmap. Read `CLAUDE.md` and
> `opal-patches/fit-roadmap/README.md` in this repository; follow the
> "Delivery of one PR", "Rebase routine" and "Keeping collisions small"
> sections. Your issues, in order: <list>. Read each issue and its parent
> on GitHub (`gh api`) before starting it. Install R in the background
> first (`bash shared/setup/install-r-opal.sh > /tmp/install-r.log 2>&1`)
> and read the code while it runs. Clone opal (`add_repo`
> N-DucharmeBarth-NOAA/opal, read access) to `/home/user/opal` and work
> from `origin/dev`. Push only to <sandbox branch>. Do not write to
> GitHub. When a series is ready, or you are blocked, or a design choice
> belongs to the user, send the orchestrator (<orchestrator session id>) a
> short report: issue, sandbox commit, base SHA, what was verified, open
> questions. Wait for the orchestrator before starting an issue whose
> dependencies have not merged.

### Track notes

**A (#195, #193, #194)**
* #195 starts with the `.opal_optimise()` refactor (its own patch, no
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
  early. IO yellowfin files are frozen for other tracks while #191 is
  open.
* #192 refits nothing: every figure comes from #191's saved optima.

## Orchestrator kickoff

Start a new Claude Code session on this repository (N-DucharmeBarth/opal-sandbox)
and send:

> Fetch branch `claude/admiring-lovelace-a02mj6` and merge it into your
> branch. Read `CLAUDE.md` and `opal-patches/fit-roadmap/README.md`, and
> act as the orchestrator it describes. First: check opal's `dev` tip and
> the state of issues #181-#195 with `gh api`, create
> `opal-patches/fit-roadmap/STATUS.md`, push, then start tracks A, D and P
> as child sessions with the track prompt. Tell me what you started and
> when to expect the first series.
