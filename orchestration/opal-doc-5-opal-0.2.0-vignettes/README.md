# opal-documentation #5: vignettes on opal 0.2.0 and an IO YFT case study (plan)

Issue: N-DucharmeBarth-NOAA/opal-documentation #5 "Update vignettes with opal
version 0.2.0", body "Update vignettes with opal version 0.2.0 & include IO
YFT case study vignette." No labels, no comments. Snapshot:
`issue-draft-doc-5.md`.
Orchestrator: session_01DnfY2FX45B5usdpLYaHVot, sandbox branch
`claude/opal-doc-5-orchestrator`; memory in `STATUS.md`.

## The repository (upstream `main` = `3f9bca5`)

* Quarto website (`_quarto.yml`, output `_output/`, `embed-resources: true`),
  served at https://connect.fisheries.noaa.gov/opal/. Pages in `assets/`:
  `opakapaka.qmd` (the only vignette, 798 lines, live R code with cached fit
  bundles in `assets/cached/opakapaka/`), the SC22 working paper
  (`opal-sc22-wp.qmd`, 3359 lines) and presentation (`opal-sc22-pres.qmd`),
  `about`, `development`, `sc22`; `index.qmd` has a listing with cards.
* One R environment for the whole site: `renv.lock` (R 4.5.2, 234 packages)
  pins **opal 0.0.3** (`dev` @ `5f4e10f`). The WP says "pinned to commit
  5f4e10fe via renv.lock".
* CI: `.github/workflows/deploy-connect.yml`, on push to `main` only: R 4.5.2,
  `setup-renv`, Quarto 1.8.27 + TinyTeX, `quarto render`, deploy to Posit
  Connect with repository secrets. No PR checks: **a merge into `main` is a
  live deploy**, and nothing renders the site before that.
* No `dev` branch, no freeze, no CONTRIBUTING / PR template.
* Other open work: PR #4 (BET assets, adds `opal-sc22-wp-bet-agg6.qmd`) and
  branch `ndd` (BET retrospective; edits `opal-sc22-wp.qmd`). Neither touches
  `renv.lock`, `opakapaka.qmd`, `_quarto.yml` or `index.qmd`, but both render
  with whatever opal `renv.lock` pins once they merge.

opal 0.2.0 (`v0.2.0` = `02a0ad2`) already ships the IO YFT data
(`io_yft_*`), fits and a vignette cache in `inst/extdata`
(`io_yft_vignette_cache.rds`, `io_yft_age_sf_fit.rds`, ...), and the package
vignettes `io-yft-ss3-comparison.qmd` and `opakapaka-fit-review.qmd`. Its
imports are all in the site's `renv.lock`, but 0.2.0 needs **RTMB >= 2.0**
(#172) and the site locks RTMB 1.9 (TMB 1.9.21, RTMBdist 1.0.4, Matrix 1.7-1;
opal's own lock: RTMB 2.0, TMB 1.9.25, RTMBdist 1.2.1, Matrix 1.7-6, R 4.6.2). Model contract is v6
(saved fits from opal < 0.1.3 must be refitted or rebuilt).

## Delivery route

Fork workflow, as for opal (`CLAUDE.md`): the user's fork
`N-DucharmeBarth/opal-documentation` (created 2026-12-09, attached with push).
Workers push PR branches and `tmp-*` branches to the fork only, never the
fork's `main` (it mirrors upstream; fast-forward only). The user opens each PR
from the fork into upstream `main` with `--no-maintainer-edit` and merges it
(merge commit). Notes and drafts go to sandbox branches
(`orchestration/opal-doc-5-opal-0.2.0-vignettes/prs/<branch>/`).

## PRs

| # | Branch (fork) | Into | Worker | Depends on | Content |
| --- | --- | --- | --- | --- | --- |
| D1 | `5-opal-0.2.0` | `main` | Opus | - | `renv.lock` opal -> 0.2.0; `opakapaka.qmd` to the 0.2.0 API with new caches; SC22 pages kept as submitted |
| D2 | `5-io-yft-vignette` | `main` | Sonnet | D1 merged | new `assets/io-yft.qmd`; navbar and index card; About page and homepage text for 0.2.0 (user, 2026-12-10) |

Merge order D1 then D2 (D2 needs 0.2.0 in `renv.lock`). D2 can be written
while D1 is in review by branching from D1's head and rebasing onto `main`
after D1 merges; default is to start D2 once D1's reviewed head is final, so
at most two workers are active.

### D1: opal 0.2.0 (Opus)

* `renv.lock`: opal record to `Version 0.2.0`, `RemoteRef v0.2.0`,
  `RemoteSha 02a0ad2ffcbdee4dafcd811474ed40319cb2b430`, and RTMB, TMB,
  RTMBdist and Matrix to opal's locked versions (plus anything those pull
  in); nothing else in the lock changes. R stays 4.5.2 (open question 5).
