# PR 289 (#246) Copilot fixes: fix check of a544429

* **Target:** fork branch `tmp-246-copilot-fixes` at a544429 (one commit on 3335003, base upstream dev 11d5520). Report only; nothing pushed to the fork or upstream.
* **Environment:** R 4.6.2, branch loaded with `pkgload::load_all()`, `NOT_CRAN=true`.
* **Run:** `test-config-biology.R` (all pass), `test-opal-legacy.R` (all pass), plus `test-opal-verbs.R` (41 tests, 0 failed), because it also calls `biology()`.

**Counts:** blocking 0, should-fix 1, nit 3.

## 1. C1-C9 against the commit and the replies

| # | Fixes what the comment says? | Reply accurate? |
|---|---|---|
| C1 | Yes (refusal) plus per-recruit basis from `versions`. See S1 and N1. | Yes |
| C2 | Yes. Neutral `maturity` and `fecundity` rows (1, origin "default") when `spawning_potential` is given; `.opal_per_recruit()` uses `spawning_potential` first, so the neutral rows do not enter B0. | Yes |
| C3 | Yes. Default fecundity = supplied weight vector with its basis, else weight at length. | Yes |
| C4 | Yes. SD rows use L1/L2 for non-cessation growth, the curve at A1/A2 for cessation. | Yes |
| C5 | Yes. `.opal_config_sd_at_age()` dispatches CV/SD and the engine's reference lengths. | Yes |
| C6 | Reasonable. The legacy `opal_fit(data, obj, opt)` object does not hold the objective, so `opal_rtmb()` cannot rebuild it; a classed `opal_weights_fit` error naming the supported route is the smaller, honest fix. | Yes |
| C7 | Yes. Names come from `.opal_adapter_context()` (engine order; versions labelled `index (version)`). Falls back to the old labels if the context errors. | Yes |
| C8 | Yes. Index branch needs `cpue_switch > 0` and per-row `lp_cpue_w` and `cpue_sigma`. | Yes |
| C9 | Yes. Same `split(*_n, *_fishery)` fallback as `R/model.R:303-304, 333-334`; the likelihood needs `*_fishery_f` in any case. | Yes |

## 2. Callers and regressions

* **C1 and bundled models/vignettes: no breakage found.** The refusal is in `config_biology` (`biology()` only). No vignette calls `biology()`; the bundled models go through `opal_from_legacy()`, which does not reach it. `biology(` is used only in `test-config-biology.R` and `test-opal-verbs.R`; both pass. (verified)
* **C2 and the legacy preset: unchanged.** The neutral rows are written only inside `biology()` with `spawning_potential`; `test-opal-legacy.R` passes in full, including the golden tests. (verified)
* **C5 and B0:** I compared `B0` between 3335003 and a544429 on the `test-config-biology.R` inputs.
  * Default CV-linear growth with reference ages on the grid: **identical** (47121.20400 both).
  * SD-linear variability: 47121.20 -> 47403.68 (intended: the CV rule was wrong for it).
  * A1 = 0, below the first age class: 46626.82 -> 46781.37 (intended: C4/C5).
  * The bundled acceptance models do not use `biology()` or the per-recruit start, so their B0 is not touched. (verified; the PR text states the SD and off-grid changes only through the Copilot replies, see N3)

## 3. Reverts (each new test fails without its fix)

* `R/config-biology.R` reverted to 3335003: C1, C2, C3 and C4 tests all fail (1, 3 error, 4 and 1 failures). (verified)
* C1 refusal block alone removed: only the C1 test fails. (verified)
* `R/config-defaults.R` reverted: C5 test errors (helper missing). (verified)
* `R/opal-data-weights.R` reverted: C6 errors, C7 fails (1), C8 errors, C9 fails (2). (verified)
* Review 5's non-finite guard disabled: N3 test fails. (verified)
* **C1's per-recruit basis change alone reverted: no test fails.** See N1.

## 4. CONFIG-SPEC section 5.9 rewording

