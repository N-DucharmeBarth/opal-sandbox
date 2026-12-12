# isc-sharkwg-wp-2027: writer notes

Working paper ISC/27/SHARKWG-01/XX, "Parallel development of an opal model
for the 2027 ISC North Pacific blue shark stock assessment" (Nicholas D.
Ducharme-Barth (PIFSC), Philipp Neubauer (Dragonfly Data Science,
Wellington, New Zealand), Darcy Webber (Quantifish, New Zealand), Felipe
Carvalho (PIFSC); order and affiliations confirmed by the user via the
orchestrator), placed in opal-documentation. Only the opal-documentation
PR is opened; this sandbox branch is the reviewer hand-off and is never
merged.

## Branches

| Repository | Branch | Head | Base |
|---|---|---|---|
| fork `N-DucharmeBarth/opal-documentation` | `isc-sharkwg-wp-2027` (PR branch) | `3a5ad5d` (two commits) | upstream `main` `415c163` |
| fork `N-DucharmeBarth/opal-documentation` | `tmp-isc-sharkwg-wp` (throwaway) | `69553b2` = PR head + render-only workflow + locally rendered PDF | - |
| sandbox | `claude/isc-sharkwg-wp-writer` | these notes and `pr-draft.md` | `claude/isc-sharkwg-wp-orchestrator` `7f940ad` |

The user deletes `tmp-isc-sharkwg-wp` afterwards (ref deletes are refused
from sessions).

## Files in the PR branch

* `assets/isc-sharkwg-wp-2027.qmd`: the paper. YAML as the example
  (pdf with the three template partials, docx with the reference doc and
  title/subtitle/author, html with embed-resources); the html format also
  carries title/subtitle/author so the site page has a title (the example's
  html had none). Unnumbered Abstract; Introduction, Methods, Results,
  Discussion; unnumbered Acknowledgements, References; Figures after
  `{{< pagebreak >}}`, every figure with `fig-alt`; forward slashes.
* `assets/isc-sharkwg-wp-2027/`: `before-body.tex` (new number, title,
  four authors with superscript affiliations 1 PIFSC, 2 Dragonfly, 3
  Quantifish, contact email, meeting footnote, blue
  shark photo path `isc-sharkwg-wp-2027/static/bsh.jpg`), `before-title.tex`,
  `doc-class.tex`, `custom-reference-doc.docx`, `fisheries-research.csl`
  (copied unchanged from the example), `references.bib` (new), `static/`
  (`bsh.jpg` from the example, three figures), `scripts/`
  (`04-isc-sharkwg-wp-figures.r` and the `wp-numbers.csv` it writes).
* `assets/isc-sharkwg-2027.qmd`: site page embedding the paper's HTML and
  PDF, as `assets/sc22.qmd` does for the SC22 WP.
