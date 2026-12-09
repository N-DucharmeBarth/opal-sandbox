# #228 worker notes

Base: upstream/dev `02a0ad2` (v0.2.0). Head: `179a3d0` on fork branch `228-readme-vignettes-0.2.0` (one commit).

Files: README.Rmd, README.md (re-knit with `rmarkdown::render`), vignettes/{quickstart,projections,assessment-tools,seasonal-cpue-impact}.qmd. `_pkgdown.yml` unchanged (Phased estimation is already second in "Assessment workflow", IO yellowfin under Case studies). No NEWS.md edit.

Decisions (plan defaults): citation kept (SC22) plus version sentence and `citation("opal")`, no inst/CITATION; main R-CMD-check and pkgdown badges added; links to `/opal/articles/...`. Release docs row listed before the development row.

Verification: README re-knit; the four changed vignettes rendered with `quarto render --to html` (opal installed from the branch), all OK; `grep opal/dev/` leaves only the Development documentation row. NOT run: `pkgdown::check_pkgdown()` (R package `quarto` not installed in the container; _pkgdown.yml unchanged), `dev/check-site-links.py` (no built site), the new `main` badge URLs (img.shields.io blocked here).

Unchanged on purpose: assessment-tools already covers `prior_mapped_only`; added a sentence that profiles use a single phase.
