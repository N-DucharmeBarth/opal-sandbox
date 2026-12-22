# Data composition bins versus model bins (#241 / #243): design note

Bins design worker, 2026-12-12. Read against opal `upstream/dev` 1295532
(`dev/DESIGN.md` §5-7, §11; `dev/CONFIG-SPEC.md` §3.4, §5.2, §5.10, §5.12,
§8.3, §9.4; `R/composition-schemes.R`, `R/prep-lf.R`, `R/prep-wf.R`,
`R/rebin.R`, `R/likelihoods.R`, `R/selectivity.R::get_pla()`). Prototypes in
this folder: `mapping.R` (the rule against the bundled data's 0.2.0 arrays,
`mapping.csv`) and `cost.R` (tape cost, `cost.csv`).

## Decisions for the user

1. **Model bins**: settings rows (`length_bin_start/width/count`, spec §5.2)
   with defaults derived from the data, *not* a `biology()` argument or a bin
   table. Recommended: yes.
2. **Mapping rule**: keep 0.2.0's rule (edges must fall on the model grid,
   `setup_bins` error otherwise; fractional overlap only with
   `composition_allow_misaligned = TRUE`). Recommended: yes.
3. **Tail pooling for every sample**: `min_size` / `max_size` (likelihood
   table) pool the observed bins of *every* sample of the fleet, not only
   samples on the model grid as 0.2.0 does. Recommended: yes (no bundled or
   sandbox model changes: none pools tails on a fleet with off-grid samples;
   see Q2).
4. **Open plus groups in data**: keep finite edges (`bin_upper = Inf` stays
   an error); plus-group behaviour is the likelihood's `tails`. Recommended:
   keep finite.
5. **Weight bins**: weight compositions map model length bins straight onto
   each sample's weight edges; the `weight_bin_*` settings stay only for the
   legacy preset's two-stage mapping. Recommended: yes.
6. **Default grid width when the data's edges share no common width**
   (e.g. cm and inch samples): message and fall back to the narrowest sample
   width plus a `setup_bins` error until the user sets the grid, rather than a
   very fine grid. Recommended: yes.

## Q1. Where the model's bins are defined

What exists: 0.2.0 has a uniform length grid (`len_bin_start`,
`len_bin_width`, `n_len`) and, for weight compositions, a uniform weight grid
(`wt_bin_*`). The spec (§5.2) already lists `length_bin_start`,
`length_bin_width`, `length_bin_count`, `weight_bin_*`, `length_edge_tol`,
`weight_edge_tol` and `composition_allow_misaligned` as settings "from data";
#239 left them out for #241.

