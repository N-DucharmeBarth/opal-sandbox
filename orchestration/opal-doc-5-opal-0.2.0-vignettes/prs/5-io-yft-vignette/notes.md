# D2 `5-io-yft-vignette`: notes (worker session_01DnfY2Gn3F4EHUW4No7XsDu)

* Fork branch `5-io-yft-vignette`; PR into upstream `main`; text in `pr-draft.md`; "Closes #5".
* Base: D1 head `fc95d22b6b7f33427541f335f8dc5bd5c03ff33a` (not merged; merges cleanly after D1 with a merge commit). Head: `138eb6a` (two commits: `8f1953f`, then review fixes; D1's changes not included).

## Files

| File | Change |
| --- | --- |
| `assets/io-yft.qmd` | new, from opal v0.2.0 `vignettes/io-yft-ss3-comparison.qmd`: front matter (`code-fold`, `echo: true`), site-reader introduction, version callout, Overview heading, "page" for "article", Versions table. Analysis code unchanged. |
| `_quarto.yml` | Vignettes menu entry |
| `index.qmd` | listing card (display-order 4), "Case studies use opal 0.2.0." |
| `assets/about.qmd` | "What opal does" rewritten, Learn more lists both case studies, SC22 link fixed |

## About claims checked (opal v0.2.0)

NAMESPACE exports: `opal_phases`, `opal_jitter`, `opal_multistart`, `opal_profile`, `opal_grid`, `opal_compare`, `opal_check`, `opal_osa`, `opal_save`, `opal_read`, `opal_project`, `opal_msy`, `opal_mcmc`; `opal_obj(phases=)` per NEWS; `opal_mcmc` default sampler is `SparseNUTS::sample_snuts`; `opal_project` docs: uncertainty `mvn` or `mcmc`, future recruitment/selectivity/catch explicit; `opal_msy` is deterministic equilibrium MSY (no management advice).

## Verification

* Local: R 4.6.2, opal 0.2.0, RTMB 2.0; the three pages render (copy without `.Rprofile`); cdnjs is blocked here, so Font Awesome could not be embedded locally (CI has it).
* tmp render: fork branch `tmp-5-render-d2` (D2 head + `.github/workflows/tmp-render-d2.yml`), run **48632223168**, success (job 149458918996, artifact 16448684220 downloaded). R 4.5.2, opal 0.2.0 (RemoteSha 02a0ad2...), RTMB 2.0. New page: 18 figures, no errors; Versions table shows R 4.5.2 for this render. Card, nav, home line and About links present.
* `tmp-5-render-d2` NOT deleted (ref deletes refused); the user must delete it, and `tmp-5-render` from D1.

## Pre-PR review fixes (`138eb6a`)

* io-yft.qmd callout: page renders with opal 0.2.0; stored results bundled with it were made with opal 0.1.5 (as the Versions table shows); no R claim.
* about.qmd: removed "simulation-based model checking" (both mentions); removed "(opal 0.2.0)" tags from the Learn more links.
* index.qmd: line now "The site's vignettes render with opal 0.2.0; each page states which opal version made its stored results."
* Re-rendered the three pages locally (clean). No new tmp render.

## Decisions

* `echo: true` with `code-fold: true`, as the package article; site default `echo: false` would hide all code.
* Kept the package article's analysis, tables and credit section; only framing changed.
* SC22 relative link in About fixed (small, in the Learn more list).
