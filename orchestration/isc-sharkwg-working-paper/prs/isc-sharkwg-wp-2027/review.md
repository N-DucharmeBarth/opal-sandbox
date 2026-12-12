# Pre-PR review: isc-sharkwg-wp-2027

Reviewer: pre-PR reviewer session (report only). Target: fork
`N-DucharmeBarth/opal-documentation` branch `isc-sharkwg-wp-2027` at
`3a5ad5d`, diff `upstream/main...3a5ad5d` (base `415c163`). Render check:
`tmp-isc-sharkwg-wp` `69553b2` (`render-check/isc-sharkwg-wp-2027-local.pdf`,
15 pages). Line numbers refer to `assets/isc-sharkwg-wp-2027.qmd` unless
stated otherwise.

Sources checked: opal upstream `dev` at `1295532` (DESIGN.md last revised
2026-12-11, README, NEWS, DESCRIPTION, git log); milestone 1 `STATUS.md`
(branch `claude/opal-milestone-1-orchestrator`); `case-studies/npo-bsh/`
(README, scripts, vignette, caches read with R 4.6.2); the outcome documents
in `sources/` (python-docx with Word's own list numbering; pdftotext and
pdfplumber for FAC20); `example-report/`.

Counts: 1 blocking, 5 should-fix, 9 nits.

## Blocking

### B1. Named units are merged, not "in review" (line 77)

"Named units for the input data are in review." PR #258 (named units,
`opal_units()`) was merged to upstream `dev` on 2026-12-11 (`323ad5f`), and
DESIGN.md §8.1's progress line (merged by #259, `1295532`) lists it as merged
with #254 and #257. The milestone 1 tracker also records W12/#255 as merged
as PR #258. **Verified.**
Fix: "...as have `opal_data()`, its plotting method `plot.opal_data()` and
named units for the input data." Re-check `dev` just before submission.

## Should-fix

### S1. The schedule to April is the design document's *proposed* sequencing, presented as its schedule (lines 35, 145-156, 162-167)

Line 162 introduces the bullets as "The design document's schedule to the
assessment meeting". The bullets (Dec-Feb stage 1a; Feb-mid-March stage 1b;
March-early April stages 5-7, continuous-F prototype, stages 8 and 11a,
stage 3, converter; mid-late April freeze) are DESIGN.md §8.3's
"Sequencing" table, which the document labels "the December contract row is
agreed; the rest is proposed". The committed (work-plan) table is different
(time-step refactor and F formulations Jan-Feb, sex partition Feb-Mar,
regional partition Mar-Apr, freeze before the last week of April). The
"Planned" column of @tbl-gaps ("before April" for stages 5-7) and the
abstract ("The development plan adds these [two sexes, continuous catch,
observations within the year, time-varying selectivity] before a frozen
release") rest on the same proposed sequencing; the abstract also overstates
continuous catch, for which only a continuous-F prototype is in the April
path (full support at stage 10, September-November). **Verified.**
Fix: line 162 "The design document proposes the following sequence to the
assessment meeting (the work plan itself commits only to completing the
time-step refactor, the fishing mortality formulations and the sex
partition, tested and frozen in a release before the last week of April)";
@tbl-gaps caption "...and when the design document proposes them";
abstract "The proposed development plan adds these, with continuous catch
as a prototype, before a frozen release...".

### S2. Stage 7's "L" is not survivorship (line 89)

