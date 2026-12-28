# Test reconciliation: #298 part 1, state

Branch `298-engine-inputs` at a930e966 (base e52c3cc4). Spec tests:
`test-spec-298-state.R` from `tmp-298-spec-tests` (ff5c8a44), checked out unchanged onto
it (local branch `tmp-298-recon` in `/home/user/opal-298-spec`, not committed or pushed).
No call needed adapting and no expectation was changed. Linux, R 4.6.2, `NOT_CRAN=true`.
The records file waits for part 2.

**Result.** 25 of 26 tests pass, 0 skip; one expectation of S26 fails, through a mistake in
the spec test. No finding in the code. The worker's `test-engine-inputs.R` passes too.
The four readings of design section 12: the two that part 1 touches (`initial_ages`; one
element per version for a shared value) are read the same way by S5, S7 and S24. The other
two (`cells`, split rows) and the weight question belong to the records file, which reads
`cells` as settled, leaves a hand-edited split row untested, and sets `weight_bin_*`.

## The failing test

S26, "#298 acceptance, as 0.2.0: the bundled models' values": `wcpo_bet len_mid`
(100 other expectations pass).

* **Mistake in the test.** It compares with `setup$inputs$data$len_mid`. The bundled
  `wcpo_bet` data list has no `len_mid`, `len_lower` or `len_upper`; it holds
  `len_bin_start = 10`, `len_bin_width = 2`, `n_len = 95`, from which the model fills the
  grid (`.opal_fill_length_grid()`). So the expected side is empty.
* **Rule** (design section 4): `len_bin_start`, `len_bin_width`, `n_len`, ... ,
  `len_mid` -> `length_bins`.
* **By hand:** mid of bin i = 10 + 2 (i - 1) + 1 = 11, 13, ..., 199 for i = 1..95. The
  builder gives exactly that, and equals the filled 0.2.0 grid.
* Code right, specification right. The fix would be
  `data <- .opal_fill_length_grid(setup$inputs$data)`; not made, and S26 is not proposed.

## Spec tests (S)

"Break" refers to the next section. "Worker" is `test-engine-inputs.R`.

| # | Test | Result | Class and note | Add |
|---|---|---|---|---|
| S1 | R3: no RTMB call | pass | new: runtime mask; the worker's scan of `.opal_engine_*` bodies misses a call in a helper (b01) | yes |
| S2 | partition and length bins | pass | duplicate: adapter comparison, partitions test |  |
| S3 | options | pass | new: `initial_state`, `initial_f_pulses` (b05, b06) | yes |
| S4 | R15: values through `version_values` | pass | duplicate: adapter comparison, `prior_mapped_only` (b08) |  |
| S5 | R15: mirror | pass | duplicate: swordfish |  |
| S6 | R15: selectivity blocks | pass | duplicate: version-of-some-steps test |  |
| S7 | R16: shared value over versions | pass | duplicate: `io_yft` in the adapter comparison (map) |  |
| S8 | 3.3: biology row | pass | new: every column of the row; the worker checks `growth`, `growth_variability`, `natural_mortality` (b02) | yes |
| S9 | 3.3: basis stated both ways on `n_age` bins | pass | new: `versions$basis` and values under `"length"` (b03) | yes |
| S10 | length basis: new engine only | pass | duplicate |  |
| S11 | everything at age, no grid | pass | duplicate |  |
| S12 | length compositions without grid | pass | duplicate |  |
| S13 | weight compositions without grid | pass | new: the weight item of the message (b04) | yes |
| S14 | weight from length-weight without grid | pass | duplicate |  |
| S15 | vector at length without grid | pass | duplicate |  |
| S16 | selectivity at length keeps its error | pass | duplicate: `test-length-grid.R` |  |
| S17 | SS3 approximation | pass | duplicate (worker is stronger) |  |
| S18 | cessation reference age | pass | duplicate (worker is stronger) |  |
| S19 | K multipliers reference age | pass | duplicate |  |
| S20 | R19: table values to engine scale | pass | duplicate for now (b10); see below |  |
| S21 | R19: selectivity slots | pass | duplicate for now (b11); see below |  |
| S22 | R19: bounds and priors | pass | new: a prior weight other than 1 (b12) | yes |
| S23 | map | pass | duplicate: adapter comparison |  |
| S24 | initial tables | pass | duplicate: adapter comparison, albacore (b07, b09) |  |
| S25 | invariant 8 | pass | duplicate (worker is stronger) |  |
| S26 | as 0.2.0, bundled models | **fail** | mistake in the test (above); duplicate |  |

## Broken builders

One break per rule, each in a copy of the branch; both files run on each. S26 is left out
of the last column, as it fails without any break.

| Break | What was changed | Spec tests that failed | Worker's tests that failed |
|---|---|---|---|
| b01 | an `RTMB::AD()` call in `.opal_whole_steps()` | S1 | none |
| b02 | `biology`: `maturity` and `fecundity` swapped | S8 | none |
| b03 | `versions$basis` of maturity always `"age"` | S9 | none |
| b04 | grid error no longer lists weight compositions | S13 | none |
| b05 | `options$initial_state` wrong | S3 | none |
| b06 | `options$initial_f_pulses` = 2 | S3 | none |
| b07 | initial bias adjustment matched in reverse | S24 | bundled models |
| b08 | versions sorted the other way | S4 | `prior_mapped_only` |
| b09 | initial removals' selectivity reversed | S24 | swordfish and albacore |
| b10 | `sigma_r` not logged, builder only | S20 | adapter comparisons (3 tests) |
| b11 | double normal width formula, shared helper | S21 | bundled models |
| b12 | every prior weight 1 | S22 | none |

## Proposed for the PR

S1, S3, S8, S9, S13, S22, each the only one of the two files to catch its break. They need
the helpers of the spec file (`s298_*`: the three-year data, `s298_config()`,
`s298_inputs()`, the lookups and the mask). Uniqueness was checked against
`test-engine-inputs.R` only, not the rest of the suite.

Not proposed, but to consider at #309: the worker's tests of the transforms rest mostly on
`expect_equal_adapter()`, which goes with the adapter. S20 and S21 work the values out by
hand and would stay.

## Decision (orchestrator)

Eight tests go into the PR as their own commit, in `test-spec-298-state.R` with the helpers they need: S1, S3, S8, S9, S13, S22, and also S20 and S21. Those two work the values out by hand, where the worker's tests compare with code that shares the same conversions, and they stay when the adapter goes (#309). S26 is a mistake in the test and is dropped. The worker adds them in the fix round after the review.
