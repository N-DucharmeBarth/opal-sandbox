# #336 verb gaps: fix check 2 (Gemini review)

Reviewer session, 2026-12-18. Fork branch `tmp-336-gemini-fixes` at 14b6f9b
(e10b364 + 14b6f9b on 2583552). Triage: `gemini-review.md` on
`claude/opal-milestone-1-orchestrator`. Worker notes at sandbox fa8c5e8.

**Verdict: no-go, for two small fixes.**

* **F1 (blocking).** The share rule matches labels across parameters. On a
  legacy import, `use = FALSE` then leaves the dispersion parameter estimated
  with no message: the original D3 defect, on the path B1 fixes.
* **F2 (should-fix).** The B4 test does not fail when the B4 fix is
  reverted.

Everything else checks out. Both fixes are a few lines; a re-check needs
`test-verb-gaps.R` and the two scenarios below, not another full run.

## F1. The share rule keys by label only (blocking)

`R/opal-setup.R`, `.opal_setup_unused_dispersion()`:

```r
kept <- unique(pt$share[!out & pt$estimate %in% TRUE & !is.na(pt$share)])
```

`kept` collects the labels of every estimated row, of any parameter. Share
labels are scoped by (quantity, parameter). `.opal_setup_check_shares()`
keys them that way, and the adapter maps each engine parameter separately.
So a dispersion row is kept estimated whenever any other parameter uses the
same label text. A legacy import makes this the normal case, because 0.2.0
map levels become the labels `"1"`, `"2"`, `"3"` for every parameter.

