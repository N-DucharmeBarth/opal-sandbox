# npo-bsh notes (sandbox #17, PR 4)

* Base `origin/claude/sandbox-17-env` (PR #23, not on `main` at the time of the final push).
* Refit: `NPO_BSH_REFIT=true Rscript --no-init-file case-studies/npo-bsh/scripts/03-convert-fit-npo-bsh-opal.r` (R 4.6.2, opal `02a0ad2`, `OPAL_SHA` set); ~2 min.
* `opal_check()` fails for O1 and O2 before and after (not converged); O1-noLF, O1-mid pass. diagnostics$optimisation is empty because the script attaches its polished optimum with `opal_attach_fit()`; timings are the script's own.
* Script 03 never `opal_read()`s: it `readRDS()`s its fits. `check_opal_contract()` is applied to those.
* Old cache copy used for the comparison was the committed one (opal 0.1.2).
* O2: nlminb stops in ~8 s with objective 1444.60 (old 1442.48); multistart in script 03 (8 jittered starts) gives 1423.0-1444.6; best start not adopted (judgement left to the orchestrator).
