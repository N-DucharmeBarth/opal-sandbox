# Engine-options review for random effects and MCMC at io-yft size (brief, 2026-12-18)

The overnight #340 Part A measurement run on io-yft (opal dev 361e3e9) is done. The project lead wants an independent review of what it means before any decision on opal's estimation back end. You did not run the measurements. Form your own view from the data and the code.

## Read
* The measurements: sandbox branch `claude/opal-milestone-1-io-yft-re-mcmc`, folder `orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/` (`results.md`, `scripts/`, `output/` with the fits, draws, cost and component measurements, and figures). Check the numbers in results.md against the RDS files before relying on them; report any that do not match.
* opal's engine code (fork N-DucharmeBarth/opal at dev 361e3e9, or upstream N-DucharmeBarth-NOAA/opal dev): `R/dynamics.R`, `R/likelihoods.R`, `R/selectivity.R`, `R/growth.R`, `R/opal-object.R`, `R/opal-fit.R`, `R/opal-mcmc.R`, and `dev/DESIGN.md` (§2 principles, especially readability of the engine; §5-7).
* Two earlier notes by the project lead, as priors to test against the measurements (not conclusions): `backend-feasibility-2026-12.md` (RTMB vs Julia vs Rust; written against v0.1.5, nothing benchmarked) and `lanczos-note-2026-10.md` (lanczosRTMB and the Hessian-tape memory problem), both in the prototype folder on the orchestrator branch `claude/opal-milestone-1-orchestrator`.

## Questions
1. Random effects. What drives the cost of the Laplace fit (inner Newton steps, Hessian evaluation, the outer gradient)? Which changes would bring a full fit from defaults to minutes, and which are settings, parameterisation, RTMB/TMB options, or engine code? Is the 99%-dense random-effect Hessian intrinsic to the model, and what follows from that (sparse vs dense machinery, compression, Lanczos-type methods)?
2. MCMC. What explains the R-hat and divergences on the selectivity parameters, and what would fix them (reparameterisation, bounds, priors, metric, step size, adapt_delta)? What should opal's default MCMC settings be for full-size models?
3. The tape. Where do tape size and taping time go (the length-composition likelihood, element-wise assignment in the dynamics)? Which optimisations are worth it, at what cost to readability, with estimates of the gain? Treat readability as a real cost (DESIGN §2).
4. Scale. Given these numbers, how do the costs extrapolate to stage 1b's dimensions (several regions with movement, length partitions, region x step recruitment deviations, 2D selectivity deviations: thousands to tens of thousands of coupled random effects)? Where would RTMB/TMB stop being adequate, if anywhere?
5. Back end. Does any of this change the earlier notes' conclusions (stay on RTMB; measure first)? If a back-end change could become necessary, what evidence would show it, and what is the cheapest experiment that would produce that evidence?

Run small experiments where they settle a question cheaply (for example a single gradient on a vectorised variant of a hot loop, or one Hessian evaluation dense vs sparse). Stay within about 3 hours; do not refit the full Laplace model (79 min warm). Local engine copies only; never push to opal.

## Output
`engine-review.md` in the same folder, on sandbox branch `claude/opal-milestone-1-engine-review`:
* a summary of 10 lines or fewer for assessment scientists;
* findings per question, each marked measured (by you or the run, with the source) or estimated;
* a ranked list of changes (what, expected gain, cost to readability and effort, which stage: 1a follow-up, #340 Part A, 1b engine);
* what would change your view.
Then send the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) one message with the summary. Never quote external text. Then stay idle.

R set-up: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1`, then CLAUDE.md's exports, R with `--no-init-file`.
