Add the ISC SHARKWG working paper on a parallel opal model for the 2027 NPO blue shark assessment

## Summary

Adds working paper ISC/27/SHARKWG-01/XX, "Parallel development of an opal model for the 2027 ISC North Pacific blue shark stock assessment" (N. D. Ducharme-Barth, P. Neubauer, D. Webber and F. Carvalho), for the ISC Shark Working Group Data Prep Meeting (11-18 January 2027, Yokohama). It introduces opal, quotes the WCPFC outcome-document paragraphs on its support, describes opal's state of development (0.2.0, milestone 1, the design document's stages), summarises the NPO blue shark bridging case study (2022 S6_base -> single-sex SS3 B2e -> opal) with side-by-side fits of SS3 B2e and opal to the indices and length compositions and a selectivity comparison, lists what opal cannot yet do, gives the development plan to the April 2027 assessment meeting, and invites the working group's views on the features opal should have and the criteria for evaluating it. The case studies are stated to be for software evaluation only; the parallel 2027 opal model is presented as developed with the potential end goal of use for management advice, a decision that rests with the SHARKWG, then the ISC plenary and SC23. The paper follows the format of ISC/25/SHARKWG-1/05 (pdf with the title-page partials, docx with the reference document, html).

## Changes

* `assets/isc-sharkwg-wp-2027.qmd` (new): the paper. No code chunks; the six figures are static PNGs.
* `assets/isc-sharkwg-wp-2027/` (new): title-page partials (`before-body.tex`, `before-title.tex`, `doc-class.tex`), `custom-reference-doc.docx`, `fisheries-research.csl`, `references.bib`, `static/` (blue shark photo, figures) and `scripts/` (the figure script, the fit script and the small CSV tables the figures and text use). Kept in their own folder so nothing collides with the SC22 working paper's `assets/before-body.tex`.
* `assets/sharkwg-2027.qmd` (new): site page embedding the paper's HTML and PDF, as `assets/sc22.qmd` does.
* `_quarto.yml`: navbar menu "ISC docs" > "SHARKWG 2027 data prep".
* `index.qmd`: home-page card for the paper (after the IO yellowfin card); `assets/customizations/components.css` and `assets/images/isc-sharkwg-bsh.jpg`: the fifth card's background.

The figures are made by `assets/isc-sharkwg-wp-2027/scripts/04-isc-sharkwg-wp-figures.r` from the cached results of the opal-sandbox NPO blue shark case study and from the CSV tables written by `05-isc-sharkwg-wp-fits.r`. Script 05 runs from a sandbox checkout: it rebuilds the conversion and O1-mid with the case study's own script (reproducing the cached O1-mid exactly), fits O2-mid (O2 with SS3's mid-year lengths; it did not converge, so the selectivity figure shows the cached O2, labelled not converged), and reads SS3 B2e's expected values from the committed SS3 output. It also checks, after the fit and without refitting, how far applying SS3's length selectivity within each age to O1-mid's catch-at-age narrows its predicted compositions (it accounts for most of the difference); fleet-years without catch are left out of the composition comparison. Both scripts give byte-identical outputs on rerun.

## Verification

* Local render of the paper to PDF, DOCX and HTML (Quarto 1.11.9): no errors, citations and cross-references resolved, PDF inspected page by page (19 pages after the fit and selectivity figures).
* Render-only copy of the deploy workflow on fork branch `tmp-isc-sharkwg-wp` (deploy step replaced by an artifact upload): run 48922067832 on `680c401` (the fit and selectivity figures; success). The review fixes since then (within-age selectivity check, compositions without no-catch years) were rendered locally to PDF, DOCX and HTML.

Note: `fisheries-research.csl` is a dependent style; pandoc downloads its parent (`elsevier-harvard`) from www.zotero.org when rendering, as for the original working paper.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2H8u7wJzFdi4tmqrt7
