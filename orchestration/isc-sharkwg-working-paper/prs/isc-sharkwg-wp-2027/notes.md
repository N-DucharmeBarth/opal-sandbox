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
| fork `N-DucharmeBarth/opal-documentation` | `isc-sharkwg-wp-2027` (PR branch) | `9c7b900` (five commits: paper, authors, review fixes, working-group feedback, management-advice framing) | upstream `main` `415c163` |
| fork `N-DucharmeBarth/opal-documentation` | `tmp-isc-sharkwg-wp` (throwaway) | `3d0ddf1` = PR head + render-only workflow + locally rendered PDF | - |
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
* `assets/sharkwg-2027.qmd` (renamed from `isc-sharkwg-2027.qmd` in the review fixes, so it renders after the paper): site page embedding the paper's HTML and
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
* Named units (#258): merged to `dev` as `323ad5f` (review B1); the paper
  now lists them as merged. Re-check `dev` before submission.
* "For the working group" lists three requests to the WG (presentation at
  the assessment meeting, access to 2027 SS3 inputs and decisions, priority
  of features); these are proposals, not claims.

## Claim-to-source table

Sources: DESIGN = opal `dev/DESIGN.md` at upstream `dev` `1295532`
(revised 2026-12-11; all DESIGN-based statements, section and stage numbers
re-checked against it: the 12-10 -> 12-11 diff adds the §8.1 progress line,
§9 unit and validation rows and §11 questions, and changes nothing the
paper cites); README = opal `README.md` at `ba1ff33`; VIG =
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
| Merged: contract decisions (#250) and spec (#251), opal_data() (#254), plot.opal_data() (#257), named units (#258) | GIT `dev` merges 02a0ad2..1295532; DESIGN §8.1 progress line; M1 tracker |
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

## Pre-PR review fixes (review.md on `claude/isc-sharkwg-wp-review` @ 475b30e)

Applied in `79f26bd`. User decisions applied in `18372f4`: "For the working
group" replaced by "Feedback from the working group" (the authors welcome
views on (1) the model features opal should have and (2) the criteria for
evaluating or validating an opal model, i.e. what it would need to
demonstrate to be considered a candidate for management advice in 2027; no
requests); "What would be shown at the assessment meeting" became "The
comparison in the 2027 work plan" (Task 4 described without "at the
assessment meeting", also in the Methods roadmap paragraph); abstract and
introduction say the authors invite the WG's views; the "for software
evaluation, not management advice" sentence is now "Under the 2027 work
plan, ..." so it does not contradict the invitation. opal-sandbox citation
kept (public).

| Finding | Fix |
|---|---|
| B1 named units merged | Milestone paragraph: "as have `opal_data()`, its plotting method `plot.opal_data()` and named units for the input data"; cites DESIGN (progress line) |
| S1 proposed sequencing | Plan section now states the work plan's commitment (time step, F formulations, sex partition frozen before the last week of April) and introduces the bullets as the design document's proposed sequence (only the December contract agreement settled); gap-table caption "proposes"; abstract "The development plan proposed in opal's design document adds these, with continuous catch as a prototype, before a frozen release" |
| S2 stage 7 L | "The spawning-to-settlement link (L), the deviation map and `get_survivorship()`"; relevance "Spawning and settlement in different months (settlement in month 7)" |
| S3 B1 largest change | "changes the terminal depletion most"; gap table "the largest change in depletion in the bridge" |
| S4 DESIGN revision | Bib entry "revised 2026-12-11, commit 1295532", URL pinned to 1295532; statements re-checked (above) |
| S5 base model | "a single-sex version of S6_base, the most heavily weighted 2022 model"; fig-bridge caption "from S6 (S6_base of the 2022 assessment)" |
| N1 stage 4 | Stage 4 row added to the stage table (contract v7, converters writing the new data and configuration tables; relevance: converter for the SS3 inputs) |
| N2 fig-alt, panel labels | O1 "between about 0.85 and 1.1 from the 1980s onward"; fig-fits panel now "SSB / SSB0" as in fig-bridge (PNG regenerated) |
| N3 quote numbering | SSSC01 paragraphs 23 and 24 quoted as two block quotes, each introduced with its number, no numbers inside the quotes |
| N4 ISC 2022 entry | Aligned with the case study's entry (ISC Shark Working Group, institution, type, URL, "blue sharks ... North Pacific"); title not checked against the report cover (not fetchable here) |
| N5 sbt URL | Skipped: same entry as the site's `assets/opal.bib` and the SC22 WP; the repository's visibility is the owners' matter |
| N6 script outputs | `wp-numbers.csv` written beside the script; usage example uses `OPAL_SANDBOX_DIR=../opal-sandbox` (sibling checkout), no placeholder; re-run: CSV unchanged, only fig-fits.png changed (label) |
| N7 "to be held" | Site page wording |
| N8 render warning | Page renamed `assets/sharkwg-2027.qmd` (navbar href, tmp workflow artifact path updated); it now sorts after the paper |
| N9 number and "author's" | Skipped: document number as given by the user (XX until assigned); footnote kept as the example's template wording; for the user |

Verification after the fixes: local render pdf (15 pages, no `??`), docx,
html all exit 0 (scratch copy with the parent CSL, as before); render check
run 48903878598 on `tmp-isc-sharkwg-wp` `3d0ddf1`: result in the message to
the orchestrator.
Run 48903878598 on `3d0ddf1` (= `79f26bd` + workflow): success. The
working-group commit changes only the paper's text, so no new render
check; local pdf (15 pages, no `??`), docx and html re-rendered, exit 0.
`render-check/` on the tmp branch holds the `79f26bd` PDF.

## Last text round (`9c7b900`)

* Footnote: "without authors' permission" (plural).
* Management advice (user's clarification): the "software evaluation only,
  not intended to inform management advice" statement now applies to the
  case studies, cited to opal-sandbox (its README: preliminary explorations,
  not to be used as is for management advice), and, cited to DESIGN.md as
  DESIGN.md says it, to the work plan's blue shark comparison. A new
  paragraph in "What opal is" presents the parallel 2027 opal model as
  distinct from the case studies and developed with the potential end goal
  of use for management advice. It states the decision chain: the SHARKWG
  evaluates it alongside SS3 and may put it forward to the ISC plenary,
  then the ISC plenary and SC23 decide. The paragraph ends with "Nothing
  in this paper presumes that outcome." The work-plan comparison section
  and the abstract say the same, and "Feedback from the working group" is
  unchanged.
* Local render pdf (now 16 pages, no `??`), docx, html: exit 0. No CI
  render check: only the paper's text and title-page partial changed.

## Round 2: index, composition and selectivity comparisons (W3)

User decisions 2026-12-12: side-by-side fits of SS3 B2e and O1-mid to the
indices and the length compositions, and selectivity by fleet (new fit
O2-mid; fallback the cached O2, labelled not converged).

Push route: `add_repo` with push for the fork was refused to this session,
so the commit goes to the orchestrator as a patch
(`patches/0001-*.patch`, `git format-patch --binary 9c7b900..HEAD`),
applied with `git am` onto `9c7b900`. One patch; expected tree of the
resulting commit `37b74c71cffedcb2c2da6694fcf94e1aec8a5566` (checked by
applying it to a clean clone at `9c7b900`). CI render check on
`tmp-isc-sharkwg-wp` left to the orchestrator.

### Files (fork, `assets/isc-sharkwg-wp-2027/`)

* `scripts/05-isc-sharkwg-wp-fits.r` (new): runs from an opal-sandbox
  checkout (`OPAL_SANDBOX_DIR`). Parses the case study's script 03 and
  evaluates its top-level statements up to `fit_o1_mid = fit_opal(o1_mid)`,
  with `proj_dir` set to the sandbox root, O1-noLF skipped and nothing
  written (O1, O2 from the stored fits; `NPO_BSH_REFIT=false`). Script 03
  is not edited; each statement it relies on is matched exactly once or the
  script stops. Then: O1-mid reproduction check, O2-mid fit, diagnostics
  and multistart, and the CSVs. About 2.5 min.
* CSVs beside it: `wp-fits-index.csv`, `wp-fits-comps.csv`,
  `wp-fits-selex.csv` (estimated fleets only), `wp-fits-numbers.csv`
  (run record, reproduction check, O2-mid diagnostics, every number the
  text quotes), `wp-fits-o2mid-multistart.csv`.
* `scripts/04-isc-sharkwg-wp-figures.r` (extended): `fig-index.png`,
  `fig-comps.png`, `fig-selex.png` from the CSVs only (selectivity label
  from `selectivity_model_shown`). Six figures in total.
* `assets/isc-sharkwg-wp-2027.qmd`: abstract (one sentence), Methods
  (paragraph after the model list: why O1-mid, workaround, aggregation,
  O2-mid and its convergence criteria, selectivity at length, scripts
  reproduce the cache), Results (new subsection "Fits to the data and
  selectivity"), three figures with captions and `fig-alt`.

### Run record

Sandbox `219dce9` (clean tree), opal 0.2.0 `02a0ad2` (`OPAL_SHA`), R 4.6.2,
r4ss 1.56.0; SS3 values from the committed
`model-files/ss3/02e-no-f-ballpark/` output (Report.sso, CompReport.sso via
`converted$ss3$rep`); no SS3 rerun.

* O1-mid reproduction: objective 1554.9903, B0 319,521.6, depletion 2020
  0.549410; relative differences to the cached O1-mid all exactly 0.
* Reruns: script 05 twice, all five CSVs byte-identical; script 04 twice,
  all six PNGs and `wp-numbers.csv` byte-identical, and the three earlier
  PNGs and `wp-numbers.csv` unchanged from `9c7b900`.
* Checks inside script 05: observed index values and SEs identical in SS3
  and opal (< 1e-6); aggregated observed compositions identical to SS3's
  (max difference 4e-7, bins aligned, no unmatched bins); the Pearson
  residuals computed for SS3 match SS3's own `Pearson` column.

### O2-mid diagnostics

O2's set-up (seeded double normals, `sel_map`, `sel_bounds`, `base_map`)
plus `ss3_use_external_length_at_age()` with B2e's mid-year length-at-age,
started from O1-mid's estimates, `fit_opal()` as script 03.

| Criterion | O2-mid |
|---|---|
| nlminb convergence code | 0 |
| Max gradient after Newton polish | 1.45 |
| Positive-definite Hessian | no |
| `opal_check()` passes | no |
| Parameters within 1e-4 (relative to range) of a bound | 8 |
| Multistart (start + 8 jittered, scale 0.1, seed 1, 3 passes) | objectives 1416.253-1416.314 (range 0.06; one value to the nearest unit), none verified |
| Converged (all of the above, multistart within 0.01) | no |

Not converged, so `fig-selex` shows the cached O2 (not converged either).
O2-mid's objective 1416.31, B0 228,664 and depletion 0.142 are in
`wp-fits-numbers.csv` but not quoted (not estimates).

### Claim-to-source (round 2)

F05 = `wp-fits-numbers.csv`; FIX = `wp-fits-index.csv`; FC = `wp-fits-comps.csv`;
FS = `wp-fits-selex.csv`; MS = `wp-fits-o2mid-multistart.csv`.

| Claim | Source |
|---|---|
| O1-mid used because O1's scale is at its bound | existing claim (NUM; VIG §5) |
| O1-mid's mid-year length-at-age a workaround, not an opal feature | script 03 comments; `ss3_patch_opal_external_laa()` (`shared/ss3-to-opal/ss3-opal-obj.R`) |
| 14 fleets with compositions; weights = likelihood sample sizes | FC (14 fisheries); script 05 (`n` = `lf_n_fi` / SS3 `Nsamp_adj`) |
| O2-mid set-up, start from O1-mid | script 05 |
| Convergence criteria (code, gradient < 1e-4, PD Hessian, bounds, 9 starts) | script 03 `fit_opal()` (`gradient_tolerance = 1e-4`), VIG §5; script 05 |
| Selectivity defined at length in both models | config `npo-bsh-b2e.yaml` (all SS3 fleets pattern 24 or mirror 5); opal double normal at length |
| Scripts reproduce cached objective, B0, depletion exactly | F05 "O1-mid reproduction" (rel_diff 0) |
| RMSE log residual 0.080/0.116 (S5), 0.086/0.095 (S6) | F05 index fit |
| O1-mid vs SS3 predicted index up to 23% (S5, 1990, 1991) and 12% (S6, 2020) | F05 `max_abs_rel_diff_pred_*`; FIX (years) |
| SS3 aggregated mean length within 3.6 cm of observed; SD 0.88-1.09 x observed | F05 "range over fleets" |
| O1-mid SD 1.18-2.07 x observed; mean 1.5-10.3 cm below observed in all 14 fleets | F05 "range over fleets" (max of differences -1.46) |
| opal 0.2.0 composition = catch-at-age x length-at-age distribution, selectivity by age; SS3 length selectivity within age | opal `R/likelihoods.R` `get_length_like()` at v0.2.0 (`catch_pred_fya %*% t(pla)`); SS3 size selectivity (Methot and Wetzel 2013) |
| O2-mid: code 0, max gradient 1.4, Hessian not PD, 8 at bound; 9 fits within 0.06, none verified | F05 "O2-mid diagnostics"; MS |
| O2 narrower than SS3 for most fleets | FS; `fig-selex` |
| Mirrors in fig-selex caption | config `selectivity$mirror` |

### Verification

Local render (Quarto 1.11.9, TeX Live from apt, lualatex; scratch copy
with the parent CSL as before): pdf 19 pages (figures 4-6 on pages 17-19
checked), docx, html all exit 0; no `??` in the PDF text.

### Points for the reviewer or the user

* The composition comparison shows O1-mid's predictions much wider than
  SS3's and the data. The text gives the code-level difference (opal 0.2.0
  applies selectivity by age only when predicting compositions) as a
  possible contributor, "not tested separately". If confirmed, it may
  deserve a row in the gap table (not added: no test here).
* Pearson-residual RMSEs per fleet are in `wp-fits-numbers.csv` but not
  quoted: with SS3's heavy down-weighting of the compositions they are all
  well below 1 and hard to read.

## Round 2 review fixes (W5; review-round-2.md on `claude/isc-sharkwg-wp-review` @ 48bf48c)

One patch, `patches-round-2/0001-*.patch` (`git format-patch --binary
6e3ee48..HEAD`), for `git am` onto `6e3ee48`. Resulting commit's tree:
`a24de6d1202cb08027ab418a7edc4c2db6d6d95f` (checked by applying the patch to
a clean clone at `6e3ee48`). CI render check left to the orchestrator.

### Changes

| Finding | Fix (orchestrator's decision) |
|---|---|
| S1 (a) | Script 05: post-hoc check, no refit. O1-mid's fitted `catch_pred_fya` x mid-year `get_pla()` (`eg_mid`) with SS3 B2e's `sizeselex` Lsel 2020 of the fleet applied within each age (rows renormalised), tails pooled and `lf_addtocomp` added as in `get_length_like()`, aggregated as the other series. Per-fleet results in `wp-fits-lensel-check.csv`; ranges in `wp-fits-numbers.csv`. Text: the hedge replaced by the numbers and "accounts for most of O1-mid's wider predictions. O1-mid was not refitted with such predictions, so their effect on the fit and on the estimated stock scale is not known." Abstract: "... mainly because opal 0.2.0 applies selectivity by age only when predicting them." Gap-table row added (wording below). Issue draft `orchestration/isc-sharkwg-working-paper/issue-draft-opal-length-selectivity-within-age.md`. |
| S2 | Fleet-years without catch (observed catch 0; script asserts opal's predicted catch is 0 there too) left out for observed, SS3 and O1-mid (and the check) in the aggregation and all statistics: F3 1993-2000, F14 1994, F15 2019 (10 fleet-years, listed in `wp-fits-numbers.csv`). Methods paragraph and fig-comps caption say so. fig-comps regenerated (F3's flat floor gone). |
| S3 | "... so O2's estimates are not reported as estimates; its selectivity curves are shown only for comparison (@fig-selex)." |
| S4 | "Convergence was judged as in the case study: ..." |
| S5 | Abstract: "opal fits the two abundance indices with somewhat larger residuals than SS3 (root-mean-square log residuals 0.116 and 0.095 against 0.080 and 0.086)". Results paragraph unchanged (the review found it acceptable with its numbers). |
| N1 | "(around 1990-1991)" |
| N2 | fig-selex alt: "peak at similar lengths in most fleets" |
| N3 | Script 05 header: "a few minutes"; multistart CSV described as the refit from O1-mid's estimates plus eight jittered starts (nine rows) |
| N4 | Comment in script 05 on the checksum warnings (several, not two: reports and fits after the patch also print it) |
| N5 | Means and SDs computed at bin centres in script 05 (differences and ratios unchanged); fig-comps drawn at bin centres; CSV `bin` still the lower edge (commented) |
| N6 | pr-draft.md verification bullet updated (round-2 run 48922067832 on `680c401`; this patch's run to be added by the orchestrator) |
| N7 | "14 fleets with length compositions" in Methods and the fig-comps caption |

No nits skipped.

Gap-table row: "Length compositions predicted with length-based selectivity
applied within each age | Selectivity applied by age only: O1-mid's
predicted compositions wider than SS3's and the data's | Not a roadmap item;
the design document's target architecture computes predicted catch on the
age-by-length grid, with length and age selectivity multiplied as in SS3".
Basis (DESIGN.md at `1295532`): §3's blue shark row, §4 and §8 (stages,
§8.2, schedule) say nothing about within-age length selectivity in
compositions; §5.5 ("When both are active they multiply, as in SS3, and
predicted catch is computed on the age-by-length grid"), §5.6 Biology and
the §9 decision row say what the row's second clause says. §8.2's
"Age-based and combined age and length selectivity" (stage 5) is for other
case studies and is not cited for this row.

### New numbers (`wp-fits-numbers.csv`, `wp-fits-lensel-check.csv`)

| | SD / observed SD | mean - observed (cm) |
|---|---|---|
| SS3 B2e | 0.876-1.091 | max abs 3.63 (F18) |
| O1-mid | 1.175-2.065 | -10.33 (F19) to -1.48 (F15); below in 14 of 14 |
| O1-mid, length selectivity within age | 0.835-1.068 | -5.17 (F18) to +2.55 (F17); 13 of 14 within 2.6 |

The quoted ranges for SS3 and O1-mid do not change with the exclusion
(F15's minimum moves from -1.46 to -1.48, still "1.5"). Changed per fleet:
F3 n_years 26 -> 18, F14 19 -> 18, F15 31 -> 30 and their Pearson RMSEs
(not quoted). The reviewer's informal check gave 0.83-1.06 for the SD
ratio; this script adds `lf_addtocomp` (1e-4 per bin in these data) as
opal's own prediction does, which gives 0.84-1.07. Index numbers unchanged.

### Run record and verification

* Sandbox `219dce9` (clean worktree, as the round-2 run), opal 0.2.0
  (`OPAL_SHA=02a0ad2ffcbdee4dafcd811474ed40319cb2b430`, as recorded before),
  R 4.6.2, r4ss 1.56.0 from `install-r-opal.sh`. O1-mid reproduction
  rel_diff 0; O2-mid diagnostics unchanged.
* Script 05 run twice: all six CSVs byte-identical. `wp-fits-index.csv`,
  `wp-fits-selex.csv`, `wp-fits-o2mid-multistart.csv` unchanged from
  `6e3ee48`.
* Script 04 run twice: all six PNGs and `wp-numbers.csv` byte-identical;
  only `fig-comps.png` changes from `6e3ee48`. Fonts: after installing TeX
  Live from apt (`texlive-fonts-extra` etc.), fontconfig's "sans" no
  longer resolves to DejaVu Sans, which the committed PNGs use, so every
  PNG differed. Running with a fontconfig file limited to
  `/usr/share/fonts/truetype/dejavu` reproduces the five unchanged PNGs
  byte for byte; fig-comps was made the same way. Anyone regenerating the
  figures in an environment with other fonts gets different (equivalent)
  PNGs.
* Local render (Quarto 1.11.9, TeX Live from apt, lualatex; scratch copy
  with the parent CSL `elsevier-harvard` as before): pdf 19 pages, docx,
  html exit 0; no `??`; gap table (page 12) and figures 5-6 checked.

## Prose polish (W6, 2026-12-17)

User request via the orchestrator: no dashes as punctuation, no
sentence-initial "Because", no bold paragraph openers, a smoother "State
of development and roadmap", and a rewrite of the "nothing in this paper
presumes" sentence. Plan and inventory: `polish-plan.md`.

* Base: fork `isc-sharkwg-wp-2027` at `200db9a` (the user's two edit
  commits are the baseline). One commit on top, exported as
  `patches-polish/0001-ISC-SHARKWG-WP-prose-polish.patch`; it touches only
  `assets/isc-sharkwg-wp-2027.qmd`. Apply with `git am` on `200db9a`;
  expected `git rev-parse HEAD^{tree}`:
  `10657413513abc909f0b7552de5551f1d637c0c6` (checked by applying the
  patch to a clean worktree of `200db9a`).
* Changes: 9 dash sites (7 em-dash constructions, 2 spaced date ranges)
  and 2 non-year ranges ("B2a to B2d", "0.84 to 1.07") rewritten; 6
  sentence-initial "Because" and 1 clause-initial after a colon rewritten;
  5 bold paragraph openers replaced by plain topic sentences (no `###`),
  10 bold bullet lead-ins and 1 inline bold unbolded; roadmap section
  reordered into five paragraphs (version used; releases since;
  limitations and stages with Stage 1a; stage status and April target;
  where to follow progress), table unchanged and last; decision sentence
  replaced by plan option B; "entirely" dropped in the abstract and the
  Role section; one long timeline sentence split.
* Kept: en dashes in numeric ranges (years, ages, stage numbers) and in
  tables; line 45's bold acronym letters.
* Checks: grep finds no `---` outside YAML and table rules, no spaced
  `--`, no Unicode dashes, no "Because", no `**` other than the acronym
  letters. Citation keys and cross-references identical to `200db9a`
  except one added `@sec-discussion`; numeric tokens identical except the
  "1a and 1b" of a removed bold heading. Word diff against `200db9a` read
  in full: no change of meaning found. Local render (Quarto from
  `/opt/renv46`, lualatex from apt, parent CSL substituted as in the
  earlier local render): pdf (21 pages, no `??`, no stray `**`), docx and
  html, all without errors.
* Not changed: the site page `assets/sharkwg-2027.qmd` has an em dash in
  its title; left for the user.
