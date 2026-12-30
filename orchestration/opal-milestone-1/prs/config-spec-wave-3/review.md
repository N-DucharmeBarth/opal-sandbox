# Independent Claude review of PR 376 at a12da3fa (2026-12-22)

**Verdict on PR 376 (a12da3fa): not ready.** There is one blocking wording fix, then six should-fix items and some nits. All are text only. Line numbers are those of `dev/CONFIG-SPEC.md` at a12da3fa.

## Blocking

**B1. Section 10 item 9 (l. 2710-2715): "up to 0.0016" is not a maximum.**
I compared `sel_double_normal(x, p)` with `sel_double_normal(x/4, p)`, random parameters inside the 0.2.0 bounds (±7), 20,000 draws per case.

| Case | Largest difference |
|---|---|
| Ages 1:40 quarters, peak within 1 SD of mid-grid, half-widths ≥ 1.5 yr | 0.0018 |
| Ages 1:28, half-widths ≥ 1.0 yr | 0.0043 to 0.0046 |
| Ages 1:28, half-widths ≥ 0.38 yr | 0.012 |
| Peak near the last age | above 0.1, up to about 0.5 (extreme: the plateau end can fall below the peak) |

- One plain example: `p = c(0,-4,-2,-2,-7,-3)`, ages 1:28, half-widths 0.63 yr, gives 0.0047.
- The length claim holds: cm against mm is at most 1e-4 over the same wide draws, and 2e-8 at ordinary values.
- DESIGN §9 has the same problem ("up to 0.002"), and STATUS l. 880 gives 0.0016 as the basis of the user's decision. **The user should be told the corrected size.** The decision itself (leave the joiners until stage 5) is stated correctly.

Replacement: "…so an age-based curve differs between ages in quarters and ages in years: by about 0.002 for broad curves (0.0016 in the case first measured), 0.005 to 0.01 when a limb's half-width is under about a year, and more when the peak is close to the last age. Length-based curves are not affected in practice (below 1e-4 between cm and mm)."

## Should-fix

**S1. Section 9, l. 2387-2388: "Other warnings and errors of these functions have no id" is false.** On upstream/dev:
- `opal_fit()` also raises `start_not_finite` (`R/opal-object.R:586`) and `bounds_layout` (`R/opal-fit.R:140,161`). Both are already in this catalogue, sections 9.6 and 9.4.
- PR 374 (d032b966) adds `composition_no_catch` and the `bias_adjust_*` ids to `opal_fit()` and `opal_mcmc()`, so the sentence would become more wrong.

Replacement: "Ids these functions share with setup (`start_not_finite`, `bounds_layout`) are in sections 9.4 and 9.6. Their remaining warnings and errors have no id."

**S2. Section 9 table: `init_bias_adj_default` is missing.** It has been on upstream/dev since PR 370 (`R/lambdas.R:159`, called from `opal_check()`, `R/opal-lifecycle.R:890`). It is in no version of CONFIG-SPEC: not dev, 5908d4a2, d032b966 or 7169feab. This branch was cut before 370.

Add: "| `init_bias_adj_default` | M | `opal_check(scope = "fit")`, also as run by a fit: initial deviations are estimated and the data have no `init_bias_adj_a`, so 0 applies (#358); `opal_multistart()` gives it once |"

**S3. `attach_eval_error` row: wrong about what a caller of `opal_fit()` can catch.** In a random-effects fit of an `opal_obj`, the first failure is caught and retried. If the retry also fails, a plain `stop()` without a class is raised (`R/opal-lifecycle.R:192-206`). So this class normally does not reach the caller there. The exception is when the fitted modes are not finite, because then no retry is made.

Add to the row: "In `opal_fit()` with random effects the first failure is retried (`fit_attach_retry`); if the retry fails too, the error has no id."

