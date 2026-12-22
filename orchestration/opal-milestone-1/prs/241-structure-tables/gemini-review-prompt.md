You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-268 && cd opal-review-268
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 241-structure-tables
  git diff origin/dev...fork/241-structure-tables     # PR #268: #241's commits on dev 0d4fc8a (head 11f3303, or later if a fix commit has landed)
  git checkout fork/241-structure-tables
Read the diff in full, plus dev/CONFIG-SPEC.md §3.4, §5.2-5.8, §5.11, §6.1, §9.2, §9.4, §10, §11 and dev/DESIGN.md §5-7, §11 as changed on the branch. If R is available, run devtools::test(filter = "opal-config|opal-structure") and reproduce any claim you make.

Already reported by Copilot and being fixed (do not repeat; do check related code for siblings of these bugs): the per-sample modal width is counted before the edge tolerance is applied; the no-common-width fallback takes its phase from a different sample than the one it names; spawning timing rows are not checked against the calendar or for full coverage; required versioned quantities are not checked when they have no versions rows at all.

What the PR does: issue #241. opal_config() now writes the structure tables (partitions, partition_groups, timing spawning rows, versions, version_map, recruitment, spawning, outputs) with defaults that describe today's engine, the model length grid (settings length_bin_start/width/count) and an internal mapping of each composition sample's bins onto that grid for setup (#243); plus internal checks of the structure tables and a version lookup.

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them):
1. Model length bins are global settings rows (uniform grid in stage 1a). Default from the data: each sample's most common bin width is a candidate; the largest candidate on which every sample's modal bins fall is the width; the grid phase comes from the modal bins and starts at the grid point at or below the smallest edge; the count reaches the largest upper edge (io_yft_obs: 10-205 cm by 5). Samples with no common width: narrowest width with a message. The user can set their own grid: opal_config(length_bins = c(start =, width =, count =)).
2. A sample whose edges do not fall on the grid is rebinned by default (fractional overlap), with a message listing split samples, the largest share and the number of distinct mappings; composition_require_aligned = TRUE makes it an error. Samples on the grid get the identity.
3. Data bin edges stay finite; plus-group behaviour is the likelihood's tails (pooling at min_size/max_size and tails are applied by setup, #243). The model length grid has no plus group in 0.2.0: recorded as an open question, no numerical change.
4. Weight compositions map length bins onto each sample's weight edges; weight_bin_* settings only for the legacy preset (#242).
5. Default forms for a new stock: length selectivity logistic per fleet, age selectivity none, catchability estimated per index (an index uses its fleet's selectivity), Beverton-Holt stock-recruit; growth and biology versions come from biology() (#246).
6. version_map is one row per step (shorthand verbs in #244 expand to rows); a spawning pool without a recruitment row is an error in 1a.
7. Every user-editable structure row has an origin column ("default", "data", "preset", "user").

Review areas (examples, not a checklist):
1. Bugs: grid derivation edge cases (odd first or last bin, offset samples, one sample, mm/cm/inch units, weight samples, no compositions), floating-point snapping tolerance, the mapping against 0.2.0's rebin_matrix() on bundled data, version_map patterns (time-invariant, mirror, blocks, seasons, partitions) and the version lookup.
2. Consistency: spec text vs code (settings, ids, messages, table columns); naming against #239's and #240's tables.
3. Downstream: nothing in the 0.2.0 fit path changes; opal_config() round trip; the merge with #240 (shared lines in R/opal-config.R).
4. Tests: each test fails when its code is changed (try mutants); no weakened assertions or leaks.
5. Forward compatibility (design questions, never blocking): partitions, sex-specific bins, CAAL, later engines.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
