# CONTRIBUTING: how to compare times at a baseline refresh

Only `.github/CONTRIBUTING.md` changes.

* **A baseline refresh is dispatched with `base_ref`**, the commit of the baseline that it replaces, so that both versions are timed on one runner. The last refresh showed the yellowfin build 58% slower, which was only the machine. The command is there.
* **Why the build of a model is not timed on pull requests.** An earlier version of this pull request added the Opakapaka build to the timing check. On equal code it measured the new side as 12% faster in all five rounds (0.88, interval 0.865 to 0.888), so it could fail a pull request that changes nothing. It is taken out again. A build check can come with the new engine (#301), after several hosted runs on equal code. The `memory` job already gates allocation and tape size for all three models.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (not run: documentation only)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
