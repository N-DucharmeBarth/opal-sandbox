Part of milestone "Stage 1b: new engine" (dev/DESIGN.md invariant 4; decision #{{B1}}).

## Goal

A reference harness that compares the new engine with opal 0.2.1 run from a separate R library, so equality tests keep a live 0.2.0 reference after the 0.2.0 engine is removed from the package (#{{N3}}).

## Scope

* A helper (in `tests/testthat/helper-*.R` and `dev/`) that installs or finds opal 0.2.1 (tag `v0.2.1`) in its own library and evaluates a bundled model there in a child R process: objective, gradient, report, fitted estimates at given parameter vectors.
* The same mechanism `benchmark.yaml`'s timing A/B uses for its BASE library (`OPAL_BENCHMARK_HEAD_LIBRARY` and the base library), reused rather than duplicated.
* CI: a job (or a step of the existing check) that runs the reference comparisons on the bundled models; skipped on CRAN and when the reference library cannot be built, with a message.
* Stored reference values (objective, gradient and key report quantities at the start values and a perturbed vector, per bundled model) as a fallback, written by a `dev/` script from 0.2.1.

## Acceptance

* The harness reproduces 0.2.1's objective and gradient bit for bit on the bundled models against the current package's 0.2.0 engine (before #{{N3}}).
* #{{E3}}, #{{E4}}, #{{N4}}-#{{N6}} use it for their equality tests.

## Dependencies

None in this milestone; before #{{E3}}'s equality tests and before #{{N3}}.

## Design note

Invariant 4 (the legacy preset reproduces 0.2.0 exactly: the check needs a reference); principle 2 (one mechanism with the benchmark harness).
