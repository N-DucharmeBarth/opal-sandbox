# design-doc: notes

* Base: `upstream/dev` `02a0ad2`. Head: fork `design-doc` `4362037`
  (one commit, 4 files, +759/-2).
* Patch `opal-design-doc.patch` applied with `git apply` (clean); then
  `dev/DESIGN.md` replaced by `opal-patches/design-doc/DESIGN.md` (fixes the
  joined bullet at line 547); it is byte-identical to that copy.
* `.github/copilot-instructions.md` still has no final newline; that is
  upstream's state (the last line is unchanged context in the patch), so left.

## Checked (docs only; no R run)

* `../dev/DESIGN.md` from `.github/` resolves (file exists at `dev/DESIGN.md`).
* CONTRIBUTING / copilot-instructions cite sections 2, 6, 7: headings are
  "2. Goals and scope" (design principles), "6. Invariants", "7. Keep
  general: the forward-compatibility checklist". Match.
* DESIGN.md: contents list (1-12) and all 12 anchors match the headings;
  in-text citations (sections 2, 3, 5, 5.5, 5.6, 7, 8, 8.3, 11) all exist.
* No unclosed fences (none), no other joined bullets, table rows consistent,
  file ends with a newline.
* `.Rbuildignore` `^dev/DESIGN\.md$` matches only that file; the other
  `dev/` files and `dev/vignettes` rules are untouched; no workflow or
  `_pkgdown.yml` references DESIGN.md.

## Fixes

* Only the line-547 bullet split (via the supplied DESIGN.md).

## Questions

* None substantive. Note `^dev/vignettes$` is the only other `dev/` rule, so
  existing `dev/*.R` scripts are not build-ignored (pre-existing, unchanged).

## Review fixes (orchestrator, 2026-12-09)

Review: `review.md`. User approved three text fixes, amended into the single
commit (head `aa97a89`, was `4362037`): DESIGN.md recruitment timing (no lag
option exists; R/dynamics.R:314), copilot-instructions reading order (2, 6, 7
for planning; 5-7 for implementing, as DESIGN.md §1), CONTRIBUTING "check the
work against". Nits not taken: `dev/` row in the layout table; sub-bullet in
the reading order. `opal-patches/design-doc/DESIGN.md` updated to match;
`opal-design-doc-final.patch` is the series as merged (`aa97a89`, `1fe49d3`).

## CI fix (orchestrator)

`1fe49d3`: the `../dev/DESIGN.md` links in `.github/CONTRIBUTING.md` and
`.github/copilot-instructions.md` are absolute GitHub URLs. pkgdown renders
both files into the site, where the relative link has no target, and
`dev/check-site-links.py` failed on it.
