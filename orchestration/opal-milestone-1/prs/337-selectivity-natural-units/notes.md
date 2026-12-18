# #337 step (a): notes

Fork branch `337-selectivity-spec` (opal), commit c17a0c8 (tmp-337-spec-fixes, 23e3ecb, holds the review fixes): CONFIG-SPEC section 5.12a plus cross-references. Base upstream `dev` 64258db.

## spec-check.R output
```
               grid            form
         io_yft_5cm   double_normal
 uniform_2cm_offset   double_normal
         io_yft_5cm double_richards
 uniform_2cm_offset double_richards
         io_yft_5cm   double_normal
 uniform_2cm_offset   double_normal
         age_dt_025   double_normal
          age_dt_05   double_normal
         io_yft_5cm   double_normal
 uniform_2cm_offset   double_normal
         age_dt_025 double_richards
          age_dt_05 double_richards
         io_yft_5cm double_richards
     nonuniform_len double_richards
 uniform_2cm_offset double_richards
         age_dt_025        logistic
          age_dt_05        logistic
         io_yft_5cm        logistic
     nonuniform_len        logistic
 uniform_2cm_offset        logistic
         io_yft_5cm        logistic
 uniform_2cm_offset        logistic
                                                      kind  max_rel_err
 argmax on grid minus peak index (0 = peak is the maximum) 0.000000e+00
 argmax on grid minus peak index (0 = peak is the maximum) 0.000000e+00
     double_richards_natural() recovers the natural values 1.184238e-16
     double_richards_natural() recovers the natural values 1.480297e-16
      peak = argmax; 0.5 at peak-aw and peak2+dw (interp.) 3.690857e-04
      peak = argmax; 0.5 at peak-aw and peak2+dw (interp.) 1.021600e-04
                                                round trip 8.881784e-16
                                                round trip 8.881784e-16
                                                round trip 8.881784e-16
                                                round trip 8.881784e-16
                                                round trip 1.480297e-16
                                                round trip 1.480297e-16
                                                round trip 3.116416e-16
                                                round trip 1.480297e-16
                                                round trip 1.505387e-16
                                                round trip 2.018587e-16
                                                round trip 0.000000e+00
                                                round trip 1.869849e-16
                                                round trip 0.000000e+00
                                                round trip 1.505387e-16
                             sel(l50)=0.5, sel(l50+w)=0.95 1.110223e-16
                             sel(l50)=0.5, sel(l50+w)=0.95 1.110223e-16

Maximum round-trip error over all grids and forms: 8.88e-16
Largest curve-check deviation: 0.000369 (the 0.5 checks carry the raw-Gaussian offsets of the engine's start and end terms)

IO yellowfin length grid: 12.5-202.5 by 5 cm; mean 107.5, SD 57.009 cm
            form                     slot  engine    natural
        logistic                      l50 -0.9586 5.2850e+01
        logistic            l95_minus_l50  0.3344 7.9650e+01
        logistic                 unused_3  0.0000 0.0000e+00
        logistic                 unused_4  0.0000 0.0000e+00
        logistic                 unused_5  0.0000 0.0000e+00
        logistic                 unused_6  0.0000 0.0000e+00
   double_normal                     peak  0.4385 1.3250e+02
   double_normal         plateau_fraction -4.0000 1.7986e-02
   double_normal          ascending_width  1.0354 7.9650e+01
   double_normal         descending_width -3.0675 1.0239e+01
   double_normal                    start -9.0000 1.2339e-04
   double_normal                      end -9.0000 1.2339e-04
 double_richards            ascending_l50 -0.9586 5.2850e+01
 double_richards  ascending_l95_minus_l50  0.3344 7.9650e+01
 double_richards          ascending_shape  0.0000 1.0000e+00
 double_richards        descending_offset  0.5214 9.6022e+01
 double_richards descending_l05_minus_l50 -1.2477 1.6372e+01
 double_richards         descending_shape  0.0000 1.0000e+00
logistic fishing_ll_1: L95 = l50 + l95_minus_l50 = 132.5 cm (the pooled composition's mode)
start round trip, logistic: max |engine - engine'| = 0
start round trip, double_normal: max |engine - engine'| = 4.44e-16
start round trip, double_richards: max |engine - engine'| = 0

Q2. Default prior SD 2 (engine units) for a location slot (l50, peak, ascending_l50) is
  2 * sd(len_mid) = 114.0 cm on the IO yellowfin grid (range 12.5-202.5 cm, mean 107.5).
  Width slots: lognormal SD 2 on log(width) is a factor exp(2) = 7.39 (95% interval x/ 50).
  Double normal width slots: engine SD 2 on c = 2 log(width): SD 1 on log(width).

Q4. Bundled fit, fleet 4 (fishing_ll_1), double normal: peak 88.3 cm, plateau_fraction 0.97, peak2 197.2 cm
  ascending: half-width at 0.5 = 20.9 cm, Gaussian SD = 17.7 cm; descending: 7.1 cm vs SD 6.1 cm (ratio 1.1774)
  default prior at the start, SD 1 on log(width): ascending interval (x/ e) 7.7 - 56.8 cm

Logit slot round trip logit(expit(p)) - p, stable forms:
  p =  -15: error 0
  p =   -7: error 0
  p =   -4: error 4.4e-16
  p =    0: error 0
  p =    4: error 8.9e-16
  p =    7: error 4.6e-14
  p =   15: error 2.2e-10
  p =   20: error 3.6e-08
Sentinel slot -999: logit row -> expit(clamp) = 9.86e-305; log row -> exp(clamp) = 9.86e-305 (exp(sentinel) = 0); exact engine value kept in the legacy record
Sentinel -100 on a log row: exp(-100) = 3.72e-44 (representable, no clamp)
Sentinel prior term: engine value -999 centre -999: -1.6121; clamped value -700 centre -700: -1.6121
  (clamping only init would give the centre expit(-999) = 0 on the probability scale: setup_prior rejects it)
Bundled fit, DN fleet end slot at the bound 7: expit then logit error 4.6e-14
DN peak 198 cm (limit 195.5 cm): finite curve = TRUE, max 0.99992

Guard, logistic start (L95 132.5 cm, largest grid value 202.5): fires = FALSE
Guard, logistic l95_minus_l50 = 200 cm (L95 252.85 cm): fires = TRUE
Guard, double normal start widths (span 190 cm): fires = FALSE; ascending_width 250 cm: fires = TRUE

N2. Double normal start of fishing_ll_1: curve at peak - ascending_width (52.85 cm) = 0.369 (the raw Gaussian is 0.5; the grid ends at 12.5 cm and the limb has not fallen to 0 by then)
B3. engine bounds -Inf/Inf: none rows -Inf/Inf; log rows 0/Inf; logit rows 0/1 (natural 0 and 1 are allowed as logit bounds, init and prior_par1 stay in (0, 1))
B4. default engine bound 7 -> natural 0.9990889488055994 -> engine 7.0000000000000462 (error 4.6e-14); detected as the default bound with tolerance 1e-12: TRUE
    an init written at the natural upper bound converts to 7.0000000000000462, outside the engine bound 7 by 4.6e-14; clamped into the bounds: 7
S2. io_yft (cm): peak at xmin finite = FALSE; peak xmin + 1e-9 s finite = FALSE; peak xmin + 1e-4 aw finite = TRUE; interior peak finite = TRUE
    double normal widths slot p = 5, 7, 15, 30, 36, 37, 38, 40 finite: TRUE TRUE TRUE TRUE TRUE TRUE FALSE FALSE 
    double Richards all slots at 30 finite = TRUE; logistic width slot 30 finite = TRUE
S2. mm grid: peak at xmin finite = FALSE; peak xmin + 1e-9 s finite = FALSE; peak xmin + 1e-4 aw finite = TRUE; interior peak finite = TRUE
    double normal widths slot p = 5, 7, 15, 30, 36, 37, 38, 40 finite: TRUE TRUE TRUE TRUE TRUE TRUE FALSE FALSE 
    double Richards all slots at 30 finite = TRUE; logistic width slot 30 finite = TRUE
    upper clamp for log rows: 30 (engine finite to 37 for the double normal on both grids; 30 is a width of 2.7e+06 grid SDs)
```

