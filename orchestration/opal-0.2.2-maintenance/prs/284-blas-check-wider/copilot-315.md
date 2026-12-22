# PR 315 (#284) Copilot review 6363781299 on 388e01f: 2 inline comments (paraphrased)

| # | id | file:line | point |
|---|---|---|---|
| C1 | 4939878937 | R/opal-lifecycle.R:816 | The probe runs only after .opal_hessian_pd() returns. If chol() fails and the eigen() fallback raises a LAPACK error, the outer tryCatch returns empty metrics with no probe or advice. Catch factorisation errors around the Hessian test and keep the probe result in that failure record. |
| C2 | 4939878973 | R/opal-lifecycle.R:888 | An estimability factorisation error can trigger the probe while `positive` stays TRUE. Estimability errors do not affect `passes`, and the advice sits inside `if (!record$passes)`, so a converged fit can record BLAS faults with no diagnosis. Emit the BLAS warning whenever faults are found. |
