# #348: accepted design (2026-12-23)

The worker's message below is accepted **with these corrections, which win where they differ**.

1. **`at_bound`** uses opal's one rule for bounds, the one behind `metrics$at_bounds` and `converged_at_bounds`: the parameter is within the tolerance of a bound **and** the gradient points out of it (`.opal_kkt_held()`). A row is `TRUE` exactly when that parameter is in `metrics$at_bounds`. No second definition.
2. **SE of random rows**: `sdreport()`'s `diag.cov.random` includes the uncertainty of the fixed effects. The help calls it the standard error of prediction, not a conditional one. When the fit's `sdreport` ignored the parameter uncertainty, the SE is NA or the help says so.
3. **Delta method**: the SE belongs to `estimate`, the back-transformed value. For a log-transformed value, `estimate` is the exponential of the estimate (a median, not a mean), and the help says so. No bias correction.
4. **Shared estimates with different units or transforms** cannot be one row silently: if elements that share an estimate have different table values (a selectivity value shared by versions with different forms), the row is the first element, and `shared` names the others; the help says that their values may differ.
5. **`fishery =` and similar arguments**: a number is a position, a character string is a name. Fleet names that look like numbers ("1") are therefore matched only as strings. Partial matching never happens.
6. **OSA `year`**: becomes the calendar year for configured models only. A stored OSA table made before this change is still read and plotted.
7. **Printing**: `summary(fit)` and `opal_compare()` do not print hundreds of deviation rows. `opal_estimates()` returns all of them.
8. **Speed**: `opal_estimates(fit, sdreport = FALSE)` and `summary(fit)` do not evaluate the model or compute an `sdreport`.
9. The three assertions about non-selectivity labels change, and tests that relied on selectivity-only rows filter on `parameter == "selectivity"`. No other existing assertion changes without asking.
10. #297 changes `R/opal-forms.R` too and should merge first: keep the changes there small.

**Rulings on the test author's questions (2026-12-23)**

11. **`at_bound` needs a gradient.** It comes from the fit's current check, else from the `sdreport` (computed or supplied, `gradient.fixed`). With neither (an unchecked fit and `sdreport = FALSE`) it is `NA`, and nothing is evaluated.
12. **Labels are always unique.** A stored fit whose record has no catchability version names, with several versions for one index, numbers them in table order: `llcpue:catchability (1)`, `llcpue:catchability (2)`. The same rule is the last resort for any other collision.
13. **Unit of `B0`** is mass units times count units, as displayed elsewhere (`t` for kg and thousands).
14. **`year`** in `opal_estimates()` and in labels is the model year, the value that `years =` of `parameter_values()` takes; **`step_in_year`** is a number, 1 in an annual model (the label then shows the year only). So a row can be given back to the verbs. The help says how model and calendar year differ when `year_start_month` is not 1. OSA tables and plots use the calendar year, and `season` is `NA` in an annual model.
15. **`se_method`**: `"delta"` for a non-linear transform, `"direct"` for none or a constant factor (`growth_t50`).
16. **`engine_name`** of every element of a vector has its position, also for random effects: `rdev_y[k]`, k counted over the parameter's elements.
17. **`metrics$at_bounds$label`** of a legacy object is the engine name. **`at_bounds_labelled`** is `"label (engine name)"` for configured models.
18. **`opal_catchability()`**: `index_name` and `fishery_name` are the labels that the plots show.
19. **A `cfg` whose index or fleet names differ from the fit's record** is not the configuration of the fit: error `estimates_config`. When the record has no names, this is not checked.
20. **Order**: random rows stand at their parameter block's position, blocks in the order of the parameter list.

**Rulings on the worker's questions (2026-12-23)**

21. Replaces part of 17: `at_bounds_labelled` keeps the form of #337, `"label value unit (engine name)"`, for every parameter.
22. Replaces part of 16: `engine_name` of a fixed effect is its name in `opt$par`, the name that `metrics$at_bounds` and the bounds messages use. Random effects are `name[k]`.
23. Replaces part of 13: `B0` has the unit mass times count only while spawning output is mature biomass (fecundity is the weight at length, no user fecundity or spawning potential). Otherwise its unit is `NA`: opal does not know it.
24. The changed assertions in `test-selectivity-units.R` (`a95`, 20 columns) and the two mocks are accepted.

**Rulings on the Claude review (2026-12-23)**

25. **`growth_rmax`** has the unit length per year (`cm/yr`). The accepted design was wrong; the spec test is corrected with it.
26. **Calendar year of a step (replaces part of 14).** A step that crosses a year end is named by the calendar year in which it **ends**, as opal already names seasons and model years (CONFIG-SPEC sections 3 and 4.2). OSA tables, plots and strips follow it. Steps within one calendar year do not change. The help says that an observation from the first months of such a step has the year before.
27. **A `cfg` for a fit without a record** must agree in every dimension that the labels use: number of steps, fleets, indices, ages. Else `estimates_config`.
28. **Recycled q** (one estimate for several indices): one row in table units, labelled by the first index, `shared` names the others.
29. **`version` is `NA`** when the record does not hold versions; the label may use the index name.
30. **Unit of `B0`**: compares the fecundity values with the weight at length that opal derives, not the `origin` alone.
31. **Nits**: 1 (an `sdreport` of another point is an `estimates_argument` error), 2, 3 (engine rows in both cases), 5, 6 and 8 are taken. 4: a string that is one fleet's id and another fleet's label is an error that names both. 7: panels in index and fleet order if it is a small change, else left.

