# Notes: #297, one form registry

Branch `297-form-registry` (fork), from `upstream/dev` 3c0a5322. Design: `design.md`, with its section 9.

## Different from the design

* **`equal_grid`**, a field that is not in the design. The double normal's unequal-grid error skips all later checks of that version, the width findings too. With the field, `check()` needs no return value.
* **`width_checks` stays.** `opal_estimates()` reports the width findings without the form's other checks (`.opal_estimates_width_guard()`). The comment at `.opal_sel_width_findings()` says so.
* `.opal_sel_slot_kinds()` is gone; its users and tests read `.opal_form_slots(quantity, form)$kind`.
* The setup message for an unequal grid builds the form's name from the registry (`double normal` as before).
* `R/` is 67 lines longer (code without comments and blank lines: 20). The reason is in the PR text.

## For the reviewer

* `.opal_growth_curve()` still switches on the form: it calls 0.2.0's `get_growth()`. #299 removes it, and its entry in the test's list of exceptions.
* `.opal_form_defaults()` still branches on the quantity (selectivity, catchability, growth). Within a quantity it reads the registry.
* Two tests were removed: they compared the lists that this change removes. `test-form-registry.R` compares the registry with the contents written out instead.

## For other issues

* **#305 (splines):** setup does not check an option row (a knot) marked `estimate = TRUE`; no form that runs has options. The spline issue adds that check and its message.
* **#357 (open branch):** it merges without a conflict but reads `.opal_selectivity_slots` in `R/opal-setup.R`, which this change removes, so setup would stop. Whichever merges second needs, before `at_length <-`:

  ```r
  slotted <- Filter(function(f) !is.null(.opal_form_slots("selectivity_length", f)),
                    .opal_form_names("selectivity_length"))
  ```

  and `cfg$versions$form %in% slotted`.
* **#359 (open branch):** `git merge-tree` reports a conflict in `R/opal-validation.R`. It is there against `dev` too, and this branch does not touch that file.

## Comparison with 3c0a5322

`compare/capture.R` runs on an installed library and writes what the package gives; `compare/compare.R` requires `identical()`:

```
Rscript --no-init-file capture.R <library> <source tree of 3c0a5322> <out.rds>
Rscript --no-init-file compare.R before.rds after.rds
```

9,930 captures (5,044 end in an error, so its class and text are compared). One new fit is among them. Two runs on 3c0a5322 agree with each other.
