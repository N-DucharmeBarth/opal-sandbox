# Design note: data composition bins versus model bins (for #241/#243)

Wave 2 orchestrator, 2026-12-12. Sandbox only: no opal PR. Output:
`report.md` (and any prototype scripts) in this folder on sandbox branch
`claude/opal-milestone-1-bins-design`.

## Why
`opal_data()` (#238, #255) lets every composition sample carry its own bin
edges and units (`bin_units` mm/cm/kg..., generalised size compositions,
plus bins). The model has its own length structure (and weight bins).
#241 must say where the model bins are defined and how setup (#243) maps each
sample onto them. DESIGN.md §11 lists this as open ("data bins vs model
bins").

## Questions to answer, each with options and a recommendation
1. Where the model's length (and weight) bins are defined: settings rows,
   a `biology()` argument (#246), a derived table; defaults from the data.
2. How a sample's bins map onto the model's: require edges to align (error
   otherwise), an exact rebinning matrix (fractional overlap), or pooling to
   the coarser of the two; what 0.2.0 does (composition schemes,
   `lf_scheme_edges`, `lf_rebin_s`, `prep_lf_data()`; the second bin scheme
   used for generalised size compositions in the epo-bet and io-yft index
   compositions) and whether the long tables plus the rule reproduce it.
3. Plus and minus groups: `Inf` edges in data versus finite edges; the
   model's plus group; tail pooling (minbin/maxbin; see upstream #221 about
   pooled tails in composition plots); where a tail-pooling setting lives
   (likelihood table vs settings).
4. Units: conversion of bins at setup (spec §5.12, #255 helpers), weight
   compositions, tolerances on edges after conversion.
5. Cost: number of distinct mapping matrices (per sample, per fleet, per
   scheme) and whether atomic products keep the tape small (prototype 2's
   ALK lesson).
6. Rows and messages: which tables hold the result, new condition ids,
   forward compatibility with partitions (sex-specific bins?) and CAAL
   (planned data table).

## Method
Read DESIGN.md §5-7, §11, CONFIG-SPEC §3.4, §5.12, §8.3 (lf_* fields), opal's
R code for composition schemes and rebinning, and the sandbox case studies
(epo-bet, io-yft). A small R prototype is welcome (e.g. build the mapping for
opal_baseline / wcpo_bet / io_yft samples from long tables and compare with
0.2.0's `lf_*` arrays), but keep the note the deliverable: 1-3 pages, options
and recommendation per question, decisions the user must make listed first.
