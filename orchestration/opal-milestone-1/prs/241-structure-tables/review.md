# #241 structure tables: pre-PR review

Reviewer session, 2026-12-12. Branch `241-structure-tables` (fork) at
`a55e508`, base `upstream/dev` `64f8e09`; diff `upstream/dev...a55e508`
(7 files, +1281/-41). R 4.6.2 in this container; scripts in the session
scratchpad (described under "What I checked").

**Counts:** 0 blocking, 1 should-fix, 5 nits, 4 design questions, plus a
merge note for #240 (conflicts in 4 files, all mechanical).

## Should-fix

### S1. The default grid's start is the smallest lower edge, so one odd first bin shifts the grid and every sample is rebinned (verified)

`R/opal-structure.R:175-201` (`.opal_length_grid_default()`). The
candidate widths are tested with `.opal_on_grid(..., start, w, tol)`, where
`start = min(e$lower)` comes from any bin, including an odd-width minus
bin. The rule says other edges (an odd last bin) do not decide the width,
but an odd *first* bin decides the phase of every candidate.

* Failure (reproduced): sample `ll` with bins 8-10 and then 5 cm bins
  10-100, sample `ps` with 5 cm bins 10-100. Result: grid 8-103 by 5,
  `config_bins_no_common_width` ("no common bin width (most common widths
  5 cm)"), and **both** samples rebinned in setup (`2 of 2 length samples
  have edges off this grid`, largest split 0.4). Expected: a 5 cm grid on
  the 10, 15, ... phase (from 5, the grid point below 8), with only `ll`'s
  8-10 bin rebinned and `ps` the identity.
* Same cause, different data (reproduced): two 5 cm samples on different
  phases (from 10 and from 12) give "no common bin width (most common widths
  5 cm)", which contradicts itself; the derived message then says "the
  bins of every length sample's most common width fall on it", which is
  false in both cases.
* SS3 and MFCL data with a minus bin of odd width are common (the
  symmetric case at the top, io_yft's 195-198, is the one the rule was
  written for), and the outcome is silent loss of alignment for every
  sample, not an error.
* Suggested fix: for each candidate width, take the phase from the modal
  bins (their lower edges mod w; all samples' modal bins must agree), then
  start = the largest grid point <= the smallest lower edge on that phase
  (here 5). Fall back to the narrowest only when no candidate has a common
  phase, and word `config_bins_no_common_width` for the case "same widths,
  different offsets". Add the two cases above as tests. Spec §5.2's
  "start: the smallest lower edge" changes accordingly.

## Nits

* **N1** (verified) `R/opal-structure.R:527-536` `.opal_check_shares()`:
  a negative share makes every group "off", and the message names the
  first group with its sum, e.g. shares 1.2 and -0.2 give "Shares of group
  'all' in `spawning` sum to 1, not 1." Report the negative share
  separately (e.g. "has a negative share").
* **N2** (verified) `.opal_check_structure()` (lines 422-430) accepts two
  spawning `timing` rows for one pool (fractions 1 and 0.5); run
  `.opal_check_keys()` on the spawning rows by target (and step, if
  per-step spawning rows are meant to be allowed).
* **N3** (verified) `.opal_version_lookup()` (line 586) with a
  `version_map` step beyond the calendar gives R's "(subscript) logical
  subscript too long" when called without `.opal_check_structure()` first.
  Internal; either check steps there or say in the comment that #243 must
  run the check first.
* **N4** `setup_bins_rebinned` text (line 348) reads "(first: Length bins of
  'll' in year 2001)": capital mid-sentence (`what` is built for the start of
  `setup_bins`). Lower-case it here, and in the spec §9.4 text.
* **N5** Two tolerances in the default-grid code: line 177 uses
  `1e-8 * max(|start|, |top|, 1)` for the width search, line 203 and the
  written setting use `1e-8 * width`. Harmless for real data; one rule
  would be easier to state in §5.2.

## Design questions (not blocking)

* **D1** Season pattern = one `version_map` row per step (io_yft: 4 x n_year
  rows; a block from 1990 likewise one row per step). It satisfies "stage 5
  adds no columns", but a 70-year quarterly model writes 280 rows for one
  quarterly q, and blocks plus seasons multiply. Is a later shorthand (a
  verb, #244, expanding to rows) the plan, so the table stays rows-per-step?
  Worth one sentence in spec §5.6.
* **D2** A spawning pool with no `recruitment` row passes the check
  (verified: second pool `b` with spawning, timing and stock-recruit rows,
  no settlement). Its recruits would never settle. Error
  (`setup_reference`/`setup_pool_share`), or valid content (e.g. a pool
  that only reports SSB)? Spec §5.7 states only the other direction.
* **D3** An index has no selectivity row of its own: it uses its fleet's
  (spec §5.6). A survey index needing its own curve needs its own fleet,
  as in 0.2.0. Fine for 1a; confirm that stays the contract when #242 maps
  sources whose indices have separate selectivity.
* **D4** `print.opal_config()` shows row counts only; the derived length
  grid (now a decision opal makes for the user, and one that changes the fit
  when samples are rebinned) is not visible. A "Length bins: 10-205 cm by 5
  (39)" line would match §2's "visible defaults".

## Merge with #240 (`240-parameters-likelihood` @ `fcbedff`, same base)

`git merge-tree` and a local merge: **conflicts in 4 files**, all
mechanical; no code conflict beyond adjacent lines.

* `R/opal-config.R`: the header comment, the roxygen "tables ... present
  with no rows" paragraph (each branch rewrites it), and the two adjacent
  assignment lines. Resolution: keep #241's header; roxygen = #240's
  "Parameters and likelihood" paragraph + #241's "Structure" and "Length
  bins" paragraphs, dropping both "present with their columns and no rows"
  sentences except for `phases`; code = both lines
  (`tables$timing <- rbind(timing, structure_tables$timing)`,
  `tables[names(structure_tables$tables)] <- ...`, and #240's
  `tables[c("parameters", "likelihood", "phases")] <- ...`).
* `tests/testthat/test-opal-config.R`: the zero-row list becomes
  `"phases"` only.
* `dev/CONFIG-SPEC.md` §6.1 `opal_config()` bullet: both sentences (#240's
  parameters/likelihood text and #241's `length_bins` text).
* `man/opal_config.Rd`: re-document after resolving.

With that resolution, `test-opal-config.R`, `test-opal-structure.R` and
`test-config-parameters.R` pass (0 failures). #240's tests then print
`config_default_derived` length-grid messages (their data have length
compositions and the messages are not muffled): noise only; the second PR
to merge can wrap them. #240's catchability parameter rows use
`version` = index name, matching #241's default catchability versions.

## What I checked and found clean

* **Tests**: full `devtools::test()` at `a55e508`: 0 failures, 0 errors,
  4 skips. New tests use no options, env vars, RNG or files; the four
  edited #239 expectations only filter out the new spawning row (no
  assertion weakened).
* **Default grid on bundled data**: io_yft_obs 10-205 by 5, 39 bins
  (= `io_yft_data`'s `len_bin_*`); opal_baseline and wcpo_bet (through the
  test helper's long tables) 10 by 2, 95 bins (= their 0.2.0 grids);
  opakapaka has no length compositions, so no grid (as specified; #246).
  epo-bet O1 (2 cm lengths, 10 cm size compositions, from the sandbox fit
  cache) gives 20 by 2, 90 bins = 0.2.0's grid.
* **Mapping against 0.2.0**: io_yft_obs's two mappings equal
  `rebin_matrix()` on `io_yft_data`'s grid exactly (fishery: identity
  10-195, 195-198/198-205 split 0.6/0.4; index 30-205 sums of whole
  bins). epo-bet O1: scheme 2 (native) identical to 0.2.0's `lf_rebin_s`;
  scheme 1 (10 cm, 60-200) differs only in the first and last columns, and
  equals 0.2.0's matrix exactly once the outer edges are stretched to the
  grid ends: that is `tails = "accumulate"`, left to #243 as the spec
  §5.2 and the notes say. opal_baseline's weight mapping builds without
  error.
* **Mixed units**: cm + inch gives the narrowest width with
  `config_bins_no_common_width` and rebins the inch samples (test);
  mm converted before the grid is derived (test).
* **User grid**: `opal_config(length_bins =)` (vector or list, names in
  any order) replaces the default, no `config_default_derived`, invalid
  values `config_argument`, too short a grid `setup_bins` in mapping.
* **Rebinning default / strict**: `setup_bins_rebinned` lists samples,
  largest split and the number of distinct mappings (io_yft_obs: 1114 of
  1241 samples, 2 mappings); `composition_require_aligned = TRUE` gives
  `setup_bins` naming the 198 edge; relabelled edges (C2's reading) give
  the identity silently. The rename from `composition_allow_misaligned`
  has no other caller in opal or the sandbox code.
* **version_map patterns**: time-invariant, mirror, block, season
  (io_yft quarterly `llcpue`), sex partition and overlapping groups
  (`setup_version_overlap`) are tested as rows; resolution order (step row
  over NA row, group over "all") read and matches spec §5.6.
* **Round trip**: `opal_config(cfg)` identical for every bundled set and
  for edited tables (two pools, delay, per-year deviations).
* **Spec / DESIGN**: §3.4, §5.2-5.8, §5.11, §6.1, §9.2, §9.4, §10 Q5,
  §11 and DESIGN §11 match the code (bar S1's start rule and N4's text).
  The open plus-group question is recorded, numerics untouched; engine,
  model contract v6 and bundled fits unchanged (no file under `R/` other
  than the config and new structure file touched).
* **Design principles**: no hard-coded single sex/area/season in the
  tables (partitions and groups are rows; the lookup returns step x
  partition); defaults are visible table rows with origin; the
  `opal_config()` change is one call into a separate file, as the brief
  asked.
