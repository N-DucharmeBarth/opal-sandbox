Docs-only merge of `dev` into `main` after the 0.2.0 release, so the
published site and the default branch carry the updated README, vignettes
and the design document.

## Included

* #229 (closes #228): README and vignettes updated for 0.2.0 (`README.Rmd`,
  `README.md`, `vignettes/assessment-tools.qmd`, `projections.qmd`,
  `quickstart.qmd`, `seasonal-cpue-impact.qmd`).
* #230: `dev/DESIGN.md` (goals, target architecture, invariants,
  forward-compatibility checklist, roadmap), linked from
  `.github/CONTRIBUTING.md` and `.github/copilot-instructions.md`;
  `.Rbuildignore` excludes it from the package build.

`main` is `02a0ad2` (v0.2.0); `dev` is `3d82735`. The diff is the 10 files
above (+864/-42). No `R/`, `DESCRIPTION`, `NAMESPACE`, test, data or workflow
changes.

## Numerical impact

None.

## Version and NEWS

Unchanged (0.2.0). Documentation only; no release or tag.
