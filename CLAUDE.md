# Notes for Claude Code

## Development log (read first)

`devlog/` is the running record of what was done, decided and learned. At the
start of every session read `devlog/README.md` and `devlog/INDEX.md`, then
the full entries from the last ~14 days plus older ones whose topics match
your task.

* Orchestrators write an entry on the day of a user decision, after every
  merge and at the end of a wave
  (`devlog/<handle>/YYYY-MM-DD-<slug>.md`, template in the README); workers
  do not (their notes stay in `orchestration/<job>/prs/`).
* **Recording decisions:** every user decision goes to its permanent home
  (DESIGN.md, CONFIG-SPEC, CONTRIBUTING, the workflow document, this file or
  the devlog) as set out in `opal-patches/ORCHESTRATION.md`, "Recording
  decisions". Open work is in the current `OPEN-ITEMS.md` (now
  `orchestration/opal-stage-1b-2/OPEN-ITEMS.md`). While stage 1b runs, the
  newest copy of that folder is on the branch `claude/opal-1b-orchestrator-2`;
  `main` has the state of the last records pull request.
* Permission: a session may push NEW files under `devlog/<handle>/` directly
  to `main`, and nothing else there. From a clean checkout of `origin/main`
  (e.g. a separate `git worktree`), add only the entry, commit,
  `git push origin HEAD:main`; on rejection
  `git fetch origin main && git rebase origin/main` and retry. Never edit or
  delete another author's entry; `devlog/INDEX.md` is generated, not edited.

## R environment in cloud containers

R is not preinstalled. Run

```bash
bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1
```

