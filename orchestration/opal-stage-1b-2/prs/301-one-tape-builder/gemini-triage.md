# Gemini review of #301, first part (03ba3807): what was done

No finding in the code: the three tapes are identical before and after. Three gaps in the tests, all right; fixed on `tmp-301a-gemini` (60861490). Three mutations (random effects of a phase, `silent`, fixed deviations) each fail a test now.

For #301 B1 (design questions): `random = character()` costs a second tape that is never used (Gemini: 0.56 s against 0.35 s to build Opakapaka); normalise it in `.opal_make_tape()`. The recruitment bias adjustment (R9, R35) needs to know the tape's purpose: an argument `purpose` in place of flags.
