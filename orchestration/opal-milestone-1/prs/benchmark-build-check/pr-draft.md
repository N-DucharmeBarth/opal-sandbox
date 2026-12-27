# Benchmarks: time the build of a model on pull requests, and compare refreshes on one runner

No change in `R/`.

* **The timing check of a pull request now also builds the Opakapaka model** (`opaka_makeadfun`): ten builds in each of five rounds, the old and the new code in turn on the same runner. It adds about 1.5 minutes.
* **Yellowfin is left out for now.** Its build takes 12 to 19 s on GitHub's runners. With one build per round it added 6 to 7 minutes and did not catch a build made about 20% slower on purpose. On the new engine it builds in seconds, so it can be added with #301.
* **A baseline refresh is dispatched with `base_ref`**, the commit of the baseline that it replaces, so that both versions are timed on one runner. The last refresh showed the yellowfin build 58% slower, which was only the machine. CONTRIBUTING has the command.

What it can and cannot see, tried on a noisy machine: equal code passed in both of two runs; a build 28% slower failed in one of two. So it catches large slowdowns. The `memory` job already gates what grows with the work of a build, for all three models, at 10% and without noise: allocation and tape size.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (not run: only the benchmark harness, its test and CONTRIBUTING change; the benchmark tests pass, 401 checks)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
