# Triage of the Opus pre-PR review, #369 (80fb4402), 2026-12-22

| Finding | Ruling | Action |
| --- | --- | --- |
| 1, blocking: `opal_setup()` stops on an import without `lf_n_fi` and `lf_n_int_fi` | accept | the engine's own fallback (`split(lf_n, lf_fishery)`); where the fields needed are missing or do not fit together, no message instead of an error. Test with such a list, for lengths and weights |
| 2: the weight is not estimated in every model | accept | the message says how, only where theta is fixed: in a configuration `parameter_values(cfg, "length_comp_theta", estimate = TRUE)` (weight: its own name); for a direct call, that `log_lf_tau` / `log_wf_tau` must not be fixed by the map |
| 3: the multinomial call does not run as printed | accept | with the component; tests run each printed call |
| 4: "combine length bins" | accept | the bins of the composition data |
| nit: "too narrow" not true of every fleet | accept | "can be too narrow" |
| nit: five pieces of code no test needs | accept | a test for each, or remove the piece |
| nit: `1e+05` | accept | plain numbers |
| nit: switch set by hand, then `opal_obj()` | no change | not a documented route |
| nit: reconciliation file | done | line added |
| nit: suite and check | done / at the final head | suite at 80fb4402: 14061 passed, 0 failed, 21 skipped |
| 5% limit | for the user | evidence sent to the parent; not changed |
| Port to 0.2.4 | noted | `release/port-notes.md` |

## Fix check at 15c67344

| Finding | Ruling |
| --- | --- |
| A: the direct-call advice also frees theta of fisheries without samples (singular Hessian) | accept: estimate it for the fisheries with samples only |
| B: theta fixed and shared with a fleet not named: the printed call stops with a clear error | no change of code (rare); the comment and PR text no longer claim that every call always runs |
| C: two pieces without a test | accept |
| D, E: "in model bins"; "is too narrow" | accept |
| F: printed calls do not assign | accept: `cfg <- ...` |
| Shorter form of the list | accept |
