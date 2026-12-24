# Benchmarks: make `bet_fit` measure a fit

## What this changes

The benchmark case `bet_fit` started from the bundled bigeye parameters, which
are the SC22 estimates, so the fit did not change the objective (4087.16 before
and after) and measured no fit.

It now uses `benchmark_fit_bounded()`:

- the start is `par + 0.1 * sin(i)` for element `i`, clipped to the bounds: the
  same on every run, with no random numbers (objective 4160.3);
- `nlminb()` stops after 40 iterations (objective 4088.0 here);
- a run that stops earlier, or ends with a non-finite objective or gradient,
  is an error.

`opaka_fit` and `io_yft_fit_evals` are unchanged. No change to the package: only
the test helper, its tests and CONTRIBUTING.

Cost (measured in a cloud container, not on a hosted runner):

| | `bet_fit` before | after |
| --- | --- | --- |
| iterations, `fn`, `gr` | 23, 43, 26 | 40, 60, 41 |
| median time of one fit | 1.8-2.2 s | 2.4 s |
| one child process (mostly tape building) | 39-43 s | 42-48 s |

- PR smoke `timing-ab`: nothing, `bet_fit` is not in it.
- PR `memory` job: a few seconds.
- Full `timing-ab` (weekly, and a dispatch's default): about 1 minute over its
  20 `bet_fit` child runs.
- `instructions` job: nothing, `bet_fit` is not an instruction case.
- Peak RSS and tape sizes are unchanged.

The committed baseline still holds the old `bet_fit` rows. Its counts, time and
fit allocations are recorded and not gated against the baseline, so the PR does
not need the refresh to pass; the refresh replaces them.

NEWS: none (benchmark harness only).

## Numerical impact

Numerically inert: no package code changes.

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (not run: test helper, tests and CONTRIBUTING only; `test-benchmark-models.R` and `test-performance-gates.R` pass)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JTvPMKTm4Zuyi2Fb7