* `_quarto.yml`: navbar menu "ISC docs" > "SHARKWG 2027 data prep".
* `index.qmd`: home listing card (display-order 5), consistent with the SC22
  WP card; `assets/customizations/components.css`: nth-child(5) background
  `assets/images/isc-sharkwg-bsh.jpg` (the example's blue shark photo), so
  the card does not inherit another slot's image (devlog opal-documentation-5).

## Figures

`assets/isc-sharkwg-wp-2027/scripts/04-isc-sharkwg-wp-figures.r` (in the
opal-documentation branch, by the user's decision; not in the sandbox) runs
from an opal-sandbox checkout (`OPAL_SANDBOX_DIR`) and reads only
`case-studies/npo-bsh/vignettes/data/npo-bsh-ss3-bridge-cache.rds` and
`npo-bsh-opal-cache.rds` (no refit, no opal or SS3 run; packages
data.table, ggplot2, patchwork, this.path, scales). It writes
`fig-bridge.png`, `fig-o0.png`, `fig-fits.png` and `wp-numbers.csv` (every
cache value the text quotes) to `../static` (or `WP_FIG_DIR`). Sandbox
commit 7f940ad (caches last changed in 114cdb5): opal cache 2026-12-09
(opal 0.2.0, 02a0ad2, R 4.6.2), bridge cache 2026-10-28 (SS3 3.30.22.1).
Re-run from its new location: PNGs byte-identical to the committed ones.

## Verification

* Local render (Quarto 1.11.9, pandoc 3.10, TeX Live 2023 from apt, lualatex)
  of `assets/isc-sharkwg-wp-2027.qmd` to pdf (15 pages; re-rendered after
  the author change, title page and all
  tables and figures inspected), docx and html: no errors, no unresolved
  citations or cross-references (pdftotext checked for `??`).
  `fisheries-research.csl` is a dependent style: pandoc fetches its parent
  `http://www.zotero.org/styles/elsevier-harvard` at render time. The
  session's network refuses that host, so the local render used a scratch
  copy with the parent style (`elsevier-harvard.csl` from the PyPI package
  citeproc-py-styles 0.2.0) in its place; the committed file is the
  example's. The deploy runner has network access (see the tmp render).
* Locally rendered PDF: `render-check/isc-sharkwg-wp-2027-local.pdf` on
  `tmp-isc-sharkwg-wp`.
* Temporary render workflow on `tmp-isc-sharkwg-wp`
  (`.github/workflows/tmp-render-isc-sharkwg-wp.yml`: `deploy-connect.yml`
  with the trigger changed to the tmp branch, the deploy step replaced by an
  artifact upload of the paper, its page and the home page): run
  48900593377 on `c4e02f5` (two authors): success; run 48901018599 on
  `69553b2` (= PR head `3a5ad5d` + workflow): success (job 150391768434,
  artifact 16584764020 downloaded and checked: PDF 15 pages with the four
  authors, references formatted by the dependent CSL fetched from zotero.org,
  DOCX and HTML present; `index.html` has the "ISC docs" menu and the card
  linking `assets/isc-sharkwg-wp-2027.html`).
  One render warning: "Could not fetch resource isc-sharkwg-wp-2027.html"
  while rendering `assets/isc-sharkwg-2027.qmd`. The site renders files in
  alphabetical order, so the page is rendered before the paper and
  `embed-resources` cannot inline the iframe target. The rendered page keeps
  the relative iframe `src="isc-sharkwg-wp-2027.html"` and the PDF
  `<object>`, so the embeds work on the deployed site; the SC22 page avoids
  the warning only because `opal-sc22-wp` sorts before `sc22`. Renaming the
  page (e.g. `assets/sharkwg-2027.qmd`) would remove the warning; not done.

## Decisions

* Placement: qmd in `assets/` beside the SC22 WP; its support files in
  their own subfolder (the SC22 WP uses `assets/before-body.tex`). Own page
  and menu entry; listed on the home page like the SC22 WP.
* The case study bridges the 2022 assessment (S6_base), not 2023.
* Support section: SC22 outcomes para 16, SSSC01 outcomes paras 23-24 and
  FAC20 summary report para 40 (first sentence), quoted verbatim, each with
  its own bib entry; no other wording. Paragraph numbers of the two .docx
  documents come from Word's automatic list numbering as converted by
  pandoc (continuous 1..n in both); FAC20's number is printed in the PDF.
  A reviewer should confirm 16, 23 and 24 in Word.
* Funders acknowledged exactly as in the user's answer (in Support and
  Acknowledgements).
* No detail of the 2027 SS3 model; the paper says opal's development will
  adapt to its requirements as identified.
* 2027 work plan tasks, stages and schedule cited to opal's DESIGN.md, not
  as an adopted WCPFC document.
* Named units (#258) described as in review: not on upstream `dev`
  (`ba1ff33`) at writing. Update the sentence if it merges first.
* "For the working group" lists three requests to the WG (presentation at
  the assessment meeting, access to 2027 SS3 inputs and decisions, priority
  of features); these are proposals, not claims.

## Claim-to-source table

Sources: DESIGN = opal `dev/DESIGN.md` at upstream `dev` `ba1ff33`
(revised 2026-12-10); README = opal `README.md` at `ba1ff33`; VIG =
`case-studies/npo-bsh/vignettes/npo-bsh-ss3-to-opal.qmd` and its rendered
HTML; CS-README = `case-studies/npo-bsh/README.md`; NUM =
`assets/isc-sharkwg-wp-2027/scripts/wp-numbers.csv` from the caches; M1 = `orchestration/opal-milestone-1/STATUS.md`
on `claude/opal-milestone-1-orchestrator`; GIT = upstream opal git history.

| Claim | Source |
|---|---|
| opal open-source R package for age-structured integrated assessment, under WCPFC Project 123 | DESIGN §2 Purpose; README Overview |
| Built on RTMB: AD, gradient-based optimisation, Laplace approximation; full model in R, no C++ | README Overview |
| Builds on sbt (CCSBT SBT); design elements from SS3, MULTIFAN-CL, WHAM, SPoRC, CASAL2 | README Overview |
| Candidate next-generation platform for WCPFC tuna, billfish and shark assessments | DESIGN §2 Purpose |
| Design aims: replicate SS3/MFCL structure with own mechanisms; add RE/state-space, Bayesian inference, consistent time/population structure | DESIGN §2 Purpose |
| Introduced at SC22 | SC22 WP WCPFC-SC22-2026/SA-WP-02 (opal-documentation `assets/opal-sc22-wp.qmd`); SC22 summary report para 144 |
| Outputs for software evaluation, not management advice | DESIGN §2 Status of outputs |
| 2022 NPO BSH assessed with SS3 3.30.19; ensemble of three models; S6_base weight 50% | CS-README; VIG §2.3 (report §5.2) |
| Quotes: SC22 para 16; SSSC01 paras 23, 24; FAC20 para 40 first sentence | `sources/SC22-outcomes-rev01.docx`, `sources/WCPFC-SSSC01-2026-01-outcomes.docx`, `sources/WCPFC23-2026-FAC20.pdf` |
| Funders US, Chinese Taipei, ISSF | user's answer in the brief |
| 0.2.0 released 8 December 2026 | GIT tag v0.2.0 (02a0ad2, 2026-12-08); NEWS 0.2.0 |
| 0.2.0: one population vector, year-by-season layout, catch at start of season via harvest rates, biology at one time, length-based selectivity (logistic, double normal, double Richards), growth vB/Richards/cessation, likelihoods index/length/weight comps | DESIGN §4 |
| Saved/read, MCMC, projections | DESIGN §4 (opal_save/read, opal_mcmc, opal_project) |
| Deterministic MSY reference points | `R/opal-reference-points.R` at v0.2.0 |
| Structural limits: fixed time step, single F approach, no sex/spatial partitions | DESIGN §4 |
| Milestone 1 "Configuration contract and stage 1a", due 2027-02-26 | M1 tracker header; devlog 2026-12-10 milestone-1 |
| Milestone contents (opal_data, opal_config, tables, setup validation, legacy preset) | DESIGN §2 2027 work plan; §8.1 stage 1a |
| Merged: contract decisions (#250) and spec (#251), opal_data() (#254), plot.opal_data() (#257); named units in review (#258) | GIT `dev` merges 02a0ad2..ba1ff33; M1 tracker |
| Remaining milestone items planned | M1 tracker (W2-W11 "draft") |
| Stage table contents | DESIGN §8.1 |
| Task 4 wording; Tasks 1-3 frozen before last week of April 2027; regional partition may finish after April | DESIGN §2 2027 work plan; §8.3 |
| Bridge steps S6, B1, B2a-B2e | CS-README; VIG §3 |
| Each step re-estimated with SS3 3.30.22.1 from previous estimates | VIG §3 |
| Conversion: 50 annual steps 1971-2020, one season, ages 0-24, 21 fishing fleets, S5/S6 indices (1976-1993, 1994-2020), start-of-year biology, SS3 values | VIG §4, §2.1 |
| O0, O1, O1-noLF, O1-mid, O2 definitions; O1 fixed parameters; O1-mid local edit, diagnostic | VIG §4.3, §5, §5.1; script 03 header |
| S6 re-runs to the same likelihood; depletion 0.564 | CS-README; NUM (0.563918) |
| All bridge steps converged with positive-definite Hessian | VIG Table 3 caption (`stopifnot(all(B$hessian_ok))`) |
| B1 depletion 0.255 | NUM (0.255229) |
| B1 applies male selectivity to females; females less selected in S6 (one plausible reason) | VIG §3; report §6.1.1 via VIG |
| B2a-B2d: each step changes NLL by at most 1.2 units (B2c: +1.2256), depletion by at most 0.022 (B2c: 0.2552 -> 0.2772) | NUM |
| B2e: NLL change 1.6 (10.7676 -> 9.1566); SSB0 277,490 -> 349,989; depletion 0.536 | NUM |
| Spawning output in thousands of pups | VIG §2.4 (fecundity option 2, a = 45) |
| Profiles: scale weakly determined in S6, almost undetermined towards larger stocks in B2e; index and length components balance | VIG §3.1 |
| 38 structural checks pass; conversion exact for catch, indices, comps, biology, unfished equilibrium, selectivity-at-length | NUM (38/38); VIG overview, §4.1 |
| O0: 1971 within 1.3%; up to 17% above SS3, around 1990-1995 (max in 1993) | NUM (0.0129, 0.1731, 1993); VIG §4.3 |
| Causes: start-of-year harvest rate vs continuous hybrid F; mid-year vs start-of-year weights | VIG §4.3 |
| O1 B0 to upper bound, effectively unexploited | NUM (B0 3.58e9, depletion 1.03); VIG §5 |
| O1-noLF depletion 0.534 vs SS3 B2e 0.536; O1-mid 0.549 | NUM (0.53379, 0.53554, 0.54941) |
| SS3 predicts comps from catch over the year with mid-year lengths; opal from start-of-year numbers and lengths; settlement month 7; start-of-year lengths well below mid-year at young ages | VIG §5.1, §6.2 |
| O2 not converged; original + 8 jittered starts, 6 distinct objectives (rounded), none verified | NUM (9 starts, 6); VIG §5 |
| Gap table rows (requirement, bridge handling, plan) | DESIGN §3 blue shark row, §8.1, §8.2, §8.3, §7 (generalised size comps); VIG §6 |
| F-ballpark not in DESIGN plan; opal fits catch exactly; penalty carried scale information | DESIGN (no match for "ballpark"); VIG §6.1 |
| Schedule bullets; main schedule risk; areas and movement after April | DESIGN §8.3 sequencing table and text |
| What would be shown (Task 4), update after ISC plenary, report to SC23 | DESIGN §2 Task 4; §8.3 committed schedule |
| 2022 model files are the ISC SHARKWG's | CS-README Credit |

## Open questions

* Paragraph numbers 16 (SC22) and 23-24 (SSSC01) to confirm in Word.
* Whether the opal-sandbox repository (public) should be cited by URL in an
  ISC paper (default: cited, as the case study's source).
* Whether the WG requests in "For the working group" are wanted.
