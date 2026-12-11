# ISC SHARKWG working paper: opal for the 2027 NPO blue shark assessment

Requested by the user on 2026-12-11 (via the opal milestone 1 orchestrator,
session_01DnfY2FbP2Ajsejiv7RyBBd). Branch `claude/isc-sharkwg-wp-orchestrator`.
Session titles: `Orchestrator: ISC SHARKWG working paper`,
`Worker: ISC SHARKWG working paper; <task>` (ORCHESTRATION.md §1).

## Task

Write a working paper for the upcoming ISC SHARKWG data preparation meeting
and place it in `opal-documentation`. It introduces the working group to the
idea of developing an opal model in parallel with the Stock Synthesis model
for the 2027 North Pacific (NPO) blue shark stock assessment.

Tone: high level, factual, not promotional. State what exists and what does
not; no claims beyond what the code, case studies and records show
(previous reviewers caught over-claims in opal-documentation text twice:
devlog 2026-12-10 opal-documentation-5).

Required content:
1. **What opal is**: an overview (opal's `dev/DESIGN.md` §1-2 and README;
   the SC22 working paper in opal-documentation `assets/opal-sc22-wp.qmd`
   is the earlier introduction to WCPFC).
2. **Support and funding**: relevant outcomes from WCPFC22, SSSC01 and FAC20
   supporting the project, and the contributing funders. Use only the
   wording of the official outcome documents; do not paraphrase beyond
   them. Ask the user for the documents or excerpts and the funder list
   (or fetch public meeting records and confirm with the user).
3. **Where opal is in its development**: 0.2.0 released; milestone 1
   ("Configuration contract and stage 1a", due 2027-02-26) and its state
   (`orchestration/opal-milestone-1/STATUS.md`; merged: `opal_data()` #254,
   `plot.opal_data()` #257, named units #258 if merged); the roadmap
   (DESIGN.md §8), stages relevant to blue shark (two sexes, Pope/continuous
   catch, seasons; stage numbers from §8.1).
4. **The NPO blue shark bridging analysis and opal case study**: from
   `case-studies/npo-bsh/` in this repository (scripts, vignette, caches),
   `orchestration/sandbox-17/` and devlog 2026-12-09 (sandbox #17); what
   was bridged from the 2023 SS3 base case, how far opal reproduces it,
   and what is simplified.
5. **Gaps**: what opal cannot yet do that the 2027 assessment model needs
   (from the case study's differences and DESIGN.md's stages), stated
   plainly.
6. **Development plan to the assessment meeting (end of April 2027)**:
   milestone 1 and what follows, tied to the gaps; what will be shown at
   the assessment meeting; what is decided by the working group.

## Format

Follow the attached example exactly: `example-report/` (the user's ISC
SHARKWG working paper ISC/25/SHARKWG-1/05, `us-hi-bsh-cpue-update.qmd`,
its `assets/` and rendered PDF/DOCX). Same YAML (pdf with the template
partials, docx with the reference doc, html), same section structure
(unnumbered Abstract, Introduction ... Discussion, Acknowledgements,
References, figures at the end), citation style (`fisheries-research.csl`),
`{{< pagebreak >}}` placement, figure syntax with `fig-alt`. Ask the user
for the document number (ISC/2?/SHARKWG-?/??), title, authors and meeting
date. Use forward slashes in figure paths (the example uses backslashes,
which only work on Windows).

## Where it goes

`opal-documentation`: upstream `N-DucharmeBarth-NOAA/opal-documentation`
(read only for sessions); work on the fork `N-DucharmeBarth/opal-documentation`
(`add_repo` with push), branch from upstream `main`, the user opens the PR
(fork workflow as in CLAUDE.md; precedent and gotchas in
`orchestration/opal-doc-5-opal-0.2.0-vignettes/` on branch
`claude/opal-doc-5-orchestrator` and its devlog entry: no PR CI there,
render-check on a `tmp-*` fork branch; never push the fork's `main`).
Decide with the user where in the site it lives (e.g. `assets/` beside the
SC22 WP, with a page or link) and whether it is listed on the site.

## Workflow

`opal-patches/ORCHESTRATION.md`: at most two workers; a pre-PR review of
the text (Sonnet for docs, or Opus given the factual-accuracy bar) checking
every claim against the code, records and outcome documents; workers never
quote external text in messages; every approval goes through the
orchestrator; write to the user only when they have something to do or
decide; archive finished sessions; STATUS.md in this folder as memory; a
devlog entry at the end.

## Open questions for the user (ask early, in one message)

* Document number, title, authors, affiliations, meeting dates and the
  submission deadline.
* WCPFC22, SSSC01 and FAC20 outcome texts (or links) and the funders to
  name, with how each should be acknowledged.
* Whether figures from the NPO blue shark case study should be included and
  which.
* Where in opal-documentation it goes and whether the site lists it.

## Answers from the user (2026-12-11)

* Document number `ISC/27/SHARKWG-01/XX`. Title: "Parallel development of
  an opal model for the 2027 ISC North Pacific blue shark stock assessment".
* Authors: Nicholas D. Ducharme-Barth and Felipe Carvalho, both NOAA
  Fisheries, Pacific Islands Fisheries Science Center (PIFSC) affiliation as
  in the example; contact author Ducharme-Barth, email as in the example's
  `before-body.tex`.
* Meeting (title-page footnote): "ISC Shark Working Group Data Prep Meeting,
  11 - 18 January 2027 (JST), Yokohama Japan". Submission deadline
  2026-12-18.
* Outcome documents in `sources/` (user upload): SC22 outcomes document and
  SC22 summary report (Rev01), SSSC01 outcomes document (adopted), FAC20
  paper (WCPFC23-2026-FAC20). The support section uses these (SC22 replaces
  "WCPFC22" in the brief); quote only their wording.
* Funders: voluntary funding for opal development through the WCPFC is
  provided by the United States, Chinese Taipei and ISSF.
* Figures: 2-4 from the NPO blue shark case study, made from the cached
  results in this repository (`case-studies/npo-bsh/vignettes/data/`).
* Placement: the qmd in opal-documentation `assets/` and its own page on the
  site.
* No detail on the 2027 SS3 model (not yet decided). State that the opal
  model's development will adapt to closely match requirements identified
  during the 2027 SS3 model development.
