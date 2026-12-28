<!-- Gemini review of PR 376 (a12da3fa), run by the user 2026-12-22; local paths shortened -->

# Independent Review of PR 376 (`config-spec-wave-3` → `dev`)

**Verdict: Not ready to merge (No).**

PR 376 contains five blocking issues: false statements about `dev` (`origin/dev`) as implemented today (missing post-setup condition ID `init_bias_adj_default`, false exclusivity claim on condition IDs of fitting/plotting functions, false `double_richards` age-selectivity summary/input description plus an unremoved contradiction in §5.12a, false numerical bounds and unit-invariance claims on `sel_double_normal()` joiners on bundled models, and a false statement about how the legacy preset treats survey compositions in steps without catch), a statistical/cross-PR conflict on shared-deviation bias adjustment under the legacy preset (`1/m` vs `1`) when PR 374 merges, and a conflicting issue attribution (`#300` vs `#298`) for no-catch composition snapshots.

---

## Findings

### Blocking

#### B1 — Post-setup conditions table omits `init_bias_adj_default` (already on `dev`), falsely states other warnings/errors of these functions have no ID (today and after PRs 372/374), and overstates `attach_eval_error` for random-effect `opal_fit()`

- **Status:** Verified (read `R/` across `HEAD`, `origin/dev`, PR 372 and PR 374; triggered all 15 listed conditions plus the random-effect attach-retry failure path in R 4.6.2).
- **Locations:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2386-L2393)
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2443-L2445) and [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2669)
  - `origin/dev`: `R/lambdas.R` lines 138–161, `R/opal-lifecycle.R` line 890, `R/opal-multistart.R` lines 313–314 and 337–341
  - [opal-lifecycle.R](R/opal-lifecycle.R#L192-L208) and [opal-fit.R](R/opal-fit.R#L690-L703)
- **Quotes:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2386-L2393):
    > These ids are raised after setup or outside it. The class is `opal_<id>`. All
    > but the two `*_at_bounds` warnings also carry `opal_condition`. Other
    > warnings and errors of these functions have no id.
    >
    > | Id | Kind | Raised when |
    > |---|---|---|
    > | `attach_eval_error` | E | `opal_fit()` or `opal_attach_fit()`: at `opt$par` the model does not reproduce `opt$objective`, or, with random effects, its objective is not finite |
  - `origin/dev` (`8a046d15`, PR #370 for #358, `R/lambdas.R:159` and `R/opal-lifecycle.R:890`):
    > `.opal_inform("init_bias_adj_default", text)`
    > `if (scope == "fit") .opal_inform_init_bias_adj(x)`
  - [opal-lifecycle.R](R/opal-lifecycle.R#L202-L206):
    > ```r
    > tryCatch(attach_runtime(second), error = function(e2) {
    >   stop("The final attach failed from the configured random effects (",
    >        retried, ") and again from the fitted random effects (the second ",
    >        "attach evaluation): ", conditionMessage(e2), call. = FALSE)
    > })
    > ```
- **Evidence:**
  1. **Missing ID on `dev` (`origin/dev`):** PR #370 (`8a046d15`, #358) merged onto `dev` after PR 376 branched from `2156b980`. On `dev`, `opal_check(scope = "fit")` (and `opal_fit()` / `opal_attach_fit()` when `check = TRUE`, and `opal_multistart()` once per call) raises `.opal_inform("init_bias_adj_default", text)` (kind `M`, classes `opal_init_bias_adj_default` and `opal_condition`) when `init_rdev_a` has at least one estimated element and `data$init_bias_adj_a` is `NULL`. Because [test-opal-setup-catalogue.R](tests/testthat/test-opal-setup-catalogue.R#L145) only scans `"setup_*"` and `"stage_*"` IDs, `init_bias_adj_default` is absent from `CONFIG-SPEC.md` on `dev`, PR 376, PR 372, and PR 374.
  2. **False exclusivity claim (`"Other warnings and errors of these functions have no id."`):**
     - **Today on `dev`:** `opal_fit()`, `opal_attach_fit()`, and `opal_mcmc()` call `opal_build()` ([opal-lifecycle.R](R/opal-lifecycle.R#L158), [opal-lifecycle.R](R/opal-lifecycle.R#L271), [opal-mcmc.R](R/opal-mcmc.R#L91)), which raises the classed errors `data_catch_invalid`, `obj_index_q_length`, and `bounds_layout` (section 9.1, [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2443-L2445)) and `start_not_finite` (section 9.6, [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2669)).
     - **When PR 372 (`357-raw-inputs-osa-include`) merges:** `opal_build()` — and therefore `opal_fit()`, `opal_attach_fit()`, `opal_mcmc()`, and `plot_cpue()` / `plot_biomass_spawning()` / `plot_recruitment()` via `.opal_build(data, catch = FALSE)` ([plots.R](R/plots.R#L7)) — also raises `data_length_grid` (added to section 9.1 by PR 372).
     - **When PR 374 (`359-bias-adjustment`) merges:** `opal_fit()` directly raises the classed warnings `bias_adjust_below_one` (section 9.7) and `composition_no_catch` (section 9.4), and `opal_mcmc()` directly raises `bias_adjust_below_one` (section 9.7).
  3. **`attach_eval_error` row:** In [opal-fit.R](R/opal-fit.R#L690-L703), a non-finite objective at `opt$par` raises `attach_eval_error` both with and without random effects (only the message text differs). Conversely, on the `opal_fit(x)` object path **with random effects** when the fitted conditional modes are finite ([opal-lifecycle.R](R/opal-lifecycle.R#L192-L208), [opal-lifecycle.R](R/opal-lifecycle.R#L508-L511)), `opal_attach_eval_error` on the first attach is caught (`fit_attach_retry`), and if the retry also fails, `stop(..., call. = FALSE)` raises a plain `simpleError` with **no** `opal_attach_eval_error` class (verified in R 4.6.2).
- **Replacement text** ([CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2386-L2395)):
  ```markdown
  These ids are raised after setup or outside it, in addition to those of the
  other tables of section 9 (`data_catch_invalid`, `obj_index_q_length`,
  `bounds_layout`, `weights_fit`, `estimates_*`, `fn_*`, `start_not_finite`,
  and, when merged, `data_length_grid`, `composition_no_catch` and
  `bias_adjust_*`). The class is `opal_<id>`. All but the two `*_at_bounds`
  warnings also carry `opal_condition`. Other warnings and errors of these
  functions have no id.

  | Id | Kind | Raised when |
  |---|---|---|
  | `attach_eval_error` | E | `opal_attach_fit()`, `opal_fit(data, obj, opt)`, or fixed-effect `opal_fit()`: at `opt$par` the objective is not finite or does not reproduce `opt$objective` (in `opal_fit()` with random effects and finite fitted modes, caught to retry and re-thrown unclassed if the retry also fails) |
  | `fit_attach_retry` | M | `opal_fit()` with random effects: the final attach from the configured random effects failed and is retried from the fitted ones |
  | `init_bias_adj_default` | M | `opal_check(scope = "fit")`, also as run by a fit or once per `opal_multistart()`: `init_rdev_a` is estimated and `data$init_bias_adj_a` is absent, so 0 applies (#358) |
  | `converged_at_bounds` | W | `opal_check(scope = "fit")`, also as run by a fit: parameters are at their bounds (#288) |
  | `posterior_at_bounds` | W | `opal_mcmc()`: parameters are at their bounds at the fitted point, so their posterior is truncated (#288) |
  ```

---

#### B2 — Section 5.12a omits double Richards age-based slot names (`ascending_a50`, `ascending_a95_minus_a50`, `descending_a05_minus_a50`) and leaves a contradicting sentence in the same section

- **Status:** Verified (read [opal-forms.R](R/opal-forms.R#L113-L128), [opal-selectivity-units.R](R/opal-selectivity-units.R#L283-L516), and [opal-estimates.R](R/opal-estimates.R#L118-L130); ran `summary(cfg)`, `parameter_values()`, `opal_setup()`, `opal_estimates()`, `summary(fit)` and `opal_compare()` in R 4.6.2).
- **Locations:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1266-L1270)
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1518-L1521)
  - [opal-forms.R](R/opal-forms.R#L113-L128)
- **Quotes:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1266-L1270):
    > **Names for age bases (decided for #348, not in this version).** For
    > `selectivity_age`, summaries, fit outputs and input will use `a50` and
    > `a95_minus_a50`. The names `l50` and `l95_minus_l50` stay accepted as input.
    > In this version `summary()` of a configuration shows `A50` and
    > `A95_minus_A50`, while input and fit outputs use the `l50` names.
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1518-L1521):
    > Age selectivity keeps the slot
    > names; `summary()` and messages display `l50` and `l95_minus_l50` of a
    > `selectivity_age` version as A50 and A95 minus A50 (the registry carries a
    > display name per quantity).
  - [opal-forms.R](R/opal-forms.R#L123-L128):
    > ```r
    > double_richards = data.frame(
    >   slot = c("ascending_l50", "ascending_l95_minus_l50", "ascending_shape", "descending_offset",
    >            "descending_l05_minus_l50", "descending_shape"),
    >   kind = c("loc", "width", "shape", "width", "width", "shape"),
    >   age = c("ascending_a50", "ascending_a95_minus_a50", "ascending_shape", "descending_offset",
    >           "descending_a05_minus_a50", "descending_shape"), stringsAsFactors = FALSE)
    > ```
- **Evidence:**
  1. **Today (`dev`):** For `selectivity_age` with `form = "double_richards"`, `summary(cfg)` ([opal-selectivity-units.R](R/opal-selectivity-units.R#L473)) **already** displays `ascending_a50`, `ascending_a95_minus_a50`, and `descending_a05_minus_a50`, whereas `parameter_values()` and `priors()` reject those names with `opal_verb_value` and accept only `ascending_l50`, `ascending_l95_minus_l50`, and `descending_l05_minus_l50`, and fit outputs (`opal_estimates()`, `summary(fit)$at_bounds_labelled`, `opal_compare()`) and setup messages display the `*_l50` names.
  2. **For `#348`:** Naming only `a50` and `a95_minus_a50` in lines 1266–1270 leaves `double_richards` out of `#348`'s specification (fit outputs, setup messages, and `slot =` input need `ascending_a50`, `ascending_a95_minus_a50`, and `descending_a05_minus_a50`, with the `*_l50` names kept accepted as input, as noted in `#348`).
  3. **Contradiction at lines 1518–1521:** Setup messages do **not** display `A50` or `A95 minus A50` today — verified in R 4.6.2, `setup_selectivity_outside_grid` and `setup_selectivity_implausible_width` emit `"l50 of 'f_log'..."`, `"l95_minus_l50 of 'f_log'..."`, `"ascending_l50 of 'f_dr'..."` ([opal-selectivity-units.R](R/opal-selectivity-units.R#L322), [opal-selectivity-units.R](R/opal-selectivity-units.R#L404)), while `summary(cfg)` prints `A50` and `A95_minus_A50` (with underscores). Lines 1518–1521 also conflict with lines 1266–1270. ([DESIGN.md](dev/DESIGN.md#L1008) likewise mentions only `a50` and `a95_minus_a50`.)
- **Replacement text:**
  - At [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1266-L1270):
    ```markdown
    **Names for age bases (decided for #348, not in this version).** For
    `selectivity_age`, summaries, messages, fit outputs and input will use `a50`
    and `a95_minus_a50` (logistic) and `ascending_a50`,
    `ascending_a95_minus_a50` and `descending_a05_minus_a50` (double Richards);
    the `l50` names stay accepted as input. In this version `summary()` of a
    configuration shows `A50` and `A95_minus_A50` (logistic) and the `a50` names
    above (double Richards), while input, setup messages and fit outputs use the
    `l50` names.
    ```
  - At [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1518-L1521):
    ```markdown
    Age selectivity uses the slot names in messages, input and fit outputs in
    this version, while `summary()` of a configuration displays `A50` and
    `A95_minus_A50` for the logistic form and `ascending_a50`,
    `ascending_a95_minus_a50` and `descending_a05_minus_a50` for the double
    Richards form (see "Names for age bases" above for #348).
    ```

---

#### B3 — Double normal joiner difference (`0.0016`) and length-curve unit invariance are false on bundled models

- **Status:** Verified (recomputed in R 4.6.2 across parameter grids and on the bundled models `inst/extdata/io_yft_age_sf_fit.rds`, `opal_baseline`, and `io_yft` C2 using [selectivity.R](R/selectivity.R#L189-L235)).
- **Locations:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2710-L2715)
  - [DESIGN.md](dev/DESIGN.md#L999)
  - [selectivity.R](R/selectivity.R#L219-L227)
- **Quotes:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2710-L2715):
    > 9. **Double normal joiners depend on the step length** (found by the #337
    >    review). The joiners `20 / (1 + abs(t))` carry the unit of `t`, so an
    >    age-based curve differs slightly between ages in quarters and ages in
    >    years (up to 0.0016). Length-based curves are not affected in practice.
    >    The joiners stay as they are until stage 5 looks at them again
    >    (DESIGN.md §9).
  - [DESIGN.md](dev/DESIGN.md#L999):
    > | The joiners of the double normal selectivity stay as they are; stage 5 looks at them again (2026-12-22) | Their fixed width makes an age-based curve differ by up to 0.002 between ages in quarters and ages in years. Length-based curves are not affected in practice |
- **Evidence:**
  1. **Age-based curves (`"up to 0.0016"` is false):** In `sel_double_normal(x, par)`, every term except `join1 = 1 / (1 + exp(-(20 / (1 + abs(t1))) * t1))` and `join2` is invariant under rescaling `x`. When a limb's half-width is narrow in years (1–2 quarters), `asc` or `dsc` has already fallen well below 1 at `|t| = 0.15–0.25` yr, where `1 - join(0.25) = 0.0180` in years vs `1 - join(1) = 4.5e-5` in quarters. On opal's **bundled quarterly age-based fit** `inst/extdata/io_yft_age_sf_fit.rds` (`n_age = 28` quarters = 7 yr), **14 of 16 double-normal fleets** exceed `0.0016` between `x = 1:28` (quarters) and `x = 0.25 * (1:28)` (years), reaching **`0.0358`** on fleet 3 (`peak = 1.911` yr, `ascending_width = 0.147` yr, `descending_width = 1.34` yr), **`0.0213`** on fleet 10, **`0.0151`** on fleet 12, **`0.0140`** on fleet 2, and **`0.0100`** on fleet 1. Even on a synthetic `0.25..10` yr grid with `ascending_width = descending_width = 1` yr (`peak = 9`, `plateau_fraction = 0.3`), the difference is `0.0056` (`0.0080` at width `0.5` yr). `0.0016` was from a single curve with ~1–1.5 yr widths.
  2. **Length-based curves (`"depend on the step length"` / `"not affected in practice"`):** For `selectivity_length`, `x` is in `length_units` (`"cm"`, `"mm"`, or `"in"`, [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L86), [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1275)), so the joiners depend on `length_units` as well as step length. On broad-limb curves (`io_yft` C2, 16 fleets on 5-cm bins), `max|cm - mm| = 1.1e-4` and `max|cm - in| = 7.5e-4`. However, on opal's **bundled `opal_baseline`** (`11..199` cm by 2 cm, knife-edged limbs on fleets 1, 2, and 5), `max|cm - mm|` reaches **`0.0020`** on fleet 5 (`ascending_width = 0.03` cm, `descending_width = 0.586` cm) and `max|cm - in|` reaches **`0.0449`** on fleet 5 (`0.0122` on fleet 1, `0.0086` on fleet 2).
- **Replacement text** ([CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2710-L2715)):
  ```markdown
  9. **Double normal joiners depend on the grid unit** (found by the #337
     review). The joiners `20 / (1 + abs(t))` (from Stock Synthesis pattern 24)
     carry the unit of `t` (engine steps for `selectivity_age`, `length_units`
     for `selectivity_length`), so an age-based curve differs between ages in
     quarters and ages in years: about 0.0016 for 1-year limb widths, and up to
     0.036 on the steep juvenile limbs of `io_yft_age_sf_fit`. Length-based
     curves with broad limbs (`>= 5` cm) differ by at most ~1e-3 across `cm`,
     `mm` and `in`, while knife-edged limbs (`< 1` cm, as in `opal_baseline`
     fleet 5) differ by up to 0.002 between `cm` and `mm` and 0.045 between
     `cm` and `in`. The joiners stay as they are until stage 5 looks at them
     again (DESIGN.md §9).
  ```

---

#### B4 — Bias adjustment bullet states `1` unconditionally for integrated/sampled deviations (false for shared deviations under the legacy preset, colliding with PR 374) and omits `#361`'s fixed-deviation and penalty rules

- **Status:** Verified (checked algebra of $\mathbb{E}[\exp(z)]$, [DESIGN.md](dev/DESIGN.md#L450-L467), [DESIGN.md](dev/DESIGN.md#L1005-L1009), [ENGINE-SPEC.md](ENGINE-SPEC.md#L782-L898), and PR 374 `fork/359-bias-adjustment` commit `7a2cf362`).
- **Locations:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2733-L2736)
  - PR 374 (`fork/359-bias-adjustment`, `dev/CONFIG-SPEC.md` section 9.7, `bias_adjust_below_one` and `bias_adjust_random`)
  - [ENGINE-SPEC.md](ENGINE-SPEC.md#L855) and [ENGINE-SPEC.md](ENGINE-SPEC.md#L886-L897)
  - [DESIGN.md](dev/DESIGN.md#L1005) and [DESIGN.md](dev/DESIGN.md#L1009)
- **Quotes:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2733-L2736):
    > - The recruitment deviation map (per step or per year) moves from stage 7
    >   (the stage `stage_recruitment` names) to stage 1b. The bias adjustment
    >   follows the estimation mode: 1 for deviations that are random effects or
    >   sampled (#361).
  - PR 374 (`fork/359-bias-adjustment`, `dev/CONFIG-SPEC.md` §9.7 `bias_adjust_below_one`):
    > `"Bias adjustment below 1 for {integrated|sampled} deviations: ... Integrated or sampled deviations need 1 (1/m for one that m steps or initial ages share). ..."`
  - [ENGINE-SPEC.md](ENGINE-SPEC.md#L855) and [ENGINE-SPEC.md](ENGINE-SPEC.md#L889-L892):
    > * In the first row of the table b is `diag(M M')`, under both presets; it does not apply to fixed deviations *(proposed, #361)*.
    > ... What differs is the density: the terms 0.2.0 counts for fixed values, and the further copies for tied ones, are added after the density of z, from `rdev`, so the penalty still runs over every step.
- **Evidence:**
  1. **Shared deviations under default vs legacy preset (and conflict with PR 374):** Under the **default** preset of stage 1b ([ENGINE-SPEC.md](ENGINE-SPEC.md#L789-L802), R33), `m` steps or initial ages sharing one deviation $z_k$ (`"per_year"` or `share`) count **once** in the density, so $z_k \sim \mathcal{N}(0, \sigma_R^2)$, $\mathbb{E}[\exp(z_k)] = \exp(\frac{1}{2}\sigma_R^2)$, and $b = 1$ is exact. Under the **legacy** preset ([ENGINE-SPEC.md](ENGINE-SPEC.md#L886-L897), R36) and in 0.2.x, all $m$ copies are summed in the negative log-density, so $-\log p(z_k) = \frac{m z_k^2}{2\sigma_R^2}$, i.e. $z_k \sim \mathcal{N}(0, \sigma_R^2 / m)$ and $\mathbb{E}[\exp(z_k)] = \exp(\frac{1}{2}\cdot\frac{1}{m}\sigma_R^2)$: the unbiased adjustment is **$1/m$, not $1$**. When PR 374 merges, §9.7 will say integrated/sampled shared deviations need `1/m` while §10 says `1` unconditionally (and [ENGINE-SPEC.md](ENGINE-SPEC.md#L855) R35 + R36 would apply `b = 1` to legacy shared deviations, biasing mean recruitment down by $\exp(-\frac{m-1}{2m}\sigma_R^2)$).
  2. **Omitted decided conditions of `#361`:** [DESIGN.md](dev/DESIGN.md#L1005) and [DESIGN.md](dev/DESIGN.md#L1009) (and [ENGINE-SPEC.md](ENGINE-SPEC.md#L791-L793) R33, [ENGINE-SPEC.md](ENGINE-SPEC.md#L835-L836) R35) also decide for `#361`: (i) a deviation fixed at `0` has `b = 0` and one fixed at another value keeps the `b` it came with; (ii) under the default preset, fixed recruitment/initial-age deviations are left out of the penalty and tied ones count once (legacy counts every step/age); and (iii) `stage_recruitment` lifts `"per_event"` (with one `recruitment` row) alongside `"per_year"` ([ENGINE-SPEC.md](ENGINE-SPEC.md#L70)).
- **Replacement text** ([CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2733-L2736)):
  ```markdown
  - The recruitment deviation map (`"per_step"`, `"per_year"`, and `"per_event"`
    with one `recruitment` row) moves from stage 7 (the stage
    `stage_recruitment` names) to stage 1b. Under the default preset, fixed
    recruitment and initial-age deviations leave the penalty and tied ones count
    once (legacy counts every step and age). The bias adjustment follows the
    estimation mode (Methot and Taylor 2011): 1 for deviations that are random
    effects or sampled (under the default preset, where a shared deviation
    counts once; 1/m where m elements share a deviation whose penalty counts
    each copy), 0 for a deviation fixed at 0, and the stored adjustment for one
    fixed at another value (#361).
  ```

---

#### B5 — Composition sample without catch: false statement about the legacy preset for surveys / never-catching fleets (contradicts `R/model.R` and PR 374) and conflicting issue number (`#300` vs `#298`)

- **Status:** Verified (read [model.R](R/model.R#L263-L270), [DESIGN.md](dev/DESIGN.md#L998), [ENGINE-SPEC.md](ENGINE-SPEC.md#L412-L423), [ENGINE-SPEC.md](ENGINE-SPEC.md#L1181), [ENGINE-SPEC.md](ENGINE-SPEC.md#L1231), PR 374 `fork/359-bias-adjustment`, and GitHub issues `#298` and `#300`).
- **Locations:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2719-L2720) and [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2737-L2739)
  - [model.R](R/model.R#L264-L270)
  - [ENGINE-SPEC.md](ENGINE-SPEC.md#L416-L423), [ENGINE-SPEC.md](ENGINE-SPEC.md#L1181), and [ENGINE-SPEC.md](ENGINE-SPEC.md#L1231)
  - [DESIGN.md](dev/DESIGN.md#L998)
- **Quotes:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2719-L2720) and [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2737-L2739):
    > These are decided and are not in this version. The issue named makes each
    > change. "Default" and "legacy" are the presets.
    > ...
    > - A composition sample in a step where its fleet has no catch is compared,
    >   under the default preset, with the numbers at age times the fleet's
    >   selectivity. The legacy preset keeps the flat composition (#300).
  - [model.R](R/model.R#L264-L270):
    > ```r
    > for (f in seq_len(n_fishery)) {
    >   if (sum(catch_obs_ysf[, , f]) <= 0) {
    >     for (y in seq_len(n_year)) {
    >       comp_pred_fya[f, y, ] <- number_ysa[y, 1, ] * sel_fya[f, y, ]
    >     }
    >   }
    > }
    > ```
  - PR 374 (`fork/359-bias-adjustment`, `dev/CONFIG-SPEC.md` §9.4 `composition_no_catch`):
    > `composition samples the likelihood uses in a step where their fleet has no catch, though it has catch in other steps (#368)`
  - [ENGINE-SPEC.md](ENGINE-SPEC.md#L1231):
    > `| #298 engine inputs | ... a composition in a step without catch becomes a snapshot under the default preset, with a message when "catch_weighted" was asked (R18) |`
- **Evidence:**
  1. **Missing condition on the legacy preset:** In 0.2.0 ([model.R](R/model.R#L264-L270)) and under the legacy preset ([ENGINE-SPEC.md](ENGINE-SPEC.md#L419-L423), R18), a fleet with **no catch in any step** (any survey fleet, or a fishery with zero catch throughout) already uses `N * sel` (converted to length/weight bins via the age-length key), **not** a flat composition. Only when the fleet **has positive catch in other steps** (or in steps before `first_catch_step` for such a fleet) does 0.2.0 / the legacy preset produce zero predicted catch and hence a flat composition after `add_to_comp`. When PR 374 merges, §9.4 (`composition_no_catch`) states `"though it has catch in other steps"`, exposing the overgeneralisation here.
  2. **Wrong/conflicting issue number:** Line 2719 states *"The issue named makes each change"*, and line 2739 cites `(#300)`. GitHub issue `#300` (body and 2026-12-22 decision comment) does not mention no-catch composition snapshots at all; [DESIGN.md](dev/DESIGN.md#L998) cites `(#296)`, and [ENGINE-SPEC.md](ENGINE-SPEC.md#L1231) assigns building and testing R18 to **`#298`** (`engine inputs`), while `#299` walks `snapshot` events and `#300` adds only the `1e-30` all-zero guard (R32) for the legacy case ([ENGINE-SPEC.md](ENGINE-SPEC.md#L1181) R49 also mistakenly lists `#300` alone).
- **Replacement text** ([CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2737-L2739)):
  ```markdown
  - A composition sample in a step where its fleet has no catch is compared,
    under the default preset, with the numbers at age times the fleet's
    selectivity (converted to the sample's bins). For a fleet that has catch in
    other steps, the legacy preset keeps the flat composition (#298, #300).
  ```

---

### Should-fix

#### S1 — Older text in §5.9 still says `share` is restricted to one version from stage 1b, contradicting `DESIGN.md`, `ENGINE-SPEC.md` R16, and Bullet 2

- **Status:** Verified (read all three specifications).
- **Locations:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L976-L978) and [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2726-L2727)
  - [DESIGN.md](dev/DESIGN.md#L1010)
  - [ENGINE-SPEC.md](ENGINE-SPEC.md#L92) and [ENGINE-SPEC.md](ENGINE-SPEC.md#L347-L362)
- **Quotes:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L976-L978):
    > **`share` and mirrors.** `share` exists for 0.2.0 map levels (imports keep
    > them). From stage 1b, `share` is only for elements within one version;
    > mirrors between targets go through `version_map` (`by_mirror()`).
  - [DESIGN.md](dev/DESIGN.md#L1010):
    > | One estimated value can be shared by several selectivity versions (`share`; #296, 2026-12-22) | IO yellowfin uses it; merging the versions would drop prior terms |
  - [ENGINE-SPEC.md](ENGINE-SPEC.md#L92) and [ENGINE-SPEC.md](ENGINE-SPEC.md#L347-L349):
    > `| 5.9 | share "only for elements within one version" (corrected with this document) | R16 |`
    > **R16. `share` across versions stays.** `parameters.share` remains valid between rows of different versions after stage 1b: rows with one label are one estimated parameter, one level in `map`.
- **Evidence:** [ENGINE-SPEC.md](ENGINE-SPEC.md#L92) explicitly expects §5.9 to be corrected for this 2026-12-22 decision, and Bullet 2 ([CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2726-L2727), one prior per shared value under `#300`) exists primarily for selectivity values shared across versions via `share` (`io_yft`, [ENGINE-SPEC.md](ENGINE-SPEC.md#L355-L360) R57). Leaving line 977 intact makes `CONFIG-SPEC.md` contradict `DESIGN.md`, `ENGINE-SPEC.md` R16, and itself.
- **Replacement text** ([CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L976-L978)):
  ```markdown
  **`share` and mirrors.** `share` ties elements into one estimated parameter,
  within one version or across versions of a quantity (e.g. imported 0.2.0 map
  levels; decided to stay after stage 1b, DESIGN.md §9); `by_mirror()` writes
  mirrors between targets through `version_map`.
  ```

---

#### S2 — Cross-document conflict with `DESIGN.md` §11 on the uncentred `q` prior (`#302`), and missing preset/sharpness conditions on the harvest-rate cap (`#351`)

- **Status:** Verified (read [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2728-L2732), [DESIGN.md](dev/DESIGN.md#L988-L989), [DESIGN.md](dev/DESIGN.md#L1007), [DESIGN.md](dev/DESIGN.md#L1139-L1152), [ENGINE-SPEC.md](ENGINE-SPEC.md#L550-L597), [ENGINE-SPEC.md](ENGINE-SPEC.md#L920-L926), and GitHub issues `#302` and `#351`).
- **Locations:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2728-L2732)
  - [DESIGN.md](dev/DESIGN.md#L1139-L1152)
  - [ENGINE-SPEC.md](ENGINE-SPEC.md#L550-L593) and [ENGINE-SPEC.md](ENGINE-SPEC.md#L920-L926)
- **Quotes:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2728-L2732):
    > - The default prior on the uncentred q under the default preset is lognormal
    >   with SD 5, not 1.5, tested on real models before it is final (#302).
    > - The harvest-rate cap limits the largest harvest rate at age, summed over
    >   fleets, with one factor per removal event. Under the default preset the
    >   catch penalty reads the same quantity. The penalty scale is open (#351).
  - [DESIGN.md](dev/DESIGN.md#L1139-L1140) and [DESIGN.md](dev/DESIGN.md#L1150-L1152):
    > - What is the scale of the penalty for infeasible catch, and how sharp is the harvest-rate cap (#351)?
    > ...
    > - What default prior does the uncentred catchability carry (#302)? A prior on it is also a prior on B0: in the review of #296 it moved B0 by 0.13% on Opakapaka and 0.27% on IO yellowfin, and more where data say little.
- **Evidence:**
  1. **Uncentred `q` prior (`#302`):** `CONFIG-SPEC.md` and [ENGINE-SPEC.md](ENGINE-SPEC.md#L920-L926) (R38; §13.1 line 1288) record lognormal SD 5 (of the log) as decided on 2026-12-22, whereas [DESIGN.md](dev/DESIGN.md#L1150-L1152) still carries it as an unanswered open question in §11 and lacks a §9 row. Saying `"SD 5 of the log"` (as at [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L960-L961)) and noting the legacy preset is unchanged also matches the other bullets.
  2. **Harvest-rate cap (`#351`):** Unlike every sibling bullet, Bullet 4 omits which preset(s) get the cap, what the legacy preset's penalty reads, and the second open parameter of `#351`. Per [DESIGN.md](dev/DESIGN.md#L989), [DESIGN.md](dev/DESIGN.md#L1007), [DESIGN.md](dev/DESIGN.md#L1139), and [ENGINE-SPEC.md](ENGINE-SPEC.md#L550-L589) (R26, R29): the cap applies under **both** presets, the **legacy** preset keeps the sum of the fleets' rates for the penalty, and **both** the penalty scale and the **cap's sharpness** (`1 / eps`) are open in `#351`.
- **Replacement text** ([CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2728-L2732)):
  ```markdown
  - The default prior on the uncentred q under the default preset is lognormal
    with SD 5 of the log, not 1.5, tested on real models before it is final;
    the legacy preset keeps the centred q (#302).
  - The harvest-rate cap limits the largest harvest rate at age, summed over
    fleets, with one factor per removal event under both presets. Under the
    default preset the catch penalty reads the same quantity; the legacy preset
    keeps the sum of the fleets' rates. The penalty scale and the sharpness of
    the cap are open (#351).
  ```

---

### Nit

#### N1 — Appendix A `MCMC` row leaves `#365` looking like stage 1b work, and `CONFIG-SPEC.md` omits original-paper citations for borrowed methods

- **Status:** Verified (read [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2759-L2776), [CONTRIBUTING.md](.github/CONTRIBUTING.md#L120-L128), [DESIGN.md](dev/DESIGN.md#L862), and [ENGINE-SPEC.md](ENGINE-SPEC.md#L1273), [ENGINE-SPEC.md](ENGINE-SPEC.md#L1338-L1359)).
- **Locations:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2759-L2763) and [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2776)
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2711), [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2722-L2725), and [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2734-L2736)
  - [CONTRIBUTING.md](.github/CONTRIBUTING.md#L126-L127)
- **Quotes:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2759-L2762) and [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2776):
    > ## Appendix A. Engine notes for stage 1b
    > Not stage 1a work: findings of the milestone 1 prototypes, for the stage 1b engine.
    > ...
    > | MCMC | No optimiser bounds, and a proper prior on every sampled parameter (#365; the default prior for logistic slopes is open, DESIGN section 11); estimated F is a different model, not a solver option |
  - [ENGINE-SPEC.md](ENGINE-SPEC.md#L1273):
    > `| 2026-12-20 | Spline selectivity (#305) and MCMC without bounds (#365) are after stage 1b | |`
  - [CONTRIBUTING.md](.github/CONTRIBUTING.md#L126-L127):
    > - **Design ideas**: name the source in the text that describes the design (`dev/DESIGN.md`, a specification, the issue or the pull request).
    > - Credit the original source as well as the place where you found it. For example, a likelihood read in Stock Synthesis's code cites the paper it implements and Stock Synthesis.
- **Evidence:**
  1. Appendix A's title and intro say *"for the stage 1b engine"*, whereas `#365` is explicitly scheduled **after stage 1b** ([DESIGN.md](dev/DESIGN.md#L862), [ENGINE-SPEC.md](ENGINE-SPEC.md#L1273)).
  2. `CONFIG-SPEC.md` has zero citations to **Thorson et al. (2017)** for the saturating Dirichlet-multinomial on unrounded data ([CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2722-L2725), vs [DESIGN.md](dev/DESIGN.md#L974) and [ENGINE-SPEC.md](ENGINE-SPEC.md#L1352)), **Methot and Taylor (2011)** for lognormal recruitment bias adjustment ([CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2734-L2736)), or **Stock Synthesis / Methot and Wetzel (2013)** for the `20 / (1 + abs(t))` joiners ([CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2711)).
- **Replacement text:**
  - At [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2776):
    ```markdown
    | MCMC | No optimiser bounds, and a proper prior on every sampled parameter (#365, after stage 1b; the default prior for logistic slopes is open, DESIGN section 11); estimated F is a different model, not a solver option |
    ```
  - At [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2722-L2725): add `(Thorson et al. 2017; Methot and Wetzel 2013)` alongside Stock Synthesis (and `Methot and Taylor 2011` in bullet 5 as in B4's replacement text, and `Stock Synthesis pattern 24` in item 9 as in B3's replacement text).

---

## Design Questions for the Project Lead

1. Under the stage 1b legacy preset (`ENGINE-SPEC.md` R35 and R36), when `m` steps or initial ages share an integrated or sampled deviation whose legacy penalty counts all `m` copies (`SD = sigma_R / sqrt(m)`), should `b` be `1/m` (matching PR 374's unbiased rule) rather than `diag(M M') = 1`?
2. Given that `sel_double_normal()` joiners differ by up to `0.036` between quarters and years on `io_yft_age_sf_fit` and up to `0.045` between `cm` and `in` on `opal_baseline`, does the decision to leave the joiners unchanged until stage 5 (`DESIGN.md` §9, taken under the `0.002` estimate) still stand?
3. Should `opal_fit()` on a random-effect `opal_obj` preserve class `opal_attach_eval_error` (plus `opal_condition`) when the second attach evaluation from the fitted conditional modes also fails, instead of stripping it to an unclassed `simpleError`?
4. Should `converged_at_bounds` and `posterior_at_bounds` also carry `opal_condition` like every other ID-classed condition in section 9, eliminating the two-warning exception?
5. Should [test-opal-setup-catalogue.R](tests/testthat/test-opal-setup-catalogue.R#L139-L151) scan every `.opal_abort()` / `.opal_warn()` / `.opal_inform()` ID in `R/` rather than only `"setup_*"` and `"stage_*"`, so post-setup IDs like `init_bias_adj_default` cannot land without a catalogue row?

---

## What Was Checked and Found Right

- **All 15 condition rows in "Conditions of fitting, checking and plotting" (verified in R 4.6.2 and `R/`):** Every listed ID (`attach_eval_error`, `fit_attach_retry`, `converged_at_bounds`, `posterior_at_bounds`, `catchability_argument`, `catchability_no_index`, `plot_model_mix`, `plot_no_cpue`, `plot_dt_mismatch`, `plot_series_mapped`, `plot_unknown_argument`, `plot_type`, `plot_fleets`, `plot_unknown_fleet`, `plot_no_data`) exists in `R/` with the exact ID and kind (`E`, `W`, `M`) stated; all 13 created via `.opal_condition()` carry `c("opal_<id>", "opal_condition", ...)` while `converged_at_bounds` and `posterior_at_bounds` ([opal-lifecycle.R](R/opal-lifecycle.R#L632-L639)) carry `opal_<id>` without `opal_condition`, exactly as stated. Every other condition ID in `R/` on `HEAD` is already in sections 9.1–9.6.
- **Selectivity logistic and double-normal behavior in §5.12a, mirrors, and `share` (verified in R 4.6.2):** For `selectivity_age` with `logistic`, `summary(cfg)` shows `A50` and `A95_minus_A50`, while `parameter_values()` / `priors()` accept only `l50` and `l95_minus_l50` (rejecting `A50` and `a50`), and `opal_estimates()`, `summary(fit)$at_bounds_labelled`, and `opal_compare(parameters = TRUE)$largest_diff_label` emit `l50` and `l95_minus_l50` (one row per shared/mirrored `par_sel` element, labelled by the first version using it). `double_normal` slot names (`peak`, `plateau_fraction`, `ascending_width`, `descending_width`, `start`, `end`) have no length prefix and behave identically across bases.
- **Dirichlet-multinomial unrounded likelihood, `add_to_comp` on predictions only, and Stock Synthesis comparison (verified against mathematics and Stock Synthesis source):** Adding `add_to_comp` to observed proportions in the saturating Dirichlet-multinomial turns zero-count bins into positive pseudo-counts (`gammln(n * a + theta * p) - gammln(theta * p)`), biasing spread and effective weight upward, whereas adding it to predicted proportions only keeps zero-count bin contributions identically `0` while guarding `p > 0`. Checked directly in `nmfs-ost/ss3-source-code` (`b2b0b03`): `SS_readdata_330.tpl` (lines 2066, 2111–2113, 3400–3401), `SS_objfunc.tpl` (lines 318, 333–335, 365), and `SS_miscfxn.tpl` (`Comp_logL_Dirichlet`, lines 117–122) confirm Stock Synthesis fits unrounded `Nsamp * obs_comp` and adds `addtocomp` (`min_comp_L` / `SzFreq_mincomp`) to both `obs_comp` and `exp_comp`.
- **One prior per shared value (`#300`, verified statistically and against `DESIGN.md` §9 and `ENGINE-SPEC.md` R57):** Counting a prior once per `share` level matches one prior density on the single underlying parameter, whereas 0.2.0's per-element sum narrows a normal prior's SD by $1/\sqrt{m}$ (`2 / sqrt(3) = 1.155`, `2 / sqrt(4) = 1.0`).
- **Appendix A `sdreport` row and `MCMC` content (`#365`):** The `sdreport` numbers (`10 to 17 s` fixed re-tape plus `~2 ms` per ADREPORTed value on IO yellowfin, default 4 series, per-partition opt-in, full history in plain R from draws) agree across [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1074-L1075), [DESIGN.md](dev/DESIGN.md#L620-L627), and [ENGINE-SPEC.md](ENGINE-SPEC.md#L1062-L1070) (R45); the `MCMC` row agrees with [DESIGN.md](dev/DESIGN.md#L511-L516), [DESIGN.md](dev/DESIGN.md#L985), [DESIGN.md](dev/DESIGN.md#L1047-L1050), and GitHub `#365`.
- **Cross-references, section numbers, stage numbers, and clean merge:** All section references (`DESIGN.md §9`, `DESIGN section 11`, `stage_recruitment` → stage 7 in §9.5, stage 1b, stage 5) and issue numbers (`#288`, `#300`, `#302`, `#337`, `#348`, `#351`, `#361`, `#365`, apart from B5's `#298` omission) are valid, and PR 376 has no git text conflicts with `origin/dev`, PR 372, or PR 374.
