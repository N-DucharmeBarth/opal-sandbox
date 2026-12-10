# Milestone drafts

## 1. Configuration contract and stage 1a

* Title: `Configuration contract and stage 1a`
* Due: 2027-02-26
* Description (one line, as posted):

> Settle the configuration contract (dev/DESIGN.md §11: partition axis, v7 reservations, calendar defaults, Baranov scope) and build stage 1a (§8.1): opal_data(), opal_config(), the calendar and configuration tables, the verbs, opal_setup() validation and the legacy preset on today's engine. Done when the golden tests match exactly, the adapter reproduces every bundled model's data list, and a vignette builds the IO yellowfin model from data with the new interface (data-driven defaults, then configured to reproduce the stored fit).

## 2. 0.2.1 maintenance

* Title: `0.2.1 maintenance`
* No due date.
* Description:

> Bug fixes and maintenance on the 0.2.x line, independent of the stage 1a refactor.

Existing issues assigned to it:

| # | Label to add | Reason |
|---|---|---|
| 220 | bug | CI: render-rmarkdown.yaml skips changed documents after a force-push |
| 221 | bug | Plot bin edges wrong for pooled tails |
| 222 | bug | Cessation growth default SDs not CV-implied |
| 224 | bug | Missing validation gives Inf/NaN starts |
| 225 | bug | dev script deletes the bundled fit before validating |
| 226 | bug | opal_compare() on numeric elapsed |
| 227 | documentation | Vignette assumes two multistart minima |
| 232 | bug | opal_fit() on random effects fails: fresh runtime first evaluated at the start leaves extreme inner random effects (added 2026-12-10) |

Left without a milestone: #134 (selectivity blocks; becomes stage 5,
`vary(selectivity, by = blocks())`), #142 (SS3-to-opal skill; after stage 4,
when converters write the configuration tables).
