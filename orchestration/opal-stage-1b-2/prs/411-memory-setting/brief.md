# #411: a setting to switch the compression of the Hessian off, on the new engine

**Decided by the project lead, 2026-12-31: with random effects the new engine always saves memory (TMB's `tmbad.sparse_hessian_compress`), with a setting to switch it off.** Numbers: `../301-last-part/notes.md` and `../../OPEN-ITEMS.md`.

For the worker of the last part of #301, after the import pull request; a small one of its own, base `301-profiles-grid-mcmc` (f45de1b1) or `dev` once that is merged.

* It is a choice of computing, not of the model: not in the configuration, not in the identity of an object, no other key of a checkpoint. Numbers agree to rounding (at most about 1e-14); say so in the help.
* Where a user gives it: propose one place that holds for build, fit, multistart, grid, MCMC with `laplace = TRUE` (also in the processes of chains) and after `opal_read()`. Look at `control` and `makeadfun_args` of `opal_obj()` / `opal_update()` first, and at an R option; choose the one that is hardest to lose, name it in plain words.
* The help says when it is worth it: a small model and a long run; about five times the memory for each process; the rule of thumb (about 250 bytes for each operation of the tape and random effect), given for the user's own model if it is cheap: a message when it is switched off and the estimate is above some GB.
* The setting of the session is put back, also after an error.
* **Today's engine (user, 2026-12-31): stays as it is, with only a clearer message** when memory runs out: which setting helps (`TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")` before the build), or the new engine. Its results stay the same to the last bit. With that #411 closes.
* Tests: both ways give the same objective, gradient and fit; the option is really on or off during the taping, in the processes too; nothing changes by default. NEWS.
