# opal with RTMB 3.0 and TMB 1.9.27: brief for a trial

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. **A test and a report: opal is not changed, no pull request.**

**Question.** opal's `renv.lock` has RTMB 2.0 and TMB 1.9.25. According to our list, CRAN has RTMB 3.0 and TMB 1.9.27, which new users get, because `DESCRIPTION` only asks for `RTMB (>= 2.0)`. Does opal work with them, and are the numbers the same? For two versions: the release **0.2.4** (`upstream/main`, tag v0.2.4) and **`upstream/dev`** (07db2d71 now).

**First check the versions themselves** (the repositories or their CRAN mirrors on GitHub: `cran/RTMB`, `cran/TMB`), and read their NEWS and the difference in their code since the locked versions. List what can touch opal: AD types and operators, `OBS()`/`simulate()`, `oneStepPredict()`, `MakeADFun()` arguments, the inner optimisation, the sparse Hessian and its memory, the text of the trace that opal reads (`R/engine-predict.R`), `dtruncnorm`-like and matrix exponential functions, `TapeConfig()`.

**Then run, old against new, on the same machine and the same compiler:**
1. the whole test suite of each opal version (each file in its own process, side by side), the extended tests of `dev` (`OPAL_EXTENDED_TESTS=true`). For every failure or new warning: cause, whether opal or the test is wrong, and what a user would see;
2. objective, gradient, report and fits of Opakapaka, `io_yft`, `opal_baseline` and `wcpo_bet`: how large are the differences, and do estimates and standard errors agree;
3. a small model with random effects, `opal_osa()` with and without them, `simulate()`, a short MCMC run if its package installs;
4. saved fits: read and rebuilt across the two versions (checksums, messages);
5. time and memory of making a tape, of a gradient and of the Hessian on `io_yft`, alternating, at least three times.

**Answer in `results.md`, short, with the answer first:** (a) does 0.2.4 give a user with the new packages wrong numbers, an error or only noise: this decides whether a maintenance release 0.2.5 is needed; (b) what `dev` needs, as a list of small changes with place and size; (c) whether to raise the versions in `renv.lock`, now or later, with gains and risks; (d) what you did not test. Report wrong numbers to me at once.

**Rules.** Keep the installed library `/opt/renv46` as it is; install the new versions into a library of their own, from source as `shared/setup/install-from-mirrors.R` does (CRAN itself is blocked), and check in each run which versions are loaded. Packages that link against TMB or RTMB have to be built again beside them. Read opal by git (`upstream`: `https://github.com/N-DucharmeBarth-NOAA/opal`, read only; nothing is ever written there, and no issue or message to the authors of TMB). Nothing is pushed to the fork.
Sandbox: your own branch `claude/opal-rtmb-3-trial`, files only in this folder; commit and push often, no large files. Read the sandbox's `CLAUDE.md` first (R set-up).
At the end send me at most 12 lines (`send_message`), and keep the session for questions. No model names in files or commits, apart from the attribution lines that your own instructions give. No personal data of the user to any outside service.