* `assets/opakapaka.qmd`: bring the code to the 0.2.0 API (contract v6,
  `opal_fit()`/diagnostics/`opal_read()`/`opal_save()` where they replace
  hand-rolled code, current argument names), refit and write **new** cache
  bundles; add a short "opal version" note (rendered with 0.2.0) and a link to
  the package's `opakapaka-fit-review` article for the fit review. Keep the
  page's scope (FE and RE fits, cross-platform comparison). Run the page's
  full build-and-fit code once with opal 0.2.0 (cache miss) when making the
  new caches, so the code shown on the page is known to work, and state on
  the page which opal and R versions made the cached results.
* **SC22 WP and presentation stay as submitted** (default; see open
  questions): they share `assets/cached/opakapaka/opal_lf-re_fit.rds` with the
  vignette and the WP reads `opaka_mcmc_fit.rds` from the *installed* opal.
  So: the vignette writes its caches to a new folder
  (`assets/cached/opakapaka-0.2.0/`), the existing caches are left untouched,
  and the WP gets only the minimal edits needed to render the same numbers
  under 0.2.0 (e.g. read the MCMC fit from the repository's own
  `assets/cached/opakapaka/opaka_mcmc_fit.rds`, update the "pinned" comment
  to say which opal produced the cached results). No text or figure changes.
* Verification (below) includes a before/after comparison of the WP's
  rendered numbers.

### D2: IO YFT case study vignette and site text for 0.2.0 (Sonnet)

* New `assets/io-yft.qmd`, adapted from opal 0.2.0's
  `vignettes/io-yft-ss3-comparison.qmd` (simulated-data IO yellowfin: opal
  versus the SS3 estimation model and the operating-model truth). It reads
  the package data and `inst/extdata` caches from the installed opal, so the
  site repository gets no new large caches and render stays fast. Site
  styling as `opakapaka.qmd` (front matter, callouts, `echo` defaults, code
  folding), a short introduction for site readers, the "illustrative, not
  management advice" sentence, a link to the package article.
* `_quarto.yml` Vignettes menu entry ("Indian Ocean yellowfin case study"),
  and a card in `index.qmd`'s listing (`assets/io-yft.html`), matching the
  opakapaka entries.
* No fitting in the render (all `eval: false` for refits, as in the package
  vignette).
* Site text for 0.2.0 (scope widened by the user, 2026-12-10):
  `assets/about.qmd` "What opal does" refreshed against opal 0.2.0's NEWS
  release summary and NAMESPACE (projections exist: `opal_project()` and the
  "Project a saved assessment" article, so drop "in active development" for
  them; add phased estimation, `opal_jitter()`/`opal_multistart()`,
  `opal_profile()`, `opal_compare()` and the stored fit diagnostics; keep the
  MCMC wording true to the code); "Learn more" lists the two case-study
  pages. `index.qmd`: one line "Case studies use opal 0.2.0" (near the
  development-status callout). Development and SC22 pages unchanged.
* D2 closes #5 ("Closes #5" in the PR draft: the PR goes into the default
  branch).

## Verification

Local (each worker, once before the first push):

* Install R in the background (`shared/setup/install-r-opal.sh`; R 4.6.2 and
  opal from source). CRAN is blocked here, so the site's full `renv`
  library cannot be restored; run the changed pages' R code with the sandbox
  library plus whatever of `tidyverse`/`bayesplot`/`patchwork` the mirrors
  install, and `quarto render assets/<page>.qmd --no-execute`-style checks for
  YAML, cross-references and links. Fits and caches (D1) are made locally with
  opal 0.2.0.
* `quarto inspect` on the project; grep for `0.0.3`/`5f4e10f` leftovers.

Authoritative render (both PRs): a temporary workflow on a fork `tmp-*`
branch (never in a PR) that copies `deploy-connect.yml`'s set-up (R 4.5.2,
`setup-renv`, Quarto 1.8.27, TinyTeX) and runs `quarto render` **without the
deploy step**, uploading `_output/` as an artifact. Needs Actions enabled on
the fork (user, once). Workers read logs with `gh api` on the fork; for D1 the
same workflow also renders the fork's unmodified `main` so the WP's numbers
(the tables and in-text values) can be diffed before/after. Branches deleted
afterwards.

## Pre-PR review

ORCHESTRATION.md §6: a fresh reviewer per PR, report only, writes
`prs/<branch>/review.md` to sandbox branch `claude/opal-doc-5-review`.
Sonnet for D2; Opus for D1 (code migration, caches, the WP invariance).
Fixes by a short fixer (or the original worker if alive). Then the open-PR
command; the user requests a Copilot review when opening.

## What the user must do