@tbl-stages gives stage 7 as "Survivorship (L), the deviation map and
`get_survivorship()`". In DESIGN.md L is the spawning-to-settlement link
(§5.4: "Spawning-to-settlement link L"; §5.6: "L turns each pool's output
into recruits"; §9: "L replaces separate spawning and settlement
mappings"); `get_survivorship()` is a separate output. **Verified.**
Fix: "The spawning-to-settlement link (L), the deviation map and
`get_survivorship()`"; its relevance column could then say "Spawning and
settlement in different months (settlement in month 7)", which is the blue
shark need it serves.

### S3. B1 is the largest change in depletion, not in every estimate (lines 127, 147)

Line 127: "The single-sex step (B1) changes the estimates most"; @tbl-gaps
row 1: "the largest change in the bridge". From the bridge cache: B1 moves
terminal depletion 0.564 -> 0.255 (-0.309) but SSB~0~ only 243,875 ->
274,705 (+30,830); B2e moves depletion 0.276 -> 0.536 (+0.259) and SSB~0~
277,490 -> 349,989 (+72,499). So B2e changes the scale more than B1.
**Verified** (cache recomputed).
Fix: "The single-sex step (B1) changes the terminal depletion most" and
"the largest change in depletion in the bridge".

### S4. DESIGN.md citation names a superseded revision (references.bib, `opal_design_2026`)

The title says "revised 2026-12-10"; DESIGN.md on `dev` is now "Last revised
2026-12-11" and its §8.1 progress line is the record behind B1. The paper's
claims about stages and the work plan still hold at the 12-11 revision
(checked), but the citation should name the revision the text matches.
**Verified.**
Fix: "revised 2026-12-11" (or cite by commit, `dev` `1295532`), and re-check
at submission.

### S5. "the 2022 base model" (line 143)

S6_base is one of three ensemble members (weight 50%); the ISC advice is the
ensemble, and line 39 says so correctly. "a single-sex version of the 2022
base model" can be read as the assessment's base case. **Verified**
(case-study README, vignette §2.3).
Fix: "a single-sex version of S6_base, the most heavily weighted 2022
model".

## Nits

1. Line 152: @tbl-gaps plans extra index SD "With stage 1a or 4"; stage 4 is
   not in @tbl-stages. Add a stage 4 row (contract v7 and migration;
   converters writing the configuration tables) or drop "or 4". Verified.
2. Line 200, fig-fits `fig-alt`: "O1's depletion rises from about 0.6 in
   1971 to about one or above from the 1980s onward" - O1's depletion falls
   to 0.86 around 1990 (cache: 0.86-1.11 from 1980). Suggest "...to between
   about 0.85 and 1.1 from the 1980s onward". Also the depletion panel is
   labelled "SSB / B0" in fig-fits and "SSB / SSB0" in fig-bridge. Verified.
3. Lines 61-63: the SSSC01 quote carries its paragraph numbers ("23\.",
   "24\.") inside the block quote; the SC22 and FAC20 quotes do not. Either
   is fine; make them consistent (the introducing line already gives the
   numbers). Verified.
4. `references.bib` `isc_stock_2022`: author `ISC`, no institution, type or
   URL. The case study's bib entry (`case-studies/npo-bsh/vignettes/references.bib`)
   has "ISC Shark Working Group", the institution, "Report of the 22nd
   Meeting of the ISC, Annex 12", and title "...Blue Sharks..." (plural);
   the case-study README gives the report URL. Align the entry and check
   the title against the report's cover (not fetched here). Plausible.
5. `references.bib` `webber_sbt_2026`: https://github.com/quantifish/sbt did
   not answer an anonymous `git ls-remote` (it may be private); the same
   entry is in the site's `assets/opal.bib`, so this is consistent with the
   SC22 WP, but a reader may not be able to follow the link. Plausible.
6. `scripts/04-isc-sharkwg-wp-figures.r:47,140`: `wp-numbers.csv` is written
   to `WP_FIG_DIR` (default `../static`), but the committed copy is in
   `scripts/`. A re-run leaves a second copy in `static/` (published, since
   `_quarto.yml` lists `assets/` as a resource) and does not refresh the
   committed one. Write it to the script's own folder. The usage comment
   (line 30) has a `/path/to/opal-sandbox` placeholder. Verified.
7. `assets/isc-sharkwg-2027.qmd:8`: "held in Yokohama ... from 11-18 January
   2027" - the meeting is in the future; "to be held" until then. Verified.
8. The site render warning "Could not fetch resource isc-sharkwg-wp-2027.html"
   (writer's notes) comes from the page sorting before the paper; renaming
   the page (e.g. `assets/sharkwg-2027.qmd`, with the navbar href) removes
   it. The embeds work either way. Plausible (not re-rendered here).
9. Title page: the number is still `ISC/27/SHARKWG-01/XX` (as the user
   gave it; to be replaced when assigned), and the template footnote reads
   "without author's permission" with four authors ("authors'"). For the
   user to decide. Verified.

## Checked and clean

* **Outcome quotations.** SC22 outcomes para 16, SSSC01 outcomes paras 23
  and 24: each quoted paragraph is character-identical to the docx paragraph
  text, and the numbers are right in Word's own numbering (both documents
  use one decimal list, numId 23, continuous from 1, no overrides: 189
  paragraphs in SC22, 24 in SSSC01; para 16 and paras 23-24 confirmed by
  counting). FAC20 para 40, first sentence: verbatim (printed number 40);
  the FAC20 document is the "Summary report of the Twentieth Session of the
  Finance and Administration Committee (FAC20)", WCPFC23-2026-FAC20, as
  cited. No paraphrase beyond the quotes; the only framing sentences
  (lines 53, 55, 59, 65) describe the source and paragraph. SC22 and SSSC01
  bib titles, dates and places match the documents.
* **Funders**: lines 69 and 185 are exactly "Voluntary funding for opal
  development through the WCPFC is provided by the United States, Chinese
  Taipei and ISSF."
* **What opal is** (lines 45-49): matches README Overview (RTMB, AD,
  gradient-based optimisation, Laplace approximation, full model in R, sbt,
  SS3/MULTIFAN-CL/WHAM/SPoRC/CASAL2), DESCRIPTION, DESIGN §2 Purpose and
  Status of outputs. Introduction at SC22 confirmed by the SC22 summary
  report (para 144, SA-WP-02); the SC22 WP bib entry's authors match
  `assets/opal-sc22-wp.qmd`.
* **0.2.0** (line 75): tag `v0.2.0` dated 2026-12-08; description matches
  DESIGN §4 (one population vector, year-by-season, start-of-season harvest
  rates, biology at one time, three selectivity forms, three growth forms,
  index/length/weight likelihoods, save/read, MCMC, projections; structural
  limits); MSY reference points in `R/opal-reference-points.R`.
* **Milestone 1** (line 77, apart from B1): title and due date 2027-02-26
  from the tracker; contents from DESIGN §2 and §8.1 stage 1a; #250 and
  #251 (decisions, specification), #254, #257 merged; #239-#248 remaining.
* **Work plan** (line 79): Task 4 scope and acceptance, Tasks 1-3 frozen
  before the last week of April, regional partition allowed after April -
  all DESIGN §2/§8.3.
* **@tbl-stages** (apart from S2): stage numbers and contents match DESIGN
  §8.1; relevance entries match §3's blue shark row, §8.2 and §8.3.
* **@tbl-gaps** (apart from S1, S3, nit 1): requirements match DESIGN §3
  and §8.2 (offsets, sex-by-length compositions, initial catch at stage 9
  with fixed initial F until then, extra SD with stage 1a or 4, cubic spline
  after April, generalised size compositions in §7 only); bridge handling
  matches the vignette §6. F-ballpark absent from DESIGN (line 158) and its
  role per vignette §3.1/§6.1.
* **2022 assessment**: SS3 3.30.19, ensemble of three, S6_base weight 50%
  (vignette §2.3, README); S6 re-runs to the same likelihood with 3.30.22.1.
* **Bridge** (lines 101-113, 127), recomputed from
  `npo-bsh-ss3-bridge-cache.rds`: all `hessian_ok`; S6 depletion 0.5639;
  B1 0.2552; B2a-B2d NLL changes +0.18, -0.05, +1.23, -0.003 (max 1.2) and
  depletion changes at most 0.0219 (B2c); B2e NLL -1.61, SSB~0~ 277,490 ->
  349,989, depletion 0.5355. Step descriptions match the README and
  vignette; B1 reason as in vignette §3 and report §6.1.1 via the vignette.
* **Conversion and fits** (lines 115-137), from `npo-bsh-opal-cache.rds`:
  38 checks, all pass; O0 1971 difference 1.29%, maximum 17.3% (1993);
  O1 B~0~ 3.58e9, depletion 1.03, check fails; O1-noLF 0.5338 vs SS3
  0.5355; O1-mid 0.5494; O2 multistart: original start plus 8 jitters,
  6 distinct rounded objectives. Model definitions, fixed parameters, the
  O1-mid local edit and the timing explanation match the vignette §4-6 and
  script 03. 50 annual steps, ages 0-24, 21 fishing fleets, S5/S6 indices
  and years, spawning output in thousands of pups: vignette §2, §4.
* **Figures**: the three PNGs were inspected and agree with the cache
  values above and with captions (B1/B2a/B2b and B2c/B2d overlap; B2e
  highest; O0 peaks ~17% early 1990s). The script reads only the two caches
  and writes the figures and `wp-numbers.csv` (values match my
  recomputation). Not re-run here: ggplot2/patchwork were not yet installed
  when the review closed.
* **Tone**: no promotional language found; gaps stated plainly; outputs
  stated as for software evaluation (lines 49, 173); no detail of the 2027
  SS3 model beyond adapting to its requirements (lines 41, 143, 169).
* **Format**: YAML matches the example (pdf partials, docx reference doc with
  title/subtitle/author, html with embed-resources; html also given
  title/subtitle/author, reasonable for the site page); `before-title.tex`,
  `doc-class.tex`, `custom-reference-doc.docx`, `fisheries-research.csl`,
  `bsh.jpg` byte-identical to the example; title page has the number,
  title, four authors with affiliations as decided, contact email and the
  meeting footnote; section structure, pagebreaks, citation style, figure
  syntax with `fig-alt` and forward slashes as in the example. Render PDF
  15 pages, TOC and title page checked.
* **Site**: page `assets/isc-sharkwg-2027.qmd` mirrors `assets/sc22.qmd`;
  navbar "ISC docs" menu, home card 5 and `components.css` nth-child(5) are
  consistent with the existing four cards; nothing else on the site
  changed (diff limited to the files listed in the PR draft).
* **References**: all 12 bib entries are cited; Methot and Wetzel 2013, TMB
  2016 and RTMB details correct; opal and opal-sandbox URLs resolve
  (public).
