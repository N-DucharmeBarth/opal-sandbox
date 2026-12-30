# Review: #297, form registry

`297-form-registry` ff5fcd28 against 3c0a5322. Linux, R 4.6.2. Findings: **0 blocking, 4 should-fix, 8 nits.**

The change does what the issue asks for selectivity. My own comparison (659 cases, 82 with objective and gradient) is identical, and every toy selectivity form I tried reached the adapter with no other code change. The should-fix items are small; the code fixes for 1 and 2 were tried on a copy.

## Should-fix

### 1. Adding a second form to a vector quantity switches off setup's length check of its vectors

`R/opal-setup.R:599` (and `R/opal-verbs-form.R:129`). `vector_q` holds the quantities whose offered forms are *exactly* `"vector"`. At 3c0a5322 it was a fixed list, so a new form could not affect it.

Evidence: I registered a toy `lorenzen` form for `natural_mortality` and removed one of the 44 `natural_mortality` rows of opakapaka, whose version is still `"vector"`.

| Registry | `opal_setup()` |
|---|---|
| as committed | "has 43 rows but needs one per age class (44); element 2 is missing" |
| with the toy form added | **passes, no message** |

`form(cfg, "natural_mortality", form = "vector", basis = "age")` is then also refused ("`basis` must be NULL except for vector forms"). At 3c0a5322 the `form()` part had the same condition; the lost check in setup is new.

Fix (tried; both cases then behave as before):

```r
# R/opal-setup.R:599
vector_q <- Filter(function(q) "vector" %in% .opal_form_names(q, reserved = FALSE),
                   .opal_form_quantities())
# R/opal-verbs-form.R:129, after new_form is known
vector <- identical(new_form, "vector")
```

Add a test: S59 of the specification tests, extended with a missing row (see the reconciliation below).

### 2. `opal_from_legacy()` with a numeric `growth_model`: confirmed, wider than reported

`R/opal-legacy.R:440`. The old map was indexed with `[[growth_model]]`, so by position for a number; `match()` compares values.