Correct. The start stays centred through stage 1a; uncentred q is a reserved stage 1b change with a `config_format` bump and a migration that converts the stored values, this start included. No other text in the spec says the start becomes uncentred earlier (`grep` for "D5": only `dev/CONFIG-SPEC.md:819`). See N2.

## Findings

### Should-fix

**S1. C1's refusal rejects an all-at-age configuration through the default fecundity.** `R/config-biology.R:476-480`. With `n_age = 33` on the 33-bin grid, `maturity`, natural mortality and the rest at age, no `fecundity` or `spawning_potential`, and `length_weight` given, the default fecundity is weight at length (basis "length"), so `biology()` stops with "'fecundity' at length ... as many as the age classes", naming a vector the user did not give. Giving `fecundity = 1` clears it. The default could be converted to age here (through the length distribution at age), or the message should say the default is the cause. Scenario run: `bio_inputs(n_age = 33, maturity = c(age_50 = 4, age_95 = 6))`. **Verified.**

### Nit

**N1. The per-recruit basis change in C1 has no test.** `R/config-defaults.R:561-564`. Reverting it to the length-based inference leaves every test green. It is unreachable through `biology()` while the refusal holds (the two rules differ only when `n_len == n_age`), so it is defence in depth; a direct `.opal_per_recruit()` test on a hand-edited configuration would pin it. **Verified.**

**N2. CONFIG-SPEC `dev/CONFIG-SPEC.md:954` still says the unit "changes when the engine stops centring".** Section 5.9 now says the change is a stage 1b migration. Compatible, but the two phrasings differ; one cross-reference would settle it. **Verified.**

**N3. PR text.** The C4/C5 effect (B0 and SD rows change for SD-linear variability and for reference ages off the grid; unchanged for CV-linear with on-grid ages) is in the replies only. If NEWS or the PR draft does not say it, add a line. I did not check the draft (outside this scope). **Plausible.**

---

# Second check: follow-up commit fe60e81 (diff a544429..fe60e81)

**Counts:** blocking 0, should-fix 0, nit 1. S1 and my nits N1 and N2 are resolved. N3 (PR text) is not in this diff and stays open for the draft.

* **Run:** `test-config-biology.R` (38 tests), `test-opal-verbs.R` (41) and `test-opal-legacy.R` (44): 0 failures, 0 errors, `NOT_CRAN=true`, branch loaded with `pkgload::load_all()`.

## (1) S1: verified

* With `n_age` equal to the bin count and every user vector at age, the default fecundity is now written at age: weight at length times `t(pla)` at the starting growth (`.opal_weight_at_age()`, CV or SD variability as the engine). The test checks it against `get_pla()` with `.opal_config_sd_at_age()`.
* **No output changes where `n_len != n_age`.** I compared fecundity rows, fecundity basis and B0 between a544429 and fe60e81 for five configurations (CV and SD variability, `n_age` 12, 20 and 30, other length-weight, maturity at age): all `identical()`. Only the two `n_age = 33` cases differ, and a544429 refused both. The bundled models do not go through `biology()`, so their output is not affected.
* A user vector at length is still refused, and the message names only that vector (test).

## (2) Nit fixes

* N1: new test "per recruit reads each vector by its recorded basis". Reverting the basis change in `R/config-defaults.R` fails it. **Verified.**
* N2: spec line 954 now says "centred through stage 1a: uncentred q is a reserved stage 1b change with a migration, section 5.9". Consistent with 5.9. **Verified.**

## (3) Reverts

* `R/config-biology.R` back to a544429: the C1 test, the S1 test and the N1 test fail (the last because its 33-bin configuration was refused). **Verified.**
* N1 per-recruit basis alone reverted: only the N1 test fails. **Verified.**

## Findings

### Nit

**N4. The `given` filter on the refusal is redundant.** `R/config-biology.R` near line 488. With the default fecundity now at age, every vector at length is one the user gave, so removing `& given` fails no test. Harmless defence; drop it or keep it, but no test covers it. **Verified.**
