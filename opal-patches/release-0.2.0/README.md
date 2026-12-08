# opal 0.2.0: release `dev` into `main`

Plan for a short batch run with the token-efficient workflow in
`opal-patches/ORCHESTRATION.md`. Read `CLAUDE.md` (fork workflow, GitHub
access) and `opal-patches/fit-roadmap/after-roadmap-main-release.md` (the
analysis behind this plan) first.

## Starting point (2026-12-08)

* Upstream `dev` = `46c6456` (merge of PR #216); the fork's `dev` matches.
  `main` = `ad6ba77`, `DESCRIPTION` 0.1.1, tag `v0.1.1`. `main` is an ancestor
  of `dev` (no conflicts; `dev` is ~180 commits ahead).
* `dev`: `DESCRIPTION` 0.1.5 (never released); NEWS sections 0.1.2-0.1.5;
  scientific model contract `opal_model_contract_v6` (`main`: v5).
* The fit roadmap (#180-#195, #199, #200, #213) is merged into `dev` and
  closed. Its NEWS entries are under `# opal 0.1.5`, except #199's, which was
  kept out of `NEWS.md` (text below).

## Decisions (user, 2026-12-08)

* Version **0.2.0**. `NEWS.md` gets a new top heading `# opal 0.2.0` with a
  short summary; **all earlier sections stay as they are, as history**
  (0.1.5, 0.1.4, 0.1.3, 0.1.2, ...). Tag `v0.2.0` on `main`.
* #199's NEWS entry, to go under `# opal 0.2.0`:
  > The `opakapaka-fit-review` article shows that the Opakapaka quickstart
  > model has a second minimum (objective worse by 0.743 at the bundled
  > fit's) and uses `opal_multistart()` to find it (#199).
* No scientific contract bump: nothing in this release changes model numerics
  beyond what v6 already records.

## Work items

### W1. Release-prep PR into `dev` (one worker, smaller model)

Fork branch `release-0.2.0`, from `upstream/dev`.

* `DESCRIPTION`: `Version: 0.2.0`. Search the repository for other places
  that state the version (`0.1.5`, `0.1.1`): `inst/CITATION`, `codemeta.json`,
  `README*`, `_pkgdown.yml`, vignettes, badges; update those that state the
  package version, leave historical mentions alone, and list both in the notes.
* `NEWS.md`: new top section `# opal 0.2.0`, dated, containing
  1. a summary paragraph for users coming from 0.1.1 (the last release on
     `main`): **breaking:** scientific contract v5 → v6 since 0.1.3 (fits saved
     under v5 must be refitted or rebuilt; quote the 0.1.3 entry); then the
     main additions since 0.1.1 as a short bullet list with issue links
     (fitting API: `opal_fit(verbose =, start =, newton_steps =)`,
     `opal_jitter()`, `opal_multistart()`, phased estimation with
     `opal_obj(phases =)` / `opal_phases()`, `opal_compare()`,
     `opal_phase_records()`, `opal_par_index()`, optimisation diagnostics on
     the fit, the `chol()` → `eigen()` fallback; new articles: Phased
     estimation, the IO yellowfin multiple-minima section, the Opakapaka
     second minimum; R 4.6.2 environment) — take the facts from the existing
     NEWS sections, invent nothing;
  2. #199's entry (above);
  3. a line saying the detailed entries follow under 0.1.2-0.1.5.
* No other change. Verify once: `devtools::document()` (no diff expected
  beyond the version), the full `devtools::test()`, `R CMD check
  --no-manual --ignore-vignettes`, and `pkgdown::check_pkgdown()` if
  available. NEWS stays valid for pkgdown (headings `# opal x.y.z`).
* Sandbox (`claude/release-0.2.0`), under `opal-patches/release-0.2.0/`:
  * `notes.md` (base, head, version places found, verification);
  * `pr-draft-prep.md`: PR text for `release-0.2.0` → `dev` (opal's template,
    "numerical impact: none");
  * `pr-draft-main.md`: PR text for `dev` → `main`: the 0.2.0 summary, the
    contract v6 warning first, the issue list since 0.1.1, and what changes
    for `main` (release pkgdown site, scheduled workflows incl. the weekly
    development report, Copilot setup workflow);
  * `release-notes.md`: GitHub release notes for `v0.2.0`, contract warning
    first.

### W2. User steps (the orchestrator gives each as one paste-ready command)

1. Open the release-prep PR (`--no-maintainer-edit`), request a Copilot
   review, merge when green.
2. Before `dev` reaches `main`: decide on Discussions for the weekly report
   (see `after-roadmap-main-release.md`; create the "Weekly Development
   Reports" discussion by hand if Discussions are on).
3. Open the `dev` → `main` PR
   (`gh pr create --repo N-DucharmeBarth-NOAA/opal --base main --head dev --title "opal 0.2.0" --body-file ...`),
   wait for CI, merge with a merge commit.
4. Bring `dev` level with `main` (the merge commit exists only on `main`):
   a PR `main` → `dev` or the user's own fast-forward of `dev`, as CONTRIBUTING
   describes for environment changes; then the orchestrator syncs the fork's
   `dev`.
5. Tag and release:
   `gh release create v0.2.0 --repo N-DucharmeBarth-NOAA/opal --target main --title "opal 0.2.0" --notes-file ...`.
6. After: check the release pkgdown site and the first scheduled runs on `main`.

## Sessions

* **Orchestrator** (new, short-lived): follows this plan and
  `ORCHESTRATION.md`; memory is `opal-patches/release-0.2.0/STATUS.md`; writes
  to the user only when the user has something to do.
* **One worker** for W1, smaller model, one report when the branch is ready.
* **No CI-reader session** unless the user asks: the user pastes
  `gh pr checks <n> --repo N-DucharmeBarth-NOAA/opal` when needed.
