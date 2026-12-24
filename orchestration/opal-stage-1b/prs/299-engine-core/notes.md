# Notes: #299, engine core and cap

Branch `299-engine-core` (fork), five commits on 9d7311a5. Design: `design.md` (section 12 holds the answers to its review). Head and checks: `pr-draft.md`.

## For the user

1. **An unfished stock and B0, when the youngest age class spawns** (`design.md`, section 12). Its spawning output counts in B0, but the walk never counts it, so an unfished stock settles below B0. In the bundled models f[1] is at most 6e-7. **A (recommended):** under the default preset the youngest class is left out of B0 as well; the legacy preset keeps the rule of 0.2.0. B: the rule of 0.2.0 under both presets, with a setup message when the stock moves by more than 0.1%. Built until the decision: the rule of 0.2.0 under both presets.

## Settled while building

* **Commit order:** removal and cap come before the walk, so that each commit passes its tests alone.
* **`R/engine-removal.R`** is a third new file; the design had its functions in `R/engine-walk.R`.
* **Legacy initial F of 1e-8** stands in `constants$log_init_F_f`; `initial_removals$source` says where a row's value is. The rows for fleets without a parameter come last.
* **Checks below setup:** a biology row that does not cover all partitions ("internal: ..."), and fewer than two age classes (`opal_setup_setting`). `opal_setup()` did not refuse one age class when the tables were edited by hand.
* **A fault of #298 in the first commit:** `.opal_engine_version_at()` returned one NA for no targets or steps, so a table without rows got a column of length 1.
* **`.opal_growth_curve()` stays**, and still calls `get_growth()`. The engine's functions take values on the log scale, and the round trip would change start values of the default preset in their last digits. It goes with `get_growth()` (#309). A growth form from a user's script needs it before that (#384).
* **ENGINE-SPEC:** new sentences for the tables, for R15 (functions of forms, start values of a new form; #384) and for R22 (a state in, a state out), and a row in 13.2 (one factor per event cuts the catch of every area; stage 11b). CONFIG-SPEC: the `initial_state()` row.
* **Ties for the largest harvest rate:** tape and central differences agree when the tied ages belong to one fleet. Where a second fleet touches some of the tied ages there is a kink, and only finite values are tested.

## Equality with 0.2.0

Largest relative difference at the start values / with every parameter changed. Unfished numbers and spawning output, R0, alpha, beta, M, spawning potential and the initial penalty are identical in all four; the cap is exactly 1.

| | Numbers at age | Spawning output | Harvest rate at age | Index quantity | Composition numbers |
|---|---|---|---|---|---|
| Opakapaka | below 6e-15 in every quantity | | | | |
| `io_yft` | 3.9e-14 / 2.1e-14 | 1.9e-14 / 9.4e-15 | 6.2e-15 / 2.7e-15 | 2.2e-16 | 2.5e-14 / 1.4e-14 |
| `opal_baseline` | 3.0e-14 / 2.8e-14 | 1.2e-14 / 1.0e-14 | 7.6e-15 | 8.4e-15 | 2.8e-14 |
| `wcpo_bet` | 5.0e-14 / 5.1e-14 | 2.4e-14 | 1.1e-14 | 1.7e-14 | 9.4e-16 |

Catch in `io_yft`: 4.3e-16. A single number is the larger of the two points. These were measured before the last changes to the test helpers; the tests now hold every quantity to 1e-12 at both points.

**Gradient** of the scalar of `design.md` section 6, every parameter free, worst element, relative to that element, start / changed: Opakapaka 1.2e-14 / 6.2e-15; `io_yft` 8.2e-14 / 3.8e-13; `opal_baseline` 1.2e-12 (`log_k`) / 6.0e-14; `wcpo_bet` 2.0e-13 / 2.1e-13. The tests ask 1e-10, with no floor.

**Whole objective** (the new engine's records in the likelihood code of 0.2.0): equal to 2e-12 in absolute value. Its gradient at the start values differs by at most 8e-12 of the largest element. By element the worst on `opal_baseline` is 5e-8, in elements that are nearly 0 there: the start is almost an optimum (largest element 0.13), and the absolute differences are 1e-14 or less. With every parameter changed it is 3e-14.

## Tape, time, memory (Q3)

Being measured; to follow.

## Do the tests notice errors?

23 errors, put into the walk (16) and the removal (7) one at a time. The hand-calculation tests alone found 21. The two they missed: catch at age of a second removal replacing that of the first, and a snapshot with the wrong fleet's selectivity. Both now have a check, and both are found.

## For other issues

* **#300:** `.opal_engine_object()` takes an objective that calls `.opal_engine()` itself, so that the density of the deviations can come first. The engine returns `vulnerable` with the 1e-6 of 0.2.0.
* **#301:** `.opal_catch_not_taken()` makes the table for the message of R53.
* **#310:** `.opal_walk()` starts from any state, and returns one.
