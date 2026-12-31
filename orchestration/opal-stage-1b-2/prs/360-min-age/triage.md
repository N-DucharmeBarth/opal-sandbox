# Rulings on the review of #360 with #435 (538fe5f5), 2026-12-31

Nothing blocking. The numbers agree with Stock Synthesis (Opakapaka 6.0 cm and 16.389 per recruit, swordfish 104.2192); existing models do not change.

| Finding | Ruling |
| --- | --- |
| S1 negative SD of length at age with "cv" when a class lies below `A1` | Fix: an SD that is not above 0 at the starting values is an error of `opal_setup()` under the default preset, a warning under the legacy preset (imports run today). The text names `growth_variability = "sd"` and the classes |
| S2 import whose `min_age` is edited afterwards | Fix: the message whenever labels and growth start at different ages |
| S3 draft wrong in two places | Fix |
| S4 K multipliers in the default fecundity | One test entry |
| D1 hold the CV below `A1` and above `A2`, as "sd" does and as Stock Synthesis | **Decided 2026-12-31: yes** (end of this file). First the numbers: for the bundled models and the case studies of this sandbox, does a class lie outside `A1` and `A2`, and what would change in SD, B0, depletion and objective, at the same parameters and after a refit? Script and a table of at most ten lines |
| D2 `init_from()` does not compare reference ages | A message in `init_from()`, with a configuration on both sides, when growth values go between other reference ages. Small; part of this pull request because #433 needs it |
| D3 no verb restores the default fecundity | `parameter_values(cfg, "fecundity", init = NA)` restores it, if it is a few lines; else the table edit stays in the help |
| Nits and cuts | Yes, where nothing is lost |

## D1, measured by the worker (2026-12-31)

Bundled models, `io-yft`, `epo-bet`, `swpo-alb`, `wcpo-bet`: no change. Swordfish O2b: B0 and depletion change by less than 0.002%. Blue shark O2 (CV 0.278 and 0.101, 5 classes outside): B0 -0.15%, depletion the same. Asked the project lead: hold the CV outside the reference ages under the default preset (recommended), legacy preset as it is.

## Check of the fixes at e78e57ae (2026-12-31)

All done; F1 (advice that must be followed once only) and F2 (mean length of 0 or below named first): fix, with the one-line nits. Then the answer on the CV of length, whole suite, Gemini.

**Decided by the project lead, 2026-12-31: the CV of length is held at the value of the nearest reference age outside `A1` and `A2`, under the default preset.** The legacy preset keeps the straight line, with the warning. Built in the pull request of #360, as a commit of its own, with "Changes model output" ticked and the measured numbers. ENGINE-SPEC 13.2 (row on the negative SD) and CONFIG-SPEC: "decided 2026-12-31".

## Third look, at 3913e371 (2026-12-31)

The rule is right. G1 (K multipliers and `growth_cv_hold`: the two engines differ), G2, G3, G4 and the nits: fix as proposed. I read that change myself, then Gemini.