---

#348 design (my defaults; I continue without waiting). Complete enough for the test author.

A. opal_estimates(fit, cfg = NULL, sdreport = NULL): one row per ESTIMATE of every parameter block (not only selectivity). Fixed elements: no row. Columns, in order:
label, quantity, parameter, version, target, group, index, slot, year, step_in_year, age, unit, estimate, se, se_method, effect, shared, at_bound, origin, engine_name
- quantity/parameter/version/target/group/index: the keys of cfg$parameters (join on them). version set for versioned quantities (selectivity, catchability, B0/steepness/sigma_r pool, growth, ...), target for per-index terms, composition theta and initial_f; NA otherwise. group "all".
- slot: selectivity rows only. year, step_in_year: rows indexed by step (recruitment_deviation). age (years): rows indexed by age class (initial_deviation, growth_k_multiplier).
- unit: B0 = mass units; growth_L* and growth_sd_* = length units; growth_k/rmax/k_cessation and initial_f "1/yr"; growth_t50 "yr"; selectivity as now; otherwise NA.
- estimate, se in table units (catchability is the centred q, as in the table). se_method "delta" (log or selectivity transform, or time scaling of a log rate), "direct" (no transform, e.g. deviations), NA when se is NA.
- effect "fixed"/"random". Random rows are predictions (mode of the random effects), se from sdreport's random block (conditional prediction SE); at_bound NA. A bias-adjusted deviation is reported as the deviation itself.
- shared: NA, or labels of the OTHER elements held by the same estimate ("; "-separated). One row per estimate, labelled by its first element. Fleets mirrored by one selectivity version are one version, so one row, shared NA.
- at_bound: TRUE when the estimate is within opal's bound tolerance of the fit's lower or upper bound.
- origin: default/data/preset/user from the table; NA when unknown.
- sdreport = FALSE: se, se_method NA. Order: engine parameter block order, elements in opt$par order.

B. Labels (from table keys only, never engine positions):
  selectivity            <version>:<slot>            fishing_ll_1:l50
  catchability           <version>:catchability      llcpue:catchability
  per index / per fleet  <target>:<parameter>        llcpue:index_extra_sd, fishing_ll_1:length_comp_theta, fishing_ll_1:initial_f
  one per population     <parameter>                 B0, growth_L1
  by step                <parameter>[year] if annual, [year, step k] otherwise: recruitment_deviation[1952, step 2]
  by age                 <parameter>[age a]          initial_deviation[age 0.5]
  If two rows would still collide: " (<quantity>)" appended. group other than "all" (later stages): ":<group>" appended.
Example, io_yft configured (values illustrative):
  label                               parameter             unit  estimate  se    effect  origin
  B0                                  B0                    t     2.1e6     9e4   fixed   data
  llcpue:catchability                 catchability          NA    0.98      0.05  fixed   data
  fishing_ll_1:length_comp_theta      length_comp_theta     NA    1.3       0.2   fixed   default
  recruitment_deviation[1952, step 2] recruitment_deviation NA    -0.12     0.31  fixed   default
  fishing_ll_1:l50                    selectivity           cm    112       2.1   fixed   data

C. Legacy objects (no record, no cfg): same columns; label = engine_name (log_B0, rdev_y[3], par_sel[4]); quantity..unit and origin NA; estimate/se on the engine scale, se_method "direct"; effect, at_bound, engine_name filled. With cfg = the fit's configuration they are named as above. The record gains small entries (catchability version names, compressed origins), not hashed; labels computed on demand. Configured fits stored before this change: catchability labelled by index, origin NA unless cfg.

D. Names elsewhere (configured only; legacy unchanged):
- metrics$at_bounds gains a `label` column (ALL parameters, not only selectivity); warning reads "label (engine name) at its ... bound". summary()$at_bounds_labelled and opal_compare()$largest_diff_label name all parameters too (today non-selectivity is unchanged / NA: three existing assertions change, I will list them).
- OSA table: dataset "CPUE <index>", "LF <fleet label>", "WF <fleet label>"; year = calendar year, new column `season` (label of the step in the year, NA if annual); fishery stays the number. Plot x = time in calendar years, axis "Year".
- plot_composition: strips <fleet label>, year (and season); fishery = accepts numbers as before or fleet ids/labels; unknown name is an error (class opal_composition_argument).
- opal_catchability: adds index_name and fishery_name after the existing columns.
- Age selectivity: slot names a50, a95_minus_a50, ascending_a50 etc. in summary(cfg), opal_estimates, summary(fit), opal_compare, messages, help; derived "a95" (length stays L95). parameter_values()/priors() slot = accepts the age names and still the length names for selectivity_age; age names for selectivity_length are still an error.
- CONFIG-SPEC 5.12a and section 9 updated; catalogue test covers every id of .opal_abort/.opal_warn/.opal_inform.
DESIGN/CONFIG-SPEC conflicts: none. Only 5.12a's "selectivity rows only / warnings keep engine names" text, which this PR replaces; existing tests that expect selectivity-only rows from opal_estimates() will filter on parameter == "selectivity".