**S4. "Decided changes for the new engine" (l. 2717-2739) reads as complete, but omits decisions of the same day.** Missing, from STATUS and DESIGN §9:
- The constant is in proportion units, and for the multinomial and Dirichlet it stays on both sides (#352). The Dirichlet-multinomial bullet alone suggests "predictions only" is general.
- Fixed recruitment deviations leave the penalty and tied ones count once, default preset (#361).
- A deviation fixed at 0 has b = 0; one fixed at another value keeps its b (#361). The present bullet gives only the random or sampled case.
- `share` stays valid across selectivity versions (#296).
- One function per likelihood; legacy simulation and residuals follow the new rules (#300, #309, #312).
- `get_f()` output (#311).

Either add them, or open with "The changes that affect this specification's tables; DESIGN.md section 9 has the full list". Even in that case, add the first three:
- "`add_to_comp` is added in proportion units, `(p + a) / (1 + n_bin * a)`, under the default preset. The multinomial and the Dirichlet keep it on both the observed and the predicted proportions (#352)."
- "Under the default preset a fixed recruitment deviation is left out of the penalty and tied ones count once (#361)."
- "…1 for deviations that are random effects or sampled, 0 for one fixed at 0; one fixed at another value keeps the adjustment it came with (#361)."

**S5. Appendix A, MCMC row (l. 2776): wrong stage, and it reads as current.** The appendix is "Engine notes for stage 1b", but MCMC without bounds comes after stage 1b (DESIGN §8.2 l. 862; ENGINE-SPEC 13.1). `opal_mcmc()` passes the bounds to the sampler today (`R/opal-mcmc.R`, `args$lower` and `args$upper`).

Replacement: "After stage 1b (#365, once the harvest-rate cap is in): no optimiser bounds, and a proper prior on every sampled parameter. Today `opal_mcmc()` passes the bounds to the sampler. The default prior for logistic slopes is open (DESIGN.md §11). Estimated F is a different model, not a solver option."

**S6. Section 5.12a: the names are incomplete, and an older sentence disagrees.**
- The new paragraph covers only the logistic form. Double Richards has the same split today: `summary()` shows `ascending_a50`, `ascending_a95_minus_a50` and `descending_a05_minus_a50` (`R/opal-forms.R:127`), while input and outputs use the `l50` forms. The #348 comment covers "the age names", not two of them.
- l. 1519-1521 still says "`summary()` and messages display … as A50 and A95 minus A50". Setup messages and `opal_estimates()` use `tab$slot`, so they show `l50` names.

Add to the new paragraph: "The double Richards slots follow the same rule (`ascending_a50`, `ascending_a95_minus_a50`, `descending_a05_minus_a50`, which `summary()` already shows)."
Change l. 1519 to: "in this version `summary()` of a configuration displays … as `A50` and `A95_minus_A50`; messages use the slot names (see 'Names for age bases' above)."

The Richards input names come from the #348 comment, not from the DECISION line itself. Mark them as part of #348.

## Merge order with PR 375

Both of these resolve when 375 (7169feab) merges. Merge 375 first, or close together. `git merge-tree` finds no text conflict with 375, 5908d4a2, d032b966 or upstream/dev.
- The q prior bullet (SD 5) says decided, while DESIGN §11 at this commit still lists it as open and §9 has no row for it.
- Section 5.9 l. 976-977 ("From stage 1b, `share` is only for elements within one version") contradicts the decision and DESIGN §9. 375 rewrites it.

## Nits

- **Cap bullet:** say "under both presets", "the legacy preset keeps the sum of the fleets' rates for the penalty", and "The penalty's scale and the cap's sharpness are open (#351)". Sharpness is open too (DESIGN §11, ENGINE-SPEC R29).
- **Deviation map:** "(per step or per year)" omits `"per_event"`, which section 5.7 and DESIGN §9 have.
- **`*_at_bounds` rows:** only parameters held at a bound count, those whose gradient points out of it (`.opal_kkt_held()`). Suggest "parameters are held at their bounds (the gradient points out of them)".
- **`converged_at_bounds`:** it is also raised when the check fails ("The fit has parameters at bounds"). Worth a few words, since the id says "converged".
- **Section 5.9 l. 955 ("`catchability` lognormal 1.5"):** correct for this version, but STATUS names 5.9 as a home of the decision. Add "(5 for the uncentred q in stage 1b, section 10)".
- **Placement:** item 9 is now a decision under "Open questions". Move it to the decided list, or start it with "Decided:".
- **Credit:** the joiner form is Stock Synthesis's (pattern 24, as `sel_double_normal()`'s help says). "The joiners `20 / (1 + abs(t))`, as in Stock Synthesis pattern 24, carry…" would credit it. I found no other uncredited borrowing.
- **Not this PR:** the ENGINE-SPEC precedence table says CONFIG-SPEC 5.7 has "one per settlement step"; it already says spawning step. Pass to PR 375.

## Checked and found clean

- **Condition ids:** all 15 exist on upstream/dev with the stated kind and function. I triggered `catchability_argument` and five of the `plot()` ids, and constructed the `converged_at_bounds` condition. The rule on `opal_condition` holds, and `opal_attach_fit()` is exported.
- **Open branches:** nothing in the diff describes behaviour that exists only on 5908d4a2 or d032b966.
- **Decisions:** those stated for the unrounded Dirichlet-multinomial, constant on predictions, one prior per shared value, q prior SD 5, cap, penalty, no-catch compositions and `a50` match the latest DECISION lines, including the one that replaces "both sides". They are marked as not in this version. I found nothing presented as decided that the user has not decided.
- **Other claims:** the `summary()` and input names for the logistic form match the code. `stage_recruitment` does name stage 7. The `sdreport` cost matches DESIGN §5.7.
- **Catalogue test:** by reading it, the new table sits outside the sections `test-opal-setup-catalogue.R` parses (9.4 and 9.5). I did not run it.
- **Not checked:** issue numbers against GitHub, because API access to upstream was refused in this session. I checked them against DESIGN, ENGINE-SPEC and the posted comment drafts only.