It downloads the prebuilt `/opt/renv46` from the sandbox release whose tag
matches `shared/setup/r-env-recipe.txt` (about a minute), verifies its
checksum, checks it (`shared/setup/check-r-env.sh`) and falls back to the full
build if anything fails. The full build, `shared/setup/install-r-opal.sh`,
installs R 4.6.2, opal (dev), r4ss and Quarto into `/opt/renv46`: R,
compilers, system libraries and Quarto from conda-forge, and every R package
built from source through `git clone` (`shared/setup/install-from-mirrors.R`;
CRAN and GitHub HTTP are blocked, and conda-forge's R packages are not built
for R 4.6). The packages are those of opal's `renv.lock` at their locked
versions (as in opal's CI) plus r4ss and what the sandbox scripts load. It
takes about 40 minutes, so run it in the background. When you change what the
build installs (R, `OPAL_REF`, packages), edit `r-env-recipe.txt` too: the
`r-env-release` workflow then publishes a new release (sessions cannot create
releases themselves).

In each new shell afterwards:

```bash
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
export QUARTO_SHARE_PATH=/opt/renv46/share/quarto QUARTO_DENO=/opt/renv46/bin/deno \
       QUARTO_ESBUILD=/opt/renv46/bin/esbuild QUARTO_DART_SASS=/opt/renv46/bin/sass \
       QUARTO_PANDOC=/opt/renv46/bin/pandoc QUARTO_TYPST=/opt/renv46/bin/typst
```

The case studies were built with R 4.6.2 and opal 0.2.0 (`02a0ad2`, model
contract v6; `renv.lock`, `tests.yaml` and the script's `OPAL_REF` use the
same SHA). Stored opal fits (`opal_read()`) must be contract v6: call
`check_opal_contract()` (`shared/ss3-to-opal/opal-contract.R`), which errors
with a refit message on v5 fits. Case-study caches record `opal_sha` in their
session record (from `RemoteSha`, else the `OPAL_SHA` environment variable).

The repository's `.Rprofile` activates renv, which tries to reach CRAN. Run R
with `--no-init-file` or from outside the repository root. Scripts find the
project root with `this.path::this.proj()`, so they still work from anywhere.

## GitHub access to opal

| Repository | Claude sessions |
| --- | --- |
| `N-DucharmeBarth-NOAA/opal` ("upstream") | read only: clone, fetch; `gh api` GET (issues, PRs, runs, artifacts) only in a session that has upstream as its source: `orchestration/opal-milestone-1/ci-reader.md` |
| `N-DucharmeBarth/opal` (the user's fork, "fork") | push (`add_repo` N-DucharmeBarth/opal, push) |
| `N-DucharmeBarth/opal-sandbox` (this repository) | push |

The Claude GitHub App cannot be connected to the `N-DucharmeBarth-NOAA`
organization, and the user cannot change that. Do not suggest reconnecting
GitHub or installing the app for it. The user's own GitHub account can push
to upstream; a session's cannot, whatever `list_repos` reports.

### opal's design document

`dev/DESIGN.md` in opal (goals, target architecture, invariants,
forward-compatibility checklist, roadmap; merged, so read it from opal's
`dev`; the copy in `opal-patches/design-doc/` is refreshed at each wave's
end, last on 2026-12-28 from `dev` 07db2d71). The stage 1a specification is opal's `dev/CONFIG-SPEC.md` (#251), the
stage 1b one `dev/ENGINE-SPEC.md` (#296). Plans are checked against §2, 6, 7,
workers read §5-7, reviewers report design questions against §2, 6, 7, 8
(`opal-patches/ORCHESTRATION.md`, "From issue to merge").

### Orchestrating several sessions

Before starting a multi-PR batch, read `opal-patches/ORCHESTRATION.md`: one
session per PR, few and final messages, NEWS entries in the PR drafts, small
models for the CI reader, one owner for each PR.

### Fork workflow (default)

Used from the fit roadmap (#181-#195) on; `opal-patches/fit-roadmap/README.md`
is the full description.

* Clone the fork, add upstream as a remote, and work from `upstream/dev`:
  `git clone https://github.com/N-DucharmeBarth/opal /home/user/opal`,
  `git -C /home/user/opal remote add upstream https://github.com/N-DucharmeBarth-NOAA/opal`.
* Push PR branches (`<issue>-<topic>`) and throwaway `tmp-*` branches to the
  fork only. Never push to the fork's `dev` or `main`; the fork's `dev`
  mirrors upstream and is only fast-forwarded
  (`git push origin upstream/dev:refs/heads/dev`).
* Never write to upstream: no PRs, comments, labels or dispatches. The user
  opens each PR from the fork
  (`gh pr create --repo N-DucharmeBarth-NOAA/opal --base dev --head N-DucharmeBarth:<branch> --body-file ...`),
  reviews and merges with a merge commit. PR text goes in this repository
  (`pr-draft.md`); give the user a command that needs no editing.
* Opening the PR runs upstream CI on it, including `benchmark.yaml`'s smoke
  timing A/B against the `dev` tip (fork PRs get a read-only token, which is
  all the workflows use). No manual benchmark dispatch is needed for a PR.
  A deliberate timing change needs the `performance-accepted` label, applied
  by the user, and a `Performance rationale:` line in the PR text.
* Rebase onto `upstream/dev` and `git push --force-with-lease` to the PR
  branch; the open PR updates itself. Before every push, `git fetch origin`
  and `git merge --ff-only origin/<branch>`: the user, or the fork's own
  `document.yaml` (Actions is on in the fork), may have pushed to it. A
  "Update documentation" commit from `document.yaml` means local roxygen
  output differs from CI's; report it.
* Long hosted runs (e.g. a generator) go on a `tmp-*` fork branch with a
  temporary push-triggered workflow (Actions must be enabled on the fork);
  the workflow never goes into a PR.

### Patch-series workflow (earlier; for reference)

Used for #172 and #174 (`opal-patches/174-multistart-count-gate/` is a full
example), before the fork existed: `git format-patch` series in
`opal-patches/<topic>/` with a README (base commit, what each patch does,
what was verified), applied by the user with `git am` in an opal Codespace.
Use it only if the user asks for it.

### Common to both

* User terminal set-up (once per terminal, e.g. in a Codespace on
  upstream): `unset GITHUB_TOKEN` so the CLI stops using the Codespace's
  automatic token, then `gh auth login` (GitHub.com, HTTPS, "Login with a
  web browser", enter the code shown). Remind the user of this when a push,
  `gh pr create` or `gh workflow run` is refused. The user's `gh` login is
  `N-DucharmeBarth-NOAA`, which has no write access to the fork
  (`N-DucharmeBarth`): `gh pr create` from the fork needs
  `--no-maintainer-edit`, and writes to the fork (deleting branches) need
  the `N-DucharmeBarth` account (see the fit roadmap's "User commands").
* Commands for the user need no editing: real branch names and fixed paths,
  never a `/path/to/...` placeholder, steps chained with `&&`. One command
  per block where they can run separately.
* `benchmark.yaml` can also be dispatched by hand on a branch:
  `-f timing_profile=smoke`, `-f base_ref=<sha>` for BASE-versus-HEAD,
  `-f update_baseline=true` for a baseline refresh. Each dispatched run also
  runs the hours-long `instructions` job, which only baseline refreshes need.
* `timing-ab` runs the harness (`tests/testthat/helper-*.R`, `dev/`) from the
  HEAD checkout for both libraries, so a deliberate regression in the harness
  must be confined to the child that loads `OPAL_BENCHMARK_HEAD_LIBRARY`
  (see `174-multistart-count-gate/validation/`). Push such hooks only to
  throwaway branches and delete them afterwards.
* Claude reads results with `gh api`: runs and jobs
  (`actions/runs/<id>/jobs`), job logs (`actions/jobs/<id>/logs`; gate
  messages and `OPAL_BENCHMARK_BASE_SHA` are there) and artifacts
  (`actions/artifacts/<id>/zip`). Artifact downloads redirect to Azure
  storage hosts that vary, and the session's network refuses some; if one
  is refused, ask the user to `gh run download` it and push the files here.
  A baseline refresh combines the memory and instruction artifacts with
  opal's `dev/combine-benchmark-baseline.R`.
* Claude cannot comment on opal issues or PRs: draft issue text as
  `orchestration/<job>/issue-draft-*.md` (whitelisted in `.gitignore`) and
  give it to the user to post.

## Layout

See README.md. Each stock has its own folder under `case-studies/`; code used
by more than one case study goes in `shared/` (`ss3-to-opal/` converter,
`extractors/{ss3,mfcl}/`, `setup/`). `simulations/` holds the opal simulation
studies and `tests/testthat/` the tests of the shared code, which
`.github/workflows/tests.yaml` runs on pull requests and pushes to `main`.

## SS3 -> opal (shared/ss3-to-opal, case-studies/io-yft)

* `shared/ss3-to-opal/`: the SS3-to-opal converter and fit helpers.
* `case-studies/io-yft/scripts/01`-`03`: fits that write the caches in
  `case-studies/io-yft/vignettes/data/`.
* `case-studies/io-yft/scripts/04-export-io-yft-for-opal.r`: exports fit C2 as
  package data (including SS3's `age_selex` parameters in `io_yft_reference`), a stored
  fit and data docs for the opal package, under `opal-export/` (laid out
  like the opal repository; see its README). The age-based fits, the
  vignette cache and the two vignettes there are made inside opal's
  `age-selex` branch by its `data-raw/` scripts and copied back;
  `opal-export/patches/` holds the same changes as `git am` patches.
  Files in `opal-export/` and `opal-patches/` are snapshots of opal and still
  name the pre-reorganisation paths (`code/rtmb/...`).
* Top-level `opal-patches/<topic>/`: `git am` patch series for opal not tied
  to a case study (e.g. `172-atomic-matmul/`), each with a README giving the
  base commit, what each patch does, how to apply it and what was verified.
  Export with `git format-patch` (`--binary` for binary files) and check that
  the series applies to a clean checkout of the base.
* `orchestration/<job>/`: plan (`README.md`), `STATUS.md`, issue drafts and
  per-PR notes, drafts and reviews of each orchestrated job (layout in
  `opal-patches/ORCHESTRATION.md`, "Files are the memory"); jobs before 2026-12-10 kept theirs
  under `opal-patches/<topic>/`.
* `opal-patches/fit-roadmap/`: the fork-workflow plan for opal #181-#195
  (`README.md`), its status board (`STATUS.md`) and per-PR notes and drafts
  (`prs/<branch>/notes.md`, `pr-draft.md`).
* `case-studies/io-yft/scripts/05-io-yft-ss3-to-opal-workflow.r`: end-to-end
  conversion, tests and fit C2 with the settings as an R list; companion to the step-by-step
  guide `vignettes/ss3-to-opal-workflow.qmd` (HTML + PDF), which shows its
  chunks via `knitr::read_chunk()` and reads the cache it writes.
* `.gitignore` ignores everything not explicitly whitelisted; add new file
  types there.

## SS3 -> opal (case-studies/epo-bet)

* Quarterly SS3 model (each SS3 "year" is a quarter, 17-204 = 1975 Q1 -
  2021 Q4; ages 0-40 quarters) with growth cessation (GrowthModel 8) and
  SD-linear growth variability (CV_Growth_Pattern 2), converted with
  `cfg$growth$model: cessation` (needs opal >= 0.1.2).
* `scripts/01-build-ss3-bridge.r`: re-runs 00-base and builds 01-no-regime
  (~1 h with Hessians; a step with `admodel.cov` is skipped unless
  `EPO_BET_RERUN=true`). 01 starts from 00's par file: from the control
  file's INIT values the recruitment deviations are 0 and the stock crashes.
* `scripts/02-convert-fit-epo-bet-opal.r`: conversion, O0 and the opal fits
  (cached; `EPO_BET_REFIT=true` refits), the catch-timing replays, and the
  cache for `vignettes/epo-bet-ss3-to-opal.qmd`. The longline and index
  generalised size compositions are opal's second composition bin scheme.

## MFCL -> opal (case-studies/swpo-alb)

* 2024 south Pacific albacore diagnostic model (two regions; MFCL 2.2.7.0 in
  `executables/mfcl/2.2.7.0/`). MFCL fits take 15-20 min (~0.5 s/evaluation).
* `scripts/01-build-mfcl-bridge.r`: M0 (evaluate 09.par), M1 (no movement),
  M2 (region 1 only; par transplanted from M1 with `build_region_par()` in
  `scripts/mfcl-edit-helpers.r`), M3 (growth fixed, no age-at-length).
  Fits cached; `SWPO_ALB_REFIT=true` refits.
* The `.frq` dimension line's field 9 is MFCL's month_1 (10 here): the model
  year runs October-September and calendar months >= 10 belong to the next
  model year. `mfcl_to_opal()` handles this.
* data.table: the incident tables have columns `y` and `s`; do not use those
  names as loop variables inside `[...]`.
* MFCL splits each year into periods at the fishing incidents and, only in
  multi-region models, at the movement weeks (`check_for_missing_node()`,
  `rnaux2.cpp`), and shares the year's M equally among the periods. Dropping
  regions therefore changes the within-year timing of M (the M1 -> M2
  transplant difference).

## SS3 -> opal (case-studies/npo-swo)

* 2023 ISC North Pacific swordfish base case: SS3 3.30.20, two sexes (growth
  and M only), four seasons with annual ages 0-15, spawning month 5,
  settlement month 7, selectivity blocks on F1 (1994-97) and F2 (2004-09),
  S6 a recruitment index (SS3 units 33).
* `scripts/01-build-ss3-bridge.r`: 00 (re-run from the supplied par, whose
  checksum line is fixed to 999) to 07 (single sex, blocks as fleets,
  spawning month 1, one season, combined compositions, settlement and index
  month 1), and the same chain with sex-averaged biology (01s-07s). ~2 h with
  Hessians; `NPO_SWO_RERUN=true` reruns, `NPO_SWO_NOHESS=true` skips Hessians.
  Each step starts from the previous par file where the layout allows: from
  the control file (rec devs at 0) SS3 finds a worse minimum of the base case.
  SS3's q mirror (link 2) breaks the gradient; S2 1994-97 has its own q.
* `scripts/02-convert-fit-npo-swo-opal.r`: converts B7 (`config/npo-swo-b7.yaml`;
  `NPO_SWO_VARIANT=sexavg` converts B7s, `npo-swo-b7s.yaml`), replays catch
  timing, fits O0-O2b and the phase D models (four seasons, quarterly catch
  from 03/03s, mid-year weight-at-age); fits cached (`NPO_SWO_REFIT=true`
  refits; `NPO_SWO_SS3_DIR` converts a copy elsewhere). opal's growth is
  fitted to SS3's mid-year lengths (biology stays start-of-year). S6 is an
  index in numbers with age-0 selectivity (age-based double normal in O2).
* Committed SS3 files: inputs, `*.ss_new`, `ss3.par` and `ss_summary.sso`
  per step; the full `Report.sso` only for 07 and 07s (`.gitignore` rules at
  the end of the file). `tests/testthat/test-npo-swo-ss3-bridge.r` reads
  `ss_summary.sso`, not `Report.sso`; `test-npo-swo-opal-cache.r` checks the
  vignette caches against the bridge and the stored fits.
* Quarto: a line starting `@label)` (e.g. a wrapped `(see\n@sec-x)`) is a
  pandoc example-list item and hijacks the cross-reference; keep `@sec-x`
  off the start of a line when followed by `)`.