Reproduced. I imported opakapaka (`setup_legacy_sources()`) with
`map$log_lf_tau <- factor(1:3)`, so each fleet's dispersion is estimated
with its own level. The theta labels are then `1`, `2` and `3`, and
`selectivity`, `recruitment_deviation` and `initial_deviation` use the same
labels. After `weights(cfg, "length_composition", "fleet_3", use = FALSE)`,
the map of `log_lf_tau` is `1 2 3`: fleet_3's dispersion is still estimated,
and `setup_dispersion_unused` does not fire. With `map$log_lf_tau <- NULL`
(the B1 test's form: estimated, no labels) it is mapped off correctly. A
synthetic case on `gap_config()` (ps theta and one selectivity row both
labelled `"a"`) gives the same result.

**Fix:** keep a label only within the same parameter:

```r
key <- paste(pt$quantity, pt$parameter, pt$share, sep = "\r")
kept <- unique(key[!out & pt$estimate %in% TRUE & !is.na(pt$share)])
out <- out & !(!is.na(pt$share) & key %in% kept)
```

Make the same change to the CONFIG-SPEC wording ("a `share` label of the
same parameter"). Add a test: the B1 test with `map$log_lf_tau <-
factor(1:3)` (or the synthetic collision) should map fleet_3 off and send
the message.

## F2. The B4 regression test passes without the fix (should-fix)

Mutation: `.opal_setup_check_phases()` and `.opal_setup_free_phases()` back
on the raw `estimate`. Result: `test-verb-gaps.R` gives 0 failures. The
test sets the `ps` dispersion to phase 2 and switches `ps` off. With the
raw flag, the phases are {1, 2}; with the effective flag they are {1}. Both
are valid, so nothing breaks either way, and `opal_obj()` builds on 2583552
too.

The failing case needs a later phase. Set the `ll` dispersion to phase 3
as well:
* on 2583552 (before the fix), setup passes, and then `opal_obj()` fails
  with "Phase numbers must be contiguous from 1; `phases` uses 1, 3";
* on 14b6f9b, setup reports `setup_phases` with "Phase 2: no parameter
  starts in it";
* with the mutation, the `opal_obj()` failure returns.

So the fix is right; only the test is not. **Fix:** add the phase-3 row,
and expect `opal_setup_phases` (or that `opal_obj()` builds after
renumbering).

## The other items

| Item | Status | Mutation (revert) |
| --- | --- | --- |
| B1 legacy hash includes the unused set | Fixed (with the F1 caveat) | 2 failures |
| B2 `par_sel` dims checked; all dims formatted | Fixed: 6x3, 9x2, 1x18, 3x3x2 stop; `"3 x 3 x 2"` in the message | 5 failures, 1 error |
| B3 single value recycled to the whole element; size 0 and unknown sizes are classed | Fixed: `rdev_y = 5` fills every step; no `n_age` gives `legacy_shape` | 2 failures |
| B4 phases and random hyperparameters use the effective flag | Code fixed, test does not catch it (F2) | 0 failures |
| S1 names with no rows; new row takes the component's distribution and dispersion row | Fixed: the named form is `identical()` to the loop with no rows; a new row is Dirichlet-multinomial, gets its theta row and sets up; with no names, still `verb_no_rows` | 2 failures, 1 error |
| S2 empty vectors | Fixed, all three arguments | covered by the test |
| S3 duplicated `target` | Fixed | covered by the test |
| S4 `print.opal_setup()` count | Fixed | 1 failure |
| S5 positive catch in the calendar; missing rows found in setup (counts phase, all listed); `initial_f = 0` | Fixed. I also checked `initial_f = 0`: `log_init_F_f` is `-Inf`, fixed, and `fn` = 44.70 with every gradient finite (invariant 1) | positive catch: 1 error; setup check: 2 failures; `> 0` again: 1 error |
| N1-N4 | Fixed. N4: the article uses one `vary(c("fishing_trol_2", "fishing_trol_4"), by = by_mirror("fishing_trol_1"))` | |
| DQ1a constant prior term | In the message and CONFIG-SPEC | |
| DQ2 (target, group) keying | Code correct: with `sex = c("female", "male")`, the (ps, all) rows switched off and the (ps, female) rows fitted map off only the (ps, all) theta. **No test** (nit: add this case) | |

### "Centralise": callers of the estimate flag

The helper is used in:
* `print.opal_setup()`;
* `.opal_setup_check_phases()` and `.opal_setup_free_phases()`;
* `.opal_setup_check_random_hyperparameters()`;
* `.opal_setup_message_defaults()`;
* the adapter's parameter table, where every later map, phase and label decision reads the replaced flag.

A grep for `estimate` in `R/opal-setup*.R` and `R/opal-legacy.R` finds
these raw readers left:
* `opal-setup-stage.R:232` reads random effects only; a dispersion row is not random, so it doesn't matter.
* The share-conflict check (`opal-setup.R:1028-1045`) compares rows within a label. With F1 fixed, rows that share a label are switched on and off together, so raw and effective flags agree.
* The bounds and finite-start checks (`opal-setup.R:939, 944`) still check a dispersion row that setup maps off. That is harmless (they check the row as written), but it is a nit: those checks could also use the helper.

No caller was missed that would change the fit.

## Article (item 4) and full checks

| Run | Result |
| --- | --- |
| Refined model, fresh setup | `fishing_trol_2` and `fishing_trol_4` mirror `fishing_trol_1` (one call); 310 free parameters; stored optimum `fn` difference 0, max \|gr\| 1.5e-11 |
| io-yft article tests, `OPAL_EXTENDED_TESTS=true` | part1 26, refined 15 (fresh fit reproduces the stored one), matches-0.2.0 37, obs 2267: 0 failures |
| R CMD check with tests (`NOT_CRAN`, `OPAL_SOURCE_ROOT`) | 2 NOTEs (pre-existing). `[ FAIL 0 \| WARN 36 \| SKIP 14 \| PASS 12552 ]`, 1119 s; the skips are the same env-gated set as before |
| `test-verb-gaps.R` | 92 pass, **6.5 s** after load (was 5.4 s); within budget |

## Nits

1. NEWS in `pr-draft.md` still says "a fleet with no catch rows". Make it
   "no positive catch in the model years". Also add `initial_f = 0` and the
   `init_from()` recycling fix (before this PR, a single `rdev_y` value
   wrote the first element only).
2. Add a test for the (target, group) keying (DQ2), as in the table.
3. Optionally, use the helper in the bounds and finite-start checks too.
