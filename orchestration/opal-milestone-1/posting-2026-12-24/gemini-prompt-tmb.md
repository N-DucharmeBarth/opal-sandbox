You are reviewing the draft of a bug report that will be posted publicly at https://github.com/kaskr/adcomp (the R package TMB). Check that every technical statement in it is true and that a TMB developer can reproduce it from the text alone. Report only: post nothing on GitHub, open no issue or comment, and change no file of mine.

Use R 4.6.2 with TMB 1.9.25 and RTMB 2.0, in a temporary library of your own if needed. On Windows, Rscript is usually not on the PATH; look in "C:\Program Files\R\R-4.6.2\bin" and "%LOCALAPPDATA%\Programs\R\R-4.6.2\bin". If you have other versions, say so in the report instead of using them silently.

Get the draft (Git Bash):
  gh api "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-24/issue-tmb.md?ref=claude/opal-milestone-1-orchestrator" -H "Accept: application/vnd.github.raw" > issue-tmb.md

The first line is the title of the issue.

Please check:
1. Run both examples exactly as printed, in a fresh R session, one after the other. Do you get the numbers in the comments (-0.0938557, -0.2821266, NaN; 1.57183, 1.547)? Is there really no warning or message in the wrong case? Compare the right values with your own calculation that does not use oneStepPredict() (for example the exact predictive distribution by numerical integration over the random effect), and say how much of any difference is the Laplace approximation.
2. Is the forced example fair? It adds 1e-9 * sqrt(y@x[2] - 8.5) inside the objective. Does it do what the text says, for the stated counts only, and does it leave the objective as good as unchanged elsewhere? Is there a simpler or more natural example?
3. Second example: does the walk really stop at 9 because the objective is not finite there, and why is it not finite? Is it a failure of the inner optimisation, a Hessian that is not positive definite, or something else? Is "its inner problem is awkward: two modes" the right reason, and is it fair to give this as a natural case?
4. The explanation: read tmbprofile() (evalAlongLine) and oneStepPredict() (oneStepGeneric) in TMB 1.9.25 and in the current master of kaskr/adcomp. Are the quoted lines there, word for word? Is it true that splinefun() drops the missing value, that the spline then extrapolates over that point, and that the range still includes it?
5. "RTMB uses a copy of the same function": true for RTMB 2.0? Would a repair in TMB reach RTMB users, or does RTMB need its own release?
6. The proposed warning: put it into a copy of the function and run it. Does it appear in both examples and in a continuous case, and change no residual? How often does it appear in ordinary, correct use (gamma, Poisson, binomial, with default and with sensible `range`)? Is a warning the best proposal, or is there a better small repair, for example one that tells the edge of the support from a failure?
7. Is this already reported or already repaired? Search the open and closed issues, the NEWS and the commits of kaskr/adcomp and kaskr/RTMB.
8. Is anything in the text stronger than its evidence, unclear, or missing (for example session information)? The sentence on 180 models cannot be checked from the text: should it stay?

Output: a markdown report. Findings ranked (must change before posting / should change / nit), each with what you ran and what you got, and the wording you suggest. Then what you checked and found correct, what you could not check, and your R and package versions. Do not rewrite the whole text; tone and flow are reviewed separately.
