# Prototype 3: continuous F (Baranov) under MCMC

Sandbox-only research (follow-up to D4; `../../decisions-overview.md`,
"Baranov and MCMC"). Worker: `Worker: opal milestone 1; Baranov MCMC test`.

## Question

Does continuous F solved with a fixed number of Newton steps behave well
under NUTS, compared with Pope pulses? Where does it break?

## Engine

Use the timing-catch prototype's engine (`engine.R`, `common.R`) from
sandbox branch `claude/opal-milestone-1-timing-prototype` (still being
worked on by another worker: copy the files at its current head into this
folder, record the commit, never push to that branch). Shark-like
configuration, 2 sexes (flat F, state-only S0). Catch methods: Baranov with
k = 3 Newton steps (and k = 2, 6 as checks), Pope with 1 and 4 pulses per
step.

## Tests

1. Newton stress: catch x1, x1.5, x2, x3 and a near-depletion case; max
   relative catch residual after k steps; non-finite values; the gradient
   of the truncated iteration versus the converged (k = 25) gradient.
2. Residual map: evaluate the Baranov model at points drawn widely around
   the mode (e.g. multivariate normal from the inverse Hessian scaled x3,
   and prior-like uniform draws within bounds); fraction of points with
   catch residual > 1e-6, > 1e-3, non-finite objective.
3. NUTS: `SparseNUTS::sample_snuts()` (installed by
   `shared/setup/install-r-opal.sh` with opal's renv.lock), same seeds,
   chains, warm-up and iterations for each catch method (e.g. 4 chains x
   (500 warm-up + 500)), fit to the same simulated data. Report divergences,
   max treedepth hits, R-hat and ESS of key quantities (SSB terminal,
   depletion, R0, a selectivity parameter), time per effective sample, and
   the Newton residual at every saved draw and (if retrievable) at warm-up
   points. Compare posteriors of SSB and depletion between methods.
4. If Baranov shows problems: try one mitigation (e.g. a smooth cap on F
   or more Newton steps) and report its effect.

## Deliverables

In `orchestration/opal-milestone-1/prototypes/baranov-mcmc/`: scripts,
`results.csv`, `report.md` (setup, the four tests, conclusions for the
catch-method defaults and MCMC guidance; 1-2 pages plus tables). Push to
branch `claude/opal-milestone-1-baranov-mcmc`. One message to the
orchestrator when done or blocked.

## 5. Estimated F and NUTS mitigations (orchestrator addition, 2026-12-10, user request)

A. Estimated F (SS3 F_method 2 style): F by fleet and step as parameters,
catch fitted with a lognormal likelihood (CV 0.05, check at 0.01), no
iterative solve. Include it in tests 1-3 alongside Baranov k = 3 and Pope.

B. Mitigations for NUTS (the user's experience: these work well), applied
where they fit and compared against the plain form:

1. Non-centred parametrisation: log F[f, t] = log Fbar[f] + sigma_F z[f, t],
   z ~ N(0, 1) (and the same for recruitment deviations, rdev = sigma_R z),
   versus the centred form.
2. All parameters on a similar scale (order 1): rescale / standardise
   parameters (e.g. centred and scaled by a prior or Hessian-based scale).
3. No implicit hard bounds in the parametrisation (no posfun-style caps,
   logit-to-bounds or clamps); for Baranov and Pope report how the current
   caps behave and test a version without the hard cap where possible.

Report per variant: divergences, treedepth hits, R-hat, ESS, time per ESS,
posterior SSB / depletion versus the other methods. Same seeds, chains and
iterations across variants (cut iterations equally for all if run time
grows too large, and say so). Include in `report.md` and the final message.