| `data$growth_model` | 3c0a5322 | branch |
|---|---|---|
| `1`, `1L`, `TRUE` | von Bertalanffy | "subscript out of bounds" |
| `2`, `3` | Richards, cessation | "subscript out of bounds" |
| `factor("cessation")`, `factor("richards")` | von Bertalanffy (wrong: the factor's code) | the right form |
| `list("vonB")` | "invalid subscript type 'list'" | von Bertalanffy |
| `0` | "attempt to select less than one element" | "subscript out of bounds" |
| unknown name, `4`, `NA` | "subscript out of bounds" | the same |

0.2.0 does not accept a number: `opal_obj()` stops with "`growth_model` must be one of "vonB", "richards" or "cessation"". The old import turned an invalid model into a valid configuration by accident, so I would **not** restore it. The bare "subscript out of bounds" does not help anyone, though, and the PR text says "No behaviour change".

Fix (tried), and one sentence in the PR text:

```r
growth <- match(data$growth_model %||% "vonB", .opal_legacy_growth_codes)
if (length(growth) != 1L || is.na(growth)) {
  .opal_abort("legacy_argument", sprintf(
    "opal_from_legacy(): `growth_model` must be %s; got %s.",
    .opal_enumerate(dQuote(unname(.opal_legacy_growth_codes), FALSE), conjunction = "or"),
    .opal_enumerate(data$growth_model, quote = is.character(data$growth_model))))
}
add("growth", names(.opal_legacy_growth_codes)[[growth]])
```

If the PR should change no error text at all, the alternative is to leave the code and only say so in the PR text.

**Other places of this kind: none found.** I read every lookup in the `R/` diff. `R/opal-legacy.R:1507` is the only other one whose direction changed; its key is `versions$form`, which must be text. `.opal_quantities`, `.opal_selectivity_forms`, `.opal_selectivity_slots` and `.opal_form_parameters` were lists indexed by the same key as now. Numbers, factors and `NA` as `quantity` or `form` in `form()`, integer `sel_type_f` 0 to 4, `growth_sd_model` as a number or factor, and factor columns in `versions` give the same result at both commits.

### 3. The two guard tests miss common ways to add a second list, and the PR text claims more

`tests/testthat/test-form-registry.R:222-283`; PR text, "Two tests keep the lists from coming back". I replaced one package function or object at a time:

| Added on purpose | Result |
|---|---|
| `form %in% c("cv", "sd")`, `switch(form, logistic =, double_normal =)`, a named list, a nested function | caught |
| `rep(0, 6L)`, `par_sel[5:6]` | caught |
| `n_fishery * 6L` | **missed**: `*` is in `other` (line 273). This is the expression the PR itself removes from `R/opal-legacy.R` |
| `if (form == "logistic") ... else if (form == "double_normal")`, `identical(form, "a") \|\| identical(form, "b")` | missed |
| `list(a = "logistic", b = "double_normal")` as a data object | missed (S21 is written to catch this) |
| `6L` as a data object; a list of slot names, or of a form's own parameters | missed |

Fix: remove `"*"` from `other` (tried: the package still passes and the case is caught). For chains, collect the strings compared with `==`, `identical()` or `%in%` over a whole function. That will also find legitimate branches, so it is optional; without it, the PR text should say that the tests catch lists and `switch()`, not chains of `if`.

### 4. Credit for the spline forms and their options is missing

`R/opal-forms.R:62-72, 113-114`. The other forms name their source. `cubic_spline_monotone` is MULTIFAN-CL's non-decreasing option according to CONFIG-SPEC 7.2, and the entry does not say so. The end gradients at the first and last knot follow, as far as I know, Stock Synthesis's cubic spline selectivity (pattern 27); neither the entry nor CONFIG-SPEC 5.9 names a source. I have not checked this against the SS3 manual, nor where `selectivity_zero_below`, `selectivity_zero_above` and `selectivity_constant_above` come from. The author of CONFIG-SPEC should confirm the origins.

Fix: one comment line at `spline()`, and the same in the PR text's "Sources".

The other citations agree with the help pages: Maunder et al. (2018), Richards (1959), Schnute (1981), Methot and Wetzel (2013), Maunder (2025). Two details for the PR text: Maunder (2025) is an unpublished technical note (19 November 2025) and should be called that; and `sel_double_normal()`'s help names "SS3 pattern 24" without a reference, so the full Methot and Wetzel reference is only in `get_growth()`'s.

## Nits

1. `R/opal-verbs-form.R:328`: a selectivity form with parameters but neither `slots` nor `count` (the default `NA`) stops `form()` with "missing value where TRUE/FALSE needed". It is an error in the entry, so W3 could test for it: every offered selectivity form with parameters has `slots` or `count`.
2. `R/opal-forms.R:30`: "`engine`: the curve, f(x, par)" holds for selectivity only. Growth entries name `.growth_vb(n_age, A1, A2, L1, L2, log_k, ...)`, `.growth_richards(...)` and `.growth_cessation(n_age, L0, ...)`, each with its own arguments. Say so, as `design.md` section 2 does.
3. `R/opal-setup.R:640`: "form() writes them" is not true of a new counted form of catchability or natural mortality: `form()` left the old rows, and setup asked for the new ones with this text. Only selectivity uses `.opal_form_element_rows()`. The header rightly promises this for selectivity forms only; add there that other quantities also need code in `.opal_form_defaults()`.
4. `R/opal-forms.R:55`: the bounds -7 and 7 are also in `R/config-parameters.R:52`, `R/opal-selectivity-units.R:188` and `R/opal-legacy.R:1647-1648`. All are 0.2.0's and go with the adapter (#309); a short comment would do.
5. `R/opal-setup.R:1058`: the rule "requires `growth_k`" stands for "divides by the difference of the reference ages". A new form could need one without the other. Acceptable until #299; the comment could call it an assumption.
6. `R/config-defaults.R:318`, `R/config-biology.R:153, 155`: lines over 100 characters; the first is a comment that was not re-wrapped.
7. `notes.md`: `git merge-tree` of this branch with #359 (d032b966) is clean now; the noted conflict is out of date.
8. `R/config-biology.R:26` `.opal_biology_vectors` still lists the vector quantities. It maps arguments of `biology()`, so it may stay.

## The brief's questions

* **1, behaviour.** Identical in my cases (list under "What I ran"), except finding 2.
* **2, one place per fact.** The removed lists have no remaining readers in `R/`, `tests/`, `dev/` or `vignettes/`. Remaining branches on form names: `.opal_growth_curve()` (declared), the Richards exponent in setup, cessation starts in `form()` and `biology()`, and the 0.2.0 engine. The guard's gaps are finding 3.
* **3, toy forms.** One, two and eight slots, option rows, a second option, a log transform, length and age basis: `form()`, `summary()`, `vary()` by blocks, `parameter_values()`, `priors()`, setup and switching back work with no other change. Built once at load: `.opal_option_codes$sel_type_f`, `.opal_legacy_sel_forms` and `.opal_legacy_growth_codes`. A form added later is missed there only if it has a 0.2.0 code, so this does no harm.
* **4, fitness.** Counts from option rows and versions with different counts work. Gaps are design questions 1 to 3.
* **5, size.** I would not remove a field. `equal_grid` serves one form but makes `check` simpler, and `width_checks` has a real second reader. The entry is readable, and the 67 lines are explained fairly.
* **6, credit.** Finding 4.
* **7, #357.** The fix in `notes.md` is right and complete: `R/opal-setup.R` has the only reader, and no test of #357 uses the list. I merged 5908d4a2, applied it, and ran `length-grid`, `opal-setup`, `form-registry`, `osa-residuals` and `spec-349-osa-include`: no failures. It adds three lines (two for `slotted`, one changed), not "two-line".
* **8, PR text.** Plain, and it says what was not run. To change: "No behaviour change" (2), the guard tests (3), sources (4), "two-line". No NEWS edit in the PR, as required.

## Test reconciliation (`test-reconciliation.md`, 2924de24)

I reran both files: 13 worker tests pass; 59 specification tests pass and S21 fails, as reported. The counts (16 duplicate, 43 new, 1 failure) are right.

**S21: agreed, a mistake in the test.** Its only finding is `.opal_legacy_growth_codes`. That object is `.opal_form_codes("growth")`, built from the registry as design section 3 asks, and the test's exceptions name it as it was called at 3c0a5322. One correction: W10 is not stronger in every respect. S21 pools the strings of a whole data object, and W10 looks at one level at a time, so W10 misses `list(a = "logistic", b = "double_normal")`. Keep W10; pooling the strings in `data_lists()` closes this.

**Classifications I would change**

* **S59** ("vector toy; weak, little to lose") covers the place where finding 1 is. It passes because it only checks that the rows are kept. **Add it**, extended: with a second form registered, a `"vector"` version with a missing row is still reported, and `form(..., form = "vector", basis = "age")` is accepted.
* **S16** compares `.opal_form_names(reserved = FALSE)` with the `reserved` field it is computed from, so it cannot fail on wrong content. W1 pins the content. **Drop.**
* **S55** repeats S8, which already has a number (catchability, 1) and both grids (`"fixed"`). **Drop.**

The rest are right. **Proposed set: 22 tests**, the 23 without S16 and S55, plus S59 extended: S7-S11, S15, S18, S19, S36, S40, S43-S45, S47, S49-S52, S54, S57-S59. The time stays near the reported 4.4 s (7.6 s here for the 23, with other jobs running). S7, S10, S15 and S18 repeat registry content by hand. That is their purpose, but a deliberate change of a default then needs two edits; W3 does this already for the codes. Merge them into `test-form-registry.R` with one set of toy helpers, as proposed.

## Design questions

1. **Options that a form needs, other than the counting one** (DESIGN 5.8; for #305). Setup requires only the option that sets the count. With a second option (`toy_grad`) and its row removed, every check passes, and an `engine` would get an incomplete `options` list. Should an entry say which options are required, and how many rows each has?
2. **Default priors of option-counted forms** (for #305). `.opal_form_element_rows()` gives none, also under the default preset; slotted forms get theirs from the slot's kind. Should the entry carry them, or `.opal_default_prior_rules`?
3. **Starts of new forms of other quantities** (DESIGN 7, "room for new named forms"; for #299). `init` is used for selectivity only: a toy growth form's own parameter and a second catchability parameter are not written. Is that left to #299?

## What I ran

* `compare.R` on my own capture of both commits, **659 of 659 identical**; 157 end in an error, 82 have objective and gradient at the start and at a perturbed vector. Cases the worker's capture does not have:
  * objective and gradient after `form()` to each parametric form, length and age, on opal_baseline and opakapaka, and a mix of both components;
  * `vary()` by blocks, seasons, deviations and mirror, for seven quantities, then `form()` on the result; `process_error()`;
  * `opal_from_legacy()` with every growth and SD model, every `sel_type_f` (0 to 4) on both bases, and wrongly shaped `par_sel`;
  * single slots by `index` 1 to 7 with estimation, phase, start and bounds changed;
  * `opal_estimates()` and `summary()` of short fits (at most 5 iterations) of all six form and basis pairs.
* Import and verb arguments of wrong type at both commits (finding 2), after the coordinator's note; my 659 cases had missed it too.
* Toy forms through the verbs and setup; 17 deliberate breaks of the guard tests; both test files; the merge with #357.
* Setup time of opakapaka and io_yft, two runs each: no visible difference (the machine was busy).

**Not run:** the full test suite, `R CMD check`, the worker's 9,930-case comparison, the reference tests of #307, the merge with #356, Windows and macOS. For these I have only the PR text's word. The fixes for 1 and 2 were checked on the cases above and with `opal-legacy`, `form-registry`, `opal-setup`, `opal-verbs` and `string-options` (no failures), not with the full suite.

## Fix check (2026-12-23)

`tmp-297-review-fixes` 63aef5b0 on `dev` 1e212697. **Verdict: ready to move the PR branch.** Nothing blocking or should-fix is open; two new nits.

### Open findings

* **Nit 9, commit order.** Commits 84db8044 to 30d3976a are broken on this base: setup's length-grid check stops with "object '.opal_selectivity_slots' not found" until 63aef5b0. The PR is merged with a merge commit, so `git bisect` would meet them. Fix: squash 63aef5b0 into 84db8044. The final tree stays the same.
* **Nit 10, a gap in the tests of 63aef5b0.** I changed `%in% slotted` to `%in% "logistic"`, and `form-registry`, `length-grid` and `opal-setup` still passed, although 40 of my 768 cases below then give an extra message. Fix: in `test-length-grid.R`, a configuration without a grid and with `double_normal` gives `setup_selectivity_no_grid` and not the `setup_setting` message on length bins. `dev` has the same gap.

### The seven questions

1. **Findings.** All resolved, checked with my own scripts.
   * Finding 1: with a second `natural_mortality` form registered, the missing row is reported again, and `basis = "age"` is accepted.
   * Finding 2: every invalid `growth_model` I tried (numbers, `TRUE`, factors, `NA`, unknown name, two names, a list) gives `opal_legacy_argument`; `NULL` and the valid names I ran (`"vonB"`, `"richards"`) work.
   * Finding 3: the product with 6 and the nested list are now caught. The remaining gaps are stated in the PR text, except a factor holding form names and a vector stored as a constant; neither matters.
   * Finding 4: see question 6.
   * Nits 1 to 3 and 5 to 7 are done. Nit 4 is answered by a comment that names one of the three other places, which is enough until #309. Nit 8 needed nothing.
2. **Rebase.** `git range-diff` shows 84db8044 equal to ff5fcd28. The R code that came in from `dev` has no new list of forms and no count of six slots. `dev` has since moved to b2fa93c0 (#376, documents only): the merge is clean and `test-form-registry.R` passes on it, including the comparison with the new CONFIG-SPEC.
3. **Length-grid check.** 768 configurations (every length form on two fleets, an unknown form and a missing one, age selectivity on and off, with and without a grid): all conditions identical to `dev`; the new message appears in 32 on both. No reader of a removed list is left in any tracked file.
4. **Factor.** Right. 0.2.0's `.is_growth_model()` requires text, so the import now accepts exactly what the engine accepts. This is better than my lines.
5. **Specification tests.** The expected values are typed by hand from CONFIG-SPEC or say that they come from 3c0a5322. I broke the code in 17 places: 16 made at least one specification test fail; the 17th is nit 10. 16 of the 22 tests failed at least once. The other six I only read: `.opal_form_count()` for numbers and grids, defaults of a two-slot version, one slot, option rows out of order, reset, and mirror.
6. **Credits.** Correct and not overstated. The sandbox's MULTIFAN-CL files have comments for flag 16 = 1 (non-decreasing), flag 16 = 2 with flag 3 (zero above an age), flag 75 (zero for young ages) and flag 3 (equal from an age on). SS3's control files call pattern 27 "cubic spline". The original papers and manual sections remain unconfirmed, as `notes.md` says.
7. **Opakapaka.** The tapes are identical to `dev`: 75,401 nodes (function) and 175,261 (gradient), the same operations in the same order with the same values, both from the quickstart inputs and through `opal_setup()`. Timing, 24 interleaved rounds, ratio to `dev` with 95% interval:

   | | branch | a second copy of `dev` |
   |---|---|---|
   | fn | 0.98 (0.90 to 1.08) | 1.04 (0.90 to 1.13) |
   | gr | 1.02 (0.91 to 1.10) | 1.02 (0.97 to 1.09) |

   The 1.30 was noise. Some of my own checks overlapped with these runs.

### What I ran

Linux, R 4.6.2: the scripts above, and the test files `form-registry`, `length-grid`, `opal-legacy`, `selectivity-units`, `string-options`, `opal-setup`, `opal-verbs`, `config-parameters` and `opal-structure` at 63aef5b0: no failures. Not repeated, as asked: the full suite, `R CMD check`, the captures and the memory cases. Not run: Windows, macOS.

## Fix check, second review (2026-12-23)

`tmp-297-gemini-fixes` 8d8f52a2, on 81f25afe; `dev` is b2fa93c0. **Verdict: ready. 0 blocking, 0 should-fix, 5 nits.** Nit 11 is the one I would fix before the PR.

### Nits

* **Nit 11, `opal_setup()` is slower, and I missed it before.** The Opakapaka setup takes about 200 ms instead of 160 (fastest of 25 calls, in six or more processes each). My first review said "no visible difference"; that was wrong. The cause is in the first commit (81f25afe is as slow), not in these fixes: `R/opal-setup.R:394` calls `.opal_form_quantities()` for every parameter row (411 calls), and each call builds the list from the registry again. Fix: `known_quantities <- .opal_form_quantities()` before the loop at line 377, and `q %in% known_quantities` in it. With it I measured 163 to 168 ms on three of four runs (the fourth was disturbed by other load).
* **Nit 12, K multipliers can still be removed without a message.** `form()` looks for lost rows in the old form's optional parameters only. If Richards or cessation growth holds leftover multipliers (an import, or rows by hand) and the user calls `form()` with either of these two forms, the rows disappear silently (`dev` kept them). Setup would have stopped on them, so no result changes. Fix: take the own optional parameters of all the quantity's forms, as setup's check does. Otherwise the PR text's "removes the rows with a message" needs "when the form was von Bertalanffy".
* **Nit 13, the accepted `growth_richards_b` has no test.** I made setup report it on von Bertalanffy growth too (`other$own`): `form-registry`, `opal-legacy`, `opal-verbs`, `opal-setup`, `growth` and the `config-*` files still pass. This is a deliberate decision that protects imports. Fix: import a 0.2.0 list with a leftover `richards_b` and expect that setup passes.
* **Nit 14, two smaller test gaps.** Also without a failing test (`form-registry`, `opal-legacy`, `opal-verbs`): the request for the knots when a reset finds none (`needs(entry$count)`), and fixed slots being left out of the clamp on starts. The code is right in both. The `origin` of kept rows and the group filter on option rows are untested too, and matter less.
* **Nit 15.** Line 40 of `R/opal-forms.R` has 111 characters; wrap the comment.

### The six questions

1. **Findings.** All are fixed as ruled. With the new tests on 81f25afe's `R/`, 15 of 115 tests fail: all 10 new ones and the 5 that were extended. I also broke the fixes in 20 places: 15 make a test fail, the other five are nits 13 and 14. On `io_yft`, Gemini's B1 example now runs with both forms.
2. **Nothing else changed.**
   * My 659 captures: 650 identical. The other 9 have an invalid `growth_model` and now give the classed error.
   * 768 length-grid configurations: identical.
   * 1,841 new captures, mostly imports with leftover growth parameters (`richards_b`, the cessation parameters, the growth SDs, K multipliers, zero and empty multipliers, in the parameter or the data list, with and without the map, then through `form()`): 1,634 identical. Of the 207 others, 203 come from K multipliers with Richards or cessation: in the tables only the multiplier rows are gone, and where setup now stops, `dev` stopped too, in setup or in `opal_obj()`. The other four are an internal function that no longer crashes on a form without slots.
   * No model that gave an objective on `dev` gives another one or an error here. All 134 objectives that these imports give on `dev` are identical here, 93 of them with a leftover `richards_b`, cessation parameters or SDs and no K multipliers added by me.
3. **Deviations.** All three are right. The engine ignores a leftover `richards_b` and stops on K multipliers, so setup should treat them differently. `opal_globals()` is complete: I followed every function and object `opal_model()` reaches, evaluated the model in an environment that holds only the globals and RTMB, and ran `opal_mcmc()` with two chains on two cores. The existing test follows functions only, not data such as `.opal_forms`; that is worth knowing when the list changes again.
4. **Memory and time.** Garbage-collection timing is a fair explanation. In a plain process the peak is the same as on `dev` (428 and 428 MiB; 424 and 424 in a fresh one). With a forced collection every 1,501 allocations, which shows what is really held, it is 263 MiB on `dev` and 266 here, of which 224 are there before the call. The functions of S6 return small vectors and keep nothing. Time, medians of 8 interleaved processes, with a second copy of `dev` as control:

   | | `dev` | second copy | this branch |
   |---|---|---|---|
   | `opal_config()`, IO YFT | 4.5 s | 4.7 s | 4.8 s |
   | `form()`, growth | 2.4 ms | 2.6 ms | 2.8 ms |
   | `form()`, selectivity | 15.5 ms | 15.1 ms | 16.9 ms |
   | import, Opakapaka | 103 ms | 93 ms | 113 ms |
   | `opal_setup()`, Opakapaka | 234 ms | 222 ms | 279 ms (nit 11) |
   | `opal_setup()`, IO YFT | 7.2 s | 6.5 s | 7.2 s |

   Only the Opakapaka setup differs by more than the noise.
5. **Whitespace.** Only line endings: every line of both files ends in CRLF on `dev` and here, and the two reported lines have no other trailing space.
6. **PR text.** Complete and readable. Apart from nit 12 I found nothing wrong. The 174 and 89 lines are right. I did not check its numbers for the full suite, `R CMD check`, the reference tests, the memory cases or the 9,966 captures.

`.opal_setup_message_grid_short()` and the growth function it calls are the same text on `dev` and here. Both versions let `"ss3_approximation"` with Richards growth through setup and stop in `opal_obj()`.

### What I ran

Linux, R 4.6.2, at 8d8f52a2: the scripts above and 450 tests without a failure (2 skipped): `form-registry`, `length-grid`, `string-options`, `selectivity-units`, `opal-legacy`, `opal-setup`, `opal-setup-fuzz`, `opal-verbs`, `opal-structure`, `growth`, the `config-*` files and the two integration files for weights and selectivity. Extended tests were off. Not run: the full suite, `R CMD check`, reference tests, memory cases, Windows, macOS.