1. Once: enable Actions on the fork (needed for the tmp render workflow):
   GitHub, `N-DucharmeBarth/opal-documentation`, tab "Actions", "I understand
   my workflows, go ahead and enable them". The fork's own
   `deploy-connect.yml` runs only on pushes to the fork's `main`, which we
   never push, and would fail without the Connect secrets anyway.
2. Per PR, from any terminal with `gh` logged in as `N-DucharmeBarth-NOAA`
   (in a Codespace: `unset GITHUB_TOKEN`, then `gh auth login`); the
   orchestrator sends the finished command, of this form:

   ```bash
   gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-doc-5-opal-0.2.0-vignettes/prs/5-opal-0.2.0/pr-draft.md?ref=claude/opal-doc-5-orchestrator" > /tmp/pr-doc-5-d1.md && gh pr create --repo N-DucharmeBarth-NOAA/opal-documentation --base main --head N-DucharmeBarth:5-opal-0.2.0 --title "Render the site with opal 0.2.0; update the 'opakapaka vignette (#5)" --body-file /tmp/pr-doc-5-d1.md --no-maintainer-edit
   ```

3. Merge (merge commit). A merge deploys to Connect; check the site after
   each. Close #5 after D2 (closing keywords do fire here: PRs go into the
   default branch).

## Risks

* **No PR CI**: a broken render surfaces only on the deploy after merge. The
  tmp render workflow covers this; a failed deploy leaves the old site live.
* `renv` restore of opal from the `v0.2.0` tag in CI (GitHub source; the
  lock's `RemoteRef`/`RemoteSha` must match, or `setup-renv` fails).
* The WP changing silently under 0.2.0 (installed `opaka_mcmc_fit.rds`
  differs, or code paths outside the cache hit). Covered by the before/after
  diff.
* PR #4 and `ndd` will render under 0.2.0 once D1 merges; their authors
  (the user) re-check them. Not in scope.
* Local verification is partial (no CRAN); the tmp render is the real check.

## Open questions (proposed defaults; all approved by the user 2026-12-10, R stays 4.5.2)

1. **SC22 WP and presentation**: keep them as submitted (separate caches,
   minimal compatibility edits, numbers unchanged)? *Default: yes.* The
   alternative is to update them to 0.2.0 too, which changes a submitted
   WCPFC document.
2. **IO YFT source**: adapt opal 0.2.0's `io-yft-ss3-comparison` vignette
   (uses the package's shipped data and caches)? *Default: yes.* The
   alternative is the sandbox's SS3-to-opal conversion vignettes
   (`case-studies/io-yft/vignettes/`), which need the sandbox's caches and
   converter in the site repository.
3. **Two PRs** (D1 runtime + opakapaka, D2 IO YFT)? *Default: yes*; one PR
   is possible but bigger to review and couples the IO YFT page to the
   migration.
4. **Actions on the fork** for the tmp render workflow? *Default: yes*
   (otherwise the first real render is the live deploy).
5. **R version in CI**: stay on 4.5.2? *Default: yes* (no change to
   `deploy-connect.yml`).

## Worker prompt (D1; D2 analogous, Sonnet, branch `5-io-yft-vignette`, base the post-D1 `main`)

> You are the worker for opal-documentation issue #5, PR D1 (fork branch
> `5-opal-0.2.0`). Read `CLAUDE.md`, `opal-patches/ORCHESTRATION.md`,
> `orchestration/opal-doc-5-opal-0.2.0-vignettes/README.md` (this plan, with the
> user's decisions in `STATUS.md`) and `issue-draft-doc-5.md`. Install R in
> the background first (`CLAUDE.md`). Attach the fork (`add_repo`
> N-DucharmeBarth/opal-documentation, push), clone it to
> `/home/user/opal-documentation`, add upstream
> (https://github.com/N-DucharmeBarth-NOAA/opal-documentation), work from
> `upstream/main`. Clone opal at `v0.2.0` for reference. Do D1 as the plan
> describes. Verify as in "Verification", including the tmp render workflow
> on a `tmp-5-render` fork branch (delete it afterwards). Push only
> `5-opal-0.2.0` (and the tmp branch) to the fork, and
> `prs/5-opal-0.2.0/notes.md` (base, head, files, verification, decisions)
> and `pr-draft.md` (title, body; "Closes #5" only in D2) to sandbox branch
> `claude/opal-doc-5-worker-d1`. Send the orchestrator
> (session_01DnfY2FX45B5usdpLYaHVot) exactly one message when the branch is
> ready or you are blocked: branch, head SHA, base, files, verification,
> open questions; at most one earlier message with design questions and the
> defaults you are proceeding with. Then stop. Work autonomously; anything
> needing approval goes through the orchestrator (one message: what, why,
> exact command), never a prompt left waiting in your session.
