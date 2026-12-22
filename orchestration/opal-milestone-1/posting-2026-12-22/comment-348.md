Naming decision (2026-12-22), to go in with this issue: age-based selectivity uses lowercase names that match the length ones, `a50` and `a95_minus_a50` beside `l50` and `l95_minus_l50`.

Today `summary(cfg)` shows `A50`, fit outputs show `l50`, and `parameter_values()` and `priors()` accept only `l50` (`A50` is an error).

* `summary(cfg)`, `opal_estimates()`, `summary(fit)` and `opal_compare()` show the age names for `selectivity_age`; the double Richards names (`ascending_a50`, ...) already have this form.
* `slot =` accepts the age names for `selectivity_age` and still accepts the length names.
* Messages, derived quantities (`A95`, `L95`) and the help follow the same rule.
* Names only: no stored value, objective or contract changes. CONFIG-SPEC section 5.12a is updated.