| Option | For | Against |
|---|---|---|
| a. Settings rows (spec §5.2) | Already specified; uniform grid is what the engine needs (`len_mid` mean and SD scale length selectivity); one place | Non-uniform grids need a table later |
| b. `biology()` argument (#246) | Next to growth, which must cover it | Bins are structure for the data, not biology; a new stock without compositions still needs a grid for maturity at length, so it ends up in settings anyway |
| c. Derived `length_bins` table | Allows non-uniform bins | Not runnable on this engine; a second way to say the same thing in 1a |

**Recommendation: a.** `opal_config()` writes the rows from the data:
start = smallest lower edge of the length samples (converted to
`length_units`), width = the largest width that every sample edge falls on
(0.2.0's `.opal_composition_grid_width()`, the "suggested width" of its
misalignment message), count = enough bins to reach the largest upper edge.
Message `config_default_derived` lists the three values. Without length
compositions the grid comes from `biology()` (0 to ~1.2 L∞, width
L∞/50) with the same message. A non-uniform grid, if ever needed, is a new
table with a contract bump; the settings stay as its uniform shorthand
(§7: no layout change for planned features).

## Q2. How a sample's bins map onto the model's

What 0.2.0 does (`.opal_composition_registry()`): each observation row gets a
*scheme*, a deduplicated list of observed edges, and a prediction matrix
`lf_rebin_s[[s]]` (observed bins × model length bins) built by
`rebin_matrix()` (fractional overlap). Edges within `lf_edge_tol` of a model
edge are snapped; any other edge is an error unless `lf_allow_misaligned`
(then a warning naming the split share and a suggested width). Samples on the
full model grid ("native") are first cut to `lf_minbin:lf_maxbin` and their
observed counts pooled; other samples ignore `minbin`/`maxbin`. Under
`tails = "accumulate"` the outer matrix edges stretch to the grid ends. The
likelihood multiplies each row's prediction by its scheme matrix.

| Option | Behaviour | Comment |
|---|---|---|
| a. Require alignment | Error `setup_bins` naming fleet, time and edges | 0.2.0 default; no within-bin assumption |
| b. Exact rebinning (fractional overlap) | Uniform density within a model bin | 0.2.0 opt-in; changes the fit with the grid |
| c. Pool to the coarser of the two | Merge model and observed bins to common edges | Loses data where the model grid is coarse; never needed if the default grid is derived from the data (Q1) |

**Recommendation: a by default, b as the `composition_allow_misaligned`
setting** (the spec's existing setting and message), i.e. 0.2.0's rule
written against long tables. One rule for every sample: there is no
"native" special case. A sample on the model grid is just a sample whose
matrix is the identity.

The difference from 0.2.0 is tail pooling (Decision 3): `min_size` and
`max_size` apply to every sample of the fleet. For a sample on the model
grid this is exactly 0.2.0's `minbin`/`maxbin`. For a coarser sample,
observed bins wholly below `min_size` join the next bin and bins wholly above
`max_size` join the previous one. 0.2.0 ignores `minbin`/`maxbin` for
off-grid samples. That only matters for a fleet with both pooled tails and
off-grid samples, and no bundled or sandbox model has one (epo-bet's seven
fleets with 10 cm samples use the full grid, `minbin` 1, `maxbin` 90). The
legacy adapter therefore needs no special case; if such a source appears,
it keeps 0.2.0's arrays in the legacy record (spec §8.4).

**Prototype (`mapping.R`, `mapping.csv`).** The single rule (snap within
tolerance, pool observed tails at `min_size`/`max_size`, stretch the outer
prediction edges under `"accumulate"`, `rebin_matrix()`), applied to
long-table edges, against 0.2.0's `prep_lf_data()` output:

| Case | Samples | 0.2.0 schemes | Rule's matrices | Max matrix / edge difference |
|---|---|---|---|---|
| `opal_baseline` (re-prepared) | 210 | 1 | 1 | 0 / 0 |
| same, `minbin` 3, `maxbin` n-4, accumulate and truncate | 210 | 1 | 1 | 0 / 0 |
| `io_yft` (re-prepared; same three variants) | 1114 | 1 | 1 | 0 / 0 |
| epo-bet O1 as fitted (2 cm lengths plus 10 cm size compositions) | 1159 | 2 | 2 | 0 / 0 |

So the long tables plus the rule reproduce 0.2.0 exactly, including the
second bin scheme. The bundled data lists predate the scheme arrays
(`lf_rebin_s` is absent; the likelihood takes its `minbin`/`maxbin` path),
so the adapter writes the scheme arrays or keeps that path for them (spec
§8.3 "as present"). The io_yft index's generalised size compositions are not
in the bundled model (only in `io_yft_reference`), so #247/#248 add them as a
second mapping exactly as epo-bet does. `wcpo_bet_data` and `opaka_data` carry no
prepared compositions (their samples are separate wide tables) and add
nothing to the test.

## Q3. Plus and minus groups, tail pooling

* **Data.** `opal_data()` requires finite edges (`data_comp_bins`: "give the
  plus group a finite upper edge"). Whether the last bin is a plus group is
  then the likelihood's `tails` (spec §5.10): under `"accumulate"` (default)
  the first and last observed bins absorb the predicted mass beyond them,
  within the grid; under `"truncate"` they do not. Allowing `bin_upper = Inf`
  would say the same thing in the data, but it duplicates `tails`, breaks
  widths in `plot.opal_data()` and would need a rule for the open bin's width
  in plots and residuals. Keep finite (Decision 4).
* **The model grid has no plus group.** `get_pla()` truncates the normal
  length-at-age distribution to the grid and renormalises each age's column,
  so mass beyond the grid is spread over the grid, not put in the last bin
  (SS3 puts it in the last bin). This is a 0.2.0 property the legacy preset
  keeps. Consequences for #241/#243: the derived grid must reach past the
  largest fish (a setup check: grid top below L∞ + 2 SD of the oldest age
  gives a message, `setup_bins_grid_short`, proposed), and a change to
  accumulate the tails into the end bins is a numerical change for a later
  stage (§6 invariant 5), noted for stage 1b.
* **Where tail pooling lives.** `min_size`, `max_size` and `tails` stay
  in the `likelihood` table (one row per component and fleet), as in the
  spec: they are about how the data enter the likelihood, and 0.2.0 has them
  per fleet (`lf_minbin[f]`). They are sizes in `length_units` (or
  `mass_units` for weight compositions), not bin numbers, so they survive a
  grid change. Setup rejects a `min_size`/`max_size` that is not a model bin
  edge (`setup_likelihood`, already in the catalogue).
* **Plots (upstream #221).** Setup keeps each sample's pooled edges (the
  rows of the mapping table, Q6), so fit plots can draw pooled tails at their
  honest widths instead of guessing from the grid.

## Q4. Units

* Setup converts each sample's edges once with `.opal_unit_convert()` to
  `length_units` (length samples) or `mass_units` (weight samples), before
  any comparison; the ratio rule makes mm → cm exact (300 mm is exactly
  30 cm). Listed in `setup_units_converted` (spec §5.12).
* Tolerance after conversion: `length_edge_tol` / `weight_edge_tol`, default
  `1e-8 ×` the model bin width (absolute, in model units), as 0.2.0. Edges
  within it are snapped to the grid edge; the data object is not changed
  (invariant 8).
* Inches: 1 in = 2.54 cm, so inch samples align only with a grid of width
  dividing 2.54 cm. The derived default (Q1) finds that width when all
  samples are in inches; mixed cm and inch samples have no useful common
  width (Decision 6).
* Weight compositions: edges in `mass_units` are compared with the length
  grid converted by the length-weight relationship `a L^b` (`length_units`
  → `mass_units`, spec §5.12). Weight edges never fall on converted length
  edges, so weight mappings are always fractional (b in Q2); that is not a
  misalignment and gives no message. Because the matrix depends on
  `length_weight_a/b`, those must stay fixed while weight compositions are
  used: setup rejects estimating them (`setup_parameters`, new case) until a
  stage computes the matrix on the tape.
* Weight grid (Decision 5): 0.2.0 maps native weight samples in two stages
  (length → `wt_bin` grid → pooled bins) and custom ones in one stage. With
  every sample on its own edges, the one-stage matrix is the natural rule; the
  intermediate weight grid only reproduces `opal_baseline`'s native weight
  samples (tails differ: the two-stage form drops predicted mass outside the
  finite weight grid). Prototype on `opal_baseline`'s weight grid (1-201 kg;
converted lengths 0.04-163 kg): the inner rows agree to 3e-15; the first
row differs by up to 1, since fish under 1 kg are dropped in two stages and
put in the first bin in one. Keep `weight_bin_*` as legacy-preset settings.

## Q5. Cost

The number of distinct matrices is the number of distinct (type, converted
pooled edges, tails) keys, independent of fleet and sample: 1 for `opal_baseline` and `io_yft`, 2 for
epo-bet (Q2 table); a key per (fleet, mapping) would give 2, 15 and 12.
Building them in R is negligible.

Tape (`cost.R`, `cost.csv`; multinomial on a predicted length matrix of
1540 samples × 50 bins and 1730 × 100, three mappings each, one split;
gradient time over 200 evaluations):

| Form | io_yft-like gr (ms) | epo-bet-like gr (ms) | Build (s) |
|---|---|---|---|
| A. 0.2.0: one `R %*% p` per sample | 1.99 | 4.29 | 0.55 / 1.11 |
| B. one atomic product per mapping group | 3.20 | 7.64 | 0.20 / 0.35 |
| C. index sets (sums over model bins), plain product where split | 1.47 | 3.41 | 0.16 / 0.50 |
| D. one plain product per mapping group | 1.71 | 3.07 | 0.28 / 0.62 |

All four give the same objective (to 3e-9). The mapping costs a few
milliseconds per gradient in every form, so it does not decide the design.
Unlike the age-length key (prototype 2), an atomic product is the *slowest*
form here: the mapping matrices are mostly zeros and ones, and the atomic
product works on all of them. Recommendation for the engine (stage 1b, spec
Appendix A): index sets for aligned mappings and one plain product per
mapping group where bins are split; no atomic product for the mapping.
Stage 1a keeps the 0.2.0 likelihood unchanged (the adapter writes
`lf_rebin_s` / `lf_scheme`).

## Q6. Rows, messages, forward compatibility

* **Settings** (#241 writes them; spec §5.2): `length_bin_start`,
  `length_bin_width`, `length_bin_count`, `length_edge_tol`,
  `composition_allow_misaligned`; `weight_bin_*`, `weight_edge_tol` only when
  weight compositions are present (legacy preset).
* **Likelihood rows** (#240): `min_size`, `max_size`, `tails` per component
  and fleet, as specified.
* **Derived mapping table** (#243, not editable, like `calendar`): one row
  per mapping and observed bin: `mapping` (id), `type`, `bin_lower`,
  `bin_upper` (pooled, model units), `model_bin_first`, `model_bin_last`,
  `split` (lgl); plus a sample → mapping key. It is what setup turns into
  `lf_rebin_s`/`lf_scheme`, what plots use for pooled tails and what
  `summary()` prints.
* **Messages.** Existing: `setup_bins` (misaligned or outside the grid),
  `setup_likelihood` (min/max not a grid edge), `setup_units_converted`,
  `config_default_derived`. Proposed: `setup_bins_split` (M, when
  `composition_allow_misaligned` splits bins: fleet, time, largest split
  share, suggested width; 0.2.0's warning text), `setup_bins_grid_short` (M,
  grid top below the largest fish), `config_bins_no_common_width` (M,
  Decision 6), and the `setup_parameters` case for estimated length-weight
  with weight compositions.
* **Partitions (sex).** A sample's `sex` selects the partition rows of the
  prediction; the mapping depends only on edges, so sex-specific bins need
  nothing new. Sex-specific grids are not planned; if a partition-specific
  growth needs a wider grid, the one global grid covers both sexes.
* **CAAL (planned data table).** A CAAL sample's length bins map onto the
  same grid by the same rule (its rows are length bins × ages); the mapping
  table's key would gain the table name. Nothing in the rows above assumes
  compositions are the only user.
* **Generalised size compositions** (§7 data types) are covered: they are
  samples with their own edges and fleets' `var_adjust`.

## Spec changes this implies

* §3.4: say that a finite last bin is a plus group under `tails =
  "accumulate"` (not a data property).
* §5.2: defaults for the bin settings as Q1; weight settings legacy only.
* §5.10: `min_size`/`max_size` apply to every sample; in model units.
* §8.3: `lf_minbin`/`lf_maxbin` → `min_size`/`max_size` only for fleets
  whose samples are all on the grid (else NA), per the prototype.
* §9.4: the new message ids above.