## Places that read or write selectivity slot values (sizing for step (b))

Conversion core: `.opal_parameter_to_engine(x, parameter, dt)` and
`.opal_prior_to_engine()` (`R/opal-setup.R:931,1087`; `R/opal-legacy.R:1165,1211,1334,1461`)
convert by parameter name and `dt` only. Selectivity needs the version's
grid (length bins, or engine ages and `dt`) and the slot, so these take a
per-row context; this is the main change.

| Place | What it does with slots | Change in (b) |
|---|---|---|
| `R/opal-forms.R` (registry, ~l.38-55) | slots per form, `estimate` defaults | add names, units, row transforms, `to_engine`/`to_natural` per form (one place) |
| `R/opal-verbs-form.R:20` `.opal_selectivity_forms`; `form()` | per-form `init`, `lower`, `estimate` (engine values) | defaults in natural units via the registry; messages name slots |
| `R/config-defaults.R` `.opal_selectivity_start()` (l.294), `.opal_selectivity_rows()` (l.267), `.opal_config_selectivity()` (l.224) | data-derived engine starts, clamp to -6.9..6.9, priors written | compute natural starts (spec section "Data-derived starts"), default priors per slot kind |
| `R/config-parameters.R:49` | bounds -7..7 for `par_sel` rows | exact conversions of the bounds, per slot |
| `R/opal-verbs.R` `parameter_values()`, `priors()` | match rows by `index` | add `slot =`, errors, natural-unit values |
| `R/opal-setup.R` (~l.585-625 slot counts, l.882 `setup_transform`, l.931 finite check, l.1029 sharing, l.1087 priors) | validation, engine conversion | `setup_selectivity_*` messages, `logit` transform for 3 slots, grid-aware conversion |
| `R/opal-setup-stage.R:162` | stage message for later forms | none (pattern only) |
| `R/opal-legacy.R` (l.468 import index, l.1143-1166 `par_sel` matrix, l.1211 bounds, l.1334, l.1461 priors, `init_from()` l.1627) | `par_sel` <-> table rows | adapter and `init_from()` convert engine -> natural; legacy record unchanged |
| `R/priors.R:18-26` | 0.2.0 default `par_sel` prior (normal, centre 0, SD 2) | none (engine side); the config default replaces it per slot |
| `R/opal-config-summary.R:79-91` | per fleet selectivity form line | slots by name with units, derived `L95`, `peak2`, `descending L50` |
| `R/opal-object.R:299`, `check_opal_contract()` (shared/ss3-to-opal in sandbox) | contract | unchanged under the recommendation (open question 1) |
| `R/selectivity.R` | engine, `double_richards_natural()` | unchanged; `double_richards_natural()` is the independent check of the Richards names |
| `R/example-assessment.R`, `R/example-opaka.R`, `R/data-io-yft.R`, `R/data.R`, `data-raw/` | bundled fits, `par_sel` docs | docs; the bundled `par_sel` stays engine slots |
| fit outputs: `opal_obj(setup)` (display metadata under `x$configuration`, not hashed), new `opal_estimates(fit, cfg = NULL)`, `summary.opal_obj()` (engine units, names where known), `R/opal-compare.R` (relabel only) | `par_sel[i]` of fitted parameters | slot names, natural values, delta-method SEs (spec "Fit outputs"); `R/opal-par-index.R` and `R/opal-multistart.R` unchanged |
| `R/opal-phases.R`, `R/projections.R` | `par_sel` names | unchanged (engine side); `phases` (5.14) stays keyed by `index` |
| `R/parameters.R:199` | `set_bounds("par_sel", -7, 7)` on the `get_parameters()` path | unchanged (engine), source of the default bounds |
| `R/prep-lf.R:110` | docs on rescaling `par_sel` when the grid changes | docs: natural units are grid-independent |
| `R/composition-schemes.R:161` | message "par_sel is not transferable" | wording |
| `R/opal-setup.R` ~1070-1092 | prior type check and its per-transform message | add `logit`/`"logitnormal"`, student on `none` rows |
| `.opal_config_format <- 1L` (`R/opal-config.R:95`) | format | 2 (or 3 if stage 1b lands first); no `opal_config_upgrade()` |
| `R/plots.R`, `R/opal-reference-points.R`, `R/opal-validation.R` | read the selectivity curve `sel_fya`, not slots | none |
| `vignettes/io-yft-new-interface.qmd` (+ cache `inst/extdata/io_yft_new_interface_cache.rds`, `tests/testthat/helper-io-yft-new-interface.R`) | writes selectivity starts, fixes, bounds | rewrite in natural units and slot names (#248 article); other vignettes use engine fits and are unchanged |
| tests: `test-opal-verbs.R`, `test-opal-setup*.R`, `test-opal-legacy.R`, `test-config-parameters.R`, `test-config-biology.R`, `test-opal-structure.R`, `helper-config-parameters.R` | slot values and indices | update; new round-trip tests (all slots, all forms, non-default grid, age with dt < 1), objective identity (io_yft, opaka) |
| NEWS.md, `man/`, `_pkgdown.yml` | | entries for the format bump and `slot =` |
