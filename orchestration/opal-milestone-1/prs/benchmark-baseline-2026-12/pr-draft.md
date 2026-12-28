# Benchmark baseline measured again at the end of stage 1a

The memory and instruction baselines were from 3 December (opal 0.1.5) and partly later. They are now all from one hosted run on `dev` ca85ff29 ([51818380145](https://github.com/N-DucharmeBarth-NOAA/opal/actions/runs/51818380145)), so the gates compare with today's code. No code changes.

| | Compared with the old baseline |
|---|---|
| Instruction counts | 0.999 to 1.004 |
| Tape sizes; evaluations of the Opakapaka and IO YFT fits | the same |
| Memory allocated, `opaka_setup` | 14.60 to 12.61 MB (0.864) |
| Memory allocated, `io_yft_setup` / `io_yft_config` | 0.74 / 0.40 |
| Memory allocated, other cases | 1.04 at most |
| Peak memory (RSS) | 0.82 to 1.10 |

* **`bet_fit`** has more evaluations (43 to 60) and takes longer, because it measures a real fit since #400.
* **`io_yft_makeadfun`** took 18.8 s instead of 11.9 s. That is the runner, not opal: on one machine opal 0.1.5 and `dev` were timed in turn, twice each, and both take 13 to 17 s. Committed times are reference values, not gates.
* **The gate on `opaka_setup`** now starts from 12.61 MB. With the old baseline, setup could have grown by 27% before the gate noticed.

Made with `dev/combine-benchmark-baseline.R` from the two artifacts of the run. CONTRIBUTING has a paragraph on the refresh. `_test-times.csv` is not part of this.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (not run: only a baseline file and CONTRIBUTING change; the benchmark tests pass, 401 checks)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
