# One way to run opal's slow functions in parallel

For after stage 1b. Several functions of opal repeat independent fits or chains, and today each goes its own way:

| Function | What it repeats | Today |
| --- | --- | --- |
| `opal_mcmc()` | chains | In parallel by default (4 chains, `cores = 4`), each in an R process of its own. The sampler starts these with the packages callr and future |
| `opal_grid_mcmc()` | members, each with chains | Members one after another, the chains of each in parallel |
| `opal_multistart()` | fits from other starts | One after another |
| `opal_profile()` | a fit for each value | One after another |
| `opal_grid()` | a fit for each member | One after another |
| `opal_osa()` with random effects | residuals | One after another |

callr and future are optional for now (decided 2026-12-31, #301): without them `opal_mcmc()` stops before sampling and says what to install, or to use `cores = 1`. This issue settles it for all functions together.

**To work out**

* **One argument for all**, for example `cores = 1` by default, with the same meaning everywhere. Should MCMC keep four cores as its default?
* **Which packages** do the work, for example base R's parallel, or future, and whether they are installed with opal or stay optional. The sampler needs callr and future in either case.
* **Windows, Mac and Linux.** A process on Windows starts empty and has to load the same opal. `opal_mcmc()` checks already that it is the one in use.
* **Same results for any number of cores**: seeds, the order of results, messages and errors. A fit that fails does not cost the others.
* **Profiles** start each value from the one before it. Two sides of the fit can run side by side, but more would change where fits start.
* **Memory.** With random effects each process needs its own, up to several GB. opal could say how much before it starts, and never use more cores than asked for.
* **No parallel runs within parallel runs**, for example chains within the members of a grid. `cores` counts all processes.
* **Other settings of the session** reach the processes: options such as `opal.save_memory`, a user's own forms, threads of the matrix library.

**Done when**

* Gains are measured on Windows and Linux for a small and a large model, with the cost of starting the processes, before anything is built.
* The functions above share one argument, one help section and one set of tests, or the issue says why one of them stays as it is.
* One and several cores give the same results, to the last bit where the fits are the same.
