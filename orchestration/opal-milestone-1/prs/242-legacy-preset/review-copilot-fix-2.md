# #242 legacy preset and adapter: review of the Copilot-fix review commit

Fork branch `tmp-242-copilot-fixes` at f3335dd (e945cdf + f3335dd on
ae6861b, PR 287's head). f3335dd answers `review-copilot-fix.md` (S1, S2,
N1-N3). Worker notes: sandbox `claude/opal-milestone-1-242-legacy-preset`
@ ad604c3, section "Review of the Copilot fixes". Reviewer session
2026-12-15, R 4.6.2, NOT_CRAN=true, e945cdf and f3335dd installed into
separate libraries. Report only; nothing pushed to the fork.

Counts: **0 blocking, 0 should-fix, 3 nits, 0 design questions.**

Line numbers are `R/opal-legacy.R` at f3335dd unless stated.

## A. The findings of review-copilot-fix.md

| # | Fix | Verdict |
|---|---|---|
| S1 | explicit-phases block sizes each entry from the written parameter, `n <- length(parameters[[name]])` (`:1253`) | answered. Scalar `log_cpue_q` with explicit phases and a B0 edit: one entry, every entry's length equals its parameter's, `.opal_obj_phases()` accepts it. `par_sel` unchanged (vector of `n_fishery * 6` entries, as before; accepted) |
| S2 | `.opal_legacy_hash_cpue()` (`:771-776`, key at `:773`) hashes `index, fleet, year, month, season` with fleet names, index timing and the catchability `version_map`; used by both the column restore (`:892-899`) and the row-order restore (`:1404-1408`) | answered; see the S2 checks below |
| N1 | collapse accepts rows sharing one label with unequal values and writes the first row's (`:1187-1196`) | answered as the spec now states (§8.3); see nit N1 below for the silent part |
| N2 | `setup_legacy_random_bounds` message (`:1213-1217`), spec §9.6 row | answered: no message on an unedited random import (opakapaka) or after a B0 edit with `random = "rdev_y"` (opal_baseline, wcpo_bet, io_yft); message after `lower = -3` on random rec devs (test) |
| N3 | `?opal_from_legacy` `bounds` text, length error text (`:534`), pr-draft lists the e945cdf user-visible changes (sandbox ad604c3) | answered |
| B.2 nit | `.opal_legacy_recorded_length()` checks `is.null(shape)` first (`:1101-1107`) | done |

**S2 checks (verified, f3335dd vs e945cdf).** Source: opakapaka with
`cpue_data` reordered (index 2 first, each series in reverse time) and
creep `c(0.01, -0.02)`, as the new test.

* No engine input escapes the hash. The engine reads `ts`, `fishery`,
  `index`, `units`, `se`, `value` of `cpue_data` (`R/likelihoods.R:47-94`);
  the indices table's columns outside the hash are `value`, `sd_log`,
  `units`, and the adapter builds those into `out` from the table before
  the restore only permutes rows (`:1394-1408`). Edits run: one `value`,
  one `sd_log`, and `units` of the whole series (a one-row units change is
  rejected by validation). Each reaches the engine (objective changes;
  only the edited rows differ from the source), the source row order is
  kept, and the objective is `identical()` to the source with the same
  edit. On e945cdf the same edits sorted all 82 rows.
* The restored columns (`year`, `month`, `metric`) are engine-unused.
* Placement edits still fall back: a dropped index row (rebuilt with
  `opal_data()`) gives sorted order, 81 rows; a no-op key edit keeps the
  restore.
* Review-3 N2 resolved: io_yft after `value[1] * (1 + 1e-12)` keeps the
  source's `year` (step numbers), `month`, `metric` and row order
  (e945cdf: `year` replaced). Other three models: `cpue_data` identical to
  the source except the edited value.

