# #336 verb gaps: fix check

Reviewer session, 2026-12-18. Fork branch `tmp-336-rebase` at 2583552:
408df6c (the reviewed 0df7835 rebased onto `dev` 64258db), 73241ac (the article
uses the vector form of `weights()`) and 2583552 (the review fixes).

**Verdict: go.** Every finding in `review.md` is fixed. Two small leftovers
are in the PR text and one message (below); neither needs another review.

## Findings

| Finding | Status | Evidence |
| --- | --- | --- |
| S1 `init_from()` lists every mismatch | Fixed | Real io_yft case: one error lists `log_lf_tau` (20 against 17), `log_init_F_f` (20 against 17) and `par_sel` (20 rows against 17, 102 values). est17 still loads and sets up. Mutation (stop after the first mismatch): 1 failure. |
| S2 `setup_dispersion_unused` wording | Fixed | Singular and plural forms checked by hand and in tests; matches CONFIG-SPEC. |
| S3 every row `use = FALSE` | Fixed | My case U3 (four fleets disabled, differing `tails` and `add_to_comp`) now sets up. Mutation (compare every row): 1 error. |
| S4 `partial` check before `skip_on_cran()` | Fixed | Mutation m6b (fill every missing fleet) fails without `NOT_CRAN`. |
| D1 unnamed vector with `target = NULL` | Done (stops, `verb_value`, with an example) | Mutation (check removed): 1 failure and 1 error. This also removes nit 3, the order dependence. |
| D2 rule for disabled data | In CONFIG-SPEC §9 (decision paragraph) | DESIGN §9 is for the end-of-wave proposal. |
| Nit 1 `setup_defaults` count | Fixed, tested | It now says "composition_dispersion 2" with 2 of 4 rows off. |
| Nits 2-6 | Fixed | Docs, the scalar-component message, the `legacy_shape` wording and nouns, "no catch rows" (roxygen, CONFIG-SPEC, code comment), and the message handling in the tests. |

## Rebase and article commit (64258db..2583552)

* `git range-diff`: 408df6c differs from 0df7835 only in the catalogue
  test, where it keeps both the `setup_bins_rebinned` and
  `setup_dispersion_unused` entries. That resolution is right.
* 73241ac: the loop becomes `weights(cfg_r, "length_composition", var_adjust
  = var_adjust[intersect(fisheries, obs$compositions$fleet)])`. That is a
  vector named by the 15 fleets with compositions, the same set the loop
  covered, so it also satisfies D1. The text around it is updated. The test
  helper builds the refined model from the article's own chunks, so the
  refined tests run this code.

## The 309 question

A fresh setup of the refined model (`io_yft_refined_config()`) gives:

* every fleet multinomial, 15 fitted and `llcpue` with `use = FALSE`;
* no `length_comp_theta` or `weight_comp_theta` rows, so
  `setup_dispersion_unused` does not fire;
* **310 free parameters**: `log_B0` 1, `log_cpue_q` 4, `par_sel` 49, `rdev_y` 256.

The stored refined optimum gives `fn(stored par) - stored objective = 0` and
`max |gr| = 1.5e-11`. So the article's 310, its stored fit and the cache all
agree. The 16 free `log_lf_tau` that the usability review counted belong
to a model under the Dirichlet-multinomial default (that review's own
rewrite). The article's refined model switches to the multinomial first. The
article's refined model is unaffected by item 5, and no regeneration is needed.

## Tests

| Run | Result |
| --- | --- |
| `test-verb-gaps.R`, `NOT_CRAN=true` | 51 pass, 5.4 s after load |
| io-yft article tests, default tier (part1, refined, matches-0.2.0, obs) | 0 failures; 6 + 9 + 0 + 2267 pass (matches-0.2.0 is extended only) |
| io-yft article tests, `OPAL_EXTENDED_TESTS=true` | 0 failures; part1 26 (282 s), refined 15 (97 s, a fresh fit reproduces the stored one), matches-0.2.0 37 (197 s), obs 2267 |
| R CMD check with tests (`--no-manual --ignore-vignettes`, `NOT_CRAN=true`, `OPAL_SOURCE_ROOT`) | Status: 2 NOTEs (pre-existing, as before). Full suite `[ FAIL 0 \| WARN 36 \| SKIP 14 \| PASS 12511 ]`, 1155 s. All skips are env-gated: extended (now 6, with dev's io-yft article tests), self-tests, benchmark, BLAS, dev setup, wcpo_bet. |

## Leftovers (no re-review needed)

1. **PR text.** `pr-draft.md` (sandbox 45b96cc) still says "Not in this PR:
   the IO yellowfin article update (PR 332)", but 73241ac is that update.
   Change it to a line under "What this does", e.g. "The IO yellowfin
   article's per-fleet variance adjustments use the vector form." The NEWS
   `init_from()` entry could also say "listing every mismatched element", and
   the Tests line still says it fails on `dev` 2aecdde; say 64258db, or
   leave it.
2. **Message for an empty vector.** `weights(cfg, ..., var_adjust =
   numeric(0))` stops correctly, but its example reads `c(ll = NA)`. This is
   cosmetic.
3. Not from this PR: the refined model's setup records one warning with no
   id (inputs phase, "LF scheme 1 has observed bins narrower than the model
   grid"). It is an unclassed condition, which is worth noting for the
   catalogue.
