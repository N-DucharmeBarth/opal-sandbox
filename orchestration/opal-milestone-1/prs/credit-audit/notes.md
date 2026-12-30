# Credit PR: where each reference was checked (2026-12-24)

Fork branch `N-DucharmeBarth/opal` `credit-borrowed-work`, head 4d81d230, from `upstream/dev` 59bd47ab.

| Reference | Used in | Checked at |
|---|---|---|
| TMBhelper `check_estimability.R`, `extract_fixed.R`, `DESCRIPTION` (1.4.0, GPL-3, James Thorson) | `check_estimability()`, `extract_fixed()` | clone of kaskr/TMB_contrib_R at d275e52 |
| RTMB introduction vignette, `cmb` line (RTMB 3.0) | `cmb()` | clone of kaskr/RTMB at 6acaffe |
| SS3 `SS_selex.tpl`, `case 24`, CC0 | `sel_double_normal()` | clone of nmfs-ost/ss3-source-code at b2b0b03 (line 111); licence and code also read on GitHub |
| Methot and Wetzel 2013 | `sel_double_normal()` | taken from the reference already in `R/bias-adjustment.R`; DOI not re-fetched |
| Methot and Taylor 2011 | `get_bias_adj_vector()` | Crossref, DOI 10.1139/f2011-092 |
| Beverton and Holt 1957 | `get_recruitment()`, `get_initial_numbers()` | web search (FishBase reference record: series II, no. 19); Crossref for the 1993 reprint DOI |
| Mace and Doonan 1988 | same | Crossref reference lists of 10.1139/f2012-070 and 10.1139/cjfas-2012-0372; web search listing of NIWA's PDF. The PDF itself was refused by the network, so it was not read. Page count left out (citing papers give 21 and 51) |
| Thygesen et al. 2017 | `opal_osa()` | Crossref, DOI 10.1007/s10651-017-0372-4 |
| Trijoulet et al. 2023 | `opal_osa()` | Crossref, DOI 10.1016/j.fishres.2022.106487 |
| Vehtari et al. 2021 | `opal_check()` | Crossref, DOI 10.1214/20-BA1221 |
| SparseNUTS (author); Monnahan et al. 2026 | `opal_mcmc()` | clone of noaa-afsc/SparseNUTS at 2f3f162 (`DESCRIPTION`, `README.md`); web search of arXiv:2603.02437 |
| Opaka_simulation; L-infinity 67.5 and k 0.242 | `?opaka_data` | clone of noaa-pifsc/Opaka_simulation at 6ed2b59 (`codEM.ctl`, `Report/`) |
| Syslo et al. 2024, NMFS-PIFSC-157 | `?opaka_data` | web search of the NOAA repository record 56878 (authors, number, DOI). The report was not read |
| sbt port by Darcy Webber | README, DESIGN §4 | the user, as relayed in the brief; quantifish/sbt is not readable from a session |

## Checks

* Parsed code: all 70 files of `R/` identical to 59bd47ab.
* `man/` regenerated with roxygen2 8.1.1 (11 pages).
* `R CMD check --no-manual --ignore-vignettes --no-tests`: 2 NOTEs (`.renvignore`; `tail` with no visible global definition), neither from this change.
* Tests that read help texts (form-registry, setup-start-messages, spec-338-*): 1517, none failed, 41 skipped. Full suite, vignettes and `devtools::check()` not run.

## To report

* `get_recruitment()` said "with depensation"; there is none. Help corrected.
* `cmb()`: `@param f` ("a vector of midpoints") and `@return` were wrong too. Corrected.
* README: nothing in DESIGN or the code says what came from WHAM, SPoRC or CASAL2, so the new sentences name only SS3 and MULTIFAN-CL items. **For the user:** which design elements came from the other three.
* The opakapaka report's authors and the assessment are cited from the Opaka_simulation project's own text; **for the user** to confirm that is the wording wanted.
* Not in this PR: inventory rows 10 to 23, 25, 26 (`posfun()` and the rest).
* No formula was found to differ from its paper (the formulas were not audited beyond rows 1 to 8).
