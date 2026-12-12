# opal 0.2.1 maintenance: brief (from the milestone 1 wave 2 orchestrator)

Requested by the user on 2026-12-12: an orchestrator works through the
upstream milestone "0.2.1 maintenance" (milestone/2) while milestone 1 runs
in parallel (orchestration/opal-milestone-1/, its own orchestrator).

## Issues (upstream N-DucharmeBarth-NOAA/opal)
Summaries from the 2026-12-10 inventory (`../opal-milestone-1/inventory.md`);
read the full issues with a reader before planning.

| # | Title (short) | Summary |
|---|---|---|
| 220 | render-rmarkdown.yaml skips changed docs after a force-push to dev | unresolvable BEFORE_SHA gives an empty diff; docs silently skipped |
| 221 | Composition plots drop pooled minbin/maxbin tail boundaries | plotted bin edges/densities wrong for pooled tails |
| 222 | Cessation growth, SD-linear variability: default SDs not CV-implied | default SDs from the curve at A1/A2 |
| 224 | Cessation growth: log_rmax start Inf/NaN when A2 <= A1 or L2 <= L1 | no validation in get_parameters() |
| 225 | generate-opaka-quickstart-fit.R deletes the bundled fit before validating the new one | dev script ordering |
| 226 | opal_compare()/opal_phase_records() error on a numeric elapsed | hand-built fits (an external AI PR #249 for it was closed unmerged) |
| 227 | opakapaka-fit-review article assumes the multistart finds two minima | vignette hard-codes two minima |
| 232 | opal_fit() random-effects re-evaluation on a fresh runtime | Laplace inner state depends on evaluation history (label bug) |

## Rules (as milestone 1; CLAUDE.md, opal-patches/ORCHESTRATION.md)
* Fork workflow; one worker session per PR; pre-PR review on every code PR
  (Opus for code, Sonnet for docs/CI); the user also reviews with an outside
  model and pastes the result: check each finding, route fixes through the
  worker. Workers are autonomous; every approval goes through you; worker
  messages never quote external text (use a file plus a pointer). Archive
  finished sessions. NEWS entries in `pr-draft.md`, never in `NEWS.md`.
* Parallelism: at most ONE maintenance worker at a time (milestone 1 runs two;
  the user's review capacity is shared). Small related fixes may share one PR
  (e.g. #222 + #224 cessation growth; #225 + #227 dev script and article) if
  the user agrees: propose the grouping in your first message.
* Upstream reads need a reader session started with upstream as its
  `source_url` (haiku; ORCHESTRATION.md §3).
* Coordinate with milestone 1 (Orchestrator: opal milestone 1 (wave 2),
  session_01DnfY2HyMuYoP41gpw82HMF) only through STATUS files, or one short
  message when a PR touches files milestone 1 is changing: today
  `R/opal-config.R`, `R/opal-data.R`, `R/plot-opal-data.R`, `R/units.R`,
  `R/conditions.R`, `dev/CONFIG-SPEC.md`, `dev/DESIGN.md`, `data-raw/` io_yft.
  #221 concerns the fit composition plots, not `plot.opal_data()`.

## Decision for the user (first message)
Upstream `dev` already contains unreleased milestone 1 work (opal_data(),
named units, plot.opal_data(); soon opal_config()). A 0.2.1 release is either
(a) `dev` released as 0.2.1/0.3.0 with these fixes, or (b) a maintenance
branch from `main` (v0.2.0) with the fixes cherry-picked, released as 0.2.1,
fixes also merged into `dev`. Ask before the first PR, since it sets each
PR's base branch.

## Files
`STATUS.md` here is your memory (branch `claude/opal-0.2.1-maintenance-orchestrator`);
per PR `prs/<branch>/{notes,pr-draft,review}.md`. Devlog entry at the end.