**Each new test fails on e945cdf.** The f3335dd `test-opal-legacy.R` run
against the e945cdf package: the four new blocks fail (phase entry 2
failures, unsorted order 3, one start/one prior 2, random bounds 1). (The
golden block errors in that copied directory only because `_reference/` was
not copied; e945cdf's own test file passes it in its tree.)

**Still hold at f3335dd.** `test-opal-legacy.R` and `test-golden-opaka.R`:
51 blocks, 0 failures/errors/warnings/skips, the four `identical()` round
trips and the golden Opakapaka block included. `test-opal-verbs.R`,
`test-opal-config*.R`, `test-config-parameters.R`, `test-opal-phases.R`,
`test-opal-data*.R`: 186 blocks, 0 failures.

## Nits

* **N1. An edit to one row of a recycled shared element is dropped
  without saying so; other shared rows are averaged.** `:1187-1196`.
  Opakapaka with scalar `log_cpue_q`, `init` of the second catchability row
  times 1.1: the adapter writes the first row's value (-3.74415, the
  source's) and the only message is the generic `setup_legacy_recomputed`.
  The same unequal `init` on shared rows of a non-recycled parameter
  (opakapaka's two q rows given `share = "s"`) writes both values with map
  `c(s, s)`, where RTMB starts at their mean. Both follow from "one element,
  one start", and §8.3 now documents the recycled case, but the two paths
  pick different starts and neither tells the user that an `init` was not
  used. Suggest a message (e.g. a `setup_` id) when rows of one share label
  have unequal `init`, naming the value used, and the same rule (first row)
  in both paths. Verified.
* **N2. A pure reorder of the indices table loses the source row order.**
  `:773` hashes the key columns in table order, so rebuilding `cfg$data`
  with the same index rows reversed (`opal_data(indices = <rows
  reversed>)`) changes the hash; the adapter falls back to sorted order and,
  with creep, the objective changes (same rows, same values). Pre-existing
  (e945cdf hashed the whole table in order) and unlikely in use, but the
  hash is now meant to cover placement only, which a table's row order is
  not. Hashing the key sorted (e.g. `key[do.call(order, key), ]`) would make
  it order-free; the restore already matches by key. Verified.
* **N3. The new message's spec row sits in §9.6, its sibling in §9.4.**
  `setup_legacy_random_bounds` is raised by the adapter at setup, like
  `setup_legacy_recomputed` (§9.4, CONFIG-SPEC.md:1550); §9.6 holds the
  `opal_from_legacy()` ids (`legacy_*`). Moving the row next to
  `setup_legacy_recomputed` would keep ids and sections aligned. Read.

## B. General review of f3335dd

1. **Bugs**: none found beyond the nits. Edge cases run: scalar q with
   explicit phases (all parameters, and `par_sel` explicit); recycled and
   non-recycled shared rows with unequal init (N1); value, sd_log, units
   and placement edits on an unsorted source; dropped and reordered index
   rows (N2); value edits on all four bundled models; random rec devs on
   all four with and without edits (no spurious message). The phases
   `next` guard (`:1249`) runs before `length(parameters[[name]])`, so a
   parameter not written (e.g. `init_rdev_a` with `deviations = FALSE`)
   is still skipped.
2. **Consistency**: message through `.opal_inform()` with a spec row and
   class `opal_setup_legacy_random_bounds` (N3 for its section); the
   bounds wording now matches across roxygen, `.Rd`, error and spec §8.3.
   The two restores use the same hash, so `cpue_data` columns and row order
   cannot be restored separately.
3. **Downstream**: no exported signature change; `.opal_legacy_hash_cpue()`
   and `.opal_legacy_recorded_length()` have no callers outside
   `R/opal-legacy.R`. A record built by e945cdf (whole-table hash) does not
   match and falls back to sorted order; records are in-memory only. No
   engine, contract (v6) or checksum change; man page regenerated with the
   roxygen change.
4. **Test integrity**: four new blocks, each fails on e945cdf; no existing
   expectation changed or loosened, no skips; caches through
   `.opal_test_cache`; no option, env, RNG or file leaks (`git status`
   clean after the runs).
5. **Forward compatibility** (DESIGN §2, 6, 7, 8): changes are adapter-only
   and keyed on the legacy record; nothing 0.2.0-specific enters the
   configuration tables. No design questions.

## Not run

Full `R CMD check` and the whole test suite (worker reports 2 NOTEs as on
dev, FAIL 0 | PASS 10246 at f3335dd); `check_pkgdown()`.
