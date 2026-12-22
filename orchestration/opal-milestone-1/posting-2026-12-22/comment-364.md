Correction to the measurements above, from the review of #296 (rerun on opal b69f483b).

The multinomial figures are right as measured but not for the reason given. 0.2.0 adds the constant `lf_addtocomp` to the observed proportions as well as the predicted ones, so no multinomial cell of the bundled models is exactly zero and none is skipped. The reduction came from the patch's simpler way of writing the density, on plain numbers.

| Model | Tape, lines | Patch on 0.2.0's data (no zero cells) | Patch, without the constant on the data |
| --- | --- | --- | --- |
| Opakapaka | 75,401 | -7.0% | -9.1% |
| IO yellowfin (bundled) | 954,475 | -13.8% | -27.8% |
| WCPO bigeye (`opal_baseline`) | 3,703,938 | -22.7% | -32.5% |

The Dirichlet-multinomial figures stand: its counts are integers, with true zeros (36,403 of 43,446 cells on IO yellowfin).

Decisions (2026-12-22), default preset:

* The multinomial and the Dirichlet keep the constant on the data as well as the predictions, because on the predictions alone it biases these fits. The multinomial therefore keeps every cell, and its saving is the one from the simpler density (-13.8% of the tape on IO yellowfin).
* The Dirichlet-multinomial has the constant on the predictions only, a documented difference from Stock Synthesis, so its empty cells are exactly zero and are skipped. It is also fitted to unrounded data; a cell is skipped when its count is exactly 0.
* The skip is a branch of the one likelihood function, used for fitting only. Simulation and residuals use every cell, from the same function; no separate full-likelihood build is needed.
