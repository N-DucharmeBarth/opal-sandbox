# Benchmark of SS3 and opal: notes for the orchestrator

Files: `shared/benchmark/benchmark-ss3-opal.r` (runs, tables), `opal-worker.r` (one opal measurement per R process),
`README.md` (what is measured). `.gitignore` already admits all of them. Test output is only in the session scratchpad.

## Run
    Rscript --no-init-file shared/benchmark/benchmark-ss3-opal.r satl-alb
    Rscript --no-init-file shared/benchmark/benchmark-ss3-opal.r atl-bet

* Bigeye needs `model-files/ss3/08-catch-pulse` and `09-age-selectivity` with `Report.sso`: script 04 reads both. Until
  then `BENCHMARK_SS3_DIR=<bet-trial>`. Needs 4 GB free memory (checked before each run) and 8 GB of disk.
* `BENCHMARK_DIR=<folder>` lets a stopped run continue. Use a new folder when a model or setting changes.
* Look at `busy` first: above 1.3 cores something else was running. The script warns.

## Design
* O1's configuration: script 04 is parsed and its expressions before `o0 = get_report(...)` are evaluated; no copy of its
  code and no change to it. If `o0`, `get_cfg`, `get_report` or `cfgs[["O1"]]` are renamed the worker stops.
* SS3's times come from the moments at which it prints its evaluations, "Optimization completed" and the Hessian's
  progress; a line per evaluation is one objective and gradient. Report writing is therefore separate.
* opal's evaluations are noted by wrapping the functions given to `nlminb` (`trace()`, in the worker's memory only).
* Common start: SS3's estimates, all deviations 0, ln R0 and ln B0 plus ln(factor). Bigeye's estimated ln q (longline)
  minus ln(factor), because opal's q does not depend on B0.
* Standard errors start from each program's own solution, in a new process. SS3's is a run with minus one without Hessian.

## Not like for like
1. Tolerance: SS3 stops at gradient 1e-4, on its own bounded scale of the parameters; opal by relative change of the
   objective, twice, then Newton steps to 1e-8 on opal's scale. Rows for opal at 1e-4 (reached in the Newton steps in both
   stocks, so equal to the whole optimisation) and for both at 0.01 units from their final objective.
2. Albacore: opal's limit on the sum of the harvest rates (O1 against O1a in script 04) has no equal in SS3, so the optima
   differ (last SSB 2.6%, largest difference 3.2%). At SS3's solution opal's penalty is 70 units; without it opal's objective
   is equal to 0.2 at the two solutions (`opal_nll`). O1a would be closer, but needs a change to opal in memory.
3. Catchability: opal estimates all, SS3 solves albacore's five and bigeye's buoy index. SS3 estimates a forecast deviation.
4. SS3 differentiates far more derived quantities, with reference points, F and SPR of each year; opal four series.
   `settings$n_se` has the counts of values with standard errors, parameters included.
5. opal holds parameters on bounds when it inverts the Hessian, SS3 does not. SE of SSB agree in the last years, but in
   1956-58 of albacore opal's are 2.8 times SS3's. Not investigated; say so or look into it before the vignette compares SE.
6. opal's set-up includes two tapes (`opal_build()`, then again in `opal_fit()`). It is measured from a finished
   configuration; reading the data and building the configuration from SS3's output are not included. SS3 reads text files.
7. opal's total contains starting R and loading packages (own row). SS3's evaluation times contain its optimiser's work.
8. opal's peak memory of the fit includes `opal_fit()`'s checks, whose time has a row of its own. Its memory for the standard
   errors is that of a process which rebuilds the stored fit, not of one that also fitted.
9. SS3 with its default buffers. The page cache that holds its temporary files is not in its VmHWM.
10. SS3 is a compiled program tied to its input files; the evaluation in opal is a taped function. Neither uses more threads.

## Bigeye: SS3's standard errors
* While SS3 differentiates the derived quantities it reads a temporary file of 6.8 GB once per quantity (1,483 of them).
  With the file in the page cache a pass is some six times faster than from disk, so the free memory of the machine matters.
* Default: SS3 calculates the last two quarters only (`#_minyr_sdreport`), and the rest is estimated from the time per
  quantity. Tested on albacore (5 years against all): 3% too low. The vignette must call the bigeye value an estimate.
  `BENCHMARK_SE_YEARS=all BENCHMARK_REPS=1` measures it.
* **The same applies to the bridge's own Hessian runs of the quarterly steps (04-09)**: SS3 writes several GB per run at the
  same time in each of the four processes, also with `-gbs 1200000000`, if its record there is as long. Check disk and time.

## Tested (loaded machine, times not valid)
* Albacore: whole script with 2 replicates, both programs, identical solutions in each replicate.
* Bigeye trial copy: whole script with 1 replicate, factor 1.4, SS3 standard errors for the last quarter only. SS3 stopped at
  gradient 7e-4 there; at 1.2 it reaches 6e-5 and opal finds the same solution, so 1.2 is the default. The whole script was
  not run at 1.2. At 1 opal's first gradient is not finite. Check `reached_1e4` again with the final step 09.
