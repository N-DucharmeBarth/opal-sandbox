# #228 worker notes

Base: upstream/dev `02a0ad2` (v0.2.0). Head: `179a3d0` on fork branch `228-readme-vignettes-0.2.0` (one commit).

Files: README.Rmd, README.md (re-knit with `rmarkdown::render`), vignettes/{quickstart,projections,assessment-tools,seasonal-cpue-impact}.qmd. `_pkgdown.yml` unchanged (Phased estimation is already second in "Assessment workflow", IO yellowfin under Case studies). No NEWS.md edit.

Decisions (plan defaults): citation kept (SC22) plus version sentence and `citation("opal")`, no inst/CITATION; main R-CMD-check and pkgdown badges added; links to `/opal/articles/...`. Release docs row listed before the development row.

Verification: README re-knit; the four changed vignettes rendered with `quarto render --to html` (opal installed from the branch), all OK; `grep opal/dev/` leaves only the Development documentation row. NOT run: `pkgdown::check_pkgdown()` (R package `quarto` not installed in the container; _pkgdown.yml unchanged), `dev/check-site-links.py` (no built site), the new `main` badge URLs (img.shields.io blocked here).

Unchanged on purpose: assessment-tools already covers `prior_mapped_only`; added a sentence that profiles use a single phase.

## Review fixes

New head `cf3457d` (one commit on top of `179a3d0`, pushed to the fork branch `228-readme-vignettes-0.2.0`, fast-forward). All five review.md findings applied, text only:

* `vignettes/seasonal-cpue-impact.qmd`: packaged fits "record the current scientific contract (v6)"; heading "Rebuilding fits from contract v5 or earlier"; "fit a new object under the current contract (v6)"; `assessment-rebuilt.rds`; "existing object's checks". Historical v4-vs-v5 tables untouched.
* `vignettes/assessment-tools.qmd`: `par_sel[2]` / `par_sel[1, 2]` given as examples; which element(s) a name refers to depends on the map, `opal_par_index()` returns them.
* `README.Rmd`/`README.md`: Newton polishing "optionally (default `newton_steps = 0`)"; status note "Fits saved with 0.1.1 or 0.1.2 (or any dev build before 0.1.3; contract v5)"; dev badge labels "R-CMD-check dev"/"pkgdown dev".

Verification: README.md re-knit with `rmarkdown::render`; `seasonal-cpue-impact.qmd` and `assessment-tools.qmd` rendered with quarto (OK); `grep opal/dev/` leaves only the Development documentation row (README.Rmd:44, README.md:57). Not run: `check_pkgdown()`, site link check, badge URLs.
