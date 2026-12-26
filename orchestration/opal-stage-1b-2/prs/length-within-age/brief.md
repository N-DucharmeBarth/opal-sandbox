# Brief: selectivity at length keeps its curve within an age (ENGINE-SPEC R58)

Decided by the user 2026-12-26: in stage 1b, default preset only. Issue text: `../../issue-draft-02-length-within-age.md`
(no number yet; write "(new issue)"). Background: `../../iccat-review/README.md`. Base: `300-likelihoods` 3db7469e plus the
spec commit on `tmp-length-within-age`. The branch gets its final name when the issue has a number.

Read first: `dev/ENGINE-SPEC.md` R58, sections 3.3, 3.4, 5, 6 (R30, R32), 9 table (R49), R50, R51; `.github/CONTRIBUTING.md` (readability,
numerical changes); `R/engine-*.R`; `iccat-review/prototype.patch` (it proves the idea; do not copy its shape).

## Code (worker 1, `/home/user/opal-lwa`)
1. `options$length_within_age` by preset, next to `penalty_reads`.
2. Curves: selected weight at age and the curve at length, once per version, key and length-weight version (R15). Only what is used.
   The scaling to a given weight at age, and the case without a length-weight relationship, as R58 says.
3. Removal: `selected_weight` in place of `weight`; returns `available` and `catch` too; the walk's check covers them. The numeric pass takes
   the catch from there.
4. Walk: snapshots, index in weight and accumulators as R58. Composition prediction: the curve multiplies before rebinning; also with several partitions,
   with a constant key, and where two accumulators of one biology differ in kind. Residuals and simulation use the same function: check them.
5. "average" gives the same objective and gradient as before the change (1e-12 relative, all bundled models); tape no larger under "average".
6. The cap and its penalty stay on the rate at age. No change to the 0.2.0 engine, exported functions or NEWS (NEWS text goes in `pr-draft.md`).
   `setup` messages come with #301.
7. Tests: unit tests of each new piece; existing tests that compare the default preset with 0.2.0 set `"average"` explicitly, and say why. List each one you change.
   Never skip, loosen or delete a test.
8. Measure tape size, gradient time (one process at a time, 5 repeats) and peak memory, old against new, for `opakapaka`, `opal_baseline`, `io_yft`, `wcpo_bet`.

## Hand-worked tests (worker 2, `/home/user/opal-lwa-tests`)
Written from the spec only: do not look at worker 1's worktree, at the prototype or at the code of the engine beyond the interfaces that existing
`helper-spec-299.R` and `helper-spec-300.R` use. One file `test-spec-length-within-age.R` (and a helper if needed), numbers worked out in the test in plain R with loops:
three ages, four lengths, two fleets (one at length, one at age), catch in weight and in numbers, a survey index in weight, length and weight compositions, a catch-weighted
sample over two pulses, a survey snapshot, two partitions with different keys, estimated growth (gradient against finite differences), weight given at age / at length / by the
relationship. Properties: all fish of an age in one bin gives equal results under both values; a flat curve gives equal results; selectivity at age does not change; totals agree.
Doubts about the spec are reported, not decided.

## Rules
* `NOT_CRAN=true` for every test run; `rt.R` in the scratch folder does it. `OMP_NUM_THREADS=1`. At most two heavy R processes each; commands of about a minute, split.
* Own library folders: `/opt/liblwa`, `/opt/liblwat`. Commit locally, do not push. No model names in commits or files; commit lines as in the last commit.
* Plain words, short code, comments say why. Final report in at most 25 lines: what was done, what was measured, tests changed, what is unsure.
