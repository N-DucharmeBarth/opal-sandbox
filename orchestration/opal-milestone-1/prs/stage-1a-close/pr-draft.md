# Close of stage 1a: status in DESIGN, test-time table

No change in `R/` and none in a test.

* **`dev/DESIGN.md`**: stage 1a is complete and out as the pre-release 0.2.9001; what of stage 1b is merged (#296 to #300, #307, #417); three rows of the timetable are marked as done.
* **`tests/testthat/_test-times.csv`**: measured in one hosted run on `dev` ae560b07 (run [52214486328](https://github.com/N-DucharmeBarth-NOAA/opal/actions/runs/52214486328)). The old table was from 23 December, with eleven rows from another machine and none for the tests of the new engine. The CI report now compares with today's times: 3,479 s in 172 files, before 3,064 s in 131 files.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (not run: a document and a table of times; the tests that read them pass, 90 checks)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
