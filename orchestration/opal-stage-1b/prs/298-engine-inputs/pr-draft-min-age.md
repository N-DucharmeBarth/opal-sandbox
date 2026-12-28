# Text for the `min_age` fix (not part of the PR yet)

Branch `tmp-298-min-age` (28dbb6b5), one commit on `tmp-298-review-fixes` fb123e17. It changes the results of models that are wrong today, so it waits for the user's decision. If it is taken, these paragraphs replace or join those of `pr-draft.md`.

## What this changes

Replace "A bug in the 0.2.0 path, found here and not fixed" with this, in the list of what a user can notice:

* **K multipliers now act at the right ages when `min_age` is whole only but for rounding.** In computer arithmetic 5/12 divided by 1/12 is not exactly 5. opal then used the wrong multipliers or put them one age too low, without an error, or setup stopped because a parameter was "missing".
  * Affected were models with K multipliers, steps of 1, 2 or 4 months, and a `min_age` of certain numbers of steps, such as 5, 7 or 14. Annual, half-year and quarterly models were not, nor was the default `min_age` of one step.
  * `setting()` does not change `min_age`, so a model got there by an edit of `cfg$settings`, or as an imported 0.2.0 model that was then changed with a verb. The import alone was right.
  * Refit such models. No bundled model is one. The error is in no release.

Change "no model that ran before changes (but see reference ages below)" to "no model that ran before changes, except those with this error (and see reference ages below)".

## Checks

At 28dbb6b5, on Linux with R 4.6.2:

* **Full test suite with the extended tests:** 0 failures, 19,260 checks passed, the same four tests skipped. R CMD check: 0 errors, 0 warnings, the 2 old NOTEs.
* **Reference tests against opal 0.2.1:** all four models reproduce it. **Swordfish B7 and albacore M3:** the tables equal the 0.2.0 inputs to 1e-12.
* **Captures against e52c3cc4:** 9,965 of 9,966 identical; the other is the intended error for Opakapaka with cessation growth.
* **Affected models** (`compare/min-age-typed.R`, 256 small models: steps of 1, 2, 3, 4, 6 and 12 months, `min_age` typed in years or imported). Before the fix 18 ran with wrong multipliers or ages and 18 stopped with a "missing" parameter; now all 36 are right. The 194 that were right keep their objective and gradient exactly. The other 26 have multipliers outside the ages of growth and stop as before.
* **The 78 models of `compare/k-multipliers.R`**, with `min_age` as steps times `dt`: the objective of three changes (monthly, 7 or 14 steps), by 0.005 to 0.06.
* **Memory:** all 8 cases pass; `opaka_setup` allocates 5.4% more than the committed baseline (gate 10%).
* **Tests:** the four new ones (steps of 1, 2 and 4 months, and an imported model with `min_age` 7 changed with a verb) fail without the fix.

Not run: Windows, macOS, the timing cases and the vignettes.

## NEWS

> * K multipliers act at the right ages in models with steps of 1, 2 or 4 months whose `min_age` is a whole number of steps only but for rounding, such as 5/12 years with monthly steps. The wrong multipliers were used, or they acted one age too low. Refit such models (#298).

## Numerical impact

- [ ] No change to model output
- [x] Changes model output (described above)

Only models with the error above change. At the start values of small invented models with multipliers 0.6, 1.5 and 1.3, the objective (about 190 to 220) changes by 0.02 to 15. The reviewer's fits of such models (`review.md`) had B0 up to 18% too low and mean lengths up to 21 cm wrong. All other models keep their objective and gradient, to rounding: exactly, or within 2e-13 with selectivity at age, which reads `min_age`. Where `min_age` was off by rounding, `min_age` and `age_a` in the inputs change by about 1e-16 of their value.

## Checklist

- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded: no stored result changes; new tests cover steps of 1, 2 and 4 months and an imported model
